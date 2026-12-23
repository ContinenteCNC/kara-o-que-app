//! Gravações: lista, ouvir com efeitos, exportar e apagar.

use super::exercise::{ScaleRequest, scale_with_sound};
use super::share::{SharedSession, song_with_hash};
use super::stage::{Frame, OriginalVoice, SongView};
use super::{AppError, Problem, usdb};
use crate::data::data;
use crate::playback::{self, Session};
use crate::tracks;
use koq_core::fx;
use koq_core::ultrastar::Song;
use koq_media::video::Shape;
use koq_store::recordings as store;
use std::path::{Path, PathBuf};

pub struct RecordingCard {
    /// Identifica a gravação.
    pub json: String,
    pub artist: String,
    pub title: String,
    /// `None` = sem cantor.
    pub singer: Option<String>,
    /// Hora local, `2026-12-17T21:30:00`.
    pub started_at: String,
    pub points: Option<i64>,
    /// Semitons.
    pub tone: i32,
    /// % do andamento original.
    pub speed: u32,
    pub sung_seconds: f64,
    pub megabytes: f64,
    /// Por que não dá para ouvir.
    pub problem: Option<Problem>,
}

fn problem(p: store::Problem) -> Problem {
    match p {
        store::Problem::VoiceMissing => Problem::VoiceMissing,
        store::Problem::SongMissing => Problem::BrokenSong,
        store::Problem::MusicMissing => Problem::MusicMissing,
    }
}

/// Todas, da mais nova para a mais antiga, com as do Karaokê 1.x.
pub fn list_recordings() -> Result<Vec<RecordingCard>, AppError> {
    let (own, old) = {
        let d = data()?;
        (
            store::folder(&d.config, &d.dir),
            store::old_folders(&d.config),
        )
    };
    let mut folders = old;
    folders.insert(0, own.clone());
    let mut all = store::list(&folders);
    for r in &mut all {
        // As do 1.x são só lidas.
        if r.meta.recipe.is_none() && r.json.starts_with(&own) {
            fill_recipe(r);
        }
    }
    let cards = all.into_iter().map(|r| RecordingCard {
        json: r.json.to_string_lossy().into_owned(),
        points: r.meta.points(),
        tone: r.meta.transpose.unwrap_or(0),
        speed: r.meta.speed.unwrap_or(100),
        problem: r.problem().map(problem),
        megabytes: r.bytes as f64 / 1_048_576.0,
        artist: r.meta.artist,
        title: r.meta.title,
        singer: r.meta.user,
        started_at: r.meta.started_at,
        sung_seconds: r.meta.sung_seconds,
    });
    Ok(cards.collect())
}

/// Gravação de antes da 0.20.4: guarda as notas enquanto a música está aqui, para o dia em que não estiver.
fn fill_recipe(r: &mut store::Recording) {
    let Some(song) = std::fs::read(&r.meta.song_txt)
        .ok()
        .and_then(|b| Song::parse(&b).ok())
    else {
        return;
    };
    let recipe = store::Recipe::of(&song, usdb::number_of(&r.meta.song_txt));
    // O `.txt` mudou de notas depois da gravação: não é mais a música cantada.
    let sung = sung_hash(r);
    if sung.is_none_or(|h| h == recipe.hash) {
        r.meta.recipe = Some(recipe);
        let _ = r.save_meta();
    }
}

fn sung_hash(r: &store::Recording) -> Option<String> {
    let json = r.json.to_string_lossy();
    data().ok()?.db.hash_of_recording(&json).ok()?
}

/// O que se sabe da música de uma gravação que não está mais onde estava.
pub struct LostSong {
    pub artist: String,
    pub title: String,
    /// A mesma música (as mesmas notas) noutro lugar da biblioteca.
    pub txt: Option<String>,
    /// As notas cantadas; `None` = gravação antiga demais para saber.
    pub hash: Option<String>,
    /// É uma escala de treino: dá para criar igual.
    pub scale: Option<ScaleRequest>,
    /// Número no USDB: dá para baixar a mesma versão.
    pub usdb: Option<u32>,
}

/// `None` = a música está no lugar, é só abrir.
pub fn lost_song(json: String) -> Result<Option<LostSong>, AppError> {
    let r = store::Recording::open(Path::new(&json))?;
    match r.problem() {
        None => return Ok(None),
        Some(store::Problem::VoiceMissing) => return Err(Problem::VoiceMissing.into()),
        Some(_) => {}
    }
    let recipe = r.meta.recipe.as_ref();
    let hash = recipe.map(|r| r.hash.clone()).or_else(|| sung_hash(&r));
    let txt = match &hash {
        Some(h) => song_with_hash(h.clone())?,
        None => None,
    };
    Ok(Some(LostSong {
        txt,
        scale: recipe.and_then(|r| scale_with_sound(&r.chart, r.sound.as_deref())),
        usdb: (recipe.and_then(|r| r.usdb)).or_else(|| usdb::number_of(&r.meta.song_txt)),
        hash,
        artist: r.meta.artist,
        title: r.meta.title,
    }))
}

