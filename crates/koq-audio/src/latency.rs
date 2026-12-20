//! Latência de ida e volta: a mesma conta do `latency_test.py` (1.3.1) do programa em Python.
//!
//! Toca piados curtos e procura cada um no sinal do microfone por correlação cruzada: o
//! deslocamento do pico é o atraso. 5 s de silêncio antes, porque o começo do stream assenta.

use crate::engine::Engine;
use crate::output::{Command, Song, Track};
use crate::worker::MicWorker;
use realfft::RealFftPlanner;
use realfft::num_complex::Complex;
use std::sync::Arc;
use std::time::{Duration, Instant};

const BURSTS: usize = 10;
const SPACING: f64 = 0.6;
const BURST_LEN: f64 = 0.03;
pub const WARMUP: f64 = 5.0;
const LEAD_IN: f64 = 1.0;
const TAIL: f64 = 0.8;
const MAX_LAG: f64 = 0.5;
const AMP: f32 = 0.3;
const MIN_SNR: f64 = 8.0;
const MAX_RESID_MS: f64 = 1.0;
const SETTLE_TOL_MS: f64 = 0.25;
const MAX_SETTLE_FRAC: f64 = 0.3;
const DRIFT_WARN_PPM: f64 = 50.0;
const MIN_DRIFT_SPAN: f64 = 3.0;

pub struct TestSignal {
    /// Mono, para tocar igual nos dois canais.
    pub signal: Vec<f32>,
    starts: Vec<usize>,
    burst: Vec<f32>,
    rate: f64,
}

/// `seconds`: só a parte com piados (0 = os 10 de sempre).
pub fn test_signal(rate: u32, seconds: f64, warmup: f64) -> TestSignal {
    let fs = f64::from(rate);
    let n = (BURST_LEN * fs).round() as usize;
    let burst: Vec<f32> = (0..n)
        .map(|i| {
            let t = i as f64 / fs;
            let phase = std::f64::consts::TAU * (500.0 * t + 0.5 * 4500.0 / BURST_LEN * t * t);
            let hann = 0.5 - 0.5 * (std::f64::consts::TAU * i as f64 / (n - 1) as f64).cos();
            (phase.sin() * hann) as f32
        })
        .collect();
    let count = BURSTS.max(((seconds - LEAD_IN - TAIL - MAX_LAG) / SPACING).max(0.0) as usize + 1);
    let starts: Vec<usize> = (0..count)
        .map(|i| ((warmup + LEAD_IN + i as f64 * SPACING) * fs) as usize)
        .collect();
    let total = starts[count - 1] + n + ((MAX_LAG + TAIL) * fs) as usize;
    let mut signal = vec![0.0; total];
    for &s in &starts {
        for (o, b) in signal[s..s + n].iter_mut().zip(&burst) {
            *o = AMP * b;
        }
    }
    TestSignal {
        signal,
        starts,
        burst,
        rate: fs,
    }
}

#[derive(Clone, Debug)]
pub struct Latency {
    /// Piados ouvidos com clareza e piados tocados.
    pub heard: usize,
    pub played: usize,
    /// Atraso do trecho estável.
    pub ms: f64,
    pub drift_ppm: f64,
    pub drifting: bool,
    /// Maior distância de um piado estável até a reta.
    pub max_resid_ms: f64,
    /// Quanto o primeiro piado estava fora do valor estável.
    pub transient_ms: f64,
    pub noise_db: f64,
    pub peak_db: f64,
    pub ok: bool,
}

#[derive(Debug)]
pub enum MeasureError {
    /// O dispositivo parou no meio.
    Lost,
    /// O microfone não ouviu nada do que foi tocado.
    Silent,
}

pub struct Measured {
    pub latency: Latency,
    /// Parte que o Windows não informa: conversores, ar, rádio.
    pub hardware_ms: f64,
    pub roundtrip_ms: f64,
}

