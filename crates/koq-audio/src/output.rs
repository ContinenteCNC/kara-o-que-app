//! Callback da saída: copia a música (já na memória) por índice e soma o retorno.

use crate::FADE_S;
use crate::faults::{Fault, Faults};
use crate::monitor::MonitorOut;
use rtrb::{Consumer, Producer, PushError};
use std::sync::Arc;
use std::sync::atomic::{AtomicU32, AtomicU64, Ordering::Relaxed};

/// Faixa inteira na memória: estéreo intercalado, já na taxa da saída.
#[derive(Debug)]
pub struct Track {
    pub samples: Vec<f32>,
}

impl Track {
    pub fn frames(&self) -> u64 {
        self.samples.len() as u64 / 2
    }

    #[inline]
    pub(crate) fn at(&self, frame: u64) -> (f32, f32) {
        let i = frame as usize * 2;
        self.samples
            .get(i..i + 2)
            .map_or((0.0, 0.0), |s| (s[0], s[1]))
    }
}

#[derive(Clone, Debug)]
pub struct Song {
    pub instrumental: Arc<Track>,
    pub vocal: Option<Arc<Track>>,
    /// Mais uma faixa com volume próprio (teste: a voz de um arquivo no lugar do microfone).
    pub extra: Option<Arc<Track>>,
    /// Recomeça ao chegar ao fim (só para testes longos).
    pub looped: bool,
}

impl Song {
    fn frames(&self) -> u64 {
        let v = self.vocal.as_ref().map_or(0, |v| v.frames());
        self.instrumental.frames().max(v)
    }
}

#[derive(Debug)]
pub enum Command {
    Load(Song),
    Seek(u64),
    Play,
    Pause,
}

/// O que a saída conta à thread de análise.
#[derive(Clone, Copy, Debug)]
pub enum OutMark {
    /// A amostra `frame` da saída toca neste instante (relógio do sistema).
    Time { frame: u64, playback_ns: u64 },
    /// A partir de `frame`, a música está em `position` e anda; `None` = parada.
    Segment { frame: u64, position: Option<u64> },
}

/// Volumes e posição, lidos e escritos sem trava.
pub struct OutputShared {
    instrumental: AtomicU32,
    vocal: AtomicU32,
    extra: AtomicU32,
    position: AtomicU64,
    buffer: AtomicU32,
    largest: AtomicU32,
    blocks: AtomicU64,
}

impl Default for OutputShared {
    fn default() -> Self {
        Self {
            instrumental: AtomicU32::new(1f32.to_bits()),
            vocal: AtomicU32::new(0f32.to_bits()),
            extra: AtomicU32::new(1f32.to_bits()),
            position: AtomicU64::new(0),
            buffer: AtomicU32::new(0),
            largest: AtomicU32::new(0),
            blocks: AtomicU64::new(0),
        }
    }
}

impl OutputShared {
    pub fn set_volumes(&self, instrumental: f32, vocal: f32) {
        self.instrumental.store(instrumental.to_bits(), Relaxed);
        self.vocal.store(vocal.to_bits(), Relaxed);
    }

    /// Volume da faixa extra.
    pub fn set_extra_volume(&self, extra: f32) {
        self.extra.store(extra.to_bits(), Relaxed);
    }

    /// Posição da música, em amostras.
    pub fn position(&self) -> u64 {
        self.position.load(Relaxed)
    }

    /// Buffer da placa e maior bloco pedido depois do primeiro, em amostras.
    pub fn buffer(&self) -> (u32, u32) {
        (self.buffer.load(Relaxed), self.largest.load(Relaxed))
    }

    /// Chamadas da placa até agora: parado = dispositivo travado.
    pub fn blocks(&self) -> u64 {
        self.blocks.load(Relaxed)
    }
}

pub struct OutputPath {
    commands: Consumer<Command>,
    /// Músicas trocadas: quem libera a memória é a thread de controle.
    garbage: Producer<Song>,
    marks: Producer<OutMark>,
    monitor: MonitorOut,
    shared: Arc<OutputShared>,
    faults: Arc<Faults>,
    song: Option<Song>,
    pos: u64,
    playing: bool,
    /// Load ou Seek esperando o fade terminar.
    pending: Option<Command>,
    fade: f32,
    fade_step: f32,
    gains: (f32, f32, f32),
    moving: bool,
    frame: u64,
    buffer: usize,
    /// A placa pede sempre o mesmo bloco (exclusivo e ASIO): o tamanho não diz se faltou som.
    fixed: bool,
}

impl OutputPath {
    pub(crate) fn new(
        rate: u32,
        commands: Consumer<Command>,
        garbage: Producer<Song>,
        marks: Producer<OutMark>,
        monitor: MonitorOut,
        shared: Arc<OutputShared>,
        faults: Arc<Faults>,
    ) -> Self {
        Self {
            commands,
            garbage,
            marks,
            monitor,
            shared,
            faults,
            song: None,
            pos: 0,
            playing: false,
            pending: None,
            fade: 0.0,
            fade_step: (1.0 / (FADE_S * f64::from(rate))) as f32,
            gains: (1.0, 0.0, 1.0),
            moving: false,
            frame: 0,
            buffer: 0,
            fixed: false,
        }
    }

