//! Letra resumida (refrão escrito uma vez só) em letra completa: compara as linhas com o que a transcrição ouviu e acha a
//! ordem em que elas são cantadas. E os trechos de voz que a transcrição ouve.

use crate::criteria::Criteria;
use crate::curve::levels;
use crate::math::{argmin, percentile, runs};
use crate::words::plain;
use std::collections::HashMap;

/// Um trecho transcrito (s).
#[derive(Clone, Debug, PartialEq)]
pub struct Heard {
    pub start: f64,
    pub end: f64,
    pub text: String,
}

/// Palavras por segundo que ninguém canta: em trechos curtos ou sem palavras a transcrição às vezes inventa ou repete texto.
/// Medido em 18 músicas: o canto de verdade chega a 5,1 (rap); o inventado começa em 7,9.
const TOO_FAST: f64 = 7.0;

/// Corta a voz (mono a 16 kHz) nos silêncios, em trechos de até `hear_max` segundos: começo e fim.
pub fn phrases(voice: &[f32], c: &Criteria) -> Vec<(f64, f64)> {
    const STEP: f64 = crate::curve::STEP;
    let level = levels(voice, c);
    let gate = c.hear_level * percentile(&level, c.level_typical);
    let mut out: Vec<(f64, f64)> = Vec::new();
    let mut loud: Vec<(usize, usize)> = Vec::new();
    for r in runs(level.iter().map(|l| *l > gate)) {
        match loud.last_mut() {
            Some(last) if (r.0 + 1 - last.1) as f64 * STEP <= c.hear_pause => last.1 = r.1,
            _ => loud.push(r),
        }
    }
    for (a, b) in loud {
        let (mut a, b) = (a as f64 * STEP, b as f64 * STEP);
        if b - a < c.hear_min {
            continue;
        }
        if let Some(last) = out.last_mut()
            && b - last.0 <= c.hear_max
            && a - last.1 < c.hear_join
        {
            last.1 = b;
            continue;
        }
        while b - a > c.hear_max {
            let from = ((a + c.hear_max * c.hear_cut) / STEP) as usize;
            let to = ((a + c.hear_max) / STEP) as usize;
            let quietest = argmin(level[from..to.max(from + 1)].iter().copied());
            let cut = (from + quietest) as f64 * STEP;
            out.push((a, cut));
            a = cut;
        }
        out.push((a, b));
    }
    out.iter()
        .map(|(a, b)| ((a - c.hear_pad).max(0.0), b + c.hear_pad))
        .collect()
}

/// 0 = mesma palavra, 1 = nada a ver.
fn unlike(a: &str, b: &str, rigour: f64) -> f64 {
    let (a, b): (Vec<char>, Vec<char>) = (a.chars().collect(), b.chars().collect());
    let mut row: Vec<usize> = (0..=b.len()).collect();
    for (i, x) in a.iter().enumerate() {
        let mut diagonal = std::mem::replace(&mut row[0], i + 1);
        for (j, y) in b.iter().enumerate() {
            let swap = diagonal + usize::from(x != y);
            diagonal = row[j + 1];
            row[j + 1] = swap.min(diagonal + 1).min(row[j] + 1);
        }
    }
    (rigour * row[b.len()] as f64 / a.len().max(b.len()).max(1) as f64).min(1.0)
}

/// Passo do caminho: palavra da letra não ouvida, palavra ouvida a mais, as duas batem, ou pulo para outra linha.
#[derive(Clone, Copy)]
enum Step {
    Miss,
    Extra,
    Match,
    Jump(u32),
}

/// Ordem cantada das linhas de `lines` (como em [`crate::words::clean`]), com o começo aproximado de cada uma (s).
pub fn guess(heard: &[Heard], lines: &[String], c: &Criteria) -> Vec<(usize, Option<f64>)> {
    let split = |t: &str| -> Vec<String> {
        let words = t.split(|c: char| c.is_whitespace() || c == '-').map(plain);
        words.filter(|w| !w.is_empty()).collect()
    };
    let said: Vec<(String, f64)> = heard
        .iter()
        .map(|h| (h, split(&h.text)))
        .filter(|(h, words)| words.len() as f64 <= TOO_FAST * (h.end - h.start))
        .flat_map(|(h, words)| words.into_iter().map(|w| (w, h.start)))
        .collect();
    let mut flat: Vec<String> = Vec::new();
    // Onde cada linha começa em `flat`, e o fim da última.
    let mut doors = vec![0];
    for l in lines {
        flat.extend(l.split_whitespace().map(plain).filter(|w| !w.is_empty()));
        doors.push(flat.len());
    }
    let path = path(&said, &flat, &doors, c);

    let mut out: Vec<(usize, Option<f64>)> = Vec::new();
    let mut last = None;
    for (word, at) in path {
        let line = doors.partition_point(|d| *d <= word) - 1;
        let follows = last.is_some_and(|l| l + 1 == word) && doors[line] != word;
        if !follows {
            out.push((line, None));
        }
        let here = out.last_mut().expect("acabou de entrar");
        here.1 = here.1.or(at.map(|i: usize| said[i].1));
        last = Some(word);
    }
    out
}

