//! Medidor de embalo: um contador que sobe a cada caixa acertada e cai a cada uma errada, conforme a dificuldade.
//! Só mostra; não muda a nota.

use std::collections::VecDeque;

/// O que define o medidor, num lugar só. A dificuldade troca estes valores, nunca a tolerância da nota.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Rules {
    /// Uma caixa conta como acertada com pelo menos esta parte do tempo no tom.
    pub hit: f64,
    /// A partir de quantas caixas o medidor passa a aquecendo, embalado e pegando fogo.
    pub steps: [u32; 3],
    /// Quantas caixas uma errada tira do contador.
    pub miss: u32,
    /// Cobertura (0 a 1) a partir da qual o outro mostrador passa a cada um dos mesmos níveis.
    pub cover: [f64; 3],
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Level {
    #[default]
    Easy,
    Medium,
    Hard,
}

/// Uma errada zera o contador.
const ALL: u32 = u32::MAX;

/// Os critérios de cada edição, na ordem de [`Level`]. A sessão guarda a edição em que foi cantada: depois de um
/// Release, mudar os critérios = acrescentar uma edição, nunca editar uma que já existe.
///
/// Fácil: medido em sessões de verdade de quem está aprendendo. Médio e difícil: cantores simulados (ver CLAUDE.md).
const EDITIONS: [[Rules; 3]; 1] = [[
    Rules {
        hit: 0.1,
        steps: [4, 10, 16],
        miss: 3,
        cover: [0.3, 0.45, 0.6],
    },
    Rules {
        hit: 0.2,
        steps: [6, 12, 20],
        miss: 6,
        cover: [0.4, 0.55, 0.7],
    },
    Rules {
        hit: 0.4,
        steps: [6, 12, 20],
        miss: ALL,
        cover: [0.5, 0.65, 0.8],
    },
]];

/// A dificuldade em que se canta, com a edição dos critérios. O padrão é o das sessões de antes de haver escolha.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Mode {
    pub level: Level,
    edition: u8,
}

impl Mode {
    /// O maior [`Mode::code`] que cabe no arquivo da curva (7 bits).
    pub const MAX_CODE: u8 = 127;

    /// Para cantar agora: a edição mais nova.
    pub fn now(level: Level) -> Self {
        let edition = EDITIONS.len() as u8 - 1;
        Self { level, edition }
    }

    pub fn rules(self) -> &'static Rules {
        &EDITIONS[usize::from(self.edition)][self.level as usize]
    }

    /// Como fica guardada com a sessão: de 1 em diante (0 = não guardada).
    pub fn code(self) -> u8 {
        self.edition * 3 + self.level as u8 + 1
    }

    /// `None` = não guardada, ou de uma versão mais nova do programa.
    pub fn from_code(code: u8) -> Option<Self> {
        let i = code.checked_sub(1)?;
        let level = [Level::Easy, Level::Medium, Level::Hard][usize::from(i % 3)];
        let edition = i / 3;
        (usize::from(edition) < EDITIONS.len()).then_some(Self { level, edition })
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
                m.count = m.count.saturating_sub(rules.miss);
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

    const EASY: &Rules = &EDITIONS[0][0];

    #[test]
    fn a_miss_costs_more_when_harder() {
        // 20 caixas certas (fogo em todas as dificuldades) e uma errada.
        let mut hits = vec![1.0; 20];
        hits.push(0.0);
        let after = [Level::Easy, Level::Medium, Level::Hard]
            .map(|l| Momentum::of(Mode::now(l).rules(), hits.clone()).count);
        assert_eq!(after, [17, 14, 0]);
        // Nunca abaixo de zero.
        assert_eq!(Momentum::of(EASY, [1.0, 0.0]).count, 0);
        // Meia caixa certa vale em todas; um quinto não vale no difícil.
        let hit = |part| {
            [Level::Easy, Level::Medium, Level::Hard].map(|l| part >= Mode::now(l).rules().hit)
        };
        assert_eq!(
            (hit(0.5), hit(0.2), hit(0.1)),
            ([true; 3], [true, true, false], [true, false, false])
        );
    }

    #[test]
    fn the_mode_goes_with_the_session() {
        assert_eq!(Mode::from_code(0), None);
        assert_eq!(Mode::from_code(Mode::MAX_CODE), None);
        assert_eq!(Mode::default().code(), 1);
        let last = EDITIONS.len() as u8 * 3;
        assert!(last <= Mode::MAX_CODE);
        for code in 1..=last {
            assert_eq!(Mode::from_code(code).unwrap().code(), code);
        }
        for r in EDITIONS.as_flattened() {
            assert!(r.steps.is_sorted() && r.cover.is_sorted());
        }
    }

    #[test]
    fn cover_is_the_mean_of_the_last_boxes() {
        assert_eq!(Momentum::of(EASY, [1.0; ENOUGH - 1]).cover, None);
        assert_eq!(Momentum::of(EASY, [1.0, 0.5, 1.0, 0.5]).cover, Some(0.75));
        let mut hits = vec![0.0; 20];
        hits.extend([0.5; RECENT]);
        assert_eq!(Momentum::of(EASY, hits).cover, Some(0.5));
    }

    #[test]
    fn the_peak_stays_after_a_miss() {
        let [.., fire] = EASY.steps;
        let mut hits = vec![1.0; fire as usize];
        assert!(Momentum::of(EASY, hits.clone()).perfect());
        hits.extend([EASY.hit / 2.0, EASY.hit]);
        let m = Momentum::of(EASY, hits);
        assert_eq!((m.count, m.peak), (fire - EASY.miss + 1, fire));
        assert_eq!((m.hits, m.misses), (fire + 1, 1));
        assert!(!m.perfect());
        assert!(!Momentum::of(EASY, []).perfect());
    }
}
