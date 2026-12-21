//! Buscar e baixar o `.txt` no USDB direto do programa, como uma pessoa faria no site: uma busca quando ela pede,
//! um download por música que ela escolhe, um pedido por vez e no mínimo 1 s entre eles (`koq-usdb`).
//!
//! Três modos:
//! - **Desligado**: nenhum pedido sai (`"usdb": {"enabled": false}` no config.json; serve de chave para desligar).
//! - **Demonstração** (`KOQ_USDB_DEMO=1`): um USDB de mentira dentro do programa (`koq_usdb::demo`), para testar a
//!   tela sem sair da máquina. Manda sobre o config.
//! - **Ligado** (padrão desde 2026-12-21, pedido do Bruno para mostrar ao pessoal do site): o site de verdade.
//!
//! A senha fica só no Gerenciador de Credenciais do Windows (quando a pessoa marca "lembrar"), nunca em arquivo:
//! sem cofre no sistema, o programa não lembra. O `.txt` vai para a pasta de entrada ("Para baixar"), e o resto
//! (baixar o áudio, separar a voz) é o caminho de sempre.

use super::{AppError, Problem};
use crate::data::{data, lock};
use koq_usdb::{Client, Config, Query, UsdbError};
use std::sync::Mutex;

/// O cliente e o modo em que foi criado.
static CLIENT: Mutex<Option<(UsdbMode, Client)>> = Mutex::new(None);

/// Nome da senha do USDB no cofre (fica `Kara-o-que/usdb`).
const VAULT: &str = "usdb";

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum UsdbMode {
    Off,
    Demo,
    Online,
}

pub struct UsdbState {
    pub mode: UsdbMode,
    /// Quem está logado agora, nesta abertura do programa.
    pub user: Option<String>,
    /// O usuário cuja senha está guardada no cofre.
    pub saved_user: Option<String>,
}

pub struct UsdbSong {
    pub id: u32,
    pub artist: String,
    pub title: String,
    /// Outras colunas da lista do site (idioma, edição...), na ordem da página.
    pub extra: Vec<String>,
}

fn mode() -> Result<UsdbMode, AppError> {
    if std::env::var("KOQ_USDB_DEMO").is_ok_and(|v| v == "1") {
        return Ok(UsdbMode::Demo);
    }
    let on = data()?.config.get("usdb", "enabled").unwrap_or(true);
    Ok(if on { UsdbMode::Online } else { UsdbMode::Off })
}

fn problem(e: UsdbError) -> AppError {
    let p = match &e {
        UsdbError::Disabled => Problem::UsdbOff,
        UsdbError::LoginInvalid => Problem::UsdbLoginInvalid,
        UsdbError::RegisterRefused => Problem::UsdbRegisterRefused,
        UsdbError::NotLoggedIn => Problem::UsdbNotLoggedIn,
        UsdbError::SiteChanged(_) => Problem::UsdbSiteChanged,
        UsdbError::RateLimited => Problem::UsdbBusy,
        UsdbError::Server(_) | UsdbError::Http(_) | UsdbError::Timeout | UsdbError::Network(_) => {
            Problem::UsdbUnreachable
        }
        UsdbError::AlreadyExists(_) => Problem::FolderExists,
        UsdbError::Io(_) => Problem::Storage,
    };
    p.with(e)
}

/// Roda `f` com o cliente do modo atual (criado na primeira vez, ou de novo se o modo mudou).
fn with_client<T>(f: impl FnOnce(&mut Client) -> Result<T, UsdbError>) -> Result<T, AppError> {
    let mode = mode()?;
    let mut slot = lock(&CLIENT);
    if slot.as_ref().is_none_or(|(m, _)| *m != mode) {
        let client = match mode {
            UsdbMode::Off => return Err(Problem::UsdbOff.into()),
            UsdbMode::Demo => Client::new(
                Config::default(),
                Box::<koq_usdb::demo::DemoTransport>::default(),
                Box::<koq_usdb::pace::SystemClock>::default(),
            ),
            UsdbMode::Online => Client::online(Config::default()),
        };
        *slot = Some((mode, client));
    }
    let (_, client) = slot.as_mut().ok_or(Problem::UsdbOff)?;
    let result = f(client);
    let debug = std::env::var("KOQ_USDB_DEBUG").is_ok_and(|v| v == "1");
    if debug || matches!(result, Err(UsdbError::SiteChanged(_))) {
        keep_page(client);
    }
    result.map_err(problem)
}

