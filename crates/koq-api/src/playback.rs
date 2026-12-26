//! Uma gravação aberta para ouvir: uma thread mistura e toca; a interface pede retratos.

use crate::api::recordings::{PlaybackView, VoiceSettings, export_folder, voice_settings};
use crate::api::settings::{Difficulty, Toggle, curve_gap, gauge_scale};
use crate::api::share::{SharedSession, heard_files};
use crate::api::stage::{Frame, OriginalVoice, SongView};
use crate::api::{AppError, Problem};
use crate::data::{data, lock};
use crate::original::Original;
use crate::stage::{line_scores, sheet, waves};
use crate::tracks::{self, Job, Loaded};
use koq_audio::engine::AudioError;
use koq_audio::output::Track;
use koq_audio::playback::{BLOCK, Levels, Mixer, Output, Player, Playing, Tracks};
use koq_core::momentum::{Mode, Momentum, Rules};
use koq_core::pitch::{self, Yin};
use koq_core::score::Scorer;
use koq_core::summary::song_from_chart;
use koq_core::ultrastar::Song;
use koq_media::export::Writer;
use koq_media::loudness;
use koq_media::video::{Shape, VideoWriter};
use koq_store::curve::SungCurve;
use koq_store::recordings::{self, FileMark, FileState, Meta, Recording, safe_name, start_of};
use koq_store::songs::Files;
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
    /// A nota até cada ponto da curva.
    points: Vec<u32>,
    hits: Vec<[f32; 3]>,
    lines: Vec<f32>,
    /// O embalo a partir do fim de cada caixa (s).
    momentum: Vec<(f64, Momentum)>,
}

struct Chosen {
    levels: Levels,
    voice: VoiceSettings,
}

