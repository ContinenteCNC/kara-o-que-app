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
    /// Se a pessoa já tem esta música (preenchido pela busca; ao pôr na fila, o Rust confere de novo).
    pub have: UsdbHave,
}

/// Se a música da busca já está neste PC.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum UsdbHave {
    No,
    /// Baixada pelo programa (mesmo número no USDB) e ainda na pasta de entrada ou na biblioteca: não baixa de novo.
    Yes,
    /// Sem registro deste número, mas há uma música com o mesmo "Artista - Título" (baixada antes da 0.19.2, ou
    /// outra versão). Só um aviso: pode ser outra música com o mesmo nome.
    SameName,
}

/// Os números do USDB já baixados e o nome do `.txt` de cada um (sem extensão), em `<dados>/usdb-baixadas.json`.
const HAVE_FILE: &str = "usdb-baixadas.json";

fn have_list() -> serde_json::Map<String, serde_json::Value> {
    let Ok(dir) = data().map(|d| d.dir.clone()) else {
        return serde_json::Map::new();
    };
    std::fs::read_to_string(dir.join(HAVE_FILE))
        .ok()
        .and_then(|t| serde_json::from_str::<serde_json::Value>(&t).ok())
        .and_then(|v| v.as_object().cloned())
        .unwrap_or_default()
}

/// Guarda que a música `id` foi baixada com o nome `name` ("Artista - Título").
pub(crate) fn remember_download(id: u32, name: &str) {
    if id == 0 || name.is_empty() {
        return;
    }
    let mut list = have_list();
    list.insert(id.to_string(), serde_json::Value::from(name));
    let Ok(dir) = data().map(|d| d.dir.clone()) else {
        return;
    };
    let _ = std::fs::write(
        dir.join(HAVE_FILE),
        serde_json::Value::Object(list).to_string(),
    );
}

/// O número no USDB da música deste `.txt`, se o programa a baixou de lá: a pasta (ou o arquivo) tem o nome guardado.
pub(crate) fn number_of(txt: &std::path::Path) -> Option<u32> {
    // A versão editada fica na mesma pasta, mas o USDB não tem as notas dela.
    if koq_create::edited::is_edited(txt) {
        return None;
    }
    number_in(&have_list(), txt)
}

fn number_in(
    list: &serde_json::Map<String, serde_json::Value>,
    txt: &std::path::Path,
) -> Option<u32> {
    let folder = txt.parent()?.file_name()?.to_string_lossy().to_lowercase();
    let mut found = list
        .iter()
        .filter(|(_, name)| name.as_str().is_some_and(|n| n.to_lowercase() == folder));
    let id = found.next()?.0.parse().ok()?;
    // Dois números com o mesmo nome: não dá para saber qual é.
    found.next().is_none().then_some(id)
}

/// Onde uma música baixada pode estar: a pasta de entrada (`.txt`) e as pastas de músicas (pasta com o nome).
struct Places {
    inbox: std::path::PathBuf,
    songs: Vec<std::path::PathBuf>,
}

impl Places {
    fn now() -> Option<Self> {
        let inbox = super::prepare::inbox_folder(false).ok()?;
        let songs = koq_store::songs::folders(&data().ok()?.config);
        Some(Self { inbox, songs })
    }

    fn has(&self, name: &str) -> bool {
        self.inbox.join(format!("{name}.txt")).is_file()
            || self.songs.iter().any(|d| d.join(name).is_dir())
    }
}

fn have_of(
    list: &serde_json::Map<String, serde_json::Value>,
    places: Option<&Places>,
    id: u32,
    artist: &str,
    title: &str,
) -> UsdbHave {
    let Some(places) = places else {
        return UsdbHave::No;
    };
    let recorded = list.get(&id.to_string()).and_then(|v| v.as_str());
    // Apagada da biblioteca depois de baixar: pode baixar de novo.
    if recorded.is_some_and(|name| places.has(name)) {
        return UsdbHave::Yes;
    }
    let name = koq_usdb::save::safe_name(&format!("{artist} - {title}"));
    if places.has(&name) {
        UsdbHave::SameName
    } else {
        UsdbHave::No
    }
}

/// Onde está uma música já baixada do USDB.
#[derive(Debug, PartialEq, Eq)]
pub(crate) enum Here {
    /// Só o `.txt` (este nome de arquivo), na pasta de entrada.
    Inbox(String),
    /// Na biblioteca.
    Library,
}

/// Esta música (pelo número do USDB) já foi baixada e continua no PC?
pub(crate) fn where_is(id: u32) -> Option<Here> {
    let list = have_list();
    let name = list.get(&id.to_string())?.as_str()?;
    let places = Places::now()?;
    if places.songs.iter().any(|d| d.join(name).is_dir()) {
        return Some(Here::Library);
    }
    let file = format!("{name}.txt");
    places
        .inbox
        .join(&file)
        .is_file()
        .then_some(Here::Inbox(file))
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
    let list = have_list();
    let places = Places::now();
    Ok(hits
        .into_iter()
        .map(|h| UsdbSong {
            have: have_of(&list, places.as_ref(), h.id, &h.artist, &h.title),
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
    if let Some(name) = file.file_stem() {
        remember_download(id, &name.to_string_lossy());
    }
    Ok(file
        .file_name()
        .map(|n| n.to_string_lossy().into_owned())
        .unwrap_or_default())
}

#[cfg(test)]
mod tests {
    use super::{Places, UsdbHave, have_of, number_in};

    #[test]
    fn have_by_number_and_hint_by_name() {
        let root = std::env::temp_dir().join(format!("koq-usdb-have-{}", std::process::id()));
        let songs = root.join("Músicas");
        let inbox = songs.join("Para baixar");
        std::fs::create_dir_all(songs.join("A - B")).unwrap();
        std::fs::create_dir_all(&inbox).unwrap();
        std::fs::write(inbox.join("C - D.txt"), "").unwrap();
        let places = Places {
            inbox,
            songs: vec![songs],
        };
        let list: serde_json::Map<_, _> =
            serde_json::from_str(r#"{"1": "A - B", "2": "C - D", "3": "Apagada - X"}"#).unwrap();
        let have = |id, a, t| have_of(&list, Some(&places), id, a, t);
        // Mesmo número, na biblioteca ou ainda na pasta de entrada.
        assert_eq!(have(1, "A", "B"), UsdbHave::Yes);
        assert_eq!(have(2, "outro", "nome"), UsdbHave::Yes);
        // Apagada do PC: pode baixar de novo.
        assert_eq!(have(3, "Apagada", "X"), UsdbHave::No);
        // Outro número com o mesmo nome: só o aviso.
        assert_eq!(have(9, "A", "B"), UsdbHave::SameName);
        assert_eq!(have(9, "C", "D"), UsdbHave::SameName);
        assert_eq!(have(9, "E", "F"), UsdbHave::No);
        assert_eq!(have_of(&list, None, 1, "A", "B"), UsdbHave::No);
        let number = |txt: &str| number_in(&list, &root.join(txt));
        // O caminho no JSON da gravação pode estar em minúsculas.
        assert_eq!(number("músicas/a - b/a - b.txt"), Some(1));
        assert_eq!(number("Músicas/Outra/x.txt"), None);
        std::fs::remove_dir_all(&root).unwrap();
    }
}