/// Guarda a última página em `<dados>/usdb-paginas` (só neste PC), para consertar o programa quando o site mudar.
/// Sempre que a página não tem o que esperávamos; todas com `KOQ_USDB_DEBUG=1`. As 20 mais novas ficam.
fn keep_page(client: &Client) {
    let Some((url, html)) = client.last_page() else {
        return;
    };
    let link = url
        .split("link=")
        .nth(1)
        .map_or("inicio", |l| l.split('&').next().unwrap_or("inicio"));
    keep_html(link, html);
}

fn keep_html(link: &str, html: &str) {
    let Ok(dir) = data().map(|d| d.dir.join("usdb-paginas")) else {
        return;
    };
    let stamp = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map_or(0, |d| d.as_millis());
    if std::fs::create_dir_all(&dir).is_err() {
        return;
    }
    let _ = std::fs::write(dir.join(format!("{stamp}-{link}.html")), html);
    let mut old: Vec<_> = std::fs::read_dir(&dir)
        .into_iter()
        .flatten()
        .flatten()
        .map(|e| e.path())
        .collect();
    old.sort();
    let extra = old.len().saturating_sub(20);
    for p in &old[..extra] {
        let _ = std::fs::remove_file(p);
    }
}

fn saved() -> Option<(String, String)> {
    let text = koq_platform::secrets::get(VAULT).ok()??;
    let v: serde_json::Value = serde_json::from_str(&text).ok()?;
    Some((
        v["user"].as_str()?.to_owned(),
        v["password"].as_str()?.to_owned(),
    ))
}

pub fn usdb_state() -> Result<UsdbState, AppError> {
    let mode = mode()?;
    let user = lock(&CLIENT)
        .as_ref()
        .filter(|(m, _)| *m == mode)
        .and_then(|(_, c)| c.user().map(str::to_owned));
    Ok(UsdbState {
        mode,
        user,
        saved_user: saved().map(|(u, _)| u),
    })
}

/// Entra no USDB. Com `remember`, guarda usuário e senha no cofre (se o sistema tiver um); sem, apaga o que havia.
pub fn usdb_login(user: String, password: String, remember: bool) -> Result<(), AppError> {
    let user = user.trim().to_owned();
    if user.is_empty() {
        return Err(Problem::EmptyName.into());
    }
    with_client(|c| c.login(&user, &password))?;
    if remember {
        let text = serde_json::json!({ "user": user, "password": password }).to_string();
        // Sem cofre no sistema não lembra: a senha nunca vai para arquivo.
        let _ = koq_platform::secrets::put(VAULT, &text);
    } else {
        let _ = koq_platform::secrets::delete(VAULT);
    }
    Ok(())
}

/// Depois do cadastro.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum UsdbRegistered {
    /// A conta foi criada e o programa já entrou nela.
    LoggedIn,
    /// A conta foi criada, mas ainda não deu para entrar: o site deve ter mandado um e-mail para confirmar.
    ConfirmMail,
}

/// Cria uma conta no USDB com o que a pessoa digitou (nada disso é gravado, a não ser a senha no cofre com
/// `remember`) e tenta entrar nela logo em seguida. `language` é o idioma do programa (`de`, `fr`...): escolhe a
/// língua das páginas do site para a conta (alemão, francês ou inglês para os outros).
pub fn usdb_register(
    user: String,
    mail: String,
    password: String,
    language: String,
    remember: bool,
) -> Result<UsdbRegistered, AppError> {
    let user = user.trim().to_owned();
    let mail = mail.trim().to_owned();
    if user.is_empty() || mail.is_empty() || password.is_empty() {
        return Err(Problem::EmptyName.into());
    }
    let site_language = match language.as_str() {
        "de" => "German",
        "fr" => "French",
        _ => "English",
    };
    with_client(|c| c.register(&user, &mail, &password, site_language))?;
    match usdb_login(user, password, remember) {
        Ok(()) => Ok(UsdbRegistered::LoggedIn),
        Err(e) if e.problem == Problem::UsdbLoginInvalid => Ok(UsdbRegistered::ConfirmMail),
        Err(e) => Err(e),
    }
}

/// Entra com a senha guardada. `false` = não havia senha guardada.
pub fn usdb_login_saved() -> Result<bool, AppError> {
    let Some((user, password)) = saved() else {
        return Ok(false);
    };
    with_client(|c| c.login(&user, &password))?;
    Ok(true)
}

