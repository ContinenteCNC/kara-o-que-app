//! Uma gravação aberta para ouvir: uma thread mistura e toca; a interface pede retratos.

use crate::api::recordings::{PlaybackView, VoiceSettings, export_folder, voice_settings};
use crate::api::settings::{Toggle, curve_gap};
use crate::api::stage::{Frame, OriginalVoice, SongView};
use crate::api::{AppError, Problem};
use crate::data::{data, lock};
use crate::original::Original;
use crate::stage::{line_scores, sheet, waves};
use crate::tracks::{self, Job};
use koq_audio::engine::AudioError;
use koq_audio::playback::{BLOCK, Levels, Mixer, Output, Player, Playing, Tracks};
use koq_core::pitch::{self, Yin};
use koq_core::score::Scorer;
use koq_core::ultrastar::Song;
use koq_media::export::Writer;
use koq_store::recordings::{FileState, Recording, safe_name};
use std::path::{Path, PathBuf};
use std::sync::mpsc::{Receiver, RecvTimeoutError, Sender, channel};
use std::sync::{Arc, Mutex, OnceLock};
use std::thread::JoinHandle;
use std::time::{Duration, Instant};

const POLL: Duration = Duration::from_millis(15);
/// Pontos da curva por segundo, como no canto.
const FPS: f64 = 60.0;
/// Entre dois retratos da thread, o ponto só é estimado até aqui (s).
const MAX_GUESS: f64 = 0.1;
/// Ganho total da voz (dB): de -30 (mais baixa) a +30.
const MAX_GAIN: i32 = 30;

enum Order {
    Play,
    Pause,
    Seek(f64),
    Levels(Levels),
    Voice(Levels, koq_core::fx::Settings),
}

#[derive(Clone, Copy)]
struct Heard {
    at: Instant,
    t: f64,
    playing: bool,
    ended: bool,
    lost: bool,
}

/// Curva e acertos da gravação inteira.
struct Analysis {
    curve: Vec<(f32, f32)>,
    hits: Vec<[f32; 3]>,
    lines: Vec<f32>,
}

struct Chosen {
    levels: Levels,
    voice: VoiceSettings,
}

pub struct Session {
    recording: Recording,
    /// Já no tom e no andamento em que foi cantada.
    song: Song,
    tone: i32,
    /// % do andamento original.
    speed: u32,
    singer: Option<i64>,
    song_gain: i32,
    tracks: Tracks,
    rate: u32,
    output: String,
    fallback: bool,
    heard: Arc<Mutex<Heard>>,
    choice: Mutex<Chosen>,
    analysis: OnceLock<Analysis>,
    original: Original,
    /// Ganho de "volume igual" da música e da voz original (dB).
    gain_db: f64,
    orders: Mutex<Option<Sender<Order>>>,
    thread: Mutex<Option<JoinHandle<()>>>,
}

fn audio_problem(e: AudioError) -> AppError {
    match e {
        AudioError::NoOutput(_) => Problem::NoOutput.into(),
        e => Problem::AudioDevice.with(format!("{e:?}")),
    }
}

fn total_gain(voice: &VoiceSettings, song_gain: i32) -> f32 {
    (voice.gain + song_gain).clamp(-MAX_GAIN, MAX_GAIN) as f32
}

