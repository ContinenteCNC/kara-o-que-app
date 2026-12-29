//! O canto: uma thread é dona do áudio, da gravação e da análise; a interface pede retratos.

use crate::api::online::{self, UploadStatus};
use crate::api::recordings::voice_settings;
use crate::api::settings::{Difficulty, Number, Toggle, curve_gap, gauge_scale, level};
use crate::api::stage::{
    AudioStatus, Frame, LineView, NoteKind, NoteView, OriginalVoice, Outcome, Place, Saved,
    SongView,
};
use crate::api::{AppError, Problem};
use crate::data::{data, lock};
use crate::original::Original;
use crate::sound::{self, Listening};
use crate::tracks::{self, Loaded};
use koq_audio::engine::{self, AudioError, Engine, Sound, Timing};
use koq_audio::faults::{Fault, Faults};
use koq_audio::live::{Live, Settings};
use koq_audio::monitor::{LiveFx, MonitorControl};
use koq_audio::output::{Command, OutputShared, Song as Playing, Track};
use koq_audio::record::BackgroundRecorder;
use koq_audio::worker::{MicBlock, MicWorker};
use koq_core::momentum::Mode;
use koq_core::score::Scorer;
use koq_core::summary::{Summary, distance_cents, sung_part};
use koq_core::swiftf0;
use koq_core::ultrastar::{Kind, Song, SongError};
use koq_media::tone;
use koq_store::curve::SungCurve;
use koq_store::db::{CALC, PRACTICE_COVERAGE, Record, Session, SongRef, Upload};
use koq_store::recordings::{self, Meta, Sung};
use koq_store::songs::Files;
use std::ops::Range;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicI32, AtomicU32, Ordering::Relaxed};
use std::sync::mpsc::{Receiver, RecvTimeoutError, Sender, channel};
use std::sync::{Arc, Mutex};
use std::thread::JoinHandle;
use std::time::{Duration, Instant};

/// Intervalo das leituras do microfone.
const POLL: Duration = Duration::from_millis(5);
/// Depois de parar a música, o resto da voz ainda está chegando.
const TAIL: Duration = Duration::from_millis(250);
/// Entre duas leituras, o ponto da música só é estimado até aqui (s).
const MAX_GUESS: f64 = 0.1;
/// Taxa máxima das gravações, como no 1.x.
const MAX_RATE: u32 = 48_000;
/// Volta automática: quanto antes da frase (s), como nos pulos do cantor.
const LEAD: f64 = 1.5;
/// Nível da voz cantada em cheio no retorno ao vivo (-26 dB): o compressor age em relação a ele.
const LIVE_TYPICAL: f32 = 0.05;
/// Volume do retorno ao vivo (dB).
pub const MONITOR_DB: (f64, f64) = (-20.0, 20.0);
/// Quantas músicas o registro de travadas guarda.
const LOG_LINES: usize = 200;
/// Mais que os pontos de uma tela comum.
const WAVE_BARS: usize = 2000;
/// Bytes por amostra de um FLAC de voz, para prever o espaço.
const FLAC_BYTES: f64 = 1.1;

/// Para testar sem microfone.
#[derive(Default)]
pub struct Options {
    /// Ouve a própria saída.
    pub loopback: bool,
    /// Toca este arquivo no lugar da música.
    pub music: Option<PathBuf>,
    pub output: Option<String>,
}

enum Order {
    Sing {
        record: bool,
    },
    Play,
    Pause,
    Seek(f64),
    /// Troca a música pela mesma em outro tom ou andamento.
    Tone {
        tone: i32,
        speed: u32,
        loaded: Loaded,
        reply: Sender<()>,
    },
    Save {
        ranked: bool,
        auto: bool,
        reply: Sender<Result<Saved, AppError>>,
    },
    /// Reabre os mesmos dispositivos depois que um deles foi desligado.
    Reconnect {
        reply: Sender<Result<(), AppError>>,
    },
    Discard {
        reply: Sender<()>,
    },
    /// Teste: a voz do arquivo também toca, como faixa extra (`None` = tira).
    Voice(Option<Arc<Track>>),
}

/// O que a thread do canto mostra à interface.
struct View {
    live: Live,
    /// Ponto da música (s) ouvido num instante, e se ela andava.
    heard: (Instant, f64, bool),
    ended: bool,
    lost: bool,
    recording: bool,
    record_failed: bool,
    /// O que atrasou o ponto da música na tela: para `travadas.log`.
    trace: Trace,
    /// Pulos desta tentativa que a tiram do placar: os que passam por uma nota que pontua, para a frente ou para trás. Áudio perdido no
    /// microfone não conta.
    seeks: u32,
    /// Música pulada sem passar por nenhuma nota (s; o que se voltou desconta): esses pulos não contam.
    skipped_s: f64,
    /// Amostras estouradas já vistas e quando apareceu a última: a barra fica vermelha por um tempo.
    clips: (u32, Option<Instant>),
}

impl View {
    /// O ponto da música (s) que se ouve agora.
    fn now(&self) -> f64 {
        let (at, t, playing) = self.heard;
        let since = at.elapsed().as_secs_f64().min(MAX_GUESS);
        if playing { t + since } else { t }
    }
}

/// Por quanto tempo a barra do microfone fica vermelha depois de um estouro (s).
const CLIP_SHOWN: f64 = 0.5;

/// Registro dos atrasos do ponto da música, que a contagem de quadros da tela não vê.
#[derive(Default)]
struct Trace {
    events: Vec<String>,
    /// Última leitura (fim do `poll`) e falhas do microfone já vistas.
    last_poll: Option<Instant>,
    mic_faults: u64,
    /// Desde quando a música toca sem ponto ouvido.
    lost_since: Option<Instant>,
    last_next: u64,
}

impl Trace {
    const KEEP: usize = 60;

    fn add(&mut self, t: f64, what: &str, ms: f64) {
        if self.events.len() < Self::KEEP {
            self.events.push(format!("{t:.1}s {what} {ms:.0}ms"));
        }
    }
}

/// O que muda com o andamento.
struct Timed {
    /// No tom do arquivo, com os segundos do andamento carregado.
    song: Song,
    seconds: f64,
    /// Picos da música e da voz original.
    waves: [Vec<f32>; 2],
}

/// O que não muda enquanto a música está aberta.
struct Opened {
    /// Ganho de "volume igual" da música e da voz original (dB).
    gain_db: f64,
    txt: PathBuf,
    /// Como está no arquivo: tom e andamento originais.
    song: Song,
    /// [`koq_core::summary::song_hash`] de `song`: a música no placar.
    hash: String,
    files: Files,
    /// Quem canta e se é o convidado (só no histórico, nunca em placar). Escolhido por último, logo antes de cantar.
    singer: Mutex<(Option<i64>, bool)>,
    /// Troca com o andamento.
    timed: Mutex<Arc<Timed>>,
    original: Original,
    show_original: bool,
    show_momentum: bool,
    gauge_scale: f64,
    /// Não muda no meio da música, e fica guardada com a sessão.
    mode: Mode,
    has_vocal: bool,
    volumes: (f64, f64),
    microphone: String,
    output: String,
    fallback: Fallback,
    rate: u32,
    mic_rate: u32,
    /// Tom em que a música está carregada, em semitons.
    tone: AtomicI32,
    /// Andamento em que a música está carregada (% do original).
    speed: AtomicU32,
    delay_ms: f64,
    sound: Mutex<(Arc<OutputShared>, [f32; 2])>,
    /// Retorno ao vivo; troca com os dispositivos. `None` = teste em laço, sem retorno.
    monitor: Mutex<Option<MonitorControl>>,
    /// Troca quando os dispositivos são reabertos.
    health: Mutex<(Arc<Timing>, Arc<Faults>)>,
    view: Mutex<View>,
    /// Teste: voz de um arquivo (na taxa da música, alinhada a ela) no lugar do microfone. Não grava nem salva.
    voice_in: Mutex<Option<(PathBuf, Arc<Vec<f32>>)>>,
}

