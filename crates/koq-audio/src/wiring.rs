//! Monta as filas entre as callbacks, a thread de análise e o controle. O simulador e a placa de som
//! usam exatamente as mesmas peças.

use crate::faults::Faults;
use crate::input::{InputPath, MIC_QUEUE_S};
use crate::monitor::{MonitorControl, Slack, monitor};
use crate::output::{Command, OutputPath, OutputShared, Song};
use crate::worker::MicWorker;
use rtrb::{Consumer, Producer, RingBuffer};
use std::sync::Arc;

pub struct Wired {
    pub input: InputPath,
    pub output: OutputPath,
    pub worker: MicWorker,
    pub control: Control,
}

/// Comandos para o motor. Não é para usar dentro das callbacks.
pub struct Control {
    commands: Producer<Command>,
    garbage: Consumer<Song>,
    pub output: Arc<OutputShared>,
    pub monitor: MonitorControl,
    pub faults: Arc<Faults>,
}

impl Control {
    /// Devolve `false` se a fila de comandos estiver cheia (saída parada).
    pub fn send(&mut self, cmd: Command) -> bool {
        while self.garbage.pop().is_ok() {}
        self.commands.push(cmd).is_ok()
    }
}

pub fn wire(in_rate: u32, out_rate: u32) -> Wired {
    wire_with(in_rate, out_rate, Slack::SHARED)
}

pub fn wire_with(in_rate: u32, out_rate: u32, slack: Slack) -> Wired {
    let faults = Arc::new(Faults::default());
    let shared = Arc::new(OutputShared::default());
    let (mon_in, mon_out, mon) = monitor(in_rate, out_rate, slack, faults.clone());
    let (samples_tx, samples_rx) = RingBuffer::new((f64::from(in_rate) * MIC_QUEUE_S) as usize);
    // Blocos de até 1 ms ainda cabem nos 2 s da fila de amostras.
    let (packets_tx, packets_rx) = RingBuffer::new(2048);
    let (marks_tx, marks_rx) = RingBuffer::new(8192);
    let (cmd_tx, cmd_rx) = RingBuffer::new(64);
    let (garbage_tx, garbage_rx) = RingBuffer::new(64);
    Wired {
        input: InputPath {
            samples: samples_tx,
            packets: packets_tx,
            monitor: mon_in,
            faults: faults.clone(),
            index: 0,
        },
        output: OutputPath::new(
            out_rate,
            cmd_rx,
            garbage_tx,
            marks_tx,
            mon_out,
            shared.clone(),
            faults.clone(),
        ),
        worker: MicWorker::new(samples_rx, packets_rx, marks_rx, in_rate, out_rate),
        control: Control {
            commands: cmd_tx,
            garbage: garbage_rx,
            output: shared,
            monitor: mon,
            faults,
        },
    }
}
