//! Microfone aberto sem música: nível, calibração e ouvir a própria voz no fone.

use crate::api::settings::Calibration;
use crate::api::{AppError, Problem};
use crate::data::lock;
use crate::stage::{audio_options, live_fx, monitor_gain, open_audio};
use koq_audio::engine::Engine;
use koq_audio::latency::{MeasureError, measure};
use koq_audio::monitor::MonitorControl;
use koq_audio::worker::MicWorker;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering::Relaxed};
use std::sync::mpsc::{RecvTimeoutError, Sender, channel};
use std::sync::{Arc, Mutex};
use std::thread::JoinHandle;
use std::time::Duration;

const POLL: Duration = Duration::from_millis(10);
/// O medidor cai devagar, para dar tempo de ler (dB por leitura).
const FALL_DB: f64 = 0.6;

type Reply = Sender<Result<Calibration, AppError>>;

pub struct Mic {
    level: Arc<AtomicU64>,
    /// Retorno pelo fone e a taxa do microfone (para os efeitos).
    monitor: MonitorControl,
    mic_rate: u32,
    /// Por que o modo de som escolhido não abriu; este é o Windows comum.
    sound_fallback: Option<String>,
    /// O dispositivo ou o driver parou.
    lost: Arc<AtomicBool>,
    /// O que [`Mic::listen`] pediu por último: ligado e com efeitos.
    listening: Mutex<(bool, bool)>,
    orders: Mutex<Option<Sender<Reply>>>,
    thread: Mutex<Option<JoinHandle<()>>>,
}

impl Mic {
    pub fn open() -> Result<Self, AppError> {
        let options = audio_options(None)?;
        let level = Arc::new(AtomicU64::new((-120f64).to_bits()));
        let (orders, inbox) = channel::<Reply>();
        let (ready, opened) = channel();
        let shown = level.clone();
        let lost = Arc::new(AtomicBool::new(false));
        let stopped = lost.clone();
        let thread = std::thread::spawn(move || {
            let (mut engine, mut worker, fallback) = match open_audio(options) {
                Ok(o) => o,
                Err(e) => return drop(ready.send(Err(e))),
            };
            let monitor = engine.control.monitor.clone();
            if ready
                .send(Ok((monitor, engine.in_rate, fallback.sound)))
                .is_err()
            {
                return;
            }
            let mut now = -120.0;
            loop {
                match inbox.recv_timeout(POLL) {
                    Ok(reply) => drop(reply.send(calibrate(&mut engine, &mut worker))),
                    Err(RecvTimeoutError::Timeout) => {}
                    Err(RecvTimeoutError::Disconnected) => return,
                }
                worker.poll(&mut |b| {
                    let power: f32 = b.samples.iter().map(|s| s * s).sum();
                    let rms = (power / b.samples.len().max(1) as f32).sqrt();
                    let db = 20.0 * f64::from(rms.max(1e-6)).log10();
                    now = db.max(now - FALL_DB);
                });
                shown.store(now.to_bits(), Relaxed);
                stopped.store(engine.broken(), Relaxed);
            }
        });
        let stopped = |_| Err(Problem::AudioDevice.with("a thread do áudio parou"));
        let (monitor, mic_rate, sound_fallback) = opened.recv().unwrap_or_else(stopped)?;
        Ok(Self {
            level,
            monitor,
            mic_rate,
            sound_fallback,
            lost,
            listening: Mutex::new((false, false)),
            orders: Mutex::new(Some(orders)),
            thread: Mutex::new(Some(thread)),
        })
    }

    pub fn level_db(&self) -> f64 {
        f64::from_bits(self.level.load(Relaxed))
    }

    pub fn sound_fallback(&self) -> Option<String> {
        self.sound_fallback.clone()
    }

    pub fn lost(&self) -> bool {
        self.lost.load(Relaxed)
    }

    /// Liga ou desliga a voz no fone, no volume do retorno salvo; `effects` usa os de Voz e efeitos
    /// (se estão ligados). Chamar de novo depois de mudar os efeitos ou o volume.
    pub fn listen(&self, on: bool, effects: bool) {
        *lock(&self.listening) = (on, effects);
        self.monitor.set_fx(if on && effects {
            live_fx(self.mic_rate)
        } else {
            None
        });
        self.monitor.set(on, monitor_gain());
    }

    pub fn calibrate(&self) -> Result<Calibration, AppError> {
        // Os bipes voltariam pelo retorno e confundiriam a medida.
        let (on, effects) = *lock(&self.listening);
        self.monitor.set(false, 0.0);
        let (reply, answer) = channel();
        if let Some(tx) = &*lock(&self.orders) {
            let _ = tx.send(reply);
        }
        let stopped = |_| Err(Problem::AudioDevice.with("o microfone já foi fechado"));
        let result = answer.recv().unwrap_or_else(stopped);
        self.listen(on, effects);
        result
    }

    pub fn close(&self) {
        self.monitor.set(false, 0.0);
        lock(&self.orders).take();
        if let Some(t) = lock(&self.thread).take() {
            let _ = t.join();
        }
    }
}

impl Drop for Mic {
    fn drop(&mut self) {
        self.close();
    }
}

fn calibrate(engine: &mut Engine, worker: &mut MicWorker) -> Result<Calibration, AppError> {
    let m = measure(engine, worker).map_err(|e| match e {
        MeasureError::Lost => Problem::AudioDevice.with("o dispositivo parou"),
        MeasureError::Silent => Problem::NotHeard.into(),
    })?;
    Ok(Calibration {
        ms: m.roundtrip_ms,
        heard: m.latency.heard as u32,
        played: m.latency.played as u32,
        steady: m.latency.ok,
    })
}