impl Opened {
    fn singer(&self) -> Option<i64> {
        lock(&self.singer).0
    }

    fn guest(&self) -> bool {
        lock(&self.singer).1
    }

    /// A música no placar: por hash das notas, valendo de qualquer pasta.
    fn board(&self) -> SongRef<'_> {
        SongRef {
            txt: &self.txt,
            hash: Some(&self.hash),
        }
    }

    fn tag(&self, key: &str) -> String {
        self.song.tag(key).unwrap_or("?").to_owned()
    }

    fn timed(&self) -> Arc<Timed> {
        lock(&self.timed).clone()
    }

    fn completed(&self, v: &View) -> bool {
        v.ended || v.heard.1 > self.timed().song.end()
    }
}

pub struct Running {
    opened: Arc<Opened>,
    started: String,
    /// Travadas da tela: ponto da música (s) e duração (ms).
    stalls: Mutex<Vec<(f64, f64)>>,
    orders: Mutex<Option<Sender<Order>>>,
    thread: Mutex<Option<JoinHandle<()>>>,
}

/// O cantor e se ele é o convidado.
fn with_guest(singer: Option<i64>) -> Result<(Option<i64>, bool), AppError> {
    let guest = singer.is_some() && data()?.db.guest_id()? == singer;
    Ok((singer, guest))
}

impl Running {
    pub fn open(txt: PathBuf, singer: Option<i64>, options: Options) -> Result<Self, AppError> {
        let bytes = std::fs::read(&txt).map_err(|_| Problem::BrokenSong)?;
        let song = Song::parse(&bytes).map_err(|e| match e {
            SongError::Note(line) => Problem::BrokenSong.with(line),
            _ => Problem::BrokenSong.into(),
        })?;
        let files = Files::of(&txt, &song);
        if files.playable().is_none() {
            return Err(Problem::MusicMissing.into());
        }
        let (orders, inbox) = channel();
        let (ready, opened) = channel();
        // Os streams nascem e morrem na mesma thread.
        let thread = std::thread::spawn(move || match start(txt, song, files, singer, &options) {
            Ok((thread, opened)) => {
                if ready.send(Ok(opened)).is_ok() {
                    thread.run(&inbox);
                }
            }
            Err(e) => drop(ready.send(Err(e))),
        });
        let stopped = |_| Err(Problem::AudioDevice.with("a thread do áudio parou"));
        let opened = opened.recv().unwrap_or_else(stopped)?;
        Ok(Self {
            opened,
            started: koq_store::now(),
            stalls: Mutex::default(),
            orders: Mutex::new(Some(orders)),
            thread: Mutex::new(Some(thread)),
        })
    }

    fn send(&self, order: Order) {
        if let Some(tx) = &*lock(&self.orders) {
            let _ = tx.send(order);
        }
    }

