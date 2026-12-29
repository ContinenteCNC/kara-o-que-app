//! Criar músicas a partir do áudio e da letra (o que era o Kara-o-que Studio).

use super::prepare::{self, PrepStep};
use super::{AppError, Problem};
use crate::data::data;
use crate::desk::Sound;
use koq_audio::desk::Tone;
use koq_create::edited::{self, Edited};
use koq_create::project::{self, New, Project, Source, Stage};
use koq_create::studio::criteria::{Criteria, Group, Stage as Redo, items};
use koq_create::studio::curve::{Curve, STEP, levels};
use koq_create::studio::edit::{self, Box as Note, EditError, Type};
use koq_create::studio::notes::{Mark, Sung};
use koq_create::studio::review::{Reason, reasons};
use koq_create::studio::words::{Lang, clean, guess_lang};
use koq_create::work::{self, Doing, MODELS, Queue, Setting, Task};
use koq_create::{CreateError, Model, curve_bytes, read_curve};
use koq_prep::uvr::{Model as Separation, Uvr};
use koq_prep::{inbox, lyrics, tools};
use koq_store::config::Config;
use koq_store::songs;
use std::path::{Path, PathBuf};
use std::sync::OnceLock;
use std::sync::atomic::AtomicBool;

impl From<CreateError> for AppError {
    fn from(e: CreateError) -> Self {
        match e {
            CreateError::MissingText => Problem::CreateText.into(),
            CreateError::MissingAudio => Problem::CreateAudio.into(),
            CreateError::NotAVideo => Problem::NotAVideo.into(),
            CreateError::UnknownLanguage(code) => Problem::LanguageUnknown.with(code),
            CreateError::NoNotes | CreateError::Edit(EditError::Empty) => Problem::NoNotes.into(),
            CreateError::Edit(EditError::Bad(t) | EditError::Overlap(t)) => {
                Problem::BadNotes.with(format!("{t:.2}"))
            }
            CreateError::Edit(EditError::TooMany) => Problem::BadNotes.into(),
            CreateError::Busy => Problem::SongBusy.into(),
            CreateError::Unreadable(d) => Problem::MusicUnreadable.with(d),
            CreateError::UvrMissing => Problem::UvrMissing.into(),
            CreateError::Network(d) => Problem::AnalysisFailed.with(d),
            CreateError::Prep(e) => prepare::problem(e),
            CreateError::Storage(d) => Problem::Storage.with(d),
        }
    }
}

fn criteria_of(c: &Config) -> Criteria {
    c.get("create", "criteria").unwrap_or_default()
}

fn queue() -> &'static Queue {
    static QUEUE: OnceLock<Queue> = OnceLock::new();
    QUEUE.get_or_init(|| {
        Queue::new(|| {
            let d = data().map_err(|e| CreateError::Storage(format!("{e:?}")))?;
            let uvr = koq_platform::uvr_folder(d.config.get("uvr", "dir"));
            Ok(Setting {
                data: d.dir.clone(),
                uvr: uvr.map(|dir| Uvr {
                    dir,
                    data: d.dir.clone(),
                }),
                separation: Separation::chosen(&d.config),
                cookies: prepare::cookies(&d.config),
                criteria: criteria_of(&d.config),
                busy: prepare::preparing,
            })
        })
    })
}

/// Há música sendo analisada ou esperando.
#[flutter_rust_bridge::frb(sync)]
pub fn creating() -> bool {
    queue().running()
}

/// Baixando ou separando: outra separação ao mesmo tempo não cabe na placa de vídeo.
pub(crate) fn separating() -> bool {
    queue().separating()
}

fn shown(p: &Path) -> String {
    p.to_string_lossy().into_owned()
}

/// Abre uma música criada aqui; só as que estão nas pastas de músicas.
fn project(dir: &str) -> Result<Project, AppError> {
    let dir = Path::new(dir);
    let roots = songs::folders(&data()?.config);
    if !roots.iter().any(|r| dir.parent() == Some(r)) {
        return Err(Problem::Storage.with(shown(dir)));
    }
    Ok(Project::open(dir)?)
}

