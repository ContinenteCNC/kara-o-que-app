//! O caminho dos bytes até o site, atrás de um trait: os testes usam um transporte falso e nunca saem da máquina.

use crate::UsdbError;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Method {
    Get,
    Post,
}

#[derive(Clone, PartialEq, Eq)]
pub struct Request {
    pub method: Method,
    pub url: String,
    /// Campos de formulário (POST, `application/x-www-form-urlencoded`).
    pub form: Vec<(String, String)>,
    pub headers: Vec<(String, String)>,
}

/// Sem os valores do formulário: podem ter a senha.
impl std::fmt::Debug for Request {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        let fields: Vec<&str> = self.form.iter().map(|(k, _)| k.as_str()).collect();
        f.debug_struct("Request")
            .field("method", &self.method)
            .field("url", &self.url)
            .field("form_fields", &fields)
            .finish()
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Response {
    pub status: u16,
    /// Nomes em minúsculas. Pode repetir (`set-cookie`).
    pub headers: Vec<(String, String)>,
    pub body: Vec<u8>,
}

impl Response {
    pub fn header(&self, name: &str) -> Option<&str> {
        self.headers
            .iter()
            .find(|(k, _)| k.eq_ignore_ascii_case(name))
            .map(|(_, v)| v.as_str())
    }
}

/// Manda UM pedido e devolve a resposta como veio: sem seguir redirecionamento, sem cookies, sem repetir.
/// Isso tudo é com o [`crate::Client`], para valer igual com qualquer transporte.
pub trait Transport: Send {
    fn send(&mut self, request: &Request) -> Result<Response, UsdbError>;
}

#[cfg(feature = "net")]
pub use net::UreqTransport;

#[cfg(feature = "net")]
mod net {
    use super::{Method, Request, Response, Transport};
    use crate::UsdbError;
    use std::time::Duration;
    use ureq::tls::{RootCerts, TlsConfig, TlsProvider};
    use ureq::{Agent, Body};

    /// Tempo limite de cada pedido (proposta: 10 s).
    pub const TIMEOUT: Duration = Duration::from_secs(10);

    /// Transporte de verdade. Certificados do sistema, como em koq-prep.
    pub struct UreqTransport {
        agent: Agent,
    }

    impl Default for UreqTransport {
        fn default() -> Self {
            let tls = TlsConfig::builder()
                .provider(TlsProvider::NativeTls)
                .root_certs(RootCerts::PlatformVerifier)
                .build();
            let agent = Agent::config_builder()
                .tls_config(tls)
                .user_agent(crate::user_agent())
                .timeout_global(Some(TIMEOUT))
                .max_redirects(0)
                .http_status_as_error(false)
                .build()
                .into();
            Self { agent }
        }
    }

    impl From<ureq::Error> for UsdbError {
        fn from(e: ureq::Error) -> Self {
            match e {
                ureq::Error::Timeout(_) => Self::Timeout,
                e => Self::Network(e.to_string()),
            }
        }
    }

    impl Transport for UreqTransport {
        fn send(&mut self, request: &Request) -> Result<Response, UsdbError> {
            let mut response: ureq::http::Response<Body> = match request.method {
                Method::Get => {
                    let mut r = self.agent.get(&request.url);
                    for (k, v) in &request.headers {
                        r = r.header(k, v);
                    }
                    r.call()?
                }
                Method::Post => {
                    let mut r = self.agent.post(&request.url);
                    for (k, v) in &request.headers {
                        r = r.header(k, v);
                    }
                    r.send_form(request.form.iter().map(|(k, v)| (k.as_str(), v.as_str())))?
                }
            };
            let headers = response
                .headers()
                .iter()
                .filter_map(|(k, v)| {
                    Some((k.as_str().to_lowercase(), v.to_str().ok()?.to_string()))
                })
                .collect();
            let body = response.body_mut().read_to_vec()?;
            Ok(Response {
                status: response.status().as_u16(),
                headers,
                body,
            })
        }
    }
}
