//! Instrumentos que tocam as escalas de treino: o piano gravado ([`SampledPiano`], Salamander Grand Piano,
//! CC-BY 3.0, ver `piano/README.md`) e um timbre sintetizado parecido com piano ([`SynthPiano`]).

use crate::decode;
use crate::piano_table::SAMPLES;
use koq_core::scale::Timed;
use std::sync::OnceLock;

/// Taxa dos arquivos gerados.
pub const RATE: u32 = 48_000;
/// Nível de pico do arquivo inteiro.
const PEAK: f32 = 0.7;

/// Um instrumento soma notas num áudio mono.
pub trait Instrument {
    /// Soma em `out` a nota `pitch` (UltraStar: 0 = C4) a partir da amostra `start`, segurada por `seconds`.
    fn play(&self, out: &mut [f32], rate: u32, start: usize, pitch: i32, seconds: f64);
    /// Quanto o som continua depois de soltar a nota (s).
    fn tail(&self) -> f64;
    /// Nome que vai no `.txt` (`#KOQ-EXERCISE:`): a mesma escala com outro som é outro exercício.
    fn name(&self) -> &'static str;
}

/// Frequência de uma altura do UltraStar, com o lá central em 440 Hz.
pub fn hz(pitch: i32) -> f64 {
    440.0 * 2f64.powf(f64::from(pitch - 9) / 12.0)
}

/// As notas, em mono, com o pico em [`PEAK`].
pub fn render(instrument: &dyn Instrument, notes: &[Timed], rate: u32) -> Vec<f32> {
    let at = |ms: u32| (u64::from(ms) * u64::from(rate) / 1000) as usize;
    let end = notes.iter().map(|n| n.start_ms + n.ms).max().unwrap_or(0);
    let len = at(end) + (instrument.tail() * f64::from(rate)) as usize + at(500);
    let mut out = vec![0.0f32; len];
    for n in notes {
        let seconds = f64::from(n.ms) / 1000.0;
        instrument.play(&mut out, rate, at(n.start_ms), n.pitch, seconds);
    }
    let peak = out.iter().fold(0.0f32, |m, x| m.max(x.abs()));
    if peak > 0.0 {
        let gain = PEAK / peak;
        out.iter_mut().for_each(|x| *x *= gain);
    }
    out
}

/// Timbre parecido com piano feito só com contas: parciais levemente desafinados para cima (corda dura),
/// dois "cordas" um pouco desafinadas entre si, queda rápida e depois lenta, agudos que somem antes,
/// batida do martelo e abafador ao soltar.
pub struct SynthPiano;

impl SynthPiano {
    /// Abafador: tempo da queda depois de soltar (s).
    const DAMPER: f64 = 0.08;
    /// Subida do ataque (s).
    const ATTACK: f64 = 0.004;
}

