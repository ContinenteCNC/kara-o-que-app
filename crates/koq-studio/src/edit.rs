//! Correções à mão: as notas como a tela as mostra, numa lista só, e de volta para as linhas do `.txt`.

use crate::notes::{Source, Sung};
use crate::txt::Note;
use koq_core::ultrastar::Kind;
use serde::{Deserialize, Serialize};

/// Menor nota que dá para gravar (s).
pub const MIN_LEN: f64 = 0.01;
/// 0,13 - 0,12 dá um pouco menos que 0,01.
const ROUNDING: f64 = 1e-6;
const MAX_NOTES: usize = 20_000;
pub const MAX_TEXT: usize = 60;
/// Maior música (s) e maior distância de C4 (semitons).
const MAX_TIME: f64 = 7_200.0;
pub const MAX_PITCH: i32 = 60;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Type {
    #[default]
    Normal,
    Golden,
    Freestyle,
    Rap,
}

#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub struct Box {
    pub start: f64,
    pub end: f64,
    /// Semitons, 0 = C4.
    pub pitch: i32,
    /// Sílaba; "~" continua a anterior.
    pub text: String,
    #[serde(default)]
    pub kind: Type,
    /// A palavra acaba aqui.
    #[serde(default)]
    pub word_end: bool,
    /// Começa uma frase.
    #[serde(default)]
    pub line_start: bool,
}

impl Box {
    /// Mesmo lugar (ms), altura, texto e tipo.
    fn same(&self, o: &Self) -> bool {
        let ms = |t: f64| (t * 1000.0).round();
        ms(self.start) == ms(o.start)
            && ms(self.end) == ms(o.end)
            && (self.pitch, &self.text, self.kind) == (o.pitch, &o.text, o.kind)
    }
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum EditError {
    Empty,
    TooMany,
    /// Nota fora do permitido, no segundo dado.
    Bad(f64),
    /// Duas notas no mesmo lugar, no segundo dado.
    Overlap(f64),
}

/// As notas do programa. Sílaba sem altura vira freestyle, que não pontua.
pub fn boxes(all: &[Sung]) -> Vec<Box> {
    let mut out: Vec<Box> = Vec::new();
    for (k, s) in all.iter().enumerate() {
        let next = all.get(k + 1).map(|n| n.syl.word);
        let start = s.parts.first().map_or(s.syl.start, |p| p.start);
        let silent = s.source == Source::None || s.parts.is_empty();
        let new_line = k > 0 && all[k - 1].syl.line != s.syl.line;
        let count = s.parts.len().max(1);
        for i in 0..count {
            let part = s.parts.get(i);
            out.push(Box {
                start: part.map_or(start, |p| p.start),
                // Sílaba curtíssima e sem altura pode acabar antes de começar: o fim já vem adiantado pelo `onset`.
                end: part.map_or(s.end.max(start + MIN_LEN), |p| p.end),
                pitch: part.map_or(0, |p| p.pitch.round_ties_even() as i32),
                text: if i == 0 {
                    s.syl.text.clone()
                } else {
                    "~".into()
                },
                kind: if silent {
                    Type::Freestyle
                } else {
                    Type::Normal
                },
                word_end: i + 1 == count && next != Some(s.syl.word),
                line_start: new_line && i == 0,
            });
        }
    }
    out
}

/// Confere e separa em linhas. Notas que se encostam são encurtadas para caber.
pub fn lines(notes: &[Box]) -> Result<Vec<Vec<Note>>, EditError> {
    if notes.is_empty() {
        return Err(EditError::Empty);
    }
    if notes.len() > MAX_NOTES {
        return Err(EditError::TooMany);
    }
    let mut sorted: Vec<&Box> = notes.iter().collect();
    sorted.sort_by(|a, b| a.start.total_cmp(&b.start));
    let mut out: Vec<Vec<Note>> = vec![Vec::new()];
    for (i, n) in sorted.iter().enumerate() {
        let text = n.text.split_whitespace().collect::<Vec<_>>().join(" ");
        let fits = (0.0..MAX_TIME).contains(&n.start)
            && n.end.is_finite()
            && n.end - n.start >= MIN_LEN - ROUNDING
            && n.pitch.abs() <= MAX_PITCH
            && text.chars().count() <= MAX_TEXT;
        if !fits {
            return Err(EditError::Bad(n.start));
        }
        let next = sorted.get(i + 1).map(|n| n.start);
        let end = next.map_or(n.end, |t| t.min(n.end));
        if end - n.start < MIN_LEN - ROUNDING {
            return Err(EditError::Overlap(n.start));
        }
        if n.line_start && !out[out.len() - 1].is_empty() {
            out.push(Vec::new());
        }
        let mut text = if text.is_empty() { "~".into() } else { text };
        if n.word_end || next.is_none() {
            text.push(' ');
        }
        out.last_mut().expect("nunca vazio").push(Note {
            kind: match n.kind {
                Type::Normal => Kind::Normal,
                Type::Golden => Kind::Golden,
                Type::Freestyle => Kind::Freestyle,
                Type::Rap => Kind::Rap,
            },
            start: n.start,
            end,
            pitch: n.pitch,
            text,
        });
    }
    Ok(out)
}

/// Notas que só a mão tem (mudadas ou novas) e as do programa que ela tirou ou mudou.
pub fn diff<'a>(program: &'a [Box], hand: &'a [Box]) -> (Vec<&'a Box>, Vec<&'a Box>) {
    fn only<'a>(a: &'a [Box], b: &[Box]) -> Vec<&'a Box> {
        a.iter().filter(|n| !b.iter().any(|o| o.same(n))).collect()
    }
    (only(hand, program), only(program, hand))
}

