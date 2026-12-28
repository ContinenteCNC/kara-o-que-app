//! Fusão dos detectores: em cada pedaço disputam a nossa nota, a do SwiftF0 e a do YIN, e vence a de maior pontuação numa
//! regressão logística. Pesos aprendidos nas 58 músicas da bancada do Studio contra notas feitas por pessoas (`bench/fusion.py
//! --all`); com um artista de fora por vez, +0,9 ponto de nota exata.

use crate::curve::{Curve, Track};
use crate::math::{argmax, detune, fold, mean, median};
use crate::notes::Sung;
use crate::shape::frames;

/// Traços de um candidato: viés; é a nossa, a do SwiftF0, a do YIN; certeza de cada detector quando é a dele; parte da
/// curva de cada detector a menos de meio semitom; essa parte vezes a certeza; duração (até 1 s) e duração se é a nossa.
const TRAITS: usize = 12;
const MEAN: [f64; TRAITS] = [
    0.0, 0.631528, 0.631528, 0.631528, 0.447142, 0.46525, 0.47266, 0.465421, 0.34116, 0.351102,
    0.398076, 0.257978,
];
const SPREAD: [f64; TRAITS] = [
    1.0, 0.48239, 0.48239, 0.48239, 0.376226, 0.375402, 0.298304, 0.30212, 0.258999, 0.262217,
    0.236791, 0.275937,
];
const WEIGHT: [f64; TRAITS] = [
    -0.100614, 0.365918, 0.04031, 0.174755, -0.199645, -0.209087, 0.395452, 0.730695, 0.170025,
    -0.026036, 0.137208, 0.200402,
];

struct Heard<'a> {
    pitch: &'a [f64],
    note: f64,
    conf: f64,
}

pub fn fuse(all: &mut [Sung], curve: &Curve) {
    let span = |start: f64, end: f64| {
        let a = frames(start).min(curve.len() - 1);
        a..frames(end).clamp(a + 1, curve.len())
    };
    let parts = all.iter().flat_map(|s| &s.parts);
    let away = parts.map(|p| median(&curve.main.pitch[span(p.start, p.end)]) - p.pitch);
    let tuning = detune(away.map(|d| (d, 1.0)));
    for p in all.iter_mut().flat_map(|s| &mut s.parts) {
        let at = span(p.start, p.end);
        let hear = |t: &'_ Track| (median(&t.pitch[at.clone()]) - tuning).round_ties_even();
        let main = Heard {
            pitch: &curve.main.pitch[at.clone()],
            note: hear(&curve.main),
            conf: mean(&curve.main.conf[at.clone()]),
        };
        let second = Heard {
            pitch: &curve.second.pitch[at.clone()],
            note: hear(&curve.second),
            conf: mean(&curve.second.conf[at.clone()]),
        };
        let ours = p.pitch.round_ties_even();
        let long = (p.end - p.start).min(1.0);
        let mut notes = vec![ours, main.note, second.note];
        notes.sort_by(f64::total_cmp);
        notes.dedup();
        let score = |note: f64| {
            let is = |n: f64| f64::from(u8::from(n == note));
            let near = |h: &Heard| {
                let hits = h.pitch.iter().filter(|p| fold(**p - tuning - note) < 0.5);
                hits.count() as f64 / h.pitch.len() as f64
            };
            let (a, b) = (near(&main), near(&second));
            let traits = [
                1.0,
                is(ours),
                is(main.note),
                is(second.note),
                main.conf * is(main.note),
                second.conf * is(second.note),
                a,
                b,
                a * main.conf,
                b * second.conf,
                long,
                is(ours) * long,
            ];
            (0..TRAITS)
                .map(|i| (traits[i] - MEAN[i]) / SPREAD[i] * WEIGHT[i])
                .sum::<f64>()
        };
        p.pitch = notes[argmax(notes.iter().map(|n| score(*n)))];
    }
}
