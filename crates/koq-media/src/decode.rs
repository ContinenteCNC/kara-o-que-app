//! Um arquivo de música inteiro para a memória, em estéreo e já na taxa da saída.

use rubato::audioadapter_buffers::direct::InterleavedSlice;
use rubato::{Fft, FixedSync, Resampler};
use std::fs::File;
use std::path::Path;
use symphonia::core::codecs::audio::AudioDecoderOptions;
use symphonia::core::errors::Error;
use symphonia::core::formats::probe::Hint;
use symphonia::core::formats::{FormatOptions, FormatReader, TrackType};
use symphonia::core::io::MediaSourceStream;
use symphonia::core::meta::MetadataOptions;

#[derive(Debug)]
pub enum MediaError {
    Open(std::io::Error),
    /// Formato que não sabemos ler, ou arquivo corrompido.
    Unreadable(Error),
    NoAudio,
    Resample(String),
}

impl From<Error> for MediaError {
    fn from(e: Error) -> Self {
        Self::Unreadable(e)
    }
}

/// Duração pelo cabeçalho, sem decodificar (s). `None` se o arquivo não a informa.
pub fn duration(path: &Path) -> Option<f64> {
    let format = open(path).ok()?;
    let track = format.default_track(TrackType::Audio)?;
    let rate = track.codec_params.as_ref()?.audio()?.sample_rate?;
    Some(track.num_frames? as f64 / f64::from(rate))
}

/// Estéreo intercalado na taxa `rate`. Mono vira dois canais iguais; acima de 2, ficam os 2 primeiros.
pub fn load_stereo(path: &Path, rate: u32) -> Result<Vec<f32>, MediaError> {
    stereo(open(path)?, rate)
}

/// [`load_stereo`] de um arquivo que está na memória (`ext` = "flac", "mp3"...).
pub fn load_bytes(bytes: &'static [u8], ext: &str, rate: u32) -> Result<Vec<f32>, MediaError> {
    let mut hint = Hint::new();
    hint.with_extension(ext);
    let source = Box::new(std::io::Cursor::new(bytes));
    let format = symphonia::default::get_probe().probe(
        &hint,
        MediaSourceStream::new(source, Default::default()),
        FormatOptions::default(),
        MetadataOptions::default(),
    )?;
    stereo(format, rate)
}

fn stereo(mut format: Box<dyn FormatReader>, rate: u32) -> Result<Vec<f32>, MediaError> {
    let track = format
        .default_track(TrackType::Audio)
        .ok_or(MediaError::NoAudio)?;
    let id = track.id;
    let params = track.codec_params.as_ref().and_then(|p| p.audio());
    let mut decoder = symphonia::default::get_codecs().make_audio_decoder(
        params.ok_or(MediaError::NoAudio)?,
        &AudioDecoderOptions::default(),
    )?;
    let mut stereo = Vec::new();
    let mut block = Vec::new();
    let mut from = 0;
    while let Some(packet) = format.next_packet()? {
        if packet.track_id != id {
            continue;
        }
        let audio = match decoder.decode(&packet) {
            Ok(a) => a,
            // Um quadro estragado não derruba a música.
            Err(Error::DecodeError(_)) => continue,
            Err(e) => return Err(e.into()),
        };
        let channels = audio.spec().channels().count();
        from = audio.spec().rate();
        block.resize(audio.samples_interleaved(), 0.0f32);
        audio.copy_to_slice_interleaved(&mut block);
        for f in block.chunks_exact(channels.max(1)) {
            stereo.extend([f[0], f[usize::from(channels > 1)]]);
        }
    }
    if stereo.is_empty() {
        return Err(MediaError::NoAudio);
    }
    if from == rate {
        Ok(stereo)
    } else {
        resample(&stereo, from, rate).map_err(MediaError::Resample)
    }
}

fn open(path: &Path) -> Result<Box<dyn FormatReader>, MediaError> {
    let file = File::open(path).map_err(MediaError::Open)?;
    let mut hint = Hint::new();
    if let Some(ext) = path.extension().and_then(|e| e.to_str()) {
        hint.with_extension(ext);
    }
    Ok(symphonia::default::get_probe().probe(
        &hint,
        MediaSourceStream::new(Box::new(file), Default::default()),
        FormatOptions::default(),
        MetadataOptions::default(),
    )?)
}

fn resample(stereo: &[f32], from: u32, to: u32) -> Result<Vec<f32>, String> {
    let frames = stereo.len() / 2;
    let mut r = Fft::<f32>::new(from as usize, to as usize, 1024, 2, FixedSync::Both)
        .map_err(|e| e.to_string())?;
    let input = InterleavedSlice::new(stereo, 2, frames).map_err(|e| e.to_string())?;
    // `process_all` já desconta o atraso do filtro.
    let out = r
        .process_all(&input, frames, None)
        .map_err(|e| e.to_string())?;
    Ok(out.take_data())
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Um pulso em 0,5 s continua em 0,5 s depois de mudar a taxa.
    #[test]
    fn keeps_time_when_the_rate_changes() {
        let path = std::env::temp_dir().join(format!("koq-media-{}.wav", std::process::id()));
        let spec = hound::WavSpec {
            channels: 1,
            sample_rate: 44_100,
            bits_per_sample: 16,
            sample_format: hound::SampleFormat::Int,
        };
        let mut w = hound::WavWriter::create(&path, spec).unwrap();
        for i in 0..44_100 {
            let x = f64::from(i - 22_050) / 200.0;
            w.write_sample(((-x * x).exp() * 20_000.0) as i16).unwrap();
        }
        w.finalize().unwrap();
        let s = load_stereo(&path, 48_000).unwrap();
        std::fs::remove_file(&path).unwrap();
        let frames = s.len() / 2;
        assert!((47_990..=48_010).contains(&frames), "{frames}");
        let peak = (0..frames)
            .max_by(|a, b| s[2 * a].total_cmp(&s[2 * b]))
            .unwrap();
        assert!((23_998..=24_002).contains(&peak), "{peak}");
        assert!((s[2 * peak] - 0.61).abs() < 0.01 && s[2 * peak] == s[2 * peak + 1]);
    }
}
