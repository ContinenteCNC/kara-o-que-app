//! Efeitos da voz, bloco a bloco: equalização, compressão, ganho com limitador e reverb, nesta ordem.
//! Mesma conta do `voicefx.py` e do `Player` do `karaoke.py`.
//!
//! As peças ([`VoiceFx`], [`Limiter`]) servem ao vivo, sem olhar adiante; [`VoicePlayer`] as junta
//! para uma gravação, em que o bloco seguinte já é conhecido. Nada aqui aloca durante o áudio, a não
//! ser [`VoiceFx::new`], [`Update::new`] e [`typical_level`].

use crate::conv::{BlockConv, Response};
use crate::noise::Noise;
use crate::pitch::percentile;
use realfft::RealFftPlanner;
use realfft::num_complex::Complex;
use std::f64::consts::TAU;

/// Amostras da resposta do equalizador.
const EQ_LEN: usize = 4096;
/// Passo do medidor de nível do compressor, em amostras (~1,3 ms).
const METER: usize = 64;
/// O limitador não deixa a voz com ganho passar disto.
pub const VOICE_CEILING: f32 = 0.9;
/// O mesmo para a soma de voz e música.
pub const MIX_CEILING: f32 = 0.98;
/// Tempo para o limitador soltar (s).
const RELEASE_S: f64 = 0.15;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Room {
    Small,
    Stage,
    Church,
}

impl Room {
    /// Segundos até o eco cair 60 dB.
    pub fn decay_s(self) -> f64 {
        match self {
            Self::Small => 0.6,
            Self::Stage => 1.3,
            Self::Church => 2.6,
        }
    }

    fn samples(self, rate: u32) -> (usize, usize) {
        let rate = f64::from(rate);
        // 20 ms até a primeira reflexão.
        (
            (0.02 * rate) as usize,
            (self.decay_s() * 1.1 * rate) as usize,
        )
    }

