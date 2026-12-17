//! FLAC de 16 bits: mono nas gravações, estéreo no cache de tom.

use flacenc::component::BitRepr;
use flacenc::error::Verify;
use std::path::Path;

#[derive(Debug)]
pub enum FlacError {
    Encode(String),
    Io(std::io::Error),
}

/// A mesma escala da leitura: regravar um arquivo não muda nenhuma amostra. Até 96 kHz.
pub fn write_mono(path: &Path, samples: &[f32], rate: u32) -> Result<(), FlacError> {
    write(path, samples, 1, rate)
}

/// Estéreo intercalado.
pub fn write_stereo(path: &Path, samples: &[f32], rate: u32) -> Result<(), FlacError> {
    write(path, samples, 2, rate)
}

fn write(path: &Path, samples: &[f32], channels: usize, rate: u32) -> Result<(), FlacError> {
    let wrong = |e: &dyn std::fmt::Debug| FlacError::Encode(format!("{e:?}"));
    let pcm: Vec<i32> = samples
        .iter()
        .map(|s| (s * 32768.0).round().clamp(-32768.0, 32767.0) as i32)
        .collect();
    let config = flacenc::config::Encoder::default()
        .into_verified()
        .map_err(|e| wrong(&e.1))?;
    let source = flacenc::source::MemSource::from_samples(&pcm, channels, 16, rate as usize);
    let stream = flacenc::encode_with_fixed_block_size(&config, source, config.block_size)
        .map_err(|e| wrong(&e))?;
    let mut bytes = flacenc::bitsink::ByteSink::new();
    stream.write(&mut bytes).map_err(|e| wrong(&e))?;
    let mut bytes = bytes.into_inner();
    // Menor bloco = maior bloco: o último, mais curto, não conta (RFC 9639). O codificador conta, e aí o
    // symphonia acha que os blocos variam e não abre o arquivo.
    let (smallest, largest) = (8, 10..12);
    bytes.copy_within(largest, smallest);
    std::fs::write(path, bytes).map_err(FlacError::Io)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::decode::load_stereo;

    #[test]
    fn comes_back_sample_by_sample() {
        // Silêncio, uma nota e um trecho que não enche o último bloco.
        let mut x = vec![0.0f32; 10_000];
        x.extend((0..37_123).map(|i| (f64::from(i) * 0.03).sin() as f32 * 0.5));
        x.extend([1.0, -1.0, 1.5, -1.5]);
        for rate in [44_100, 48_000, 96_000] {
            let name = format!("koq-flac-{}-{rate}.flac", std::process::id());
            let path = std::env::temp_dir().join(name);
            write_mono(&path, &x, rate).unwrap();
            let y = load_stereo(&path, rate).unwrap();
            std::fs::remove_file(&path).unwrap();
            assert_eq!(y.len(), 2 * x.len());
            for (a, b) in x.iter().zip(y.as_chunks::<2>().0) {
                assert!((a.clamp(-1.0, 1.0) - b[0]).abs() < 1e-4 && b[0] == b[1]);
            }
        }
    }
}
