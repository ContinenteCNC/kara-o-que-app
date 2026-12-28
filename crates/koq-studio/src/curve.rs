//! Afinação do vocal a cada 10 ms: altura (semitons, 0 = C4), certeza e volume. O SwiftF0 manda; o YIN é a segunda opinião.

use crate::criteria::Criteria;
use crate::math::percentile;
use koq_core::pitch::semitones;
use koq_core::swiftf0;
use realfft::RealFftPlanner;
use realfft::num_complex::Complex;

/// Taxa do áudio que a análise recebe.
pub const RATE: u32 = 16_000;
const HOP: usize = 160;
/// Segundos entre dois pontos: a grade de tempo de tudo.
pub const STEP: f64 = 0.01;

/// Altura (vale mesmo com certeza baixa) e certeza, de 0 a 1.
#[derive(Clone, Debug, Default)]
pub struct Track {
    pub pitch: Vec<f64>,
    pub conf: Vec<f64>,
}

#[derive(Clone, Debug, Default)]
pub struct Curve {
    pub main: Track,
    pub second: Track,
    pub level: Vec<f64>,
    /// Volume abaixo disto é silêncio.
    pub gate: f64,
}

impl Curve {
    /// `voice`: mono a [`RATE`].
    pub fn read(voice: &[f32], c: &Criteria) -> Self {
        let level = levels(voice, c);
        let gate = c.voice_level * percentile(&level, c.level_typical);
        let (main, second) = std::thread::scope(|s| {
            let main = s.spawn(|| swift(voice, level.len()));
            (main.join().expect("o SwiftF0 não falha"), yin(voice, c))
        });
        Self {
            main,
            second,
            level,
            gate,
        }
    }

    pub fn len(&self) -> usize {
        self.level.len()
    }

    pub fn is_empty(&self) -> bool {
        self.level.is_empty()
    }
}

/// Volume em volta de cada ponto.
pub fn levels(voice: &[f32], c: &Criteria) -> Vec<f64> {
    let half = c.level_window / 2;
    let mut energy = vec![0.0; voice.len() + 1];
    for (i, x) in voice.iter().enumerate() {
        energy[i + 1] = energy[i] + f64::from(*x).powi(2);
    }
    let level = |i: usize| {
        let centre = i * HOP;
        let from = centre.saturating_sub(half).min(voice.len());
        let to = (centre + half).min(voice.len());
        ((energy[to] - energy[from]).max(0.0) / (2 * half) as f64).sqrt()
    };
    (0..voice.len() / HOP + 1).map(level).collect()
}

fn swift(voice: &[f32], points: usize) -> Track {
    let readings = swiftf0::read_plain(voice);
    let mut out = Track::default();
    for i in 0..points {
        // Quadro mais próximo: misturar dois quadros inventaria alturas entre oitavas.
        let at = (i as f64 * STEP / swiftf0::HOP_S).round() as usize;
        let r = readings[at.min(readings.len() - 1)];
        out.pitch.push(semitones(r.hz.max(1.0)));
        out.conf.push(r.confidence);
    }
    out
}

/// YIN com a altura do menor mínimo quando nada passa do limiar, para haver sempre uma opinião com a sua certeza.
fn yin(voice: &[f32], c: &Criteria) -> Track {
    let points = voice.len() / HOP + 1;
    let threads = std::thread::available_parallelism().map_or(1, |n| n.get().min(4));
    let mut out = vec![(0.0, 0.0); points];
    let share = points.div_ceil(threads);
    std::thread::scope(|s| {
        for (k, part) in out.chunks_mut(share).enumerate() {
            s.spawn(move || yin_part(voice, c, k * share, part));
        }
    });
    let (pitch, conf) = out.into_iter().unzip();
    Track { pitch, conf }
}

