//! Retorno ao vivo: do microfone para a saída com a menor folga que não falha.
//!
//! É um tanque entre duas bombas de vazões quase iguais: o microfone enche, a saída esvazia. O nível
//! é mantido no alvo mudando a vazão de saída em até 0,2% (3,5 centésimos de semitom, inaudível),
//! nunca jogando água fora de uma vez. Se faltar, o alvo sobe; toda emenda é um fade de 5 ms.

use crate::faults::{Fault, Faults};
use crate::{FADE_S, hermite};
use rtrb::{Consumer, Producer, RingBuffer};
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, AtomicU32, AtomicU64, Ordering::*};

/// O plano previa ±0,1%. Com relógios 1000 ppm (0,1%) distantes isso só empataria com a deriva e
/// nunca recuperaria a folga; por isso o dobro.
const MAX_CORRECTION: f64 = 0.002;
/// Folga além do maior bloco do microfone: valor inicial, passo ao falhar e máximo.
const MARGIN_S: f64 = 0.003;
const MARGIN_STEP_S: f64 = 0.002;
const MARGIN_MAX_S: f64 = 0.030;
/// Com menos que isto sobrando, a folga sobe antes de faltar.
const LOW_S: f64 = 0.001;
/// Acima do alvo por mais que isto, corta (com fade) em vez de esperar a correção lenta.
const EXCESS_S: f64 = 0.015;

#[derive(Default)]
struct Link {
    on: AtomicBool,
    gain: AtomicU32,
    /// Maior bloco e instante da última entrega do microfone.
    block: AtomicU32,
    last_ns: AtomicU64,
    /// Para o painel: nível filtrado, alvo (us) e correção (f32).
    level_us: AtomicU32,
    target_us: AtomicU32,
    ppm: AtomicU32,
}

pub struct MonitorIn {
    ring: Producer<f32>,
    link: Arc<Link>,
}

pub struct MonitorOut {
    ring: Consumer<f32>,
    link: Arc<Link>,
    faults: Arc<Faults>,
    in_rate: f64,
    out_rate: f64,
    frac: f64,
    level: f64,
    integral: f64,
    margin: f64,
    lowest: f64,
    window: f64,
    running: bool,
    fade: f32,
}

/// Liga, desliga e lê o retorno de fora da thread de áudio.
#[derive(Clone)]
pub struct MonitorControl(Arc<Link>);

#[derive(Clone, Copy, Debug)]
pub struct MonitorStatus {
    /// Atraso médio dentro do programa, da chegada do microfone à entrega para a saída.
    pub delay_ms: f64,
    pub target_ms: f64,
    pub correction_ppm: f64,
}

impl MonitorControl {
    pub fn set(&self, on: bool, gain: f32) {
        self.0.gain.store(gain.to_bits(), Relaxed);
        self.0.on.store(on, Relaxed);
    }

    pub fn status(&self) -> MonitorStatus {
        MonitorStatus {
            delay_ms: f64::from(self.0.level_us.load(Relaxed)) / 1000.0,
            target_ms: f64::from(self.0.target_us.load(Relaxed)) / 1000.0,
            correction_ppm: f64::from(f32::from_bits(self.0.ppm.load(Relaxed))),
        }
    }
}

pub fn monitor(
    in_rate: u32,
    out_rate: u32,
    faults: Arc<Faults>,
) -> (MonitorIn, MonitorOut, MonitorControl) {
    let (tx, rx) = RingBuffer::new(in_rate as usize / 2);
    let link = Arc::new(Link::default());
    let out = MonitorOut {
        ring: rx,
        link: link.clone(),
        faults,
        in_rate: f64::from(in_rate),
        out_rate: f64::from(out_rate),
        frac: 0.0,
        level: 0.0,
        integral: 0.0,
        margin: MARGIN_S,
        lowest: f64::MAX,
        window: 0.0,
        running: false,
        fade: 0.0,
    };
    let control = MonitorControl(link.clone());
    (MonitorIn { ring: tx, link }, out, control)
}

impl MonitorIn {
    pub(crate) fn push(&mut self, data: &[f32], channels: usize, now_ns: u64) {
        let len = data.len() / channels;
        // Saída parada: a fila enche e o resto é ignorado. Quem lê recomeça sozinho.
        let n = len.min(self.ring.slots());
        if let Ok(chunk) = self.ring.write_chunk_uninit(n) {
            chunk.fill_from_iter(data.iter().step_by(channels).copied());
        }
        self.link.block.fetch_max(len as u32, Relaxed);
        self.link.last_ns.store(now_ns, Release);
    }
}

impl MonitorOut {
    fn discard(&mut self, n: usize) {
        if let Ok(c) = self.ring.read_chunk(n) {
            c.commit_all();
        }
    }

