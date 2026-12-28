//! A fila de análises: uma música por vez, numa thread que nasce com o primeiro pedido e acaba com o último.

use crate::project::{Analysis, Project, Stage};
use crate::studio::align::align;
use crate::studio::criteria::Criteria;
use crate::studio::curve::Curve;
use crate::studio::words::{Lang, clean, parse};
use crate::studio::{notes, order, review};
use crate::{CreateError, Result};
use koq_hear::{Aligner, HearError, Model, Place, RATE, Whisper};
use koq_prep::tools::{self, Cookies};
use koq_prep::uvr::{Model as Separation, Uvr};
use koq_prep::{PrepError, Report, Step, fetch};
use std::collections::{HashMap, VecDeque};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::sync::{Arc, Mutex, MutexGuard, PoisonError};
use std::time::{Duration, Instant};

/// Pasta das redes, na pasta de dados.
pub const MODELS: &str = "modelos";
/// Trechos mais longos que decidem o idioma da voz.
const LANGUAGE_PARTS: usize = 8;
const WORK: &str = "trabalho";

/// O que fazer com uma música. A voz é baixada e separada antes, se faltar.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Task {
    /// Transcreve e propõe a letra completa.
    Listen,
    /// Faz as notas com a letra que está no projeto.
    Analyse,
    /// Separa a voz de novo e refaz o que já estava feito.
    Separate,
}

/// O que está acontecendo, na ordem em que acontece.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Doing {
    Queued,
    /// Baixar e separar, como em Adicionar músicas.
    Prep(Step),
    /// Baixando uma das redes.
    Model(Model),
    Opening,
    Language,
    Listening,
    Aligning,
    Pitch,
    Notes,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Now {
    pub doing: Doing,
    /// De 0 a 1; `None` = não dá para saber.
    pub done: Option<f64>,
    /// Quanto falta da separação (s).
    pub left: Option<f64>,
    pub since: Instant,
}

/// O que a análise usa do programa; lido de novo a cada música.
#[derive(Clone, Debug)]
pub struct Setting {
    pub data: PathBuf,
    /// `None` = não instalado.
    pub uvr: Option<Uvr>,
    pub separation: Separation,
    pub cookies: Cookies,
    pub criteria: Criteria,
    /// Outra separação já ocupa a placa de vídeo: a nossa espera.
    pub busy: fn() -> bool,
}

type Settings = dyn Fn() -> Result<Setting> + Send + Sync;

#[derive(Default)]
struct State {
    waiting: VecDeque<(PathBuf, Task)>,
    current: Option<(PathBuf, Now)>,
    failures: HashMap<PathBuf, CreateError>,
    running: bool,
}

struct Shared {
    state: Mutex<State>,
    cancel: AtomicBool,
    settings: std::boxed::Box<Settings>,
}

impl Shared {
    fn state(&self) -> MutexGuard<'_, State> {
        self.state.lock().unwrap_or_else(PoisonError::into_inner)
    }

    fn say(&self, doing: Doing, done: Option<f64>, left: Option<f64>) {
        if let Some((_, now)) = &mut self.state().current {
            let since = if now.doing == doing {
                now.since
            } else {
                Instant::now()
            };
            *now = Now {
                doing,
                done,
                left,
                since,
            };
        }
    }

    /// Anota o andamento; `false` = pediram para parar.
    fn going(&self, doing: Doing, done: f64) -> bool {
        self.say(doing, Some(done), None);
        !self.cancel.load(Relaxed)
    }

    fn check(&self) -> Result<()> {
        if self.cancel.load(Relaxed) {
            return Err(PrepError::Cancelled.into());
        }
        Ok(())
    }
}

#[derive(Clone)]
pub struct Queue(Arc<Shared>);

impl Queue {
    pub fn new(settings: impl Fn() -> Result<Setting> + Send + Sync + 'static) -> Self {
        Self(Arc::new(Shared {
            state: Mutex::default(),
            cancel: AtomicBool::new(false),
            settings: std::boxed::Box::new(settings),
        }))
    }