/// Palavras da letra na ordem cantada, cada uma com a palavra ouvida que a confirma, pelo menor preço.
fn path(
    said: &[(String, f64)],
    flat: &[String],
    doors: &[usize],
    c: &Criteria,
) -> Vec<(usize, Option<usize>)> {
    const TINY: f64 = 1e-9;
    let n = flat.len();
    let mut memo: HashMap<(&str, &str), f64> = HashMap::new();
    let mut cost = vec![f64::INFINITY; n + 1];
    cost[0] = 0.0;
    let mut steps: Vec<Vec<Step>> = Vec::with_capacity(said.len() + 1);
    for t in 0..=said.len() {
        let mut step = vec![Step::Extra; n + 1];
        if t > 0 {
            let word = &*said[t - 1].0;
            let before = std::mem::replace(&mut cost, Vec::with_capacity(n + 1));
            cost.extend(before.iter().map(|v| v + c.order_extra));
            for (p, w) in flat.iter().enumerate() {
                let differ = memo.entry((word, w));
                let differ = *differ.or_insert_with(|| unlike(word, w, c.order_unlike));
                let v = before[p] + differ;
                if v <= cost[p + 1] {
                    (cost[p + 1], step[p + 1]) = (v, Step::Match);
                }
            }
        }
        // Pular uma linha pode abrir caminho para faltar palavra, e o contrário: algumas passadas bastam.
        for pass in 0..3 {
            for p in 1..=n {
                if cost[p - 1] + c.order_miss < cost[p] - TINY {
                    (cost[p], step[p]) = (cost[p - 1] + c.order_miss, Step::Miss);
                }
            }
            if pass < 2 {
                let from = doors[argmin(doors.iter().map(|d| cost[*d]))];
                for d in doors {
                    if cost[from] + c.order_jump < cost[*d] - TINY {
                        (cost[*d], step[*d]) = (cost[from] + c.order_jump, Step::Jump(from as u32));
                    }
                }
            }
        }
        steps.push(step);
    }
    let mut p = doors[argmin(doors.iter().map(|d| cost[*d]))];
    let mut t = said.len();
    let mut out = Vec::new();
    // O limite só existe para um laço de pulos nunca prender o programa.
    for _ in 0..20 * (n + said.len() + 1) {
        if t == 0 && p == 0 {
            break;
        }
        match steps[t][p] {
            Step::Match => {
                out.push((p - 1, Some(t - 1)));
                (t, p) = (t - 1, p - 1);
            }
            Step::Extra if t == 0 => break,
            Step::Extra => t -= 1,
            Step::Miss => {
                out.push((p - 1, None));
                p -= 1;
            }
            Step::Jump(from) => p = from as usize,
        }
    }
    out.reverse();
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    const LINES: [&str; 5] = [
        "o gato subiu no telhado",
        "a lua ficou olhando",
        "canta comigo agora",
        "bem alto sem parar",
        "depois choveu na rua",
    ];

    fn order(said: &[&str]) -> Vec<usize> {
        let heard: Vec<Heard> = said
            .iter()
            .enumerate()
            .map(|(i, t)| Heard {
                start: i as f64 * 3.0,
                end: i as f64 * 3.0 + 2.0,
                text: (*t).into(),
            })
            .collect();
        let lines = LINES.map(str::to_owned);
        let got = guess(&heard, &lines, &Criteria::default());
        got.iter().map(|g| g.0).collect()
    }

    #[test]
    fn the_chorus_comes_back() {
        let l = LINES;
        let said = [l[0], l[1], l[2], l[3], l[4], l[2], l[3], l[2], l[3]];
        assert_eq!(order(&said), [0, 1, 2, 3, 4, 2, 3, 2, 3]);
    }

    #[test]
    fn wrong_words_still_match() {
        let said = [
            "o pato subiu telhado",
            LINES[1],
            "canta comigo hora",
            LINES[3],
            LINES[4],
            "conta comigo agora",
            "bem alto sem para",
        ];
        assert_eq!(order(&said), [0, 1, 2, 3, 4, 2, 3]);
    }

    #[test]
    fn made_up_words_add_no_line() {
        let lines = LINES.map(str::to_owned);
        let said = |start: f64, end: f64, text: &str| Heard {
            start,
            end,
            text: text.into(),
        };
        let mut heard: Vec<Heard> = (0..5)
            .map(|i| said(i as f64 * 3.0, i as f64 * 3.0 + 2.5, LINES[i]))
            .collect();
        // 10 palavras em 1 s, entre a terceira linha e a quarta.
        let invented = "canta a lua ficou olhando o gato subiu no telhado";
        heard.insert(3, said(8.5, 9.5, invented));
        let order = |heard: &[Heard]| -> Vec<usize> {
            let got = guess(heard, &lines, &Criteria::default());
            got.iter().map(|g| g.0).collect()
        };
        assert_eq!(order(&heard), [0, 1, 2, 3, 4]);
        // Com tempo para serem cantadas, as mesmas palavras valem.
        heard[3].end = 12.0;
        assert_ne!(order(&heard), [0, 1, 2, 3, 4]);
    }

    #[test]
    fn nothing_heard_keeps_nothing() {
        assert!(order(&[]).is_empty());
    }

    #[test]
    fn voice_is_cut_at_the_pauses() {
        let c = Criteria::default();
        let tone = |s: usize| (0..s * 1600).map(|i| (i as f32 * 0.2).sin() * 0.3);
        let quiet = |s: usize| std::iter::repeat_n(0.0f32, s * 1600);
        // 2 s de voz, 5 s de pausa, 40 s de voz.
        let voice: Vec<f32> = tone(20).chain(quiet(50)).chain(tone(400)).collect();
        let got = phrases(&voice, &c);
        assert_eq!(got.len(), 3, "{got:?}");
        assert!(got[0].0 == 0.0 && (got[0].1 - 2.17).abs() < 0.03);
        assert!(got.iter().all(|(a, b)| b - a <= c.hear_max + 0.31));
        assert!(phrases(&[], &c).is_empty());
    }
}
