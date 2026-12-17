//! Gravação: WAV bruto em disco enquanto canta e, no fim, a voz alinhada com a música.

use crate::hermite;
use crate::worker::MicBlock;
use std::fs::File;
use std::io::BufWriter;
use std::path::{Path, PathBuf};

/// Diferença (amostras) entre o fim de um bloco e o começo do outro que ainda é o mesmo trecho: cobre a
/// correção dos relógios, e um pulo tão curto não existe.
const JOIN: f64 = 240.0;

/// `len` amostras do arquivo a partir de `raw` caem em `music`, andando `step` por amostra.
#[derive(Clone, Copy, Debug)]
struct Piece {
    raw: usize,
    len: usize,
    music: f64,
    step: f64,
}

/// O que foi cantado numa música.
pub struct Take {
    /// Voz no tempo da música.
    pub voice: Vec<f32>,
    /// Trechos cantados, na ordem: ponto da música e duração, em amostras dela.
    pub segments: Vec<[i64; 2]>,
}

impl Take {
    /// Algum trecho foi cantado mais de uma vez.
    pub fn retakes(&self) -> bool {
        let mut s = self.segments.clone();
        s.sort_unstable();
        s.windows(2).any(|w| w[1][0] < w[0][0] + w[0][1])
    }
}

pub struct Recorder {
    path: PathBuf,
    wav: hound::WavWriter<BufWriter<File>>,
    pieces: Vec<Piece>,
    written: usize,
    next: Option<u64>,
    /// Amostras perdidas pelo caminho (preenchidas com silêncio).
    pub lost: u64,
}

impl Recorder {
    pub fn create(path: &Path, rate: u32) -> Result<Self, hound::Error> {
        let spec = hound::WavSpec {
            channels: 1,
            sample_rate: rate,
            bits_per_sample: 16,
            sample_format: hound::SampleFormat::Int,
        };
        Ok(Self {
            path: path.to_owned(),
            wav: hound::WavWriter::create(path, spec)?,
            pieces: Vec::new(),
            written: 0,
            next: None,
            lost: 0,
        })
    }

    pub fn write(&mut self, b: &MicBlock) -> Result<(), hound::Error> {
        let gap = self.next.map_or(0, |n| b.index.saturating_sub(n));
        for _ in 0..gap {
            self.wav.write_sample(0i16)?;
        }
        self.lost += gap;
        self.written += gap as usize;
        self.next = Some(b.index + b.samples.len() as u64);
        for s in b.samples {
            self.wav
                .write_sample((s.clamp(-1.0, 1.0) * 32767.0).round() as i16)?;
        }
        if let Some((music, step)) = b.music {
            self.pieces.push(Piece {
                raw: self.written,
                len: b.samples.len(),
                music,
                step,
            });
        }
        self.written += b.samples.len();
        Ok(())
    }

    /// O microfone foi reaberto: a contagem dele recomeça.
    pub fn reopened(&mut self) {
        self.next = None;
    }

    /// Fecha o WAV e devolve a voz no tempo da música: `frames` amostras, `scale` por amostra da
    /// saída (para gravar a 48 kHz com a placa a 192 kHz). Trecho recantado: vale a
    /// última vez; trecho não cantado: silêncio.
    pub fn finish(self, frames: usize, scale: f64) -> Result<Take, hound::Error> {
        self.wav.finalize()?;
        let raw: Vec<f32> = hound::WavReader::open(&self.path)?
            .samples::<i16>()
            .map(|s| s.map(|v| f32::from(v) / 32767.0))
            .collect::<Result<_, _>>()?;
        let at = |i: isize| {
            let i = usize::try_from(i).ok();
            i.and_then(|i| raw.get(i)).copied().unwrap_or(0.0)
        };
        let mut out = vec![0.0; frames];
        let mut segments: Vec<[i64; 2]> = Vec::new();
        for p in &self.pieces {
            let p = Piece {
                music: p.music * scale,
                step: p.step * scale,
                ..*p
            };
            let end = p.music + p.len as f64 * p.step;
            // Os blocos emendam a menos de uma amostra; mais que isso é pausa, pulo ou recomeço.
            let last = segments.last_mut();
            match last.filter(|s| (p.music - (s[0] + s[1]) as f64).abs() < JOIN) {
                Some(s) => s[1] = end.round() as i64 - s[0],
                None => {
                    let from = p.music.round() as i64;
                    segments.push([from, end.round() as i64 - from]);
                }
            }
            // Cada bloco tem a sua reta; arredondar igual nas duas pontas evita buracos entre eles.
            let from = (p.music.round().max(0.0) as usize).min(frames);
            let to = (end.round().max(0.0) as usize).clamp(from, frames);
            for (k, o) in (from..to).zip(&mut out[from..to]) {
                let x = p.raw as f64 + (k as f64 - p.music) / p.step;
                let i = x.floor();
                let j = i as isize;
                *o = hermite([at(j - 1), at(j), at(j + 1), at(j + 2)], (x - i) as f32);
            }
        }
        Ok(Take {
            voice: out,
            segments,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn seeks_make_segments_and_the_last_take_wins() {
        // Placa a 192 kHz, microfone e gravação a 48 kHz: a música anda 4 amostras por amostra.
        let path = std::env::temp_dir().join(format!("koq-take-{}.wav", std::process::id()));
        let mut rec = Recorder::create(&path, 48_000).unwrap();
        let mut index = 0;
        for (level, from) in [(0.2, 0.0), (0.4, 40_000.0)] {
            for k in 0..30 {
                let block = MicBlock {
                    index,
                    samples: &[level; 480],
                    music: Some((from + f64::from(k) * 1920.0 + 0.3, 4.0)),
                };
                rec.write(&block).unwrap();
                index += 480;
            }
        }
        let take = rec.finish(30_000, 0.25).unwrap();
        std::fs::remove_file(&path).unwrap();
        assert_eq!(take.segments, [[0, 14_400], [10_000, 14_400]]);
        assert!(take.retakes());
        for (at, want) in [(5_000, 0.2), (12_000, 0.4), (24_000, 0.4), (25_000, 0.0)] {
            assert!((take.voice[at] - want).abs() < 1e-3, "{at}");
        }
    }
}
