//! Carrega a música inteira: no tom e no andamento pedidos, e no mesmo volume das outras.

use crate::api::{AppError, Problem};
use crate::data::{data, lock};
use koq_audio::output::Track;
use koq_media::tone::ToneError;
use koq_media::{decode, loudness, tone};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::sync::{Arc, Mutex};

/// Um trabalho demorado por vez: quanto já andou (0 a 1), e o pedido para parar.
static PROGRESS: Mutex<Option<f64>> = Mutex::new(None);
static CANCEL: AtomicBool = AtomicBool::new(false);

/// Marca um trabalho demorado enquanto existir.
pub struct Job(());

impl Job {
    pub fn start() -> Self {
        CANCEL.store(false, Relaxed);
        *lock(&PROGRESS) = Some(0.0);
        Self(())
    }

    pub fn at(&self, done: f64) {
        *lock(&PROGRESS) = Some(done);
    }

    pub fn cancelled(&self) -> bool {
        CANCEL.load(Relaxed)
    }
}

impl Drop for Job {
    fn drop(&mut self) {
        *lock(&PROGRESS) = None;
    }
}

pub fn progress() -> Option<f64> {
    *lock(&PROGRESS)
}

pub fn cancel() {
    CANCEL.store(true, Relaxed);
}

pub struct Loaded {
    pub music: Arc<Track>,
    pub vocal: Option<Arc<Track>>,
    /// Ganho fixo de "volume igual entre músicas" já aplicado às duas faixas (dB; 0 = desligado).
    pub gain_db: f64,
}

pub fn unreadable(e: decode::MediaError) -> AppError {
    Problem::MusicUnreadable.with(format!("{e:?}"))
}

/// Só o lado esquerdo: nas gravações os dois são iguais.
pub fn load_voice(path: &Path, rate: u32) -> Result<Vec<f32>, AppError> {
    let stereo = decode::load_stereo(path, rate).map_err(unreadable)?;
    Ok(stereo.as_chunks::<2>().0.iter().map(|f| f[0]).collect())
}

fn cache() -> Result<(PathBuf, Option<PathBuf>, bool), AppError> {
    let d = data()?;
    let same_volume = d.config.get("audio", "same_volume").unwrap_or(true);
    Ok((d.dir.join("cache"), d.config.get("uvr", "dir"), same_volume))
}

fn rubberband(uvr: Option<PathBuf>) -> Option<PathBuf> {
    let exe = koq_platform::uvr_folder(uvr)?.join("rubberband.exe");
    exe.is_file().then_some(exe)
}

/// O programa que faz o vídeo; vem com o UVR.
#[cfg(windows)]
pub fn ffmpeg() -> Option<PathBuf> {
    let exe = koq_platform::uvr_folder(cache().ok()?.1)?.join("ffmpeg.exe");
    exe.is_file().then_some(exe)
}

/// Fora do Windows não há UVR: vale o do sistema.
#[cfg(not(windows))]
#[allow(clippy::unnecessary_wraps)]
pub fn ffmpeg() -> Option<PathBuf> {
    Some("ffmpeg".into())
}

/// Dá para mudar o tom e o andamento neste computador.
pub fn can_change_tone() -> bool {
    cache().is_ok_and(|c| rubberband(c.1).is_some())
}

/// Tom e andamento como estão no arquivo: nada a preparar.
pub fn untouched(tone: i32, speed: u32) -> bool {
    tone == 0 && speed == tone::NORMAL
}

/// Este tom e andamento já foram preparados e abrem na hora.
pub fn tone_ready(files: &[&Path], tone: i32, speed: u32, rate: u32) -> bool {
    untouched(tone, speed)
        || cache().is_ok_and(|c| tone::ready(&c.0.join("tone"), files, tone, speed, rate))
}

/// `tone` em semitons, `speed` em % do andamento original.
pub fn load_song(
    music: &Path,
    vocal: Option<&Path>,
    tone: i32,
    speed: u32,
    rate: u32,
) -> Result<Loaded, AppError> {
    let (cache, uvr, same_volume) = cache()?;
    let changed = !untouched(tone, speed);
    let tool = if changed { rubberband(uvr) } else { None };
    let job = changed.then(Job::start);
    let parts = Mutex::new([0.0, 0.0]);
    let files = if vocal.is_some() { 2.0 } else { 1.0 };
    let load = |path: &Path, part: usize| -> Result<(Vec<f32>, Option<f64>), AppError> {
        let x = decode::load_stereo(path, rate).map_err(unreadable)?;
        // O volume é medido no tom e andamento originais, e só na música: a voz original acompanha.
        let lufs = (same_volume && part == 0)
            .then(|| loudness::of_file(path, &x, rate, &cache.join("loudness.txt")))
            .flatten();
        let Some(job) = &job else {
            return Ok((x, lufs));
        };
        let progress = |f: f64| {
            let mut p = lock(&parts);
            p[part] = f;
            job.at((p[0] + p[1]) / files);
        };
        let dir = cache.join("tone");
        let tool = tool.as_deref();
        let x = tone::shift(&dir, tool, path, &x, tone, speed, rate, &progress, &CANCEL);
        progress(1.0);
        match x {
            Ok(x) => Ok((x, lufs)),
            Err(ToneError::NoTool) => Err(Problem::ToneToolMissing.into()),
            Err(ToneError::Cancelled) => Err(Problem::Cancelled.into()),
            Err(ToneError::Failed(e)) => Err(Problem::ToneFailed.with(e)),
        }
    };
    let (music, vocal) = std::thread::scope(|s| {
        let vocal = vocal.map(|v| s.spawn(|| load(v, 1)));
        let music = load(music, 0);
        let stopped = |_| Err(Problem::MusicUnreadable.with("a leitura parou"));
        (music, vocal.map(|v| v.join().unwrap_or_else(stopped)))
    });
    let (music, lufs) = music?;
    let gain_db = if lufs.is_some() {
        loudness::gain_db(lufs)
    } else {
        0.0
    };
    let gain = 10f64.powf(gain_db / 20.0) as f32;
    let track = |mut samples: Vec<f32>| {
        if lufs.is_some() {
            samples.iter_mut().for_each(|s| *s *= gain);
        }
        Arc::new(Track { samples })
    };
    Ok(Loaded {
        music: track(music),
        vocal: vocal.transpose()?.map(|v| track(v.0)),
        gain_db,
    })
}