/// Sai (sem pedido ao site). `forget` apaga também a senha guardada.
pub fn usdb_logout(forget: bool) {
    if let Some((_, c)) = lock(&CLIENT).as_mut() {
        c.logout();
    }
    if forget {
        let _ = koq_platform::secrets::delete(VAULT);
    }
}

/// Ordem do resultado, as mesmas opções do site.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum UsdbOrder {
    Date,
    Artist,
    Title,
    Genre,
    Year,
    Edition,
    Golden,
    Language,
    Creator,
    Rating,
    Views,
    LastChange,
}

impl UsdbOrder {
    fn site(self) -> &'static str {
        koq_usdb::site::ORDERS[self as usize]
    }
}

/// A busca, com os campos do formulário do site. Texto vazio = não filtra.
pub struct UsdbQuery {
    pub artist: String,
    pub title: String,
    pub edition: String,
    pub language: String,
    pub genre: String,
    pub year: String,
    pub creator: String,
    /// `None`: a ordem padrão do site.
    pub order: Option<UsdbOrder>,
    pub descending: bool,
    /// Músicas por página (até 100).
    pub per_page: u32,
    /// Página, a partir de 0.
    pub page: u32,
    pub golden: bool,
    /// Só [SC], as conferidas pelo site.
    pub checked: bool,
}

/// Uma busca = um pedido ao site (uma página).
pub fn usdb_search(query: UsdbQuery) -> Result<Vec<UsdbSong>, AppError> {
    let per_page = query.per_page.clamp(1, koq_usdb::site::PAGE_SIZE);
    let query = Query {
        artist: query.artist,
        title: query.title,
        edition: query.edition,
        language: query.language,
        genre: query.genre,
        year: query.year,
        creator: query.creator,
        order: query.order.map(|o| o.site().to_owned()).unwrap_or_default(),
        descending: query.descending,
        limit: per_page,
        start: query.page.saturating_mul(per_page),
        golden: query.golden,
        checked: query.checked,
    };
    let hits = with_client(|c| {
        let hits = c.search(&query)?;
        // Nenhum resultado pode ser o site num formato que não reconhecemos: a página fica para conferir.
        if hits.is_empty() {
            keep_page(c);
        }
        Ok(hits)
    })?;
    Ok(hits
        .into_iter()
        .map(|h| UsdbSong {
            id: h.id,
            artist: h.artist,
            title: h.title,
            extra: h.extra,
        })
        .collect())
}

/// Baixa o `.txt` de uma música para a pasta de entrada. Devolve o nome do arquivo. Nunca sobrescreve.
pub fn usdb_download(id: u32, english: bool) -> Result<String, AppError> {
    download_with(id, english, &mut |_| {})
}

/// A primeira página de contagem desta abertura já foi guardada.
static WAIT_PAGE_KEPT: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

/// Baixa respeitando a contagem do site, como no navegador: abre a página do download, espera os segundos que ela
/// pede (mais 1 s de folga; `waiting` recebe quanto falta) e só então pede o `.txt`. A espera não segura o cliente:
/// outros downloads (outra "aba") e buscas andam enquanto isso, sempre com 1 s ou mais entre pedidos ao site.
pub(crate) fn download_with(
    id: u32,
    english: bool,
    waiting: &mut dyn FnMut(u32),
) -> Result<String, AppError> {
    let inbox = super::prepare::inbox_folder(english)?;
    let opened = with_client(|c| {
        let opened = c.txt_open(id);
        // A página da contagem fica guardada uma vez por abertura (só neste PC), para conferir o formato.
        if let Some(html) = c.wait_page()
            && !WAIT_PAGE_KEPT.swap(true, std::sync::atomic::Ordering::SeqCst)
        {
            keep_html("gettxt-espera", html);
        }
        opened
    })?;
    let song = match opened {
        koq_usdb::Opened::Txt(song) => song,
        koq_usdb::Opened::Wait(seconds) => {
            if seconds > 0 {
                for left in (1..=seconds + 1).rev() {
                    waiting(left.min(seconds));
                    std::thread::sleep(std::time::Duration::from_secs(1));
                }
            }
            waiting(0);
            with_client(|c| c.txt_fetch(id))?
        }
    };
    let file = koq_usdb::save_flat(&inbox, &song).map_err(problem)?;
    Ok(file
        .file_name()
        .map(|n| n.to_string_lossy().into_owned())
        .unwrap_or_default())
}