    pub fn sing(&self, record: bool) {
        self.send(Order::Sing { record });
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

    /// Carrega a música em outro tom e andamento (% do original). Demora na primeira vez; ver
    /// [`tracks::progress`].
    pub fn set_tone(&self, tone: i32, speed: u32) -> Result<(), AppError> {
        let o = &self.opened;
        let speed = tone::clamp_speed(speed);
        if (tone, speed) == (o.tone.load(Relaxed), o.speed.load(Relaxed)) {
            return Ok(());
        }
        let (music, vocal) = o.files.playable().ok_or(Problem::MusicMissing)?;
        let loaded = tracks::load_song(music, vocal, tone, speed, o.rate)?;
        let (reply, answer) = channel();
        self.send(Order::Tone {
            tone,
            speed,
            loaded,
            reply,
        });
        let _ = answer.recv();
        Ok(())
    }

    pub fn tone_ready(&self, tone: i32, speed: u32) -> bool {
        let o = &self.opened;
        let files = o.files.playable().map(|(m, v)| [Some(m), v]);
        let files: Vec<&Path> = files.into_iter().flatten().flatten().collect();
        tracks::tone_ready(&files, tone, tone::clamp_speed(speed), o.rate)
    }

    pub fn original(&self) -> Option<OriginalVoice> {
        let o = &self.opened;
        let (tone, speed) = (o.tone.load(Relaxed), o.speed.load(Relaxed));
        let mut song = o.timed().song.clone();
        song.transpose(tone);
        let any_octave = lock(&o.view).live.scorer.any_octave;
        let vocal = o.files.playable()?.1?;
        o.original
            .voice(vocal, &song, tone, speed, any_octave, o.gain_db)
    }

    pub fn audio_status(&self) -> AudioStatus {
        let o = &self.opened;
        let (mic_peak_db, clipped) = lock(&o.view).live.peak();
        let (timing, faults) = &*lock(&o.health);
        let (out_ms, in_ms) = timing.reported_ms();
        let count = |f| faults.count(f) as u32;
        AudioStatus {
            in_rate: o.mic_rate,
            out_rate: o.rate,
            in_ms,
            out_ms,
            delay_ms: o.delay_ms,
            out_faults: count(Fault::OutputUnderrun),
            mic_faults: count(Fault::MicDeviceGap) + count(Fault::MicOverrun),
            mic_peak_db,
            clipped,
        }
    }

    /// Volume da voz do arquivo que toca no teste (0 = muda). A detecção não muda.
    pub fn set_voice_volume(&self, volume: f32) {
        lock(&self.opened.sound).0.set_extra_volume(volume);
    }

    pub fn set_volumes(&self, music: f32, vocal: f32) {
        let mut s = lock(&self.opened.sound);
        s.1 = [music, vocal];
        s.0.set_volumes(music, vocal);
    }

    /// Teste: a voz de um arquivo entra no lugar do microfone (`None` = microfone de novo). O arquivo
    /// precisa começar junto com a música, como as gravações e a voz exportada. O caminho fica salvo.
    pub fn set_voice_input(&self, path: Option<PathBuf>) -> Result<(), AppError> {
        let Some(path) = path else {
            *lock(&self.opened.voice_in) = None;
            self.send(Order::Voice(None));
            return Ok(());
        };
        let voice = tracks::load_voice(&path, self.opened.rate)?;
        // Toca como saiu do microfone: sem ganho nem efeitos, nos dois canais.
        let stereo = voice.iter().flat_map(|v| [*v, *v]).collect();
        self.send(Order::Voice(Some(Arc::new(Track { samples: stereo }))));
        data()?
            .config
            .set("test", "voice_file", path.display().to_string())?;
        *lock(&self.opened.voice_in) = Some((path, Arc::new(voice)));
        Ok(())
    }

    /// O arquivo que está no lugar do microfone, se há um.
    pub fn voice_input(&self) -> Option<PathBuf> {
        lock(&self.opened.voice_in).as_ref().map(|v| v.0.clone())
    }

    pub fn set_monitor(&self, on: bool, gain_db: f64) -> Result<(), AppError> {
        {
            let c = &mut data()?.config;
            let (section, key, _) = Number::MonitorDb.key();
            c.set(section, key, gain_db.clamp(MONITOR_DB.0, MONITOR_DB.1))?;
            c.set("monitor", "on", on)?;
        }
        if let Some(m) = &*lock(&self.opened.monitor) {
            apply_monitor(m, self.opened.mic_rate);
        }
        Ok(())
    }

    /// Quem vai cantar, escolhido com a música já aberta. Só entre uma tentativa e outra.
    pub fn set_singer(&self, singer: Option<i64>) -> Result<(), AppError> {
        let singer = with_guest(singer)?;
        *lock(&self.opened.singer) = singer;
        Ok(())
    }

    pub fn save(&self, ranked: bool, auto: bool) -> Result<Saved, AppError> {
        if lock(&self.opened.voice_in).is_some() {
            // Teste com a voz de um arquivo: nada vai para o histórico nem para o placar.
            self.discard();
            return Ok(Saved::nothing());
        }
        let (reply, answer) = channel();
        self.send(Order::Save {
            ranked,
            auto,
            reply,
        });
        let stopped = |_| Problem::Storage.with("o canto já foi fechado");
        answer.recv().map_err(stopped)?
    }

    /// Depois de `lost`: volta ao começo da frase, em pausa, sem contar como pulo.
    pub fn reconnect(&self) -> Result<(), AppError> {
        let (reply, answer) = channel();
        self.send(Order::Reconnect { reply });
        let stopped = |_| Problem::AudioDevice.with("o canto já foi fechado");
        answer.recv().map_err(stopped)?
    }

    pub fn discard(&self) {
        let (reply, answer) = channel();
        self.send(Order::Discard { reply });
        let _ = answer.recv();
    }

    pub fn close(&self) {
        lock(&self.orders).take();
        if let Some(t) = lock(&self.thread).take() {
            let _ = t.join();
            self.log();
        }
    }

    pub fn note_stall(&self, t: f64, ms: f64) {
        lock(&self.stalls).push((t, ms));
    }

    /// Uma linha em `travadas.log`, para saber depois se a tela ou o áudio falhou. Sem ela nada se perde.
    fn log(&self) {
        let s = self.audio_status();
        let stalls = lock(&self.stalls);
        let shown = stalls.iter().take(50);
        let shown: Vec<String> = shown.map(|(t, ms)| format!("{t:.1}s={ms:.0}ms")).collect();
        let trace = lock(&self.opened.view).trace.events.join(" ");
        let line = format!(
            "{} {} | tela: {} [{}] | falhas: saída {}, microfone {} | pico {:.0} dB, {} estouradas | ponto: [{trace}]\n",
            self.started,
            self.opened.tag("TITLE"),
            stalls.len(),
            shown.join(" "),
            s.out_faults,
            s.mic_faults,
            s.mic_peak_db,
            s.clipped
        );
        let Ok(path) = data().map(|d| d.dir.join("travadas.log")) else {
            return;
        };
        let old = std::fs::read_to_string(&path).unwrap_or_default();
        let keep = old.lines().count().saturating_sub(LOG_LINES - 1);
        let old: String = old.split_inclusive('\n').skip(keep).collect();
        let _ = std::fs::write(path, old + &line);
    }

    pub fn view(&self) -> Result<SongView, AppError> {
        let o = &self.opened;
        let (golden, (gate_db, threshold), any_octave, window) = {
            let live = &lock(&o.view).live;
            (
                live.scorer.golden().total,
                live.limits(),
                live.any_octave(),
                live.window(),
            )
        };
        // Antes de `data`: ela também consulta as configurações.
        let can_change_tone = tracks::can_change_tone();
        let (monitor, monitor_db) = (monitor_on(), monitor_db());
        let d = data()?;
        let best = o.singer().map(|u| d.db.best(u, o.board())).transpose()?;
        let timed = o.timed();
        let incoming = timed.seconds * f64::from(MAX_RATE) * FLAC_BYTES;
        let (max_mb, victims) = d.cleanup(incoming as u64);
        let loaded_tone = o.tone.load(Relaxed);
        let (low, high) = o.song.range().unwrap_or((0, 12));
        let (notes, lines) = sheet(&timed.song, loaded_tone);
        let tone = d.db.song_tone(o.singer(), &o.txt)? as i32;
        Ok(SongView {
            artist: o.tag("ARTIST"),
            title: o.tag("TITLE"),
            seconds: timed.seconds,
            bpm: o.tag("BPM").replace(',', ".").parse().unwrap_or(0.0),
            notes,
            lines,
            low: low + loaded_tone,
            high: high + loaded_tone,
            tone: tone.clamp(-tone::MAX, tone::MAX),
            speed: o.speed.load(Relaxed),
            can_change_tone,
            golden,
            wave: timed.waves[0].clone(),
            voice_wave: timed.waves[1].clone(),
            show_original: o.show_original,
            show_momentum: o.show_momentum,
            gauge_scale: o.gauge_scale,
            difficulty: Difficulty::of(o.mode.level),
            momentum_steps: o.mode.rules().steps.to_vec(),
            cover_steps: o.mode.rules().cover.to_vec(),
            exercise: koq_core::scale::is_exercise(&o.song),
            guest: o.guest(),
            green_hits: Toggle::GreenHits.read(&d.config),
            curve_gap: curve_gap(&d.config),
            monitor,
            monitor_db,
            voice_file: d.config.get("test", "voice_file"),
            gate_db,
            threshold,
            tolerance: koq_core::score::TOLERANCE,
            window: window as u32,
            analyses: 1.0 / swiftf0::HOP_S,
            min_hz: swiftf0::MIN_HZ,
            max_hz: swiftf0::MAX_HZ,
            any_octave,
            has_vocal: o.has_vocal,
            music_volume: o.volumes.0,
            vocal_volume: o.volumes.1,
            record: d.config.get("start", "record").unwrap_or(true),
            best: best.flatten(),
            microphone: o.microphone.clone(),
            output: o.output.clone(),
            fallback: o.fallback.device,
            sound_fallback: o.fallback.sound,
            recordings_to_delete: victims.len() as u32,
            recordings_max_mb: max_mb,
        })
    }

    pub fn frame(&self, before: f64, after: f64) -> Frame {
        let o = &self.opened;
        let mut v = lock(&o.view);
        let clipped = v.live.peak().1;
        if clipped != v.clips.0 {
            // Também volta a zero quando a música recomeça.
            v.clips = (
                clipped,
                (clipped > v.clips.0).then(Instant::now).or(v.clips.1),
            );
        }
        let clipping = v
            .clips
            .1
            .is_some_and(|at| at.elapsed().as_secs_f64() < CLIP_SHOWN);
        let scorer = &v.live.scorer;
        let (t, playing) = (v.now(), v.heard.2);
        let (from, to) = (t - before, t + after);
        let (mut curve_t, mut curve_pitch) = (Vec::new(), Vec::new());
        for p in v.live.points(from, to) {
            curve_t.push(p.t as f32);
            curve_pitch.push(p.pitch.map_or(f32::NAN, |p| p as f32));
        }
        let mut hits = Vec::new();
        for (note, parts) in scorer.hits() {
            for (a, b) in parts.iter().filter(|h| h.1 > from && h.0 < to) {
                hits.extend([note as f32, *a as f32, *b as f32]);
            }
        }
        let timed = o.timed();
        let song = &timed.song;
        let ended = |l: &Range<usize>| song.notes[l.end - 1].end < t;
        let line = song.lines.partition_point(ended).checked_sub(1);
        let notes = line.map(|l| &song.lines[l]);
        let momentum = scorer.momentum(t, o.mode.rules());
        Frame {
            t,
            playing,
            ended: v.ended,
            sung_all: t > song.end(),
            lost: v.lost,
            recording: v.recording,
            record_failed: v.record_failed,
            points: scorer.score().points,
            golden: scorer.golden().hit,
            momentum: momentum.count,
            cover: momentum.cover.unwrap_or(f64::NAN),
            jumps: v.seeks,
            level_db: v.live.level_db(),
            clipping,
            cmin: v.live.heard().0,
            hz: v.live.heard().1,
            curve_t,
            curve_pitch,
            hits,
            line: line.map(|l| l as u32),
            line_points: notes.map_or(0, |l| scorer.line_points(l)),
            line_precision: notes.and_then(|l| scorer.line(l)).unwrap_or(0.0),
            lines: line_scores(song, scorer),
        }
    }

    pub fn outcome(&self) -> Result<Outcome, AppError> {
        let o = &self.opened;
        let (mut places, previous_best, best_momentum, name, linked, account) = {
            let d = data()?;
            let best = o.singer().map(|u| d.db.best(u, o.board())).transpose()?;
            (
                d.db.top(o.board(), 6)?,
                best.flatten(),
                o.singer()
                    .map(|u| d.db.best_momentum(u, o.board(), o.mode.rules()))
                    .transpose()?
                    .flatten(),
                d.singer_name(o.singer())?,
                d.db.linked_users()?,
                o.singer().and_then(|u| d.db.accounts().ok()?.remove(&u)),
            )
        };
        let original = o.tone.load(Relaxed) == 0 && o.speed.load(Relaxed) == tone::NORMAL;
        let exercise = koq_core::scale::is_exercise(&o.song);
        let speed = o.speed.load(Relaxed);
        let v = lock(&o.view);
        let (score, golden) = (v.live.scorer.score(), v.live.scorer.golden());
        let notes: Vec<_> = v.live.scorer.notes().collect();
        let completed = o.completed(&v);
        let points = i64::from(score.points);
        // Em outro tom ou andamento a nota fica só no histórico (decisão do dono, 0.12.1).
        let eligible = completed && v.seeks == 0 && original && !o.guest();
        let momentum = v.live.scorer.momentum(f64::INFINITY, o.mode.rules());
        let counts = eligible && previous_best.is_none_or(|b| points > b);
        let mut now = None;
        if let Some(user_name) = name.filter(|_| counts) {
            places.retain(|p| p.user_name != user_name);
            let at = places.partition_point(|p| p.score >= points);
            let record = Record {
                user_name,
                score: points,
                transpose: i64::from(o.tone.load(Relaxed)),
                last_at: koq_store::now(),
            };
            places.insert(at, record);
            now = Some(at);
        }
        let hash = koq_core::summary::song_hash(&o.song);
        // Teste com a voz de um arquivo: nada é salvo.
        let real = lock(&o.voice_in).is_none();
        let session = Session {
            user_id: o.singer().filter(|_| real),
            score: Some(points),
            coverage: Some(score.coverage),
            calc: CALC,
            completed,
            ranked: !o.guest(),
            seeks: i64::from(v.seeks),
            transpose: i64::from(o.tone.load(Relaxed)),
            speed: Some(i64::from(speed)),
            ..Session::default()
        };
        let upload = online::status_before(&session, &linked, v.recording);
        let target = account.map(|a| online::ShareTarget {
            session: 0,
            account: a.id,
            username: a.username,
            song_hash: hash,
            points,
        });
        // Frase curta demais acerta por sorte.
        let long = |l: &&Range<usize>| {
            let notes = &o.song.notes[(*l).clone()];
            notes.iter().filter(|n| n.kind.pitched()).count() >= 3
        };
        let lines = o.song.lines.iter().filter(long);
        let best_line = lines
            .filter_map(|l| Some((v.live.scorer.line(l)?, l)))
            .filter(|l| l.0 > 0.0)
            .max_by(|a, b| a.0.total_cmp(&b.0));
        let words = |l: &Range<usize>| {
            let text = o.song.notes[l.clone()].iter().map(|n| &*n.text);
            text.collect::<String>().replace('~', "").trim().to_owned()
        };
        let places = places.into_iter().enumerate().map(|(i, p)| Place {
            name: p.user_name,
            tone: p.transpose as i32,
            points: p.score,
            now: now == Some(i),
        });
        Ok(Outcome {
            points: score.points,
            precision: score.precision,
            coverage: score.coverage,
            distance: distance_cents(&notes),
            sung: sung_part(&notes),
            completed,
            jumps: v.seeks,
            practice: score.coverage < PRACTICE_COVERAGE,
            golden: golden.hit,
            golden_total: golden.total,
            golden_points: golden.points,
            best_line: best_line.map(|l| words(l.1)),
            best_line_precision: best_line.map_or(0.0, |l| l.0),
            momentum: momentum.peak,
            momentum_record: eligible
                && momentum.peak > 0
                && best_momentum.is_none_or(|b| momentum.peak > b),
            perfect: completed && v.seeks == 0 && momentum.perfect(),
            cents: v.live.deviation().map(|d| (d * 100.0).round() as u32),
            seconds: o.timed().seconds,
            speed,
            changed: !original,
            exercise,
            guest: o.guest(),
            recorded: v.recording,
            upload,
            target,
            previous_best,
            places: places.collect(),
        })
    }
}

/// Precisão de cada frase; `NaN` = ainda não passou por ela.
pub fn line_scores(song: &Song, scorer: &Scorer) -> Vec<f32> {
    let lines = song.lines.iter();
    lines
        .map(|l| scorer.line(l).map_or(f32::NAN, |p| p as f32))
        .collect()
}

/// Notas e frases para a tela, `tone` semitons acima.
pub fn sheet(song: &Song, tone: i32) -> (Vec<NoteView>, Vec<LineView>) {
    let notes = song.notes.iter().map(|n| NoteView {
        start: n.start,
        end: n.end,
        pitch: n.pitch + tone,
        kind: match n.kind {
            Kind::Normal => NoteKind::Normal,
            Kind::Golden => NoteKind::Golden,
            _ => NoteKind::Free,
        },
        text: n.text.clone(),
    });
    let lines = song.lines.iter().map(|l| LineView {
        first: l.start as u32,
        end: l.end as u32,
    });
    (notes.collect(), lines.collect())
}

impl Drop for Running {
    fn drop(&mut self) {
        self.close();
    }
}

/// Dispositivos do config.json. `output` manda sobre a saída escolhida.
pub fn audio_options(output: Option<String>) -> Result<engine::Options, AppError> {
    let c = &data()?.config;
    Ok(engine::Options {
        input: c.get("audio", "input"),
        output: output.or_else(|| c.get("audio", "output")),
        loopback: false,
        output_buffer: None,
        sound: sound::chosen(c),
        asio_driver: c.get("audio", "asio_driver"),
    })
}

/// O que não abriu como escolhido.
#[derive(Clone, Copy, Default)]
pub struct Fallback {
    /// Um dispositivo não estava ligado e foi usado o padrão do sistema.
    pub device: bool,
    /// O modo exclusivo ou o ASIO não abriu e foi usado o Windows comum.
    pub sound: bool,
}

type Opening = Result<(Engine, MicWorker, Fallback), AppError>;

/// Como [`open_chosen`], mas o modo de som que não abrir é trocado pelo Windows comum: a pessoa quer cantar.
pub fn open_audio(mut o: engine::Options) -> Opening {
    match open_chosen(o.clone()) {
        Err(e) if e.problem == Problem::SoundMode => {
            o.sound = Sound::Shared;
            let (engine, worker, mut fallback) = open_chosen(o)?;
            fallback.sound = true;
            Ok((engine, worker, fallback))
        }
        r => r,
    }
}

/// Abre os dispositivos escolhidos no modo de som escolhido; o que não estiver ligado é trocado pelo padrão do
/// sistema.
pub fn open_chosen(mut o: engine::Options) -> Opening {
    let mut fallback = Fallback::default();
    loop {
        match engine::open(&o) {
            Ok((e, w)) => return Ok((e, w, fallback)),
            Err(AudioError::Direct(why)) => return Err(Problem::SoundMode.with(why)),
            Err(AudioError::NoInput(Some(_))) => o.input = None,
            Err(AudioError::NoOutput(Some(_))) => o.output = None,
            Err(AudioError::NoInput(None)) => return Err(Problem::NoMicrophone.into()),
            Err(AudioError::NoOutput(None)) => return Err(Problem::NoOutput.into()),
            Err(e) => return Err(Problem::AudioDevice.with(format!("{e:?}"))),
        }
        fallback.device = true;
    }
}

fn start(
    txt: PathBuf,
    song: Song,
    files: Files,
    singer: Option<i64>,
    options: &Options,
) -> Result<(Thread, Arc<Opened>), AppError> {
    let chosen = engine::Options {
        loopback: options.loopback,
        ..audio_options(options.output.clone())?
    };
    let (settings, mut volumes, show_original, show_momentum, gauge_scale, mode) = {
        let d = data()?;
        let c = &d.config;
        let default = Settings::default();
        let gate = c.get("mic", "gate_db").map(|db: f64| 10f64.powf(db / 20.0));
        let volume = |key, default: f64| {
            let v: f64 = c.get("start", key).unwrap_or(default);
            v.clamp(0.0, 1.0)
        };
        let settings = Settings {
            gate: gate.unwrap_or(default.gate),
            any_octave: c.get("score", "fold_octave").unwrap_or(default.any_octave),
        };
        let volumes = (volume("sing_instrumental", 1.0), volume("sing_vocal", 0.0));
        (
            settings,
            volumes,
            Toggle::ShowOriginal.read(c),
            Toggle::ShowMomentum.read(c),
            gauge_scale(c),
            Mode::now(level(c)),
        )
    };
    let singer = with_guest(singer)?;
    let (mut engine, worker, fallback) = open_audio(chosen)?;
    let rate = engine.out_rate;
    let (music, vocal) = files.playable().ok_or(Problem::MusicMissing)?;
    let loaded = match &options.music {
        // Um teste toca o arquivo como ele é.
        Some(m) => Loaded {
            music: Arc::new(Track {
                samples: koq_media::decode::load_stereo(m, rate).map_err(tracks::unreadable)?,
            }),
            vocal: None,
            gain_db: 0.0,
        },
        None => tracks::load_song(music, vocal, 0, tone::NORMAL, rate)?,
    };
    let (instrumental, vocal, gain_db) = (loaded.music, loaded.vocal, loaded.gain_db);
    let frames = vocal.as_ref().map_or(0, |v| v.frames());
    let frames = instrumental.frames().max(frames);
    if vocal.is_none() {
        volumes.1 = 0.0;
    }
    let sound = engine.control.output.clone();
    // Num teste em laço o retorno realimentaria a si mesmo.
    let monitor = (!options.loopback).then(|| engine.control.monitor.clone());
    if let Some(m) = &monitor {
        apply_monitor(m, engine.in_rate);
    }
    let health = (engine.timing.clone(), engine.control.faults.clone());
    // O do modo que abriu de verdade.
    let delay_ms = if options.loopback {
        0.0
    } else {
        sound::delay_ms(&data()?.config, engine.sound)
    };
    let start_volumes = [volumes.0 as f32, volumes.1 as f32];
    sound.set_volumes(start_volumes[0], start_volumes[1]);
    let view = View {
        live: Live::new(&song, settings, engine.in_rate, rate),
        heard: (Instant::now(), 0.0, false),
        ended: false,
        lost: false,
        recording: false,
        record_failed: false,
        trace: Trace::default(),
        seeks: 0,
        skipped_s: 0.0,
        clips: (0, None),
    };
    let timed = Timed {
        song: song.clone(),
        seconds: frames as f64 / f64::from(rate),
        waves: waves([
            &instrumental.samples,
            vocal.as_ref().map_or(&[], |v| &v.samples),
        ]),
    };
    let opened = Arc::new(Opened {
        gain_db,
        timed: Mutex::new(Arc::new(timed)),
        original: Original::default(),
        show_original,
        show_momentum,
        gauge_scale,
        mode,
        delay_ms,
        health: Mutex::new(health),
        mic_rate: engine.in_rate,
        has_vocal: vocal.is_some(),
        volumes,
        microphone: engine.in_name.clone(),
        output: engine.out_name.clone(),
        fallback,
        rate,
        tone: AtomicI32::new(0),
        speed: AtomicU32::new(tone::NORMAL),
        sound: Mutex::new((sound, start_volumes)),
        monitor: Mutex::new(monitor),
        view: Mutex::new(view),
        voice_in: Mutex::new(None),
        txt,
        hash: koq_core::summary::song_hash(&song),
        song,
        files,
        singer: Mutex::new(singer),
    });
    let playing = Playing {
        instrumental,
        vocal,
        extra: None,
        looped: false,
    };
    engine.control.send(Command::Load(playing.clone()));
    let thread = Thread {
        opened: opened.clone(),
        engine,
        worker,
        playing,
        loopback: options.loopback,
        frames,
        delay_ms,
        latency_ms: 0.0,
        settings,
        take: None,
        gave_up: false,
    };
    Ok((thread, opened))
}

/// Picos da música e da voz (estéreo) em [`WAVE_BARS`] pedaços iguais, de 0 a 1, na mesma escala e com
/// a mesma conta do 1.x. Voz vazia = não há.
pub fn waves(stereo: [&[f32]; 2]) -> [Vec<f32>; 2] {
    let longest = stereo[0].len().max(stereo[1].len());
    let size = longest.div_ceil(WAVE_BARS).max(1);
    let peaks = stereo.map(|x| {
        let peak = |c: &[f32]| c.iter().fold(0.0f32, |m, s| m.max(s.abs()));
        let mut p: Vec<f32> = x.chunks(size).map(peak).collect();
        if !p.is_empty() {
            p.resize(longest.div_ceil(size), 0.0);
        }
        p
    });
    let top = |p: &Vec<f32>| {
        let mut p: Vec<f32> = p.iter().copied().filter(|v| *v > 0.0).collect();
        p.sort_unstable_by(f32::total_cmp);
        // Um estalo isolado não pode achatar o resto.
        let at = (p.len() as f64 * 0.995) as usize;
        p.get(at).or(p.last()).copied().unwrap_or(0.0)
    };
    let top = peaks.iter().map(top).fold(1e-6, f32::max);
    peaks.map(|p| p.iter().map(|v| (v / top).min(1.0).powf(0.7)).collect())
}

/// Uma tentativa em andamento.
struct Take {
    started_at: String,
    began: Instant,
    recorder: Option<BackgroundRecorder>,
    wav: PathBuf,
}

struct Thread {
    opened: Arc<Opened>,
    engine: Engine,
    worker: MicWorker,
    playing: Playing,
    loopback: bool,
    frames: u64,
    /// Atraso total do microfone, como no 1.x.
    delay_ms: f64,
    /// O que foi descontado nesta tentativa.
    latency_ms: f64,
    settings: Settings,
    take: Option<Take>,
    /// Os dispositivos emprestados não voltaram (ver [`Thread::lend`]).
    gave_up: bool,
}

impl Thread {
    fn run(mut self, inbox: &Receiver<Order>) {
        loop {
            match inbox.recv_timeout(POLL) {
                Ok(order) => self.obey(order),
                Err(RecvTimeoutError::Timeout) => {}
                Err(RecvTimeoutError::Disconnected) => break,
            }
            if self.lend() {
                continue;
            }
            self.poll();
        }
        self.drop_take();
    }

