//! Contadores de falha por caminho, com a hora de cada uma. Escritos pelas callbacks.

use std::sync::atomic::{AtomicU64, Ordering::Relaxed};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Fault {
    /// A placa ficou sem áudio: a callback da saída chegou tarde (música e retorno falham juntos).
    OutputUnderrun,
    /// A fila de 2 s do microfone encheu e amostras se perderam.
    MicOverrun,
    /// O sistema avisou que o microfone pulou amostras antes de chegar ao programa.
    MicDeviceGap,
    /// Faltou voz no retorno ao vivo; a folga aumenta sozinha.
    MonitorUnderrun,
    /// Sobrou voz demais no retorno; o excesso foi cortado com fade.
    MonitorCut,
}

const KINDS: [Fault; 5] = [
    Fault::OutputUnderrun,
    Fault::MicOverrun,
    Fault::MicDeviceGap,
    Fault::MonitorUnderrun,
    Fault::MonitorCut,
];

/// Quantas falhas de cada tipo guardam a hora (as primeiras; a contagem não tem limite).
const KEPT: usize = 64;

#[derive(Debug)]
struct Counter {
    count: AtomicU64,
    /// Instantes em ns desde a abertura do motor.
    at: [AtomicU64; KEPT],
}

/// Cada tipo é escrito por uma só thread; qualquer uma pode ler.
#[derive(Debug)]
pub struct Faults([Counter; 5]);

impl Default for Faults {
    fn default() -> Self {
        Self(std::array::from_fn(|_| Counter {
            count: AtomicU64::new(0),
            at: std::array::from_fn(|_| AtomicU64::new(0)),
        }))
    }
}

impl Faults {
    pub fn add(&self, kind: Fault, now_ns: u64) {
        let c = &self.0[kind as usize];
        let n = c.count.load(Relaxed);
        if let Some(slot) = c.at.get(n as usize) {
            slot.store(now_ns, Relaxed);
        }
        c.count.store(n + 1, Relaxed);
    }

    pub fn count(&self, kind: Fault) -> u64 {
        self.0[kind as usize].count.load(Relaxed)
    }

    /// Hora (ns desde a abertura) das primeiras falhas deste tipo.
    pub fn times(&self, kind: Fault) -> Vec<u64> {
        let c = &self.0[kind as usize];
        let n = (c.count.load(Relaxed) as usize).min(KEPT);
        c.at[..n].iter().map(|a| a.load(Relaxed)).collect()
    }

    pub fn all(&self) -> impl Iterator<Item = (Fault, u64)> + '_ {
        KINDS.into_iter().map(|k| (k, self.count(k)))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn counts_past_the_kept_times() {
        let f = Faults::default();
        for i in 0..100 {
            f.add(Fault::MicOverrun, i);
        }
        assert_eq!(f.count(Fault::MicOverrun), 100);
        assert_eq!(f.times(Fault::MicOverrun).len(), KEPT);
        assert_eq!(f.times(Fault::MicOverrun)[3], 3);
        assert_eq!(f.count(Fault::OutputUnderrun), 0);
    }
}
