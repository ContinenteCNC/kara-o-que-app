//! Medidor de embalo: um contador que sobe a cada caixa acertada; uma errada desce um nível inteiro, sem zerar
//! tudo. Só mostra; não muda a nota.

use std::collections::VecDeque;

/// O que define o medidor, num lugar só: uma dificuldade futura troca estes valores, nunca a tolerância da nota.
#[derive(Clone, Copy, Debug)]
pub struct Rules {
    /// Uma caixa conta como acertada com pelo menos esta parte do tempo no tom.
    pub hit: f64,
    /// A partir de quantas caixas o medidor passa a aquecendo, embalado e pegando fogo.
    pub steps: [u32; 3],
    /// Quantos níveis uma caixa errada desce.
    pub drop: usize,
    /// Cobertura (0 a 1) a partir da qual o outro mostrador passa a cada um dos mesmos níveis.
    pub cover: [f64; 3],
}

/// Medidos em sessões de verdade (0.25.0, ver CLAUDE.md): exigindo 20% da caixa, ninguém chegava ao fogo numa música.
pub const RULES: Rules = Rules {
    hit: 0.1,
    steps: [4, 10, 16],
    drop: 1,
    cover: [0.3, 0.45, 0.6],
};

impl Rules {
    /// Uma caixa errada leva o contador ao começo de um nível de baixo; do primeiro nível, a zero.
    fn after_miss(&self, count: u32) -> u32 {
        let level = self.steps.partition_point(|s| count >= *s);
        match level.saturating_sub(self.drop) {
            0 => 0,
            below => self.steps[below - 1],
        }
    }
}

/// Quantas das últimas caixas entram no mostrador de cobertura.
pub const RECENT: usize = 8;
/// Antes de tantas caixas a média saltaria a cada uma: ainda não há cobertura.
pub const ENOUGH: usize = 4;

#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Momentum {
    /// O contador agora.
    pub count: u32,
    /// O maior valor a que ele chegou.
    pub peak: u32,
    pub hits: u32,
    pub misses: u32,
    /// Cobertura: quanto das últimas [`RECENT`] caixas foi cantado no tom, 0 a 1. `None` = menos de
    /// [`ENOUGH`] caixas.
    pub cover: Option<f64>,
}

impl Momentum {
    /// `hits`: a parte acertada (0 a 1) de cada caixa já cantada, na ordem da música.
    pub fn of(rules: &Rules, hits: impl IntoIterator<Item = f64>) -> Self {
        let mut m = Self::default();
        let mut recent = VecDeque::with_capacity(RECENT + 1);
        for hit in hits {
            recent.push_back(hit);
            if recent.len() > RECENT {
                recent.pop_front();
            }
            if hit >= rules.hit {
                m.hits += 1;
                m.count += 1;
                m.peak = m.peak.max(m.count);
            } else {
                m.misses += 1;
                m.count = rules.after_miss(m.count);
            }
        }
        m.cover =
            (recent.len() >= ENOUGH).then(|| recent.iter().sum::<f64>() / recent.len() as f64);
        m
    }

    /// Cantou alguma caixa e não errou nenhuma.
    pub fn perfect(&self) -> bool {
        self.hits > 0 && self.misses == 0
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_miss_drops_one_whole_level() {
        let [warm, hot, fire] = RULES.steps;
        for (count, after) in [
            (0, 0),
            (warm - 1, 0),
            (warm, 0),
            (hot - 1, 0),
            (hot, warm),
            (fire - 1, warm),
            (fire, hot),
            (fire + 50, hot),
        ] {
            assert_eq!(RULES.after_miss(count), after, "{count}");
        }
        let hard = Rules { drop: 2, ..RULES };
        assert_eq!((hard.after_miss(fire), hard.after_miss(hot)), (warm, 0));
    }

    #[test]
    fn cover_is_the_mean_of_the_last_boxes() {
        assert_eq!(Momentum::of(&RULES, [1.0; ENOUGH - 1]).cover, None);
        assert_eq!(Momentum::of(&RULES, [1.0, 0.5, 1.0, 0.5]).cover, Some(0.75));
        let mut hits = vec![0.0; 20];
        hits.extend([0.5; RECENT]);
        assert_eq!(Momentum::of(&RULES, hits).cover, Some(0.5));
    }

    #[test]
    fn the_peak_stays_after_a_miss() {
        let [_, hot, fire] = RULES.steps;
        let mut hits = vec![1.0; fire as usize];
        assert!(Momentum::of(&RULES, hits.clone()).perfect());
        hits.extend([RULES.hit / 2.0, RULES.hit]);
        let m = Momentum::of(&RULES, hits);
        assert_eq!((m.count, m.peak), (hot + 1, fire));
        assert_eq!((m.hits, m.misses), (fire + 1, 1));
        assert!(!m.perfect());
        assert!(!Momentum::of(&RULES, []).perfect());
    }
}
