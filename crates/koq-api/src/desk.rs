//! O som do editor de notas: uma thread mistura e toca; a interface pergunta onde a agulha está.

use crate::api::{AppError, Problem};
use crate::data::{data, lock};
use crate::sound::Listening;
use koq_audio::desk::{Desk, Tone, Volumes};
use koq_audio::engine::AudioError;
use koq_audio::output::Track;
use koq_audio::playback::{Output, Player, Playing};
use koq_media::decode;
use std::path::Path;
use std::sync::mpsc::{Receiver, RecvTimeoutError, Sender, channel};
use std::sync::{Arc, Mutex};
use std::thread::JoinHandle;
use std::time::{Duration, Instant};

const POLL: Duration = Duration::from_millis(15);
/// Entre dois retratos da thread, o ponto só é estimado até aqui (s).
const MAX_GUESS: f64 = 0.1;

enum Order {
    Play,
    Pause,
    Seek(f64),
    Speed(f64),
    Volumes(Volumes),
    Tones(Vec<Tone>),
}

#[derive(Clone, Copy)]
pub struct Heard {
    at: Instant,
    /// Segundos da música.
    pub t: f64,
    speed: f64,
    pub playing: bool,
    /// O dispositivo de som sumiu.
    pub lost: bool,
}

pub struct Sound {
    _listening: Listening,
    orders: Option<Sender<Order>>,
    heard: Arc<Mutex<Heard>>,
    /// Voz e instrumentos, para desenhar.
    pub waves: [Vec<f32>; 2],
    pub seconds: f64,
    thread: Option<JoinHandle<()>>,
}

impl Sound {
    pub fn open(voice: &Path, music: Option<&Path>, at: f64) -> Result<Self, AppError> {
        let listening = Listening::start();
        let wanted: Option<String> = data()?.config.get("audio", "output_device");
        let wrong = |e| match e {
            AudioError::NoOutput(_) => Problem::NoOutput.into(),
            e => Problem::AudioDevice.with(format!("{e:?}")),
        };
        let output = Output::find(wanted.as_deref())
            .or_else(|_| Output::find(None))
            .map_err(wrong)?;
        let load = |path: &Path| -> Result<Arc<Track>, AppError> {
            let samples = decode::load_stereo(path, output.rate);
            let samples = samples.map_err(|e| Problem::MusicUnreadable.with(format!("{e:?}")))?;
            Ok(Arc::new(Track { samples }))
        };
        let volumes = Volumes {
            voice: 1.0,
            ..Volumes::default()
        };
        let (voice, music) = (load(voice)?, music.map(load).transpose()?);
        let other: &[f32] = music.as_ref().map_or(&[], |m| &m.samples);
        let waves = crate::stage::waves([&voice.samples, other]);
        let longest = voice.samples.len().max(other.len()) / 2;
        let seconds = longest as f64 / f64::from(output.rate);
        let desk = Desk::new(output.rate, voice, music, volumes);
        let heard = Arc::new(Mutex::new(Heard {
            at: Instant::now(),
            t: at,
            speed: 1.0,
            playing: false,
            lost: false,
        }));
        let (tx, rx) = channel();
        let (opened, ready) = channel();
        let shared = heard.clone();
        // O dispositivo do cpal vive na thread que o abriu.
        let thread = std::thread::spawn(move || match output.open(desk) {
            Ok((mut player, playing)) => {
                player.seek(at);
                let _ = opened.send(Ok(()));
                run(player, &playing, &rx, &shared);
            }
            Err(e) => {
                let _ = opened.send(Err(wrong(e)));
            }
        });
        let stopped = |_| Err(Problem::AudioDevice.into());
        ready.recv().unwrap_or_else(stopped)?;
        Ok(Self {
            _listening: listening,
            orders: Some(tx),
            heard,
            waves,
            seconds,
            thread: Some(thread),
        })
    }

    fn send(&self, order: Order) {
        if let Some(tx) = &self.orders {
            let _ = tx.send(order);
        }
    }

    pub fn play(&self) {
        self.send(Order::Play);
    }

    pub fn pause(&self) {
        self.send(Order::Pause);
    }

    pub fn seek(&self, t: f64) {
        self.send(Order::Seek(t));
    }

    pub fn speed(&self, speed: f64) {
        self.send(Order::Speed(speed));
    }

    pub fn volumes(&self, voice: f64, music: f64, notes: f64) {
        self.send(Order::Volumes(Volumes {
            voice: voice as f32,
            music: music as f32,
            notes: notes as f32,
        }));
    }

    pub fn tones(&self, tones: Vec<Tone>) {
        self.send(Order::Tones(tones));
    }

    pub fn now(&self) -> Heard {
        let mut h = *lock(&self.heard);
        if h.playing {
            h.t += h.at.elapsed().as_secs_f64().min(MAX_GUESS) * h.speed;
        }
        h
    }
}

impl Drop for Sound {
    fn drop(&mut self) {
        self.orders.take();
        if let Some(t) = self.thread.take() {
            let _ = t.join();
        }
    }
}

fn run(mut player: Player<Desk>, output: &Playing, inbox: &Receiver<Order>, heard: &Mutex<Heard>) {
    let mut wait = POLL;
    loop {
        match inbox.recv_timeout(wait) {
            Ok(order) => {
                let speed = player.mixer.speed();
                match order {
                    Order::Play => player.play(),
                    Order::Pause => player.pause(),
                    Order::Seek(t) => player.seek(t / speed),
                    Order::Speed(new) => {
                        // O tocador conta segundos da saída: a mesma nota fica noutro ponto dela.
                        let playing = player.playing();
                        let t = player.step(output.latency_s()) * speed;
                        player.pause();
                        player.mixer.set_speed(new);
                        player.seek(t / player.mixer.speed());
                        if playing {
                            player.play();
                        }
                    }
                    Order::Volumes(v) => player.mixer.volumes = v,
                    Order::Tones(t) => player.mixer.tones = t,
                }
                wait = Duration::ZERO;
                continue;
            }
            Err(RecvTimeoutError::Timeout) => wait = POLL,
            Err(RecvTimeoutError::Disconnected) => return,
        }
        let lost = output.broken();
        if lost {
            player.pause();
        }
        let t = player.step(output.latency_s()) * player.mixer.speed();
        *lock(heard) = Heard {
            at: Instant::now(),
            t,
            speed: player.mixer.speed(),
            playing: player.playing(),
            lost,
        };
    }
}
