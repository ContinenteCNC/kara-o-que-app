//! Exportar uma mistura: MP3 de 320 kbit/s ou WAV de 16 bits.

use mp3lame_encoder::{Bitrate, Builder, Encoder, FlushNoGap, InterleavedPcm, Quality};
use std::fs::File;
use std::io::{BufWriter, Write};
use std::path::Path;

type Res<T> = Result<T, String>;

fn text(e: impl std::fmt::Debug) -> String {
    format!("{e:?}")
}

pub enum Writer {
    Mp3 {
        encoder: Box<Encoder>,
        file: BufWriter<File>,
        buffer: Vec<u8>,
    },
    Wav(hound::WavWriter<BufWriter<File>>),
}

impl Writer {
    pub fn mp3(path: &Path, rate: u32) -> Res<Self> {
        let mut b = Builder::new().ok_or("sem memória para o LAME")?;
        b.set_num_channels(2).map_err(text)?;
        b.set_sample_rate(rate).map_err(text)?;
        b.set_brate(Bitrate::Kbps320).map_err(text)?;
        b.set_quality(Quality::Best).map_err(text)?;
        Ok(Self::Mp3 {
            encoder: Box::new(b.build().map_err(text)?),
            file: BufWriter::new(File::create(path).map_err(text)?),
            buffer: Vec::new(),
        })
    }

    pub fn wav(path: &Path, rate: u32) -> Res<Self> {
        let spec = hound::WavSpec {
            channels: 2,
            sample_rate: rate,
            bits_per_sample: 16,
            sample_format: hound::SampleFormat::Int,
        };
        hound::WavWriter::create(path, spec)
            .map(Self::Wav)
            .map_err(text)
    }

    /// Estéreo intercalado.
    pub fn write(&mut self, stereo: &[f32]) -> Res<()> {
        match self {
            Self::Mp3 {
                encoder,
                file,
                buffer,
            } => {
                buffer.clear();
                buffer.reserve(mp3lame_encoder::max_required_buffer_size(stereo.len() / 2));
                encoder
                    .encode_to_vec(InterleavedPcm(stereo), buffer)
                    .map_err(text)?;
                file.write_all(buffer).map_err(text)
            }
            Self::Wav(w) => {
                for s in stereo {
                    let v = (s * 32768.0).round().clamp(-32768.0, 32767.0);
                    w.write_sample(v as i16).map_err(text)?;
                }
                Ok(())
            }
        }
    }

    pub fn finish(self) -> Res<()> {
        match self {
            Self::Mp3 {
                mut encoder,
                mut file,
                mut buffer,
            } => {
                buffer.clear();
                buffer.reserve(7200);
                encoder
                    .flush_to_vec::<FlushNoGap>(&mut buffer)
                    .map_err(text)?;
                file.write_all(&buffer).map_err(text)?;
                file.flush().map_err(text)
            }
            Self::Wav(w) => w.finalize().map_err(text),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::decode::load_stereo;

    #[test]
    fn what_is_written_can_be_heard() {
        let x: Vec<f32> = (0..96_000)
            .map(|i| 0.3 * (i as f32 / 2.0 * 0.0576).sin())
            .collect();
        for ext in ["mp3", "wav"] {
            let path =
                std::env::temp_dir().join(format!("koq-export-{}.{ext}", std::process::id()));
            let mut w = match ext {
                "mp3" => Writer::mp3(&path, 48_000).unwrap(),
                _ => Writer::wav(&path, 48_000).unwrap(),
            };
            x.chunks(1024).for_each(|c| w.write(c).unwrap());
            w.finish().unwrap();
            let y = load_stereo(&path, 48_000).unwrap();
            std::fs::remove_file(&path).unwrap();
            assert!(y.len().abs_diff(x.len()) < 2 * 2400, "{}", y.len());
            let rms = |x: &[f32]| (x.iter().map(|v| v * v).sum::<f32>() / x.len() as f32).sqrt();
            assert!((rms(&y[20_000..80_000]) - 0.212).abs() < 0.004);
        }
    }
}