    /// Ver `fixed`.
    pub(crate) fn fixed(mut self) -> Self {
        self.fixed = true;
        self
    }

    fn apply(&mut self, cmd: Command) {
        match cmd {
            Command::Load(song) => {
                if let Some(old) = self.song.replace(song)
                    && let Err(PushError::Full(old)) = self.garbage.push(old)
                {
                    // Sem lugar no lixo, vaza: melhor que liberar memória aqui.
                    std::mem::forget(old);
                }
                self.pos = 0;
                self.playing = false;
                self.moving = false;
            }
            Command::Seek(pos) => {
                self.pos = pos;
                self.moving = false; // o próximo quadro tocado abre um trecho novo
            }
            Command::Play => self.playing = true,
            Command::Pause => self.playing = false,
        }
    }

    fn take_commands(&mut self) {
        while self.pending.is_none() {
            match self.commands.pop() {
                Ok(c @ (Command::Load(_) | Command::Seek(_))) if self.fade > 0.0 => {
                    self.pending = Some(c);
                }
                Ok(c) => self.apply(c),
                Err(_) => return,
            }
        }
    }

    /// Preenche `out` (intercalado). `now_ns`: relógio do motor; `playback_ns`: quando a primeira
    /// amostra será ouvida, no relógio do sistema.
    pub fn process(&mut self, out: &mut [f32], channels: usize, now_ns: u64, playback_ns: u64) {
        let frames = out.len() / channels;
        // A primeira chamada preenche o buffer inteiro da placa. Se pedirem isso de novo, ele
        // esvaziou: houve silêncio no meio.
        if self.frame == 0 {
            self.buffer = frames;
            self.shared.buffer.store(frames as u32, Relaxed);
        } else {
            if frames >= self.buffer && !self.fixed {
                self.faults.add(Fault::OutputUnderrun, now_ns);
            }
            self.shared.largest.fetch_max(frames as u32, Relaxed);
        }
        let _ = self.marks.push(OutMark::Time {
            frame: self.frame,
            playback_ns,
        });
        self.take_commands();

        // Volume novo entra em rampa ao longo do bloco.
        let want = (
            f32::from_bits(self.shared.instrumental.load(Relaxed)),
            f32::from_bits(self.shared.vocal.load(Relaxed)),
            f32::from_bits(self.shared.extra.load(Relaxed)),
        );
        let ramp = 1.0 / frames.max(1) as f32;
        let slope = (
            (want.0 - self.gains.0) * ramp,
            (want.1 - self.gains.1) * ramp,
            (want.2 - self.gains.2) * ramp,
        );

        for (k, o) in out.chunks_exact_mut(channels).enumerate() {
            if self.fade <= 0.0
                && let Some(c) = self.pending.take()
            {
                self.apply(c);
                self.take_commands();
            }
            let (len, looped) = self
                .song
                .as_ref()
                .map_or((0, false), |s| (s.frames(), s.looped));
            if looped && self.pos >= len {
                self.pos = 0;
                self.moving = false;
            }
            let audible = self.playing && self.pending.is_none() && self.pos < len;
            self.fade = if audible {
                (self.fade + self.fade_step).min(1.0)
            } else {
                (self.fade - self.fade_step).max(0.0)
            };
            let moving = self.fade > 0.0 && self.pos < len;
            if moving != self.moving {
                self.moving = moving;
                let _ = self.marks.push(OutMark::Segment {
                    frame: self.frame + k as u64,
                    position: moving.then_some(self.pos),
                });
            }
            let (mut l, mut r) = (0.0, 0.0);
            if moving && let Some(song) = &self.song {
                let gi = (self.gains.0 + slope.0 * k as f32) * self.fade;
                let gv = (self.gains.1 + slope.1 * k as f32) * self.fade;
                let s = song.instrumental.at(self.pos);
                (l, r) = (s.0 * gi, s.1 * gi);
                if let Some(v) = &song.vocal {
                    let s = v.at(self.pos);
                    l += s.0 * gv;
                    r += s.1 * gv;
                }
                if let Some(x) = &song.extra {
                    let gx = (self.gains.2 + slope.2 * k as f32) * self.fade;
                    let s = x.at(self.pos);
                    l += s.0 * gx;
                    r += s.1 * gx;
                }
                self.pos += 1;
            }
            match o {
                [m] => *m = 0.5 * (l + r),
                [a, b, rest @ ..] => {
                    (*a, *b) = (l, r);
                    rest.fill(0.0);
                }
                [] => {}
            }
        }
        self.gains = want;
        self.monitor.mix(out, channels, now_ns);
        for s in out.iter_mut() {
            *s = s.clamp(-1.0, 1.0);
        }
        self.frame += frames as u64;
        self.shared.position.store(self.pos, Relaxed);
        self.shared.blocks.fetch_add(1, Relaxed);
    }
}
