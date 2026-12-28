//! Encaixe da letra no áudio. A rede diz a chance de cada letra a cada 20 ms; aqui um Viterbi acha o caminho que passa
//! por todas, na ordem. Entre as linhas há um curinga, que aceita voz fora da letra (gritos, coro) por um preço.

use crate::criteria::Criteria;
use crate::words::{Lines, is_vowel, plain};
use serde::{Deserialize, Serialize};
use std::collections::HashMap;

/// Segundos entre dois quadros da rede.
pub const FRAME_S: f64 = 0.02;

/// Log-probabilidade de cada símbolo em cada quadro.
#[derive(Clone, Debug, Default)]
pub struct Emissions {
    pub values: Vec<f32>,
    /// Símbolos por quadro.
    pub symbols: usize,
}

impl Emissions {
    pub fn frames(&self) -> usize {
        self.values.len().checked_div(self.symbols).unwrap_or(0)
    }

    fn row(&self, frame: usize) -> &[f32] {
        &self.values[frame * self.symbols..][..self.symbols]
    }
}

/// Símbolos que a rede conhece.
#[derive(Clone, Debug)]
pub struct Vocab {
    ids: HashMap<char, usize>,
    blank: usize,
    /// Fim de palavra.
    bar: usize,
}

impl Vocab {
    /// `None` = faltam o vazio (`<pad>`) ou o fim de palavra (`|`).
    pub fn new(symbols: impl IntoIterator<Item = (String, usize)>) -> Option<Self> {
        let (mut ids, mut blank) = (HashMap::new(), None);
        for (s, id) in symbols {
            let mut letters = s.chars();
            match (letters.next(), letters.next()) {
                (Some(c), None) => {
                    ids.insert(c, id);
                }
                _ if s == "<pad>" => blank = Some(id),
                _ => {}
            }
        }
        let bar = ids.remove(&'|')?;
        ids.remove(&'-');
        Some(Self {
            ids,
            blank: blank?,
            bar,
        })
    }

    /// Letras que a rede conhece, tentando como está, em minúscula, em maiúscula e sem acento.
    fn tokens(&self, text: &str) -> Vec<(usize, char)> {
        let find = |c: char| {
            let bare = plain(c.encode_utf8(&mut [0; 4]));
            let lower = c.to_lowercase().next();
            let upper = c.to_uppercase().next();
            let bare = bare.chars().next();
            let tries = [
                Some(c),
                lower,
                upper,
                bare,
                bare.map(|b| b.to_ascii_uppercase()),
            ];
            let id = tries.into_iter().flatten().find_map(|c| self.ids.get(&c));
            id.map(|id| (*id, c))
        };
        text.replace('’', "'").chars().filter_map(find).collect()
    }
}

/// Sílaba com os seus tempos (s).
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct Syl {
    pub text: String,
    pub line: usize,
    /// Palavra, contada na música toda.
    pub word: usize,
    /// Ataque.
    pub start: f64,
    pub vowel: f64,
    /// Consoante final, se houver.
    pub coda: Option<f64>,
    /// Confiança do encaixe, de 0 a 1.
    pub score: f64,
}

/// O que cabe antes de uma letra: dentro da palavra, entre palavras e entre linhas.
const INSIDE: usize = 0;
const WORD: usize = 1;
const LINE: usize = 2;

/// Sílabas que a rede não consegue ouvir (só números, por exemplo) ficam de fora.
pub fn align(e: &Emissions, vocab: &Vocab, lines: &Lines, c: &Criteria) -> Vec<Syl> {
    let mut syls = Vec::new();
    let (mut tokens, mut gaps, mut owner, mut letters) = (vec![], vec![], vec![], vec![]);
    let mut word = 0;
    for (l, line) in lines.iter().enumerate() {
        let mut gap = LINE;
        for w in line {
            gap = gap.max(WORD);
            for text in w {
                let found = vocab.tokens(text);
                if found.is_empty() {
                    continue;
                }
                for (id, letter) in found {
                    tokens.push(id);
                    letters.push(letter);
                    owner.push(syls.len());
                    gaps.push(std::mem::replace(&mut gap, INSIDE));
                }
                syls.push(Syl {
                    text: text.clone(),
                    line: l,
                    word,
                    ..Syl::default()
                });
            }
            word += 1;
        }
    }
    gaps.push(LINE);
    if tokens.is_empty() || e.frames() == 0 {
        return Vec::new();
    }
    let gap = |frame: usize| {
        let row = e.row(frame);
        let blank = f64::from(row[vocab.blank]);
        let bar = f64::from(row[vocab.bar]);
        let top = blank.max(bar);
        let between = top + ((blank - top).exp() + (bar - top).exp()).ln();
        let letters = row.iter().enumerate();
        let letters = letters.filter(|(i, _)| *i != vocab.blank && *i != vocab.bar);
        let loudest = letters.fold(f64::NEG_INFINITY, |m, (_, v)| m.max(f64::from(*v)));
        [blank, between, between.max(loudest - c.align_filler)]
    };
    let spans = viterbi(e, &tokens, &gaps, gap);

    let score = |i: usize| {
        let (first, last) = spans[i];
        let frames = first..=last;
        let best = frames.fold(f32::NEG_INFINITY, |m, f| m.max(e.row(f)[tokens[i]]));
        f64::from(best.exp())
    };
    for (k, s) in syls.iter_mut().enumerate() {
        let from = owner.partition_point(|o| *o < k);
        let to = owner.partition_point(|o| *o <= k);
        let vowels: Vec<usize> = (from..to).filter(|i| is_vowel(letters[*i])).collect();
        let first = vowels.first().copied().unwrap_or(from);
        let last = vowels.last().copied().unwrap_or(to - 1);
        let time = |i: usize| spans[i].0 as f64 * FRAME_S;
        s.start = time(from);
        s.vowel = time(first);
        s.coda = (last + 1 < to).then(|| time(last + 1));
        s.score = (from..to).map(score).sum::<f64>() / (to - from) as f64;
    }
    syls
}

