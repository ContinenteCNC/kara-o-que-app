//! A placa de som de verdade, pelo cpal (WASAPI compartilhado no Windows).

use crate::faults::{Fault, Faults};
use crate::wiring::{Control, wire};
use crate::worker::MicWorker;
use cpal::traits::{DeviceTrait, HostTrait, StreamTrait};
use cpal::{BufferSize, Device, ErrorKind, SampleFormat, StreamConfig};
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, AtomicU32, AtomicU64, Ordering::Relaxed};
use std::time::Instant;

/// Acima disso não melhora a voz e multiplica memória e processamento (regra do Python).
const MAX_RATE: u32 = 48_000;

#[derive(Debug)]
pub enum AudioError {
    /// Nenhum dispositivo (com esse nome).
    NoInput(Option<String>),
    NoOutput(Option<String>),
    /// O dispositivo não entrega amostras em ponto flutuante.
    Format(String),
    Device(cpal::Error),
}

impl From<cpal::Error> for AudioError {
    fn from(e: cpal::Error) -> Self {
        Self::Device(e)
    }
}

#[derive(Clone, Debug, Default)]
pub struct Options {
    /// Parte do nome; `None` = padrão do sistema.
    pub input: Option<String>,
    pub output: Option<String>,
    /// Em vez do microfone, ouve o que a própria saída toca: testa tudo sem microfone.
    pub loopback: bool,
    /// Buffer da saída em amostras. `None` = o menor que o sistema aceita (retorno ao vivo); maior
    /// aguenta mais atraso do sistema e só muda a latência, que é compensada.
    pub output_buffer: Option<u32>,
}

/// O que a placa informou e mediu, atualizado pelas callbacks.
#[derive(Debug, Default)]
pub struct Timing {
    /// Da entrega do bloco até ser ouvido, e da captação até chegar ao programa (média móvel, us).
    out_us: AtomicU32,
    in_us: AtomicU32,
    in_block: AtomicU32,
    /// Maior intervalo entre duas chamadas, depois do primeiro segundo (us).
    out_gap: AtomicU32,
    in_gap: AtomicU32,
    in_blocks: AtomicU64,
    /// Um dispositivo sumiu ou o stream parou.
    broken: AtomicBool,
    out_pro: AtomicBool,
    in_pro: AtomicBool,
}

impl Timing {
    /// Latência informada pelo sistema (saída, entrada), em ms. Não inclui os conversores.
    pub fn reported_ms(&self) -> (f64, f64) {
        let ms = |a: &AtomicU32| f64::from(a.load(Relaxed)) / 1000.0;
        (ms(&self.out_us), ms(&self.in_us))
    }

    /// Maior intervalo entre chamadas (saída, entrada), em ms: mostra quanto o sistema atrasa.
    pub fn longest_gaps_ms(&self) -> (f64, f64) {
        let ms = |a: &AtomicU32| f64::from(a.load(Relaxed)) / 1000.0;
        (ms(&self.out_gap), ms(&self.in_gap))
    }

    pub fn in_block(&self) -> u32 {
        self.in_block.load(Relaxed)
    }

    pub fn in_blocks(&self) -> u64 {
        self.in_blocks.load(Relaxed)
    }

    pub fn broken(&self) -> bool {
        self.broken.load(Relaxed)
    }

    /// O Windows deu prioridade "Pro Audio" às threads (saída, entrada)?
    pub fn pro_audio(&self) -> (bool, bool) {
        (self.out_pro.load(Relaxed), self.in_pro.load(Relaxed))
    }
}

fn smooth(a: &AtomicU32, us: u32) {
    let old = a.load(Relaxed);
    let new = if old == 0 {
        us
    } else {
        (i64::from(old) + (i64::from(us) - i64::from(old)) / 32) as u32
    };
    a.store(new, Relaxed);
}

/// Mede o intervalo entre chamadas de uma callback.
#[derive(Default)]
struct Gaps(u64);

impl Gaps {
    fn tick(&mut self, now_ns: u64, longest_us: &AtomicU32) {
        if self.0 > 1_000_000_000 {
            longest_us.fetch_max(((now_ns - self.0) / 1000) as u32, Relaxed);
        }
        self.0 = now_ns;
    }
}

pub struct Engine {
    pub control: Control,
    pub timing: Arc<Timing>,
    pub in_name: String,
    pub out_name: String,
    pub in_rate: u32,
    pub out_rate: u32,
    pub opened: Instant,
    _input: cpal::Stream,
    _output: cpal::Stream,
}

fn name(d: &Device) -> String {
    d.description()
        .map_or_else(|_| "?".into(), |d| d.name().to_owned())
}

