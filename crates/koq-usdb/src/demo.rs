//! Um USDB de mentira, dentro do programa, para testar a tela sem sair da máquina (`KOQ_USDB_DEMO=1`).
//!
//! Responde aos MESMOS pedidos que o [`crate::Client`] faz ao site (os de [`crate::site`]), com páginas no formato que
//! supomos ([S] em `site.rs`). Músicas inventadas, sem letra de verdade e sem `#VIDEO`: na pasta de entrada elas
//! aparecem como "sem link do YouTube", e nada tenta baixar áudio.
//!
//! Senha `errada` simula senha inválida; qualquer outra entra. Busca por `lenta` demora 3 s (para ver a espera).
//! No cadastro, o nome `usado` simula nome já em uso.

use crate::UsdbError;
use crate::site::{BASE, LOGIN_INVALID, NOT_LOGGED_IN};
use crate::transport::{Method, Request, Response, Transport};

/// (id, artista, título, idioma)
const CATALOG: &[(u32, &str, &str, &str)] = &[
    (9001, "Banda de Teste", "Primeira Canção", "Portuguese"),
    (9002, "Banda de Teste", "Segunda Canção", "Portuguese"),
    (9003, "Grupo Exemplo", "Canção Lenta", "English"),
    (9004, "Grupo Exemplo", "Song & Dance", "English"),
    (9005, "Coral Fictício", "Canção de Ninar", "Portuguese"),
];

#[derive(Default)]
pub struct DemoTransport {
    logged_in: bool,
}

fn page(html: String) -> Response {
    Response {
        status: 200,
        headers: vec![("content-type".into(), "text/html; charset=utf-8".into())],
        body: html.into_bytes(),
    }
}

fn escape(s: &str) -> String {
    s.replace('&', "&amp;")
        .replace('<', "&lt;")
        .replace('>', "&gt;")
}

fn field<'a>(r: &'a Request, name: &str) -> &'a str {
    r.form
        .iter()
        .find(|(k, _)| k == name)
        .map_or("", |(_, v)| v.as_str())
}

fn matches(value: &str, wanted: &str) -> bool {
    wanted.is_empty() || value.to_lowercase().contains(&wanted.to_lowercase())
}

fn txt(id: u32, artist: &str, title: &str) -> String {
    format!(
        "#TITLE:{title}\n#ARTIST:{artist}\n#LANGUAGE:Portuguese\n#BPM:240\n#GAP:1000\n\
         : 0 4 0 La\n: 4 4 2  la\n: 8 4 4  la\n- 14\n: 16 8 7 Lá\n: 26 4 4  la\n: 30 6 0  {id}\nE\n"
    )
}

/// A contagem do download na demonstração (o site de verdade pede 25 s).
pub const DEMO_WAIT: u32 = 3;

