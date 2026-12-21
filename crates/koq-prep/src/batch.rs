//! Prepara uma lista de músicas numa thread. A interface só lê o estado.

use crate::inbox::{Item, edit_txt};
use crate::tools::{self, Cookies};
use crate::uvr::{Model, Uvr};
use crate::{PrepError, Progress, Report, Step};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::sync::{Arc, Mutex, MutexGuard, PoisonError};

/// Pastas de trabalho, dentro da entrada: no mesmo disco, mover é instantâneo.
const WORK: &str = ".kara-o-que-";

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum State {
    Waiting,
    Working,
    Done,
    Failed(PrepError),
}

#[derive(Clone, Debug)]
pub struct Entry {
    pub item: Item,
    pub state: State,
}

#[derive(Clone, Debug)]
pub struct Snapshot {
    pub entries: Vec<Entry>,
    /// O que está acontecendo agora.
    pub report: Report,
    pub running: bool,
    /// Parou antes das músicas: uma ferramenta ou o modelo não veio.
    pub failure: Option<PrepError>,
}

struct Shared {
    now: Mutex<Snapshot>,
    cancel: AtomicBool,
}

impl Shared {
    fn now(&self) -> MutexGuard<'_, Snapshot> {
        self.now.lock().unwrap_or_else(PoisonError::into_inner)
    }
}

pub struct Batch(Arc<Shared>);

/// O que baixa e o que separa, para os testes trocarem.
trait Tools {
    fn ready(&self, progress: Progress, cancel: &AtomicBool) -> Result<(), PrepError>;
    fn download(
        &self,
        video: &str,
        to: &Path,
        progress: Progress,
        cancel: &AtomicBool,
    ) -> Result<PathBuf, PrepError>;
    fn separate(
        &self,
        mix: &Path,
        to: &Path,
        progress: Progress,
        cancel: &AtomicBool,
    ) -> Result<(PathBuf, PathBuf), PrepError>;
}

struct Real {
    uvr: Uvr,
    model: Model,
    cookies: Cookies,
}

impl Tools for Real {
    fn ready(&self, progress: Progress, cancel: &AtomicBool) -> Result<(), PrepError> {
        tools::install(&self.uvr.data, progress, cancel)?;
        if self.uvr.model_missing(&self.model) {
            self.uvr.install_model(progress, cancel)?;
        }
        Ok(())
    }

    fn download(
        &self,
        video: &str,
        to: &Path,
        progress: Progress,
        cancel: &AtomicBool,
    ) -> Result<PathBuf, PrepError> {
        let Uvr { dir, data } = &self.uvr;
        tools::download(data, dir, video, &self.cookies, to, progress, cancel)
    }

    fn separate(
        &self,
        mix: &Path,
        to: &Path,
        progress: Progress,
        cancel: &AtomicBool,
    ) -> Result<(PathBuf, PathBuf), PrepError> {
        let out = to.join("uvr");
        self.uvr.separate(mix, &out, &self.model, progress, cancel)
    }
}

impl Batch {
    /// Prepara `items`, que já devem ter vídeo; antes, baixa as ferramentas e o modelo se faltarem.
    pub fn start(
        uvr: Uvr,
        model: Model,
        cookies: Cookies,
        inbox: PathBuf,
        items: Vec<Item>,
    ) -> Self {
        let real = Real {
            uvr,
            model,
            cookies,
        };
        Self::with(real, inbox, items).0
    }

    fn with(
        tools: impl Tools + Send + 'static,
        inbox: PathBuf,
        items: Vec<Item>,
    ) -> (Self, std::thread::JoinHandle<()>) {
        let entries = items.into_iter().map(|item| Entry {
            item,
            state: State::Waiting,
        });
        let shared = Arc::new(Shared {
            now: Mutex::new(Snapshot {
                entries: entries.collect(),
                report: Report::new(Step::Starting, None),
                running: true,
                failure: None,
            }),
            cancel: AtomicBool::new(false),
        });
        let mine = shared.clone();
        let thread = std::thread::spawn(move || {
            // Mesmo se algo der errado aqui dentro, a interface precisa saber que acabou.
            let _end = End(&mine);
            work(&tools, &inbox, &mine);
        });
        (Self(shared), thread)
    }

    pub fn now(&self) -> Snapshot {
        self.0.now().clone()
    }

    pub fn running(&self) -> bool {
        self.0.now().running
    }

