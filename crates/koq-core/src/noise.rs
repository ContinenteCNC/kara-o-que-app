//! Ruído gaussiano igual ao do `numpy.random.default_rng(7).standard_normal()`.
//!
//! As salas do reverb são feitas deste ruído: com a mesma sequência, a voz soa igual à do Python.
//! Gerador PCG64 (saída XSL-RR) e método do zigurate de Marsaglia e Tsang com 256 camadas.

const MULTIPLIER: u128 = 0x2360_ED05_1FC6_5DA4_4385_DF64_9FCC_F645;
/// Estado do PCG64 para a semente 7.
const STATE: u128 = 0x9d0a_ecc4_e7b1_8891_9ae2_415a_6b29_2038;
const INCREMENT: u128 = 0xc475_1896_ce8a_cebf_6688_7f5a_c070_d959;
/// Começo da cauda e área de cada camada.
const TAIL: f64 = 3.654_152_885_361_009;
const AREA: f64 = 0.004_928_673_233_974_657;
const BITS_52: f64 = (1u64 << 52) as f64;

pub struct Noise {
    state: u128,
    /// Limite de aceitação direta, largura (por unidade de 2^-52) e densidade de cada camada.
    accept: [u64; 256],
    width: [f64; 256],
    density: [f64; 256],
}

impl Default for Noise {
    fn default() -> Self {
        Self::new()
    }
}

impl Noise {
    pub fn new() -> Self {
        let bell = |x: f64| (-0.5 * x * x).exp();
        let (mut accept, mut width, mut density) = ([0; 256], [0.0; 256], [1.0; 256]);
        accept[0] = (TAIL * bell(TAIL) / AREA * BITS_52) as u64;
        width[0] = AREA / bell(TAIL) / BITS_52;
        width[255] = TAIL / BITS_52;
        density[255] = bell(TAIL);
        let mut outer = TAIL;
        for i in (1..255).rev() {
            let x = (-2.0 * (AREA / outer + bell(outer)).ln()).sqrt();
            accept[i + 1] = (x / outer * BITS_52) as u64;
            width[i] = x / BITS_52;
            density[i] = bell(x);
            outer = x;
        }
        Self {
            state: STATE,
            accept,
            width,
            density,
        }
    }

    fn next(&mut self) -> u64 {
        self.state = self.state.wrapping_mul(MULTIPLIER).wrapping_add(INCREMENT);
        let mixed = (self.state >> 64) as u64 ^ self.state as u64;
        mixed.rotate_right((self.state >> 122) as u32)
    }

    /// Uniforme em [0, 1).
    fn uniform(&mut self) -> f64 {
        (self.next() >> 11) as f64 / (1u64 << 53) as f64
    }

    /// Média 0, desvio 1.
    pub fn normal(&mut self) -> f64 {
        loop {
            let r = self.next();
            let layer = (r & 0xFF) as usize;
            let r = r >> 8;
            let size = (r >> 1) & ((1 << 52) - 1);
            let x = size as f64 * self.width[layer];
            let x = if r & 1 == 1 { -x } else { x };
            if size < self.accept[layer] {
                return x;
            }
            if layer == 0 {
                loop {
                    let far = -(-self.uniform()).ln_1p() / TAIL;
                    let height = -(-self.uniform()).ln_1p();
                    if 2.0 * height > far * far {
                        let x = TAIL + far;
                        return if (size >> 8) & 1 == 1 { -x } else { x };
                    }
                }
            }
            let (low, high) = (self.density[layer], self.density[layer - 1]);
            if (high - low) * self.uniform() + low < (-0.5 * x * x).exp() {
                return x;
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Valores tirados do numpy 2.5.5; 400 mil amostras passam por todos os casos raros.
    #[test]
    fn same_sequence_as_numpy() {
        let mut n = Noise::new();
        let x: Vec<f64> = (0..400_000).map(|_| n.normal()).collect();
        for (got, want) in x.iter().zip([
            0.00123015,
            0.29874554,
            -0.27413786,
            -0.89059184,
            -0.45467079,
        ]) {
            assert!((got - want).abs() < 1e-8, "{got} {want}");
        }
        assert!((x[399_999] - -0.487_973_091_908_739_6).abs() < 1e-12);
        assert!((x.iter().sum::<f64>() - 214.742_276_959_170_74).abs() < 1e-8);
        let peak = x.iter().fold(0.0f64, |m, v| m.max(v.abs()));
        assert!((peak - 4.586_801_064_244_291).abs() < 1e-12);
    }
}
