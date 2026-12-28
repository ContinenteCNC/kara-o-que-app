//! Ouvir e exportar uma gravação: voz com efeitos, música e voz original. Aqui ninguém canta, então
//! sobra tempo: uma thread comum mistura blocos inteiros com folga, e a callback só os copia. A
//! exportação usa o mesmo [`Mixer`], e o arquivo sai igual ao que se ouve.

use crate::FADE_S;
use crate::engine::{AudioError, output_device};
use crate::output::Track;
use cpal::traits::{DeviceTrait, StreamTrait};
use cpal::{BufferSize, StreamConfig};
use koq_core::fx::{self, MixLimiter, Settings, Update, VoiceFx, VoicePlayer};
use rtrb::{Consumer, Producer, RingBuffer};
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, AtomicU32, Ordering::Relaxed};
use std::time::Instant;

/// Amostras misturadas por vez.
pub const BLOCK: usize = 512;
/// Áudio pronto à frente da placa (s): aguenta o sistema atrasar, e um volume novo demora isto.
const AHEAD_S: f64 = 0.15;

/// Tudo na taxa da saída. A voz é mono e já está alinhada com a música.
#[derive(Clone)]
pub struct Tracks {
    pub voice: Arc<Vec<f32>>,
    pub music: Arc<Track>,
    pub vocal: Option<Arc<Track>>,
}

/// O que se ajusta enquanto toca. Volumes de 0 a 1.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Levels {
    pub voice: f32,
    pub music: f32,
    pub vocal: f32,
    /// Liga os efeitos e o ganho da voz.
    pub effects: bool,
    pub gain_db: f32,
}

/// O que um [`Player`] toca, em blocos.
pub trait Source {
    fn rate(&self) -> u32;
    /// Duração em amostras.
    fn frames(&self) -> u64;
    /// Com o que ainda soa depois do fim.
    fn frames_with_tail(&self) -> u64 {
        self.frames()
    }
    /// Mistura o bloco que começa na amostra `at` (estéreo intercalado).
    fn render(&mut self, at: u64, out: &mut [f32; 2 * BLOCK]);
}

impl Source for Mixer {
    fn rate(&self) -> u32 {
        self.rate
    }

    fn frames(&self) -> u64 {
        Self::frames(self)
    }

    fn frames_with_tail(&self) -> u64 {
        self.frames_with_echo()
    }

    fn render(&mut self, at: u64, out: &mut [f32; 2 * BLOCK]) {
        Self::render(self, at, out);
    }
}

pub struct Mixer {
    tracks: Tracks,
    rate: u32,
    pub levels: Levels,
    settings: Settings,
    player: VoicePlayer,
    limiter: MixLimiter,
    /// Volumes no fim do bloco anterior: os novos entram em rampa.
    now: [f32; 3],
    voice: [f32; 2 * BLOCK],
}

impl Mixer {
    pub fn new(tracks: Tracks, rate: u32, levels: Levels, settings: Settings) -> Self {
        let typical = fx::typical_level(&tracks.voice, rate);
        let chain = VoiceFx::new(settings, rate, BLOCK, typical);
        Self {
            player: VoicePlayer::new(chain, gain(&levels)),
            limiter: MixLimiter::new(rate),
            now: [levels.voice, levels.music, levels.vocal],
            voice: [0.0; 2 * BLOCK],
            tracks,
            rate,
            levels,
            settings,
        }
    }

    pub fn set_effects(&mut self, new: Settings) {
        let update = Update::new(&self.settings, new, self.rate, BLOCK);
        drop(self.player.fx().apply(update));
        self.settings = new;
    }

    /// Duração em amostras.
    pub fn frames(&self) -> u64 {
        let vocal = self.tracks.vocal.as_ref().map_or(0, |t| t.frames());
        let voice = self.tracks.voice.len() as u64;
        self.tracks.music.frames().max(vocal).max(voice)
    }

    /// Com o tempo que o eco leva para acabar.
    pub fn frames_with_echo(&self) -> u64 {
        let echo = if self.levels.effects && self.settings.reverb > 0 {
            self.settings.room.decay_s()
        } else {
            0.0
        };
        self.frames() + (echo * f64::from(self.rate)) as u64
    }

