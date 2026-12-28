//! O que a voz faz dentro de uma vogal: patamares, vibrato e deslizes.

use crate::criteria::Criteria;
use crate::curve::STEP;
use crate::math::{argmax, mean, median, percentile, runs, share};
use crate::notes::Mark;
use realfft::RealFftPlanner;
use std::f64::consts::{SQRT_2, TAU};

/// Segundos em quadros.
pub fn frames(s: f64) -> usize {
    (s / STEP).round_ties_even().max(0.0) as usize
}

/// Divide a curva em patamares: o menor (erro quadrático com pesos + `cost` por divisão), por programação dinâmica.
/// Devolve as fronteiras, de 0 ao fim.
pub fn segment(p: &[f64], w: &[f64], cost: f64, min_len: usize) -> Vec<usize> {
    let n = p.len();
    if n < 2 * min_len {
        return vec![0, n];
    }
    let sums = |f: &dyn Fn(usize) -> f64| {
        let mut out = vec![0.0; n + 1];
        for i in 0..n {
            out[i + 1] = out[i] + f(i);
        }
        out
    };
    let weight = sums(&|i| w[i]);
    let first = sums(&|i| w[i] * p[i]);
    let square = sums(&|i| w[i] * p[i] * p[i]);
    let mut best = vec![f64::INFINITY; n + 1];
    let mut prev = vec![0; n + 1];
    best[0] = -cost;
    for j in min_len..=n {
        for i in 0..=j - min_len {
            let ww = (weight[j] - weight[i]).max(1e-9);
            let error = square[j] - square[i] - (first[j] - first[i]).powi(2) / ww;
            let c = best[i] + error + cost;
            if c < best[j] {
                (best[j], prev[j]) = (c, i);
            }
        }
    }
    let mut cuts = vec![n];
    while let Some(last) = cuts.last().copied().filter(|c| *c > 0) {
        cuts.push(prev[last]);
    }
    cuts.reverse();
    cuts
}

/// Preenche os buracos ligando os vizinhos com tom por uma reta.
fn bridge(q: &[f64], ok: &[bool]) -> Vec<f64> {
    let mut out = q.to_vec();
    for (a, b) in runs(ok.iter().map(|o| !o)) {
        let left = a.checked_sub(1).map(|i| q[i]);
        let right = q.get(b).copied();
        for (i, o) in out[a..b].iter_mut().enumerate() {
            *o = match (left, right) {
                (Some(l), Some(r)) => l + (r - l) * (i + 1) as f64 / (b - a + 1) as f64,
                (l, r) => l.or(r).unwrap_or(*o),
            };
        }
    }
    out
}

/// Velocidade da altura (semitons/s).
fn speed(q: &[f64], ok: &[bool]) -> Vec<f64> {
    let n = q.len();
    if n < 3 || ok.iter().filter(|o| **o).count() < 2 {
        return vec![0.0; n];
    }
    let x = bridge(q, ok);
    let at = |i: usize| {
        let (a, b) = (i.saturating_sub(1), (i + 1).min(n - 1));
        (x[b] - x[a]) / ((b - a) as f64 * STEP)
    };
    (0..n).map(at).collect()
}

/// Trechos em que a altura oscila depressa em volta de uma média que anda devagar. Devolve a curva com o vibrato trocado
/// pela média de um período e onde ele está. Como separar o "AC" de 4 a 8 Hz do "DC" da nota.
pub fn vibrato(q: &[f64], ok: &[bool], c: &Criteria) -> (Vec<f64>, Vec<bool>) {
    const FFT: usize = 256;
    let n = q.len();
    let window = frames(c.vib_window);
    let mut mask = vec![false; n];
    if n < window || ok.iter().filter(|o| **o).count() < window {
        return (q.to_vec(), mask);
    }
    let x = bridge(q, ok);
    let hann = |i: usize| 0.5 - 0.5 * (TAU * i as f64 / (window - 1) as f64).cos();
    let fft = RealFftPlanner::<f64>::new().plan_fft_forward(FFT.max(window.next_power_of_two()));
    let hz = |bin: usize| bin as f64 / (fft.len() as f64 * STEP);
    let in_band = |bin: &usize| (c.vib_min_hz..=c.vib_max_hz).contains(&hz(*bin));
    let mut periods = Vec::new();
    for a in (0..=n - window).step_by((window / 4).max(1)) {
        if share(&ok[a..a + window]) < 0.8 {
            continue;
        }
        let y = level(&x[a..a + window]);
        let amplitude = SQRT_2 * (y.iter().map(|v| v * v).sum::<f64>() / window as f64).sqrt();
        let mut input = fft.make_input_vec();
        let mut output = fft.make_output_vec();
        for (i, v) in y.iter().enumerate() {
            input[i] = v * hann(i);
        }
        fft.process(&mut input, &mut output)
            .expect("tamanhos fixos");
        let energy: Vec<f64> = output.iter().map(|c| c.norm_sqr()).collect();
        let total: f64 = energy[1..].iter().sum();
        if total <= 0.0 || !(c.vib_min..=c.vib_max).contains(&amplitude) {
            continue;
        }
        let band: Vec<usize> = (0..energy.len()).filter(in_band).collect();
        if band.iter().map(|b| energy[*b]).sum::<f64>() / total >= c.vib_share && !band.is_empty() {
            mask[a..a + window].fill(true);
            periods.push(1.0 / hz(band[argmax(band.iter().map(|b| energy[*b]))]));
        }
    }
    if periods.is_empty() {
        return (q.to_vec(), mask);
    }
    let period = median(&periods);
    for (a, b) in runs(mask.clone()) {
        if ((b - a) as f64) * STEP < c.vib_cycles * period {
            mask[a..b].fill(false);
        }
    }
    let len = frames(period).max(3);
    let centre = |i: usize| {
        let around = (0..len).map(|k| x[(i + k).saturating_sub(len / 2).min(n - 1)]);
        around.sum::<f64>() / len as f64
    };
    let out = (0..n).map(|i| if mask[i] { centre(i) } else { q[i] });
    (out.collect(), mask)
}