    /// Soma a voz em `out` (intercalado, todos os canais iguais).
    pub(crate) fn mix(&mut self, out: &mut [f32], channels: usize, now_ns: u64) {
        let frames = out.len() / channels;
        let on = self.link.on.load(Relaxed);
        let block = f64::from(self.link.block.load(Relaxed));
        if !on && !self.running {
            self.discard(self.ring.slots());
            return;
        }
        if frames == 0 || block == 0.0 {
            return;
        }
        let dt = frames as f64 / self.out_rate;
        let base = self.in_rate / self.out_rate;
        // Há quanto tempo o microfone entregou: somado ao que está na fila dá o nível "contínuo" do
        // tanque, sem os degraus dos blocos.
        let last = self.link.last_ns.load(Acquire);
        let since = (now_ns.saturating_sub(last) as f64 * 1e-9).min(0.1);
        let target = block / self.in_rate + self.margin;

        if !self.running {
            // Enchendo: começa quando há o bastante para tocar este bloco e sobrar o alvo.
            let spare = (target - since).max(0.0) * self.in_rate;
            let want = (frames as f64 * base + spare) as usize + 4;
            let Some(extra) = self.ring.slots().checked_sub(want) else {
                return;
            };
            self.discard(extra);
            self.running = true;
            self.fade = 0.0;
            self.frac = 0.0;
            self.level = target;
            self.window = 0.0;
            self.lowest = f64::MAX;
        }
        let avail = self.ring.slots();
        let left = avail as f64 / self.in_rate - dt;
        let level = left + since;
        self.level += (level - self.level) * dt.min(1.0);
        let err = self.level - target;
        self.integral = (self.integral + err * 0.02 * dt).clamp(-MAX_CORRECTION, MAX_CORRECTION);
        let corr = (err * 0.2 + self.integral).clamp(-MAX_CORRECTION, MAX_CORRECTION);
        let step = base * (1.0 + corr);

        // Sobe a folga devagar quando o pior caso dos últimos 2 s passou raspando.
        self.lowest = self.lowest.min(left);
        self.window += dt;
        if self.window >= 2.0 {
            if self.lowest < LOW_S {
                self.margin = (self.margin + MARGIN_STEP_S / 2.0).min(MARGIN_MAX_S);
            }
            self.lowest = f64::MAX;
            self.window = 0.0;
        }

        let gain = f32::from_bits(self.link.gain.load(Relaxed));
        let fade_step = (1.0 / (FADE_S * self.out_rate)) as f32;
        let fade_len = ((FADE_S * self.out_rate) as usize).min(frames);

        // Quantas amostras de saída cabem no que há (cada uma usa 4 pontos).
        let fits = if avail < 4 {
            0
        } else {
            ((((avail - 4) as f64 - self.frac).max(0.0) / step) as usize + 1).min(frames)
        };
        let short = fits < frames;
        // Excesso: cruza do ponto atual para outro mais adiante, já no alvo.
        let skip = if !short && level > target + EXCESS_S {
            let safe = avail as f64 - frames as f64 * step - 6.0;
            ((level - target) * self.in_rate).min(safe).max(0.0) as usize
        } else {
            0
        };
        let Ok(chunk) = self.ring.read_chunk(avail) else {
            return;
        };
        let (a, b) = chunk.as_slices();
        let at = |i: usize| if i < a.len() { a[i] } else { b[i - a.len()] };
        let point = |pos: f64| {
            let i = pos as usize;
            let x = [at(i), at(i + 1), at(i + 2), at(i + 3)];
            hermite(x, (pos - i as f64) as f32)
        };
        let ending = short || !on;
        let end_len = fade_len.min(fits).max(1) as f32;
        for (k, o) in out.chunks_exact_mut(channels).take(fits).enumerate() {
            let pos = self.frac + k as f64 * step;
            let mut v = point(pos);
            if skip > 0 {
                let w = ((k + 1) as f32 / fade_len as f32).min(1.0);
                v = v * (1.0 - w) + point(pos + skip as f64) * w;
            }
            self.fade = (self.fade + fade_step).min(1.0);
            let mut g = gain * self.fade;
            if ending {
                g *= ((fits - 1 - k) as f32 / end_len).min(1.0);
            }
            for s in o {
                *s += v * g;
            }
        }
        if ending {
            chunk.commit_all();
            self.running = false;
            if short && on {
                self.faults.add(Fault::MonitorUnderrun, now_ns);
                self.margin = (self.margin + MARGIN_STEP_S).min(MARGIN_MAX_S);
            }
        } else {
            let end = self.frac + frames as f64 * step + skip as f64;
            chunk.commit(end as usize);
            self.frac = end.fract();
            if skip > 0 {
                self.level = target;
                self.faults.add(Fault::MonitorCut, now_ns);
            }
        }
        self.link.level_us.store((self.level * 1e6) as u32, Relaxed);
        self.link.target_us.store((target * 1e6) as u32, Relaxed);
        self.link
            .ppm
            .store(((corr * 1e6) as f32).to_bits(), Relaxed);
    }
}
