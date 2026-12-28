//! Linhas com a mesma melodia (a letra pode mudar, como nas estrofes) votam nota a nota. Como comparar ciclos de uma máquina
//! pela assinatura: o ciclo que destoa dos outros num ponto é o suspeito.

use crate::criteria::Criteria;
use crate::math::fold;
use crate::notes::{Sung, by_line};
use std::collections::BTreeMap;

/// Pontos do contorno de cada linha, em tempo relativo.
const POINTS: usize = 60;

struct Line {
    syls: Vec<usize>,
    start: f64,
    long: f64,
    contour: [Option<f64>; POINTS],
}

pub fn vote(all: &mut [Sung], c: &Criteria) {
    let lines: Vec<Line> = by_line(all)
        .into_iter()
        .filter(|l| l.iter().any(|i| !all[*i].parts.is_empty()))
        .map(|syls| {
            let start = all[syls[0]].syl.start;
            let long = all[syls[syls.len() - 1]].end - start;
            let contour = std::array::from_fn(|k| {
                let t = start + (k as f64 + 0.5) / POINTS as f64 * long.max(1e-3);
                let mut parts = syls.iter().rev().flat_map(|i| all[*i].parts.iter().rev());
                parts.find(|p| p.start <= t && t < p.end).map(|p| p.pitch)
            });
            Line {
                syls,
                start,
                long,
                contour,
            }
        })
        .collect();
    let mut twins = vec![Vec::new(); lines.len()];
    for i in 0..lines.len() {
        for j in i + 1..lines.len() {
            if alike(&lines[i], &lines[j], c) {
                twins[i].push(j);
                twins[j].push(i);
            }
        }
    }
    // Quem é gêmea de gêmea fica no mesmo grupo, para a tela.
    let mut group = vec![0; lines.len()];
    let mut groups = 0;
    for i in 0..lines.len() {
        if twins[i].is_empty() || group[i] > 0 {
            continue;
        }
        groups += 1;
        let mut todo = vec![i];
        while let Some(x) = todo.pop() {
            if group[x] == 0 {
                group[x] = groups;
                todo.extend(&twins[x]);
            }
        }
    }
    for (i, line) in lines.iter().enumerate() {
        for s in &line.syls {
            all[*s].melody = group[i];
        }
        if !c.rep_vote || twins[i].len() + 1 < c.rep_votes {
            continue;
        }
        for s in &line.syls {
            let s = &mut all[*s];
            for p in &mut s.parts {
                let at = ((p.start + p.end) / 2.0 - line.start) / line.long.max(1e-3);
                let k = ((at * POINTS as f64) as usize).min(POINTS - 1);
                let mut votes = BTreeMap::from([(p.pitch.round_ties_even() as i64, 1)]);
                for v in twins[i].iter().filter_map(|j| lines[*j].contour[k]) {
                    *votes.entry(v.round_ties_even() as i64).or_insert(0) += 1;
                }
                let total: usize = votes.values().sum();
                let (note, most) = votes
                    .into_iter()
                    .reduce(|a, b| if b.1 > a.1 { b } else { a })
                    .expect("há o próprio voto");
                if total >= c.rep_votes && 2 * most > total && note as f64 != p.pitch {
                    p.pitch = note as f64;
                    s.voted += 1;
                }
            }
        }
    }
}

/// Duração parecida e quase todo o contorno na mesma nota, com a oitava livre.
fn alike(a: &Line, b: &Line, c: &Criteria) -> bool {
    let ratio = a.long / b.long;
    if b.long <= 0.0 || !(c.rep_len..=1.0 / c.rep_len).contains(&ratio) {
        return false;
    }
    let both = a.contour.iter().zip(&b.contour);
    let both: Vec<f64> = both
        .filter_map(|(a, b)| Some(fold((*a)? - (*b)?)))
        .collect();
    let same = both.iter().filter(|d| **d <= 0.5).count();
    both.len() as f64 / POINTS as f64 >= c.rep_cover
        && same as f64 / both.len().max(1) as f64 >= c.rep_match
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::align::Syl;
    use crate::notes::Part;

    #[test]
    fn two_twins_fix_the_odd_one() {
        let note = |line: usize, k: usize, pitch: f64| {
            let start = (line * 10 + k) as f64;
            Sung {
                syl: Syl {
                    line,
                    start,
                    ..Syl::default()
                },
                end: start + 1.0,
                parts: vec![Part {
                    start,
                    end: start + 1.0,
                    pitch,
                }],
                ..Sung::default()
            }
        };
        let tune = [0.0, 2.0, 4.0, 5.0, 7.0];
        let mut all: Vec<Sung> = (0..3)
            .flat_map(|l| tune.iter().enumerate().map(move |(k, p)| note(l, k, *p)))
            .collect();
        all[7].parts[0].pitch = 9.0;
        vote(&mut all, &Criteria::default());
        assert_eq!((all[7].parts[0].pitch, all[7].voted), (4.0, 1));
        assert!(all.iter().all(|s| s.melody == 1));
    }
}