    /// No exclusivo e no ASIO, uma gravação aberta por cima não tocaria: larga os dispositivos enquanto ela existir
    /// e os pega de volta depois. `true` = estão emprestados.
    fn lend(&mut self) -> bool {
        if Listening::any() {
            self.engine.release();
        } else if self.engine.released() && !self.gave_up {
            // Se não voltarem, `lost` avisa, e fica para a pessoa tentar.
            self.gave_up = self.reconnect().is_err();
        }
        self.engine.released() && !self.gave_up
    }

    fn tell(&mut self, command: Command) {
        // Fila cheia = saída parada; `lost` avisa a interface.
        let _ = self.engine.control.send(command);
    }

    fn obey(&mut self, order: Order) {
        match order {
            Order::Sing { record } => self.sing(record),
            Order::Play => self.tell(Command::Play),
            Order::Pause => self.tell(Command::Pause),
            Order::Seek(t) => {
                let rate = f64::from(self.engine.out_rate);
                let frame = ((t.max(0.0) * rate) as u64).min(self.frames);
                {
                    let timed = self.opened.timed();
                    let mut v = lock(&self.opened.view);
                    let (from, to) = (v.now(), frame as f64 / rate);
                    if timed.song.only_rests(from, to) {
                        v.skipped_s += to - from;
                    } else {
                        v.seeks += 1;
                    }
                }
                self.tell(Command::Seek(frame));
            }
            Order::Tone {
                tone,
                speed,
                loaded,
                reply,
            } => {
                self.drop_take();
                self.change_tone(tone, speed, loaded);
                let _ = reply.send(());
            }
            Order::Save {
                ranked,
                auto,
                reply,
            } => {
                self.finish_tail();
                let result = self.save(ranked, auto);
                let _ = reply.send(result);
            }
            Order::Reconnect { reply } => {
                let _ = reply.send(self.reconnect());
            }
            Order::Discard { reply } => {
                self.tell(Command::Pause);
                self.drop_take();
                let _ = reply.send(());
            }
            Order::Voice(track) => {
                // Só na tela Antes de cantar: carregar volta a música ao começo, parada.
                self.playing.extra = track;
                self.tell(Command::Load(self.playing.clone()));
            }
        }
    }