    /// Mistura o bloco que começa na amostra `at` (estéreo intercalado).
    pub fn render(&mut self, at: u64, out: &mut [f32; 2 * BLOCK]) {
        let voice = &self.tracks.voice;
        let mut source = |from: i64, x: &mut [f32]| {
            for (k, v) in x.iter_mut().enumerate() {
                let i = usize::try_from(from + k as i64).ok();
                *v = i.and_then(|i| voice.get(i)).copied().unwrap_or(0.0);
            }
        };
        if self.levels.effects {
            let gain = gain(&self.levels);
            self.player
                .render(&mut source, at as i64, gain, &mut self.voice);
        } else {
            for (k, f) in self.voice.as_chunks_mut::<2>().0.iter_mut().enumerate() {
                f.fill(voice.get(at as usize + k).copied().unwrap_or(0.0));
            }
        }
        let want = [self.levels.voice, self.levels.music, self.levels.vocal];
        for (k, o) in out.as_chunks_mut::<2>().0.iter_mut().enumerate() {
            let t = k as f32 / BLOCK as f32;
            let g: [f32; 3] = std::array::from_fn(|i| self.now[i] + (want[i] - self.now[i]) * t);
            let music = self.tracks.music.at(at + k as u64);
            let vocal = self.tracks.vocal.as_ref();
            let vocal = vocal.map_or((0.0, 0.0), |v| v.at(at + k as u64));
            o[0] = g[0] * self.voice[2 * k] + g[1] * music.0 + g[2] * vocal.0;
            o[1] = g[0] * self.voice[2 * k + 1] + g[1] * music.1 + g[2] * vocal.1;
        }
        self.now = want;
        self.limiter.process(out);
    }
}

fn gain(l: &Levels) -> f32 {
    10f32.powf(l.gain_db / 20.0)
}

/// O lado da placa: copia o que a outra ponta deixou pronto.
struct Speaker {
    ready: Consumer<[f32; 2]>,
    drain: Arc<AtomicBool>,
    fade: f32,
    step: f32,
}

impl Speaker {
    fn process(&mut self, out: &mut [f32], channels: usize) {
        let draining = self.drain.load(Relaxed);
        for o in out.chunks_exact_mut(channels) {
            let silent = draining && self.fade <= 0.0;
            let frame = if silent { None } else { self.ready.pop().ok() };
            self.fade = match frame {
                Some(_) if !draining => (self.fade + self.step).min(1.0),
                _ => (self.fade - self.step).max(0.0),
            };
            let [l, r] = frame.unwrap_or_default().map(|s| s * self.fade);
            match o {
                [m] => *m = 0.5 * (l + r),
                [a, b, rest @ ..] => {
                    (*a, *b) = (l, r);
                    rest.fill(0.0);
                }
                [] => {}
            }
        }
        if draining && (self.fade <= 0.0 || self.ready.is_empty()) {
            self.fade = 0.0;
            while self.ready.pop().is_ok() {}
            self.drain.store(false, Relaxed);
        }
    }
}

/// O lado que mistura. [`Player::step`] deve ser chamado várias vezes por [`AHEAD_S`].
pub struct Player<S = Mixer> {
    pub mixer: S,
    ready: Producer<[f32; 2]>,
    drain: Arc<AtomicBool>,
    rate: f64,
    /// Próxima amostra a misturar.
    next: u64,
    playing: bool,
    /// Ponto em que a música começou a andar, e a diferença suavizada entre ela e o relógio (s).
    from: u64,
    offset: Option<f64>,
    opened: Instant,
}

impl<S: Source> Player<S> {
    fn pair(mixer: S) -> (Self, Speaker) {
        let rate = f64::from(mixer.rate());
        let (tx, rx) = RingBuffer::new((AHEAD_S * rate) as usize + BLOCK);
        let drain = Arc::new(AtomicBool::new(false));
        let speaker = Speaker {
            ready: rx,
            drain: drain.clone(),
            fade: 0.0,
            step: (1.0 / (FADE_S * rate)) as f32,
        };
        let player = Self {
            mixer,
            ready: tx,
            drain,
            rate,
            next: 0,
            playing: false,
            from: 0,
            offset: None,
            opened: Instant::now(),
        };
        (player, speaker)
    }

