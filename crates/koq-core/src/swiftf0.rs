//! Altura da voz pelo SwiftF0 0.3.0 (MIT, Lars Nieradzik), em fluxo: a rede refeita aqui, sem ONNX Runtime.
//!
//! A rede vê a voz a 16 kHz em quadros de 16 ms: três espectros (janelas de 1024, 2048 e 512) em 128
//! faixas, convoluções na frequência e, em poucas camadas, no tempo. Cada quadro olha 7 para cada lado;
//! aqui só [`AHEAD`] para a frente, e o resto é silêncio, para a curva não atrasar. As contas são as do
//! `model.onnx`: os pesos vêm dele por `scripts/swiftf0_weights.py`.

use realfft::num_complex::Complex;
use realfft::{RealFftPlanner, RealToComplex};
use std::collections::VecDeque;
use std::f64::consts::{PI, TAU};
use std::sync::Arc;

/// Taxa e passo da rede.
const RATE: u32 = 16_000;
const HOP: usize = 256;
/// Segundos entre duas leituras.
pub const HOP_S: f64 = HOP as f64 / RATE as f64;
/// Quadros esperados depois do que é lido: mais acertam um pouco mais e atrasam 16 ms cada.
pub const AHEAD: usize = 2;
/// Uma leitura é do quadro cujo centro ficou tantas leituras para trás.
pub const BEHIND: usize = AHEAD + 1;
/// Atraso do filtro que leva a voz a 16 kHz (s): o centro do quadro é este tanto antes.
pub const DELAY_S: f64 = 0.001;
/// Confiança a partir da qual há voz com altura.
pub const CONFIDENCE: f64 = 0.7;

/// Amostras do microfone que uma leitura olha em volta do seu quadro (a maior janela).
pub fn window(rate: u32) -> usize {
    (WINDOWS[1] as f64 * f64::from(rate) / f64::from(RATE)).round() as usize
}

/// Nada acima disto é usado pela rede sem perda (Hz).
const CUT: f64 = 7_400.0;
/// Faixas de frequência, e as folgas de cada lado para a maior convolução não sair da linha.
const BINS: usize = 128;
const PAD: usize = 56;
const ROW: usize = BINS + 2 * PAD;
/// Faixas de altura na saída: de 46,875 Hz, com este passo em ln(Hz).
const PITCHES: usize = 95;
const FIRST_HZ: f64 = 46.875;
const STEP: f64 = 0.040_417_3;
pub const MIN_HZ: f64 = 65.0;
pub const MAX_HZ: f64 = 1_200.0;
/// Quadros que a rede olha para trás, e quantos entram na conta.
const BEFORE: usize = 7;
const FRAMES: usize = BEFORE + 1 + AHEAD;
/// Quadros lidos de cada vez numa gravação inteira.
const BLOCK: usize = 64;
const CHANNELS: usize = 12;
const WINDOWS: [usize; 3] = [1024, 2048, 512];
/// Amostras a 16 kHz guardadas: do começo da maior janela do quadro mais antigo ainda incompleto até agora.
const KEPT: usize = 2048;

/// Ganho automático: a rede erra mais com voz baixa. O volume da voz sobe na hora e cai pela metade em
/// [`FALL_S`]; o ganho leva esse volume a [`TARGET`], sem abaixar e sem passar de [`MAX_GAIN`].
const TARGET: f32 = 0.25;
const MAX_GAIN: f32 = 16.0;
const FALL_S: f64 = 20.0;

static WEIGHTS: &[u8] = include_bytes!("../swiftf0/weights.bin");

/// O que a rede achou num quadro.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Reading {
    pub hz: f64,
    /// De 0 a 1.
    pub confidence: f64,
}