    /// Põe no fim da fila; recusa a que já está nela.
    pub fn add(&self, dir: &Path, task: Task) -> Result<()> {
        if self.now(dir).is_some() {
            return Err(CreateError::Busy);
        }
        let mut state = self.0.state();
        state.failures.remove(dir);
        state.waiting.push_back((dir.to_owned(), task));
        if !state.running {
            state.running = true;
            let shared = self.0.clone();
            std::thread::spawn(move || work(&shared));
        }
        Ok(())
    }

    pub fn now(&self, dir: &Path) -> Option<Now> {
        let state = self.0.state();
        if let Some((_, now)) = state.current.as_ref().filter(|c| c.0 == dir) {
            return Some(*now);
        }
        state.waiting.iter().any(|w| w.0 == dir).then(|| Now {
            doing: Doing::Queued,
            done: None,
            left: None,
            since: Instant::now(),
        })
    }

    /// As que andam, esperam ou falharam.
    pub fn rows(&self) -> Vec<(PathBuf, std::result::Result<Now, CreateError>)> {
        let state = self.0.state();
        let queued = Now {
            doing: Doing::Queued,
            done: None,
            left: None,
            since: Instant::now(),
        };
        let current = state.current.iter().map(|(d, n)| (d.clone(), Ok(*n)));
        let waiting = state.waiting.iter().map(|w| (w.0.clone(), Ok(queued)));
        let failed = state.failures.iter();
        let failed = failed.map(|(d, e)| (d.clone(), Err(e.clone())));
        current.chain(waiting).chain(failed).collect()
    }

    pub fn failure(&self, dir: &Path) -> Option<CreateError> {
        self.0.state().failures.get(dir).cloned()
    }

    pub fn separating(&self) -> bool {
        let state = self.0.state();
        (state.current.as_ref()).is_some_and(|c| matches!(c.1.doing, Doing::Prep(_)))
    }

    /// A falha dela não interessa mais.
    pub fn forget(&self, dir: &Path) {
        self.0.state().failures.remove(dir);
    }

    pub fn running(&self) -> bool {
        self.0.state().running
    }

    /// Tira da fila, ou para no meio. O que já ficou pronto (a voz separada) fica.
    pub fn stop(&self, dir: &Path) {
        let mut state = self.0.state();
        state.waiting.retain(|w| w.0 != dir);
        if state.current.as_ref().is_some_and(|c| c.0 == dir) {
            self.0.cancel.store(true, Relaxed);
        }
    }

    /// Só a que está andando termina.
    pub fn clear(&self) {
        self.0.state().waiting.clear();
    }
}

fn work(shared: &Shared) {
    loop {
        let (dir, task) = {
            let mut state = shared.state();
            let Some((dir, task)) = state.waiting.pop_front() else {
                state.running = false;
                return;
            };
            shared.cancel.store(false, Relaxed);
            let now = Now {
                doing: Doing::Prep(Step::Starting),
                done: None,
                left: None,
                since: Instant::now(),
            };
            state.current = Some((dir.clone(), now));
            (dir, task)
        };
        // Uma falha inesperada numa música não pode parar a fila.
        let run = || song(shared, &dir, task);
        let end = std::panic::catch_unwind(std::panic::AssertUnwindSafe(run));
        let end = end.unwrap_or_else(|_| Err(CreateError::Storage("a análise parou".into())));
        let mut state = shared.state();
        state.current = None;
        if let Err(e) = end
            && e != CreateError::Prep(PrepError::Cancelled)
        {
            state.failures.insert(dir, e);
        }
    }
}