impl Instrument for SynthPiano {
    fn name(&self) -> &'static str {
        "synth"
    }

    fn tail(&self) -> f64 {
        Self::DAMPER * 6.0
    }

    fn play(&self, out: &mut [f32], rate: u32, start: usize, pitch: i32, seconds: f64) {
        let rate_f = f64::from(rate);
        let f0 = hz(pitch);
        // Graves soam mais tempo e têm mais inarmonicidade relativa nos agudos.
        let above_c4 = f64::from(pitch) / 12.0;
        let decay = (3.2 * 2f64.powf(-above_c4 * 0.6)).clamp(0.6, 8.0);
        let stiffness = 0.0004 * 2f64.powf(above_c4 * 0.5);
        let held = (seconds * rate_f) as usize;
        let len = held + (self.tail() * rate_f) as usize;
        let len = len.min(out.len().saturating_sub(start));
        if len == 0 {
            return;
        }
        let mut note = vec![0.0f64; len];
        // Martelo a 1/8 da corda: os parciais múltiplos de 8 quase somem.
        let nyquist = 0.45 * rate_f;
        for n in 1..=24u32 {
            let k = f64::from(n);
            let f = f0 * k * (1.0 + stiffness * k * k).sqrt();
            if f > nyquist.min(10_000.0) {
                break;
            }
            let hammer = (std::f64::consts::PI * k / 8.0).sin().abs() + 0.05;
            let amp = hammer / k.powf(1.25);
            let tau_slow = decay / (1.0 + 0.35 * (k - 1.0));
            let tau_fast = tau_slow * 0.18;
            // Duas cordas: a segunda 0,7 cent acima, para o batimento lento do piano.
            for (detune, weight) in [(1.0, 0.55), (2f64.powf(0.7 / 1200.0), 0.45)] {
                let w = std::f64::consts::TAU * f * detune / rate_f;
                // Oscilador por rotação: sem chamar sin() a cada amostra.
                let (c, s) = (w.cos(), w.sin());
                let (mut x, mut y) = (0.0f64, 1.0f64);
                let (fast, slow) = (
                    (-1.0 / (tau_fast * rate_f)).exp(),
                    (-1.0 / (tau_slow * rate_f)).exp(),
                );
                let (mut ef, mut es) = (0.65 * amp * weight, 0.35 * amp * weight);
                for v in note.iter_mut() {
                    *v += x * (ef + es);
                    (x, y) = (x * c + y * s, y * c - x * s);
                    ef *= fast;
                    es *= slow;
                }
            }
        }
        // Batida do martelo: ruído curto, abafado.
        let mut seed = 0x9E37_79B9_u32 ^ (pitch as u32).wrapping_mul(2_654_435_761);
        let (mut low, thump) = (0.0f64, (0.012 * rate_f) as usize);
        for (i, v) in note.iter_mut().take(thump).enumerate() {
            seed ^= seed << 13;
            seed ^= seed >> 17;
            seed ^= seed << 5;
            let white = f64::from(seed) / f64::from(u32::MAX) * 2.0 - 1.0;
            low += 0.15 * (white - low);
            *v += 0.06 * low * (1.0 - i as f64 / thump as f64);
        }
        let attack = Self::ATTACK * rate_f;
        let damper = (-1.0 / (Self::DAMPER * rate_f)).exp();
        let mut release = 1.0;
        for (i, (o, v)) in out[start..start + len].iter_mut().zip(&note).enumerate() {
            let rise = if (i as f64) < attack {
                0.5 - 0.5 * (std::f64::consts::PI * i as f64 / attack).cos()
            } else {
                1.0
            };
            if i >= held {
                release *= damper;
            }
            *o += (v * rise * release) as f32;
        }
    }
}

/// Piano Yamaha C5 gravado (Salamander Grand Piano V3, intensidade 10 de 16), de 3 em 3 semitons: cada nota
/// toca a gravação mais próxima, reamostrada até 1,5 semitom, corrigida para o temperamento igual e no mesmo
/// volume das outras (afinação e volume de cada gravação foram medidos). O abafador corta o som ao soltar, menos nos agudos, que não têm.
pub struct SampledPiano;

/// As gravações já decodificadas na taxa de [`RATE`], todas no mesmo volume: nota MIDI, amostras e erro de
/// afinação (cents).
fn recordings() -> &'static [(i32, Vec<f32>, f64)] {
    static ALL: OnceLock<Vec<(i32, Vec<f32>, f64)>> = OnceLock::new();
    ALL.get_or_init(|| {
        let mono = |bytes, gain_db: f64| {
            let gain = 10f64.powf(gain_db / 20.0) as f32;
            let stereo = decode::load_bytes(bytes, "flac", RATE).unwrap_or_default();
            stereo
                .as_chunks::<2>()
                .0
                .iter()
                .map(|f| f[0] * gain)
                .collect()
        };
        SAMPLES
            .iter()
            .map(|&(midi, bytes, cents, gain)| (midi, mono(bytes, gain), cents))
            .collect()
    })
}

impl SampledPiano {
    /// Abaixo disto o piano tem abafador (MIDI 89, fá 6).
    const DAMPED: i32 = 89;
}