    fn change_tone(&mut self, tone: i32, speed: u32, loaded: Loaded) {
        let o = &self.opened;
        let (music, vocal) = (loaded.music, loaded.vocal);
        // Letra, notas, placar e curva andam junto com o áudio esticado.
        let mut timed = o.song.clone();
        timed.retime(speed);
        let mut song = timed.clone();
        song.transpose(tone);
        let (mic, out) = (self.engine.in_rate, self.engine.out_rate);
        lock(&o.view).live = Live::new(&song, self.settings, mic, out);
        let frames = vocal.as_ref().map_or(0, |v| v.frames());
        self.frames = music.frames().max(frames);
        *lock(&o.timed) = Arc::new(Timed {
            song: timed,
            seconds: self.frames as f64 / f64::from(out),
            waves: waves([&music.samples, vocal.as_ref().map_or(&[], |v| &v.samples)]),
        });
        o.tone.store(tone, Relaxed);
        o.speed.store(speed, Relaxed);
        self.playing.instrumental = music;
        self.playing.vocal = vocal;
        self.tell(Command::Load(self.playing.clone()));
    }

    fn reconnect(&mut self) -> Result<(), AppError> {
        let o = self.opened.clone();
        let mode = self.engine.sound;
        let same = engine::Options {
            input: Some(o.microphone.clone()),
            output: Some(o.output.clone()),
            loopback: self.loopback,
            output_buffer: None,
            sound: mode,
            asio_driver: matches!(mode, Sound::Asio(_)).then(|| o.output.clone()),
        };
        // Senão o próprio programa ocuparia os dispositivos.
        self.engine.release();
        let (mut engine, mut worker) = engine::open(&same).map_err(|e| match e {
            AudioError::NoInput(_) => Problem::NoMicrophone.into(),
            AudioError::NoOutput(_) => Problem::NoOutput.into(),
            e => Problem::AudioDevice.with(format!("{e:?}")),
        })?;
        if (engine.in_rate, engine.out_rate) != (self.engine.in_rate, self.engine.out_rate) {
            return Err(Problem::AudioDevice.with("a taxa de amostragem mudou"));
        }
        worker.hardware_s = self.worker.hardware_s;
        {
            let mut s = lock(&o.sound);
            s.0 = engine.control.output.clone();
            s.0.set_volumes(s.1[0], s.1[1]);
        }
        *lock(&o.health) = (engine.timing.clone(), engine.control.faults.clone());
        if !self.loopback {
            apply_monitor(&engine.control.monitor, engine.in_rate);
            *lock(&o.monitor) = Some(engine.control.monitor.clone());
        }
        let timed = o.timed();
        let song = &timed.song;
        let mut v = lock(&o.view);
        // Volta um pouco antes da frase em que parou, para dar tempo de entrar.
        let started = |l: &&Range<usize>| song.notes[l.start].start <= v.heard.1;
        let line = song.lines.iter().rev().find(started);
        let t = line.map_or(0.0, |l| (song.notes[l.start].start - LEAD).max(0.0));
        if self.take.is_some() {
            v.live.resume(t);
        }
        if let Some(r) = self.take.as_mut().and_then(|t| t.recorder.as_mut()) {
            r.reopened();
        }
        v.heard = (Instant::now(), t, false);
        v.lost = false;
        drop(v);
        engine.control.send(Command::Load(self.playing.clone()));
        engine
            .control
            .send(Command::Seek((t * f64::from(engine.out_rate)) as u64));
        (self.engine, self.worker) = (engine, worker);
        self.gave_up = false;
        Ok(())
    }

