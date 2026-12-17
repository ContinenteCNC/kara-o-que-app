//! Separação pelo UVR com o progresso real, bloco por bloco.
//!
//! A linha de comando do UVR só diz a etapa. A janela dele sabe a porcentagem porque roda o trabalho
//! num processo filho (`UVR_CLI.exe --uvr6-child-job`), que avisa por um canal local do Windows no
//! formato do `multiprocessing` do Python. Aqui fazemos o papel da janela. É um canal interno do UVR
//! e pode mudar: [`Failure::Unavailable`] manda usar a linha de comando.

use crate::pickle::{self, Message, call, dict, list, none, text, tuple};
use crate::uvr::{Method, Model};
use hmac::{Hmac, KeyInit, Mac};
use koq_platform::{Pipe, Tool};
use sha2::Sha256;
use std::io;
use std::path::Path;
use std::process::{Command, Stdio};
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::time::{Duration, Instant};

/// O filho conecta em ~1 s; num PC lento ou com antivírus, mais.
const CONNECT: Duration = Duration::from_secs(60);
/// Ao cancelar, o UVR para entre dois blocos; passou disto, é encerrado.
const STOP: Duration = Duration::from_secs(5);
const POLL: Duration = Duration::from_millis(50);

const CHALLENGE: &[u8] = b"#CHALLENGE#";
const DIGEST: &[u8] = b"{sha256}";

pub enum Event<'a> {
    Line(&'a str),
    Percent(f64),
    Tick,
}

#[derive(Debug, PartialEq)]
pub enum Failure {
    /// Este UVR não aceita o canal, ou falhou antes de começar a separar.
    Unavailable,
    /// Começou a separar e falhou.
    Failed(String),
    Cancelled,
}

impl From<io::Error> for Failure {
    fn from(e: io::Error) -> Self {
        Self::Failed(e.to_string())
    }
}

/// O UVR para AMD fica de fora: a linha de comando esconde antes o vídeo integrado, e o filho não.
pub fn usable(uvr: &Path) -> bool {
    !uvr.join("_rocm_sdk_core").is_dir()
}

fn random<const N: usize>() -> io::Result<[u8; N]> {
    let mut b = [0; N];
    getrandom::fill(&mut b).map_err(|e| io::Error::other(e.to_string()))?;
    Ok(b)
}

/// O mesmo que `UVR_CLI separate --defaults --format MP3`.
fn job(
    uvr: &Path,
    data: &Path,
    models: Option<&Path>,
    mix: &Path,
    out: &Path,
    m: &Model,
) -> Vec<u8> {
    let path = |p: &Path| text(&p.to_string_lossy());
    let (method, key) = match m.method {
        Method::Mdx => ("MDX-Net", "mdx_net_model"),
        Method::Vr => ("VR Architecture", "vr_model"),
    };
    let settings = dict(vec![
        ("export_path", path(out)),
        ("save_format", text("MP3")),
        (key, text(&m.name)),
    ]);
    let settings = call("uvr6.settings.schema", "Settings", vec![settings]);
    let job = vec![settings, list(vec![path(mix)]), text(method)];
    let folders = vec![path(uvr), path(data), models.map_or_else(none, path)];
    pickle::message(tuple(vec![
        text("separation"),
        call("uvr6.inference.job", "SeparationJob", job),
        call("uvr6.paths", "AppPaths", folders),
    ]))
}

/// Separa `mix` em `out`. `data` é a nossa pasta de dados do UVR; `models`, `None` = a dele.
#[expect(clippy::too_many_arguments)]
pub fn separate(
    uvr: &Path,
    data: &Path,
    models: Option<&Path>,
    mix: &Path,
    out: &Path,
    model: &Model,
    cancel: &AtomicBool,
    on: &mut dyn FnMut(Event),
) -> Result<(), Failure> {
    let key: [u8; 32] = random()?;
    let id: [u8; 8] = random()?;
    let hex = |b: &[u8]| b.iter().map(|b| format!("{b:02x}")).collect::<String>();
    let name = format!(r"\\.\pipe\kara-o-que-{}", hex(&id));
    let mut pipe = Pipe::new(&name)?;
    let log = std::fs::File::create(data.join("separar.log"))?;
    let mut child = Command::new(uvr.join("UVR_CLI.exe"));
    child
        .arg("--uvr6-child-job")
        .env("UVR6_CHILD_ADDRESS", &name)
        .env("UVR6_CHILD_KEY", hex(&key))
        .env_remove("UVR_CHILD_JOBS")
        .env_remove("UVR6_CHILD_LANGUAGE")
        .stdin(Stdio::null())
        .stdout(log.try_clone()?)
        .stderr(log);
    let mut child = Tool::spawn(&mut child).map_err(|_| Failure::Unavailable)?;
    let job = job(uvr, data, models, mix, out, model);
    let mut alive = || matches!(child.finished(), Ok(None));
    let result = talk(&mut pipe, &key, &job, &mut alive, cancel, on);
    if result.is_ok() {
        // Deixa o UVR sair sozinho; se não sair, é encerrado.
        let end = Instant::now();
        while alive() && end.elapsed() < 2 * STOP {
            std::thread::sleep(POLL);
        }
    }
    result
}

