//! Muda o tom de uma música sem mudar o tempo, com o `rubberband` (motor R3) que vem com o UVR. O
//! programa é chamado por fora: ligar a biblioteca, que é GPL, obrigaria o nosso a ser GPL.

use crate::cache;
use crate::decode::load_stereo;
use crate::flac::write_stereo;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::time::{Duration, SystemTime};

/// Semitons, para cima e para baixo.
pub const MAX: i32 = 6;
const CACHE_BYTES: u64 = 2_000 * 1_048_576;
/// Muda o nome no cache se o processamento mudar.
const ENGINE: &str = "r3-1";

#[derive(Debug)]
pub enum ToneError {
    /// Sem o programa que muda o tom.
    NoTool,
    Cancelled,
    Failed(String),
}

impl From<std::io::Error> for ToneError {
    fn from(e: std::io::Error) -> Self {
        Self::Failed(e.to_string())
    }
}

fn cached(dir: &Path, path: &Path, tone: i32, rate: u32) -> Option<PathBuf> {
    let key = cache::key(path, &format!("{rate}|{ENGINE}"))?;
    Some(dir.join(format!("{key}_{tone:+}.flac")))
}

/// Todos estes arquivos já estão neste tom no cache.
pub fn ready(dir: &Path, files: &[&Path], tone: i32, rate: u32) -> bool {
    let there = |p: &&Path| cached(dir, p, tone, rate).is_some_and(|c| c.is_file());
    files.iter().all(there)
}

/// `stereo`, o conteúdo de `path`, `tone` semitons acima, com o mesmo tamanho. `progress` recebe de
/// 0 a 1; ligar `cancel` interrompe.
#[expect(clippy::too_many_arguments)]
pub fn shift(
    dir: &Path,
    tool: Option<&Path>,
    path: &Path,
    stereo: &[f32],
    tone: i32,
    rate: u32,
    progress: &(dyn Fn(f64) + Sync),
    cancel: &AtomicBool,
) -> Result<Vec<f32>, ToneError> {
    let target = cached(dir, path, tone, rate).ok_or(ToneError::Failed("sem o arquivo".into()))?;
    if let Ok(x) = load_stereo(&target, rate)
        && x.len() == stereo.len()
    {
        // Usado agora: é o último a sair do cache.
        if let Ok(f) = std::fs::File::options().append(true).open(&target) {
            let _ = f.set_modified(SystemTime::now());
        }
        return Ok(x);
    }
    let tool = tool.ok_or(ToneError::NoTool)?;
    // Nomes simples: a pasta da música pode ter acentos.
    let work = target.with_extension("tmp");
    std::fs::create_dir_all(&work)?;
    let result = run(tool, &work, stereo, tone, rate, progress, cancel);
    if let Ok(x) = &result {
        let part = work.join("c.flac");
        if write_stereo(&part, x, rate).is_ok() {
            let _ = std::fs::rename(&part, &target);
        }
        prune(dir, &target);
    }
    let _ = std::fs::remove_dir_all(&work);
    result
}

fn run(
    tool: &Path,
    work: &Path,
    stereo: &[f32],
    tone: i32,
    rate: u32,
    progress: &(dyn Fn(f64) + Sync),
    cancel: &AtomicBool,
) -> Result<Vec<f32>, ToneError> {
    let wrong = |e: hound::Error| ToneError::Failed(e.to_string());
    let (input, output) = (work.join("i.wav"), work.join("o.wav"));
    let spec = hound::WavSpec {
        channels: 2,
        sample_rate: rate,
        bits_per_sample: 32,
        sample_format: hound::SampleFormat::Float,
    };
    let mut wav = hound::WavWriter::create(&input, spec).map_err(wrong)?;
    for s in stereo {
        // Metade do volume: o rubberband abaixa tudo sozinho se um pico passar do máximo.
        wav.write_sample(s * 0.5).map_err(wrong)?;
    }
    wav.finalize().map_err(wrong)?;
    let size = std::fs::metadata(&input)?.len() as f64;

    let mut command = Command::new(tool);
    command
        .args(["-q", "--fine", "-p", &tone.to_string(), "i.wav", "o.wav"])
        .current_dir(work)
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null());
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        // Sem janela preta, e com prioridade abaixo do normal.
        command.creation_flags(0x0800_0000 | 0x0000_4000);
    }
    let mut child = command.spawn()?;
    let status = loop {
        if let Some(s) = child.try_wait()? {
            break s;
        }
        if cancel.load(Relaxed) {
            let _ = child.kill();
            let _ = child.wait();
            return Err(ToneError::Cancelled);
        }
        if let Ok(m) = std::fs::metadata(&output) {
            progress((m.len() as f64 / size).min(1.0));
        }
        std::thread::sleep(Duration::from_millis(100));
    };
    if !status.success() {
        return Err(ToneError::Failed(format!("rubberband: {status}")));
    }
    let mut out = load_stereo(&output, rate).map_err(|e| ToneError::Failed(format!("{e:?}")))?;
    if out.len().abs_diff(stereo.len()) > rate as usize / 50 {
        return Err(ToneError::Failed("o áudio ficou com outra duração".into()));
    }
    out.resize(stereo.len(), 0.0);
    out.iter_mut()
        .for_each(|s| *s = (*s * 2.0).clamp(-1.0, 1.0));
    Ok(out)
}

/// Apaga os tons usados há mais tempo até caber no limite.
fn prune(dir: &Path, keep: &Path) {
    let files = std::fs::read_dir(dir).into_iter().flatten().flatten();
    let mut all: Vec<_> = files
        .filter(|e| e.path().extension().is_some_and(|x| x == "flac"))
        .filter_map(|e| {
            let m = e.metadata().ok()?;
            Some((m.modified().ok()?, m.len(), e.path()))
        })
        .collect();
    all.sort();
    let mut total: u64 = all.iter().map(|f| f.1).sum();
    for (_, size, path) in all {
        if total <= CACHE_BYTES {
            break;
        }
        if path != keep && std::fs::remove_file(path).is_ok() {
            total -= size;
        }
    }
}
