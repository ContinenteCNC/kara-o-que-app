//! Nota de 0 a 10000: tempo acertado sobre o tempo de todas as notas (dourada vale o dobro),
//! igual a precisão × cobertura. Mesmas regras do `karaoke.py`.

use crate::momentum::{Momentum, Rules};
use crate::pitch::semitones;
use crate::ultrastar::Song;
use std::ops::Range;

/// Tolerância de acerto, em semitons.
pub const TOLERANCE: f64 = 0.5;
pub const MAX_POINTS: f64 = 10_000.0;
/// Um intervalo maior entre dois quadros conta só até aqui (s).
const MAX_STEP: f64 = 0.05;
/// Trechos acertados separados por menos que isto viram um só no desenho (s).
const JOIN: f64 = 0.08;

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Score {
    /// 0 a 10000.
    pub points: u32,
    /// Acertado sobre as notas por onde a música passou, 0 a 1.
    pub precision: f64,
    /// Notas por onde passou sobre todas, 0 a 1.
    pub coverage: f64,
}

/// Uma nota dourada conta como acertada com pelo menos esta parte do tempo no tom.
const GOLDEN_HIT: f64 = 0.5;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Golden {
    pub hit: u32,
    pub total: u32,
    /// Pontos que vieram delas, já dentro da nota.
    pub points: u32,
}

/// Uma caixa só entra no embalo se a voz foi ouvida em pelo menos esta parte dela: a pulada não é erro.
const JUDGED: f64 = 0.5;

/// O que um quadro de voz virou, para a curva na tela.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Frame {
    /// Semitons, já na oitava da nota se a opção estiver ligada. `None` = sem voz.
    pub pitch: Option<f64>,
    pub hit: bool,
    /// Altura da nota que soava, se havia uma.
    pub note: Option<f64>,
}

#[derive(Clone, Debug)]
struct Target {
    /// Posição em `Song::notes`.
    note: usize,
    start: f64,
    end: f64,
    pitch: f64,
    weight: f64,
    got: f64,
    total: f64,
    /// Passagem em que esta nota foi pontuada.
    pass: u32,
    hits: Vec<(f64, f64)>,
    /// Soma de (voz - nota) × tempo e o tempo com voz dentro da nota, para o tom médio.
    offset: f64,
    voiced: f64,
}

/// Como foi uma nota que pontua, para o resumo da sessão.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct NoteResult {
    /// Parte do tempo da nota no tom, 0 a 1.
    pub hit: f64,
    /// Voz menos nota, em semitons, na média do tempo com voz. `None` = não cantou nela.
    pub offset: Option<f64>,
}

pub struct Scorer {
    targets: Vec<Target>,
    weight: f64,
    /// Aceita a nota em qualquer oitava, como o UltraStar.
    pub any_octave: bool,
    /// Distância máxima até a nota para acertar (semitons). O programa usa [`TOLERANCE`]; outro valor
    /// só para medir (`koq score --tolerance`).
    pub tolerance: f64,
    last: Option<f64>,
    pass: u32,
    /// Volta automática: (ponto de volta, até onde já tinha cantado).
    keep: Option<(f64, f64)>,
}

impl Scorer {
    pub fn new(song: &Song, any_octave: bool) -> Self {
        let scored = song.notes.iter().enumerate();
        let targets: Vec<Target> = scored
            .filter(|(_, n)| n.kind.pitched())
            .map(|(note, n)| Target {
                note,
                start: n.start,
                end: n.end,
                pitch: f64::from(n.pitch),
                weight: n.kind.weight(),
                got: 0.0,
                total: 0.0,
                pass: 0,
                hits: Vec::new(),
                offset: 0.0,
                voiced: 0.0,
            })
            .collect();
        Self {
            weight: targets.iter().map(|t| (t.end - t.start) * t.weight).sum(),
            targets,
            any_octave,
            tolerance: TOLERANCE,
            last: None,
            pass: 1,
            keep: None,
        }
    }

    /// Quantas notas já começaram em `t`.
    fn started(&self, t: f64) -> usize {
        self.targets.partition_point(|n| n.start <= t)
    }

    fn active(&self, t: f64) -> Option<usize> {
        let i = self.started(t).checked_sub(1)?;
        (self.targets[i].end > t).then_some(i)
    }

    /// Altura da nota que soa em `t`, ou da próxima, ou da última.
    pub fn reference(&self, t: f64) -> Option<f64> {
        let i = self.active(t).unwrap_or_else(|| self.started(t));
        let n = self.targets.get(i).or(self.targets.last())?;
        Some(n.pitch)
    }

    /// Leva uma altura para a oitava mais próxima da nota de referência.
    pub fn fold(&self, t: f64, pitch: f64) -> f64 {
        self.reference(t).map_or(pitch, |r| {
            pitch + 12.0 * ((r - pitch) / 12.0).round_ties_even()
        })
    }