    /// Resposta dos dois lados (ruídos diferentes = som espalhado), com energia 1. Os agudos decaem
    /// no dobro da velocidade, como numa sala de verdade.
    fn response(self, rate: u32) -> [Vec<f32>; 2] {
        let (before, n) = self.samples(rate);
        let fs = f64::from(rate);
        let mut planner = RealFftPlanner::<f64>::new();
        let (forward, inverse) = (planner.plan_fft_forward(n), planner.plan_fft_inverse(n));
        let mut noise = Noise::new();
        [(); 2].map(|()| {
            let mut x: Vec<f64> = (0..n).map(|_| noise.normal()).collect();
            let mut spectrum = forward.make_output_vec();
            forward
                .process(&mut x, &mut spectrum)
                .expect("tamanho fixo");
            let mut dark = spectrum.clone();
            for (k, (d, b)) in dark.iter_mut().zip(&mut spectrum).enumerate() {
                let f = k as f64 * fs / n as f64;
                let low = (f / 250.0).powi(2);
                // Sem graves, para não embolar a voz.
                let body = low / (1.0 + low);
                let soft = 1.0 / (1.0 + (f / 2500.0).powi(2));
                *d *= body * soft;
                *b *= body * (1.0 - soft);
            }
            let back = |s: &mut Vec<Complex<f64>>| {
                s[0].im = 0.0;
                if n.is_multiple_of(2) {
                    s[n / 2].im = 0.0;
                }
                let mut y = inverse.make_output_vec();
                inverse.process(s, &mut y).expect("tamanho fixo");
                y
            };
            let (dark, bright) = (back(&mut dark), back(&mut spectrum));
            let fade = (0.004 * fs) as usize;
            let h: Vec<f64> = (0..n)
                .map(|i| {
                    let t = i as f64 / fs / self.decay_s();
                    let v = dark[i] * 10f64.powf(-3.0 * t) + 0.5 * bright[i] * 10f64.powf(-6.0 * t);
                    v * (i as f64 / (fade - 1) as f64).min(1.0)
                })
                .collect();
            let size = h.iter().map(|v| v * v).sum::<f64>().sqrt();
            let mut out = vec![0.0; before];
            out.extend(h.iter().map(|v| (v / size) as f32));
            out
        })
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Settings {
    /// Quanto de reverb, 0 a 100.
    pub reverb: u8,
    pub room: Room,
    /// Quanto de compressão, 0 a 100.
    pub compression: u8,
    /// Graves, médios e agudos em dB, -12 a 12.
    pub low: i8,
    pub mid: i8,
    pub high: i8,
    /// Corta abaixo de 70 Hz.
    pub low_cut: bool,
}

impl Default for Settings {
    fn default() -> Self {
        Self {
            reverb: 20,
            room: Room::Stage,
            compression: 40,
            low: 0,
            mid: 0,
            high: 0,
            low_cut: true,
        }
    }
}

impl Settings {
    fn eq(&self) -> (i8, i8, i8, bool) {
        (self.low, self.mid, self.high, self.low_cut)
    }

    fn wet_gain(&self) -> f32 {
        (0.7 * (f64::from(self.reverb) / 100.0).powf(1.5)) as f32
    }
}

enum Band {
    LowShelf,
    Peak,
    HighShelf,
    HighPass,
}

/// Filtro de 2ª ordem (b, a), pelas fórmulas de R. Bristow-Johnson (Audio EQ Cookbook).
fn biquad(band: &Band, hz: f64, rate: f64, db: f64, q: f64) -> ([f64; 3], [f64; 3]) {
    let g = 10f64.powf(db / 40.0);
    let (s, c) = (TAU * hz / rate).sin_cos();
    let al = s / (2.0 * q);
    let side = match band {
        Band::HighPass => {
            let b = (1.0 + c) / 2.0;
            return ([b, -2.0 * b, b], [1.0 + al, -2.0 * c, 1.0 - al]);
        }
        Band::Peak => {
            let (b, a) = (al * g, al / g);
            return ([1.0 + b, -2.0 * c, 1.0 - b], [1.0 + a, -2.0 * c, 1.0 - a]);
        }
        Band::LowShelf => 1.0,
        Band::HighShelf => -1.0,
    };
    let (up, down, root) = (g + 1.0, side * (g - 1.0) * c, 2.0 * g.sqrt() * al);
    let turn = |sign: f64| (g - 1.0) + sign * side * up * c;
    (
        [
            g * (up - down + root),
            side * 2.0 * g * turn(-1.0),
            g * (up - down - root),
        ],
        [up + down + root, -side * 2.0 * turn(1.0), up + down - root],
    )
}

fn eq_response(p: &Settings, rate: u32) -> Vec<f32> {
    let rate = f64::from(rate);
    let mut filters = Vec::new();
    for (band, hz, db, q) in [
        (Band::LowShelf, 200.0, p.low, 0.707),
        (Band::Peak, 1500.0, p.mid, 0.7),
        (Band::HighShelf, 5000.0, p.high, 0.707),
    ] {
        if db != 0 {
            filters.push(biquad(&band, hz, rate, f64::from(db), q));
        }
    }
    if p.low_cut {
        filters.push(biquad(&Band::HighPass, 70.0, rate, 0.0, 0.707));
    }
    let n = 4 * EQ_LEN;
    let inverse = RealFftPlanner::<f64>::new().plan_fft_inverse(n);
    let mut h = inverse.make_input_vec();
    for (k, h) in h.iter_mut().enumerate() {
        let z = Complex::from_polar(1.0, -TAU * k as f64 / n as f64);
        let poly = |c: &[f64; 3]| z * z * c[2] + z * c[1] + c[0];
        *h = filters.iter().map(|(b, a)| poly(b) / poly(a)).product();
    }
    h[0].im = 0.0;
    h[n / 2].im = 0.0;
    let mut out = inverse.make_output_vec();
    inverse.process(&mut h, &mut out).expect("tamanho fixo");
    out[..EQ_LEN]
        .iter()
        .map(|v| (v / n as f64) as f32)
        .collect()
}

fn refs(stereo: &[Vec<f32>; 2]) -> [&[f32]; 2] {
    [&stereo[0], &stereo[1]]
}

/// Nível da voz cantada em cheio: percentil 90 do volume de blocos de 50 ms, sem contar o silêncio
/// entre as frases.
pub fn typical_level(mono: &[f32], rate: u32) -> f32 {
    let blocks = mono.chunks_exact(rate as usize / 20);
    let levels: Vec<f64> = blocks.map(|b| f64::from(level(b))).collect();
    let quiet = (0.03 * percentile(&levels, 99.0)).max(1e-4);
    let sung: Vec<f64> = levels.into_iter().filter(|r| *r > quiet).collect();
    percentile(&sung, 90.0) as f32
}

fn level(x: &[f32]) -> f32 {
    let sum: f64 = x.iter().map(|v| f64::from(v * v)).sum();
    (sum / x.len() as f64).sqrt() as f32
}

fn peak(x: &[f32]) -> f32 {
    x.iter().fold(0.0, |m, v| m.max(v.abs()))
}

/// Ajustes novos com as respostas já calculadas: criar fora da thread de áudio.
pub struct Update {
    settings: Settings,
    eq: Option<Response>,
    room: Option<Response>,
}

impl Update {
    /// `block` e `rate`: os mesmos do [`VoiceFx`].
    pub fn new(old: &Settings, new: Settings, rate: u32, block: usize) -> Self {
        Self {
            eq: (old.eq() != new.eq())
                .then(|| BlockConv::prepare(block, &[&eq_response(&new, rate)])),
            room: (old.room != new.room)
                .then(|| BlockConv::prepare(block, &refs(&new.room.response(rate)))),
            settings: new,
        }
    }
}

/// Respostas aposentadas por um [`Update`]: liberar fora da thread de áudio.
#[must_use = "liberar fora da thread de áudio"]
pub struct Retired {
    _eq: Option<Response>,
    _room: Option<Response>,
}

/// Equalizador, compressor e reverb para blocos de tamanho fixo.
pub struct VoiceFx {
    settings: Settings,
    rate: f64,
    block: usize,
    /// Nível típico da voz (dB): o limiar do compressor é relativo a ele.
    typical_db: f64,
    eq: BlockConv,
    room: BlockConv,
    wet: f32,
    /// Redução atual do compressor (dB, <= 0) e a de cada passo do medidor.
    reduction: f64,
    curve: Vec<f64>,
    echo: Vec<f32>,
}

impl VoiceFx {
    /// `typical`: nível de [`typical_level`] da gravação, ou o medido do cantor (ao vivo).
    pub fn new(settings: Settings, rate: u32, block: usize, typical: f32) -> Self {
        let (before, longest) = Room::Church.samples(rate);
        let room = settings.room.response(rate);
        Self {
            rate: f64::from(rate),
            block,
            typical_db: 20.0 * f64::from(typical.max(1e-4)).log10(),
            eq: BlockConv::new(block, EQ_LEN, &[&eq_response(&settings, rate)]),
            room: BlockConv::new(block, before + longest, &refs(&room)),
            wet: settings.wet_gain(),
            reduction: 0.0,
            curve: vec![0.0; (block / METER).max(1) + 1],
            echo: vec![0.0; block],
            settings,
        }
    }

    pub fn settings(&self) -> &Settings {
        &self.settings
    }

    pub fn apply(&mut self, update: Update) -> Retired {
        self.settings = update.settings;
        Retired {
            _eq: update.eq.and_then(|r| self.eq.set(r)),
            _room: update.room.and_then(|r| self.room.set(r)),
        }
    }

    /// Esquece tudo o que já passou.
    pub fn reset(&mut self) {
        self.eq.reset();
        self.room.reset();
        self.reduction = 0.0;
    }

    /// Voz equalizada e comprimida. Os dois lados têm `block` amostras.
    pub fn dry(&mut self, voice: &[f32], out: &mut [f32]) {
        self.eq.push(voice);
        self.eq.output(0, out);
        let amount = f64::from(self.settings.compression) / 100.0;
        // O limiar fica abaixo do nível típico, e o ganho de compensação deixa o trecho forte como
        // estava e sobe o fraco.
        let threshold = self.typical_db - 15.0 * amount;
        let slope = 1.0 - 1.0 / (1.0 + 3.0 * amount);
        let makeup = (self.typical_db - threshold) * slope;
        let steps = self.curve.len() - 1;
        let dt = self.block as f64 / steps as f64 / self.rate;
        let (attack, release) = (1.0 - (-dt / 0.005).exp(), 1.0 - (-dt / 0.12).exp());
        self.curve[0] = self.reduction;
        for (i, part) in out.chunks(METER.min(self.block)).take(steps).enumerate() {
            let db = 20.0 * f64::from(level(part).max(1e-6)).log10();
            let want = -(db - threshold).max(0.0) * slope;
            let speed = if want < self.reduction {
                attack
            } else {
                release
            };
            self.reduction += speed * (want - self.reduction);
            self.curve[i + 1] = self.reduction;
        }
        if amount > 0.0 {
            let per_sample = steps as f64 / self.block as f64;
            for (i, v) in out.iter_mut().enumerate() {
                let at = i as f64 * per_sample;
                let k = at as usize;
                let db = self.curve[k] + (self.curve[k + 1] - self.curve[k]) * at.fract();
                *v *= 10f64.powf((db + makeup) / 20.0) as f32;
            }
        }
    }

    /// Soma em `stereo` (intercalado) só o reverb de `voice`, que já passou por [`Self::dry`] e
    /// pelo ganho.
    pub fn add_echo(&mut self, voice: &[f32], stereo: &mut [f32]) {
        let (from, to) = (self.wet, self.settings.wet_gain());
        self.wet = to;
        self.room.push(voice);
        if from == 0.0 && to == 0.0 {
            return;
        }
        for side in 0..2 {
            self.room.output(side, &mut self.echo);
            let sides = stereo.iter_mut().skip(side).step_by(2);
            for (i, (s, e)) in sides.zip(&self.echo).enumerate() {
                *s += e * (from + (to - from) * i as f32 / self.block as f32);
            }
        }
    }
}

/// Ganho da voz com limitador: abaixa antes do pico chegar, quando o bloco seguinte é conhecido, e
/// depois solta aos poucos. Não distorce como um corte seco.
pub struct Limiter {
    rate: f64,
    gain: f32,
    reduction: f32,
}

impl Limiter {
    pub fn new(rate: u32, gain: f32) -> Self {
        Self {
            rate: f64::from(rate),
            gain,
            reduction: 1.0,
        }
    }

    /// `next_peak`: pico do bloco seguinte, antes do ganho; 0 quando não se conhece (ao vivo).
    pub fn process(&mut self, x: &mut [f32], gain: f32, next_peak: f32) {
        let old = std::mem::replace(&mut self.gain, gain);
        let need = VOICE_CEILING / (peak(x) * old.max(gain)).max(VOICE_CEILING);
        let next = VOICE_CEILING / (next_peak * gain).max(VOICE_CEILING);
        let from = self.reduction.min(need);
        let to = release(from, x.len(), self.rate).min(need).min(next);
        self.reduction = to;
        ramp(x, old * from, gain * to);
    }
}

fn release(from: f32, samples: usize, rate: f64) -> f32 {
    from + (1.0 - from) * (samples as f64 / (RELEASE_S * rate)).min(1.0) as f32
}

fn ramp(x: &mut [f32], from: f32, to: f32) {
    let step = (to - from) / x.len() as f32;
    for (i, v) in x.iter_mut().enumerate() {
        *v *= from + step * i as f32;
    }
}

/// Limitador da soma (estéreo intercalado): abaixa em ~1 ms quando passaria do máximo.
pub struct MixLimiter {
    rate: f64,
    reduction: f32,
}

impl MixLimiter {
    pub fn new(rate: u32) -> Self {
        Self {
            rate: f64::from(rate),
            reduction: 1.0,
        }
    }

    pub fn process(&mut self, stereo: &mut [f32]) {
        let frames = stereo.len() / 2;
        let need = MIX_CEILING / peak(stereo).max(MIX_CEILING);
        let from = self.reduction;
        let to = release(from, frames, self.rate).min(need);
        self.reduction = to;
        if from == 1.0 && to == 1.0 {
            return;
        }
        let fall = if to < from { frames.min(64) } else { frames };
        for (i, f) in stereo.as_chunks_mut::<2>().0.iter_mut().enumerate() {
            let g = if i < fall {
                from + (to - from) * i as f32 / fall as f32
            } else {
                to
            };
            // O começo da descida pode passar um pouco: corta no máximo.
            f[0] = (f[0] * g).clamp(-1.0, 1.0);
            f[1] = (f[1] * g).clamp(-1.0, 1.0);
        }
    }
}

/// Voz de uma gravação com efeitos e ganho, em qualquer ponto do arquivo.
pub struct VoicePlayer {
    fx: VoiceFx,
    limiter: Limiter,
    /// Posição esperada do próximo bloco.
    next: Option<i64>,
    /// O bloco seguinte ao que está sendo tocado, já equalizado e comprimido.
    ahead: Vec<f32>,
    current: Vec<f32>,
    raw: Vec<f32>,
}

impl VoicePlayer {
    pub fn new(fx: VoiceFx, gain: f32) -> Self {
        let empty = vec![0.0; fx.block];
        Self {
            limiter: Limiter::new(fx.rate as u32, gain),
            fx,
            next: None,
            ahead: empty.clone(),
            current: empty.clone(),
            raw: empty,
        }
    }

    pub fn fx(&mut self) -> &mut VoiceFx {
        &mut self.fx
    }

    /// Escreve em `stereo` (intercalado, um bloco) a voz a partir da amostra `at`.
    /// `source(i, x)` preenche `x` com a gravação a partir de `i`, com zeros fora dela.
    pub fn render(
        &mut self,
        source: &mut dyn FnMut(i64, &mut [f32]),
        at: i64,
        gain: f32,
        stereo: &mut [f32],
    ) {
        let n = self.fx.block as i64;
        if self.next != Some(at) {
            // Começo ou pulo: refaz a história do equalizador com o que vem antes no arquivo.
            self.fx.reset();
            for k in (1..=self.fx.eq.parts() as i64).rev() {
                source(at - k * n, &mut self.raw);
                self.fx.eq.push(&self.raw);
            }
            source(at, &mut self.raw);
            self.fx.dry(&self.raw, &mut self.ahead);
        }
        std::mem::swap(&mut self.current, &mut self.ahead);
        source(at + n, &mut self.raw);
        self.fx.dry(&self.raw, &mut self.ahead);
        self.next = Some(at + n);
        self.limiter
            .process(&mut self.current, gain, peak(&self.ahead));
        for (f, v) in stereo.as_chunks_mut::<2>().0.iter_mut().zip(&self.current) {
            f.fill(*v);
        }
        self.fx.add_echo(&self.current, stereo);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const RATE: u32 = 48_000;
    const N: usize = 512;

    fn tone(hz: f64, amp: f64, len: usize) -> Vec<f32> {
        (0..len)
            .map(|i| (amp * (TAU * hz * i as f64 / f64::from(RATE)).sin()) as f32)
            .collect()
    }

    fn flat() -> Settings {
        Settings {
            reverb: 0,
            compression: 0,
            low_cut: false,
            ..Settings::default()
        }
    }

    /// Volume da segunda metade de `x` depois do caminho seco.
    fn dry_level(s: Settings, typical: f32, x: &[f32]) -> f32 {
        let mut fx = VoiceFx::new(s, RATE, N, typical);
        let mut out = vec![0.0; x.len()];
        for (i, o) in x.as_chunks::<N>().0.iter().zip(out.as_chunks_mut::<N>().0) {
            fx.dry(i, o);
        }
        level(&out[x.len() / 2..])
    }

    #[test]
    fn equalizer_gains_are_where_they_should() {
        let gain = |s: Settings, hz: f64| {
            let x = tone(hz, 0.1, 96 * N);
            20.0 * (dry_level(s, 0.1, &x) / level(&x[48 * N..])).log10()
        };
        for hz in [60.0, 1000.0, 9000.0] {
            assert!(gain(flat(), hz).abs() < 0.05);
        }
        let s = Settings {
            low: 6,
            high: -9,
            mid: 3,
            ..flat()
        };
        assert!((gain(s, 60.0) - 6.0).abs() < 0.3, "{}", gain(s, 60.0));
        assert!((gain(s, 1500.0) - 3.0).abs() < 0.3);
        assert!((gain(s, 15_000.0) + 9.0).abs() < 0.3);
        let cut = Settings {
            low_cut: true,
            ..flat()
        };
        assert!(gain(cut, 35.0) < -11.0 && gain(cut, 300.0).abs() < 0.1);
    }

    #[test]
    fn compressor_brings_soft_and_loud_together() {
        let s = Settings {
            compression: 100,
            ..flat()
        };
        let (loud, soft) = (tone(440.0, 0.2, 96 * N), tone(440.0, 0.04, 96 * N));
        let typical = level(&loud);
        let (a, b) = (dry_level(s, typical, &loud), dry_level(s, typical, &soft));
        assert!((a / typical - 1.0).abs() < 0.05, "o forte fica como estava");
        let gap = 20.0 * (a / b).log10();
        assert!((3.0..4.5).contains(&gap), "de 14 dB para {gap}");
    }

    #[test]
    fn limiter_never_passes_the_ceiling() {
        let mut x = tone(200.0, 0.05, 40 * N);
        for v in &mut x[20 * N + 100..22 * N] {
            *v *= 12.0;
        }
        let mut l = Limiter::new(RATE, 4.0);
        let peaks: Vec<f32> = x
            .as_chunks::<N>()
            .0
            .iter()
            .map(|b| peak(b))
            .chain([0.0])
            .collect();
        for (k, b) in x.as_chunks_mut::<N>().0.iter_mut().enumerate() {
            l.process(b, 4.0, peaks[k + 1]);
        }
        assert!(peak(&x) <= VOICE_CEILING + 1e-4, "{}", peak(&x));
        assert!((level(&x[..10 * N]) - 0.2 / 2f32.sqrt()).abs() < 1e-3);
        let mut mix = MixLimiter::new(RATE);
        let mut y = tone(200.0, 1.6, 8 * N);
        y.as_chunks_mut::<N>()
            .0
            .iter_mut()
            .for_each(|b| mix.process(b));
        assert!(peak(&y) <= 1.0 && peak(&y[2 * N..]) <= MIX_CEILING + 1e-4);
    }

    #[test]
    fn rooms_ring_for_as_long_as_they_say() {
        for room in [Room::Small, Room::Stage, Room::Church] {
            let [l, r] = room.response(RATE);
            assert!((l.iter().map(|v| v * v).sum::<f32>() - 1.0).abs() < 1e-3);
            assert!(l[..960].iter().all(|v| *v == 0.0) && l != r);
            let at = |s: f64| {
                let i = 960 + (s * room.decay_s() * f64::from(RATE)) as usize;
                20.0 * level(&l[i..i + 4800]).log10()
            };
            let fall = at(0.2) - at(0.7);
            assert!((27.0..36.0).contains(&fall), "{room:?}: {fall} dB");
        }
    }

    #[test]
    fn seeking_and_changing_settings_do_not_click() {
        let voice = tone(300.0, 0.2, 200 * N);
        let mut source = |i: i64, x: &mut [f32]| {
            for (k, v) in x.iter_mut().enumerate() {
                let i = usize::try_from(i + k as i64).ok();
                *v = i.and_then(|i| voice.get(i)).copied().unwrap_or(0.0);
            }
        };
        let s = Settings {
            reverb: 0,
            ..Settings::default()
        };
        let play =
            |p: &mut VoicePlayer, from: i64, to: i64, source: &mut dyn FnMut(i64, &mut [f32])| {
                let mut out = vec![0.0; (to - from) as usize * 2 * N];
                for (k, b) in (from..to).zip(out.as_chunks_mut::<{ 2 * N }>().0) {
                    p.render(source, k * N as i64, 1.5, b);
                }
                out
            };
        let new = || VoicePlayer::new(VoiceFx::new(s, RATE, N, 0.14), 1.5);
        let whole = play(&mut new(), 0, 190, &mut source);
        // Começar do meio dá o mesmo som (o compressor leva ~0,5 s para chegar ao mesmo ponto).
        let jumped = play(&mut new(), 100, 190, &mut source);
        let difference = whole[2 * 160 * N..]
            .iter()
            .zip(&jumped[2 * 60 * N..])
            .fold(0.0f32, |m, (a, b)| m.max((a - b).abs()));
        assert!(difference < 1e-3, "{difference}");

        let mut p = new();
        let mut out = play(&mut p, 0, 50, &mut source);
        let changed = Settings {
            low: 6,
            room: Room::Small,
            reverb: 50,
            ..s
        };
        let _ = p.fx().apply(Update::new(&s, changed, RATE, N));
        out.extend(play(&mut p, 50, 100, &mut source));
        let step = (2..out.len()).map(|i| (out[i] - out[i - 2]).abs());
        assert!(step.fold(0.0, f32::max) < 0.05, "degrau na troca");
    }
}
