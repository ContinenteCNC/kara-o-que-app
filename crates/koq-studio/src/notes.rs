//! As notas: uma ou mais caixas por sílaba.
//!
//! O tempo da caixa vem do encaixe (a sílaba inteira, com as consoantes); a altura vem só do miolo da vogal. Sílaba sem
//! altura procura, nesta ordem: o segundo detector, a mesma sílaba em outra repetição da linha e as vizinhas.

use crate::align::Syl;
use crate::criteria::Criteria;
use crate::curve::{Curve, STEP};
use crate::math::{argmax, argmin, detune, median, percentile, runs, share, weighted_quantile};
use crate::shape::{frames, segment, slides, smooth, vibrato};
use crate::words::plain;
use crate::{fuse, repeats};
use serde::{Deserialize, Serialize};
use std::collections::HashMap;

/// Pedaço de uma sílaba numa altura só (semitons, 0 = C4; inteira depois de [`build`]).
#[derive(Clone, Copy, Debug, PartialEq, Serialize, Deserialize)]
pub struct Part {
    pub start: f64,
    pub end: f64,
    pub pitch: f64,
}

/// De onde veio a altura.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Source {
    #[default]
    Curve,
    Second,
    Repeat,
    Neighbour,
    /// Escolhida pela pessoa entre as opções.
    Chosen,
    None,
}

/// O que a análise reconheceu num trecho, para a tela mostrar.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Mark {
    Steady,
    Ramp,
    Vibrato,
    /// Falha dentro da vogal.
    Gap,
    /// Consoante, ataque ou cauda: não entra na altura.
    Outside,
    SlideIn,
    SlideOut,
    Slide,
    Melisma,
    NoPitch,
    /// Altura emprestada do segundo detector, de outra repetição ou da vizinha.
    Borrowed,
}

#[derive(Clone, Debug, Default, Serialize, Deserialize)]
pub struct Sung {
    pub syl: Syl,
    pub end: f64,
    pub parts: Vec<Part>,
    pub source: Source,
    /// Certeza, de 0 a 1.
    pub conf: f64,
    pub marks: Vec<(f64, f64, Mark)>,
    /// Grupo de linhas com a mesma melodia (0 = nenhum).
    pub melody: usize,
    /// Pedaços trocados pela votação das repetições.
    pub voted: usize,
    /// A oitava foi corrigida pelas vizinhas.
    pub octave: bool,
}

impl Sung {
    /// Altura do maior pedaço.
    pub fn main_pitch(&self) -> Option<f64> {
        let longest = argmax(self.parts.iter().map(|p| p.end - p.start));
        self.parts.get(longest).map(|p| p.pitch)
    }
}

/// Uma [`Sung`] por sílaba.
pub fn build(syls: &[Syl], curve: &Curve, c: &Criteria) -> Vec<Sung> {
    let voiced: Vec<bool> = (0..curve.len())
        .map(|i| curve.main.conf[i] >= c.conf && curve.level[i] > curve.gate)
        .collect();
    let pitch = smooth(&curve.main.pitch, &voiced, c.smooth);
    let voice = Voice {
        curve,
        voiced: &voiced,
        pitch: &pitch,
        c,
    };
    let next = |k: usize| syls.get(k + 1).map(|s: &Syl| s.start + c.onset);
    let mut out: Vec<Sung> = syls
        .iter()
        .enumerate()
        .map(|(k, s)| voice.syllable(s, next(k)))
        .collect();
    fill(&mut out, curve, c);
    fix_octaves(&mut out, c);
    tune(&mut out, c.snap);
    repeats::vote(&mut out, c);
    if c.fuse {
        fuse::fuse(&mut out, curve);
    }
    out
}

struct Voice<'a> {
    curve: &'a Curve,
    voiced: &'a [bool],
    pitch: &'a [f64],
    c: &'a Criteria,
}

