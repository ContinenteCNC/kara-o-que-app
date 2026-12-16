//! Relógio de um dispositivo: que amostra corresponde a que instante.
//!
//! Microfone e saída têm cristais diferentes. Cada callback informa "a amostra N é do instante T";
//! uma reta ajustada com esquecimento (as medidas velhas pesam cada vez menos) filtra o tremor
//! dessas medidas, como uma média móvel filtra o ruído de um sensor.

/// Memória da reta, em segundos.
const MEMORY_S: f64 = 10.0;
/// Uma medida mais longe que isto da reta é um salto do dispositivo: o ajuste recomeça.
const JUMP_S: f64 = 0.02;

#[derive(Clone, Debug)]
pub struct DeviceClock {
    nominal: f64,
    last_frame: f64,
    last_s: f64,
    // Somas ponderadas em torno da última medida: x = amostras, y = erro contra o ritmo nominal (s).
    w: f64,
    sx: f64,
    sy: f64,
    sxx: f64,
    sxy: f64,
    started: bool,
}

impl DeviceClock {
    pub fn new(rate: u32) -> Self {
        Self {
            nominal: f64::from(rate),
            last_frame: 0.0,
            last_s: 0.0,
            w: 0.0,
            sx: 0.0,
            sy: 0.0,
            sxx: 0.0,
            sxy: 0.0,
            started: false,
        }
    }

    pub fn ready(&self) -> bool {
        self.started
    }

    pub fn update(&mut self, frame: u64, at_ns: u64) {
        let (f, s) = (frame as f64, at_ns as f64 * 1e-9);
        if self.started && (self.time_of(f) - s).abs() > JUMP_S {
            *self = Self::new(self.nominal as u32);
        }
        if self.started {
            // Leva a origem para a medida nova e esquece um pouco das antigas.
            let dx = f - self.last_frame;
            let dy = (s - self.last_s) - dx / self.nominal;
            let keep = (-dx / self.nominal / MEMORY_S).exp();
            self.sxy = keep * (self.sxy - dx * self.sy - dy * self.sx + self.w * dx * dy);
            self.sxx = keep * (self.sxx - 2.0 * dx * self.sx + self.w * dx * dx);
            self.sx = keep * (self.sx - self.w * dx);
            self.sy = keep * (self.sy - self.w * dy);
            self.w *= keep;
        }
        self.last_frame = f;
        self.last_s = s;
        self.w += 1.0;
        self.started = true;
    }

    /// (erro da reta na última medida, inclinação do erro em s por amostra).
    fn line(&self) -> (f64, f64) {
        let w = self.w.max(1.0);
        let spread = self.sxx - self.sx * self.sx / w;
        // Com menos de ~1 s de medidas o tremor viraria inclinação: usa o ritmo nominal.
        let slope = if (spread / w).max(0.0).sqrt() > 0.3 * self.nominal {
            (self.sxy - self.sx * self.sy / w) / spread
        } else {
            0.0
        };
        ((self.sy - slope * self.sx) / w, slope)
    }

    /// Instante (s) da amostra `frame`.
    pub fn time_of(&self, frame: f64) -> f64 {
        let (a, b) = self.line();
        self.last_s + a + (frame - self.last_frame) * (1.0 / self.nominal + b)
    }

    /// Amostra (fracionária) do instante `s`.
    pub fn frame_at(&self, s: f64) -> f64 {
        let (a, b) = self.line();
        self.last_frame + (s - self.last_s - a) / (1.0 / self.nominal + b)
    }

    /// Quanto o dispositivo anda mais rápido que o nominal, em partes por milhão.
    pub fn ppm(&self) -> f64 {
        -self.line().1 * self.nominal * 1e6
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn filters_jitter_and_finds_the_rate() {
        let mut c = DeviceClock::new(48_000);
        let rate = 48_000.0 * 1.001;
        let mut rng = crate::sim::Rng::new(7);
        for k in 0..6000u64 {
            let s = 5.0 + (k * 480) as f64 / rate + rng.range(-0.0005, 0.0005);
            c.update(k * 480, (s * 1e9) as u64);
        }
        assert!((c.ppm() - 1000.0).abs() < 10.0, "{}", c.ppm());
        let f = 6000.0 * 480.0;
        assert!((c.time_of(f) - (5.0 + f / rate)).abs() < 1e-4);
        assert!((c.frame_at(c.time_of(f)) - f).abs() < 1e-3);
    }

    #[test]
    fn restarts_after_a_jump() {
        let mut c = DeviceClock::new(48_000);
        for k in 0..500u64 {
            c.update(k * 480, k * 10_000_000);
        }
        c.update(500 * 480, 500 * 10_000_000 + 300_000_000);
        assert!((c.time_of(500.0 * 480.0) - 5.3).abs() < 1e-6);
    }
}