    /// A música em andamento volta a esperar, com o `.txt` intacto.
    pub fn cancel(&self) {
        self.0.cancel.store(true, Relaxed);
    }
}

struct End<'a>(&'a Shared);

impl Drop for End<'_> {
    fn drop(&mut self) {
        self.0.now().running = false;
    }
}

fn work(tools: &impl Tools, inbox: &Path, shared: &Shared) {
    clean_leftovers(inbox);
    let progress = |r: Report| shared.now().report = r;
    if let Err(e) = tools.ready(&progress, &shared.cancel) {
        if e != PrepError::Cancelled {
            shared.now().failure = Some(e);
        }
        return;
    }
    let items: Vec<Item> = shared
        .now()
        .entries
        .iter()
        .map(|e| e.item.clone())
        .collect();
    for (i, item) in items.iter().enumerate() {
        if shared.cancel.load(Relaxed) {
            return;
        }
        progress(Report::new(Step::Starting, None));
        shared.now().entries[i].state = State::Working;
        let state = match process(tools, item, inbox, &progress, &shared.cancel) {
            Ok(()) => State::Done,
            Err(PrepError::Cancelled) => State::Waiting,
            // Uma falha não para as outras.
            Err(e) => State::Failed(e),
        };
        shared.now().entries[i].state = state;
    }
}

fn process(
    tools: &impl Tools,
    item: &Item,
    inbox: &Path,
    progress: Progress,
    cancel: &AtomicBool,
) -> Result<(), PrepError> {
    let target = inbox.with_file_name(&item.name);
    if target.exists() {
        return Err(PrepError::FolderExists);
    }
    let video = item.video.as_deref().unwrap_or_default();
    let work = Work::new(inbox)?;
    let mix = tools.download(video, &work.0, progress, cancel)?;
    let (vocals, instrumental) = tools.separate(&mix, &work.0, progress, cancel)?;
    let ready = work.0.join("pronta");
    std::fs::create_dir(&ready)?;
    let names = ["", " (Vocals)", " (Instrumental)"].map(|s| format!("{}{s}.mp3", item.name));
    for (from, name) in [mix, vocals, instrumental].iter().zip(&names) {
        std::fs::rename(from, ready.join(name))?;
    }
    let raw = std::fs::read(&item.txt)?;
    let text = edit_txt(&raw, &names[0], &names[1], &names[2]);
    std::fs::write(ready.join(format!("{}.txt", item.name)), text)?;
    if cancel.load(Relaxed) {
        return Err(PrepError::Cancelled);
    }
    // A pasta aparece pronta, de uma vez; só então o .txt sai da entrada.
    std::fs::rename(ready, target)?;
    Ok(std::fs::remove_file(&item.txt)?)
}

/// Pasta de trabalho de uma música, apagada no fim.
struct Work(PathBuf);

impl Work {
    fn new(inbox: &Path) -> Result<Self, PrepError> {
        let mut dir = inbox.join(format!("{WORK}{}", std::process::id()));
        for n in 1.. {
            if !dir.exists() {
                break;
            }
            dir = inbox.join(format!("{WORK}{}-{n}", std::process::id()));
        }
        std::fs::create_dir(&dir)?;
        Ok(Self(dir))
    }
}

