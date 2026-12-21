//! A sessão com o USDB: login, busca, download do `.txt`, com pausas, tentativas e um novo login se a sessão cair.

use crate::UsdbError;
use crate::cookies::Jar;
use crate::pace::{Clock, MIN_GAP, Pace};
use crate::site::{self, Query, SongHit, SongTxt};
use crate::transport::{Method, Request, Response, Transport};
use std::time::Duration;

/// Tentativas por pedido em erro de servidor, 429 ou rede (proposta: no máximo 3).
pub const ATTEMPTS: u32 = 3;
/// Espera antes da 2ª tentativa; dobra a cada uma (2 s, 4 s).
pub const BACKOFF: Duration = Duration::from_secs(2);
/// Redirecionamentos seguidos por pedido.
pub const MAX_REDIRECTS: u32 = 5;

#[derive(Debug, Clone)]
pub struct Config {
    /// Desligado = todo pedido devolve [`UsdbError::Disabled`] sem sair da máquina. Serve à chave remota.
    pub enabled: bool,
    /// Intervalo entre pedidos. Abaixo de 1 s vira 1 s.
    pub gap: Duration,
}

impl Default for Config {
    fn default() -> Self {
        Self {
            enabled: true,
            gap: MIN_GAP,
        }
    }
}

struct Credentials {
    user: String,
    password: String,
}

/// O que a página do download trouxe.
#[derive(Debug)]
pub enum Opened {
    /// O `.txt` já veio (conta que não espera).
    Txt(SongTxt),
    /// Os segundos que o site manda esperar antes do `.txt`.
    Wait(u32),
}

pub struct Client {
    transport: Box<dyn Transport>,
    clock: Box<dyn Clock>,
    pace: Pace,
    enabled: bool,
    jar: Jar,
    /// Só em memória, para refazer o login uma vez se a sessão cair. Nunca vai para arquivo nem log.
    credentials: Option<Credentials>,
    /// A última página recebida (sem o pedido, que pode ter a senha): para salvar quando o site mudar.
    last_page: Option<(String, String)>,
    wait_page: Option<String>,
}

impl std::fmt::Debug for Client {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("Client")
            .field("enabled", &self.enabled)
            .field("gap", &self.pace.gap())
            .field("user", &self.credentials.as_ref().map(|c| c.user.as_str()))
            .field("jar", &self.jar)
            .finish()
    }
}

impl Client {
    pub fn new(config: Config, transport: Box<dyn Transport>, clock: Box<dyn Clock>) -> Self {
        Self {
            transport,
            clock,
            pace: Pace::new(config.gap),
            enabled: config.enabled,
            jar: Jar::default(),
            credentials: None,
            last_page: None,
            wait_page: None,
        }
    }

    /// Endereço e HTML da última página recebida.
    pub fn last_page(&self) -> Option<(&str, &str)> {
        self.last_page
            .as_ref()
            .map(|(u, h)| (u.as_str(), h.as_str()))
    }

    /// Com o transporte de verdade e o relógio do sistema.
    #[cfg(feature = "net")]
    pub fn online(config: Config) -> Self {
        Self::new(
            config,
            Box::new(crate::transport::UreqTransport::default()),
            Box::new(crate::pace::SystemClock::default()),
        )
    }

    pub fn set_enabled(&mut self, on: bool) {
        self.enabled = on;
    }

    /// Nome de quem está logado (o que a pessoa digitou), ou nada.
    pub fn user(&self) -> Option<&str> {
        self.credentials.as_ref().map(|c| c.user.as_str())
    }

    /// Faz login. Deu certo = a resposta não tem a frase de senha inválida.
    pub fn login(&mut self, user: &str, password: &str) -> Result<(), UsdbError> {
        self.credentials = None;
        self.jar.clear();
        let html = self.page(&site::login_request(user, password))?;
        if site::login_failed(&html) {
            self.jar.clear();
            return Err(UsdbError::LoginInvalid);
        }
        self.credentials = Some(Credentials {
            user: user.to_string(),
            password: password.to_string(),
        });
        Ok(())
    }

    /// Cria uma conta no site. Não entra nela: quem chama tenta o login em seguida (o site pode pedir para confirmar o
    /// e-mail antes). `language` é a língua das páginas do site: English, German ou French.
    pub fn register(
        &mut self,
        user: &str,
        mail: &str,
        password: &str,
        language: &str,
    ) -> Result<(), UsdbError> {
        let html = self.page(&site::register_request(user, mail, password, language))?;
        if site::register_failed(&html) {
            return Err(UsdbError::RegisterRefused);
        }
        Ok(())
    }

    /// Esquece a sessão e a senha (sem pedido ao site).
    pub fn logout(&mut self) {
        self.jar.clear();
        self.credentials = None;
    }

    /// Uma busca = um pedido (mais um login, se a sessão tiver caído). Primeira página, até 100 resultados.
    pub fn search(&mut self, query: &Query) -> Result<Vec<SongHit>, UsdbError> {
        let html = self.authed(&site::search_request(query))?;
        site::parse_list(&html)
    }

    /// Baixa o `.txt` de uma música (não grava; ver [`crate::save_txt`]).
    pub fn txt(&mut self, id: u32) -> Result<SongTxt, UsdbError> {
        self.txt_with(id, &mut |_| {})
    }

