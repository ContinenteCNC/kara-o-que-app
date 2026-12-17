//! Convolução em blocos com uma resposta longa (overlap-save particionado): guarda os espectros dos
//! últimos blocos e soma os produtos com as fatias da resposta. Processar um bloco não aloca.

use realfft::num_complex::Complex32;
use realfft::{ComplexToReal, RealFftPlanner, RealToComplex};
use std::sync::Arc;

/// Resposta ao impulso já fatiada e na frequência. Preparar fora da thread de áudio.
pub struct Response {
    /// Por canal, as fatias em sequência.
    channels: Vec<Vec<Complex32>>,
    parts: usize,
}

pub struct BlockConv {
    n: usize,
    parts: usize,
    forward: Arc<dyn RealToComplex<f32>>,
    inverse: Arc<dyn ComplexToReal<f32>>,
    /// Espectros dos últimos `parts` blocos, em anel; `newest` é o mais novo.
    spectra: Vec<Complex32>,
    newest: usize,
    previous: Vec<f32>,
    response: Response,
    /// Resposta anterior, durante o bloco de passagem e até a próxima troca.
    old: Option<Response>,
    fading: bool,
    time: Vec<f32>,
    sum: Vec<Complex32>,
    scratch: Vec<Complex32>,
}

impl BlockConv {
    /// Blocos de `n` amostras; `max_len` = tamanho da maior resposta que vai ser usada.
    pub fn new(n: usize, max_len: usize, first: &[&[f32]]) -> Self {
        let mut planner = RealFftPlanner::new();
        let forward = planner.plan_fft_forward(2 * n);
        let inverse = planner.plan_fft_inverse(2 * n);
        let parts = max_len.div_ceil(n).max(1);
        let scratch = forward.get_scratch_len().max(inverse.get_scratch_len());
        let response = response(&*forward, first);
        assert!(response.parts <= parts, "resposta maior que a prevista");
        Self {
            n,
            parts,
            spectra: vec![Complex32::default(); parts * (n + 1)],
            newest: 0,
            previous: vec![0.0; n],
            response,
            old: None,
            fading: false,
            time: vec![0.0; 2 * n],
            sum: vec![Complex32::default(); n + 1],
            scratch: vec![Complex32::default(); scratch],
            forward,
            inverse,
        }
    }

    /// Prepara uma resposta para blocos de `n` amostras (a parte lenta).
    pub fn prepare(n: usize, channels: &[&[f32]]) -> Response {
        response(&*RealFftPlanner::new().plan_fft_forward(2 * n), channels)
    }

    /// Troca a resposta; o próximo bloco passa da antiga para a nova sem estalo. Devolve a resposta
    /// aposentada na troca anterior, para ser liberada fora da thread de áudio.
    pub fn set(&mut self, new: Response) -> Option<Response> {
        assert!(new.parts <= self.parts, "resposta maior que a prevista");
        self.fading = true;
        let current = std::mem::replace(&mut self.response, new);
        self.old.replace(current)
    }

    /// Guarda um bloco na história. Depois, [`Self::output`] calcula a saída dele.
    pub fn push(&mut self, block: &[f32]) {
        self.newest = (self.newest + self.parts - 1) % self.parts;
        self.time[..self.n].copy_from_slice(&self.previous);
        self.time[self.n..].copy_from_slice(block);
        self.previous.copy_from_slice(block);
        let at = self.newest * (self.n + 1);
        let scratch = self.forward.get_scratch_len();
        self.forward
            .process_with_scratch(
                &mut self.time,
                &mut self.spectra[at..at + self.n + 1],
                &mut self.scratch[..scratch],
            )
            .expect("tamanhos fixos");
    }

    /// Saída do canal `channel` para o último bloco.
    pub fn output(&mut self, channel: usize, out: &mut [f32]) {
        self.render(channel, false);
        out.copy_from_slice(&self.time[self.n..]);
        if self.fading {
            self.render(channel, true);
            for (i, (o, old)) in out.iter_mut().zip(&self.time[self.n..]).enumerate() {
                let g = i as f32 / self.n as f32;
                *o = *o * g + old * (1.0 - g);
            }
        }
        if channel + 1 == self.response.channels.len() {
            self.fading = false;
        }
    }

    fn render(&mut self, channel: usize, old: bool) {
        let response = match &self.old {
            Some(r) if old => r,
            _ => &self.response,
        };
        let bins = self.n + 1;
        self.sum.fill(Complex32::default());
        let slices = response.channels[channel].chunks_exact(bins);
        for (p, h) in slices.enumerate() {
            let at = (self.newest + p) % self.parts * bins;
            let x = &self.spectra[at..at + bins];
            for ((s, h), x) in self.sum.iter_mut().zip(h).zip(x) {
                *s += h * x;
            }
        }
        // Num sinal real, o primeiro e o último são reais.
        self.sum[0].im = 0.0;
        self.sum[self.n].im = 0.0;
        let scratch = self.inverse.get_scratch_len();
        self.inverse
            .process_with_scratch(&mut self.sum, &mut self.time, &mut self.scratch[..scratch])
            .expect("tamanhos fixos");
        let scale = 1.0 / (2 * self.n) as f32;
        for v in &mut self.time {
            *v *= scale;
        }
    }

    pub fn reset(&mut self) {
        self.spectra.fill(Complex32::default());
        self.previous.fill(0.0);
    }

    /// Blocos de história que influenciam a saída.
    pub fn parts(&self) -> usize {
        self.parts
    }
}

fn response(fft: &dyn RealToComplex<f32>, channels: &[&[f32]]) -> Response {
    let n = fft.len() / 2;
    let parts = channels[0].len().div_ceil(n);
    let mut time = vec![0.0; 2 * n];
    let channels = channels
        .iter()
        .map(|ir| {
            assert_eq!(ir.len(), channels[0].len());
            let mut all = vec![Complex32::default(); parts * (n + 1)];
            for (slice, out) in ir.chunks(n).zip(all.chunks_exact_mut(n + 1)) {
                time.fill(0.0);
                time[..slice.len()].copy_from_slice(slice);
                fft.process(&mut time, out).expect("tamanhos fixos");
            }
            all
        })
        .collect();
    Response { channels, parts }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn equals_the_direct_sum_and_fades_between_responses() {
        let mut rng = crate::noise::Noise::new();
        let mut random = |n: usize| -> Vec<f32> { (0..n).map(|_| rng.normal() as f32).collect() };
        let (x, a, b) = (random(1280), random(300), random(200));
        let direct = |h: &[f32], i: usize| -> f32 {
            let reach = h.len().min(i + 1);
            (0..reach).map(|k| h[k] * x[i - k]).sum()
        };
        let mut c = BlockConv::new(128, 300, &[&a]);
        let mut out = [0.0; 128];
        for (k, block) in x.as_chunks::<128>().0.iter().enumerate() {
            if k == 5 {
                assert!(c.set(BlockConv::prepare(128, &[&b])).is_none());
            }
            c.push(block);
            c.output(0, &mut out);
            for (i, got) in out.iter().enumerate() {
                let (at, g) = (k * 128 + i, i as f32 / 128.0);
                let want = match k {
                    0..5 => direct(&a, at),
                    5 => direct(&a, at) * (1.0 - g) + direct(&b, at) * g,
                    _ => direct(&b, at),
                };
                assert!((got - want).abs() < 1e-3, "bloco {k}, {i}: {got} {want}");
            }
        }
        assert!(c.set(BlockConv::prepare(128, &[&a])).is_some());
    }
}