    fn queued(&self) -> u64 {
        (self.ready.buffer().capacity() - self.ready.slots()) as u64
    }

    pub fn playing(&self) -> bool {
        self.playing
    }

    pub fn ended(&self) -> bool {
        self.next >= self.mixer.frames() && !self.playing
    }

    pub fn play(&mut self) {
        if self.ended() {
            self.next = 0;
        }
        self.from = self.next;
        self.offset = None;
        self.playing = true;
    }

    pub fn pause(&mut self) {
        if self.playing {
            // Volta ao que estava na placa, e não ao que já estava misturado.
            self.next = self.next.saturating_sub(self.queued()).max(self.from);
            self.playing = false;
            self.drain.store(true, Relaxed);
        }
    }

    pub fn seek(&mut self, t: f64) {
        let playing = self.playing;
        self.pause();
        self.next = ((t.max(0.0) * self.rate) as u64).min(self.mixer.frames());
        if playing && self.next < self.mixer.frames() {
            self.play();
        }
    }

    /// Mistura até encher a folga. Devolve o ponto da música (s) que se ouve agora, dada a latência
    /// da placa.
    pub fn step(&mut self, latency_s: f64) -> f64 {
        // Depois de uma pausa, espera a placa jogar fora o que sobrou.
        let draining = self.drain.load(Relaxed);
        let mut block = [0.0; 2 * BLOCK];
        let end = self.mixer.frames_with_tail();
        while self.playing && !draining && self.ready.slots() >= BLOCK && self.next < end {
            self.mixer.render(self.next, &mut block);
            for f in block.as_chunks::<2>().0 {
                let _ = self.ready.push(*f);
            }
            self.next += BLOCK as u64;
        }
        if self.playing && self.next >= end && self.queued() == 0 {
            self.playing = false;
        }
        let total = self.mixer.frames() as f64 / self.rate;
        if !self.playing || draining {
            return (self.next as f64 / self.rate).min(total);
        }
        let now = self.opened.elapsed().as_secs_f64();
        let at = (self.next - self.queued()) as f64 / self.rate - latency_s;
        // A placa busca 10 ms por vez: sem suavizar, o cursor andaria aos trancos.
        let offset = self.offset.map_or(at - now, |o| o + 0.05 * (at - now - o));
        self.offset = Some(offset);
        (now + offset).clamp(self.from as f64 / self.rate, total)
    }
}

/// A placa de som aberta só para tocar.
pub struct Output {
    device: cpal::Device,
    pub name: String,
    pub rate: u32,
}

/// Saída ligada. Se parar (`broken`), o dispositivo sumiu.
pub struct Playing {
    _stream: cpal::Stream,
    broken: Arc<AtomicBool>,
    latency_us: Arc<AtomicU32>,
}

impl Playing {
    pub fn broken(&self) -> bool {
        self.broken.load(Relaxed)
    }

    pub fn latency_s(&self) -> f64 {
        f64::from(self.latency_us.load(Relaxed)) * 1e-6
    }
}

impl Output {
    /// `name`: parte do nome; `None` = padrão do sistema.
    pub fn find(name: Option<&str>) -> Result<Self, AudioError> {
        let (device, name, rate) = output_device(name)?;
        Ok(Self { device, name, rate })
    }

