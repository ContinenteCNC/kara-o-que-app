//! Altura da voz pelo YIN e a curva de um arquivo inteiro. Mesma conta do `extract_pitch.py`.

use crate::swiftf0;
use realfft::num_complex::Complex;
use realfft::{ComplexToReal, RealFftPlanner, RealToComplex};
use std::sync::Arc;

/// Janela de análise, em amostras.
pub const WINDOW: usize = 2048;
pub const MIN_HZ: f64 = 70.0;
pub const MAX_HZ: f64 = 1100.0;
/// Limiar de periodicidade: menor = mais rígido.
pub const THRESHOLD: f64 = 0.15;
/// Volume mínimo da curva, como fração do nível típico (percentil 95) do arquivo.
pub const GATE: f64 = 0.02;
const HOP_S: f64 = 0.01;

/// Semitons relativos a C4.
pub fn semitones(hz: f64) -> f64 {
    69.0 + 12.0 * (hz / 440.0).log2() - 60.0
}

/// Frequência de uma altura: o contrário de [`semitones`].
pub fn hz(semitones: f64) -> f64 {
    440.0 * ((semitones - 9.0) / 12.0).exp2()
}

pub fn rms(x: &[f64]) -> f64 {
    (x.iter().map(|v| v * v).sum::<f64>() / x.len().max(1) as f64).sqrt()
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Detection {
    /// `None` = sem altura definida.
    pub hz: Option<f64>,
    /// Aperiodicidade: 0 = onda que se repete exatamente.
    pub cmin: f64,
}

/// Detector com as tabelas e a memória já prontas: `detect` não aloca.
pub struct Yin {
    rate: f64,
    window: usize,
    tau_min: usize,
    tau_max: usize,
    forward: Arc<dyn RealToComplex<f64>>,
    inverse: Arc<dyn ComplexToReal<f64>>,
    input: Vec<f64>,
    part: Vec<Complex<f64>>,
    whole: Vec<Complex<f64>>,
    scratch: Vec<Complex<f64>>,
    /// Soma acumulada dos quadrados.
    energy: Vec<f64>,
    /// Diferença normalizada por atraso.
    diff: Vec<f64>,
}

impl Yin {
    /// `window` precisa passar de um período da nota mais grave (70 Hz).
    pub fn new(rate: u32, window: usize) -> Self {
        let rate = f64::from(rate);
        let tau_max = (rate / MIN_HZ) as usize;
        assert!(window > tau_max, "janela menor que um período de 70 Hz");
        let size = (2 * window).next_power_of_two();
        let mut planner = RealFftPlanner::new();
        let forward = planner.plan_fft_forward(size);
        let inverse = planner.plan_fft_inverse(size);
        let scratch = forward.get_scratch_len().max(inverse.get_scratch_len());
        Self {
            rate,
            window,
            tau_min: ((rate / MAX_HZ) as usize).max(2),
            tau_max,
            input: forward.make_input_vec(),
            part: forward.make_output_vec(),
            whole: forward.make_output_vec(),
            scratch: vec![Complex::default(); scratch],
            energy: vec![0.0; window + 1],
            diff: vec![1.0; tau_max + 1],
            forward,
            inverse,
        }
    }

    pub fn window(&self) -> usize {
        self.window
    }

    /// `frame` tem `window` amostras.
    pub fn detect(&mut self, frame: &[f64], threshold: f64) -> Detection {
        assert_eq!(frame.len(), self.window);
        let (tau_min, tau_max) = (self.tau_min, self.tau_max);
        let w = self.window - tau_max;
        for (i, x) in frame.iter().enumerate() {
            self.energy[i + 1] = self.energy[i] + x * x;
        }
        // Autocorrelação pela frequência: o trecho de `w` amostras contra a janela inteira.
        self.spectrum(&frame[..w]);
        std::mem::swap(&mut self.part, &mut self.whole);
        self.spectrum(frame);
        for (a, b) in self.part.iter_mut().zip(&self.whole) {
            *a = b.conj() * *a;
        }
        // Num sinal real, o primeiro e o último são reais; o zero pode sair como -0.
        let last = self.part.len() - 1;
        self.part[0].im = 0.0;
        self.part[last].im = 0.0;
        let n = self.inverse.get_scratch_len();
        self.inverse
            .process_with_scratch(&mut self.part, &mut self.input, &mut self.scratch[..n])
            .expect("tamanhos fixos");
        let scale = 2.0 / self.input.len() as f64;
        let mut sum = 0.0;
        for tau in 1..=tau_max {
            let e = self.energy[w] + (self.energy[w + tau] - self.energy[tau]);
            let d = e - scale * self.input[tau];
            sum += d;
            self.diff[tau] = d * tau as f64 / sum.max(1e-12);
        }

        let seg = &self.diff[tau_min..tau_max];
        let cmin = seg.iter().copied().fold(f64::INFINITY, f64::min);
        let Some(first) = seg.iter().position(|v| *v < threshold) else {
            return Detection { hz: None, cmin };
        };
        let mut t = tau_min + first;
        while t + 1 < tau_max && self.diff[t + 1] < self.diff[t] {
            t += 1;
        }
        // Vértice da parábola pelos três pontos em volta do mínimo.
        let (a, b, c) = (self.diff[t - 1], self.diff[t], self.diff[t + 1]);
        let curve = a - 2.0 * b + c;
        let tau = if curve == 0.0 {
            t as f64
        } else {
            t as f64 + 0.5 * (a - c) / curve
        };
        Detection {
            hz: Some(self.rate / tau),
            cmin,
        }
    }

    /// Espectro de `x`, completado com zeros, em `part`.
    fn spectrum(&mut self, x: &[f64]) {
        self.input[..x.len()].copy_from_slice(x);
        self.input[x.len()..].fill(0.0);
        let n = self.forward.get_scratch_len();
        self.forward
            .process_with_scratch(&mut self.input, &mut self.part, &mut self.scratch[..n])
            .expect("tamanhos fixos");
    }
}

/// Curva de afinação de um arquivo, um ponto a cada `hop_s`.
#[derive(Clone, Debug)]
pub struct Curve {
    /// Semitons relativos a C4; NaN = sem voz.
    pub pitch: Vec<f32>,
    pub hop_s: f64,
    pub rms: Vec<f32>,
    /// Aperiodicidade; NaN onde o volume barrou antes.
    pub cmin: Vec<f32>,
    /// Volume mínimo usado, absoluto.
    pub gate: f64,
}

impl Curve {
    /// `progress` recebe de 0 a 1.
    pub fn extract(
        mono: &[f32],
        rate: u32,
        gate_rel: f64,
        threshold: f64,
        mut progress: impl FnMut(f64),
    ) -> Self {
        let hop = (f64::from(rate) * HOP_S).round_ties_even() as usize;
        let mut padded = vec![0.0f64; mono.len() + WINDOW];
        for (p, m) in padded[WINDOW / 2..].iter_mut().zip(mono) {
            *p = f64::from(*m);
        }
        let mut energy = Vec::with_capacity(padded.len() + 1);
        energy.push(0.0f64);
        for (i, x) in padded.iter().enumerate() {
            energy.push(energy[i] + x * x);
        }
        let frames = mono.len() / hop + 1;
        let rms: Vec<f64> = (0..frames)
            .map(|i| (energy[i * hop + WINDOW] - energy[i * hop]).max(0.0))
            .map(|e| (e / WINDOW as f64).sqrt())
            .collect();
        let gate = (gate_rel * percentile(&rms, 95.0)).max(1e-4);

        let mut yin = Yin::new(rate, WINDOW);
        let mut pitch = vec![f32::NAN; frames];
        let mut cmin = vec![f32::NAN; frames];
        for i in 0..frames {
            if rms[i] > gate {
                let d = yin.detect(&padded[i * hop..i * hop + WINDOW], threshold);
                cmin[i] = d.cmin as f32;
                if let Some(hz) = d.hz {
                    pitch[i] = semitones(hz) as f32;
                }
            }
            if i % 400 == 0 {
                progress(i as f64 / frames as f64);
            }
        }
        clean(&mut pitch);
        progress(1.0);
        Self {
            pitch,
            hop_s: hop as f64 / f64::from(rate),
            rms: rms.iter().map(|v| *v as f32).collect(),
            cmin,
            gate,
        }
    }

    /// A curva de uma gravação inteira pelo SwiftF0, o detector do microfone. Os pontos são os da rede, sem alisar nem
    /// tirar trecho curto: a curva mostra o que a voz faz.
    pub fn of_voice(mono: &[f32], rate: u32, gate_rel: f64) -> Self {
        let readings = swiftf0::read_all(mono, rate);
        let hop = f64::from(rate) * swiftf0::HOP_S;
        let rms: Vec<f64> = (0..readings.len())
            .map(|i| {
                let centre = (i as f64 * hop).round() as usize;
                let end = (centre + WINDOW / 2).min(mono.len());
                let near = &mono[centre.saturating_sub(WINDOW / 2).min(end)..end];
                let energy: f64 = near.iter().map(|s| f64::from(*s).powi(2)).sum();
                (energy / WINDOW as f64).sqrt()
            })
            .collect();
        let gate = (gate_rel * percentile(&rms, 95.0)).max(1e-4);
        let (mut pitch, mut cmin) = (Vec::new(), Vec::new());
        for (r, level) in readings.iter().zip(&rms) {
            let loud = *level > gate;
            let voiced = loud && r.confidence >= swiftf0::CONFIDENCE;
            pitch.push(if voiced {
                semitones(r.hz) as f32
            } else {
                f32::NAN
            });
            cmin.push(if loud {
                (1.0 - r.confidence) as f32
            } else {
                f32::NAN
            });
        }
        Self {
            pitch,
            hop_s: swiftf0::HOP_S,
            rms: rms.iter().map(|v| *v as f32).collect(),
            cmin,
            gate,
        }
    }

    /// Fração dos pontos com voz.
    pub fn coverage(&self) -> f64 {
        let voiced = self.pitch.iter().filter(|p| !p.is_nan()).count();
        voiced as f64 / self.pitch.len().max(1) as f64
    }
}

/// Percentil com interpolação linear, como o numpy.
pub(crate) fn percentile(x: &[f64], q: f64) -> f64 {
    if x.is_empty() {
        return 0.0;
    }
    let mut v = x.to_vec();
    v.sort_unstable_by(f64::total_cmp);
    let at = q / 100.0 * (v.len() - 1) as f64;
    let i = at as usize;
    let next = v[(i + 1).min(v.len() - 1)];
    v[i] + (next - v[i]) * at.fract()
}

/// Mediana de 5 pontos dentro de cada trecho cantado; trecho com menos de 4 pontos some.
fn clean(pitch: &mut [f32]) {
    let source = pitch.to_vec();
    let mut i = 0;
    while i < source.len() {
        let len = source[i..].iter().take_while(|p| !p.is_nan()).count();
        if len == 0 {
            i += 1;
            continue;
        }
        let run = &source[i..i + len];
        for (k, out) in pitch[i..i + len].iter_mut().enumerate() {
            if len < 4 {
                *out = f32::NAN;
                continue;
            }
            // Nas pontas repete o valor da ponta.
            let at = |d: usize| run[(k + d).saturating_sub(2).min(len - 1)];
            let mut five = [at(0), at(1), at(2), at(3), at(4)];
            five.sort_unstable_by(f32::total_cmp);
            *out = five[2];
        }
        i += len;
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::f64::consts::TAU;

    fn voice(hz: f64, rate: u32, n: usize) -> Vec<f64> {
        let w = TAU * hz / f64::from(rate);
        (0..n)
            .map(|i| i as f64 * w)
            .map(|p| 0.2 * p.sin() + 0.15 * (2.0 * p).sin() + 0.05 * (3.0 * p).sin())
            .collect()
    }

    #[test]
    fn finds_the_pitch_of_a_voice() {
        for rate in [44_100, 48_000] {
            let mut yin = Yin::new(rate, WINDOW);
            for hz in [82.4, 110.0, 220.0, 440.0, 880.0] {
                let d = yin.detect(&voice(hz, rate, WINDOW), THRESHOLD);
                let error = semitones(d.hz.unwrap()) - semitones(hz);
                assert!(error.abs() < 0.03, "{hz} Hz: {error} semitons");
            }
        }
    }

    #[test]
    fn noise_and_silence_have_no_pitch() {
        let mut yin = Yin::new(48_000, WINDOW);
        let mut rng = crate::noise::Noise::new();
        let noise: Vec<f64> = (0..WINDOW).map(|_| 0.1 * rng.normal()).collect();
        assert_eq!(yin.detect(&noise, THRESHOLD).hz, None);
        let silence = Curve::extract(&[0.0; 48_000], 48_000, GATE, THRESHOLD, |_| {});
        assert_eq!(silence.pitch.len(), 101);
        assert_eq!(silence.coverage(), 0.0);
    }

    /// A nota muda no meio: a curva inteira cai no instante certo, também nas pontas.
    #[test]
    fn a_whole_voice_by_the_network() {
        for rate in [44_100, 48_000] {
            let second = rate as usize;
            let mut x = voice(220.0, rate, 2 * second);
            x.extend(voice(330.0, rate, 2 * second));
            let mut x: Vec<f32> = x.iter().map(|s| *s as f32).collect();
            x.resize(5 * second, 0.0);
            let c = Curve::of_voice(&x, rate, GATE);
            assert_eq!(c.pitch.len(), (5.0 / c.hop_s) as usize + 1);
            for (i, p) in c.pitch.iter().enumerate() {
                let t = i as f64 * c.hop_s;
                let want = if t < 2.0 { 220.0 } else { 330.0 };
                if (0.05..1.95).contains(&t) || (2.05..3.95).contains(&t) {
                    let error = f64::from(*p) - semitones(want);
                    assert!(error.abs() < 0.2, "{t}: {p}");
                } else if t > 4.05 {
                    assert!(p.is_nan(), "{t}: {p}");
                }
            }
        }
        assert_eq!(Curve::of_voice(&[], 48_000, GATE).coverage(), 0.0);
    }

    #[test]
    fn cleans_glitches_and_crumbs() {
        let n = f32::NAN;
        let mut p = [n, 1.0, 1.0, 13.0, 1.0, 2.0, n, 5.0, 5.0, 5.0, n];
        clean(&mut p);
        assert_eq!(p[1..6], [1.0, 1.0, 1.0, 2.0, 2.0]);
        assert!(p[6..].iter().all(|v| v.is_nan()));
    }

    #[test]
    fn curve_is_centred_in_time() {
        // Meio segundo de silêncio e depois uma nota: a curva começa a 0,5 s.
        let mut x = vec![0.0f32; 24_000];
        x.extend(voice(220.0, 48_000, 24_000).iter().map(|v| *v as f32));
        let c = Curve::extract(&x, 48_000, GATE, THRESHOLD, |_| {});
        let first = c.pitch.iter().position(|p| !p.is_nan()).unwrap();
        assert!((48..=52).contains(&first), "{first}");
        assert!((c.pitch[75] - semitones(220.0) as f32).abs() < 0.01);
    }
}