/// Tira a reta que melhor passa pelos pontos.
fn level(y: &[f64]) -> Vec<f64> {
    let middle = (y.len() - 1) as f64 / 2.0;
    let average = mean(y);
    let (mut up, mut down) = (0.0, 0.0);
    for (i, v) in y.iter().enumerate() {
        let t = i as f64 - middle;
        up += t * (v - average);
        down += t * t;
    }
    let slope = up / down;
    let line = |i: usize| average + slope * (i as f64 - middle);
    y.iter().enumerate().map(|(i, v)| v - line(i)).collect()
}

/// Trechos em que a altura anda depressa num sentido só: a voz chegando na nota, saindo dela ou indo para outra.
pub fn slides(q: &[f64], ok: &[bool], skip: &[bool], c: &Criteria) -> Vec<(usize, usize, Mark)> {
    let n = q.len();
    if n < 3 {
        return Vec::new();
    }
    let speed = speed(q, ok);
    let edge = frames(c.slide_edge);
    let mut out = Vec::new();
    for sign in [1.0, -1.0] {
        let fast = (0..n).map(|i| ok[i] && !skip[i] && speed[i] * sign >= c.slide_rate);
        for (mut a, mut b) in runs(fast) {
            // Estende enquanto anda a pelo menos metade da velocidade.
            let going = |i: usize| ok[i] && sign * speed[i] >= c.slide_rate / 2.0;
            while a > 0 && going(a - 1) {
                a -= 1;
            }
            while b < n && going(b) {
                b += 1;
            }
            if (q[b - 1] - q[a]).abs() < c.slide_min || (b - a) as f64 * STEP > c.slide_max {
                continue;
            }
            let mark = if a <= edge {
                Mark::SlideIn
            } else if b + edge >= n {
                Mark::SlideOut
            } else {
                Mark::Slide
            };
            out.push((a, b, mark));
        }
    }
    out.sort_by_key(|s| (s.0, s.1));
    out
}

/// Mediana curta, só entre quadros com tom.
pub fn smooth(p: &[f64], ok: &[bool], size: usize) -> Vec<f64> {
    let mut out = p.to_vec();
    let half = size / 2;
    for (a, b) in runs(ok.iter().copied()) {
        for (i, o) in out[a..b].iter_mut().enumerate() {
            let near =
                (0..2 * half + 1).map(|k| p[(a + i + k).saturating_sub(half).clamp(a, b - 1)]);
            *o = percentile(&near.collect::<Vec<_>>(), 50.0);
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn steps_are_cut_where_they_change() {
        let p: Vec<f64> = (0..60).map(|i| if i < 25 { 5.0 } else { 9.0 }).collect();
        assert_eq!(segment(&p, &[1.0; 60], 12.0, 20), [0, 25, 60]);
        assert_eq!(segment(&p, &[1.0; 60], 1e6, 20), [0, 60]);
    }

    #[test]
    fn vibrato_becomes_its_centre() {
        let q: Vec<f64> = (0..120)
            .map(|i| 5.0 + 0.7 * (TAU * 5.5 * f64::from(i) / 100.0).sin())
            .collect();
        let (centre, mask) = vibrato(&q, &[true; 120], &Criteria::default());
        assert!(mask[10..110].iter().all(|m| *m));
        assert!(centre[20..100].iter().all(|v| (v - 5.0).abs() < 0.1));
    }

    #[test]
    fn slides_by_place() {
        // Chega em 5 quadros, fica, e cai no fim.
        let mut q: Vec<f64> = (0..5).map(|i| f64::from(i) * 0.6).collect();
        q.extend([3.0; 50]);
        q.extend((1..=8).map(|i| 3.0 - f64::from(i) * 0.5));
        let n = q.len();
        let c = Criteria::default();
        let found = slides(&q, &vec![true; n], &vec![false; n], &c);
        let marks: Vec<Mark> = found.iter().map(|s| s.2).collect();
        assert_eq!(marks, [Mark::SlideIn, Mark::SlideOut]);
        assert!(slides(&q, &vec![true; n], &vec![true; n], &c).is_empty());
    }
}