impl Session {
    pub fn open(json: &Path) -> Result<Self, AppError> {
        let recording = Recording::open(json)?;
        let m = &recording.meta;
        if !recording.flac.is_file() {
            return Err(Problem::VoiceMissing.into());
        }
        let bytes = std::fs::read(&m.song_txt).map_err(|_| Problem::BrokenSong)?;
        let mut song = Song::parse(&bytes).map_err(|_| Problem::BrokenSong)?;
        let music = m.instrumental.as_ref().or(m.mix.as_ref());
        let music = music.filter(|f| f.path.is_file());
        let music = &music.ok_or(Problem::MusicMissing)?.path;
        let vocal = m.vocals_original.as_ref().map(|v| &*v.path);
        let vocal = vocal.filter(|p| p.is_file());
        let tone = m.transpose.unwrap_or(0);
        let speed = m
            .speed
            .map_or(koq_media::tone::NORMAL, koq_media::tone::clamp_speed);
        song.transpose(tone);
        song.retime(speed);

        let voice = voice_settings()?;
        let (wanted, singer, song_gain, volumes) = {
            let d = data()?;
            let name = m.user.as_deref();
            let user = name.map(|n| d.db.find_user(n)).transpose()?.flatten();
            let singer = user.map(|u| u.id);
            let volume = |key, default: f64| {
                let v: f64 = d.config.get("start", key).unwrap_or(default);
                v.clamp(0.0, 1.0) as f32
            };
            let volumes = [
                volume("review_voice", 1.0),
                volume("review_instrumental", 1.0),
                volume("review_vocal", 0.0),
            ];
            let wanted: Option<String> = d.config.get("audio", "output");
            let song_gain = d.db.song_gain(singer, &m.song_txt)? as i32;
            (wanted, singer, song_gain, volumes)
        };
        let mut fallback = false;
        let output = match Output::find(wanted.as_deref()) {
            Err(AudioError::NoOutput(Some(_))) => {
                fallback = true;
                Output::find(None)
            }
            found => found,
        };
        let output = output.map_err(audio_problem)?;
        let rate = output.rate;
        let loaded = tracks::load_song(music, vocal, tone, speed, rate)?;
        let gain_db = loaded.gain_db;
        let tracks = Tracks {
            voice: Arc::new(tracks::load_voice(&recording.flac, rate)?),
            music: loaded.music,
            vocal: loaded.vocal,
        };
        let levels = Levels {
            voice: volumes[0],
            music: volumes[1],
            vocal: tracks.vocal.as_ref().map_or(0.0, |_| volumes[2]),
            effects: voice.enabled,
            gain_db: total_gain(&voice, song_gain),
        };
        let mixer = Mixer::new(tracks.clone(), rate, levels, voice.chain());
        let heard = Arc::new(Mutex::new(Heard {
            at: Instant::now(),
            t: 0.0,
            playing: false,
            ended: false,
            lost: false,
        }));
        let name = output.name.clone();
        let (orders, inbox) = channel();
        let (ready, opened) = channel();
        let shown = heard.clone();
        // O stream nasce e morre na mesma thread.
        let thread = std::thread::spawn(move || match output.open(mixer) {
            Ok((player, playing)) => {
                if ready.send(Ok(())).is_ok() {
                    run(player, &playing, &inbox, &shown);
                }
            }
            Err(e) => drop(ready.send(Err(audio_problem(e)))),
        });
        let stopped = |_| Err(Problem::AudioDevice.with("a thread do áudio parou"));
        opened.recv().unwrap_or_else(stopped)?;
        Ok(Self {
            song,
            tone,
            speed,
            singer,
            song_gain,
            tracks,
            rate,
            output: name,
            fallback,
            heard,
            choice: Mutex::new(Chosen { levels, voice }),
            analysis: OnceLock::new(),
            original: Original::default(),
            gain_db,
            orders: Mutex::new(Some(orders)),
            thread: Mutex::new(Some(thread)),
            recording,
        })
    }

    pub fn view(&self) -> Result<PlaybackView, AppError> {
        let m = &self.recording.meta;
        let (notes, lines) = sheet(&self.song, 0);
        let (low, high) = self.song.range().unwrap_or((0, 12));
        let (show_original, green_hits, curve_gap) = {
            let c = &data()?.config;
            (
                Toggle::ShowOriginal.read(c),
                Toggle::GreenHits.read(c),
                curve_gap(c),
            )
        };
        let voice = &self.tracks.voice;
        let voice: Vec<f32> = voice.iter().flat_map(|v| [*v, *v]).collect();
        let [wave, voice_wave] = waves([&self.tracks.music.samples, &voice]);
        let choice = lock(&self.choice);
        let song = SongView {
            artist: m.artist.clone(),
            title: m.title.clone(),
            seconds: self.tracks.music.frames() as f64 / f64::from(self.rate),
            bpm: 0.0,
            notes,
            lines,
            low,
            high,
            golden: 0,
            tone: self.tone,
            speed: self.speed,
            can_change_tone: false,
            wave,
            voice_wave,
            show_original,
            show_needle: false,
            exercise: koq_core::scale::is_exercise(&self.song),
            guest: false,
            green_hits,
            curve_gap,
            monitor: false,
            monitor_db: 0.0,
            voice_file: None,
            gate_db: 0.0,
            threshold: 0.0,
            tolerance: koq_core::score::TOLERANCE,
            window: koq_core::pitch::WINDOW as u32,
            analyses: koq_audio::live::FPS,
            min_hz: koq_core::pitch::MIN_HZ,
            max_hz: koq_core::pitch::MAX_HZ,
            any_octave: true,
            has_vocal: self.tracks.vocal.is_some(),
            music_volume: choice.levels.music.into(),
            vocal_volume: choice.levels.vocal.into(),
            record: false,
            best: None,
            microphone: String::new(),
            output: self.output.clone(),
            fallback: self.fallback,
            recordings_to_delete: 0,
            recordings_max_mb: 0.0,
        };
        let music = m.instrumental.as_ref().or(m.mix.as_ref());
        Ok(PlaybackView {
            song,
            singer: m.user.clone(),
            started_at: m.started_at.clone(),
            points: m.points(),
            voice: choice.voice,
            song_gain: self.song_gain,
            voice_volume: choice.levels.voice.into(),
            music_changed: music.is_some_and(|f| f.check() == FileState::Changed),
        })
    }