    /// O mixer deve estar na taxa [`Output::rate`].
    pub fn open<S: Source>(&self, mixer: S) -> Result<(Player<S>, Playing), AudioError> {
        koq_platform::direct::wait_closed();
        let (player, mut speaker) = Player::pair(mixer);
        let broken = Arc::new(AtomicBool::new(false));
        let latency_us = Arc::new(AtomicU32::new(0));
        let (lost, latency) = (broken.clone(), latency_us.clone());
        let mut first = true;
        let stream = self.device.build_output_stream(
            StreamConfig {
                channels: 2,
                sample_rate: self.rate,
                buffer_size: BufferSize::Default,
            },
            move |data: &mut [f32], info: &cpal::OutputCallbackInfo| {
                if std::mem::take(&mut first) {
                    koq_platform::promote_audio_thread();
                }
                let ts = info.timestamp();
                let ahead = ts.playback.duration_since(ts.callback);
                latency.store(ahead.as_micros() as u32, Relaxed);
                speaker.process(data, 2);
            },
            move |e| {
                if e.kind() != cpal::ErrorKind::Xrun {
                    lost.store(true, Relaxed);
                }
            },
            None,
        )?;
        stream.play()?;
        let playing = Playing {
            _stream: stream,
            broken,
            latency_us,
        };
        Ok((player, playing))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const RATE: u32 = 48_000;

    fn mixer(frames: usize) -> Mixer {
        // Cada amostra da música diz onde está.
        let ramp = (0..frames).flat_map(|i| [i as f32 * 1e-6, 0.0]);
        let tracks = Tracks {
            voice: Arc::new(vec![0.25; frames]),
            music: Arc::new(Track {
                samples: ramp.collect(),
            }),
            vocal: None,
        };
        let levels = Levels {
            voice: 0.0,
            music: 1.0,
            vocal: 0.0,
            effects: false,
            gain_db: 12.0,
        };
        Mixer::new(tracks, RATE, levels, Settings::default())
    }

    /// Toca `blocks` blocos de 10 ms; devolve o lado esquerdo.
    fn run(p: &mut Player, s: &mut Speaker, blocks: usize) -> Vec<f32> {
        let mut all = Vec::new();
        for _ in 0..blocks {
            p.step(0.0);
            let mut out = [0.0; 960];
            s.process(&mut out, 2);
            all.extend(out.as_chunks::<2>().0.iter().map(|f| f[0]));
        }
        all
    }

    #[test]
    fn plays_every_sample_and_pauses_where_it_was_heard() {
        let (mut p, mut s) = Player::pair(mixer(RATE as usize));
        assert!(run(&mut p, &mut s, 3).iter().all(|v| *v == 0.0));
        p.play();
        let x = run(&mut p, &mut s, 20);
        for (i, v) in x.iter().enumerate().skip(300) {
            assert!((v - i as f32 * 1e-6).abs() < 1e-6, "{i}: {v}");
        }
        p.pause();
        assert_eq!(p.next, 9600);
        let x = run(&mut p, &mut s, 5);
        assert!(x[600..].iter().all(|v| *v == 0.0), "a folga foi descartada");
        p.play();
        let x = run(&mut p, &mut s, 2);
        assert!((x[700] - 0.0103).abs() < 2e-6, "{}", x[700]);
    }

    #[test]
    fn seeks_ends_and_starts_over() {
        let (mut p, mut s) = Player::pair(mixer(RATE as usize));
        p.play();
        run(&mut p, &mut s, 5);
        p.seek(0.9);
        let x = run(&mut p, &mut s, 4);
        assert!((x[1400] - 0.0441).abs() < 0.0006, "{}", x[1400]);
        run(&mut p, &mut s, 30);
        assert!(p.ended() && !p.playing());
        assert!((p.step(0.0) - 1.0).abs() < 1e-9);
        p.play();
        assert!(p.playing() && p.next == 0);
    }

    #[test]
    fn the_gain_only_counts_with_the_effects() {
        let mut m = mixer(8 * BLOCK);
        m.levels.music = 0.0;
        m.levels.voice = 1.0;
        let mut out = [0.0; 2 * BLOCK];
        m.render(0, &mut out);
        m.render(BLOCK as u64, &mut out);
        assert!((out[100] - 0.25).abs() < 1e-6);
        m.levels.effects = true;
        m.set_effects(Settings {
            reverb: 0,
            compression: 0,
            low_cut: false,
            ..Settings::default()
        });
        for k in 2..6 {
            m.render(k * BLOCK as u64, &mut out);
        }
        // 12 dB de ganho passariam do máximo: o limitador da voz segura em 0,9.
        assert!((out[100] - 0.9).abs() < 0.01, "{}", out[100]);
    }
}
