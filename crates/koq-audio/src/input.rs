//! Callback do microfone: só copia para as filas.

use crate::faults::{Fault, Faults};
use crate::monitor::MonitorIn;
use rtrb::Producer;
use std::sync::Arc;

/// Quanto a análise e a gravação podem atrasar sem perder nada.
pub const MIC_QUEUE_S: f64 = 2.0;

/// Um bloco do microfone: as `len` amostras seguintes da fila começam no índice global `index`.
#[derive(Clone, Copy, Debug)]
pub struct MicPacket {
    pub index: u64,
    pub len: u32,
    /// Instante em que a primeira amostra foi captada, no relógio do sistema.
    pub capture_ns: u64,
}

pub struct InputPath {
    pub(crate) samples: Producer<f32>,
    pub(crate) packets: Producer<MicPacket>,
    pub(crate) monitor: MonitorIn,
    pub(crate) faults: Arc<Faults>,
    pub(crate) index: u64,
}

impl InputPath {
    /// `data`: amostras intercaladas; usa o canal 0, como o Python. `now_ns`: relógio do motor.
    pub fn process(&mut self, data: &[f32], channels: usize, now_ns: u64, capture_ns: u64) {
        let len = data.len() / channels;
        let room = self.packets.slots() > 0;
        match self.samples.write_chunk_uninit(len) {
            // Primeiro as amostras, depois o aviso: quem lê o aviso já encontra tudo.
            Ok(chunk) if room => {
                chunk.fill_from_iter(data.iter().step_by(channels).copied());
                let _ = self.packets.push(MicPacket {
                    index: self.index,
                    len: len as u32,
                    capture_ns,
                });
            }
            // O índice anda do mesmo jeito: a gravação fica com um buraco, nunca deslocada.
            _ => self.faults.add(Fault::MicOverrun, now_ns),
        }
        self.index += len as u64;
        self.monitor.push(data, channels, now_ns);
    }
}