pub struct Session {
    meta: Meta,
    /// A curva medida ao vivo, na sessão de outra pessoa. `None` = analisa a gravação.
    sung: Option<Vec<(f64, Option<f64>)>>,
    /// A curva medida ao vivo, de uma gravação daqui (desde a 0.20): o embalo sai dela, igual ao de quando foi cantada.
    live: Option<Vec<(f64, Option<f64>)>>,
    /// A dificuldade em que foi cantada.
    mode: Mode,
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
        let live = recording.curve().map(|c| c.points);
        let m = recording.meta;
        if !recording.flac.is_file() {
            return Err(Problem::VoiceMissing.into());
        }
        let bytes = std::fs::read(&m.song_txt).map_err(|_| Problem::BrokenSong)?;
        let mut song = Song::parse(&bytes).map_err(|_| Problem::BrokenSong)?;
        let tone = m.transpose.unwrap_or(0);
        let speed = m
            .speed
            .map_or(koq_media::tone::NORMAL, koq_media::tone::clamp_speed);
        song.transpose(tone);
        song.retime(speed);
        let music = m.instrumental.as_ref().or(m.mix.as_ref());
        if !music.is_some_and(|f| f.path.is_file()) {
            return Err(Problem::MusicMissing.into());
        }
        Self::start(m, song, &recording.flac, None, live, 0.0)
    }

    /// Uma gravação cuja música saiu do lugar. `txt` = a mesma música neste PC; `None` = só a voz, com as notas se a
    /// gravação as guardou.
    pub fn open_lost(json: &Path, txt: Option<&Path>) -> Result<Self, AppError> {
        let mut r = Recording::open(json)?;
        if !r.flac.is_file() {
            return Err(Problem::VoiceMissing.into());
        }
        let speed = (r.meta.speed).map_or(koq_media::tone::NORMAL, koq_media::tone::clamp_speed);
        let recipe = r.meta.recipe.clone();
        let mut late = 0.0;
        let mut song = if let Some(txt) = txt {
            let bytes = std::fs::read(txt).map_err(|_| Problem::BrokenSong)?;
            let song = Song::parse(&bytes).map_err(|_| Problem::BrokenSong)?;
            if !r.relink(txt, &song)? {
                return Err(Problem::MusicMissing.into());
            }
            // Outra cópia pode começar noutro ponto (outro `#GAP`).
            late = recipe.map_or(0.0, |r| start_of(&song) - r.start_s);
            let ours = {
                let d = data()?;
                recordings::is_ours(json, &d.config, &d.dir)
            };
            // Da próxima vez ela já abre sozinha. As do 1.x são só lidas.
            if late.abs() < 0.001 && ours {
                let _ = r.save_meta();
            }
            song
        } else {
            let m = &mut r.meta;
            (m.instrumental, m.vocals_original, m.mix) = (None, None, None);
            recipe
                .and_then(|r| song_from_chart(&r.chart, r.start_s, &m.artist, &m.title))
                .unwrap_or(Song {
                    header: std::collections::BTreeMap::new(),
                    notes: Vec::new(),
                    lines: Vec::new(),
                    warnings: Vec::new(),
                })
        };
        song.transpose(r.meta.transpose.unwrap_or(0));
        song.retime(speed);
        let late = late * f64::from(koq_media::tone::NORMAL) / f64::from(speed);
        let live = r.curve().map(|mut c| {
            c.points.iter_mut().for_each(|p| p.0 += late);
            c.points
        });
        Self::start(r.meta, song, &r.flac, None, live, late)
    }

    /// A sessão de outra pessoa, com a curva e a nota originais. `txt` = a mesma música neste PC; `None` = só a voz.
    pub fn open_shared(shared: &SharedSession, txt: Option<&Path>) -> Result<Self, AppError> {
        let [voice, curve] = heard_files(shared.score)?;
        let curve = std::fs::read(curve).map_err(|_| Problem::VoiceMissing)?;
        let mut curve = SungCurve::from_bytes(&curve).ok_or(Problem::VoiceMissing)?;
        if !voice.is_file() {
            return Err(Problem::VoiceMissing.into());
        }
        let mut meta = Meta {
            user: Some(shared.username.clone()),
            started_at: shared.sung_at.clone(),
            score: Some(shared.points),
            fold_octave: Some(curve.any_octave),
            gauge_mode: Some(curve.mode.code()),
            artist: shared.artist.clone(),
            title: shared.title.clone(),
            ..Meta::default()
        };
        let song = if let Some(txt) = txt {
            let bytes = std::fs::read(txt).map_err(|_| Problem::BrokenSong)?;
            let song = Song::parse(&bytes).map_err(|_| Problem::BrokenSong)?;
            let files = Files::of(txt, &song);
            let (music, vocal) = files.playable().ok_or(Problem::MusicMissing)?;
            meta.song_txt = txt.to_owned();
            meta.instrumental = Some(FileMark::of(music)?);
            meta.vocals_original = vocal.map(FileMark::of).transpose()?;
            song
        } else {
            let (artist, title) = (&shared.artist, &shared.title);
            song_from_chart(&shared.chart, curve.start_s, artist, title)
                .ok_or(Problem::BrokenSong)?
        };
        // As mesmas notas, mas a cópia daqui pode começar noutro ponto (outro `#GAP`).
        let late = start_of(&song) - curve.start_s;
        curve.points.iter_mut().for_each(|p| p.0 += late);
        let points = curve.points;
        Self::start(meta, song, &voice, Some(points), None, late)
    }

    /// `song` já no tom e no andamento de `meta`. Sem arquivo de música em `meta`, toca só a voz.
    /// `shared` = a curva medida ao vivo, na sessão de outra pessoa (já no tempo da música daqui). `late` = quanto a voz
    /// anda (s). `live` = a curva medida ao vivo de uma gravação daqui.
    fn start(
        meta: Meta,
        song: Song,
        voice_file: &Path,
        shared: Option<Vec<(f64, Option<f64>)>>,
        live: Option<Vec<(f64, Option<f64>)>>,
        late: f64,
    ) -> Result<Self, AppError> {
        let m = &meta;
        let tone = m.transpose.unwrap_or(0);
        let speed = m
            .speed
            .map_or(koq_media::tone::NORMAL, koq_media::tone::clamp_speed);
        let music = m.instrumental.as_ref().or(m.mix.as_ref());
        let music = music.map(|f| &*f.path);
        let vocal = m.vocals_original.as_ref().map(|v| &*v.path);
        let vocal = vocal.filter(|p| p.is_file());

        let mut voice = voice_settings()?;
        // Os ajustes salvos são para a voz de quem usa este PC.
        voice.enabled &= shared.is_none();
        let (wanted, singer, song_gain, volumes) = {
            let d = data()?;
            let name = m.user.as_deref().filter(|_| shared.is_none());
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
            let song_gain = if shared.is_none() {
                d.db.song_gain(singer, &m.song_txt)? as i32
            } else {
                0
            };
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
        let mut sung = tracks::load_voice(voice_file, rate)?;
        sung = moved(sung, (late * f64::from(rate)).round() as i64);
        if shared.is_some() {
            same_volume(&mut sung, rate);
        }
        let loaded = match music {
            Some(music) => tracks::load_song(music, vocal, tone, speed, rate)?,
            None => Loaded {
                music: Arc::new(Track {
                    samples: vec![0.0; 2 * sung.len()],
                }),
                vocal: None,
                gain_db: 0.0,
            },
        };
        let gain_db = loaded.gain_db;
        let tracks = Tracks {
            voice: Arc::new(sung),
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
            sung: shared,
            live,
            mode: meta
                .gauge_mode
                .and_then(Mode::from_code)
                .unwrap_or_default(),
            meta,
        })
    }

    pub fn view(&self) -> Result<PlaybackView, AppError> {
        let m = &self.meta;
        let (notes, lines) = sheet(&self.song, 0);
        let (low, high) = self.song.range().unwrap_or((0, 12));
        let (show_original, green_hits, curve_gap, show_momentum, gauge_scale) = {
            let c = &data()?.config;
            (
                Toggle::ShowOriginal.read(c),
                Toggle::GreenHits.read(c),
                curve_gap(c),
                Toggle::ShowMomentum.read(c),
                gauge_scale(c),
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
            // Sem as notas (só a voz) não há o que contar.
            show_momentum: show_momentum && self.song.notes.iter().any(|n| n.kind.pitched()),
            gauge_scale,
            difficulty: Difficulty::of(self.mode.level),
            momentum_steps: self.mode.rules().steps.to_vec(),
            cover_steps: self.mode.rules().cover.to_vec(),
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
            swift_f0: false,
            compare: false,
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
            voice_only: music.is_none(),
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
        if self.sung.is_some() {
            return Ok(());
        }
        let txt = &self.meta.song_txt;
        Ok(data()?.db.set_song_gain(self.singer, txt, i64::from(db))?)
    }

    pub fn original(&self) -> Option<OriginalVoice> {
        let m = &self.meta;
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
        let m = &self.meta;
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
        if let Some(points) = &self.sung {
            return replay(&self.song, scorer, points, self.mode.rules());
        }
        let mut yin = Yin::new(self.rate, pitch::WINDOW);
        let mut window = vec![0.0; pitch::WINDOW];
        let voice = &self.tracks.voice;
        let (mut curve, mut points) = (Vec::new(), Vec::new());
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
            points.push(scorer.score().points);
        }
        let rules = self.mode.rules();
        let momentum = if let Some(live) = &self.live {
            let mut scorer = Scorer::new(&self.song, m.fold_octave.unwrap_or(true));
            for (t, pitch) in live {
                scorer.frame(*t, pitch.map(pitch::hz));
            }
            gauges(&self.song, &scorer, rules)
        } else {
            gauges(&self.song, &scorer, rules)
        };
        analysis(&self.song, &scorer, curve, points, momentum)
    }

    pub fn frame(&self, before: f64, after: f64) -> Frame {
        let h = *lock(&self.heard);
        let since = h.at.elapsed().as_secs_f64().min(MAX_GUESS);
        let t = if h.playing { h.t + since } else { h.t };
        Frame {
            playing: h.playing,
            ended: h.ended,
            lost: h.lost,
            ..self.frame_at(t, before, after)
        }
    }

    /// O retrato de um instante qualquer, como se tocasse.
    fn frame_at(&self, t: f64, before: f64, after: f64) -> Frame {
        let (from, to) = ((t - before) as f32, (t + after) as f32);
        let (mut curve_t, mut curve_pitch, mut hits) = (Vec::new(), Vec::new(), Vec::new());
        if let Some(a) = self.analysis.get() {
            let first = a.curve.partition_point(|p| p.0 < from);
            let last = a.curve.partition_point(|p| p.0 <= to);
            (curve_t, curve_pitch) = a.curve[first..last].iter().copied().unzip();
            let seen = |h: &&[f32; 3]| h[2] > from && h[1] < to;
            hits = a.hits.iter().filter(seen).flatten().copied().collect();
        }
        let momentum = self
            .analysis
            .get()
            .map_or(Momentum::default(), |a| momentum_at(&a.momentum, t));
        Frame {
            t,
            playing: true,
            ended: false,
            sung_all: false,
            lost: false,
            recording: false,
            record_failed: false,
            points: 0,
            golden: 0,
            momentum: momentum.count,
            cover: momentum.cover.unwrap_or(f64::NAN),
            jumps: 0,
            level_db: 0.0,
            clipping: false,
            cmin: f64::NAN,
            hz: None,
            curve_t,
            curve_pitch,
            rival_t: Vec::new(),
            rival_pitch: Vec::new(),
            rival_hits: Vec::new(),
            rival_points: 0,
            hits,
            line: None,
            line_points: 0,
            line_precision: 0.0,
            lines: self.analysis.get().map_or(Vec::new(), |a| a.lines.clone()),
        }
    }

    /// [`Session::frame_at`] com a nota até ali, para o vídeo. Ela chega ao fim igual à que foi salva: a recontada
    /// pelo arquivo difere um pouco da contada ao vivo.
    pub fn scene(&self, t: f64, before: f64, after: f64) -> Frame {
        let points = self.analysis.get().map_or(0, |a| {
            let seen = a.curve.partition_point(|p| f64::from(p.0) <= t);
            let at = |i: usize| i.checked_sub(1).and_then(|i| a.points.get(i)).copied();
            let now = at(seen).unwrap_or(0);
            let (counted, saved) = (at(a.points.len()).unwrap_or(0), self.meta.points());
            running_points(now, counted, saved)
        });
        let mut frame = self.frame_at(t, before, after);
        until_now(&self.song, t, &mut frame.hits, &mut frame.lines);
        Frame { points, ..frame }
    }

    /// Como se ouve agora. O que foi pedido e está mudo entra em 100%.
    fn chosen(&self, with_music: bool) -> (Levels, VoiceSettings) {
        let c = lock(&self.choice);
        let mut levels = c.levels;
        let heard = |v: f32| if v > 0.0 && with_music { v } else { 1.0 };
        levels.voice = heard(levels.voice);
        levels.music = if with_music { heard(levels.music) } else { 0.0 };
        levels.vocal = 0.0;
        (levels, c.voice)
    }

    /// Mistura a música inteira, com o fim do eco, e entrega em blocos. Devolve quantas amostras saíram.
    fn mix(
        &self,
        job: &Job,
        (levels, voice): (Levels, VoiceSettings),
        mut write: impl FnMut(&[f32]) -> Result<(), String>,
    ) -> Result<u64, AppError> {
        let mut mixer = Mixer::new(self.tracks.clone(), self.rate, levels, voice.chain());
        let total = mixer.frames_with_echo();
        let mut block = [0.0; 2 * BLOCK];
        for at in (0..total).step_by(BLOCK) {
            if job.cancelled() {
                return Err(Problem::Cancelled.into());
            }
            mixer.render(at, &mut block);
            write(&block).map_err(|e| Problem::ExportFailed.with(e))?;
            job.at(at as f64 / total as f64);
        }
        Ok(total)
    }

    /// Onde fica um arquivo novo: `(definitivo, provisório)`. Ele só ganha o nome certo quando termina.
    fn new_file(&self, suffix: &str, extension: &str) -> Result<(PathBuf, PathBuf), AppError> {
        // A pessoa deixou ouvir, não copiar.
        if self.sung.is_some() {
            return Err(Problem::ExportFailed.into());
        }
        let folder = export_folder()?;
        let wrong = |e: std::io::Error| Problem::ExportFailed.with(e.to_string());
        std::fs::create_dir_all(&folder).map_err(wrong)?;
        let path = free_path(&folder, &self.file_name(suffix), extension);
        let part = path.with_extension("parcial");
        Ok((path, part))
    }

    /// A mistura que se ouve, do começo ao fim.
    pub fn export(&self, with_music: bool, mp3: bool, suffix: &str) -> Result<PathBuf, AppError> {
        let (path, part) = self.new_file(suffix, if mp3 { "mp3" } else { "wav" })?;
        let job = Job::start();
        let wrong = |e: String| Problem::ExportFailed.with(e);
        let write = || -> Result<(), AppError> {
            let file = if mp3 {
                Writer::mp3(&part, self.rate)
            } else {
                Writer::wav(&part, self.rate)
            };
            let mut file = file.map_err(wrong)?;
            self.mix(&job, self.chosen(with_music), |x| file.write(x))?;
            file.finish().map_err(wrong)?;
            std::fs::rename(&part, &path).map_err(|e| wrong(e.to_string()))
        };
        let result = write();
        if result.is_err() {
            let _ = std::fs::remove_file(&part);
        }
        result.map(|()| path)
    }

    /// Mistura o som e deixa o ffmpeg à espera das imagens.
    pub fn video(&self, shape: Shape, suffix: &str) -> Result<VideoExport, AppError> {
        let ffmpeg = tracks::ffmpeg().ok_or(Problem::VideoToolMissing)?;
        let (path, part) = self.new_file(suffix, "mp4")?;
        let job = Job::start();
        self.analyze();
        let sound = part.with_extension("parcial.wav");
        let wrong = |e: String| Problem::ExportFailed.with(e);
        // Apaga os provisórios se algo der errado daqui em diante.
        let files = Unfinished { part, sound };
        let mut file = Writer::wav(&files.sound, self.rate).map_err(wrong)?;
        let mixed = self.mix(&job, self.chosen(true), |x| file.write(x))?;
        file.finish().map_err(wrong)?;
        let seconds = mixed as f64 / f64::from(self.rate);
        let writer =
            VideoWriter::start(&ffmpeg, &files.sound, &files.part, shape).map_err(wrong)?;
        Ok(VideoExport {
            frames: (seconds * f64::from(shape.fps)).ceil() as u32,
            path,
            work: Mutex::new(Some((writer, files))),
        })
    }

    fn file_name(&self, suffix: &str) -> String {
        let m = &self.meta;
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

/// Só o que já foi cantado: ao ouvir, os acertos aparecem também nas notas que ainda vêm.
fn until_now(song: &Song, t: f64, hits: &mut Vec<f32>, lines: &mut [f32]) {
    let now = t as f32;
    let all = hits.as_chunks::<3>().0.iter();
    *hits = all
        .filter(|h| h[1] < now)
        .flat_map(|h| [h[0], h[1], h[2].min(now)])
        .collect();
    for (line, precision) in song.lines.iter().zip(lines) {
        if song.notes[line.end - 1].end > t {
            *precision = f32::NAN;
        }
    }
}

/// A nota até agora, na medida da nota salva.
fn running_points(now: u32, counted: u32, saved: Option<i64>) -> u32 {
    match saved {
        Some(saved) if counted > 0 => {
            (f64::from(now) / f64::from(counted) * saved as f64).round() as u32
        }
        _ => now,
    }
}

/// Arquivos provisórios de um vídeo: somem no fim, com ou sem sucesso.
struct Unfinished {
    part: PathBuf,
    sound: PathBuf,
}

impl Drop for Unfinished {
    fn drop(&mut self) {
        let _ = std::fs::remove_file(&self.part);
        let _ = std::fs::remove_file(&self.sound);
    }
}

/// Um vídeo à espera das imagens, que quem desenha é a interface.
pub struct VideoExport {
    pub frames: u32,
    path: PathBuf,
    /// O ffmpeg cai primeiro: só depois os arquivos dele podem ser apagados.
    work: Mutex<Option<(VideoWriter, Unfinished)>>,
}

impl VideoExport {
    pub fn frame(&self, rgba: &[u8]) -> Result<(), AppError> {
        let mut work = lock(&self.work);
        let (writer, _) = work.as_mut().ok_or(Problem::Cancelled)?;
        writer
            .frame(rgba)
            .map_err(|e| Problem::ExportFailed.with(e))
    }

    pub fn finish(&self) -> Result<PathBuf, AppError> {
        let (writer, files) = lock(&self.work).take().ok_or(Problem::Cancelled)?;
        let wrong = |e: String| Problem::ExportFailed.with(e);
        writer.finish().map_err(wrong)?;
        std::fs::rename(&files.part, &self.path).map_err(|e| wrong(e.to_string()))?;
        Ok(self.path.clone())
    }

    /// Para e apaga o que já tinha sido feito.
    pub fn cancel(&self) {
        drop(lock(&self.work).take());
    }
}

/// `voice` começando `by` amostras depois (antes, se negativo).
fn moved(mut voice: Vec<f32>, by: i64) -> Vec<f32> {
    let n = usize::try_from(by.unsigned_abs()).unwrap_or(usize::MAX);
    if by >= 0 {
        voice.splice(0..0, std::iter::repeat_n(0.0, n));
    } else {
        voice.drain(..n.min(voice.len()));
    }
    voice
}

/// Cada pessoa grava num volume: a voz dos outros toca no mesmo volume percebido das músicas.
fn same_volume(voice: &mut [f32], rate: u32) {
    let stereo: Vec<f32> = voice.iter().flat_map(|v| [*v, *v]).collect();
    let db = loudness::gain_db(loudness::measure(&stereo, rate));
    let gain = 10f64.powf(db / 20.0) as f32;
    voice.iter_mut().for_each(|v| *v *= gain);
}

/// O embalo a partir do fim de cada caixa.
fn gauges(song: &Song, scorer: &Scorer, rules: &Rules) -> Vec<(f64, Momentum)> {
    let boxes = song.notes.iter().filter(|n| n.kind.pitched());
    boxes
        .map(|n| (n.end, scorer.momentum(n.end, rules)))
        .collect()
}

fn analysis(
    song: &Song,
    scorer: &Scorer,
    curve: Vec<(f32, f32)>,
    points: Vec<u32>,
    momentum: Vec<(f64, Momentum)>,
) -> Analysis {
    let hits = scorer.hits().flat_map(|(note, parts)| {
        let part = move |p: &(f64, f64)| [note as f32, p.0 as f32, p.1 as f32];
        parts.iter().map(part)
    });
    Analysis {
        momentum,
        lines: line_scores(song, scorer),
        hits: hits.collect(),
        curve,
        points,
    }
}

/// O embalo num ponto da gravação: o da última caixa que já terminou.
fn momentum_at(all: &[(f64, Momentum)], t: f64) -> Momentum {
    let seen = all.partition_point(|m| m.0 <= t);
    seen.checked_sub(1)
        .map_or(Momentum::default(), |i| all[i].1)
}

/// A curva medida ao vivo, como está; os trechos acertados saem dela, com a mesma conta de quando foi cantada.
fn replay(
    song: &Song,
    mut scorer: Scorer,
    points: &[(f64, Option<f64>)],
    rules: &Rules,
) -> Analysis {
    let mut curve = Vec::with_capacity(points.len());
    let mut sums = Vec::with_capacity(points.len());
    for (t, pitch) in points {
        scorer.frame(*t, pitch.map(pitch::hz));
        curve.push((*t as f32, pitch.map_or(f32::NAN, |p| p as f32)));
        sums.push(scorer.score().points);
    }
    let momentum = gauges(song, &scorer, rules);
    analysis(song, &scorer, curve, sums, momentum)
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

#[cfg(test)]
mod tests {
    use super::*;
    use koq_core::momentum::Level;

    #[test]
    fn a_video_does_not_show_what_was_not_sung_yet() {
        // Duas frases: a primeira acaba em 1 s, a segunda em 3 s.
        let text = b"#BPM:15\n: 0 1 0 a\n- 1\n: 2 1 7 c\n";
        let song = Song::parse(text).unwrap();
        let hits = vec![0.0, 0.0, 0.9, 1.0, 2.1, 2.9];
        let seen = |t| {
            let (mut hits, mut lines) = (hits.clone(), [0.9, 0.8]);
            until_now(&song, t, &mut hits, &mut lines);
            (hits, lines.map(f32::is_nan))
        };
        assert_eq!(seen(0.5), (vec![0.0, 0.0, 0.5], [true, true]));
        assert_eq!(seen(1.5), (vec![0.0, 0.0, 0.9], [false, true]));
        assert_eq!(seen(2.5).0, [0.0, 0.0, 0.9, 1.0, 2.1, 2.5]);
        assert_eq!(seen(4.0), (hits.clone(), [false, false]));
    }

    #[test]
    fn the_points_in_a_video_end_at_the_saved_score() {
        assert_eq!(running_points(0, 6000, Some(6233)), 0);
        assert_eq!(running_points(3000, 6000, Some(6233)), 3117);
        assert_eq!(running_points(6000, 6000, Some(6233)), 6233);
        assert_eq!(running_points(3000, 6000, None), 3000);
        assert_eq!(running_points(0, 0, Some(10)), 0);
    }

    /// A curva que chega de outra pessoa (arredondada) dá os mesmos trechos acertados de quando foi cantada, também
    /// numa cópia da música que começa noutro ponto.
    #[test]
    fn a_shared_curve_shows_the_same_hits() {
        let text = |gap: u32| format!("#BPM:15\n#GAP:{gap}\n: 0 1 0 a\n* 1 1 4 b\n: 2 1 7 c\n");
        let sung = Song::parse(text(500).as_bytes()).unwrap();
        let mut live = Scorer::new(&sung, true);
        let mut points = Vec::new();
        for i in 0..240 {
            let t = f64::from(i) / 60.0;
            // Na segunda nota erra a primeira metade; no meio da terceira, para de cantar.
            let p = match t {
                t if t < 1.5 => Some(-12.2),
                t if t < 2.0 => Some(2.9),
                t if t < 2.5 => Some(4.3),
                t if t < 3.0 => Some(7.0),
                _ => None,
            };
            points.push((t, live.frame(t, p.map(pitch::hz)).pitch));
        }
        let sent = SungCurve {
            start_s: 0.5,
            any_octave: true,
            mode: Mode::now(Level::Hard),
            points,
        };
        let got = SungCurve::from_bytes(&sent.to_bytes()).unwrap();
        let here = Song::parse(text(1750).as_bytes()).unwrap();
        let late = here.notes[0].start - got.start_s;
        let points: Vec<_> = got.points.iter().map(|p| (p.0 + late, p.1)).collect();
        assert_eq!(got.mode.level, Level::Hard);
        let rules = got.mode.rules();
        let a = replay(&here, Scorer::new(&here, true), &points, rules);
        let want: Vec<[f32; 3]> = analysis(&sung, &live, Vec::new(), Vec::new(), Vec::new()).hits;
        assert_eq!(a.hits.len(), want.len());
        assert!(want.len() >= 3, "{want:?}");
        for (h, w) in a.hits.iter().zip(&want) {
            assert_eq!(h[0], w[0]);
            assert!((h[1] - 1.25 - w[1]).abs() < 0.001 && (h[2] - 1.25 - w[2]).abs() < 0.001);
        }
        assert_eq!(a.curve.len(), 240);
        // E o mesmo embalo em cada ponto; antes da primeira caixa acabar e depois de um pulo para trás, zero.
        for t in [3.4, 1.5, 2.6, 0.2, 9.0] {
            let live = live.momentum(t, rules);
            assert_eq!(momentum_at(&a.momentum, t + 1.25).count, live.count);
        }
        assert_eq!(momentum_at(&a.momentum, 9.0).count, 3);
        assert_eq!(momentum_at(&a.momentum, 0.1), Momentum::default());
        assert!((a.curve[0].0 - 1.25).abs() < 1e-6 && a.curve[239].1.is_nan());
    }

    #[test]
    fn the_voice_moves_with_the_song() {
        assert_eq!(moved(vec![1.0, 2.0, 3.0], 2), [0.0, 0.0, 1.0, 2.0, 3.0]);
        assert_eq!(moved(vec![1.0, 2.0, 3.0], -2), [3.0]);
        assert_eq!(moved(vec![1.0], -9), [0.0; 0]);
        let mut quiet: Vec<f32> = (0..96_000)
            .map(|i| 0.02 * (i as f32 * 0.13).sin())
            .collect();
        same_volume(&mut quiet, 48_000);
        let top = quiet.iter().fold(0.0f32, |m, v| m.max(*v));
        // Sobe no máximo 10 dB.
        assert!((top - 0.0632).abs() < 0.001, "{top}");
    }
}
