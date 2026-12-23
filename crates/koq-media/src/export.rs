//! Exportar uma mistura: MP3 de 320 kbit/s ou WAV de 16 bits.

use mp3lame_encoder::{
    Bitrate, Builder, Encoder, FlushGap, FlushNoGap, InterleavedPcm, Mode, MonoPcm, Quality,
    VbrMode,
};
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

/// Voz mono para enviar pela internet: MP3 de taxa variável, que quase não gasta nas pausas. O cabeçalho do
/// LAME (atraso e sobra do codificador) vai junto: quem decodifica recebe a voz no mesmo ponto da música.
pub fn voice_mp3(voice: &[f32], rate: u32) -> Res<Vec<u8>> {
    let mut b = Builder::new().ok_or("sem memória para o LAME")?;
    b.set_num_channels(1).map_err(text)?;
    b.set_mode(Mode::Mono).map_err(text)?;
    b.set_sample_rate(rate).map_err(text)?;
    b.set_output_sample_rate(std::num::NonZeroU32::new(rate))
        .map_err(text)?;
    b.set_vbr_mode(VbrMode::Mtrh).map_err(text)?;
    b.set_vbr_quality(VOICE_QUALITY).map_err(text)?;
    b.set_quality(Quality::Good).map_err(text)?;
    b.set_to_write_vbr_tag(true).map_err(text)?;
    let mut encoder = b.build().map_err(text)?;
    let mut out = Vec::new();
    for block in voice.chunks(rate.max(1) as usize) {
        out.reserve(mp3lame_encoder::max_required_buffer_size(block.len()));
        encoder
            .encode_to_vec(MonoPcm(block), &mut out)
            .map_err(text)?;
    }
    out.reserve(7200);
    encoder.flush_to_vec::<FlushGap>(&mut out).map_err(text)?;
    // O primeiro quadro saiu vazio, só para guardar o lugar do cabeçalho.
    let mut tag = Vec::with_capacity(encoder.lame_tag_size());
    if encoder.lame_tag_encode_to_vec(&mut tag).is_some() && tag.len() <= out.len() {
        out[..tag.len()].copy_from_slice(&tag);
    }
    Ok(out)
}

/// V5 do LAME: medido numa gravação de 4 min cantada em cheio, 75 kbit/s (2,3 MB; o FLAC tem 13 MB).
const VOICE_QUALITY: Quality = Quality::Good;

#[cfg(test)]
mod tests {
    use super::*;
    use crate::decode::load_stereo;

    /// Uma voz comprimida para enviar volta no mesmo ponto da música, com a mesma duração.
    #[test]
    fn a_shared_voice_keeps_its_place() {
        for rate in [44_100u32, 48_000] {
            let n = rate as usize * 3;
            let mut x = vec![0.0f32; n];
            for (i, v) in x.iter_mut().enumerate() {
                let d = (i as f64 - 1.5 * f64::from(rate)) / 200.0;
                *v = (0.5 * (-d * d).exp() * (d * 3.0).cos()) as f32;
            }
            let mp3 = voice_mp3(&x, rate).unwrap();
            assert!(mp3.len() < 3 * 16_000, "{}", mp3.len());
            let path =
                std::env::temp_dir().join(format!("koq-voice-{rate}-{}.mp3", std::process::id()));
            std::fs::write(&path, mp3).unwrap();
            let y = load_stereo(&path, rate).unwrap();
            std::fs::remove_file(&path).unwrap();
            assert!((y.len() / 2).abs_diff(n) <= 1, "{} {n}", y.len() / 2);
            let peak = (0..y.len() / 2)
                .max_by(|a, b| y[2 * a].total_cmp(&y[2 * b]))
                .unwrap();
            assert!(peak.abs_diff(n / 2) <= 3, "{peak} {}", n / 2);
        }
    }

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