    /// Como no navegador: abre a página do download, espera os segundos que ela pede (`waiting` recebe quanto
    /// falta, a cada segundo) e só então pede o `.txt`.
    pub fn txt_with(
        &mut self,
        id: u32,
        waiting: &mut dyn FnMut(u32),
    ) -> Result<SongTxt, UsdbError> {
        let seconds = match self.txt_open(id)? {
            Opened::Txt(song) => return Ok(song),
            Opened::Wait(seconds) => seconds,
        };
        for left in (1..=seconds).rev() {
            waiting(left);
            self.clock.sleep(std::time::Duration::from_secs(1));
        }
        waiting(0);
        self.txt_fetch(id)
    }

    /// Primeiro passo do download: abre a página do link (a da contagem). Quem chama espera os segundos de
    /// [`Opened::Wait`] (sem segurar o cliente: outros downloads contam ao mesmo tempo, como abas do navegador) e
    /// depois chama [`Client::txt_fetch`].
    pub fn txt_open(&mut self, id: u32) -> Result<Opened, UsdbError> {
        let first = self.authed(&site::txt_page_request(id))?;
        if site::has_txt(&first) {
            return site::parse_txt(id, &first).map(Opened::Txt);
        }
        let seconds = site::wait_seconds(&first).unwrap_or(site::DEFAULT_WAIT);
        self.wait_page = Some(first);
        Ok(Opened::Wait(seconds))
    }

    /// Segundo passo: o `.txt`, depois de cumprida a espera da página.
    pub fn txt_fetch(&mut self, id: u32) -> Result<SongTxt, UsdbError> {
        let html = self.authed(&site::txt_request(id))?;
        site::parse_txt(id, &html)
    }

    /// A última página de contagem do download (para conferir quando o site mudar).
    pub fn wait_page(&self) -> Option<&str> {
        self.wait_page.as_deref()
    }

    /// Página que exige login. Se o site disser "não logado", refaz o login UMA vez e repete o pedido.
    fn authed(&mut self, request: &Request) -> Result<String, UsdbError> {
        if self.credentials.is_none() {
            return Err(UsdbError::NotLoggedIn);
        }
        let html = self.page(request)?;
        if !site::not_logged_in(&html) {
            return Ok(html);
        }
        let Credentials { user, password } =
            self.credentials.take().ok_or(UsdbError::NotLoggedIn)?;
        self.login(&user, &password)?;
        let html = self.page(request)?;
        if site::not_logged_in(&html) {
            return Err(UsdbError::NotLoggedIn);
        }
        Ok(html)
    }

    fn page(&mut self, request: &Request) -> Result<String, UsdbError> {
        let html = site::decode_body(&self.send(request)?.body);
        self.last_page = Some((request.url.clone(), html.clone()));
        Ok(html)
    }

    /// Um pedido com pausa, User-Agent, cookies, tentativas e redirecionamentos.
    fn send(&mut self, request: &Request) -> Result<Response, UsdbError> {
        let mut current = request.clone();
        let mut redirects = 0;
        loop {
            let response = self.send_once(&current)?;
            let location = response.header("location");
            match (response.status, location) {
                (300..=399, Some(location)) if redirects < MAX_REDIRECTS => {
                    redirects += 1;
                    current = Request {
                        method: Method::Get,
                        url: resolve(&current.url, location),
                        form: Vec::new(),
                        headers: Vec::new(),
                    };
                }
                (300..=399, _) => return Err(UsdbError::Http(response.status)),
                _ => return Ok(response),
            }
        }
    }

    fn send_once(&mut self, request: &Request) -> Result<Response, UsdbError> {
        let mut attempt = 0;
        loop {
            if !self.enabled {
                return Err(UsdbError::Disabled);
            }
            self.pace.wait(self.clock.as_ref());
            let mut r = request.clone();
            r.headers.push(("User-Agent".into(), crate::user_agent()));
            if let Some(cookie) = self.jar.header() {
                r.headers.push(("Cookie".into(), cookie));
            }
            let result = self.transport.send(&r);
            if let Ok(response) = &result {
                for (k, v) in &response.headers {
                    if k.eq_ignore_ascii_case("set-cookie") {
                        self.jar.store(v);
                    }
                }
            }
            let failure = match result {
                Ok(response) => match response.status {
                    429 => UsdbError::RateLimited,
                    500..=599 => UsdbError::Server(response.status),
                    400..=499 => return Err(UsdbError::Http(response.status)),
                    _ => return Ok(response),
                },
                Err(e @ (UsdbError::Timeout | UsdbError::Network(_))) => e,
                Err(e) => return Err(e),
            };
            attempt += 1;
            if attempt >= ATTEMPTS {
                return Err(failure);
            }
            self.clock.sleep(BACKOFF * 2u32.pow(attempt - 1));
        }
    }
}

fn resolve(from: &str, location: &str) -> String {
    if location.starts_with("http://") || location.starts_with("https://") {
        return location.to_string();
    }
    if location.starts_with('/') {
        return format!("{}{location}", site::BASE);
    }
    // Relativo à pasta do pedido anterior.
    let path = from.split('?').next().unwrap_or(from);
    let dir = &path[..path.rfind('/').map_or(path.len(), |i| i + 1)];
    format!("{dir}{location}")
}

#[cfg(test)]
mod tests {
    use super::resolve;

    #[test]
    fn redirects() {
        let from = "https://usdb.animux.de/index.php?link=list";
        assert_eq!(resolve(from, "/x"), "https://usdb.animux.de/x");
        assert_eq!(
            resolve(from, "index.php?a=1"),
            "https://usdb.animux.de/index.php?a=1"
        );
        assert_eq!(resolve(from, "https://other/y"), "https://other/y");
    }
}