fn song(shared: &Shared, dir: &Path, task: Task) -> Result<()> {
    let set = (shared.settings)()?;
    let c = &set.criteria;
    let mut p = Project::open(dir)?;
    let had = (task == Task::Separate).then(|| p.info.audio.vocals.take());
    if task == Task::Separate && p.info.audio.music.is_none() && p.info.video.is_none() {
        p.info.audio.vocals = had.flatten();
        return Err(CreateError::MissingAudio);
    }
    need_voice(shared, &mut p, &set)?;
    let task = match (task, p.info.stage) {
        (Task::Separate, Stage::Ready) => Task::Analyse,
        (Task::Separate, _) => Task::Listen,
        (task, _) => task,
    };
    let file = p.file(p.info.audio.vocals.as_ref());
    let voice = voice(&file.ok_or(CreateError::MissingAudio)?)?;
    let models = set.data.join(MODELS);
    let must_listen = task == Task::Listen || p.info.lang.is_none();
    // Só para conferir o idioma não vale baixar a rede.
    if must_listen || (p.info.voice_lang.is_none() && Model::Whisper.ready(&models)) {
        need_model(shared, &models, Model::Whisper)?;
        // Os dois juntos: depois de conferir a letra a pessoa não espera outro download.
        if let Some(lang) = p.info.lang {
            need_model(shared, &models, aligner(lang))?;
        }
        shared.say(Doing::Opening, None, None);
        let mut net = Whisper::open(&models, Place::Gpu).map_err(net_failed)?;
        shared.check()?;
        if p.info.voice_lang.is_none() {
            shared.say(Doing::Language, None, None);
            p.info.voice_lang = net
                .language(&voice, LANGUAGE_PARTS, c)
                .map_err(net_failed)?;
            p.save()?;
        }
        if p.info.lang.is_none() {
            let code = p
                .info
                .voice_lang
                .as_ref()
                .map(|v| &*v.0)
                .unwrap_or_default();
            let unknown = || CreateError::UnknownLanguage(code.to_owned());
            p.info.lang = Some(Lang::from_code(code).ok_or_else(unknown)?);
            p.save()?;
        }
        if let Some(lang) = p.info.lang {
            need_model(shared, &models, aligner(lang))?;
        }
        if task == Task::Listen {
            let lang = p.info.lang.map_or("", Lang::code);
            let going = |done| shared.going(Doing::Listening, done);
            let heard = net.transcribe(&voice, lang, c, going).map_err(net_failed)?;
            let heard = heard.ok_or(PrepError::Cancelled)?;
            let lines = clean(&p.info.written);
            let sung = order::guess(&heard, &lines, c);
            let mut full: Vec<String> = sung.iter().map(|(i, _)| lines[*i].clone()).collect();
            if full.is_empty() {
                // Nada reconhecido: a letra como foi escrita.
                full = lines;
            }
            return p.propose(full, c);
        }
    }
    let lang = p.info.lang.expect("a voz já disse");
    need_model(shared, &models, aligner(lang))?;
    shared.say(Doing::Opening, None, None);
    let mut net = Aligner::open(&models, lang, Place::Gpu).map_err(net_failed)?;
    let going = |done| shared.going(Doing::Aligning, done);
    let letters = net.hear(&voice, c, going).map_err(net_failed)?;
    let letters = letters.ok_or(PrepError::Cancelled)?;
    let syls = align(&letters, net.vocab(), &parse(&p.info.lyrics, lang, c), c);
    drop(net);
    shared.say(Doing::Pitch, None, None);
    let curve = Curve::read(&voice, c);
    shared.check()?;
    shared.say(Doing::Notes, None, None);
    let sung = notes::build(&syls, &curve, c);
    let options = review::options(&sung, &curve, c);
    p.finish(&Analysis { sung, options }, &curve, c)
}

fn aligner(lang: Lang) -> Model {
    match lang {
        Lang::Portuguese => Model::Portuguese,
        Lang::English => Model::English,
    }
}

/// Mono, na taxa das redes.
pub fn voice(file: &Path) -> Result<Vec<f32>> {
    let stereo = koq_media::decode::load_stereo(file, RATE);
    let stereo = stereo.map_err(|e| CreateError::Unreadable(format!("{e:?}")))?;
    Ok((stereo.as_chunks::<2>().0.iter())
        .map(|f| 0.5 * (f[0] + f[1]))
        .collect())
}

fn net_failed(e: HearError) -> CreateError {
    CreateError::Network(e.to_string())
}

