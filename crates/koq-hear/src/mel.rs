//! O que o Whisper recebe: 30 s de áudio como 128 faixas de mel a cada 10 ms, em log, com as contas do transformers.

use realfft::RealFftPlanner;
use std::f64::consts::TAU;

pub const BANDS: usize = 128;
/// Quadros em 30 s.
pub const FRAMES: usize = 3000;
const WINDOW: usize = 400;
const HOP: usize = 160;
const BINS: usize = WINDOW / 2 + 1;

/// `[BANDS][FRAMES]`, em sequência. O que passar de 30 s fica de fora.
pub fn log_mel(voice: &[f32]) -> Vec<f32> {
    let mut audio: Vec<f64> = voice.iter().map(|x| f64::from(*x)).collect();
    audio.resize(FRAMES * HOP, 0.0);
    // Bordas espelhadas, sem repetir a ponta.
    let half = WINDOW / 2;
    let n = audio.len();
    let mut padded: Vec<f64> = (1..=half).rev().map(|i| audio[i]).collect();
    padded.extend(&audio);
    padded.extend((0..half).map(|i| audio[n - 2 - i]));

    let window: Vec<f64> = (0..WINDOW)
        .map(|i| 0.5 - 0.5 * (TAU * i as f64 / WINDOW as f64).cos())
        .collect();
    let fft = RealFftPlanner::<f64>::new().plan_fft_forward(WINDOW);
    let (mut input, mut output) = (fft.make_input_vec(), fft.make_output_vec());
    let bands = filters();
    let mut out = vec![0.0; BANDS * FRAMES];
    for f in 0..FRAMES {
        let part = &padded[f * HOP..][..WINDOW];
        for ((x, s), w) in input.iter_mut().zip(part).zip(&window) {
            *x = s * w;
        }
        fft.process(&mut input, &mut output)
            .expect("os tamanhos são os do próprio plano");
        for (b, (first, weights)) in bands.iter().enumerate() {
            let power = weights.iter().zip(&output[*first..]);
            let sum: f64 = power.map(|(w, x)| w * x.norm_sqr()).sum();
            out[b * FRAMES + f] = sum.max(1e-10).log10();
        }
    }
    let top = out.iter().copied().fold(f64::MIN, f64::max) - 8.0;
    out.iter()
        .map(|x| ((x.max(top) + 4.0) / 4.0) as f32)
        .collect()
}

/// Escala de mel "slaney": reta até 1 kHz, em log depois.
fn mel_to_hz(mel: f64) -> f64 {
    if mel < 15.0 {
        mel * 200.0 / 3.0
    } else {
        1000.0 * (6.4f64.ln() / 27.0 * (mel - 15.0)).exp()
    }
}

/// Triângulos de área igual: a primeira frequência de cada um e os pesos dali em diante.
fn filters() -> Vec<(usize, Vec<f64>)> {
    let top = 15.0 + (8000.0f64 / 1000.0).ln() * 27.0 / 6.4f64.ln();
    let edges: Vec<f64> = (0..BANDS + 2)
        .map(|i| mel_to_hz(top * i as f64 / (BANDS + 1) as f64))
        .collect();
    let hz = |bin: usize| 8000.0 * bin as f64 / (BINS - 1) as f64;
    let triangle = |e: &[f64]| {
        let weight = |bin: usize| {
            let up = (hz(bin) - e[0]) / (e[1] - e[0]);
            let down = (e[2] - hz(bin)) / (e[2] - e[1]);
            up.min(down).max(0.0) * 2.0 / (e[2] - e[0])
        };
        let used: Vec<usize> = (0..BINS).filter(|b| weight(*b) > 0.0).collect();
        let first = used.first().copied().unwrap_or(0);
        (first, used.into_iter().map(weight).collect())
    };
    edges.windows(3).map(triangle).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_tone_lights_its_band() {
        let tone: Vec<f32> = (0..16_000)
            .map(|i| (TAU * 1000.0 * f64::from(i) / 16_000.0).sin() as f32)
            .collect();
        let mel = log_mel(&tone);
        assert_eq!(mel.len(), BANDS * FRAMES);
        let at = |b: usize| mel[b * FRAMES + 50];
        let best = (0..BANDS).max_by(|a, b| at(*a).total_cmp(&at(*b))).unwrap();
        // 1 kHz é o mel 15 de 45,2 em 128 faixas.
        assert!((40..=44).contains(&best), "{best}");
        // Silêncio: 8 décadas abaixo do pico.
        let top = mel.iter().copied().fold(f32::MIN, f32::max);
        assert!((top - mel[FRAMES - 1] - 2.0).abs() < 1e-5);
        assert!(log_mel(&[]).iter().all(|x| (x + 1.5).abs() < 1e-6));
    }
}
