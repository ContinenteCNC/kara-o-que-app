//! Roda um programa até o fim, linha por linha, podendo parar no meio.

use crate::PrepError;
use koq_platform::Tool;
use std::io::{BufRead, BufReader, Read};
use std::process::{Command, ExitStatus, Stdio};
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::sync::mpsc::{RecvTimeoutError, Sender, channel};
use std::time::{Duration, Instant};

const TICK: Duration = Duration::from_millis(100);
/// Linhas guardadas para explicar uma falha.
const TAIL: usize = 40;

pub struct Finished {
    pub status: ExitStatus,
    tail: Vec<String>,
}

impl Finished {
    /// As últimas linhas, da mais antiga à mais nova.
    pub fn lines(&self) -> &[String] {
        &self.tail
    }

    /// A última linha de erro, senão a última linha.
    pub fn error(&self) -> String {
        let is_error = |l: &&String| l.to_uppercase().starts_with("ERROR");
        let line = self.tail.iter().rfind(is_error).or(self.tail.last());
        match line {
            Some(l) => l.chars().take(200).collect(),
            None => self.status.to_string(),
        }
    }
}

/// `on_line` recebe cada linha, e `on_tick` roda umas 10 vezes por segundo.
pub fn run(
    command: &mut Command,
    cancel: &AtomicBool,
    mut on_line: impl FnMut(&str),
    mut on_tick: impl FnMut(),
) -> Result<Finished, PrepError> {
    command
        .stdin(Stdio::null())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped());
    let mut tool = Tool::spawn(command)?;
    let (tx, lines) = channel();
    if let Some(out) = tool.child().stdout.take() {
        read(out, tx.clone());
    }
    if let Some(err) = tool.child().stderr.take() {
        read(err, tx);
    }
    let mut tail = Vec::new();
    let mut closed = false;
    let mut ended: Option<(ExitStatus, Instant)> = None;
    let mut ticked = Instant::now();
    loop {
        if cancel.load(Relaxed) {
            return Err(PrepError::Cancelled);
        }
        if closed {
            std::thread::sleep(TICK);
        } else {
            match lines.recv_timeout(TICK) {
                Ok(line) => {
                    on_line(&line);
                    if tail.len() == TAIL {
                        tail.remove(0);
                    }
                    tail.push(line);
                }
                Err(RecvTimeoutError::Timeout) => {}
                Err(RecvTimeoutError::Disconnected) => closed = true,
            }
        }
        if ticked.elapsed() >= TICK {
            on_tick();
            ticked = Instant::now();
        }
        if ended.is_none() {
            ended = tool.finished()?.map(|s| (s, Instant::now()));
        }
        // Algo que ele abriu pode segurar a saída depois do fim: espera só um pouco.
        if let Some((status, at)) = ended
            && (closed || at.elapsed() > Duration::from_secs(5))
        {
            return Ok(Finished { status, tail });
        }
    }
}

fn read(from: impl Read + Send + 'static, to: Sender<String>) {
    std::thread::spawn(move || {
        let mut from = BufReader::new(from);
        let mut line = Vec::new();
        while from.read_until(b'\n', &mut line).is_ok_and(|n| n > 0) {
            // Uma linha que se reescreve (`\r`) chega como várias.
            for part in String::from_utf8_lossy(&line).split('\r') {
                let part = part.trim_end();
                if !part.is_empty() && to.send(part.to_owned()).is_err() {
                    return;
                }
            }
            line.clear();
        }
    });
}

#[cfg(all(test, windows))]
mod tests {
    use super::*;

    fn cmd(script: &str) -> Command {
        let mut c = Command::new("cmd");
        c.args(["/c", script]);
        c
    }

    #[test]
    fn tells_the_error_and_stops_when_asked() {
        let cancel = AtomicBool::new(false);
        let mut seen = Vec::new();
        let script = "echo ERROR: b 1>&2& ping -n 2 127.0.0.1 >nul& echo c& exit 3";
        let end = run(
            &mut cmd(script),
            &cancel,
            |l| seen.push(l.to_owned()),
            || {},
        );
        let end = end.ok().unwrap();
        assert_eq!((end.status.code(), &*end.error()), (Some(3), "ERROR: b"));
        assert_eq!(seen, ["ERROR: b", "c"]);
        let start = Instant::now();
        let stopped = run(
            &mut cmd("ping -n 30 127.0.0.1"),
            &cancel,
            |_| {},
            || cancel.store(true, Relaxed),
        );
        assert!(matches!(stopped, Err(PrepError::Cancelled)));
        assert!(start.elapsed() < Duration::from_secs(5));
    }
}