impl Voice<'_> {
    fn frame(&self, t: f64) -> usize {
        frames(t).min(self.curve.len() - 1)
    }

    /// Onde a caixa que começa em `a` e tem a vogal em `vowel` acaba, até `b`: no primeiro silêncio, ou no vale de onde a
    /// voz volta bem mais baixa (o que voltou é voz de fundo).
    fn close(&self, a: usize, vowel: usize, mut b: usize) -> usize {
        let c = self.c;
        let peak = |l: &[f64]| l.iter().copied().fold(0.0, f64::max);
        let after = vowel + frames(c.quiet_after);
        let level = &self.curve.level[a..b];
        let quiet = self.curve.gate.max(c.quiet_rel * peak(level));
        let long = |r: &(usize, usize)| r.1 - r.0 >= frames(c.quiet_len) && a + r.0 > after;
        if let Some((from, _)) = runs(level.iter().map(|l| *l < quiet))
            .into_iter()
            .find(long)
        {
            b = a + from;
        }
        if c.dip_db > 0.0 {
            let level = &self.curve.level[a..b];
            let low = c.dip_rel * peak(level);
            let dips = runs(level.iter().map(|l| *l < low)).into_iter();
            for (from, to) in dips.filter(long).filter(|r| r.1 < level.len()) {
                let before = median(&level[vowel.saturating_sub(a)..from]);
                let back = &level[to..(to + frames(c.dip_window)).min(level.len())];
                if 20.0 * (before / median(back).max(1e-9)).log10() >= c.dip_db {
                    return a + from;
                }
            }
        }
        b
    }

    fn syllable(&self, s: &Syl, next: Option<f64>) -> Sung {
        let (c, ok) = (self.c, self.voiced);
        let last = self.curve.len() - 1;
        let a = self.frame((s.start + c.onset).max(0.0));
        let b = next
            .map_or(last, |t| self.frame(t))
            .max(a + 2)
            .min(last + 1);
        let vowel = self.frame(s.vowel + c.onset).max(a).min(b - 1);
        let b = self.close(a, vowel, b);
        let mut to = b;
        if let Some(coda) = s.coda.map(|t| self.frame(t + c.onset))
            && vowel + frames(c.coda_min) < coda
            && coda < b
            && !(c.coda_keep && share(&ok[coda..b]) >= c.coda_tone)
        {
            to = coda;
        }
        let mut out = Sung {
            syl: s.clone(),
            end: b as f64 * STEP,
            ..Sung::default()
        };
        // O ataque fica de fora se sobrar vogal.
        let long = to - vowel > frames(c.attack_min);
        let mut from = vowel + if long { frames(c.attack) } else { 0 };
        let tone = |a: usize, b: usize| ok[a..b].iter().filter(|o| **o).count();
        let enough = |n: usize| n > 0 && n as f64 * STEP >= c.min_voiced;
        if !enough(tone(from, to)) {
            // Miolo sem tom: tenta a sílaba inteira, sem o adiantamento, onde ainda soa a anterior.
            (from, to) = (self.frame(s.start).min(b - 1), b);
        }
        let second = |i: usize| i as f64 * STEP;
        if !enough(tone(from, to)) {
            out.source = Source::None;
            out.marks.push((second(a), second(b), Mark::NoPitch));
            return out;
        }
        out.conf = share(&ok[from..to]) * (s.score + c.rev_bonus).min(1.0);
        let first = from + ok[from..to].iter().position(|o| *o).expect("há tom");
        let end = from + ok[from..to].iter().rposition(|o| *o).expect("há tom") + 1;
        if a < first {
            out.marks.push((second(a), second(first), Mark::Outside));
        }
        if to < b || end < to {
            out.marks.push((second(end), second(b), Mark::Outside));
        }
        self.pieces(first, end, &mut out);
        // As pontas da sílaba ficam na primeira e na última caixa.
        out.parts[0].start = second(a);
        let last = out.parts.len() - 1;
        out.parts[last].end = second(b);
        out
    }

    /// Divide o miolo `first..end`, que começa e acaba com tom, em alturas.
    fn pieces(&self, first: usize, end: usize, out: &mut Sung) {
        let c = self.c;
        let ok = &self.voiced[first..end];
        let second = |i: usize| (first + i) as f64 * STEP;
        let mut mark = |a: usize, b: usize, m| out.marks.push((second(a), second(b), m));
        let mut q = self.pitch[first..end].to_vec();
        let mut w: Vec<f64> = (first..end)
            .map(|i| {
                if self.voiced[i] {
                    self.curve.main.conf[i]
                } else {
                    0.0
                }
            })
            .collect();
        let (centre, shaking) = vibrato(&q, ok, c);
        if c.vibrato {
            q = centre;
        }
        runs(ok.iter().map(|o| !o))
            .iter()
            .for_each(|r| mark(r.0, r.1, Mark::Gap));
        runs(shaking.clone())
            .iter()
            .for_each(|r| mark(r.0, r.1, Mark::Vibrato));
        let slides = slides(&q, ok, &shaking, c);
        let mut kept = w.clone();
        for (a, b, m) in slides {
            mark(a, b, m);
            if m == Mark::SlideOut && c.slide_end {
                kept[a..b].fill(0.0);
            }
        }
        // Só tira o deslize se sobrar bastante para medir a altura.
        if kept.iter().sum::<f64>() >= 0.3 * w.iter().sum::<f64>() {
            w = kept;
        }
        let used = q.iter().zip(&w).filter(|(_, w)| **w > 0.0).map(|(q, _)| *q);
        let (low, high) = used.fold((f64::INFINITY, f64::NEG_INFINITY), |(l, h), v| {
            (l.min(v), h.max(v))
        });
        if q.len() as f64 * STEP >= c.mel_len && high - low >= c.mel_range {
            mark(0, q.len(), Mark::Melisma);
        }

        let cuts = segment(&q, &w, c.split_cost, frames(c.min_piece).max(2));
        let height = |a: usize, b: usize| weighted_quantile(&q[a..b], &w[a..b], c.quantile);
        // Quanto um pedaço balança em volta da sua altura.
        let sway = |&(a, b, v): &(usize, usize, f64)| {
            let far: Vec<f64> = q[a..b].iter().map(|q| (q - v).abs()).collect();
            weighted_quantile(&far, &w[a..b], 0.5)
        };
        let heard = cuts
            .windows(2)
            .filter(|k| w[k[0]..k[1]].iter().sum::<f64>() > 0.0);
        let mut parts: Vec<(usize, usize, f64)> =
            heard.map(|k| (k[0], k[1], height(k[0], k[1]))).collect();
        while parts.len() > 1 {
            let jump: Vec<f64> = parts.windows(2).map(|p| (p[1].2 - p[0].2).abs()).collect();
            let mut i = argmin(jump.iter().copied());
            if jump[i] >= c.min_diff {
                let swing: Vec<f64> = parts.iter().map(sway).collect();
                let j = argmax(swing.iter().copied());
                if swing[j] <= c.flat {
                    break;
                }
                // A rampa vai com o vizinho mais perto.
                let right = j == 0 || j + 1 < parts.len() && jump[j] < jump[j - 1];
                i = if right { j } else { j - 1 };
                if jump[i] >= c.max_join {
                    break;
                }
            }
            let (a, b) = (parts[i].0, parts[i + 1].1);
            parts.splice(i..i + 2, [(a, b, height(a, b))]);
        }
        for p in &parts {
            let ramp = sway(p) > c.flat;
            mark(p.0, p.1, if ramp { Mark::Ramp } else { Mark::Steady });
        }
        for (i, p) in parts.iter().enumerate() {
            out.parts.push(Part {
                start: second(p.0),
                end: second(parts.get(i + 1).map_or(p.1, |n| n.0)),
                pitch: p.2,
            });
        }
    }
}