impl Transport for DemoTransport {
    fn send(&mut self, r: &Request) -> Result<Response, UsdbError> {
        let Some(path) = r.url.strip_prefix(BASE) else {
            return Ok(Response {
                status: 404,
                headers: Vec::new(),
                body: Vec::new(),
            });
        };
        if r.method == Method::Post && path == "/index.php?link=register" {
            // Nome "usado" simula nome já em uso: o site devolve o formulário.
            let html = if field(r, "user") == "usado" {
                "<html><body><p>Username already taken</p><input name=\"pass2\" type=\"password\"></body></html>"
            } else {
                "<html><body><p>Registration successful</p></body></html>"
            };
            return Ok(page(html.into()));
        }
        if r.method == Method::Post && path == "/index.php" {
            if field(r, "pass") == "errada" {
                self.logged_in = false;
                return Ok(page(format!(
                    "<html><body><p>{}</p></body></html>",
                    LOGIN_INVALID[0]
                )));
            }
            self.logged_in = true;
            return Ok(page("<html><body><h1>Welcome</h1></body></html>".into()));
        }
        if !self.logged_in {
            return Ok(page(format!(
                "<html><body><p>{}</p></body></html>",
                NOT_LOGGED_IN[0]
            )));
        }
        if path.starts_with("/index.php?link=list") {
            let (artist, title) = (field(r, "interpret"), field(r, "title"));
            if title.eq_ignore_ascii_case("lenta") {
                std::thread::sleep(std::time::Duration::from_secs(3));
            }
            let mut html = String::from(
                "<html><body><table><tr class=\"list_head\"><td>Artist</td><td>Title</td><td>Language</td></tr>",
            );
            for (id, a, t, lang) in CATALOG {
                if matches(a, artist) && matches(t, title) {
                    html += &format!(
                        "<tr onclick=\"show_detail({id})\"><td>{}</td><td>{}</td><td>{lang}</td></tr>",
                        escape(a),
                        escape(t)
                    );
                }
            }
            return Ok(page(html + "</table></body></html>"));
        }
        if let Some(id) = path.strip_prefix("/index.php?link=gettxt&id=") {
            // Como o site: abrir o link mostra uma contagem (aqui 3 s, para a demonstração não demorar).
            if r.method == Method::Get {
                return Ok(page(format!(
                    "<html><body><p>Please wait <span id=\"countdown\">{DEMO_WAIT}</span> seconds</p>\
                     <form method=\"post\"><input type=\"hidden\" name=\"wd\" value=\"1\"></form></body></html>"
                )));
            }
            let song = id
                .parse::<u32>()
                .ok()
                .and_then(|id| CATALOG.iter().find(|s| s.0 == id));
            return Ok(match song {
                Some((id, a, t, _)) => page(format!(
                    "<html><body><form><textarea name=\"txt\">{}</textarea></form></body></html>",
                    escape(&txt(*id, a, t))
                )),
                None => page("<html><body><p>Song not found</p></body></html>".into()),
            });
        }
        Ok(Response {
            status: 404,
            headers: Vec::new(),
            body: Vec::new(),
        })
    }
}

#[cfg(test)]
mod tests {
    use super::DemoTransport;
    use crate::pace::Clock;
    use crate::{Client, Config, Query, UsdbError};
    use std::time::Duration;

    struct NoWait;
    impl Clock for NoWait {
        fn now(&self) -> Duration {
            Duration::ZERO
        }
        fn sleep(&self, _: Duration) {}
    }

    fn client() -> Client {
        Client::new(
            Config::default(),
            Box::new(DemoTransport::default()),
            Box::new(NoWait),
        )
    }

    #[test]
    fn whole_flow() {
        let mut c = client();
        assert_eq!(c.login("eu", "errada"), Err(UsdbError::LoginInvalid));
        c.login("eu", "qualquer").unwrap();
        let hits = c
            .search(&Query {
                artist: "banda de".into(),
                title: String::new(),
                ..Query::default()
            })
            .unwrap();
        assert_eq!(hits.len(), 2);
        let song = c.txt(hits[0].id).unwrap();
        assert_eq!(song.tag("ARTIST"), Some("Banda de Teste"));
        assert_eq!(song.tag("VIDEO"), None);
        let amp = c
            .search(&Query {
                artist: String::new(),
                title: "dance".into(),
                ..Query::default()
            })
            .unwrap();
        assert_eq!(amp[0].title, "Song & Dance");
        assert_eq!(c.txt(amp[0].id).unwrap().tag("TITLE"), Some("Song & Dance"));
    }

    #[test]
    fn register() {
        let mut c = client();
        assert_eq!(
            c.register("usado", "a@b.c", "x", "English"),
            Err(UsdbError::RegisterRefused)
        );
        c.register("novo", "a@b.c", "x", "English").unwrap();
    }

    #[test]
    fn needs_login() {
        let mut c = client();
        assert_eq!(c.search(&Query::default()), Err(UsdbError::NotLoggedIn));
    }
}