/// Toca os piados e ouve o microfone, encostado no fone. Troca a música que estiver carregada.
pub fn measure(engine: &mut Engine, worker: &mut MicWorker) -> Result<Measured, MeasureError> {
    // Folga para enxergar também atrasos um pouco negativos (laço interno do Windows).
    const SHIFT_S: f64 = 0.1;
    let sig = test_signal(engine.out_rate, 0.0, WARMUP);
    let before = std::mem::replace(&mut worker.hardware_s, -SHIFT_S);
    let mut heard = vec![0.0f32; sig.signal.len()];
    engine.control.output.set_volumes(1.0, 0.0);
    engine.control.send(Command::Load(Song {
        instrumental: Arc::new(Track {
            samples: sig.signal.iter().flat_map(|s| [*s, *s]).collect(),
        }),
        vocal: None,
        extra: None,
        looped: false,
    }));
    engine.control.send(Command::Play);
    let seconds = sig.signal.len() as f64 / sig.rate + 1.0;
    let until = Instant::now() + Duration::from_secs_f64(seconds);
    while Instant::now() < until {
        if engine.timing.broken() {
            worker.hardware_s = before;
            return Err(MeasureError::Lost);
        }
        worker.poll(&mut |b| {
            let Some((from, step)) = b.music else { return };
            // Cada amostra da música recebe a do microfone que a ouviu, interpolada.
            let last = from + step * (b.samples.len() - 1) as f64;
            for i in from.ceil().max(0.0) as usize..=(last + step).max(0.0) as usize {
                let at = (i as f64 - from) / step;
                let k = at as usize;
                let Some(a) = b.samples.get(k) else { break };
                let next = b.samples.get(k + 1).unwrap_or(a);
                if let Some(h) = heard.get_mut(i) {
                    *h = a + (next - a) * (at - k as f64) as f32;
                }
            }
        });
        std::thread::sleep(Duration::from_millis(10));
    }
    worker.hardware_s = before;
    let latency = analyze(&heard, &sig);
    if latency.ms.is_nan() {
        return Err(MeasureError::Silent);
    }
    let hardware_ms = latency.ms - SHIFT_S * 1000.0;
    let (out_ms, in_ms) = engine.timing.reported_ms();
    Ok(Measured {
        latency,
        hardware_ms,
        roundtrip_ms: hardware_ms + out_ms + in_ms,
    })
}

/// Reta por mínimos quadrados: (valor em t = 0, inclinação).
fn line(t: &[f64], y: &[f64]) -> (f64, f64) {
    let n = t.len() as f64;
    let (mt, my) = (t.iter().sum::<f64>() / n, y.iter().sum::<f64>() / n);
    let sxy: f64 = t.iter().zip(y).map(|(t, y)| (t - mt) * (y - my)).sum();
    let sxx: f64 = t.iter().map(|t| (t - mt).powi(2)).sum();
    let b = if sxx > 0.0 { sxy / sxx } else { 0.0 };
    (my - b * mt, b)
}

fn median(v: &mut [f64]) -> f64 {
    v.sort_by(f64::total_cmp);
    let m = v.len() / 2;
    if v.len() % 2 == 1 {
        v[m]
    } else {
        0.5 * (v[m - 1] + v[m])
    }
}

fn db(x: f64) -> f64 {
    20.0 * x.max(1e-9).log10()
}