/// Sílabas de cada linha, na ordem.
pub(crate) fn by_line(all: &[Sung]) -> Vec<Vec<usize>> {
    let mut lines: Vec<Vec<usize>> = Vec::new();
    for (i, s) in all.iter().enumerate() {
        match lines.last_mut() {
            Some(l) if all[l[0]].syl.line == s.syl.line => l.push(i),
            _ => lines.push(vec![i]),
        }
    }
    lines
}

/// Para cada sílaba, a mesma sílaba nas outras vezes em que a linha é cantada.
pub(crate) fn same_syllable(all: &[Sung]) -> Vec<Vec<usize>> {
    let lines = by_line(all);
    let mut by_text: HashMap<Vec<String>, Vec<usize>> = HashMap::new();
    for (l, line) in lines.iter().enumerate() {
        let text = line.iter().map(|i| plain(&all[*i].syl.text)).collect();
        by_text.entry(text).or_default().push(l);
    }
    let mut out = vec![Vec::new(); all.len()];
    for group in by_text.values() {
        for l in group {
            for (k, i) in lines[*l].iter().enumerate() {
                let others = group.iter().filter(|o| *o != l);
                out[*i] = others.map(|o| lines[*o][k]).collect();
            }
        }
    }
    out
}

fn fill(all: &mut [Sung], curve: &Curve, c: &Criteria) {
    let put = |s: &mut Sung, pitch: f64, source: Source, conf: f64| {
        s.parts = vec![Part {
            start: (s.syl.start + c.onset).max(0.0),
            end: s.end,
            pitch,
        }];
        s.marks.push((s.syl.start, s.end, Mark::Borrowed));
        (s.source, s.conf) = (source, conf);
    };
    if c.fill_second {
        for s in all.iter_mut().filter(|s| s.parts.is_empty()) {
            let near = (s.syl.start / STEP) as usize..((s.end / STEP) as usize).min(curve.len());
            let sure = |i: &usize| {
                curve.second.conf[*i] > c.fill_conf && curve.level[*i] > c.fill_level * curve.gate
            };
            let heard: Vec<f64> = near.filter(sure).map(|i| curve.second.pitch[i]).collect();
            if !heard.is_empty()
                && heard.len() >= frames(c.fill_min)
                && percentile(&heard, 75.0) - percentile(&heard, 25.0) < c.fill_spread
            {
                put(s, median(&heard), Source::Second, 0.5);
            }
        }
    }
    if c.fill_repeat {
        let twins = same_syllable(all);
        for i in 0..all.len() {
            if !all[i].parts.is_empty() {
                continue;
            }
            let good = twins[i].iter().filter(|t| all[**t].source == Source::Curve);
            let average = |s: &Sung| {
                let long: f64 = s.parts.iter().map(|p| p.end - p.start).sum();
                let sum = s.parts.iter().map(|p| p.pitch * (p.end - p.start));
                sum.sum::<f64>() / long
            };
            let heard: Vec<f64> = good.map(|t| average(&all[*t])).collect();
            if !heard.is_empty() {
                put(&mut all[i], median(&heard), Source::Repeat, 0.4);
            }
        }
    }
    for line in by_line(all) {
        let have: Vec<usize> = line
            .iter()
            .copied()
            .filter(|i| !all[*i].parts.is_empty())
            .collect();
        for i in line {
            if !all[i].parts.is_empty() || have.is_empty() {
                continue;
            }
            // Cola na vizinha mais próxima no tempo.
            let away = have.iter().map(|h| {
                let (a, b) = if *h > i { (i, *h) } else { (*h, i) };
                let from = if *h > i { all[a].syl.start } else { all[a].end };
                (all[b].syl.start - from).abs()
            });
            let h = have[argmin(away)];
            let parts = &all[h].parts;
            let part = if h < i { parts.last() } else { parts.first() };
            let pitch = part.expect("tem altura").pitch;
            put(&mut all[i], pitch, Source::Neighbour, 0.2);
        }
    }
}

