//! Adicionar músicas: o `.txt` do USDB na pasta de entrada, e o programa baixa e separa a voz.

use super::{AppError, Problem};
use crate::data::{data, lock};
use koq_prep::batch::{Batch, State};
use koq_prep::inbox::{self, Refusal};
use koq_prep::tools::Cookies;
use koq_prep::uvr::{Method, Model, Uvr};
use koq_prep::{PrepError, Step};
use koq_store::songs;
use std::path::PathBuf;
use std::sync::Mutex;

/// A última lista preparada; continua aqui depois do fim, para mostrar o resultado.
static BATCH: Mutex<Option<Batch>> = Mutex::new(None);

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum InboxIssue {
    /// Não é um `.txt` do UltraStar que dê para cantar.
    NotASong,
    /// Sem link do YouTube na tag `#VIDEO`.
    NoVideo,
    /// Já existe uma pasta de música com esse nome.
    FolderExists,
}

pub struct InboxSong {
    pub txt: String,
    pub artist: String,
    pub title: String,
    pub issue: Option<InboxIssue>,
}

pub struct Inbox {
    /// A pasta de entrada.
    pub folder: String,
    pub songs: Vec<InboxSong>,
    /// Onde está o UVR; `None` = não instalado.
    pub uvr: Option<String>,
    /// Na primeira vez baixa o yt-dlp e o Deno.
    pub tools_missing: bool,
    /// O modelo de separação padrão ainda não foi baixado.
    pub model_missing: bool,
    /// O aviso sobre direitos autorais já foi lido.
    pub notice_seen: bool,
}

struct Where {
    inbox: PathBuf,
    uvr: Option<Uvr>,
    model: Model,
    cookies: Cookies,
}

fn place(english: bool) -> Result<Where, AppError> {
    let d = data()?;
    let first = songs::folders(&d.config).swap_remove(0);
    let dir = koq_platform::uvr_folder(d.config.get("uvr", "dir"));
    Ok(Where {
        inbox: inbox::folder(&first, english),
        uvr: dir.map(|dir| Uvr {
            dir,
            data: d.dir.clone(),
        }),
        model: Model::chosen(&d.config),
        cookies: cookies(&d.config),
    })
}

/// A conta do YouTube escolhida em Configurações; o yt-dlp lê os cookies só na hora de baixar.
pub(crate) fn cookies(c: &koq_store::config::Config) -> Cookies {
    let how: Option<String> = c.get("youtube", "cookies");
    let file: Option<String> = c.get("youtube", "cookies_file");
    Cookies::from_config(how.as_deref(), file.as_deref())
}

fn issue(r: Refusal) -> InboxIssue {
    match r {
        Refusal::NotASong => InboxIssue::NotASong,
        Refusal::NoVideo => InboxIssue::NoVideo,
        Refusal::FolderExists => InboxIssue::FolderExists,
    }
}

/// `english` escolhe o nome da pasta de entrada, se ela ainda não existir.
pub fn inbox(english: bool) -> Result<Inbox, AppError> {
    let w = place(english)?;
    let notice_seen = data()?.config.get("newsongs", "notice_ok").unwrap_or(false);
    let songs = inbox::pending(&w.inbox).into_iter().map(|i| InboxSong {
        txt: i.txt.to_string_lossy().into_owned(),
        artist: i.artist,
        title: i.title,
        issue: i.video.err().map(issue),
    });
    let uvr = w.uvr.as_ref();
    Ok(Inbox {
        folder: w.inbox.to_string_lossy().into_owned(),
        songs: songs.collect(),
        uvr: uvr.map(|u| u.dir.to_string_lossy().into_owned()),
        tools_missing: uvr.is_some_and(|u| koq_prep::tools::missing(&u.data)),
        model_missing: uvr.is_some_and(|u| u.model_missing(&w.model)),
        notice_seen,
    })
}

/// O aviso sobre direitos autorais não aparece mais.
pub fn accept_notice() -> Result<(), AppError> {
    Ok(data()?.config.set("newsongs", "notice_ok", true)?)
}

/// Prepara todas as músicas da entrada que dão para preparar. Devolve quantas.
pub fn prepare_songs(english: bool) -> Result<u32, AppError> {
    let mut batch = lock(&BATCH);
    if batch.as_ref().is_some_and(Batch::running) {
        return Ok(0);
    }
    let w = place(english)?;
    let uvr = w.uvr.ok_or(Problem::UvrMissing)?;
    let items: Vec<_> = inbox::pending(&w.inbox)
        .into_iter()
        .filter(|i| i.video.is_ok())
        .collect();
    let count = items.len() as u32;
    if count > 0 {
        *batch = Some(Batch::start(uvr, w.model, w.cookies, w.inbox, items));
    }
    Ok(count)
}

