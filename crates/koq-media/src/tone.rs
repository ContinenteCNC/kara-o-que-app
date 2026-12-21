//! Muda o tom de uma música sem mudar o andamento, o andamento sem mudar o tom, ou os dois de uma vez,
//! com o `rubberband` (motor R3) que vem com o UVR. O programa é chamado por fora: ligar a biblioteca,
//! que é GPL, obrigaria o nosso a ser GPL.

use crate::cache;
use crate::decode::load_stereo;
use crate::flac::write_stereo;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::time::{Duration, SystemTime};

/// Semitons, para cima e para baixo.
pub const MAX: i32 = 6;
/// Andamento (% do original): mais lento, mais rápido e o passo da escolha.
pub const SLOWEST: u32 = 50;
pub const FASTEST: u32 = 150;
pub const SPEED_STEP: u32 = 5;
/// Andamento original.
pub const NORMAL: u32 = 100;

/// O andamento num valor que a tela oferece.
pub fn clamp_speed(percent: u32) -> u32 {
    let p = percent.clamp(SLOWEST, FASTEST);
    (p + SPEED_STEP / 2) / SPEED_STEP * SPEED_STEP
}

/// Quadros (estéreo) que `frames` quadros do original têm a `speed`%.
pub fn stretched(frames: usize, speed: u32) -> usize {
    (frames as f64 * f64::from(NORMAL) / f64::from(speed.max(1))).round() as usize
}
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

/// No andamento original, o mesmo nome de antes: os tons já preparados continuam valendo.
fn cached(dir: &Path, path: &Path, tone: i32, speed: u32, rate: u32) -> Option<PathBuf> {
    let key = cache::key(path, &format!("{rate}|{ENGINE}"))?;
    Some(if speed == NORMAL {
        dir.join(format!("{key}_{tone:+}.flac"))
    } else {
        dir.join(format!("{key}_{tone:+}_a{speed}.flac"))
    })
}

/// Todos estes arquivos já estão neste tom e andamento no cache.
pub fn ready(dir: &Path, files: &[&Path], tone: i32, speed: u32, rate: u32) -> bool {
    let there = |p: &&Path| cached(dir, p, tone, speed, rate).is_some_and(|c| c.is_file());
    files.iter().all(there)
}

/// `stereo`, o conteúdo de `path`, `tone` semitons acima e a `speed`% do andamento, com o tamanho de
/// [`stretched`]. `progress` recebe de 0 a 1; ligar `cancel` interrompe.
#[expect(clippy::too_many_arguments)]
pub fn shift(
    dir: &Path,
    tool: Option<&Path>,
    path: &Path,
    stereo: &[f32],
    tone: i32,
    speed: u32,
    rate: u32,
    progress: &(dyn Fn(f64) + Sync),
    cancel: &AtomicBool,
) -> Result<Vec<f32>, ToneError> {
    let target = cached(dir, path, tone, speed, rate);
    let target = target.ok_or(ToneError::Failed("sem o arquivo".into()))?;
    let length = 2 * stretched(stereo.len() / 2, speed);
    if let Ok(x) = load_stereo(&target, rate)
        && x.len() == length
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
    let result = run(tool, &work, stereo, (tone, speed), rate, progress, cancel);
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
    (tone, speed): (i32, u32),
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
    let length = 2 * stretched(stereo.len() / 2, speed);
    let size = std::fs::metadata(&input)?.len() as f64 * length as f64 / stereo.len().max(1) as f64;

    let mut command = Command::new(tool);
    command.args(["-q", "--fine", "-p", &tone.to_string()]);
    if speed != NORMAL {
        // Duração da saída sobre a da entrada.
        let ratio = f64::from(NORMAL) / f64::from(speed);
        command.args(["-t", &format!("{ratio:.9}")]);
    }
    command
        .args(["i.wav", "o.wav"])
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
    if out.len().abs_diff(length) > rate as usize / 50 {
        return Err(ToneError::Failed("o áudio ficou com outra duração".into()));
    }
    out.resize(length, 0.0);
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

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn speeds_are_steps_of_the_screen() {
        assert_eq!(clamp_speed(100), 100);
        assert_eq!(clamp_speed(10), SLOWEST);
        assert_eq!(clamp_speed(999), FASTEST);
        assert_eq!(clamp_speed(83), 85);
        assert_eq!(stretched(48_000, 80), 60_000);
        assert_eq!(stretched(48_000, 100), 48_000);
    }

    #[test]
    fn the_original_tempo_keeps_the_old_cache_names() {
        let dir = std::env::temp_dir();
        let me = std::env::current_exe().unwrap();
        let old = cached(&dir, &me, -2, NORMAL, 48_000).unwrap();
        let slow = cached(&dir, &me, -2, 80, 48_000).unwrap();
        assert!(old.to_string_lossy().ends_with("_-2.flac"));
        assert!(slow.to_string_lossy().ends_with("_-2_a80.flac"));
    }

    /// Só roda onde houver um `rubberband` no PATH (o do UVR fica fora dele).
    #[test]
    fn changes_tone_and_tempo_together() {
        let tool = Path::new("rubberband");
        if Command::new(tool).arg("--version").output().is_err() {
            return;
        }
        let dir = std::env::temp_dir().join(format!("koq-tone-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let rate = 48_000;
        let wave =
            |hz: f64, i: usize| (0.3 * (std::f64::consts::TAU * hz * i as f64 / 48e3).sin()) as f32;
        let stereo: Vec<f32> = (0..rate as usize * 3)
            .flat_map(|i| [wave(440.0, i); 2])
            .collect();
        let source = dir.join("a.flac");
        write_stereo(&source, &stereo, rate).unwrap();
        let none = AtomicBool::new(false);
        let out = shift(
            &dir,
            Some(tool),
            &source,
            &stereo,
            -2,
            80,
            rate,
            &|_| {},
            &none,
        )
        .unwrap();
        assert_eq!(out.len(), 2 * stretched(stereo.len() / 2, 80));
        // Meio segundo do meio: subidas por zero = frequência, dois semitons abaixo de 440 Hz.
        let left: Vec<f32> = out
            .iter()
            .step_by(2)
            .skip(rate as usize)
            .take(rate as usize / 2)
            .copied()
            .collect();
        let ups = left
            .windows(2)
            .filter(|w| w[0] < 0.0 && w[1] >= 0.0)
            .count() as f64
            * 2.0;
        assert!(
            (ups - 440.0 * 2f64.powf(-2.0 / 12.0)).abs() < 3.0,
            "{ups} Hz"
        );
        // A segunda vez sai do cache.
        assert!(ready(&dir, &[&source], -2, 80, rate));
        let again = shift(&dir, None, &source, &stereo, -2, 80, rate, &|_| {}, &none).unwrap();
        assert_eq!(again.len(), out.len());
        let _ = std::fs::remove_dir_all(&dir);
    }
}