/// Apaga os arquivos; a nota continua no histórico.
pub fn delete_recording(json: String) -> Result<(), AppError> {
    let r = store::Recording::open(Path::new(&json))?;
    r.delete()?;
    data()?.db.mark_recordings_deleted([&*r.flac])?;
    Ok(())
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Room {
    Small,
    Stage,
    Church,
}

/// Ajustes da voz gravada, os mesmos para todas as gravações.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct VoiceSettings {
    /// Liga os efeitos e o ganho.
    pub enabled: bool,
    /// dB, de 0 a 24.
    pub gain: i32,
    /// 0 a 100.
    pub reverb: i32,
    pub room: Room,
    pub compression: i32,
    /// dB, de -12 a 12.
    pub low: i32,
    pub mid: i32,
    pub high: i32,
    pub low_cut: bool,
}

const MAX_GAIN: i32 = 24;

/// Nomes das salas no `config.json`, como no 1.x.
const ROOMS: [(Room, &str); 3] = [
    (Room::Small, "sala"),
    (Room::Stage, "palco"),
    (Room::Church, "igreja"),
];

impl VoiceSettings {
    pub(crate) fn chain(&self) -> fx::Settings {
        let band = |db: i32| db.clamp(-12, 12) as i8;
        fx::Settings {
            reverb: self.reverb.clamp(0, 100) as u8,
            room: match self.room {
                Room::Small => fx::Room::Small,
                Room::Stage => fx::Room::Stage,
                Room::Church => fx::Room::Church,
            },
            compression: self.compression.clamp(0, 100) as u8,
            low: band(self.low),
            mid: band(self.mid),
            high: band(self.high),
            low_cut: self.low_cut,
        }
    }
}

pub fn voice_settings() -> Result<VoiceSettings, AppError> {
    let c = &data()?.config;
    let d = fx::Settings::default();
    let int = |section, key, default: i32| c.get(section, key).map_or(default, |v: f64| v as i32);
    let room: Option<String> = c.get("fx", "room");
    let room = ROOMS.iter().find(|r| Some(r.1) == room.as_deref());
    Ok(VoiceSettings {
        enabled: c.get("fx", "on").unwrap_or(false),
        gain: int("recordings", "gain_db", 0).clamp(0, MAX_GAIN),
        reverb: int("fx", "reverb", d.reverb.into()).clamp(0, 100),
        room: room.map_or(Room::Stage, |r| r.0),
        compression: int("fx", "comp", d.compression.into()).clamp(0, 100),
        low: int("fx", "low", 0).clamp(-12, 12),
        mid: int("fx", "mid", 0).clamp(-12, 12),
        high: int("fx", "high", 0).clamp(-12, 12),
        low_cut: c.get("fx", "lowcut").unwrap_or(d.low_cut),
    })
}

pub fn save_voice_settings(settings: VoiceSettings) -> Result<(), AppError> {
    let s = settings;
    let c = &mut data()?.config;
    let room = ROOMS.iter().find(|r| r.0 == s.room);
    c.set("fx", "on", s.enabled)?;
    c.set("fx", "room", room.map_or("palco", |r| r.1))?;
    c.set("fx", "lowcut", s.low_cut)?;
    for (key, value) in [
        ("reverb", s.reverb),
        ("comp", s.compression),
        ("low", s.low),
        ("mid", s.mid),
        ("high", s.high),
    ] {
        c.set("fx", key, value)?;
    }
    Ok(c.set("recordings", "gain_db", s.gain.clamp(0, MAX_GAIN))?)
}

/// O que a tela precisa saber ao abrir uma gravação.
pub struct PlaybackView {
    pub song: SongView,
    pub singer: Option<String>,
    pub started_at: String,
    pub points: Option<i64>,
    pub voice: VoiceSettings,
    /// Ganho a mais (ou a menos) só deste cantor nesta música, em dB.
    pub song_gain: i32,
    pub voice_volume: f64,
    /// O arquivo da música mudou depois da gravação: a voz pode estar fora do lugar.
    pub music_changed: bool,
    /// Sem a música neste PC: toca só a voz, com as notas sem letra (sessão de outra pessoa).
    pub voice_only: bool,
}

/// Uma gravação aberta, com a saída de som ligada.
#[flutter_rust_bridge::frb(opaque)]
pub struct Playback(Session);

impl Playback {
    pub fn open(json: String) -> Result<Playback, AppError> {
        Session::open(Path::new(&json)).map(Playback)
    }

    /// A gravação com a música noutro lugar da biblioteca ([`lost_song`]); sem ela, só a voz.
    pub fn open_lost(json: String, txt: Option<String>) -> Result<Playback, AppError> {
        Session::open_lost(Path::new(&json), txt.as_deref().map(Path::new)).map(Playback)
    }