fn yin_part(voice: &[f32], c: &Criteria, first: usize, out: &mut [(f64, f64)]) {
    let window = c.yin_window;
    let low = (f64::from(RATE) / swiftf0::MAX_HZ) as usize;
    let high = (f64::from(RATE) / swiftf0::MIN_HZ) as usize;
    let size = (2 * window + high).next_power_of_two();
    let mut planner = RealFftPlanner::<f64>::new();
    let (forward, inverse) = (
        planner.plan_fft_forward(size),
        planner.plan_fft_inverse(size),
    );
    let mut input = forward.make_input_vec();
    let mut part = forward.make_output_vec();
    let mut whole = forward.make_output_vec();
    let mut frame = vec![0.0; window + high];
    let mut energy = vec![0.0; frame.len() + 1];
    let mut diff = vec![1.0; high + 1];
    for (k, out) in out.iter_mut().enumerate() {
        // O quadro fica centrado no ponto.
        let from = ((first + k) * HOP + high / 2) as isize - (window / 2 + high) as isize;
        for (i, x) in frame.iter_mut().enumerate() {
            let at = usize::try_from(from + i as isize).ok();
            *x = at.and_then(|i| voice.get(i)).map_or(0.0, |s| f64::from(*s));
            energy[i + 1] = energy[i] + *x * *x;
        }
        input.fill(0.0);
        input[..window].copy_from_slice(&frame[..window]);
        forward
            .process(&mut input, &mut part)
            .expect("tamanhos fixos");
        input.fill(0.0);
        input[..frame.len()].copy_from_slice(&frame);
        forward
            .process(&mut input, &mut whole)
            .expect("tamanhos fixos");
        for (a, b) in part.iter_mut().zip(&whole) {
            *a = a.conj() * *b;
        }
        let last = part.len() - 1;
        part[0] = Complex::new(part[0].re, 0.0);
        part[last] = Complex::new(part[last].re, 0.0);
        inverse
            .process(&mut part, &mut input)
            .expect("tamanhos fixos");
        let mut sum = 0.0;
        for tau in 1..=high {
            let both = energy[window] + energy[window + tau] - energy[tau];
            let d = both - 2.0 * input[tau] / size as f64;
            sum += d;
            diff[tau] = d * tau as f64 / sum.max(1e-12);
        }
        let seg = &diff[low..high];
        let below = seg.iter().position(|v| *v < c.yin_threshold);
        let mut at = below.unwrap_or_else(|| crate::math::argmin(seg.iter().copied()));
        while at + 1 < seg.len() && seg[at + 1] < seg[at] {
            at += 1;
        }
        let hz = f64::from(RATE) / (low + at) as f64;
        *out = (semitones(hz), 1.0 - seg[at].min(1.0));
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn both_detectors_hear_the_same_note() {
        let voice: Vec<f32> = (0..RATE)
            .map(|i| {
                let p = std::f64::consts::TAU * 220.0 * f64::from(i) / f64::from(RATE);
                (0.1 * (p.sin() + (2.0 * p).sin() / 2.0 + (3.0 * p).sin() / 3.0)) as f32
            })
            .collect();
        let c = Curve::read(&voice, &Criteria::default());
        assert_eq!(
            (c.len(), c.main.pitch.len(), c.second.pitch.len()),
            (101, 101, 101)
        );
        for i in 15..85 {
            assert!((c.main.pitch[i] + 3.0).abs() < 0.1, "{}", c.main.pitch[i]);
            assert!(
                (c.second.pitch[i] + 3.0).abs() < 0.3,
                "{}",
                c.second.pitch[i]
            );
            assert!(c.main.conf[i] > 0.9 && c.second.conf[i] > 0.9);
            assert!(c.level[i] > c.gate);
        }
    }

    #[test]
    fn silence_and_nothing_do_not_break() {
        let c = Curve::read(&[], &Criteria::default());
        assert_eq!(c.len(), 1);
        let c = Curve::read(&vec![0.0; 16_000], &Criteria::default());
        assert!(
            c.second
                .conf
                .iter()
                .chain(&c.main.pitch)
                .all(|v| v.is_finite())
        );
    }
}