    fn send(&self, order: Order) {
        if let Some(tx) = &*lock(&self.orders) {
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

    pub fn set_volumes(&self, voice: f32, music: f32, vocal: f32) {
        let mut c = lock(&self.choice);
        (c.levels.voice, c.levels.music, c.levels.vocal) = (voice, music, vocal);
        self.send(Order::Levels(c.levels));
    }

    pub fn set_voice(&self, voice: VoiceSettings, song_gain: i32) {
        let mut c = lock(&self.choice);
        c.voice = voice;
        c.levels.effects = voice.enabled;
        c.levels.gain_db = total_gain(&voice, song_gain);
        self.send(Order::Voice(c.levels, voice.chain()));
    }

    pub fn save_song_gain(&self, db: i32) -> Result<(), AppError> {
        let txt = &self.recording.meta.song_txt;
        Ok(data()?.db.set_song_gain(self.singer, txt, i64::from(db))?)
    }

    pub fn original(&self) -> Option<OriginalVoice> {
        let m = &self.recording.meta;
        let vocal = &m.vocals_original.as_ref()?.path;
        let any_octave = m.fold_octave.unwrap_or(true);
        self.original.voice(
            vocal,
            &self.song,
            self.tone,
            self.speed,
            any_octave,
            self.gain_db,
        )
    }

    pub fn analyze(&self) {
        self.analysis.get_or_init(|| self.curve());
    }

    fn curve(&self) -> Analysis {
        let m = &self.recording.meta;
        let default = koq_audio::live::Settings::default();
        let (gate, threshold) = data().map_or((None, None), |d| {
            (d.config.get("mic", "gate_db"), d.config.get("mic", "yin"))
        });
        let gate = gate.map_or(default.gate, |db: f64| 10f64.powf(db / 20.0));
        let threshold = threshold.unwrap_or(default.threshold);
        // O arquivo descontou uma latência; a nota, o atraso que valia ao cantar.
        let late = m.mic_delay_ms.unwrap_or(m.latency_applied_ms) - m.latency_applied_ms;
        let rate = f64::from(self.rate);
        let mut scorer = Scorer::new(&self.song, m.fold_octave.unwrap_or(true));
        let mut yin = Yin::new(self.rate, pitch::WINDOW);
        let mut window = vec![0.0; pitch::WINDOW];
        let voice = &self.tracks.voice;
        let mut curve = Vec::new();
        for i in 0..(voice.len() as f64 / rate * FPS) as usize {
            let end = (i as f64 / FPS * rate) as usize;
            let Some(from) = end.checked_sub(pitch::WINDOW) else {
                continue;
            };
            for (w, v) in window.iter_mut().zip(&voice[from..end]) {
                *w = f64::from(*v);
            }
            let hz = (pitch::rms(&window) > gate)
                .then(|| yin.detect(&window, threshold).hz)
                .flatten();
            let t = i as f64 / FPS - late / 1000.0;
            let f = scorer.frame(t, hz);
            curve.push((t as f32, f.pitch.map_or(f32::NAN, |p| p as f32)));
        }
        let hits = scorer.hits().flat_map(|(note, parts)| {
            let part = move |p: &(f64, f64)| [note as f32, p.0 as f32, p.1 as f32];
            parts.iter().map(part)
        });
        Analysis {
            lines: line_scores(&self.song, &scorer),
            hits: hits.collect(),
            curve,
        }
    }

    pub fn frame(&self, before: f64, after: f64) -> Frame {
        let h = *lock(&self.heard);
        let since = h.at.elapsed().as_secs_f64().min(MAX_GUESS);
        let t = if h.playing { h.t + since } else { h.t };
        let (from, to) = ((t - before) as f32, (t + after) as f32);
        let (mut curve_t, mut curve_pitch, mut hits) = (Vec::new(), Vec::new(), Vec::new());
        if let Some(a) = self.analysis.get() {
            let first = a.curve.partition_point(|p| p.0 < from);
            let last = a.curve.partition_point(|p| p.0 <= to);
            (curve_t, curve_pitch) = a.curve[first..last].iter().copied().unzip();
            let seen = |h: &&[f32; 3]| h[2] > from && h[1] < to;
            hits = a.hits.iter().filter(seen).flatten().copied().collect();
        }
        Frame {
            t,
            playing: h.playing,
            ended: h.ended,
            sung_all: false,
            lost: h.lost,
            recording: false,
            record_failed: false,
            points: 0,
            golden: 0,
            jumps: 0,
            level_db: 0.0,
            clipping: false,
            cmin: f64::NAN,
            hz: None,
            curve_t,
            curve_pitch,
            hits,
            line: None,
            line_points: 0,
            line_precision: 0.0,
            lines: self.analysis.get().map_or(Vec::new(), |a| a.lines.clone()),
        }
    }

    /// A mistura que se ouve, do começo ao fim. O que foi pedido e está mudo entra em 100%.
    pub fn export(&self, with_music: bool, mp3: bool, suffix: &str) -> Result<PathBuf, AppError> {
        let job = Job::start();
        let wrong = |e: String| Problem::ExportFailed.with(e);
        let folder = export_folder()?;
        std::fs::create_dir_all(&folder).map_err(|e| wrong(e.to_string()))?;
        let (mut levels, voice) = {
            let c = lock(&self.choice);
            (c.levels, c.voice)
        };
        let heard = |v: f32| if v > 0.0 && with_music { v } else { 1.0 };
        levels.voice = heard(levels.voice);
        levels.music = if with_music { heard(levels.music) } else { 0.0 };
        levels.vocal = 0.0;
        let path = free_path(
            &folder,
            &self.file_name(suffix),
            if mp3 { "mp3" } else { "wav" },
        );
        // Só ganha o nome certo quando termina.
        let part = path.with_extension("parcial");
        let write = || -> Result<(), AppError> {
            let file = if mp3 {
                Writer::mp3(&part, self.rate)
            } else {
                Writer::wav(&part, self.rate)
            };
            let mut file = file.map_err(wrong)?;
            let mut mixer = Mixer::new(self.tracks.clone(), self.rate, levels, voice.chain());
            let total = mixer.frames_with_echo();
            let mut block = [0.0; 2 * BLOCK];
            for at in (0..total).step_by(BLOCK) {
                if job.cancelled() {
                    return Err(Problem::Cancelled.into());
                }
                mixer.render(at, &mut block);
                file.write(&block).map_err(wrong)?;
                job.at(at as f64 / total as f64);
            }
            file.finish().map_err(wrong)?;
            std::fs::rename(&part, &path).map_err(|e| wrong(e.to_string()))
        };
        let result = write();
        if result.is_err() {
            let _ = std::fs::remove_file(&part);
        }
        result.map(|()| path)
    }

    fn file_name(&self, suffix: &str) -> String {
        let m = &self.recording.meta;
        let when = m.started_at.replace('T', " ").replace(':', "-");
        let parts = [&*m.artist, &m.title, m.user.as_deref().unwrap_or(""), &when];
        let parts = parts.into_iter().filter(|p| !p.is_empty());
        let name: Vec<String> = parts.map(safe_name).collect();
        format!("{} ({})", name.join(" - "), safe_name(suffix))
    }

    pub fn close(&self) {
        lock(&self.orders).take();
        if let Some(t) = lock(&self.thread).take() {
            let _ = t.join();
        }
    }
}

impl Drop for Session {
    fn drop(&mut self) {
        self.close();
    }
}

/// Nunca grava por cima de uma exportação anterior.
fn free_path(folder: &Path, name: &str, extension: &str) -> PathBuf {
    let mut path = folder.join(format!("{name}.{extension}"));
    let mut n = 1;
    while path.exists() {
        n += 1;
        path = folder.join(format!("{name} {n}.{extension}"));
    }
    path
}

fn run(mut player: Player, output: &Playing, inbox: &Receiver<Order>, heard: &Mutex<Heard>) {
    let mut wait = POLL;
    loop {
        match inbox.recv_timeout(wait) {
            Ok(order) => {
                match order {
                    Order::Play => player.play(),
                    Order::Pause => player.pause(),
                    Order::Seek(t) => player.seek(t),
                    Order::Levels(l) => player.mixer.levels = l,
                    Order::Voice(l, s) => {
                        player.mixer.levels = l;
                        player.mixer.set_effects(s);
                    }
                }
                // Atende tudo o que já chegou antes de misturar.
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
        let t = player.step(output.latency_s());
        *lock(heard) = Heard {
            at: Instant::now(),
            t,
            playing: player.playing(),
            ended: player.ended(),
            lost,
        };
    }
}