/// Análise refeita: as correções ficam, e as notas novas que encostam numa delas, ou no lugar de uma apagada, saem.
/// `None` se não há correção.
pub fn carry(old: &[Box], hand: &[Box], new: &[Box]) -> Option<Vec<Box>> {
    const SLACK: f64 = 0.005;
    let (mine, gone) = diff(old, hand);
    if mine.is_empty() && gone.is_empty() {
        return None;
    }
    let touched = |n: &&Box| {
        let mut spans = mine.iter().chain(&gone);
        spans.any(|s| n.start < s.end - SLACK && s.start + SLACK < n.end)
    };
    let kept = new.iter().filter(|n| !touched(n));
    let mut out: Vec<Box> = kept.chain(mine.iter().copied()).cloned().collect();
    out.sort_by(|a, b| a.start.total_cmp(&b.start));
    Some(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn note(start: f64, pitch: i32) -> Box {
        Box {
            start,
            end: start + 0.5,
            pitch,
            text: "la".into(),
            kind: Type::Normal,
            word_end: true,
            line_start: false,
        }
    }

    #[test]
    fn corrections_survive_a_new_analysis() {
        let old = [note(0.0, 1), note(1.0, 2), note(2.0, 3)];
        // A segunda mudou de altura e a terceira foi apagada.
        let hand = [note(0.0, 1), note(1.0, 7)];
        let new = [note(0.1, 1), note(1.1, 2), note(2.1, 3), note(3.0, 4)];
        let got = carry(&old, &hand, &new).unwrap();
        let got: Vec<_> = got.iter().map(|n| (n.start, n.pitch)).collect();
        assert_eq!(got, [(0.1, 1), (1.0, 7), (3.0, 4)]);
        assert_eq!(carry(&old, &old, &new), None);
    }

    #[test]
    fn a_tiny_silent_syllable_still_fits() {
        let mut all = vec![Sung::default(), Sung::default()];
        (all[0].syl.start, all[0].end) = (0.12, 0.11);
        (all[1].syl.start, all[1].end) = (0.13, 0.5);
        let got = lines(&boxes(&all)).unwrap();
        assert_eq!((got[0].len(), got[0][0].kind), (2, Kind::Freestyle));
        assert!(got[0][0].end > got[0][0].start);
    }

    #[test]
    fn checks_what_the_hand_did() {
        let mut second = note(0.4, 2);
        second.line_start = true;
        second.text = "  ".into();
        let got = lines(&[second.clone(), note(0.0, 1)]).unwrap();
        assert_eq!((got.len(), got[0][0].end, &*got[1][0].text), (2, 0.4, "~ "));
        assert_eq!(lines(&[]), Err(EditError::Empty));
        assert_eq!(
            lines(&[note(1.0, 1), note(1.0, 2)]),
            Err(EditError::Overlap(1.0))
        );
        assert_eq!(lines(&[note(1.0, 99)]), Err(EditError::Bad(1.0)));
        assert!(matches!(
            lines(&[note(f64::NAN, 1)]),
            Err(EditError::Bad(_))
        ));
    }
}
