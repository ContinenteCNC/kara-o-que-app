//! Fora das callbacks: casa cada amostra do microfone com o ponto da música que estava soando.

use crate::clock::DeviceClock;
use crate::input::MicPacket;
use crate::output::OutMark;
use rtrb::Consumer;
use std::collections::VecDeque;

/// Um pedaço do microfone, na ordem. Um salto de `index` significa amostras perdidas.
pub struct MicBlock<'a> {
    pub index: u64,
    pub samples: &'a [f32],
    /// Ponto da música (amostras, fracionário) que soava na primeira amostra e quanto a música anda
    /// por amostra do microfone. `None` = música parada.
    pub music: Option<(f64, f64)>,
}

pub struct MicWorker {
    samples: Consumer<f32>,
    packets: Consumer<MicPacket>,
    marks: Consumer<OutMark>,
    pub mic_clock: DeviceClock,
    pub out_clock: DeviceClock,
    /// Amostras da saída por amostra do microfone, no nominal.
    ratio: f64,
    out_rate: f64,
    segments: VecDeque<(u64, Option<u64>)>,
    /// Atraso dos conversores, do ar e do enlace sem fio (s): o que os relógios não enxergam.
    pub hardware_s: f64,
    scratch: Vec<f32>,
}

impl MicWorker {
    pub(crate) fn new(
        samples: Consumer<f32>,
        packets: Consumer<MicPacket>,
        marks: Consumer<OutMark>,
        mic_rate: u32,
        out_rate: u32,
    ) -> Self {
        Self {
            samples,
            packets,
            marks,
            mic_clock: DeviceClock::new(mic_rate),
            out_clock: DeviceClock::new(out_rate),
            ratio: f64::from(out_rate) / f64::from(mic_rate),
            out_rate: f64::from(out_rate),
            segments: VecDeque::new(),
            hardware_s: 0.0,
            scratch: Vec::new(),
        }
    }

    /// Amostra da saída que estava soando quando o microfone captou `mic_frame`.
    pub fn out_frame(&self, mic_frame: f64) -> Option<f64> {
        (self.mic_clock.ready() && self.out_clock.ready()).then(|| {
            let heard = self.mic_clock.time_of(mic_frame) - self.hardware_s;
            self.out_clock.frame_at(heard)
        })
    }

    /// Ponto da música (amostras) que está sendo ouvido no instante `now_s` do sistema; `None` = parada.
    pub fn heard(&self, now_s: f64) -> Option<f64> {
        if !self.out_clock.ready() {
            return None;
        }
        self.music_at_out(self.out_clock.frame_at(now_s))
    }

    fn music_at(&self, mic_frame: f64) -> Option<f64> {
        self.music_at_out(self.out_frame(mic_frame)?)
    }

    fn music_at_out(&self, f: f64) -> Option<f64> {
        let (start, pos) = self.segments.iter().rev().find(|s| s.0 as f64 <= f)?;
        pos.map(|p| p as f64 + (f - *start as f64))
    }

    /// Ponto da música em `from` e passo até `to`, se os dois caem no mesmo trecho contínuo.
    fn span(&self, from: f64, to: f64) -> Option<(f64, f64)> {
        let (a, b) = (self.music_at(from)?, self.music_at(to)?);
        let step = (b - a) / (to - from);
        ((step / self.ratio - 1.0).abs() < 0.01).then_some((a, step))
    }

    /// Entrega tudo o que chegou. Chamar a cada ~10 ms; atrasar até 2 s não perde nada.
    pub fn poll(&mut self, sink: &mut dyn FnMut(MicBlock)) {
        while let Ok(m) = self.marks.pop() {
            match m {
                OutMark::Time { frame, playback_ns } => self.out_clock.update(frame, playback_ns),
                OutMark::Segment { frame, position } => self.segments.push_back((frame, position)),
            }
        }
        while let Ok(p) = self.packets.pop() {
            self.mic_clock.update(p.index, p.capture_ns);
            self.scratch.clear();
            if let Ok(c) = self.samples.read_chunk(p.len as usize) {
                let (a, b) = c.as_slices();
                self.scratch.extend_from_slice(a);
                self.scratch.extend_from_slice(b);
                c.commit_all();
            }
            let (start, end) = (p.index as f64, (p.index + u64::from(p.len)) as f64);
            // Começo, pausa ou pulo dentro do bloco: 48 amostras por vez, para não perder a emenda.
            let stopped = self.music_at(start).is_none() && self.music_at(end).is_none();
            let step = if stopped || self.span(start, end).is_some() {
                self.scratch.len().max(1)
            } else {
                48
            };
            for (k, samples) in self.scratch.chunks(step).enumerate() {
                let index = p.index + (k * step) as u64;
                let from = index as f64;
                sink(MicBlock {
                    index,
                    samples,
                    music: self.span(from, from + samples.len() as f64),
                });
            }
            // Esquece os trechos que já passaram há mais de 1 s.
            if let Some(f) = self.out_frame(start) {
                while self.segments.len() > 1 && (self.segments[1].0 as f64) < f - self.out_rate {
                    self.segments.pop_front();
                }
            }
        }
    }
}