/// Para mudar: a análise em andamento gravaria por cima.
fn free(dir: &str) -> Result<Project, AppError> {
    if queue().now(Path::new(dir)).is_some() {
        return Err(Problem::SongBusy.into());
    }
    project(dir)
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CreateStage {
    New,
    /// Falta conferir a letra completa.
    Lyrics,
    /// Já dá para cantar.
    Ready,
}

pub struct CreateCard {
    pub dir: String,
    pub title: String,
    pub artist: String,
    pub stage: CreateStage,
    /// Feita com critérios ou modelo diferentes dos de agora.
    pub outdated: bool,
    /// Tem notas corrigidas à mão.
    pub corrected: bool,
}

pub struct CreateHome {
    /// Sem o UVR só dá para usar a voz já separada.
    pub uvr: bool,
    /// Bytes que cada rede ainda vai baixar (0 = já está aqui).
    pub english_bytes: u64,
    pub portuguese_bytes: u64,
    pub order_bytes: u64,
    pub songs: Vec<CreateCard>,
    /// Critérios fora do padrão.
    pub changed_criteria: u32,
    pub notice_seen: bool,
}

fn place() -> Result<(PathBuf, Vec<PathBuf>, Criteria, String), AppError> {
    let d = data()?;
    let model = Separation::chosen(&d.config).name;
    let roots = songs::folders(&d.config);
    Ok((d.dir.clone(), roots, criteria_of(&d.config), model))
}

pub fn create_home() -> Result<CreateHome, AppError> {
    let (dir, roots, c, model) = place()?;
    let models = dir.join(MODELS);
    let missing = |m: Model| if m.ready(&models) { 0 } else { m.bytes() };
    let songs = project::list(&roots).into_iter().map(|p| CreateCard {
        dir: shown(&p.dir),
        outdated: p.info.stage == Stage::Ready && p.outdated(&c, &model).any(),
        corrected: p.corrected(),
        stage: stage(p.info.stage),
        title: p.info.title,
        artist: p.info.artist,
    });
    let changed = items().into_iter();
    let changed = changed.filter(|i| c.get(i.key) != Some(i.default));
    let chosen = data()?.config.get("uvr", "dir");
    Ok(CreateHome {
        uvr: koq_platform::uvr_folder(chosen).is_some(),
        english_bytes: missing(Model::English),
        portuguese_bytes: missing(Model::Portuguese),
        order_bytes: missing(Model::Whisper),
        songs: songs.collect(),
        changed_criteria: changed.count() as u32,
        notice_seen: prepare::notice_seen(),
    })
}

fn stage(s: Stage) -> CreateStage {
    match s {
        Stage::New => CreateStage::New,
        Stage::Lyrics => CreateStage::Lyrics,
        Stage::Ready => CreateStage::Ready,
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CreateStep {
    Queued,
    /// Baixar e separar: ver `CreateRow::prep`.
    Preparing,
    /// Baixando a rede que encaixa a letra.
    AlignerModel,
    /// Baixando o Whisper, que descobre a ordem.
    OrderModel,
    Opening,
    Language,
    Listening,
    Aligning,
    Pitch,
    Notes,
}

pub struct CreateRow {
    pub dir: String,
    /// `None` = falhou (`error`).
    pub step: Option<CreateStep>,
    pub prep: Option<PrepStep>,
    pub done: Option<f64>,
    pub seconds_left: Option<f64>,
    /// Há quanto tempo está nesta etapa.
    pub seconds: f64,
    pub error: Option<AppError>,
}

/// As que andam, esperam ou falharam. As que terminaram bem saem daqui.
#[flutter_rust_bridge::frb(sync)]
pub fn create_status() -> Vec<CreateRow> {
    let rows = queue().rows().into_iter().map(|(dir, now)| {
        let dir = shown(&dir);
        match now {
            Err(e) => CreateRow {
                dir,
                step: None,
                prep: None,
                done: None,
                seconds_left: None,
                seconds: 0.0,
                error: Some(e.into()),
            },
            Ok(now) => {
                let (step, prep) = match now.doing {
                    Doing::Queued => (CreateStep::Queued, None),
                    Doing::Prep(s) => (CreateStep::Preparing, Some(prepare::step(s))),
                    Doing::Model(Model::Whisper) => (CreateStep::OrderModel, None),
                    Doing::Model(_) => (CreateStep::AlignerModel, None),
                    Doing::Opening => (CreateStep::Opening, None),
                    Doing::Language => (CreateStep::Language, None),
                    Doing::Listening => (CreateStep::Listening, None),
                    Doing::Aligning => (CreateStep::Aligning, None),
                    Doing::Pitch => (CreateStep::Pitch, None),
                    Doing::Notes => (CreateStep::Notes, None),
                };
                CreateRow {
                    dir,
                    step: Some(step),
                    prep,
                    done: now.done,
                    seconds_left: now.left,
                    seconds: now.since.elapsed().as_secs_f64(),
                    error: None,
                }
            }
        }
    });
    rows.collect()
}

pub struct FoundLyrics {
    pub text: String,
    pub artist: String,
    pub title: String,
    pub album: String,
    pub seconds: f64,
    /// A duração bate com a do áudio.
    pub same_length: bool,
}

/// Procura a letra no LRCLIB: manda só o artista, o título e a duração. `None` = o site não tem.
pub fn find_lyrics(
    artist: String,
    title: String,
    seconds: Option<f64>,
) -> Result<Option<FoundLyrics>, AppError> {
    let found = lyrics::search(&artist, &title, seconds).map_err(prepare::problem)?;
    Ok(found.map(|l| FoundLyrics {
        text: l.text,
        artist: l.artist,
        title: l.title,
        album: l.album,
        seconds: l.seconds,
        same_length: l.same_length,
    }))
}

pub struct VideoInfo {
    pub video_title: String,
    pub title: String,
    pub artist: String,
    pub seconds: f64,
}

/// Lê título, artista e duração de um vídeo do YouTube.
pub fn read_video(link: String) -> Result<VideoInfo, AppError> {
    let video = inbox::video_id(link.trim()).ok_or(Problem::NotAVideo)?;
    let dir = data()?.dir.clone();
    let go = AtomicBool::new(false);
    tools::install(&dir, &|_| (), &go).map_err(prepare::problem)?;
    let a = tools::about(&dir, &video, &go).map_err(prepare::problem)?;
    Ok(VideoInfo {
        video_title: a.video_title,
        title: a.title,
        artist: a.artist,
        seconds: a.seconds,
    })
}

/// Duração de um áudio escolhido (s); `None` = não dá para ler.
pub fn audio_seconds(file: String) -> Option<f64> {
    koq_media::decode::duration(Path::new(&file))
}

/// "pt", "en" ou `None` = a letra não diz.
#[flutter_rust_bridge::frb(sync)]
pub fn guess_language(lyrics: String) -> Option<String> {
    guess_lang(&lyrics).map(|l| l.code().to_owned())
}

pub struct NewSong {
    pub title: String,
    pub artist: String,
    /// "pt", "en" ou `None` = descobrir.
    pub language: Option<String>,
    pub lyrics: String,
    pub check_order: bool,
    pub video: Option<String>,
    pub music: Option<String>,
    pub vocals: Option<String>,
    pub instrumental: Option<String>,
    /// Artista e título de onde a letra veio, se foi do LRCLIB.
    pub lyrics_artist: Option<String>,
    pub lyrics_title: Option<String>,
}

/// Cria a pasta e põe na fila. Devolve a pasta.
pub fn create_song(new: NewSong) -> Result<String, AppError> {
    let (_, roots, ..) = place()?;
    let path = |p: Option<String>| p.map(PathBuf::from);
    if new.vocals.is_none() && !create_uvr()? {
        return Err(Problem::UvrMissing.into());
    }
    let listen = new.check_order;
    let source = new.lyrics_artist.zip(new.lyrics_title);
    let p = Project::create(
        &roots[0],
        New {
            title: new.title,
            artist: new.artist,
            lang: new.language.as_deref().and_then(Lang::from_code),
            lyrics: new.lyrics,
            check_order: listen,
            video: new.video,
            music: path(new.music),
            vocals: path(new.vocals),
            instrumental: path(new.instrumental),
            source: source.map(|(artist, title)| Source { artist, title }),
        },
    )?;
    let task = if listen { Task::Listen } else { Task::Analyse };
    queue().add(&p.dir, task)?;
    Ok(shown(&p.dir))
}

fn create_uvr() -> Result<bool, AppError> {
    let chosen = data()?.config.get("uvr", "dir");
    Ok(koq_platform::uvr_folder(chosen).is_some())
}

/// Um valor que mudou desde que a música foi feita.
pub struct Changed {
    pub key: String,
    pub was: f64,
    pub now: f64,
}

pub struct CreateSong {
    pub dir: String,
    /// O `.txt`, para abrir a música em Cantar.
    pub txt: String,
    pub title: String,
    pub artist: String,
    pub stage: CreateStage,
    pub language: Option<String>,
    /// O idioma foi descoberto, não escolhido.
    pub language_auto: bool,
    /// O que a pessoa colou.
    pub written: String,
    /// A letra completa, para conferir.
    pub lyrics: String,
    /// Artista e título de onde a letra veio.
    pub lyrics_from: Option<String>,
    /// A voz ou a letra parecem ser deste outro idioma.
    pub other_language: Option<String>,
    /// Separação de antes e de agora.
    pub old_model: Option<String>,
    pub new_model: Option<String>,
    pub changed_lyrics: Vec<Changed>,
    pub changed_notes: Vec<Changed>,
    pub new_rules: bool,
    /// Correções que passaram para a última análise, e notas novas que saíram por causa delas.
    pub kept: Option<u32>,
    pub dropped: Option<u32>,
    pub corrected: bool,
    /// Dá para separar de novo: tem a música ou o vídeo.
    pub can_separate: bool,
}

pub fn created_song(dir: String) -> Result<CreateSong, AppError> {
    let p = project(&dir)?;
    let (_, _, c, model) = place()?;
    let old = p.outdated(&c, &model);
    let (old_model, new_model) = old.model.unzip();
    let changed = |all: Vec<(&'static str, f64, f64)>| {
        let all = all.into_iter().map(|(key, was, now)| Changed {
            key: key.to_owned(),
            was,
            now,
        });
        all.collect()
    };
    Ok(CreateSong {
        txt: shown(&p.txt()),
        stage: stage(p.info.stage),
        language: p.info.lang.map(|l| l.code().to_owned()),
        language_auto: p.info.lang_auto,
        lyrics_from: (p.info.source.as_ref()).map(|s| format!("{} - {}", s.artist, s.title)),
        other_language: p.other_language(),
        old_model,
        new_model,
        changed_lyrics: changed(old.lyrics),
        changed_notes: changed(old.notes),
        new_rules: old.rules,
        kept: p.info.carried.map(|c| c.0 as u32),
        dropped: p.info.carried.map(|c| c.1 as u32),
        corrected: p.corrected(),
        can_separate: p.info.audio.music.is_some() || p.info.video.is_some(),
        title: p.info.title,
        artist: p.info.artist,
        written: p.info.written,
        lyrics: p.info.lyrics,
        dir,
    })
}

/// Faz as notas com esta letra completa, uma frase por linha. `None` = fica a letra ou o idioma de antes.
pub fn analyse_song(
    dir: String,
    lyrics: Option<String>,
    language: Option<String>,
) -> Result<(), AppError> {
    let mut p = free(&dir)?;
    if let Some(text) = lyrics {
        let lines = clean(&text);
        if lines.is_empty() {
            return Err(Problem::CreateText.into());
        }
        p.info.lyrics = lines.join("\n");
    }
    if let Some(l) = language.as_deref().and_then(Lang::from_code) {
        p.info.lang = Some(l);
        p.info.lang_auto = false;
    }
    p.save()?;
    Ok(queue().add(&p.dir, Task::Analyse)?)
}

/// Ouve de novo para propor a ordem da letra. Com `written`, a letra colada também muda.
pub fn listen_song(dir: String, written: Option<String>) -> Result<(), AppError> {
    let mut p = free(&dir)?;
    if let Some(text) = written {
        if clean(&text).is_empty() {
            return Err(Problem::CreateText.into());
        }
        p.info.written = text;
        p.save()?;
    }
    Ok(queue().add(&p.dir, Task::Listen)?)
}

/// Separa a voz de novo, com o modelo de agora, e refaz as notas.
pub fn separate_song(dir: String) -> Result<(), AppError> {
    let p = free(&dir)?;
    if !create_uvr()? {
        return Err(Problem::UvrMissing.into());
    }
    Ok(queue().add(&p.dir, Task::Separate)?)
}

/// Põe na fila todas as prontas que ficaram desatualizadas. Devolve quantas.
pub fn redo_outdated() -> Result<u32, AppError> {
    let (_, roots, c, model) = place()?;
    let uvr = create_uvr()?;
    let mut count = 0;
    for p in project::list(&roots) {
        let old = p.outdated(&c, &model);
        if p.info.stage != Stage::Ready || !old.any() {
            continue;
        }
        let again = p.info.audio.music.is_some() || p.info.video.is_some();
        let task = if old.model.is_some() && uvr && again {
            Task::Separate
        } else if old.rules || !old.notes.is_empty() {
            Task::Analyse
        } else {
            // Só a proposta da letra mudou: refazê-la pediria para a pessoa conferir tudo de novo.
            continue;
        };
        count += u32::from(queue().add(&p.dir, task).is_ok());
    }
    Ok(count)
}

/// Tira da fila ou para no meio.
#[flutter_rust_bridge::frb(sync)]
pub fn stop_creating(dir: String) {
    queue().stop(Path::new(&dir));
}

/// Para tudo, para fechar o programa.
#[flutter_rust_bridge::frb(sync)]
pub fn stop_all_creating() {
    queue().clear();
    for (dir, now) in queue().rows() {
        if now.is_ok() {
            queue().stop(&dir);
        }
    }
}

/// Apaga uma música que nunca ficou pronta. `false` = já tem `.txt`: nada muda.
pub fn discard_song(dir: String) -> Result<bool, AppError> {
    let p = free(&dir)?;
    queue().forget(&p.dir);
    Ok(p.discard()?)
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CriterionGroup {
    Order,
    Syllables,
    Align,
    Pitch,
    Edges,
    Height,
    Split,
    Vibrato,
    Repeats,
    Slides,
    Fill,
    Octave,
    File,
    Review,
}

pub struct Criterion {
    pub key: String,
    pub group: CriterionGroup,
    /// Muda a letra proposta (senão, as notas).
    pub lyrics: bool,
    /// Liga e desliga: 0 ou 1.
    pub switch_: bool,
    pub value: f64,
    pub default_: f64,
    pub min: f64,
    pub max: f64,
    pub step: f64,
}

pub fn create_criteria() -> Result<Vec<Criterion>, AppError> {
    let c = criteria_of(&data()?.config);
    let all = items().into_iter().map(|i| Criterion {
        key: i.key.to_owned(),
        group: match i.group {
            Group::Order => CriterionGroup::Order,
            Group::Syllables => CriterionGroup::Syllables,
            Group::Align => CriterionGroup::Align,
            Group::Pitch => CriterionGroup::Pitch,
            Group::Edges => CriterionGroup::Edges,
            Group::Height => CriterionGroup::Height,
            Group::Split => CriterionGroup::Split,
            Group::Vibrato => CriterionGroup::Vibrato,
            Group::Repeats => CriterionGroup::Repeats,
            Group::Slides => CriterionGroup::Slides,
            Group::Fill => CriterionGroup::Fill,
            Group::Octave => CriterionGroup::Octave,
            Group::File => CriterionGroup::File,
            Group::Review => CriterionGroup::Review,
        },
        lyrics: i.stage == Redo::Lyrics,
        switch_: i.switch,
        value: c.get(i.key).unwrap_or(i.default),
        default_: i.default,
        min: i.min,
        max: i.max,
        step: i.step,
    });
    Ok(all.collect())
}

/// `false` = fora da faixa: nada muda.
pub fn set_criterion(key: String, value: f64) -> Result<bool, AppError> {
    let mut d = data()?;
    let mut c = criteria_of(&d.config);
    let ok = c.set(&key, value);
    if ok {
        d.config.set("create", "criteria", c)?;
    }
    Ok(ok)
}

pub fn reset_criteria() -> Result<(), AppError> {
    Ok(data()?
        .config
        .set("create", "criteria", Criteria::default())?)
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum BoxKind {
    Normal,
    Golden,
    Freestyle,
    Rap,
}

/// Uma nota no editor.
#[derive(Clone, Debug, PartialEq)]
pub struct NoteBox {
    pub start: f64,
    pub end: f64,
    /// Semitons, 0 = C4.
    pub pitch: i32,
    /// Sílaba; "~" continua a anterior.
    pub text: String,
    pub kind: BoxKind,
    pub word_end: bool,
    pub line_start: bool,
}

impl From<Note> for NoteBox {
    fn from(n: Note) -> Self {
        Self {
            start: n.start,
            end: n.end,
            pitch: n.pitch,
            text: n.text,
            kind: match n.kind {
                Type::Normal => BoxKind::Normal,
                Type::Golden => BoxKind::Golden,
                Type::Freestyle => BoxKind::Freestyle,
                Type::Rap => BoxKind::Rap,
            },
            word_end: n.word_end,
            line_start: n.line_start,
        }
    }
}

impl From<NoteBox> for Note {
    fn from(n: NoteBox) -> Self {
        Self {
            start: n.start,
            end: n.end,
            pitch: n.pitch,
            text: n.text,
            kind: match n.kind {
                BoxKind::Normal => Type::Normal,
                BoxKind::Golden => Type::Golden,
                BoxKind::Freestyle => Type::Freestyle,
                BoxKind::Rap => Type::Rap,
            },
            word_end: n.word_end,
            line_start: n.line_start,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum DoubtReason {
    /// A altura não veio da curva.
    Guessed,
    /// O encaixe da letra ficou incerto.
    Placement,
    /// A oitava foi corrigida.
    Octave,
    /// Pouca afinação na sílaba.
    Unsure,
}

/// Uma sílaba para conferir.
pub struct Doubt {
    pub syllable: u32,
    pub text: String,
    pub start: f64,
    pub end: f64,
    pub reasons: Vec<DoubtReason>,
    /// Alturas possíveis, se a mesma sílaba noutra repetição ficou diferente.
    pub options: Vec<i32>,
    /// A da outra repetição.
    pub repeat: Option<i32>,
    pub chosen: Option<i32>,
}

/// O que a análise reconheceu num trecho.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Recognised {
    Steady,
    Ramp,
    Vibrato,
    Gap,
    Outside,
    SlideIn,
    SlideOut,
    Slide,
    Melisma,
    NoPitch,
    Borrowed,
}

pub struct RecognisedPart {
    pub start: f64,
    pub end: f64,
    pub what: Recognised,
}

/// Uma linha que tem a mesma melodia de outras.
pub struct MelodyLine {
    pub start: f64,
    pub end: f64,
    /// 1, 2...: linhas com o mesmo número são gêmeas.
    pub group: u32,
    /// Notas trocadas pela votação entre elas.
    pub voted: u32,
}

pub struct EditorData {
    /// Segundos entre dois pontos da curva.
    pub step: f64,
    /// NaN = sem altura.
    pub pitch: Vec<f32>,
    /// Certeza de cada ponto, de 0 a 1.
    pub sure: Vec<f32>,
    /// Certeza mínima para o ponto entrar na altura.
    pub min_sure: f64,
    /// Volume da voz em dB.
    pub level_db: Vec<f32>,
    pub gate_db: f64,
    /// As notas do programa, com as alturas escolhidas.
    pub program: Vec<NoteBox>,
    /// As corrigidas à mão, se houver.
    pub hand: Option<Vec<NoteBox>>,
    pub doubts: Vec<Doubt>,
    pub recognised: Vec<RecognisedPart>,
    pub melodies: Vec<MelodyLine>,
    /// Onde a pessoa parou.
    pub needle: f64,
    pub has_music: bool,
    /// O som é o da voz separada; senão, é a música inteira, sem curva.
    pub has_voice: bool,
    /// Música de fora: as notas "do programa" são as do `.txt` original, que não muda.
    pub outside: bool,
    /// Por que não há som, se não abriu.
    pub silent: Option<AppError>,
}

/// Picos (0 a 1) da voz e dos instrumentos em pedaços iguais, na mesma escala.
pub struct EditorWave {
    pub seconds: f64,
    pub voice: Vec<f32>,
    pub music: Vec<f32>,
}

pub struct EditorNow {
    pub t: f64,
    pub playing: bool,
    pub lost: bool,
}

/// O editor de notas de uma música, com o som ligado.
#[flutter_rust_bridge::frb(opaque)]
pub struct Editor {
    of: Of,
    sound: Result<Sound, AppError>,
}

/// De quem são as notas.
#[derive(Clone)]
enum Of {
    /// Pasta de uma criada aqui.
    Created(String),
    /// Uma do USDB ou trazida por `.txt`.
    Outside(Edited),
}

/// A curva da voz de uma música de fora: feita uma vez e guardada na pasta de dados.
fn outside_curve(
    voice: Option<&Path>,
    mix: Option<&Path>,
    c: &Criteria,
) -> Result<Curve, AppError> {
    let Some(voice) = voice else {
        // Numa música inteira a rede ouviria os instrumentos: só o volume, que diz o tamanho dela.
        let level = mix.map_or(Ok(Vec::new()), |m| work::voice(m).map(|x| levels(&x, c)))?;
        return Ok(Curve {
            level,
            ..Curve::default()
        });
    };
    let dir = data()?.dir.join("cache").join("curvas");
    let kept = koq_media::cache::key(voice, "curva 1").map(|k| dir.join(format!("{k}.bin")));
    if let Some(curve) = kept.as_ref().and_then(|k| read_curve(k).ok()) {
        return Ok(curve);
    }
    let curve = Curve::read(&work::voice(voice)?, c);
    if let Some(kept) = kept {
        // Só poupa tempo na próxima vez.
        let _ = std::fs::create_dir_all(&dir);
        let _ = koq_create::save(&kept, &curve_bytes(&curve));
    }
    Ok(curve)
}

/// Muitos `.txt` estão uma ou mais oitavas fora da voz: leva a curva para perto das notas.
fn near_the_notes(curve: &mut Curve, notes: &[Note], min_sure: f64) {
    let t = &mut curve.main;
    let mut away: Vec<f64> = Vec::new();
    for n in notes {
        let from = (n.start / STEP) as usize;
        for i in from..((n.end / STEP) as usize).min(t.pitch.len()) {
            if t.conf[i] >= min_sure && t.pitch[i].is_finite() {
                away.push(t.pitch[i] - f64::from(n.pitch));
            }
        }
    }
    if away.is_empty() {
        return;
    }
    let half = away.len() / 2;
    let middle = *away.select_nth_unstable_by(half, f64::total_cmp).1;
    let octaves = 12.0 * (middle / 12.0).round();
    t.pitch.iter_mut().for_each(|p| *p -= octaves);
}

fn db(level: f64) -> f64 {
    20.0 * level.max(1e-6).log10()
}

fn tones(notes: &[Note]) -> Vec<Tone> {
    let sung = notes
        .iter()
        .filter(|n| matches!(n.kind, Type::Normal | Type::Golden) && n.end > n.start);
    let mut all: Vec<Tone> = sung
        .map(|n| Tone {
            start: n.start,
            end: n.end,
            hz: koq_media::instrument::hz(n.pitch),
        })
        .collect();
    all.sort_by(|a, b| a.start.total_cmp(&b.start));
    for i in 1..all.len() {
        all[i - 1].end = all[i - 1].end.min(all[i].start);
    }
    all
}

impl Editor {
    pub fn open(dir: String) -> Result<Editor, AppError> {
        let p = project(&dir)?;
        let voice = p.file(p.info.audio.vocals.as_ref());
        let music = p.file(p.info.audio.instrumental.as_ref());
        let sound = voice
            .ok_or(AppError::from(Problem::VoiceMissing))
            .and_then(|v| Sound::open(&v, music.as_deref(), p.needle()));
        Ok(Editor {
            of: Of::Created(dir),
            sound,
        })
    }

    /// Só para ouvir uma criada aqui, antes de as notas existirem: a voz com os instrumentos ou, sem a separação, a
    /// música inteira. `MusicMissing` = ainda não há áudio.
    pub fn listen(dir: String) -> Result<Editor, AppError> {
        let p = project(&dir)?;
        let audio = &p.info.audio;
        let [voice, rest, mix] =
            [&audio.vocals, &audio.instrumental, &audio.music].map(|f| p.file(f.as_ref()));
        let (first, second) = match (voice, rest, mix) {
            (Some(v), Some(i), _) => (v, Some(i)),
            (_, _, Some(m)) => (m, None),
            (Some(v), None, None) => (v, None),
            _ => return Err(Problem::MusicMissing.into()),
        };
        let sound = Sound::open(&first, second.as_deref(), 0.0)?;
        sound.volumes(1.0, 1.0, 0.0);
        Ok(Editor {
            of: Of::Created(dir),
            sound: Ok(sound),
        })
    }

    /// Uma música que não foi criada aqui, pelo original ou pela versão editada. O original nunca muda.
    /// `mark` vai no fim do título da versão editada, se ela ainda não existe.
    pub fn open_txt(txt: String, mark: String) -> Result<Editor, AppError> {
        let path = Path::new(&txt);
        let roots = songs::folders(&data()?.config);
        if !roots.iter().any(|r| path.starts_with(r)) {
            return Err(Problem::Storage.with(txt));
        }
        let e = Edited::of(path, &mark)?;
        let files = e.files(&e.original()?);
        let (first, second) = match (&files.vocals, &files.instrumental, &files.mix) {
            (Some(v), i, _) => (v, i.as_deref()),
            (None, _, Some(m)) | (None, Some(m), None) => (m, None),
            _ => return Err(Problem::MusicMissing.into()),
        };
        let sound = Sound::open(first, second, e.needle());
        Ok(Editor {
            of: Of::Outside(e),
            sound,
        })
    }

    pub fn data(&self) -> Result<EditorData, AppError> {
        let dir = match &self.of {
            Of::Created(dir) => dir,
            Of::Outside(e) => return self.outside(e),
        };
        let p = project(dir)?;
        let (a, curve) = (p.analysis()?, p.curve()?);
        let c = p.info.made_with.clone().unwrap_or_default();
        let (program, hand) = (p.program(&a), p.hand()?);
        if let Ok(s) = &self.sound {
            s.tones(tones(hand.as_ref().unwrap_or(&program)));
        }
        let doubts = a.sung.iter().enumerate().filter_map(|(i, s)| {
            let why = reasons(s, &c);
            let option = a.options.iter().find(|o| o.syllable == i);
            let chosen = p.info.choices.get(&i).copied();
            (!why.is_empty() || option.is_some()).then(|| Doubt {
                syllable: i as u32,
                text: s.syl.text.clone(),
                start: s.parts.first().map_or(s.syl.start, |p| p.start),
                end: s.end,
                reasons: why.into_iter().map(reason).collect(),
                options: option.map_or(Vec::new(), |o| o.pitches.clone()),
                repeat: option.map(|o| o.repeat),
                chosen,
            })
        });
        let marks = a.sung.iter().flat_map(|s| &s.marks);
        let marks = marks.map(|(start, end, m)| RecognisedPart {
            start: *start,
            end: *end,
            what: recognised(*m),
        });
        Ok(EditorData {
            step: STEP,
            pitch: curve.main.pitch.iter().map(|p| *p as f32).collect(),
            sure: curve.main.conf.iter().map(|p| *p as f32).collect(),
            min_sure: c.conf,
            level_db: curve.level.iter().map(|l| db(*l) as f32).collect(),
            gate_db: db(curve.gate),
            doubts: doubts.collect(),
            recognised: marks.collect(),
            melodies: melodies(&a.sung),
            program: program.into_iter().map(NoteBox::from).collect(),
            hand: hand.map(|h| h.into_iter().map(NoteBox::from).collect()),
            needle: p.needle(),
            has_music: p.info.audio.instrumental.is_some(),
            has_voice: true,
            outside: false,
            silent: self.sound.as_ref().err().cloned(),
        })
    }

    fn outside(&self, e: &Edited) -> Result<EditorData, AppError> {
        let song = e.original()?;
        let files = e.files(&song);
        let (program, hand) = (edited::boxes(&song), e.hand()?);
        if let Ok(s) = &self.sound {
            s.tones(tones(hand.as_ref().unwrap_or(&program)));
        }
        let c = Criteria::default();
        let mix = files.mix.as_deref().or(files.instrumental.as_deref());
        let mut curve = outside_curve(files.vocals.as_deref(), mix, &c)?;
        near_the_notes(&mut curve, &program, c.conf);
        // As últimas notas podem passar do fim do áudio.
        let end = program.last().map_or(0.0, |n| n.end + 1.0);
        let points = curve.level.len().max((end / STEP) as usize);
        curve.level.resize(points, 0.0);
        let boxes = |all: Vec<Note>| all.into_iter().map(NoteBox::from).collect::<Vec<_>>();
        Ok(EditorData {
            step: STEP,
            pitch: curve.main.pitch.iter().map(|p| *p as f32).collect(),
            sure: curve.main.conf.iter().map(|p| *p as f32).collect(),
            min_sure: c.conf,
            level_db: curve.level.iter().map(|l| db(*l) as f32).collect(),
            gate_db: db(curve.gate),
            doubts: Vec::new(),
            recognised: Vec::new(),
            melodies: Vec::new(),
            program: boxes(program),
            hand: hand.map(boxes),
            needle: e.needle(),
            has_music: files.vocals.is_some() && files.instrumental.is_some(),
            has_voice: files.vocals.is_some(),
            outside: true,
            silent: self.sound.as_ref().err().cloned(),
        })
    }

    /// Para desenhar a música inteira numa barra; `None` = sem som.
    pub fn wave(&self) -> Option<EditorWave> {
        let s = self.sound.as_ref().ok()?;
        let [voice, music] = s.waves.clone();
        Some(EditorWave {
            seconds: s.seconds,
            voice,
            music,
        })
    }

    /// Guarda as notas e refaz o `.txt`. `None` = voltar às do programa.
    pub fn save(&self, notes: Option<Vec<NoteBox>>) -> Result<(), AppError> {
        let notes: Option<Vec<Note>> = notes.map(|n| n.into_iter().map(Note::from).collect());
        let dir = match &self.of {
            Of::Created(dir) => dir,
            Of::Outside(e) => return Ok(e.clone().save_hand(notes.as_deref())?),
        };
        let mut p = free(dir)?;
        let same = |n: &Vec<Note>| {
            let program = p.analysis().map(|a| p.program(&a));
            program.is_ok_and(|p| {
                let (mine, theirs) = edit::diff(&p, n);
                mine.is_empty() && theirs.is_empty()
            })
        };
        // Desfazer tudo é o mesmo que não ter corrigido nada.
        let notes = notes.filter(|n| !same(n));
        Ok(p.save_hand(notes.as_deref())?)
    }

    /// Escolhe a altura de uma sílaba em dúvida; `None` volta à do programa.
    pub fn choose(&self, syllable: u32, pitch: Option<i32>) -> Result<(), AppError> {
        match &self.of {
            Of::Created(dir) => Ok(free(dir)?.choose(syllable as usize, pitch)?),
            // Sem análise não há dúvidas para escolher.
            Of::Outside(_) => Ok(()),
        }
    }

    /// As notas que soam, enquanto a pessoa ainda mexe nelas.
    #[flutter_rust_bridge::frb(sync)]
    pub fn hear(&self, notes: Vec<NoteBox>) {
        if let Ok(s) = &self.sound {
            let notes: Vec<Note> = notes.into_iter().map(Note::from).collect();
            s.tones(tones(&notes));
        }
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn play(&self) {
        if let Ok(s) = &self.sound {
            s.play();
        }
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn pause(&self) {
        if let Ok(s) = &self.sound {
            s.pause();
        }
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn seek(&self, t: f64) {
        if let Ok(s) = &self.sound {
            s.seek(t);
        }
    }

    /// De 0,1 a 3 (1 = normal), sem mudar a altura.
    #[flutter_rust_bridge::frb(sync)]
    pub fn set_speed(&self, speed: f64) {
        if let Ok(s) = &self.sound {
            s.speed(speed);
        }
    }

    /// De 0 a 1.
    #[flutter_rust_bridge::frb(sync)]
    pub fn set_volumes(&self, voice: f64, music: f64, notes: f64) {
        if let Ok(s) = &self.sound {
            s.volumes(voice, music, notes);
        }
    }

    /// `None` = sem som.
    #[flutter_rust_bridge::frb(sync)]
    pub fn now(&self) -> Option<EditorNow> {
        let h = self.sound.as_ref().ok()?.now();
        Some(EditorNow {
            t: h.t,
            playing: h.playing,
            lost: h.lost,
        })
    }

    /// Onde a pessoa parou, para a próxima vez.
    pub fn keep_needle(&self, t: f64) -> Result<(), AppError> {
        match &self.of {
            Of::Created(dir) => Ok(project(dir)?.keep_needle(t)?),
            Of::Outside(e) => Ok(e.keep_needle(t)?),
        }
    }
}

fn melodies(sung: &[Sung]) -> Vec<MelodyLine> {
    let lines = sung.chunk_by(|a, b| a.syl.line == b.syl.line);
    let twins = lines.filter(|l| l[0].melody > 0);
    twins
        .map(|l| MelodyLine {
            start: l[0].syl.start,
            end: l[l.len() - 1].end,
            group: l[0].melody as u32,
            voted: l.iter().map(|s| s.voted as u32).sum(),
        })
        .collect()
}

/// O que a pessoa deixou ligado no editor (texto da interface).
pub fn editor_options() -> Option<String> {
    data().ok()?.config.get("create", "editor")
}

pub fn keep_editor_options(options: String) -> Result<(), AppError> {
    Ok(data()?.config.set("create", "editor", options)?)
}

fn reason(r: Reason) -> DoubtReason {
    match r {
        Reason::Borrowed(_) => DoubtReason::Guessed,
        Reason::Align => DoubtReason::Placement,
        Reason::Octave => DoubtReason::Octave,
        Reason::Weak => DoubtReason::Unsure,
    }
}

fn recognised(m: Mark) -> Recognised {
    match m {
        Mark::Steady => Recognised::Steady,
        Mark::Ramp => Recognised::Ramp,
        Mark::Vibrato => Recognised::Vibrato,
        Mark::Gap => Recognised::Gap,
        Mark::Outside => Recognised::Outside,
        Mark::SlideIn => Recognised::SlideIn,
        Mark::SlideOut => Recognised::SlideOut,
        Mark::Slide => Recognised::Slide,
        Mark::Melisma => Recognised::Melisma,
        Mark::NoPitch => Recognised::NoPitch,
        Mark::Borrowed => Recognised::Borrowed,
    }
}
