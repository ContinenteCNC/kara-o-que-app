//! Baixa arquivos dos sites oficiais, conferindo o SHA-256 publicado.

use crate::PrepError;
use sha2::{Digest, Sha256};
use std::fs::File;
use std::io::{self, Read, Write};
use std::path::Path;
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::sync::mpsc::{RecvTimeoutError, sync_channel};
use std::time::{Duration, Instant};
use ureq::http::Response;
use ureq::tls::{RootCerts, TlsConfig, TlsProvider};
use ureq::{Agent, Body};

/// Sem chegar nada por este tempo, a conexão caiu.
const SILENCE: Duration = Duration::from_secs(60);

impl From<ureq::Error> for PrepError {
    fn from(e: ureq::Error) -> Self {
        Self::Network(e.to_string())
    }
}

fn get(url: &str, from: u64) -> Result<Response<Body>, PrepError> {
    // Os certificados são os do sistema: funciona também atrás de um antivírus que abre a conexão.
    let tls = TlsConfig::builder()
        .provider(TlsProvider::NativeTls)
        .root_certs(RootCerts::PlatformVerifier)
        .build();
    let agent: Agent = Agent::config_builder()
        .tls_config(tls)
        .user_agent("kara-o-que")
        .timeout_connect(Some(SILENCE))
        .timeout_recv_response(Some(SILENCE))
        .build()
        .into();
    let mut request = agent.get(url);
    if from > 0 {
        request = request.header("Range", format!("bytes={from}-"));
    }
    Ok(request.call()?)
}

pub fn text(url: &str) -> Result<String, PrepError> {
    Ok(get(url, 0)?.body_mut().read_to_string()?)
}

/// Baixa `url` em `to`. Se parar no meio, o pedaço fica e a próxima vez continua dali.
pub fn file(
    url: &str,
    to: &Path,
    sha256: &str,
    progress: &dyn Fn(f64),
    cancel: &AtomicBool,
) -> Result<(), PrepError> {
    let part = |have: u64, total: Option<u64>| {
        if let Some(total) = total {
            progress(have as f64 / total.max(1) as f64);
        }
    };
    file_bytes(url, to, sha256, &part, cancel)
}

/// O mesmo que [`file`], com o andamento em bytes: os que já vieram e o total, se o site disser.
pub fn file_bytes(
    url: &str,
    to: &Path,
    sha256: &str,
    progress: &dyn Fn(u64, Option<u64>),
    cancel: &AtomicBool,
) -> Result<(), PrepError> {
    let (mut hash, mut have) = (Sha256::new(), 0);
    if let Ok(mut part) = File::open(to) {
        let mut block = vec![0; 1 << 20];
        loop {
            let n = part.read(&mut block)?;
            if n == 0 {
                break;
            }
            hash.update(&block[..n]);
            have += n as u64;
        }
    }
    let sha256 = sha256.to_lowercase();
    if have == 0 || hex(&hash) != sha256 {
        let response = get(url, have)?;
        if have > 0 && response.status() != 206 {
            // Este site não continua: do começo.
            (hash, have) = (Sha256::new(), 0);
        }
        let total = response.body().content_length().map(|n| n + have);
        let mut out = if have > 0 {
            File::options().append(true).open(to)?
        } else {
            File::create(to)?
        };
        // Noutra thread: uma leitura parada não pode impedir o cancelamento.
        let mut body = response.into_body().into_reader();
        let (tx, parts) = sync_channel::<io::Result<Vec<u8>>>(8);
        std::thread::spawn(move || {
            loop {
                let mut part = vec![0; 1 << 18];
                let read = body.read(&mut part).map(|n| {
                    part.truncate(n);
                    part
                });
                let last = !matches!(&read, Ok(p) if !p.is_empty());
                if tx.send(read).is_err() || last {
                    break;
                }
            }
        });
        let mut heard = Instant::now();
        loop {
            if cancel.load(Relaxed) {
                return Err(PrepError::Cancelled);
            }
            match parts.recv_timeout(Duration::from_millis(100)) {
                Ok(Ok(part)) if part.is_empty() => break,
                Ok(Ok(part)) => {
                    out.write_all(&part)?;
                    hash.update(&part);
                    have += part.len() as u64;
                    heard = Instant::now();
                    progress(have, total);
                }
                Ok(Err(e)) => return Err(PrepError::Network(e.to_string())),
                Err(RecvTimeoutError::Timeout) if heard.elapsed() < SILENCE => {}
                Err(_) => return Err(PrepError::Network("timeout".into())),
            }
        }
        if total.is_some_and(|t| have < t) {
            return Err(PrepError::Network(format!("{have}/{total:?}")));
        }
    }
    if hex(&hash) != sha256 {
        std::fs::remove_file(to)?;
        return Err(PrepError::Corrupted(url.to_owned()));
    }
    Ok(())
}