impl Drop for Work {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

/// Apaga o que sobrou de uma vez em que o programa caiu: só as nossas pastas, pelo nome.
fn clean_leftovers(inbox: &Path) {
    for e in std::fs::read_dir(inbox).into_iter().flatten().flatten() {
        if e.file_name().to_string_lossy().starts_with(WORK) {
            let _ = std::fs::remove_dir_all(e.path());
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::inbox::{self, tests::song};
    use crate::testing::Folder;
    use koq_store::songs::{self, Audio};
    use std::sync::mpsc::{Receiver, channel};

    /// Baixa e separa de mentira. O vídeo `B...` falha; com `hold`, espera para separar.
    #[derive(Default)]
    struct Fake {
        broken: bool,
        hold: Option<Receiver<()>>,
    }

    impl Tools for Fake {
        fn ready(&self, _: Progress, _: &AtomicBool) -> Result<(), PrepError> {
            if self.broken {
                return Err(PrepError::Network("sem rede".into()));
            }
            Ok(())
        }

        fn download(
            &self,
            video: &str,
            to: &Path,
            _: Progress,
            _: &AtomicBool,
        ) -> Result<PathBuf, PrepError> {
            if video.starts_with('B') {
                return Err(PrepError::Download("fora do ar".into()));
            }
            std::fs::write(to.join("mix.mp3"), "m")?;
            Ok(to.join("mix.mp3"))
        }

        fn separate(
            &self,
            _: &Path,
            to: &Path,
            progress: Progress,
            _: &AtomicBool,
        ) -> Result<(PathBuf, PathBuf), PrepError> {
            progress(Report::new(Step::Separating, Some(0.5)));
            if let Some(hold) = &self.hold {
                hold.recv().unwrap();
            }
            let (v, i) = (to.join("v.mp3"), to.join("i.mp3"));
            std::fs::write(&v, "v")?;
            std::fs::write(&i, "i")?;
            Ok((v, i))
        }
    }

    fn inbox_with(d: &Folder, songs: &[(&str, &str)]) -> PathBuf {
        let inbox = d.0.join("Para baixar");
        std::fs::create_dir(&inbox).unwrap();
        for (name, video) in songs {
            std::fs::write(inbox.join(format!("{name}.txt")), song(video)).unwrap();
        }
        inbox
    }

    fn names(dir: &Path) -> Vec<String> {
        let all = std::fs::read_dir(dir).unwrap().flatten();
        let mut all: Vec<_> = all
            .map(|e| e.file_name().to_string_lossy().into_owned())
            .collect();
        all.sort();
        all
    }

    #[test]
    fn good_songs_move_and_failures_stay() {
        let d = Folder::new("batch");
        let inbox = inbox_with(&d, &[("Boa v. 2", "AAAAAAAAAAA"), ("Falha", "BBBBBBBBBBB")]);
        std::fs::create_dir(inbox.join(format!("{WORK}velha"))).unwrap();
        let items = inbox::pending(&inbox);
        let (batch, thread) = Batch::with(Fake::default(), inbox.clone(), items);
        thread.join().unwrap();
        let end = batch.now();
        assert!(!end.running && end.failure.is_none());
        assert_eq!(end.entries[0].state, State::Done);
        let failed = PrepError::Download("fora do ar".into());
        assert_eq!(end.entries[1].state, State::Failed(failed));
        assert_eq!(names(&inbox), ["Falha.txt"]);
        let ready = names(&d.0.join("Boa v. 2"));
        let want = [
            "Boa v. 2 (Instrumental).mp3",
            "Boa v. 2 (Vocals).mp3",
            "Boa v. 2.mp3",
            "Boa v. 2.txt",
        ];
        assert_eq!(ready, want);
        let found = songs::scan(std::slice::from_ref(&d.0));
        assert_eq!((found.len(), found[0].audio), (1, Audio::Split));
    }

    #[test]
    fn cancelling_leaves_everything_as_it_was() {
        let d = Folder::new("batch-cancel");
        let inbox = inbox_with(&d, &[("Boa", "AAAAAAAAAAA"), ("Outra", "CCCCCCCCCCC")]);
        let (go, hold) = channel();
        let fake = Fake {
            hold: Some(hold),
            ..Fake::default()
        };
        let items = inbox::pending(&inbox);
        let (batch, thread) = Batch::with(fake, inbox.clone(), items);
        while batch.now().report.step != Step::Separating {
            std::thread::yield_now();
        }
        assert!(batch.running() && batch.now().entries[0].state == State::Working);
        batch.cancel();
        go.send(()).unwrap();
        thread.join().unwrap();
        let end = batch.now();
        assert!(!end.running && end.entries.iter().all(|e| e.state == State::Waiting));
        assert_eq!(names(&d.0), ["Para baixar"]);
        assert_eq!(names(&inbox), ["Boa.txt", "Outra.txt"]);
        assert_eq!(
            std::fs::read(inbox.join("Boa.txt")).unwrap(),
            song("AAAAAAAAAAA").as_bytes()
        );
    }

    #[test]
    fn without_the_tools_nothing_starts() {
        let d = Folder::new("batch-tools");
        let inbox = inbox_with(&d, &[("Boa", "AAAAAAAAAAA")]);
        let fake = Fake {
            broken: true,
            hold: None,
        };
        let items = inbox::pending(&inbox);
        let (batch, thread) = Batch::with(fake, inbox, items);
        thread.join().unwrap();
        let end = batch.now();
        assert_eq!(end.failure, Some(PrepError::Network("sem rede".into())));
        assert!(!end.running && end.entries[0].state == State::Waiting);
    }
}
