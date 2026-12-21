//! Conta, busca e download do `.txt` no USDB (<https://usdb.animux.de>), direto do app, sem servidor nosso.
//!
//! Desenho aprovado: <https://claude.ai/artifact/82mWAvtHwrQY3G9tUMtqzw>. Escrito do zero a partir dele: nenhum
//! código do USDB Syncer (GPL-3) foi copiado.
//!
//! - Todo o conhecimento do HTML do site fica em [`site`]: quando o site mudar, conserta-se só ali.
//! - Um pedido por vez, no mínimo 1 s entre pedidos ([`pace`]), User-Agent que identifica o app.
//! - A senha não é gravada por esta crate: só vive na memória do [`Client`] para refazer o login uma vez se a
//!   sessão cair. Guardar no cofre do sistema é com o Flutter (ou um `SecretStore` em koq-platform).
//! - Erros são códigos ([`UsdbError`]); o texto mostrado é escolhido no Flutter.
//!
//! NADA aqui foi testado contra o site de verdade: falta a autorização do pessoal do USDB. Os testes usam páginas
//! sintéticas e um transporte falso.

pub mod client;
pub mod cookies;
pub mod demo;
pub mod pace;
pub mod save;
pub mod site;
pub mod transport;

pub use client::{Client, Config, Opened};
pub use save::{save_flat, save_txt, song_name};
pub use site::{Query, SongHit, SongTxt};
pub use transport::{Method, Request, Response, Transport};

use std::fmt;
use std::path::PathBuf;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum UsdbError {
    /// A função está desligada (configuração local ou chave remota).
    Disabled,
    /// Usuário ou senha inválidos.
    LoginInvalid,
    /// O site não aceitou o cadastro (nome em uso, e-mail inválido...); a página fica para conferir.
    RegisterRefused,
    /// O site diz que não estamos logados, mesmo depois de refazer o login uma vez.
    NotLoggedIn,
    /// A página não tem o que esperávamos: o site mudou. O texto diz o que faltou (para o log, não para a tela).
    SiteChanged(String),
    /// O site respondeu 429 (pedidos demais), mesmo depois de esperar.
    RateLimited,
    /// Erro do servidor (5xx) depois das tentativas.
    Server(u16),
    /// Resposta inesperada (4xx que não seja 429).
    Http(u16),
    Timeout,
    Network(String),
    /// Já existe um `.txt` com esse nome; nada foi sobrescrito.
    AlreadyExists(PathBuf),
    Io(String),
}

impl fmt::Display for UsdbError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Disabled => write!(f, "UsdbDisabled"),
            Self::LoginInvalid => write!(f, "UsdbLoginInvalid"),
            Self::RegisterRefused => write!(f, "UsdbRegisterRefused"),
            Self::NotLoggedIn => write!(f, "UsdbNotLoggedIn"),
            Self::SiteChanged(what) => write!(f, "UsdbSiteChanged: {what}"),
            Self::RateLimited => write!(f, "UsdbRateLimited"),
            Self::Server(code) => write!(f, "UsdbServer {code}"),
            Self::Http(code) => write!(f, "UsdbHttp {code}"),
            Self::Timeout => write!(f, "UsdbTimeout"),
            Self::Network(e) => write!(f, "UsdbNetwork: {e}"),
            Self::AlreadyExists(p) => write!(f, "UsdbAlreadyExists: {}", p.display()),
            Self::Io(e) => write!(f, "UsdbIo: {e}"),
        }
    }
}

impl std::error::Error for UsdbError {}

impl From<std::io::Error> for UsdbError {
    fn from(e: std::io::Error) -> Self {
        Self::Io(e.to_string())
    }
}

/// O que o site vê de nós em cada pedido.
pub fn user_agent() -> String {
    format!(
        "Kara-o-que/{} (+https://github.com/ContinenteCNC/kara-o-que-app)",
        env!("CARGO_PKG_VERSION")
    )
}