    fn sing(&mut self, record: bool) {
        let record = record && lock(&self.opened.voice_in).is_none();
        self.drop_take();
        let o = &self.opened;
        if let Ok(d) = data() {
            // Se não der para lembrar, canta assim mesmo.
            let tone = i64::from(o.tone.load(Relaxed));
            let _ = d.db.set_song_tone(o.singer(), &o.txt, tone);
        }
        // O Windows informa a sua parte do atraso; o resto é dos conversores, do ar e do rádio.
        let (out_ms, in_ms) = self.engine.timing.reported_ms();
        let hardware_ms = (self.delay_ms - out_ms - in_ms).max(0.0);
        self.worker.hardware_s = hardware_ms / 1000.0;
        self.latency_ms = hardware_ms + out_ms + in_ms;
        let (recorder, wav) = if record {
            self.recorder()
        } else {
            (None, PathBuf::new())
        };
        let mut v = lock(&self.opened.view);
        v.live.restart();
        (v.seeks, v.skipped_s) = (0, 0.0);
        v.ended = false;
        v.recording = recorder.is_some();
        v.record_failed = record && recorder.is_none();
        drop(v);
        self.take = Some(Take {
            started_at: koq_store::now(),
            began: Instant::now(),
            recorder,
            wav,
        });
        self.tell(Command::Seek(0));
        self.tell(Command::Play);
    }