/// (nome, entrada?, taxa, padrão?) de cada dispositivo.
pub fn devices() -> Result<Vec<(String, bool, u32, bool)>, AudioError> {
    let host = cpal::default_host();
    let mut v = Vec::new();
    let dflt = host.default_input_device();
    for d in host.input_devices()? {
        let rate = d.default_input_config().map_or(0, |c| c.sample_rate());
        v.push((name(&d), true, rate, dflt.as_ref() == Some(&d)));
    }
    let dflt = host.default_output_device();
    for d in host.output_devices()? {
        let rate = d.default_output_config().map_or(0, |c| c.sample_rate());
        v.push((name(&d), false, rate, dflt.as_ref() == Some(&d)));
    }
    Ok(v)
}

fn find(mut all: impl Iterator<Item = Device>, part: &str) -> Option<Device> {
    let part = part.to_lowercase();
    all.find(|d| name(d).to_lowercase().contains(&part))
}

/// Abre os dois streams e começa a tocar silêncio. O [`MicWorker`] deve rodar numa thread própria.
pub fn open(opts: &Options) -> Result<(Engine, MicWorker), AudioError> {
    let host = cpal::default_host();
    let out_dev = match &opts.output {
        Some(n) => find(host.output_devices()?, n),
        None => host.default_output_device(),
    }
    .ok_or_else(|| AudioError::NoOutput(opts.output.clone()))?;
    let in_dev = if opts.loopback {
        out_dev.clone()
    } else {
        match &opts.input {
            Some(n) => find(host.input_devices()?, n),
            None => host.default_input_device(),
        }
        .ok_or_else(|| AudioError::NoInput(opts.input.clone()))?
    };
    let in_cfg = if opts.loopback {
        in_dev.default_output_config()?
    } else {
        in_dev.default_input_config()?
    };
    if in_cfg.sample_format() != SampleFormat::F32 {
        return Err(AudioError::Format(name(&in_dev)));
    }
    let in_rate = in_cfg.sample_rate();
    let in_channels = usize::from(in_cfg.channels());
    // Na saída o próprio WASAPI converte da taxa pedida para a da placa.
    let out_rate = out_dev.default_output_config()?.sample_rate().min(MAX_RATE);

    let w = wire(in_rate, out_rate);
    let timing = Arc::new(Timing::default());
    let opened = Instant::now();
    let now = move || opened.elapsed().as_nanos() as u64;

    let (mut path, t) = (w.output, timing.clone());
    let (mut first, mut gaps) = (true, Gaps::default());
    let broken = timing.clone();
    let output = out_dev.build_output_stream(
        StreamConfig {
            channels: 2,
            sample_rate: out_rate,
            buffer_size: opts
                .output_buffer
                .map_or(BufferSize::Default, BufferSize::Fixed),
        },
        move |data: &mut [f32], info: &cpal::OutputCallbackInfo| {
            if std::mem::take(&mut first) {
                t.out_pro
                    .store(koq_platform::promote_audio_thread(), Relaxed);
            }
            let ts = info.timestamp();
            let ahead = ts.playback.duration_since(ts.callback);
            smooth(&t.out_us, ahead.as_micros() as u32);
            let now = now();
            gaps.tick(now, &t.out_gap);
            path.process(data, 2, now, ts.playback.as_nanos() as u64);
        },
        move |_| broken.broken.store(true, Relaxed),
        None,
    )?;

    let (mut path, t) = (w.input, timing.clone());
    let (mut first, mut gaps) = (true, Gaps::default());
    let (broken, faults): (_, Arc<Faults>) = (timing.clone(), w.control.faults.clone());
    let input = in_dev.build_input_stream(
        StreamConfig {
            channels: in_cfg.channels(),
            sample_rate: in_rate,
            // Buffer grande não atrasa a captura (cada período é entregue na hora) e cobre 200 ms
            // de sistema travado.
            buffer_size: BufferSize::Fixed(in_rate / 5),
        },
        move |data: &[f32], info: &cpal::InputCallbackInfo| {
            if std::mem::take(&mut first) {
                t.in_pro
                    .store(koq_platform::promote_audio_thread(), Relaxed);
            }
            let ts = info.timestamp();
            let age = ts.callback.duration_since(ts.capture);
            smooth(&t.in_us, age.as_micros() as u32);
            t.in_block
                .fetch_max((data.len() / in_channels) as u32, Relaxed);
            t.in_blocks.fetch_add(1, Relaxed);
            let now = now();
            gaps.tick(now, &t.in_gap);
            path.process(data, in_channels, now, ts.capture.as_nanos() as u64);
        },
        move |e| match e.kind() {
            // No primeiro segundo os streams ainda estão assentando; a música não começou.
            ErrorKind::Xrun if opened.elapsed().as_secs() < 1 => {}
            ErrorKind::Xrun => {
                faults.add(Fault::MicDeviceGap, opened.elapsed().as_nanos() as u64);
            }
            _ => broken.broken.store(true, Relaxed),
        },
        None,
    )?;
    output.play()?;
    input.play()?;
    let engine = Engine {
        control: w.control,
        timing,
        in_name: name(&in_dev),
        out_name: name(&out_dev),
        in_rate,
        out_rate,
        opened,
        _input: input,
        _output: output,
    };
    Ok((engine, w.worker))
}