/// A música em andamento volta para a fila, com o `.txt` intacto.
#[flutter_rust_bridge::frb(sync)]
pub fn stop_preparing() {
    if let Some(b) = &*lock(&BATCH) {
        b.cancel();
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PrepStep {
    Starting,
    /// Baixando o yt-dlp.
    Downloader,
    /// Baixando o Deno, que o yt-dlp usa.
    JsEngine,
    /// Baixando o modelo de separação.
    Model,
    Downloading,
    Converting,
    UpdatingDownloader,
    LoadingModel,
    Separating,
    Saving,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PrepState {
    Waiting,
    Working,
    Done,
    Failed,
}

pub struct PrepRow {
    pub txt: String,
    pub artist: String,
    pub title: String,
    pub state: PrepState,
    pub error: Option<AppError>,
}

pub struct PrepStatus {
    pub rows: Vec<PrepRow>,
    pub step: PrepStep,
    /// De 0 a 1 nesta etapa; `None` = não dá para saber.
    pub done: Option<f64>,
    /// Quanto falta da separação (s).
    pub seconds_left: Option<f64>,
    pub running: bool,
    /// Parou antes das músicas: uma ferramenta ou o modelo não veio.
    pub failure: Option<AppError>,
}

fn problem(e: PrepError) -> AppError {
    match e {
        PrepError::Cancelled => Problem::Cancelled.into(),
        PrepError::FolderExists => Problem::FolderExists.into(),
        PrepError::Download(d) => Problem::DownloadFailed.with(d),
        PrepError::AgeRestricted {
            account: false,
            detail,
        } => Problem::AgeRestricted.with(detail),
        PrepError::AgeRestricted {
            account: true,
            detail,
        } => Problem::AgeRestrictedAccount.with(detail),
        PrepError::Cookies(d) => Problem::CookiesFailed.with(d),
        PrepError::Separation(d) => Problem::SeparationFailed.with(d),
        PrepError::NoStems(d) => Problem::NoStems.with(d),
        PrepError::Storage(d) => Problem::Storage.with(d),
        PrepError::Network(d) => Problem::NetworkFailed.with(d),
        PrepError::Corrupted(d) => Problem::Corrupted.with(d),
        PrepError::DiskFull(d) => Problem::DiskFull.with(d),
    }
}

fn step(s: Step) -> PrepStep {
    match s {
        Step::Starting => PrepStep::Starting,
        Step::Downloader => PrepStep::Downloader,
        Step::JsEngine => PrepStep::JsEngine,
        Step::Model => PrepStep::Model,
        Step::Downloading => PrepStep::Downloading,
        Step::Converting => PrepStep::Converting,
        Step::UpdatingDownloader => PrepStep::UpdatingDownloader,
        Step::LoadingModel => PrepStep::LoadingModel,
        Step::Separating => PrepStep::Separating,
        Step::Saving => PrepStep::Saving,
    }
}

/// O preparo agora; `None` = nada foi preparado desde que o programa abriu.
#[flutter_rust_bridge::frb(sync)]
pub fn prep_status() -> Option<PrepStatus> {
    let now = lock(&BATCH).as_ref()?.now();
    let rows = now.entries.into_iter().map(|e| {
        let (state, error) = match e.state {
            State::Waiting => (PrepState::Waiting, None),
            State::Working => (PrepState::Working, None),
            State::Done => (PrepState::Done, None),
            State::Failed(e) => (PrepState::Failed, Some(problem(e))),
        };
        PrepRow {
            txt: e.item.txt.to_string_lossy().into_owned(),
            artist: e.item.artist,
            title: e.item.title,
            state,
            error,
        }
    });
    Some(PrepStatus {
        rows: rows.collect(),
        step: step(now.report.step),
        done: now.report.done,
        seconds_left: now.report.left,
        running: now.running,
        failure: now.failure.map(problem),
    })
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Site {
    /// O site com as músicas do UltraStar.
    Usdb,
    /// Página oficial do UVR.
    Uvr,
}

pub fn open_site(which: Site) {
    koq_platform::open(match which {
        Site::Usdb => koq_prep::USDB,
        Site::Uvr => koq_prep::uvr::PAGE,
    });
}

/// Abre a pasta de entrada, criando-a se preciso.
pub fn open_inbox(english: bool) -> Result<(), AppError> {
    let w = place(english)?;
    std::fs::create_dir_all(&w.inbox).map_err(|e| Problem::Storage.with(e))?;
    koq_platform::open(&w.inbox.to_string_lossy());
    Ok(())
}

pub struct SeparationModel {
    /// Arquitetura VR (senão MDX-Net).
    pub vr: bool,
    pub name: String,
    pub chosen: bool,
}

/// Os modelos do UVR que separam a voz. Leva alguns segundos.
pub fn separation_models() -> Result<Vec<SeparationModel>, AppError> {
    let w = place(false)?;
    let uvr = w.uvr.ok_or(Problem::UvrMissing)?;
    let all = uvr.list_models().map_err(problem)?;
    let all = all.into_iter().map(|m| SeparationModel {
        vr: m.method == Method::Vr,
        chosen: m == w.model,
        name: m.name,
    });
    Ok(all.collect())
}

pub fn choose_model(vr: bool, name: String) -> Result<(), AppError> {
    let method = if vr { Method::Vr } else { Method::Mdx };
    let model = Model { method, name };
    Ok(model.choose(&mut data()?.config)?)
}