/// Baixa o áudio e separa a voz, o que faltar.
fn need_voice(shared: &Shared, p: &mut Project, set: &Setting) -> Result<()> {
    if p.file(p.info.audio.vocals.as_ref()).is_some() {
        return Ok(());
    }
    let uvr = set.uvr.as_ref().ok_or(CreateError::UvrMissing)?;
    while (set.busy)() {
        shared.say(Doing::Queued, None, None);
        shared.check()?;
        std::thread::sleep(Duration::from_millis(500));
    }
    let work = p.aux(WORK);
    let _ = std::fs::remove_dir_all(&work);
    std::fs::create_dir_all(&work)?;
    let progress = |r: Report| shared.say(Doing::Prep(r.step), r.done, r.left);
    let done = prepare(p, uvr, set, &work, &progress, &shared.cancel);
    let _ = std::fs::remove_dir_all(&work);
    done
}

fn prepare(
    p: &mut Project,
    uvr: &Uvr,
    set: &Setting,
    work: &Path,
    progress: &dyn Fn(Report),
    cancel: &AtomicBool,
) -> Result<()> {
    let name = p.name();
    if p.file(p.info.audio.music.as_ref()).is_none() {
        let video = p.info.video.clone().ok_or(CreateError::MissingAudio)?;
        tools::install(&set.data, progress, cancel)?;
        let mix = tools::download(
            &set.data,
            &uvr.dir,
            &video,
            &set.cookies,
            work,
            progress,
            cancel,
        )?;
        let file = format!("{name}.mp3");
        std::fs::rename(mix, p.dir.join(&file))?;
        p.info.audio.music = Some(file);
        p.save()?;
    }
    let mix = p.file(p.info.audio.music.as_ref());
    let mix = mix.ok_or(CreateError::MissingAudio)?;
    if uvr.model_missing(&set.separation) {
        uvr.install_model(progress, cancel)?;
    }
    progress(Report::new(Step::LoadingModel, None));
    let (vocals, rest) = uvr.separate(&mix, work, &set.separation, progress, cancel)?;
    let (voice, music) = (
        format!("{name} (Vocals).mp3"),
        format!("{name} (Instrumental).mp3"),
    );
    std::fs::rename(vocals, p.dir.join(&voice))?;
    std::fs::rename(rest, p.dir.join(&music))?;
    p.info.audio.vocals = Some(voice);
    p.info.audio.instrumental = Some(music);
    p.info.separated_with = Some(set.separation.name.clone());
    p.save()
}

fn need_model(shared: &Shared, models: &Path, model: Model) -> Result<()> {
    if model.ready(models) {
        return Ok(());
    }
    let to = model.path(models);
    let part = to.with_extension("part");
    std::fs::create_dir_all(to.parent().unwrap_or(models))?;
    let have = std::fs::metadata(&part).map_or(0, |m| m.len());
    let need = model.bytes().saturating_sub(have) + (200 << 20);
    if koq_platform::free_space(models).is_some_and(|free| free < need) {
        return Err(PrepError::DiskFull(models.to_string_lossy().into_owned()).into());
    }
    let at = |have: u64, _| {
        let done = have as f64 / model.bytes() as f64;
        shared.say(Doing::Model(model), Some(done), None);
    };
    shared.say(Doing::Model(model), None, None);
    // A conexão que cai no meio continua de onde parou.
    let mut tries = 0;
    loop {
        let had = std::fs::metadata(&part).map_or(0, |m| m.len());
        match fetch::file_bytes(model.url(), &part, model.sha256(), &at, &shared.cancel) {
            Ok(()) => return Ok(std::fs::rename(&part, &to)?),
            Err(PrepError::Network(e)) => {
                let now = std::fs::metadata(&part).map_or(0, |m| m.len());
                tries = if now > had { 1 } else { tries + 1 };
                if tries >= 3 {
                    return Err(PrepError::Network(e).into());
                }
                std::thread::sleep(Duration::from_secs(2));
                shared.check()?;
            }
            Err(e) => return Err(e.into()),
        }
    }
}