    fn recorder(&self) -> (Option<BackgroundRecorder>, PathBuf) {
        let Ok(folder) = data().map(|d| recordings::folder(&d.config, &d.dir)) else {
            return (None, PathBuf::new());
        };
        let _ = std::fs::create_dir_all(&folder);
        let wav = folder.join("gravando.wav");
        (
            BackgroundRecorder::create(&wav, self.engine.in_rate).ok(),
            wav,
        )
    }

    fn poll(&mut self) {
        let opened = &*self.opened;
        let mut recorder = self.take.as_mut().and_then(|t| t.recorder.as_mut());
        let mut failed = false;
        let began = Instant::now();
        let voice = lock(&opened.voice_in).as_ref().map(|v| v.1.clone());
        let mut swapped = Vec::new();
        self.worker.poll(&mut |b| {
            // Teste: no lugar de cada amostra do microfone, a do arquivo no mesmo ponto da música. O
            // relógio, os blocos e o caminho até a tela continuam os do microfone de verdade.
            if let Some(v) = &voice {
                swapped.clear();
                swapped.extend((0..b.samples.len()).map(|k| {
                    b.music
                        .map(|(p, step)| (p + step * k as f64).round())
                        .filter(|i| *i >= 0.0)
                        .and_then(|i| v.get(i as usize).copied())
                        .unwrap_or(0.0)
                }));
                let fake = MicBlock {
                    index: b.index,
                    samples: &swapped,
                    music: b.music,
                };
                lock(&opened.view).live.feed(&fake);
                return;
            }
            // O disco fica numa linha própria: nem a interface nem a análise esperam por ele (um HD
            // que demora segurava a análise: 0,5 s e até 12,8 s no PC de teste, 0.11.4).
            let keep = lock(&opened.view).live.feed(&b);
            if keep && let Some(r) = &mut recorder {
                failed |= !r.write(&b);
            }
        });
        if failed && let Some(t) = &mut self.take {
            t.recorder = None;
        }
        let analysis = began.elapsed();
        let heard = self.worker.heard(self.engine.now_s());
        let next = self.engine.control.output.position();
        let lost = self.engine.broken();
        let faults = &self.engine.control.faults;
        let mic_faults = faults.count(Fault::MicDeviceGap) + faults.count(Fault::MicOverrun);
        let mut v = lock(&opened.view);
        {
            let rate = f64::from(self.engine.out_rate);
            let t = heard.unwrap_or(next as f64) / rate;
            let tr = &mut v.trace;
            let ms = |d: Duration| d.as_secs_f64() * 1000.0;
            if let Some(last) = tr.last_poll
                && heard.is_some()
                && last.elapsed() > Duration::from_millis(100)
            {
                let gap = ms(last.elapsed());
                tr.add(t, "leitura", gap);
            }
            if heard.is_some() && analysis > Duration::from_millis(50) {
                tr.add(t, "analise", ms(analysis));
            }
            if mic_faults > tr.mic_faults {
                let what = format!("mic+{}", mic_faults - tr.mic_faults);
                tr.add(t, &what, 0.0);
                tr.mic_faults = mic_faults;
            }
            // A saída anda: a música toca.
            let playing = next != tr.last_next;
            tr.last_next = next;
            match (heard.is_none() && playing, tr.lost_since) {
                (true, None) => tr.lost_since = Some(Instant::now()),
                (false, Some(since)) => {
                    tr.add(t, "sem-ponto", ms(since.elapsed()));
                    tr.lost_since = None;
                }
                _ => {}
            }
            tr.last_poll = Some(Instant::now());
        }
        if lost && v.lost {
            return;
        }
        if failed {
            v.recording = false;
            v.record_failed = true;
        }
        let waiting = v.live.waiting();
        // Parada: o ponto em que a música vai continuar.
        let end = if lost { next } else { self.frames };
        let at = heard.unwrap_or(next as f64).min(end as f64);
        let at = if waiting { 0.0 } else { at };
        let rate = f64::from(self.engine.out_rate);
        v.heard = (
            Instant::now(),
            at / rate,
            heard.is_some() && !waiting && !lost,
        );
        v.ended = self.take.is_some() && !waiting && next >= self.frames && heard.is_none();
        let just_lost = lost && !v.lost;
        v.lost = lost;
        drop(v);
        if just_lost {
            self.tell(Command::Pause);
        }
    }

    /// Para a música e espera a voz que ainda está a caminho.
    fn finish_tail(&mut self) {
        self.tell(Command::Pause);
        let until = Instant::now() + TAIL;
        while Instant::now() < until {
            self.poll();
            std::thread::sleep(POLL);
        }
    }

    fn drop_take(&mut self) {
        if let Some(t) = self.take.take()
            && let Some(r) = t.recorder
        {
            drop(r);
            let _ = std::fs::remove_file(&t.wav);
        }
        lock(&self.opened.view).recording = false;
    }

