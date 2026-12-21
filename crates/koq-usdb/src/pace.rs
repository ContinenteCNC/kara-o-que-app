//! Ser educado com o site: um pedido por vez e no mínimo 1 s entre o começo de um e o do seguinte.

use std::time::{Duration, Instant};

/// Intervalo mínimo entre pedidos. Não dá para baixar por configuração.
pub const MIN_GAP: Duration = Duration::from_secs(1);

/// O relógio, atrás de um trait: os testes andam no tempo sem esperar de verdade.
pub trait Clock: Send {
    fn now(&self) -> Duration;
    fn sleep(&self, d: Duration);
}

pub struct SystemClock(Instant);

impl Default for SystemClock {
    fn default() -> Self {
        Self(Instant::now())
    }
}

impl Clock for SystemClock {
    fn now(&self) -> Duration {
        self.0.elapsed()
    }
    fn sleep(&self, d: Duration) {
        std::thread::sleep(d);
    }
}

pub struct Pace {
    gap: Duration,
    last: Option<Duration>,
}

impl Pace {
    /// `gap` abaixo de [`MIN_GAP`] vira [`MIN_GAP`].
    pub fn new(gap: Duration) -> Self {
        Self {
            gap: gap.max(MIN_GAP),
            last: None,
        }
    }

    pub fn gap(&self) -> Duration {
        self.gap
    }

    /// Espera o que falta para o próximo pedido e marca o instante dele.
    pub fn wait(&mut self, clock: &dyn Clock) {
        if let Some(last) = self.last {
            let due = last + self.gap;
            let now = clock.now();
            if now < due {
                clock.sleep(due - now);
            }
        }
        self.last = Some(clock.now());
    }
}