fn hex(hash: &Sha256) -> String {
    let digest = hash.clone().finalize();
    digest.iter().map(|b| format!("{b:02x}")).collect()
}

/// O primeiro SHA-256 escrito num texto.
pub fn find_sha256(text: &str) -> Option<&str> {
    let is_sha = |w: &&str| w.len() == 64 && w.bytes().all(|b| b.is_ascii_hexdigit());
    text.split(|c: char| !c.is_ascii_alphanumeric())
        .find(is_sha)
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;
    use crate::testing::Folder;
    use std::io::{BufRead, BufReader};
    use std::net::TcpListener;
    use std::sync::{Arc, Mutex};

    /// Um site que sabe continuar de onde parou. Devolve o endereço e os pedidos que recebeu.
    pub fn site(data: Vec<u8>) -> (String, Arc<Mutex<Vec<String>>>) {
        let server = TcpListener::bind("127.0.0.1:0").unwrap();
        let url = format!("http://{}/x", server.local_addr().unwrap());
        let seen = Arc::new(Mutex::new(Vec::new()));
        let log = seen.clone();
        std::thread::spawn(move || {
            for client in server.incoming().flatten() {
                let lines = BufReader::new(&client).lines().map_while(Result::ok);
                let head: Vec<String> = lines.take_while(|l| !l.is_empty()).collect();
                let range = head.iter().find_map(|l| {
                    let (key, value) = l.split_once(": ")?;
                    key.eq_ignore_ascii_case("range").then(|| value.to_owned())
                });
                let from = range.as_deref().map_or(0, |r| {
                    r["bytes=".len()..r.len() - 1].parse::<usize>().unwrap()
                });
                log.lock().unwrap().push(range.unwrap_or_default());
                let (code, rest) = (if from > 0 { 206 } else { 200 }, &data[from..]);
                let mut client = &client;
                let _ = write!(
                    client,
                    "HTTP/1.1 {code} X\r\nContent-Length: {}\r\nConnection: close\r\n\r\n",
                    rest.len()
                );
                let _ = client.write_all(rest);
            }
        });
        (url, seen)
    }

    #[test]
    fn resumes_and_checks_what_came() {
        let d = Folder::new("fetch");
        let data: Vec<u8> = (0..5_000_000_u32).map(|i| (i >> 9 ^ i) as u8).collect();
        let sha = hex(&Sha256::new_with_prefix(&data));
        let (url, seen) = site(data.clone());
        let to = d.0.join("x.part");
        let cancel = AtomicBool::new(false);
        let stop = |_| cancel.store(true, Relaxed);
        let stopped = file(&url, &to, &sha, &stop, &cancel);
        assert_eq!(stopped, Err(PrepError::Cancelled));
        let got = std::fs::metadata(&to).unwrap().len();
        assert!(got > 0 && got < data.len() as u64);

        cancel.store(false, Relaxed);
        let last = Mutex::new(0.0);
        let progress = |f| *last.lock().unwrap() = f;
        file(&url, &to, &sha.to_uppercase(), &progress, &cancel).unwrap();
        assert_eq!(*last.lock().unwrap(), 1.0);
        assert!(std::fs::read(&to).unwrap() == data);
        // Completo: não baixa de novo.
        file(&url, &to, &sha, &|_| {}, &cancel).unwrap();
        let asked = seen.lock().unwrap().clone();
        assert_eq!(asked, [String::new(), format!("bytes={got}-")]);

        std::fs::remove_file(&to).unwrap();
        let wrong = file(&url, &to, &"0".repeat(64), &|_| {}, &cancel);
        assert!(matches!(wrong, Err(PrepError::Corrupted(_))));
        assert!(!to.exists());
    }

    #[test]
    fn reads_the_published_sums() {
        let sha = "ab".repeat(32);
        assert_eq!(find_sha256(&format!("Hash : {sha}\r\n")), Some(&*sha));
        assert_eq!(find_sha256("deno.zip abc"), None);
    }
}