/// Primeiro e último quadro de cada letra. Os estados são intervalo, letra, intervalo, letra...; de uma letra dá para ir
/// direto à seguinte, se for outra.
fn viterbi(
    e: &Emissions,
    tokens: &[usize],
    gaps: &[usize],
    gap: impl Fn(usize) -> [f64; 3],
) -> Vec<(usize, usize)> {
    let states = 2 * tokens.len() + 1;
    let frames = e.frames();
    let mut cost = vec![f64::NEG_INFINITY; states];
    cost[0] = gap(0)[gaps[0]];
    cost[1] = f64::from(e.row(0)[tokens[0]]);
    let mut next = cost.clone();
    let mut back = vec![0u8; frames * states];
    for t in 1..frames {
        let (row, gap) = (e.row(t), gap(t));
        let back = &mut back[t * states..][..states];
        for s in 0..states {
            let (mut best, mut from) = (cost[s], 0);
            if s >= 1 && cost[s - 1] > best {
                (best, from) = (cost[s - 1], 1);
            }
            let i = s / 2;
            if s % 2 == 1 {
                if i >= 1 && tokens[i] != tokens[i - 1] && cost[s - 2] > best {
                    (best, from) = (cost[s - 2], 2);
                }
                next[s] = best + f64::from(row[tokens[i]]);
            } else {
                next[s] = best + gap[gaps[i]];
            }
            back[s] = from;
        }
        std::mem::swap(&mut cost, &mut next);
    }
    let mut s = if cost[states - 1] >= cost[states - 2] {
        states - 1
    } else {
        states - 2
    };
    let mut spans = vec![(0, 0); tokens.len()];
    let mut seen = vec![false; tokens.len()];
    for t in (0..frames).rev() {
        if s % 2 == 1 {
            let i = s / 2;
            spans[i].0 = t;
            if !std::mem::replace(&mut seen[i], true) {
                spans[i].1 = t;
            }
        }
        s -= usize::from(back[t * states + s]).min(s);
    }
    spans
}

#[cfg(test)]
mod tests {
    use super::*;

    fn vocab() -> Vocab {
        let symbols = ["<pad>", "|", "L", "A", "N"].iter().enumerate();
        Vocab::new(symbols.map(|(i, s)| ((*s).to_owned(), i))).unwrap()
    }

    /// Um quadro para cada símbolo, com 90% de certeza.
    fn say(symbols: &[usize]) -> Emissions {
        let row =
            |&s: &usize| (0..5).map(move |k| if k == s { 0.9f32.ln() } else { 0.025f32.ln() });
        Emissions {
            values: symbols.iter().flat_map(row).collect::<Vec<_>>(),
            symbols: 5,
        }
    }

    #[test]
    fn finds_each_syllable_in_order() {
        // "la lán": o acento cai para a letra que a rede conhece.
        let e = say(&[0, 2, 0, 3, 3, 1, 2, 3, 0, 4, 0, 0]);
        let lines = vec![vec![vec!["la".into()], vec!["lán".into()]]];
        let s = align(&e, &vocab(), &lines, &Criteria::default());
        let times: Vec<_> = s.iter().map(|s| (s.start, s.vowel, s.coda)).collect();
        assert_eq!(times, [(0.02, 0.06, None), (0.12, 0.14, Some(0.18))]);
        assert!(s.iter().all(|s| (s.score - 0.9).abs() < 1e-6));
        assert_eq!((s[0].word, s[1].word), (0, 1));
    }

    #[test]
    fn what_the_network_cannot_hear_is_left_out() {
        let lines = vec![vec![vec!["99".into()]]];
        assert!(align(&say(&[0, 0]), &vocab(), &lines, &Criteria::default()).is_empty());
        assert!(Vocab::new([("A".to_owned(), 0)]).is_none());
    }
}