fn talk(
    pipe: &mut Pipe,
    key: &[u8],
    job: &[u8],
    alive: &mut dyn FnMut() -> bool,
    cancel: &AtomicBool,
    on: &mut dyn FnMut(Event),
) -> Result<(), Failure> {
    let start = Instant::now();
    while !pipe.connected()? {
        if cancel.load(Relaxed) {
            return Err(Failure::Cancelled);
        }
        if !alive() || start.elapsed() > CONNECT {
            return Err(Failure::Unavailable);
        }
        on(Event::Tick);
        std::thread::sleep(POLL);
    }
    if !handshake(pipe, key).unwrap_or(false) {
        return Err(Failure::Unavailable);
    }
    pipe.send(job)?;

    let mut started = false;
    let mut stopping: Option<Instant> = None;
    let mut ticked = Instant::now();
    loop {
        if cancel.load(Relaxed) && stopping.is_none() {
            stopping = Some(Instant::now());
            let _ = pipe.send(&pickle::message(tuple(vec![text("cancel")])));
        }
        if stopping.is_some_and(|t| t.elapsed() > STOP) {
            return Err(Failure::Cancelled);
        }
        if ticked.elapsed() >= 2 * POLL {
            on(Event::Tick);
            ticked = Instant::now();
        }
        let failed = |why: String| match (stopping, started) {
            (Some(_), _) => Failure::Cancelled,
            (None, true) => Failure::Failed(why),
            (None, false) => Failure::Unavailable,
        };
        let raw = match pipe.receive() {
            Ok(Some(raw)) => raw,
            Ok(None) => {
                std::thread::sleep(POLL);
                continue;
            }
            Err(e) => return Err(failed(e.to_string())),
        };
        let answer = |a| pickle::message(tuple(vec![text("answer"), a]));
        match pickle::read(&raw) {
            Some(Message::Console(line)) => {
                started |= line.contains("Running inference");
                on(Event::Line(&line));
            }
            Some(Message::Progress(p)) => on(Event::Percent(p)),
            // As respostas da linha de comando com `--defaults`.
            Some(Message::Confirm) => pipe.send(&answer(pickle::no()))?,
            Some(Message::Conflict) => {
                let keep = tuple(vec![text("keep_both"), pickle::no()]);
                pipe.send(&answer(keep))?;
            }
            Some(Message::Done(_)) if stopping.is_some() => return Err(Failure::Cancelled),
            Some(Message::Done(result)) => return result.map_err(failed),
            Some(Message::Other) => {}
            None => return Err(failed("mensagem estranha do UVR".into())),
        }
    }
}

fn sign(key: &[u8], text: &[u8]) -> Hmac<Sha256> {
    let mac = Hmac::<Sha256>::new_from_slice(key).expect("qualquer tamanho de chave serve");
    mac.chain_update(text)
}

/// Os dois lados provam que têm a chave, como o `multiprocessing.connection` do Python 3.12.
fn handshake(pipe: &mut Pipe, key: &[u8]) -> io::Result<bool> {
    let nonce: [u8; 40] = random()?;
    let challenge = [DIGEST, &nonce].concat();
    pipe.send(&[CHALLENGE, &challenge].concat())?;
    let answer = wait(pipe)?;
    let proof = answer.strip_prefix(DIGEST);
    if !proof.is_some_and(|p| sign(key, &challenge).verify_slice(p).is_ok()) {
        pipe.send(b"#FAILURE#")?;
        return Ok(false);
    }
    pipe.send(b"#WELCOME#")?;
    let theirs = wait(pipe)?;
    let Some(theirs) = theirs.strip_prefix(CHALLENGE) else {
        return Ok(false);
    };
    let proof = sign(key, theirs).finalize().into_bytes();
    pipe.send(&[DIGEST, &proof].concat())?;
    Ok(wait(pipe)? == b"#WELCOME#")
}

