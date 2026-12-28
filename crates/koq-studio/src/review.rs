//! Sílabas que vale a pena conferir, e as alturas possíveis de algumas delas.

use crate::criteria::Criteria;
use crate::curve::{Curve, STEP};
use crate::math::{fold, median, percentile};
use crate::notes::{Part, Source, Sung, same_syllable};
use serde::{Deserialize, Serialize};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Reason {
    /// A altura não veio da curva.
    Borrowed(Source),
    /// O encaixe da letra ficou incerto.
    Align,
    /// A oitava foi corrigida.
    Octave,
    /// Pouca afinação na sílaba.
    Weak,
}

/// Por que conferir esta sílaba; vazio = nada a conferir.
pub fn reasons(s: &Sung, c: &Criteria) -> Vec<Reason> {
    let mut out = Vec::new();
    if s.source != Source::Curve && s.source != Source::Chosen {
        out.push(Reason::Borrowed(s.source));
    }
    if s.syl.score < c.rev_align {
        out.push(Reason::Align);
    }
    if s.octave {
        out.push(Reason::Octave);
    }
    if out.is_empty() && s.conf < c.rev_conf {
        out.push(Reason::Weak);
    }
    out
}

/// Alturas possíveis de uma sílaba duvidosa que também difere da mesma sílaba em outra repetição da linha.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub struct Options {
    pub syllable: usize,
    pub pitches: Vec<i32>,
    /// A da outra repetição.
    pub repeat: i32,
}

pub fn options(all: &[Sung], curve: &Curve, c: &Criteria) -> Vec<Options> {
    let twins = same_syllable(all);
    let whole = |v: f64| v.round_ties_even() as i32;
    let of = |i: usize| {
        let s = &all[i];
        // Sílaba já dividida fica de fora: uma opção é uma nota só e apagaria a melodia dela.
        if s.parts.len() != 1 || s.end - s.syl.start <= c.rev_min || reasons(s, c).is_empty() {
            return None;
        }
        let good = twins[i].iter().filter(|t| all[**t].source == Source::Curve);
        let others: Vec<f64> = good
            .filter_map(|t| all[*t].parts.first())
            .map(|p| p.pitch)
            .collect();
        let repeat = (!others.is_empty()).then(|| whole(median(&others)))?;
        let ours = whole(s.main_pitch()?);
        if fold(f64::from(repeat - ours)) <= c.rev_apart {
            return None;
        }
        let mut pitches = vec![ours, repeat];
        let near = (s.syl.start / STEP) as usize..((s.end / STEP) as usize).min(curve.len());
        let sung = |i: &usize| curve.main.conf[*i] > c.conf && curve.level[*i] > curve.gate;
        let main: Vec<f64> = near
            .clone()
            .filter(sung)
            .map(|i| curve.main.pitch[i])
            .collect();
        if main.len() >= c.rev_points.max(1) {
            pitches.push(whole(percentile(&main, c.rev_low)));
            pitches.push(whole(percentile(&main, c.rev_high)));
        }
        let sure = |i: &usize| curve.second.conf[*i] > c.fill_conf;
        let second: Vec<f64> = near.filter(sure).map(|i| curve.second.pitch[i]).collect();
        if second.len() >= c.rev_points.max(1) {
            pitches.push(whole(median(&second)));
        }
        let before = i.checked_sub(1).and_then(|k| all[k].parts.last());
        let after = all.get(i + 1).and_then(|s| s.parts.first());
        pitches.extend(before.into_iter().chain(after).map(|p| whole(p.pitch)));
        pitches.sort_unstable();
        pitches.dedup();
        Some(Options {
            syllable: i,
            pitches,
            repeat,
        })
    };
    (0..all.len()).filter_map(of).collect()
}

/// A pessoa escolheu a altura da sílaba.
pub fn choose(s: &mut Sung, pitch: i32) {
    let (Some(first), Some(last)) = (s.parts.first(), s.parts.last()) else {
        return;
    };
    s.parts = vec![Part {
        start: first.start,
        end: last.end,
        pitch: f64::from(pitch),
    }];
    s.source = Source::Chosen;
}