    /// Guarda a sessão e a gravação. Se a gravação falhar, o WAV bruto fica na pasta dela.
    fn save(&mut self, ranked: bool, auto: bool) -> Result<Saved, AppError> {
        let Some(take) = self.take.take() else {
            return Ok(Saved::nothing());
        };
        let o = &*self.opened;
        let tone = o.tone.load(Relaxed);
        let speed = o.speed.load(Relaxed);
        let (score, completed, jumps, summary) = {
            let v = lock(&o.view);
            // O trecho sem notas que foi pulado conta como tocado: o tempo é conferido contra a música inteira.
            let elapsed = take.began.elapsed().as_secs_f64() + v.skipped_s;
            let summary = Summary::new(&o.song, &v.live.scorer, tone, elapsed);
            (v.live.scorer.score(), o.completed(&v), v.seeks, summary)
        };
        if score.coverage <= 0.0 && take.recorder.is_none() {
            return Ok(Saved::nothing());
        }
        let round = |v: f64| (v * 10_000.0).round() / 10_000.0;
        let mut session = Session {
            user_id: o.singer(),
            song_txt: o.txt.to_string_lossy().into_owned(),
            artist: o.tag("ARTIST"),
            title: o.tag("TITLE"),
            started_at: take.started_at,
            score: Some(i64::from(score.points)),
            precision: Some(round(score.precision)),
            coverage: Some(round(score.coverage)),
            calc: CALC,
            completed,
            // Convidado: só no histórico, nunca no placar (pedido do dono, 0.16).
            ranked: ranked && !o.guest(),
            // Escala de treino: vale nos placares como qualquer música (pedido do dono, 0.19.1).
            exercise: koq_core::scale::is_exercise(&o.song),
            seeks: i64::from(jumps),
            transpose: i64::from(tone),
            speed: (speed != tone::NORMAL).then_some(i64::from(speed)),
            program_version: Some(koq_core::VERSION.into()),
            song_hash: Some(summary.song_hash.clone()),
            summary: Some(koq_store::summary::to_json(&summary)),
            ..Session::default()
        };
        let mut result = Ok(0);
        if let Some(recorder) = take.recorder {
            result = self.save_recording(recorder, &mut session);
            if result.is_ok() {
                let _ = std::fs::remove_file(&take.wav);
            }
        }
        // A nota é guardada mesmo que a gravação falhe.
        let d = data()?;
        let linked = d.db.linked_users()?;
        // Vale para o placar mundial e o resumo confere: vai sozinha, com a voz, só com o envio automático
        // ligado; senão espera a pessoa escolher ("Enviar ao placar mundial").
        let ready = online::status_of(&session, &linked) == UploadStatus::Ready;
        if ready && auto && d.db.auto_voice()? && summary.check(&o.song).is_ok() {
            (session.upload, session.shared) = (Some(Upload::Pending), true);
        }
        let id = d.db.add_session(&session)?;
        d.db.set_last_user(o.singer())?;
        session.id = id;
        let upload = online::status_of(&session, &linked);
        result.map(|removed| Saved {
            removed,
            session: Some(id),
            upload,
        })
    }

    /// Anota a gravação na sessão e devolve quantas antigas saíram.
    fn save_recording(
        &self,
        recorder: BackgroundRecorder,
        s: &mut Session,
    ) -> Result<u32, AppError> {
        let o = &*self.opened;
        let rate = self.engine.out_rate.min(MAX_RATE);
        let scale = f64::from(rate) / f64::from(self.engine.out_rate);
        let length = (self.frames as f64 * scale).round() as usize;
        let take = recorder
            .finish(length, scale)
            .map_err(|e| Problem::Storage.with(format!("{e:?}")))?;
        if take.segments.is_empty() {
            return Ok(0);
        }
        let sung = Sung {
            rate,
            length,
            segments: &take.segments,
            retakes: take.retakes(),
            latency_ms: self.latency_ms,
        };
        let any_octave = lock(&o.view).live.scorer.any_octave;
        let mut meta = Meta::new(&o.txt, &o.song, &o.files, s.started_at.clone(), &sung)?;
        meta.score = s.score;
        meta.score_pct = s.score.map(|p| p as f64 / 100.0);
        meta.score_calc = Some(CALC);
        (meta.precision, meta.coverage) = (s.precision, s.coverage);
        (meta.completed, meta.ranked) = (Some(s.completed), Some(s.ranked));
        meta.seeks = Some(s.seeks);
        meta.transpose = Some(s.transpose as i32);
        meta.speed = s.speed.map(|v| v as u32);
        meta.fold_octave = Some(any_octave);
        meta.mic_delay_ms = Some(self.latency_ms.round());
        meta.gauge_mode = Some(o.mode.code());
        meta.karaoke_version = Some(koq_core::VERSION.into());
        meta.recipe = Some(recordings::Recipe::of(
            &o.song,
            crate::api::usdb::number_of(&o.txt),
        ));
        for (key, value) in [
            ("program", "kara-o-que"),
            ("input_device", &o.microphone),
            ("output_device", &o.output),
        ] {
            meta.other.insert(key.into(), value.into());
        }
        let folder = {
            let d = data()?;
            meta.user = d.singer_name(o.singer())?;
            recordings::folder(&d.config, &d.dir)
        };
        let saved = recordings::save(&folder, meta, |p| {
            koq_media::flac::write_mono(p, &take.voice, rate)
                .map_err(|e| std::io::Error::other(format!("{e:?}")))
        })?;
        // A curva medida agora, para outros ouvirem a sessão sem analisar a voz de novo. Sem ela, a gravação vale.
        let first = o
            .timed()
            .song
            .notes
            .iter()
            .find(|n| n.kind.pitched())
            .map_or(0.0, |n| n.start);
        let curve = SungCurve {
            start_s: first,
            any_octave,
            mode: o.mode,
            rest_ms: koq_core::scale::rest_of(&o.song),
            points: (lock(&o.view).live.points(f64::MIN, f64::MAX))
                .map(|p| (p.t, p.pitch))
                .collect(),
        };
        let _ = saved.save_curve(&curve);
        s.recording_flac = Some(saved.flac.to_string_lossy().into_owned());
        s.recording_json = Some(saved.json.to_string_lossy().into_owned());
        // Só depois de salvar a nova, que já conta no espaço usado.
        let d = data()?;
        let mut removed = 0;
        for old in d.cleanup(0).1.iter().filter(|r| r.flac != saved.flac) {
            if old.delete().is_ok() {
                d.db.mark_recordings_deleted([&*old.flac])?;
                removed += 1;
            }
        }
        Ok(removed)
    }
}

fn monitor_on() -> bool {
    data().is_ok_and(|d| Toggle::Monitor.read(&d.config))
}

fn monitor_db() -> f64 {
    data().map_or(0.0, |d| Number::MonitorDb.read(&d.config))
}

/// Retorno ao vivo como está salvo: ligado, volume e os efeitos de Voz e efeitos (se ligados).
fn apply_monitor(m: &MonitorControl, mic_rate: u32) {
    m.set_fx(live_fx(mic_rate));
    m.set(monitor_on(), monitor_gain());
}

/// Volume do retorno salvo, como fator.
pub(crate) fn monitor_gain() -> f32 {
    10f64.powf(monitor_db().clamp(MONITOR_DB.0, MONITOR_DB.1) / 20.0) as f32
}

/// Os efeitos de Voz e efeitos para o retorno, se estão ligados. Criar fora da thread de áudio.
pub(crate) fn live_fx(mic_rate: u32) -> Option<Box<LiveFx>> {
    voice_settings()
        .ok()
        .filter(|v| v.enabled)
        .map(|v| LiveFx::new(v.chain(), mic_rate, LIVE_TYPICAL))
}