/// Pedaço sozinho a mais ou menos uma oitava das duas vizinhas: o detector errou a oitava.
fn fix_octaves(all: &mut [Sung], c: &Criteria) {
    let flat: Vec<(usize, usize)> = (0..all.len())
        .flat_map(|s| (0..all[s].parts.len()).map(move |p| (s, p)))
        .collect();
    let pitch = |all: &[Sung], k: usize| all[flat[k].0].parts[flat[k].1].pitch;
    for k in 1..flat.len().saturating_sub(1) {
        let (before, here, after) = (pitch(all, k - 1), pitch(all, k), pitch(all, k + 1));
        let near = (before + after) / 2.0;
        if (before - after).abs() >= c.oct_pair || (here - near).abs() <= c.oct_far {
            continue;
        }
        let moved = [here - 12.0, here + 12.0];
        if let Some(p) = moved.into_iter().find(|p| (p - near).abs() <= c.oct_tol) {
            let s = &mut all[flat[k].0];
            s.parts[flat[k].1].pitch = p;
            s.octave = true;
        }
    }
}

/// Passa as alturas para semitons inteiros: desconta o desafino comum da música e prefere as notas da escala maior ou
/// menor que cobre mais tempo cantado.
fn tune(all: &mut [Sung], snap: f64) {
    const MAJOR: [bool; 12] = [
        true, false, true, false, true, true, false, true, false, true, false, true,
    ];
    let heard = all.iter().filter(|s| s.source == Source::Curve);
    let parts: Vec<(f64, f64)> = heard
        .flat_map(|s| s.parts.iter().map(|p| (p.pitch, p.end - p.start)))
        .collect();
    if parts.is_empty() {
        return;
    }
    let tuning = detune(parts.iter().copied());
    let class = |v: f64| (v.round_ties_even() as i64).rem_euclid(12) as usize;
    let mut time = [0.0; 12];
    for (v, w) in &parts {
        time[class(v - tuning)] += w;
    }
    let inside = |key: usize, class: usize| MAJOR[(class + 12 - key) % 12];
    let covered = |key: usize| {
        (0..12)
            .filter(|k| inside(key, *k))
            .map(|k| time[k])
            .sum::<f64>()
    };
    let key = argmax((0..12).map(covered));
    for p in all.iter_mut().flat_map(|s| &mut s.parts) {
        let x = p.pitch - tuning;
        let near = (-1..3).map(|k| x.floor() + f64::from(k));
        let price = |v: f64| (v - x).abs() + if inside(key, class(v)) { 0.0 } else { snap };
        p.pitch = x.floor() - 1.0 + argmin(near.map(price)) as f64;
    }
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;
    use crate::curve::Track;

    /// Trechos de (duração em s, altura ou `None`, volume).
    pub fn curve(parts: &[(f64, Option<f64>, f64)]) -> Curve {
        let mut c = Curve {
            gate: 0.03,
            ..Curve::default()
        };
        for (seconds, pitch, level) in parts {
            for _ in 0..frames(*seconds) {
                c.main.pitch.push(pitch.unwrap_or(30.0));
                c.main.conf.push(if pitch.is_some() { 0.95 } else { 0.1 });
                c.level.push(*level);
            }
        }
        c.second = Track {
            pitch: vec![30.0; c.len()],
            conf: vec![0.0; c.len()],
        };
        c
    }

    fn syl(text: &str, line: usize, word: usize, start: f64) -> Syl {
        Syl {
            text: text.into(),
            line,
            word,
            start,
            vowel: start,
            coda: None,
            score: 1.0,
        }
    }

    /// Sem a fusão, que depende do segundo detector.
    fn plain_rules() -> Criteria {
        Criteria {
            fuse: false,
            ..Criteria::default()
        }
    }

    fn one(parts: &[(f64, Option<f64>, f64)], vowel: f64) -> Sung {
        let s = Syl {
            vowel,
            ..syl("la", 0, 0, 0.0)
        };
        build(&[s], &curve(parts), &plain_rules()).remove(0)
    }

    fn pitches(s: &Sung) -> Vec<f64> {
        s.parts.iter().map(|p| p.pitch).collect()
    }

    #[test]
    fn a_short_gap_keeps_one_note_and_a_jump_splits() {
        let gap = (0.1, None, 1.0);
        let same = one(&[(0.3, Some(5.0), 1.0), gap, (0.3, Some(5.0), 1.0)], 0.0);
        assert_eq!(pitches(&same), [5.0]);
        let jump = one(&[(0.3, Some(5.0), 1.0), gap, (0.3, Some(9.0), 1.0)], 0.0);
        assert_eq!(pitches(&jump), [5.0, 9.0]);
        assert!((0.28..=0.42).contains(&jump.parts[0].end));
    }

    #[test]
    fn the_consonant_is_glued_and_the_tail_holds() {
        let s = one(&[(0.15, None, 0.5), (0.4, Some(7.0), 1.0)], 0.15);
        assert_eq!(
            (s.parts.len(), s.parts[0].start, s.parts[0].pitch),
            (1, 0.0, 7.0)
        );
        let s = one(&[(0.4, Some(7.0), 1.0), (0.3, None, 0.2)], 0.0);
        assert!(s.parts.len() == 1 && s.parts[0].end > 0.65);
    }

    #[test]
    fn a_ramp_never_swallows_a_big_jump() {
        // Um patamar alto e depois um baixo que balança muito.
        let mut p = vec![(0.25, Some(-2.5), 1.0)];
        p.extend((0..50).map(|t| (0.01, Some(-12.0 + 1.4 * (f64::from(t) / 3.0).sin()), 1.0)));
        let got = pitches(&one(&p, 0.0));
        assert!(got[0] >= -3.0 && got.iter().any(|v| *v < -10.0), "{got:?}");
    }

    #[test]
    fn a_silent_syllable_copies_the_repetition_then_the_neighbour() {
        let sung = |v| (0.3, Some(v), 1.0);
        let c = curve(&[
            sung(2.0),
            (0.3, None, 1.0),
            sung(4.0),
            sung(2.0),
            sung(7.0),
            sung(4.0),
        ]);
        let syls: Vec<Syl> = (0..6)
            .map(|i| syl(["a", "b", "c"][i % 3], i / 3, i, i as f64 * 0.3))
            .collect();
        let got = build(&syls, &c, &plain_rules());
        assert_eq!(
            (got[1].source, got[1].parts[0].pitch),
            (Source::Repeat, 7.0)
        );
        let rules = Criteria {
            fill_repeat: false,
            ..plain_rules()
        };
        let got = build(&syls, &c, &rules);
        assert_eq!(got[1].source, Source::Neighbour);
        assert!([2.0, 4.0].contains(&got[1].parts[0].pitch));
    }

    #[test]
    fn no_voice_at_all_does_not_break() {
        let got = build(
            &[syl("a", 0, 0, 0.1), syl("b", 0, 0, 9.0)],
            &curve(&[(0.5, None, 0.0)]),
            &Criteria::default(),
        );
        assert!(
            got.iter()
                .all(|s| s.parts.is_empty() && s.source == Source::None)
        );
    }
}
