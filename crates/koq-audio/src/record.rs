//! Gravação: WAV bruto em disco enquanto canta e, no fim, a voz alinhada com a música.

use crate::hermite;
use crate::worker::MicBlock;
use std::fs::File;
use std::io::BufWriter;
use std::path::{Path, PathBuf};

/// `len` amostras do arquivo a partir de `raw` caem em `music`, andando `step` por amostra.
#[derive(Clone, Copy, Debug)]
struct Piece {
    raw: usize,
    len: usize,
    music: f64,
    step: f64,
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

    /// Fecha o WAV e devolve a voz no tempo da música (`frames` amostras). Trecho recantado: vale a
    /// última vez; trecho não cantado: silêncio.
    pub fn finish(self, frames: usize) -> Result<Vec<f32>, hound::Error> {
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
        for p in &self.pieces {
            let end = p.music + p.len as f64 * p.step;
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
        Ok(out)
    }
}