    /// Um quadro de voz: `t` = instante da música em que ela foi emitida, já sem o atraso.
    pub fn frame(&mut self, t: f64, hz: Option<f64>) -> Frame {
        let active = self.active(t);
        let pitch = hz.map(semitones);
        let pitch = pitch.map(|p| if self.any_octave { self.fold(t, p) } else { p });
        let hit = match (active, pitch) {
            (Some(i), Some(p)) => (p - self.targets[i].pitch).abs() <= self.tolerance,
            _ => false,
        };
        let dt = self.last.map_or(0.0, |l| (t - l).clamp(0.0, MAX_STEP));
        self.last = Some(t);
        if let Some(i) = active
            && dt > 0.0
        {
            let n = &mut self.targets[i];
            let done = self.keep.is_some_and(|k| n.start < k.0 && t < k.1);
            if !done {
                if n.pass != self.pass {
                    // Nota cantada de novo: vale a última vez.
                    (n.pass, n.got, n.total) = (self.pass, 0.0, 0.0);
                    (n.offset, n.voiced) = (0.0, 0.0);
                    n.hits.clear();
                }
                n.total += dt * n.weight;
                if let Some(p) = pitch {
                    n.offset += (p - n.pitch) * dt;
                    n.voiced += dt;
                }
                if hit {
                    n.got += dt * n.weight;
                    match n.hits.last_mut() {
                        Some(h) if t - dt - h.1 < JOIN => h.1 = t,
                        _ => n.hits.push((t - dt, t)),
                    }
                }
            }
        }
        Frame {
            pitch,
            hit,
            note: active.map(|i| self.targets[i].pitch),
        }
    }

    /// Pulo do cantor para `t`: cada nota guarda o que tinha até ser cantada de novo.
    pub fn seek(&mut self, t: f64) {
        self.keep = None;
        self.last = None;
        self.pass += 1;
        for n in self.targets.iter_mut().filter(|n| n.end > t) {
            n.hits.clear();
        }
    }

    /// Volta automática (um dispositivo caiu e voltou): o que já foi cantado não é refeito.
    pub fn resume(&mut self, t: f64) {
        self.keep = Some((t, self.last.unwrap_or(t)));
        self.last = None;
        self.pass += 1;
        for n in &mut self.targets {
            if n.start < t {
                n.pass = self.pass;
            } else {
                n.hits.clear();
            }
        }
    }

    pub fn restart(&mut self) {
        for n in &mut self.targets {
            (n.got, n.total, n.pass) = (0.0, 0.0, 0);
            (n.offset, n.voiced) = (0.0, 0.0);
            n.hits.clear();
        }
        (self.last, self.keep, self.pass) = (None, None, 1);
    }

    /// Trechos acertados de cada nota que pontua: (posição em `Song::notes`, começo e fim em s).
    pub fn hits(&self) -> impl Iterator<Item = (usize, &[(f64, f64)])> {
        self.targets.iter().map(|n| (n.note, &*n.hits))
    }