fn wait(pipe: &mut Pipe) -> io::Result<Vec<u8>> {
    let start = Instant::now();
    loop {
        if let Some(m) = pipe.receive()? {
            return Ok(m);
        }
        if start.elapsed() > STOP {
            return Err(io::ErrorKind::TimedOut.into());
        }
        std::thread::sleep(Duration::from_millis(5));
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::fs::File;
    use std::io::{Read, Write};

    const KEY: &[u8] = b"chave";
    const JOB: &[u8] = b"trabalho";

    /// O lado do UVR, como o `Client` do Python 3.12.
    fn connect(name: &str, key: &[u8]) -> File {
        let mut f = File::options().read(true).write(true).open(name).unwrap();
        let mut theirs = [0; 59];
        f.read_exact(&mut theirs).unwrap();
        let proof = sign(key, &theirs[11..]).finalize().into_bytes();
        f.write_all(&[DIGEST, &proof].concat()).unwrap();
        let mut welcome = [0; 9];
        f.read_exact(&mut welcome).unwrap();
        if &welcome != b"#WELCOME#" {
            return f;
        }
        let mine = [DIGEST, &[7; 40]].concat();
        f.write_all(&[CHALLENGE, &mine].concat()).unwrap();
        let mut answer = [0; 40];
        f.read_exact(&mut answer).unwrap();
        sign(key, &mine).verify_slice(&answer[8..]).unwrap();
        f.write_all(b"#WELCOME#").unwrap();
        let mut job = [0; JOB.len()];
        f.read_exact(&mut job).unwrap();
        assert_eq!(job, JOB);
        f
    }

    fn say(kind: &str, what: pickle::Piece) -> Vec<u8> {
        pickle::message(tuple(vec![text(kind), what]))
    }

    /// Conversa com um UVR que faz `uvr`; devolve o que aconteceu e as porcentagens.
    fn run(
        name: &str,
        key: &'static [u8],
        cancel: &AtomicBool,
        uvr: impl FnOnce(File) + Send + 'static,
    ) -> (Result<(), Failure>, Vec<f64>) {
        let name = format!(r"\\.\pipe\koq-live-{}-{name}", std::process::id());
        let mut pipe = Pipe::new(&name).unwrap();
        let other = std::thread::spawn(move || uvr(connect(&name, key)));
        let mut percents = Vec::new();
        let mut alive = || true;
        let result = talk(&mut pipe, KEY, JOB, &mut alive, cancel, &mut |e| {
            if let Event::Percent(p) = e {
                percents.push(p);
            }
        });
        drop(pipe);
        other.join().unwrap();
        (result, percents)
    }

    #[test]
    fn follows_the_work_and_tells_how_it_ended() {
        let cancel = AtomicBool::new(false);
        let begin = || say("console", text("File 1/1 Running inference..."));
        let half = || pickle::message(tuple(vec![text("progress"), pickle::float(50.0)]));
        let crashed = move |mut f: File| {
            f.write_all(&begin()).unwrap();
            f.write_all(&half()).unwrap();
            // Pergunta, e só segue com a resposta.
            f.write_all(&say("confirm", none())).unwrap();
            let want = pickle::message(tuple(vec![text("answer"), pickle::no()]));
            let mut got = vec![0; want.len()];
            f.read_exact(&mut got).unwrap();
            assert_eq!(got, want);
        };
        let (result, percents) = run("crash", KEY, &cancel, crashed);
        assert!(matches!(result, Err(Failure::Failed(_))));
        assert_eq!(percents, [50.0]);

        let early = move |mut f: File| f.write_all(&say("result", none())).unwrap();
        assert_eq!(
            run("early", KEY, &cancel, early).0,
            Err(Failure::Unavailable)
        );
        let wrong = run("key", b"outra", &cancel, drop);
        assert_eq!(wrong.0, Err(Failure::Unavailable));
    }

    #[test]
    fn cancelling_asks_the_uvr_to_stop() {
        let cancel = AtomicBool::new(true);
        let polite = |mut f: File| {
            let want = pickle::message(tuple(vec![text("cancel")]));
            let mut got = vec![0; want.len()];
            f.read_exact(&mut got).unwrap();
            assert_eq!(got, want);
            f.write_all(&say("result", none())).unwrap();
            std::thread::sleep(Duration::from_millis(200));
        };
        // O pedido chega mesmo se o cancelamento vier antes do trabalho começar.
        let name = format!(r"\\.\pipe\koq-live-{}-cancel", std::process::id());
        let mut pipe = Pipe::new(&name).unwrap();
        let other = std::thread::spawn(move || polite(connect(&name, KEY)));
        while !pipe.connected().unwrap() {
            std::thread::yield_now();
        }
        let result = talk(&mut pipe, KEY, JOB, &mut || true, &cancel, &mut |_| {});
        assert_eq!(result, Err(Failure::Cancelled));
        other.join().unwrap();
    }
}