struct Weights(std::slice::Iter<'static, [u8; 4]>);

impl Weights {
    fn one(&mut self) -> f32 {
        f32::from_le_bytes(*self.0.next().expect("pesos do SwiftF0 incompletos"))
    }

    fn take(&mut self, n: usize) -> Vec<f32> {
        (0..n).map(|_| self.one()).collect()
    }
}

/// Canais × quadros × faixas, com folga em zero nas pontas de cada linha.
struct Maps {
    values: Vec<f32>,
    frames: usize,
}

impl Maps {
    fn new(channels: usize, frames: usize) -> Self {
        Self {
            values: vec![0.0; channels * frames * ROW],
            frames,
        }
    }

    fn row(&self, channel: usize, frame: usize) -> &[f32] {
        &self.values[(channel * self.frames + frame) * ROW..][..ROW]
    }

    fn bins(&mut self, channel: usize, frame: usize) -> &mut [f32] {
        &mut self.values[(channel * self.frames + frame) * ROW + PAD..][..BINS]
    }
}

/// Convolução em faixas × quadros. No tempo, 1 ou 3 quadros; fora dos quadros que existem há zeros.
struct Conv {
    weights: Vec<f32>,
    bias: Vec<f32>,
    inputs: usize,
    taps: usize,
    times: usize,
    dilation: usize,
}

impl Conv {
    fn new(w: &mut Weights, inputs: usize, outputs: usize, shape: (usize, usize, usize)) -> Self {
        let (taps, times, dilation) = shape;
        Self {
            weights: w.take(outputs * inputs * taps * times),
            bias: w.take(outputs),
            inputs,
            taps,
            times,
            dilation,
        }
    }

    /// Só os quadros de `from` em diante, com o que `skip` soma antes do corte dos negativos.
    fn run(&self, input: &Maps, skip: Option<&Maps>, out: &mut Maps, from: usize) {
        match self.taps {
            3 => self.each::<3>(input, skip, out, from),
            5 => self.each::<5>(input, skip, out, from),
            _ => self.each::<7>(input, skip, out, from),
        }
    }

    fn each<const N: usize>(&self, input: &Maps, skip: Option<&Maps>, out: &mut Maps, from: usize) {
        let first = PAD - self.dilation * (N / 2);
        for (channel, bias) in self.bias.iter().enumerate() {
            for frame in from..input.frames {
                let mut sum = [*bias; BINS];
                for i in 0..self.inputs {
                    let at = (channel * self.inputs + i) * N * self.times;
                    let weights = &self.weights[at..][..N * self.times];
                    for time in 0..self.times {
                        let Some(from) = (frame + time).checked_sub(self.times / 2) else {
                            continue;
                        };
                        if from >= input.frames {
                            continue;
                        }
                        let row = input.row(i, from);
                        let w: [f32; N] = std::array::from_fn(|k| weights[k * self.times + time]);
                        let x: [&[f32; BINS]; N] = std::array::from_fn(|k| {
                            row[first + k * self.dilation..]
                                .first_chunk()
                                .expect("a folga cobre a maior convolução")
                        });
                        for b in 0..BINS {
                            let mut s = 0.0;
                            for k in 0..N {
                                s += w[k] * x[k][b];
                            }
                            sum[b] += s;
                        }
                    }
                }
                if let Some(skip) = skip {
                    let row = &skip.row(channel, frame)[PAD..PAD + BINS];
                    sum.iter_mut().zip(row).for_each(|(s, x)| *s += x);
                }
                let sum = sum.map(|v| v.max(0.0));
                out.bins(channel, frame).copy_from_slice(&sum);
            }
        }
    }
}

/// Um dos três espectros, em 128 faixas.
struct Spectrum {
    window: Vec<f32>,
    fft: Arc<dyn RealToComplex<f32>>,
    input: Vec<f32>,
    output: Vec<Complex<f32>>,
    scratch: Vec<Complex<f32>>,
    /// Primeira raia e os pesos de cada faixa.
    filters: Vec<(usize, Vec<f32>)>,
}

impl Spectrum {
    fn new(w: &mut Weights, size: usize) -> Self {
        let fft = RealFftPlanner::new().plan_fft_forward(size);
        let hann = |k| (0.5 - 0.5 * (TAU * k as f64 / size as f64).cos()) as f32;
        Self {
            window: (0..size).map(hann).collect(),
            input: fft.make_input_vec(),
            output: fft.make_output_vec(),
            scratch: fft.make_scratch_vec(),
            fft,
            filters: (0..BINS)
                .map(|_| {
                    let first = w.one() as usize;
                    let len = w.one() as usize;
                    (first, w.take(len))
                })
                .collect(),
        }
    }

    /// Quadro centrado `back` amostras antes do fim de `audio`; depois do fim há silêncio.
    fn run(&mut self, audio: &[f32], back: usize, out: &mut [f32; BINS]) {
        let half = self.window.len() / 2;
        let from = audio.len() - back - half;
        let there = self.window.len().min(audio.len() - from);
        self.input.fill(0.0);
        for (k, s) in audio[from..from + there].iter().enumerate() {
            self.input[k] = s * self.window[k];
        }
        self.fft
            .process_with_scratch(&mut self.input, &mut self.output, &mut self.scratch)
            .expect("tamanhos fixos");
        for (o, (first, weights)) in out.iter_mut().zip(&self.filters) {
            let bins = self.output[*first..].iter().zip(weights);
            *o = bins.map(|(c, w)| c.norm_sqr().sqrt() * w).sum();
        }
    }
}

/// Leva a voz a 16 kHz, de qualquer taxa, com [`DELAY_S`] de atraso.
struct Resampler {
    /// Um filtro para cada posição possível entre duas amostras.
    phases: Vec<Vec<f32>>,
    recent: VecDeque<f32>,
    /// Entrada e saída por volta: `up` amostras saem a cada `down` que entram.
    up: u32,
    down: u32,
    /// Quanto falta para a próxima saída, em 1/`up` de amostra de entrada.
    left: u32,
}

impl Resampler {
    fn new(rate: u32) -> Self {
        let (mut a, mut b) = (rate, RATE);
        while b > 0 {
            (a, b) = (b, a % b);
        }
        let (up, down) = (RATE / a, rate / a);
        let half = f64::from(rate) * DELAY_S;
        let cut = CUT.min(f64::from(rate) * 0.45) / f64::from(rate);
        // A posição 0 é a da amostra que acabou de chegar.
        let taps = (2.0 * half).ceil() as usize + 2;
        let phases = (0..up).map(|late| {
            let centre = half + f64::from(late) / f64::from(up);
            let filter = (0..taps).rev().map(|age| {
                let x = age as f64 - centre;
                if x.abs() >= half {
                    return 0.0;
                }
                let sinc = if x == 0.0 {
                    2.0 * cut
                } else {
                    (TAU * cut * x).sin() / (PI * x)
                };
                let a = PI * x / half;
                sinc * (0.42 + 0.5 * a.cos() + 0.08 * (2.0 * a).cos())
            });
            let filter: Vec<f64> = filter.collect();
            let gain: f64 = filter.iter().sum();
            filter.iter().map(|v| (v / gain) as f32).collect()
        });
        Self {
            phases: phases.collect(),
            recent: vec![0.0; taps].into(),
            up,
            down,
            left: down,
        }
    }

    /// Chama `out` a cada amostra a 16 kHz que `s` completa.
    fn push(&mut self, s: f32, mut out: impl FnMut(f32)) {
        self.recent.pop_front();
        self.recent.push_back(s);
        while self.left <= self.up {
            // A saída cai `up - left` partes antes desta amostra.
            let filter = &self.phases[(self.up - self.left) as usize];
            out(self.recent.iter().zip(filter).map(|(a, b)| a * b).sum());
            self.left += self.down;
        }
        self.left -= self.up;
    }

    fn reset(&mut self) {
        self.recent.iter_mut().for_each(|s| *s = 0.0);
    }
}

/// Faixas dos três espectros de um quadro, sem ganho nem logaritmo.
type Levels = [[f32; BINS]; 3];

/// O detector, com tudo já reservado: [`SwiftF0::push`] não aloca.
pub struct SwiftF0 {
    resampler: Resampler,
    /// Voz a 16 kHz, a mais nova no fim, e quantas amostras o próximo quadro já tem.
    audio: Vec<f32>,
    filled: usize,
    spectra: [Spectrum; 3],
    levels: VecDeque<Levels>,
    volume: f32,
    network: Network,
}

/// As camadas da rede e o lugar das contas, para um número fixo de quadros por vez.
struct Network {
    first: [Conv; 3],
    pairs: Vec<[Conv; 2]>,
    narrow: Conv,
    voiced: Conv,
    pitch: (Vec<f32>, f32),
    /// Voz ou não: 5 → 16 → 1, com 3 quadros na primeira.
    gate: [(Vec<f32>, Vec<f32>); 2],
    logs: Maps,
    a: Maps,
    b: Maps,
    c: Maps,
}

impl SwiftF0 {
    pub fn new(rate: u32) -> Self {
        let (network, spectra) = load(FRAMES);
        Self {
            resampler: Resampler::new(rate),
            audio: vec![0.0; KEPT],
            filled: 0,
            spectra,
            levels: vec![[[0.0; BINS]; 3]; FRAMES].into(),
            volume: 0.0,
            network,
        }
    }

    /// A cada [`HOP_S`] devolve a leitura do quadro centrado [`BEHIND`] leituras antes.
    pub fn push(&mut self, s: f32) -> Option<Reading> {
        let (audio, filled) = (&mut self.audio, &mut self.filled);
        let mut ready = false;
        self.resampler.push(s, |s| {
            if *filled == 0 {
                audio.copy_within(HOP.., 0);
            }
            audio[KEPT - HOP + *filled] = s;
            *filled = (*filled + 1) % HOP;
            ready |= *filled == 0;
        });
        ready.then(|| self.read())
    }

    /// Faltou áudio: o que veio antes não emenda com o que vem depois. O volume da voz continua valendo.
    pub fn reset(&mut self) {
        self.resampler.reset();
        self.audio.fill(0.0);
        self.levels.iter_mut().for_each(|l| *l = [[0.0; BINS]; 3]);
    }

    fn read(&mut self) -> Reading {
        let fall = fall();
        self.volume = rms(&self.audio[KEPT - HOP..]).max(self.volume * fall);

        // O quadro mais novo tem o centro `HOP` antes do fim. Os últimos ainda ganham voz a cada passo.
        self.levels.rotate_left(1);
        for back in 1..=WINDOWS[1] / 2 / HOP {
            let frame = &mut self.levels[FRAMES - back];
            for (spectrum, out) in self.spectra.iter_mut().zip(frame) {
                spectrum.run(&self.audio, back * HOP, out);
            }
        }
        for (frame, levels) in self.levels.iter().enumerate() {
            self.network.set(frame, levels, gain(self.volume));
        }
        self.network.layers(BEFORE);
        self.network.read(BEFORE)
    }
}

fn rms(audio: &[f32]) -> f32 {
    (audio.iter().map(|s| s * s).sum::<f32>() / audio.len() as f32).sqrt()
}

/// Quanto do volume da voz sobra de uma leitura para a outra.
fn fall() -> f32 {
    0.5f64.powf(HOP_S / FALL_S) as f32
}

fn gain(volume: f32) -> f32 {
    (TARGET / volume.max(1e-4)).clamp(1.0, MAX_GAIN)
}

/// Leituras de uma gravação inteira, a cada [`HOP_S`] desde o começo: sem a pressa do microfone, a rede vê todos os
/// quadros de que precisa para os dois lados, e a voz baixa conta com o volume do que ainda vem.
pub fn read_all(mono: &[f32], rate: u32) -> Vec<Reading> {
    // Silêncio nas pontas para as janelas do primeiro e do último quadro.
    let half = WINDOWS[1] / 2;
    let late = (f64::from(rate) * DELAY_S).round() as usize;
    let mut audio = vec![0.0; half];
    let mut resampler = Resampler::new(rate);
    let padded = mono.iter().copied().chain(std::iter::repeat_n(0.0, late));
    let mut skip = (f64::from(RATE) * DELAY_S).round() as usize;
    for s in padded {
        resampler.push(s, |s| {
            if skip == 0 {
                audio.push(s);
            }
            skip = skip.saturating_sub(1);
        });
    }
    let count = (audio.len() - half) / HOP + 1;
    audio.resize(half + count * HOP + half, 0.0);

    // O volume sobe na hora e cai devagar, nos dois sentidos do tempo.
    let mut volumes: Vec<f32> = (0..count)
        .map(|k| rms(&audio[half + k * HOP - HOP / 2..][..HOP]))
        .collect();
    let mut volume = 0.0f32;
    for v in &mut volumes {
        volume = v.max(volume * fall());
        *v = volume;
    }
    volume = 0.0;
    for v in volumes.iter_mut().rev() {
        volume = v.max(volume * fall());
        *v = volume;
    }

    read_parts(&audio, &volumes)
}

/// Abaixo deste pico um quadro é silêncio digital, que a rede nunca viu e onde inventa voz.
const SILENCE: f32 = 1e-3;

/// Leituras de uma gravação já a 16 kHz, com os números do pacote `swift-f0` em Python: sem ganho automático.
pub fn read_plain(voice: &[f32]) -> Vec<Reading> {
    let half = WINDOWS[1] / 2;
    let count = (voice.len() / HOP).max(1);
    let mut audio = vec![0.0; half];
    audio.extend(voice);
    audio.resize(audio.len().max(half + count * HOP) + half, 0.0);
    let mut out = read_parts(&audio, &vec![TARGET; count]);
    for (r, hop) in out.iter_mut().zip(audio[half..].chunks(HOP)) {
        if hop.iter().all(|s| s.abs() < SILENCE) {
            r.confidence = 0.0;
        }
    }
    out
}

/// Um quadro para cada volume, dividido entre as threads. O primeiro está centrado em meia janela.
fn read_parts(audio: &[f32], volumes: &[f32]) -> Vec<Reading> {
    let threads = std::thread::available_parallelism().map_or(1, |n| n.get().min(4));
    let share = volumes.len().div_ceil(threads);
    let mut out = vec![Reading::default(); volumes.len()];
    std::thread::scope(|scope| {
        for (k, out) in out.chunks_mut(share).enumerate() {
            scope.spawn(move || read_part(audio, volumes, k * share, out));
        }
    });
    out
}

/// Os quadros de `first` em diante, um para cada lugar de `out`.
fn read_part(audio: &[f32], volumes: &[f32], first: usize, out: &mut [Reading]) {
    let (mut network, mut spectra) = load(BLOCK + 2 * BEFORE);
    let mut levels = [[0.0; BINS]; 3];
    for (b, out) in out.chunks_mut(BLOCK).enumerate() {
        for k in 0..BLOCK + 2 * BEFORE {
            let frame = (first + b * BLOCK + k).checked_sub(BEFORE);
            let volume = frame.and_then(|f| Some((f, *volumes.get(f)?)));
            if let Some((frame, volume)) = volume {
                let end = frame * HOP + WINDOWS[1];
                for (spectrum, out) in spectra.iter_mut().zip(&mut levels) {
                    spectrum.run(&audio[..end], WINDOWS[1] / 2, out);
                }
                network.set(k, &levels, gain(volume));
            } else {
                network.set(k, &[[0.0; BINS]; 3], 1.0);
            }
        }
        network.layers(BEFORE);
        for (k, out) in out.iter_mut().enumerate() {
            *out = network.read(BEFORE + k);
        }
    }
}

/// A rede e os espectros, com os pesos.
fn load(frames: usize) -> (Network, [Spectrum; 3]) {
    let w = &mut Weights(WEIGHTS.as_chunks().0.iter());
    let ch = CHANNELS;
    let first = [
        Conv::new(w, 3, ch, (3, 3, 1)),
        Conv::new(w, ch, ch, (7, 3, 1)),
        Conv::new(w, ch, ch, (7, 3, 1)),
    ];
    let shapes = [(7, 1, 17), (5, 1, 27), (3, 1, 40), (3, 1, 48), (7, 3, 2)];
    let pairs = shapes.map(|s| [Conv::new(w, ch, ch, s), Conv::new(w, ch, ch, s)]);
    let narrow = Conv::new(w, ch, 4, (3, 3, 1));
    let voiced = Conv::new(w, 4, 4, (5, 1, 1));
    let pitch = (w.take(4), w.one());
    let gate = [(w.take(16 * 5 * 3), w.take(16)), (w.take(16), w.take(1))];
    let spectra = WINDOWS.map(|size| Spectrum::new(w, size));
    let network = Network {
        first,
        pairs: pairs.into(),
        narrow,
        voiced,
        pitch,
        gate,
        logs: Maps::new(3, frames),
        a: Maps::new(ch, frames),
        b: Maps::new(ch, frames),
        c: Maps::new(ch, frames),
    };
    (network, spectra)
}

impl Network {
    fn set(&mut self, frame: usize, levels: &Levels, gain: f32) {
        for (k, level) in levels.iter().enumerate() {
            let out = self.logs.bins(k, frame);
            for (o, v) in out.iter_mut().zip(level) {
                *o = (v * gain + 1e-8).ln();
            }
        }
    }

    /// Todas as camadas, para ler do quadro `first` em diante.
    fn layers(&mut self, first: usize) {
        // Cada camada com 3 quadros gasta um da ponta de trás.
        let at = |spent: usize| first + spent - BEFORE;
        let (a, b, c) = (&mut self.a, &mut self.b, &mut self.c);
        self.first[0].run(&self.logs, None, a, at(1));
        self.first[1].run(a, None, b, at(2));
        self.first[2].run(b, Some(a), c, at(3));
        std::mem::swap(a, c);
        for (k, pair) in self.pairs.iter().enumerate() {
            let last = usize::from(k + 1 == self.pairs.len());
            pair[0].run(a, None, b, at(3 + last));
            pair[1].run(b, Some(a), c, at(3 + 2 * last));
            std::mem::swap(a, c);
        }
        // Na frequência a rede corta aqui as faixas de cima: `narrow` só vale até PITCHES, e o que
        // passa de PITCHES + 1 não entra nela.
        let from = first - 1;
        self.narrow.run(a, None, b, from);
        for channel in 0..4 {
            for frame in from..b.frames {
                b.bins(channel, frame)[PITCHES..].fill(0.0);
            }
        }
    }

    /// A leitura de um quadro, depois de [`Network::layers`].
    fn read(&self, frame: usize) -> Reading {
        let b = &self.b;
        let (weights, bias) = (&self.pitch.0, self.pitch.1);
        let mut pitches = [bias; PITCHES];
        for (channel, w) in weights.iter().enumerate() {
            let row = &b.row(channel, frame)[PAD..];
            pitches.iter_mut().zip(row).for_each(|(p, x)| *p += w * x);
        }
        // Voz: o máximo de cada canal e o volume médio, em três quadros.
        let mut seen = [[0.0f32; 3]; 5];
        for (time, frame) in (frame - 1..frame + 2).enumerate() {
            for (channel, seen) in seen.iter_mut().take(4).enumerate() {
                seen[time] = self.voiced.peak(b, channel, frame);
            }
            let sum: f32 = (0..3)
                .map(|k| self.logs.row(k, frame)[PAD..PAD + BINS].iter().sum::<f32>())
                .sum();
            seen[4][time] = sum / (3 * BINS) as f32;
        }
        let [(w1, b1), (w2, b2)] = &self.gate;
        let mut logit = b2[0];
        for ((w, bias), out) in w1.as_chunks::<15>().0.iter().zip(b1).zip(w2) {
            let seen = seen.as_flattened().iter();
            let v: f32 = w.iter().zip(seen).map(|(w, x)| w * x).sum();
            logit += (v + bias).max(0.0) * out;
        }
        reading(&pitches, logit)
    }
}

impl Conv {
    /// Maior valor de um canal da saída num quadro, só nas faixas de altura.
    fn peak(&self, input: &Maps, channel: usize, frame: usize) -> f32 {
        let size = self.inputs * self.taps;
        let weights = &self.weights[channel * size..][..size];
        let at = |bin: usize| {
            let rows = weights.chunks_exact(self.taps).enumerate();
            rows.map(|(i, w)| {
                let row = &input.row(i, frame)[PAD + bin - self.taps / 2..];
                w.iter().zip(row).map(|(w, x)| w * x).sum::<f32>()
            })
            .sum::<f32>()
        };
        let top = (0..PITCHES).map(at).fold(f32::NEG_INFINITY, f32::max);
        top + self.bias[channel]
    }
}

fn reading(pitches: &[f32; PITCHES], logit: f32) -> Reading {
    let hz = |bin: usize| FIRST_HZ * (STEP * bin as f64).exp();
    let inside = |bin: &usize| (MIN_HZ..=MAX_HZ).contains(&hz(*bin));
    let top = |bins: &mut dyn Iterator<Item = usize>| {
        bins.reduce(|a, b| if pitches[b] > pitches[a] { b } else { a })
            .expect("há faixas")
    };
    let best = top(&mut (0..PITCHES).filter(inside));
    // Entre a melhor faixa e as vizinhas, pela força de cada uma.
    let near = (best.saturating_sub(1)..=best + 1).filter(inside);
    let (mut sum, mut total) = (0.0, 0.0);
    for bin in near {
        let w = f64::from(pitches[bin] - pitches[best]).exp();
        sum += w * bin as f64;
        total += w;
    }
    let confidence = if inside(&top(&mut (0..PITCHES))) {
        1.0 / (1.0 + f64::from(-logit).exp())
    } else {
        0.0
    };
    Reading {
        hz: FIRST_HZ * (STEP * sum / total).exp(),
        confidence,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::pitch::semitones;

    /// Vogal simples: harmônicos que caem 6 dB por oitava.
    fn sing(d: &mut SwiftF0, rate: u32, hz: f64, volume: f64, seconds: f64) -> Vec<Reading> {
        let voice = |i: usize| {
            let p = TAU * hz * i as f64 / f64::from(rate);
            let wave = (1..=10).map(|h| (p * f64::from(h)).sin() / f64::from(h));
            (volume * wave.sum::<f64>()) as f32
        };
        let n = (seconds * f64::from(rate)) as usize;
        (0..n).filter_map(|i| d.push(voice(i))).collect()
    }

    #[test]
    fn finds_the_pitch_at_any_rate_and_volume() {
        for rate in [44_100, 48_000, 96_000] {
            for (hz, volume) in [(98.0, 0.2), (220.0, 0.01), (440.0, 0.2), (880.0, 0.1)] {
                let all = sing(&mut SwiftF0::new(rate), rate, hz, volume, 0.5);
                assert!((30..=32).contains(&all.len()), "{}", all.len());
                for r in &all[12..] {
                    let error = semitones(r.hz) - semitones(hz);
                    assert!(
                        error.abs() < 0.2 && r.confidence > CONFIDENCE,
                        "{hz}: {r:?}"
                    );
                }
            }
        }
    }

    #[test]
    fn noise_and_silence_have_no_pitch() {
        let mut rng = crate::noise::Noise::new();
        let mut d = SwiftF0::new(48_000);
        let noise = (0..48_000).filter_map(|_| d.push(0.1 * rng.normal() as f32));
        let voiced = noise.filter(|r| r.confidence >= CONFIDENCE).count();
        assert!(voiced <= 1, "{voiced}");
        let mut d = SwiftF0::new(48_000);
        assert!((0..48_000).all(|_| d.push(0.0).is_none_or(|r| r.confidence < CONFIDENCE)));
    }

    /// Leitura, Hz e confiança no ONNX Runtime.
    const REFERENCE: [(usize, f64, f64); 5] = [
        (2, 217.1325, 0.07421),
        (3, 219.9967, 0.99689),
        (4, 219.7321, 0.99716),
        (6, 219.9911, 0.99359),
        (24, 219.7036, 0.99576),
    ];

    /// A rede refeita dá os números do `model.onnx`, também no ataque da nota.
    #[test]
    fn same_numbers_as_the_original_network() {
        let mut d = SwiftF0::new(16_000);
        let got = sing(&mut d, 16_000, 220.0, 0.1, 0.4);
        for (k, hz, confidence) in REFERENCE {
            let r = got[k];
            assert!((r.hz / hz - 1.0).abs() < 1e-4, "{k}: {r:?}");
            assert!((r.confidence - confidence).abs() < 1e-3, "{k}: {r:?}");
        }
    }
}