/// `rec[k]`: o que o microfone ouviu quando a amostra `k` do sinal tocou.
pub fn analyze(rec: &[f32], sig: &TestSignal) -> Latency {
    let fs = sig.rate;
    let l = sig.burst.len();
    let w = (MAX_LAG * fs) as usize + l;
    let nfft = (w + l).next_power_of_two();
    let mut planner = RealFftPlanner::<f64>::new();
    let (fwd, inv) = (
        planner.plan_fft_forward(nfft),
        planner.plan_fft_inverse(nfft),
    );
    let spectrum = |x: &[f32]| -> Vec<Complex<f64>> {
        let mut t = vec![0.0; nfft];
        for (t, x) in t.iter_mut().zip(x) {
            *t = f64::from(*x);
        }
        let mut f = fwd.make_output_vec();
        fwd.process(&mut t, &mut f).expect("tamanhos fixos");
        f
    };
    let b = spectrum(&sig.burst);
    let (mut lags, mut times) = (Vec::new(), Vec::new());
    for &s in &sig.starts {
        let mut f = spectrum(&rec[s.min(rec.len())..(s + w).min(rec.len())]);
        for (x, y) in f.iter_mut().zip(&b) {
            *x *= y.conj();
        }
        // A volta para o tempo exige parte imaginária nula nas duas pontas.
        f[0].im = 0.0;
        f[nfft / 2].im = 0.0;
        let mut c = vec![0.0; nfft];
        inv.process(&mut f, &mut c).expect("tamanhos fixos");
        let mut a: Vec<f64> = c[..=w - l].iter().map(|v| v.abs()).collect();
        let k = (0..a.len())
            .max_by(|&i, &j| a[i].total_cmp(&a[j]))
            .unwrap_or(0);
        let peak = a[k];
        if peak / (median(&mut a) + 1e-9) >= MIN_SNR {
            lags.push(k as f64);
            times.push(s as f64 / fs);
        }
    }
    let first = sig.starts[0];
    let quiet = &rec[first.saturating_sub((LEAD_IN * fs) as usize).min(rec.len())
        ..first.saturating_sub(fs as usize / 10).min(rec.len())];
    let power = quiet.iter().map(|x| f64::from(*x).powi(2)).sum::<f64>();
    let mut r = Latency {
        heard: lags.len(),
        played: sig.starts.len(),
        ms: f64::NAN,
        drift_ppm: 0.0,
        drifting: false,
        max_resid_ms: f64::NAN,
        transient_ms: 0.0,
        noise_db: db((power / quiet.len().max(1) as f64).sqrt()),
        peak_db: db(rec.iter().fold(0.0f32, |m, x| m.max(x.abs())).into()),
        ok: false,
    };
    let n = lags.len();
    if n < 3.max(r.played / 2) {
        return r;
    }
    // Reta pela metade final; o trecho estável começa quando todos ficam perto dela.
    let half = n / 2;
    let (a0, b0) = line(&times[half..], &lags[half..]);
    let tol = SETTLE_TOL_MS * fs / 1000.0;
    let off = (0..n)
        .rev()
        .find(|&i| (lags[i] - a0 - b0 * times[i]).abs() > tol);
    let settle = off.map_or(0, |i| i + 1).min(n - half.max(3));
    let (t, y) = (&times[settle..], &lags[settle..]);
    let (a, b) = line(t, y);
    r.drift_ppm = b / fs * 1e6;
    r.drifting = r.drift_ppm.abs() > DRIFT_WARN_PPM && t[t.len() - 1] - t[0] >= MIN_DRIFT_SPAN;
    let stable = if r.drifting {
        a + b * t[0]
    } else {
        median(&mut y.to_vec())
    };
    let to_ms = 1000.0 / fs;
    r.ms = stable * to_ms;
    r.transient_ms = (lags[0] - stable) * to_ms;
    let resid = t.iter().zip(y).map(|(t, y)| (y - a - b * t).abs());
    r.max_resid_ms = resid.fold(0.0, f64::max) * to_ms;
    r.ok = r.max_resid_ms <= MAX_RESID_MS && settle as f64 <= MAX_SETTLE_FRAC * n as f64;
    r
}

#[cfg(test)]
mod tests {
    use super::*;

    fn delayed(sig: &TestSignal, lag: impl Fn(usize) -> usize, noise: f64) -> Vec<f32> {
        let mut rng = crate::sim::Rng::new(3);
        let mut rec: Vec<f32> = (0..sig.signal.len())
            .map(|_| rng.range(-noise, noise) as f32)
            .collect();
        for (i, &s) in sig.starts.iter().enumerate() {
            for (k, b) in sig.burst.iter().enumerate() {
                rec[s + lag(i) + k] += 0.05 * b;
            }
        }
        rec
    }

    #[test]
    fn finds_a_fixed_delay_in_noise() {
        let sig = test_signal(48_000, 0.0, WARMUP);
        let r = analyze(&delayed(&sig, |_| 3331, 0.01), &sig);
        assert!(r.ok && r.heard == 10, "{r:?}");
        assert!((r.ms - 3331.0 / 48.0).abs() < 0.03, "{r:?}");
    }

    #[test]
    fn ignores_the_start_transient() {
        let sig = test_signal(48_000, 0.0, 0.0);
        let lag = |i| if i < 2 { 3430 } else { 3331 };
        let r = analyze(&delayed(&sig, lag, 0.001), &sig);
        assert!(r.ok && r.transient_ms > 2.0, "{r:?}");
        assert!((r.ms - 3331.0 / 48.0).abs() < 0.03, "{r:?}");
    }

    #[test]
    fn rejects_silence_and_jumps() {
        let sig = test_signal(48_000, 0.0, 0.0);
        let silent = analyze(&vec![0.0; sig.signal.len()], &sig);
        assert!(!silent.ok && silent.heard == 0);
        let jumps = analyze(&delayed(&sig, |i| 3331 + 200 * (i % 2), 0.001), &sig);
        assert!(!jumps.ok, "{jumps:?}");
    }
}