impl Instrument for SampledPiano {
    fn name(&self) -> &'static str {
        "piano"
    }

    fn tail(&self) -> f64 {
        1.0
    }

    fn play(&self, out: &mut [f32], rate: u32, start: usize, pitch: i32, seconds: f64) {
        let midi = pitch + 60;
        let all = recordings();
        let Some((center, x, cents)) = all.iter().min_by_key(|r| (r.0 - midi).abs()) else {
            return;
        };
        // Passo de leitura: a distância até a nota gravada, o erro dela e a taxa de saída.
        let semitones = f64::from(midi - center) - cents / 100.0;
        let step = 2f64.powf(semitones / 12.0) * f64::from(RATE) / f64::from(rate);
        let rate_f = f64::from(rate);
        let held = (seconds * rate_f) as usize;
        let damper = if midi < Self::DAMPED { 0.1 } else { 0.6 };
        let fall = (-1.0 / (damper * rate_f)).exp();
        let len = held + (self.tail() * rate_f) as usize;
        let len = len.min(out.len().saturating_sub(start));
        let mut gain = 1.0f64;
        for (i, o) in out[start..start + len].iter_mut().enumerate() {
            let at = i as f64 * step;
            let k = at as usize;
            let Some(&a) = x.get(k) else { break };
            let b = x.get(k + 1).copied().unwrap_or(0.0);
            let frac = (at - k as f64) as f32;
            if i >= held {
                gain *= fall;
            }
            *o += (a + (b - a) * frac) * gain as f32;
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use koq_core::pitch::{Yin, semitones};

    #[test]
    fn a4_is_440() {
        assert!((hz(9) - 440.0).abs() < 1e-9);
        assert!((hz(0) - 261.6256).abs() < 1e-3);
    }

    /// O detector do programa ouve cada nota, sintetizada ou gravada, na altura certa.
    #[test]
    fn the_detector_hears_the_right_pitch() {
        let sounds: [&dyn Instrument; 2] = [&SynthPiano, &SampledPiano];
        for (sound, pitch) in sounds
            .into_iter()
            .flat_map(|s| (-17..=19).step_by(4).map(move |p| (s, p)))
        {
            let notes = [Timed {
                start_ms: 0,
                ms: 800,
                pitch,
            }];
            let audio = render(sound, &notes, RATE);
            let mut yin = Yin::new(RATE, 2048);
            let at = (0.3 * f64::from(RATE)) as usize;
            let frame: Vec<f64> = audio[at..at + 2048].iter().map(|&x| f64::from(x)).collect();
            let got = yin.detect(&frame, 0.15);
            let hz = got.hz.expect("ouviu");
            // Semitons do detector contam do dó central.
            let error = semitones(hz) - f64::from(pitch);
            assert!(error.abs() < 0.1, "{pitch}: {error}");
        }
    }

    /// As gravações variam até 8 dB entre vizinhas; tocadas, todas as notas de C2 a C6 saem no mesmo volume.
    #[test]
    fn piano_notes_have_the_same_volume() {
        let levels: Vec<f64> = (-24..=24)
            .map(|pitch| {
                let mut out = vec![0.0f32; RATE as usize];
                SampledPiano.play(&mut out, RATE, 0, pitch, 0.5);
                let head = &out[..(0.3 * f64::from(RATE)) as usize];
                let sum: f64 = head.iter().map(|x| f64::from(x * x)).sum();
                10.0 * (sum / head.len() as f64).log10()
            })
            .collect();
        let max = levels.iter().copied().fold(f64::MIN, f64::max);
        let min = levels.iter().copied().fold(f64::MAX, f64::min);
        assert!(max - min < 3.0, "{levels:.1?}");
    }

    #[test]
    fn notes_stop_after_release() {
        for sound in [&SynthPiano as &dyn Instrument, &SampledPiano] {
            stops_after_release(sound);
        }
    }

    fn stops_after_release(sound: &dyn Instrument) {
        let notes = [Timed {
            start_ms: 0,
            ms: 500,
            pitch: 0,
        }];
        let audio = render(sound, &notes, RATE);
        let rms = |a: usize, b: usize| {
            let s = &audio[a..b];
            (s.iter().map(|x| x * x).sum::<f32>() / s.len() as f32).sqrt()
        };
        let r = |s: f64| (s * f64::from(RATE)) as usize;
        assert!(rms(r(0.1), r(0.2)) > 0.05);
        // 300 ms depois de soltar, quase nada.
        assert!(rms(r(0.8), r(0.9)) < 0.002);
        assert!(audio.iter().all(|x| x.abs() <= PEAK + 1e-6));
    }
}