    /// Cada nota que pontua, na ordem da música.
    pub fn notes(&self) -> impl Iterator<Item = NoteResult> + '_ {
        self.targets.iter().map(|n| NoteResult {
            hit: match (n.end - n.start) * n.weight {
                full if full > 0.0 => (n.got / full).clamp(0.0, 1.0),
                _ => 0.0,
            },
            offset: (n.voiced > 0.0).then_some(n.offset / n.voiced),
        })
    }

    /// Embalo no ponto `t` da música, contando só as caixas que já terminaram e por onde a voz passou.
    /// Depois de um pulo para trás, volta ao que era naquele ponto.
    pub fn momentum(&self, t: f64, rules: &Rules) -> Momentum {
        let t = self.last.map_or(t, |l| l.min(t));
        let sung = self.targets.iter().take_while(|n| n.end <= t);
        Momentum::of(
            rules,
            sung.filter_map(|n| {
                let full = (n.end - n.start) * n.weight;
                (full > 0.0 && n.total >= JUDGED * full).then_some(n.got / full)
            }),
        )
    }

    pub fn score(&self) -> Score {
        let got: f64 = self.targets.iter().map(|n| n.got).sum();
        let total: f64 = self.targets.iter().map(|n| n.total).sum();
        let ratio = |a: f64, b: f64| if b > 0.0 { (a / b).min(1.0) } else { 0.0 };
        Score {
            points: (MAX_POINTS * ratio(got, self.weight)).round_ties_even() as u32,
            precision: ratio(got, total),
            coverage: ratio(total, self.weight),
        }
    }

    fn points(&self, got: f64) -> u32 {
        (MAX_POINTS * (got / self.weight).clamp(0.0, 1.0)).round_ties_even() as u32
    }

    pub fn golden(&self) -> Golden {
        let golden = || self.targets.iter().filter(|n| n.weight > 1.0);
        let hit = |n: &&Target| n.got >= GOLDEN_HIT * (n.end - n.start) * n.weight;
        Golden {
            hit: golden().filter(hit).count() as u32,
            total: golden().count() as u32,
            points: self.points(golden().map(|n| n.got).sum()),
        }
    }

    /// Pontos que uma frase (intervalo de `Song::notes`) já deu.
    pub fn line_points(&self, notes: &Range<usize>) -> u32 {
        let line = self.targets.iter().filter(|n| notes.contains(&n.note));
        self.points(line.map(|n| n.got).sum())
    }

    /// Precisão de uma frase (intervalo de `Song::notes`); `None` se nada dela foi cantado.
    pub fn line(&self, notes: &Range<usize>) -> Option<f64> {
        let line = self.targets.iter().filter(|n| notes.contains(&n.note));
        let (got, total) = line.fold((0.0, 0.0), |s, n| (s.0 + n.got, s.1 + n.total));
        (total > 0.0).then_some(got / total)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Notas de 1 s em sequência: 0, 4 (dourada), 7 e um rap, que não conta.
    fn song() -> Song {
        Song::parse(b"#BPM:15\n: 0 1 0 a\n* 1 1 4 b\n- 2\n: 2 1 7 c\nR 3 1 0 d\n").unwrap()
    }

    fn hz(semitones: f64) -> f64 {
        440.0 * ((semitones - 9.0) / 12.0).exp2()
    }

    /// Canta de `from` a `to`, a 100 quadros/s, a altura dada por `f`.
    fn sing(s: &mut Scorer, from: f64, to: f64, f: impl Fn(f64) -> Option<f64>) {
        let n = ((to - from) * 100.0).round() as u32;
        for i in 0..=n {
            let t = from + f64::from(i) / 100.0;
            s.frame(t, f(t));
        }
    }

    fn right(t: f64) -> Option<f64> {
        Some(hz([0.0, 4.0, 7.0, 0.0, 0.0][t as usize]))
    }

    #[test]
    fn a_perfect_take_scores_almost_everything() {
        let mut s = Scorer::new(&song(), true);
        sing(&mut s, 0.0, 4.0, right);
        let r = s.score();
        assert!(r.points > 9_950, "{r:?}");
        assert!((r.precision - 1.0).abs() < 1e-9);
        assert_eq!(s.hits().next().unwrap().1.len(), 1);
    }

    #[test]
    fn golden_notes_weigh_double() {
        let mut s = Scorer::new(&song(), true);
        let golden = |t| right(t).filter(|_| (1.0..2.0).contains(&t));
        sing(&mut s, 0.0, 4.0, golden);
        let points = s.score().points;
        assert!((4_950..=5_050).contains(&points), "{points}");
    }

    #[test]
    fn octave_and_tolerance() {
        let song = song();
        for (shift, any, hit) in [
            (TOLERANCE - 0.01, false, true),
            (TOLERANCE + 0.01, false, false),
            (12.0, true, true),
            (12.0, false, false),
            (-11.6, true, true),
            (6.0, true, false),
        ] {
            let mut s = Scorer::new(&song, any);
            assert_eq!(s.frame(0.4, Some(hz(shift))).hit, hit, "{shift} {any}");
        }
    }

    #[test]
    fn singing_again_replaces_only_what_was_sung_again() {
        let mut s = Scorer::new(&song(), true);
        sing(&mut s, 0.0, 3.0, right);
        let before = s.score().points;
        s.seek(2.0);
        assert_eq!(s.score().points, before);
        sing(&mut s, 2.0, 3.0, |_| None);
        let after = s.score();
        assert!((7_400..=7_550).contains(&after.points), "{after:?}");
        // Volta automática para o meio da 2ª nota: as que já estavam cantadas continuam valendo.
        s.restart();
        sing(&mut s, 0.0, 2.5, right);
        s.resume(1.5);
        sing(&mut s, 1.5, 2.4, |_| None);
        assert!(s.line(&(0..2)).unwrap() > 0.99);
        assert_eq!(s.line(&(2..4)), Some(0.0));
    }

    #[test]
    fn momentum_counts_finished_boxes_and_follows_seeks() {
        let rules = crate::momentum::Mode::default().rules();
        let mut s = Scorer::new(&song(), true);
        sing(&mut s, 0.0, 1.5, right);
        // A 2ª caixa ainda está no meio.
        assert_eq!(s.momentum(1.5, rules).count, 1);
        sing(&mut s, 1.5, 2.0, right);
        sing(&mut s, 2.0, 3.0, |_| None);
        let m = s.momentum(3.0, rules);
        assert_eq!((m.count, m.peak, m.misses), (0, 2, 1));
        // Pulo para trás: a caixa errada ainda não foi cantada de novo.
        s.seek(2.0);
        assert_eq!(s.momentum(2.0, rules).count, 2);
        sing(&mut s, 2.0, 3.1, right);
        assert!(s.momentum(3.1, rules).perfect());
        // Pulou as duas primeiras: não são erros.
        s.restart();
        s.seek(2.0);
        sing(&mut s, 2.0, 3.1, right);
        assert_eq!(s.momentum(3.1, rules).count, 1);
        assert!(s.momentum(3.1, rules).perfect());
    }

    #[test]
    fn practice_shows_precision_and_coverage_apart() {
        let mut s = Scorer::new(&song(), true);
        sing(&mut s, 0.0, 1.0, right);
        let r = s.score();
        assert!((0.24..=0.26).contains(&r.coverage), "{r:?}");
        assert!(r.precision > 0.98);
        assert_eq!(s.line(&(2..4)), None);
    }
}