    /// A sessão de outra pessoa, já baixada ([`super::share::keep_shared`]). `txt` = a música na biblioteca
    /// ([`super::share::song_with_hash`]); sem ela, só a voz e a curva.
    pub fn open_shared(shared: SharedSession, txt: Option<String>) -> Result<Playback, AppError> {
        Session::open_shared(&shared, txt.as_deref().map(Path::new)).map(Playback)
    }

    pub fn view(&self) -> Result<PlaybackView, AppError> {
        self.0.view()
    }

    /// Calcula a curva e os acertos; até lá os retratos vêm sem eles.
    pub fn analyze(&self) {
        self.0.analyze();
    }

    /// Curva da voz original, como em `Stage::original`.
    pub fn original(&self) -> Option<OriginalVoice> {
        self.0.original()
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn play(&self) {
        self.0.play();
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn pause(&self) {
        self.0.pause();
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn seek(&self, t: f64) {
        self.0.seek(t);
    }

    /// Volumes de 0 a 1.
    #[flutter_rust_bridge::frb(sync)]
    pub fn set_volumes(&self, voice: f64, music: f64, vocal: f64) {
        self.0.set_volumes(voice as f32, music as f32, vocal as f32);
    }

    /// Muda o som na hora; não guarda.
    #[flutter_rust_bridge::frb(sync)]
    pub fn set_voice(&self, settings: VoiceSettings, song_gain: i32) {
        self.0.set_voice(settings, song_gain);
    }

    /// Guarda o ganho deste cantor nesta música.
    pub fn save_song_gain(&self, song_gain: i32) -> Result<(), AppError> {
        self.0.save_song_gain(song_gain)
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn frame(&self, before: f64, after: f64) -> Frame {
        self.0.frame(before, after)
    }

    /// Grava num arquivo o que se ouve agora, e devolve o caminho. `suffix` diz no nome do arquivo o
    /// que há nele. Ver [`busy_progress`] e [`cancel_busy`].
    pub fn export(&self, with_music: bool, mp3: bool, suffix: String) -> Result<String, AppError> {
        let path = self.0.export(with_music, mp3, &suffix)?;
        Ok(path.to_string_lossy().into_owned())
    }

    /// Começa um vídeo do que foi cantado, com o som que se ouve agora: mistura o som ([`busy_progress`]) e espera as
    /// imagens, na ordem, de `width` x `height`.
    pub fn export_video(
        &self,
        width: u32,
        height: u32,
        fps: u32,
        suffix: String,
    ) -> Result<VideoExport, AppError> {
        let shape = Shape { width, height, fps };
        self.0.video(shape, &suffix).map(VideoExport)
    }

    /// O que o vídeo mostra em `t` (s), com a nota até ali.
    #[flutter_rust_bridge::frb(sync)]
    pub fn video_scene(&self, t: f64, before: f64, after: f64) -> Frame {
        self.0.scene(t, before, after)
    }

    pub fn close(&self) {
        self.0.close();
    }
}

/// Um vídeo sendo montado.
#[flutter_rust_bridge::frb(opaque)]
pub struct VideoExport(playback::VideoExport);

impl VideoExport {
    /// Quantas imagens ele espera.
    #[flutter_rust_bridge::frb(sync)]
    pub fn frames(&self) -> u32 {
        self.0.frames
    }

    /// Ponto da música da primeira imagem (s).
    #[flutter_rust_bridge::frb(sync)]
    pub fn start(&self) -> f64 {
        self.0.start_s
    }

    /// A próxima imagem, em RGBA. Volta quando houver lugar para outra.
    pub fn add(&self, rgba: Vec<u8>) -> Result<(), AppError> {
        self.0.frame(&rgba)
    }

    /// Termina o arquivo e devolve o caminho.
    pub fn finish(&self) -> Result<String, AppError> {
        Ok(self.0.finish()?.to_string_lossy().into_owned())
    }

    /// Para e apaga o que já tinha sido feito.
    pub fn cancel(&self) {
        self.0.cancel();
    }
}

pub(crate) fn export_folder() -> Result<PathBuf, AppError> {
    let dir: Option<PathBuf> = data()?.config.get("export", "dir");
    Ok(dir.unwrap_or_else(|| koq_store::songs::documents().join("Exportadas")))
}

/// Quanto já andou a mudança de tom ou a exportação (0 a 1); `None` = nada em andamento.
#[flutter_rust_bridge::frb(sync)]
pub fn busy_progress() -> Option<f64> {
    tracks::progress()
}

#[flutter_rust_bridge::frb(sync)]
pub fn cancel_busy() {
    tracks::cancel();
}

/// Mostra o arquivo no Explorador do Windows.
#[flutter_rust_bridge::frb(sync)]
pub fn reveal_file(path: String) {
    koq_platform::reveal(Path::new(&path));
}
