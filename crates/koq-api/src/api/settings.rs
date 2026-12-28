//! Configurações, dispositivos e calibração do áudio. Cada ajuste é guardado na hora.

use super::recordings::export_folder;
use super::{AppError, Problem};
use crate::data::{DELAY_MS, GATE_DB, MAX_MB, data};
use crate::mic::Mic;
use crate::sound::{self, ASIO_FRAMES, EXCLUSIVE_MS};
use koq_audio::engine::Sound;
use koq_core::momentum::Level;
use koq_store::config::Config;
use koq_store::{recordings, songs};
use std::path::{Path, PathBuf};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Number {
    /// Volume mínimo para haver voz (dB).
    GateDb,
    /// Compensação de atraso (ms), a do modo de som escolhido.
    DelayMs,
    /// Limite de espaço das gravações novas (MB).
    MaxMb,
    /// Volumes ao abrir, de 0 a 1.
    SingMusic,
    SingVocal,
    PlaybackVoice,
    PlaybackMusic,
    PlaybackVocal,
    /// Volume do retorno ao vivo (dB).
    MonitorDb,
    /// Maior falha da detecção (s) que a curva liga por cima; 0 = quebra em toda falha.
    CurveGap,
    /// Tamanho dos mostradores de embalo e cobertura (1 = médio).
    GaugeScale,
    /// Downloads do YouTube ao mesmo tempo no preparo (1 a [`YOUTUBE_PARALLEL_MAX`]); a separação é sempre uma.
    YoutubeParallel,
}

/// Downloads do YouTube ao mesmo tempo (decisão do Bruno, 2026-12-21: 5 por padrão, ajustável).
pub const YOUTUBE_PARALLEL: f64 = 5.0;
pub const YOUTUBE_PARALLEL_MAX: f64 = 10.0;

pub(crate) fn youtube_parallel(c: &Config) -> usize {
    let v = Number::YoutubeParallel.read(c);
    if v.is_finite() {
        v.round().clamp(1.0, YOUTUBE_PARALLEL_MAX) as usize
    } else {
        YOUTUBE_PARALLEL as usize
    }
}

impl Number {
    pub(crate) fn key(self) -> (&'static str, &'static str, f64) {
        match self {
            Self::GateDb => ("mic", "gate_db", GATE_DB),
            Self::DelayMs => ("mic", "delay_ms", DELAY_MS),
            Self::MaxMb => ("recordings", "max_mb", MAX_MB),
            Self::SingMusic => ("start", "sing_instrumental", 1.0),
            Self::SingVocal => ("start", "sing_vocal", 0.0),
            Self::PlaybackVoice => ("start", "review_voice", 1.0),
            Self::PlaybackMusic => ("start", "review_instrumental", 1.0),
            Self::PlaybackVocal => ("start", "review_vocal", 0.0),
            Self::MonitorDb => ("monitor", "gain_db", 0.0),
            Self::CurveGap => ("ui", "curve_gap_s", CURVE_GAP),
            Self::GaugeScale => ("ui", "gauge_scale", 1.0),
            Self::YoutubeParallel => ("newsongs", "youtube_parallel", YOUTUBE_PARALLEL),
        }
    }

    pub(crate) fn read(self, c: &Config) -> f64 {
        let (section, key, default) = self.key();
        c.get(section, key).unwrap_or(default)
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Toggle {
    AnyOctave,
    /// A gravação começa ligada.
    Record,
    SameVolume,
    FullScreen,
    /// A curva da voz original começa à mostra.
    ShowOriginal,
    /// Os mostradores de embalo e de cobertura aparecem ao cantar e ao ouvir.
    ShowMomentum,
    /// Retorno da voz ao vivo pela saída do programa.
    Monitor,
    /// Acertos em verde: caixa acertada e curva verdes por cima dela (tecla L).
    GreenHits,
    /// Música baixada do USDB já é preparada (áudio do YouTube e separação da voz), sem clicar em Preparar.
    UsdbAutoPrepare,
}

impl Toggle {
    fn key(self) -> (&'static str, &'static str, bool) {
        match self {
            Self::AnyOctave => ("score", "fold_octave", true),
            Self::Record => ("start", "record", true),
            Self::SameVolume => ("audio", "same_volume", true),
            Self::FullScreen => ("ui", "fullscreen", false),
            Self::ShowOriginal => ("start", "show_orig", true),
            Self::ShowMomentum => ("start", "show_momentum", true),
            Self::Monitor => ("monitor", "on", false),
            Self::GreenHits => ("ui", "green_hits", true),
            Self::UsdbAutoPrepare => ("newsongs", "auto_prepare", true),
        }
    }

    pub(crate) fn read(self, c: &Config) -> bool {
        let (section, key, default) = self.key();
        c.get(section, key).unwrap_or(default)
    }
}

/// Dificuldade dos mostradores de embalo e cobertura. A nota é a mesma em todas.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Difficulty {
    Easy,
    Medium,
    Hard,
}

const DIFFICULTIES: [(Difficulty, Level, &str); 3] = [
    (Difficulty::Easy, Level::Easy, "easy"),
    (Difficulty::Medium, Level::Medium, "medium"),
    (Difficulty::Hard, Level::Hard, "hard"),
];

impl Difficulty {
    pub(crate) fn of(level: Level) -> Self {
        let found = DIFFICULTIES.iter().find(|d| d.1 == level);
        found.map_or(Self::Easy, |d| d.0)
    }
}

/// A dificuldade escolhida, para a próxima música.
pub(crate) fn level(c: &Config) -> Level {
    let name: Option<String> = c.get("ui", "difficulty");
    let found = DIFFICULTIES.iter().find(|d| Some(d.2) == name.as_deref());
    found.map_or(Level::default(), |d| d.1)
}

/// Vale a partir da próxima música que abrir: no meio de uma, ela não muda.
pub fn set_difficulty(which: Difficulty) -> Result<(), AppError> {
    let name = DIFFICULTIES.iter().find(|d| d.0 == which).map(|d| d.2);
    Ok(data()?.config.set("ui", "difficulty", name)?)
}

/// Textos que podem faltar: aí vale o padrão do sistema.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Choice {
    Microphone,
    Output,
    /// Driver ASIO; o padrão é o primeiro.
    AsioDriver,
    Language,
    ExportFolder,
    RecordingsFolder,
    /// Conta do YouTube para vídeos com restrição de idade: um dos [`cookie_browsers`], `"file"`, ou nada.
    YoutubeCookies,
    /// O `cookies.txt` usado quando [`Choice::YoutubeCookies`] é `"file"`.
    CookiesFile,
}

impl Choice {
    fn key(self) -> (&'static str, &'static str) {
        match self {
            Self::Microphone => ("audio", "input"),
            Self::Output => ("audio", "output"),
            Self::AsioDriver => ("audio", "asio_driver"),
            Self::Language => ("ui", "lang"),
            Self::ExportFolder => ("export", "dir"),
            Self::RecordingsFolder => ("recordings", "dir"),
            Self::YoutubeCookies => ("youtube", "cookies"),
            Self::CookiesFile => ("youtube", "cookies_file"),
        }
    }

    fn read(self, c: &Config) -> Option<String> {
        let (section, key) = self.key();
        c.get(section, key)
    }
}

/// O tamanho dos mostradores, mantido no que cabe na tela.
pub(crate) fn gauge_scale(c: &Config) -> f64 {
    let v = Number::GaugeScale.read(c);
    if v.is_finite() {
        v.clamp(0.5, 1.5)
    } else {
        1.0
    }
}

/// Maior falha da curva ligada por cima, padrão (s). Limites da tela: 0 a [`CURVE_GAP_MAX`].
pub const CURVE_GAP: f64 = 0.0;
pub const CURVE_GAP_MAX: f64 = 0.5;

/// A falha que a curva liga, lida do config.json e mantida nos limites.
pub(crate) fn curve_gap(c: &Config) -> f64 {
    let v = Number::CurveGap.read(c);
    if v.is_finite() {
        v.clamp(0.0, CURVE_GAP_MAX)
    } else {
        CURVE_GAP
    }
}

/// Por onde o som passa.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum SoundMode {
    /// O misturador do Windows, junto com os outros programas.
    Shared,
    /// Direto ao dispositivo: menos atraso, e os outros programas ficam mudos nele.
    Exclusive,
    /// Um driver ASIO, que escolhe os dispositivos na janela dele.
    Asio,
}

impl SoundMode {
    fn of(s: Sound) -> Self {
        match s {
            Sound::Shared => Self::Shared,
            Sound::Exclusive(_) => Self::Exclusive,
            Sound::Asio(_) => Self::Asio,
        }
    }
}

pub fn set_sound_mode(which: SoundMode) -> Result<(), AppError> {
    let name = match which {
        SoundMode::Shared => None,
        SoundMode::Exclusive => Some("exclusive"),
        SoundMode::Asio => Some("asio"),
    };
    Ok(data()?.config.set("audio", "mode", name)?)
}

/// Um dos [`SettingsView::sound_blocks`] do modo escolhido.
pub fn set_sound_block(value: f64) -> Result<(), AppError> {
    let c = &mut data()?.config;
    let key = match sound::chosen(c) {
        Sound::Shared => return Ok(()),
        Sound::Exclusive(_) => "exclusive_ms",
        Sound::Asio(_) => "asio_block",
    };
    Ok(c.set("audio", key, value)?)
}

/// Abre a janela de ajustes do driver ASIO em uso, ou do que acabou de falhar. `false` = nenhum está carregado.
pub fn asio_panel() -> bool {
    koq_platform::direct::asio_panel()
}

/// Drivers ASIO instalados agora.
pub fn asio_drivers() -> Vec<String> {
    koq_platform::direct::asio_drivers()
}

pub struct SettingsView {
    pub gate_db: f64,
    pub delay_ms: f64,
    /// Quando a compensação foi medida; `None` = ajustada à mão ou nunca.
    pub calibrated_at: Option<String>,
    pub max_mb: f64,
    pub sing_music: f64,
    pub sing_vocal: f64,
    pub playback_voice: f64,
    pub playback_music: f64,
    pub playback_vocal: f64,
    pub any_octave: bool,
    pub record: bool,
    pub same_volume: bool,
    pub full_screen: bool,
    pub show_original: bool,
    pub show_momentum: bool,
    pub difficulty: Difficulty,
    /// Ver [`Number::GaugeScale`].
    pub gauge_scale: f64,
    pub monitor: bool,
    pub monitor_db: f64,
    /// Ver [`Number::YoutubeParallel`].
    pub youtube_parallel: f64,
    pub green_hits: bool,
    /// Ver [`Toggle::UsdbAutoPrepare`].
    pub usdb_auto_prepare: bool,
    pub curve_gap: f64,
    pub sound_mode: SoundMode,
    /// Tamanho do bloco: ms no exclusivo, amostras no ASIO; `0` no Windows comum.
    pub sound_block: f64,
    pub sound_blocks: Vec<f64>,
    pub asio_driver: Option<String>,
    pub asio_drivers: Vec<String>,
    pub microphone: Option<String>,
    pub output: Option<String>,
    pub language: Option<String>,
    pub export_folder: String,
    pub recordings_folder: String,
    /// Conta do YouTube: navegador, `"file"` ou `None` (desligada).
    pub youtube_cookies: Option<String>,
    pub cookies_file: Option<String>,
    /// Espaço usado pelas gravações novas (MB).
    pub used_mb: f64,
    pub song_folders: Vec<String>,
    /// Onde está o UVR, que separa as vozes e muda o tom.
    pub uvr: Option<String>,
    pub version: String,
}

fn shown(path: &Path) -> String {
    path.to_string_lossy().into_owned()
}

pub fn settings() -> Result<SettingsView, AppError> {
    let exports = export_folder()?;
    let d = data()?;
    let c = &d.config;
    let folder = recordings::folder(c, &d.dir);
    let chosen = sound::chosen(c);
    let (sound_block, sound_blocks) = match chosen {
        Sound::Shared => (0.0, Vec::new()),
        Sound::Exclusive(ms) => (ms, EXCLUSIVE_MS.to_vec()),
        Sound::Asio(frames) => (f64::from(frames), ASIO_FRAMES.to_vec()),
    };
    let used: u64 = recordings::list(&[&folder]).iter().map(|r| r.bytes).sum();
    Ok(SettingsView {
        gate_db: Number::GateDb.read(c),
        delay_ms: sound::delay_ms(c, chosen),
        calibrated_at: c.get("mic", &sound::delay_keys(chosen).1),
        max_mb: Number::MaxMb.read(c),
        sing_music: Number::SingMusic.read(c),
        sing_vocal: Number::SingVocal.read(c),
        playback_voice: Number::PlaybackVoice.read(c),
        playback_music: Number::PlaybackMusic.read(c),
        playback_vocal: Number::PlaybackVocal.read(c),
        any_octave: Toggle::AnyOctave.read(c),
        record: Toggle::Record.read(c),
        same_volume: Toggle::SameVolume.read(c),
        full_screen: Toggle::FullScreen.read(c),
        show_original: Toggle::ShowOriginal.read(c),
        show_momentum: Toggle::ShowMomentum.read(c),
        difficulty: Difficulty::of(level(c)),
        gauge_scale: gauge_scale(c),
        monitor: Toggle::Monitor.read(c),
        monitor_db: Number::MonitorDb.read(c),
        youtube_parallel: youtube_parallel(c) as f64,
        green_hits: Toggle::GreenHits.read(c),
        usdb_auto_prepare: Toggle::UsdbAutoPrepare.read(c),
        curve_gap: curve_gap(c),
        sound_mode: SoundMode::of(chosen),
        sound_block,
        sound_blocks,
        asio_driver: Choice::AsioDriver.read(c),
        asio_drivers: asio_drivers(),
        microphone: Choice::Microphone.read(c),
        output: Choice::Output.read(c),
        language: Choice::Language.read(c),
        export_folder: shown(&exports),
        recordings_folder: shown(&folder),
        youtube_cookies: Choice::YoutubeCookies.read(c),
        cookies_file: Choice::CookiesFile.read(c),
        used_mb: used as f64 / 1_048_576.0,
        song_folders: songs::folders(c).iter().map(|f| shown(f)).collect(),
        uvr: koq_platform::uvr_folder(c.get("uvr", "dir")).map(|p| shown(&p)),
        version: koq_core::VERSION.into(),
    })
}

/// Só o que a janela precisa ao abrir.
pub struct Startup {
    pub language: Option<String>,
    pub full_screen: bool,
    /// O Kara-o-que-Setup tentou instalar o UVR e não conseguiu: lembrar ao abrir.
    pub uvr_reminder: bool,
}

pub fn startup() -> Result<Startup, AppError> {
    let d = &*data()?;
    let uvr = koq_platform::uvr_folder(d.config.get("uvr", "dir"));
    if uvr.is_some() {
        // O download que ficou no meio e não serve mais.
        let _ = std::fs::remove_dir_all(d.dir.join(super::prepare::UVR_SETUP_FOLDER));
    }
    // A versão nova já foi instalada, ou o download ficou no meio.
    let _ = std::fs::remove_dir_all(d.dir.join(super::update::UPDATE_FOLDER));
    Ok(Startup {
        language: Choice::Language
            .read(&d.config)
            .or_else(|| installer_language(&d.dir)),
        full_screen: Toggle::FullScreen.read(&d.config),
        uvr_reminder: uvr_pending(&d.dir, uvr),
    })
}

/// Escrito pelo Kara-o-que-Setup quando o UVR não foi instalado.
pub const UVR_PENDING: &str = "uvr-pendente.txt";

/// O aviso vale enquanto o UVR não aparece; quando aparece, o aviso some sozinho.
fn uvr_pending(dir: &Path, uvr: Option<PathBuf>) -> bool {
    let note = dir.join(UVR_PENDING);
    if !note.exists() {
        return false;
    }
    if uvr.is_some() {
        let _ = std::fs::remove_file(note);
        return false;
    }
    true
}

/// "Não lembrar mais" do aviso do UVR.
pub fn forget_uvr_reminder() -> Result<(), AppError> {
    let note = data()?.dir.join(UVR_PENDING);
    match std::fs::remove_file(note) {
        Err(e) if e.kind() != std::io::ErrorKind::NotFound => {
            Err(Problem::Storage.with(e.to_string()))
        }
        _ => Ok(()),
    }
}

/// Escrito pelo Kara-o-que-Setup com o idioma escolhido nele.
pub const INSTALLER_LANGUAGE: &str = "idioma-instalador.txt";

/// O idioma do instalador vale até alguém escolher outro em Configurações.
fn installer_language(dir: &Path) -> Option<String> {
    let text = std::fs::read_to_string(dir.join(INSTALLER_LANGUAGE)).ok()?;
    let code = text.trim();
    (!code.is_empty()).then(|| code.to_owned())
}

pub fn set_number(which: Number, value: f64) -> Result<(), AppError> {
    let c = &mut data()?.config;
    if which == Number::DelayMs {
        let (delay, measured) = sound::delay_keys(sound::chosen(c));
        c.set("mic", &delay, value)?;
        return Ok(c.set("mic", &measured, None::<String>)?);
    }
    let (section, key, _) = which.key();
    Ok(c.set(section, key, value)?)
}

pub fn set_switch(which: Toggle, on: bool) -> Result<(), AppError> {
    let (section, key, _) = which.key();
    Ok(data()?.config.set(section, key, on)?)
}

/// `None` = voltar ao padrão.
pub fn set_choice(which: Choice, value: Option<String>) -> Result<(), AppError> {
    let (section, key) = which.key();
    let d = &mut *data()?;
    if which == Choice::RecordingsFolder {
        // As que já existem continuam na lista, na pasta em que estão.
        let now = recordings::folder(&d.config, &d.dir);
        let mut old = recordings::old_folders(&d.config, &d.dir);
        let next = value.as_ref().map(PathBuf::from);
        old.retain(|f| Some(f) != next.as_ref());
        if Some(&now) != next.as_ref() && !old.contains(&now) && now.is_dir() {
            old.push(now);
        }
        d.config.set("recordings", "old_dirs", old)?;
    }
    Ok(d.config.set(section, key, value)?)
}

pub fn add_song_folder(path: String) -> Result<(), AppError> {
    let c = &mut data()?.config;
    let mut all = songs::folders(c);
    let path = PathBuf::from(path);
    if !all.contains(&path) {
        all.push(path);
    }
    Ok(c.set("songs", "dirs", all)?)
}

/// Tira da lista; nada é apagado do disco. A última não sai.
pub fn remove_song_folder(path: String) -> Result<(), AppError> {
    let c = &mut data()?.config;
    let mut all = songs::folders(c);
    if all.len() > 1 {
        all.retain(|f| *f != Path::new(&path));
        c.set("songs", "dirs", all)?;
    }
    Ok(())
}

/// Pergunta uma pasta numa janela do sistema. `None` = desistiu.
pub fn pick_folder(title: String, from: Option<String>) -> Option<String> {
    let mut dialog = rfd::FileDialog::new().set_title(title);
    if let Some(dir) = from.filter(|d| Path::new(d).is_dir()) {
        dialog = dialog.set_directory(dir);
    }
    Some(shown(&dialog.pick_folder()?))
}

/// Navegadores de onde dá para usar a conta do YouTube, com o nome que o yt-dlp usa.
#[flutter_rust_bridge::frb(sync)]
pub fn cookie_browsers() -> Vec<String> {
    koq_prep::tools::BROWSERS.map(String::from).to_vec()
}

/// Pergunta o arquivo de cookies (`cookies.txt`) numa janela do sistema. `None` = desistiu.
pub fn pick_cookies_file(title: String, from: Option<String>) -> Option<String> {
    let mut dialog = rfd::FileDialog::new()
        .set_title(title)
        .add_filter("cookies.txt", &["txt"]);
    if let Some(dir) = from
        .as_deref()
        .map(Path::new)
        .and_then(Path::parent)
        .filter(|d| d.is_dir())
    {
        dialog = dialog.set_directory(dir);
    }
    Some(shown(&dialog.pick_file()?))
}

/// Pergunta um arquivo de áudio numa janela do sistema. `None` = desistiu.
pub fn pick_audio_file(title: String, from: Option<String>) -> Option<String> {
    let mut dialog = rfd::FileDialog::new()
        .set_title(title)
        .add_filter("Áudio", &["wav", "flac", "mp3", "ogg", "m4a"]);
    if let Some(dir) = from
        .as_deref()
        .map(Path::new)
        .and_then(Path::parent)
        .filter(|d| d.is_dir())
    {
        dialog = dialog.set_directory(dir);
    }
    Some(shown(&dialog.pick_file()?))
}

/// Tira um cantor da lista. As notas e gravações dele ficam; cadastrar o mesmo nome traz tudo de volta.
pub fn remove_singer(id: i64) -> Result<(), AppError> {
    let d = data()?;
    d.db.deactivate_user(id)?;
    if d.db.last_user()?.is_some_and(|u| u.id == id) {
        d.db.set_last_user(None)?;
    }
    Ok(())
}

pub struct Devices {
    pub microphones: Vec<String>,
    pub outputs: Vec<String>,
}

/// Dispositivos ligados agora.
pub fn devices() -> Result<Devices, AppError> {
    let (microphones, outputs) = koq_audio::engine::device_names()
        .map_err(|e| Problem::AudioDevice.with(format!("{e:?}")))?;
    Ok(Devices {
        microphones,
        outputs,
    })
}

/// Muda quando um dispositivo de áudio é ligado, desligado ou vira o padrão.
#[flutter_rust_bridge::frb(sync)]
pub fn devices_revision() -> u64 {
    koq_platform::devices_revision()
}

/// Tela cheia ou janela.
pub fn set_full_screen(on: bool) {
    koq_platform::set_full_screen(on);
}

/// Fecha a janela como o X dela. `false` = não há janela (fora do Windows).
#[flutter_rust_bridge::frb(sync)]
pub fn close_window() -> bool {
    koq_platform::close_window()
}

pub struct Calibration {
    /// Ida e volta (ms): o valor para a compensação de atraso.
    pub ms: f64,
    /// Sons ouvidos pelo microfone, de quantos tocados.
    pub heard: u32,
    pub played: u32,
    /// Firme o bastante para usar.
    pub steady: bool,
}

/// Microfone aberto sem música: para o medidor de nível, a calibração e ouvir a própria voz.
#[flutter_rust_bridge::frb(opaque)]
pub struct MicTest(Mic);

impl MicTest {
    pub fn open() -> Result<MicTest, AppError> {
        Mic::open().map(MicTest)
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn level_db(&self) -> f64 {
        self.0.level_db()
    }

    /// Por que o modo de som escolhido não abriu, se não abriu: o microfone está pelo Windows comum, e medir o
    /// atraso agora não vale.
    #[flutter_rust_bridge::frb(sync)]
    pub fn sound_fallback(&self) -> Option<String> {
        self.0.sound_fallback()
    }

    /// O dispositivo ou o driver parou: abrir de novo.
    #[flutter_rust_bridge::frb(sync)]
    pub fn lost(&self) -> bool {
        self.0.lost()
    }

    /// Ouvir o microfone no fone (no volume do retorno), com ou sem os efeitos de Voz e efeitos.
    /// Chamar de novo depois de mudar os efeitos ou o volume do retorno.
    pub fn listen(&self, on_: bool, effects: bool) {
        self.0.listen(on_, effects);
    }

    /// Toca sons curtos e procura cada um no microfone, que deve estar encostado no fone. Leva 13 s.
    pub fn calibrate(&self) -> Result<Calibration, AppError> {
        self.0.calibrate()
    }

    pub fn close(&self) {
        self.0.close();
    }
}

/// Usa o valor medido como compensação de atraso do modo de som escolhido.
pub fn use_calibration(ms: f64) -> Result<(), AppError> {
    let c = &mut data()?.config;
    let (delay, measured) = sound::delay_keys(sound::chosen(c));
    c.set("mic", &delay, ms.round())?;
    Ok(c.set("mic", &measured, koq_store::now())?)
}

#[cfg(test)]
mod uvr_reminder {
    use super::{UVR_PENDING, uvr_pending};

    #[test]
    fn lasts_until_uvr_shows_up() {
        let dir = std::env::temp_dir().join(format!("koq-uvr-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        assert!(!uvr_pending(&dir, None));
        std::fs::write(dir.join(UVR_PENDING), "x").unwrap();
        assert!(uvr_pending(&dir, None));
        assert!(uvr_pending(&dir, None));
        assert!(!uvr_pending(&dir, Some(dir.clone())));
        assert!(!dir.join(UVR_PENDING).exists());
        std::fs::remove_dir_all(dir).unwrap();
    }
}

#[cfg(test)]
mod curve_gap_limits {
    use super::{CURVE_GAP, CURVE_GAP_MAX, Toggle, curve_gap};
    use koq_store::config::Config;

    #[test]
    fn default_and_limits() {
        let dir = std::env::temp_dir().join(format!("koq-gap-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let mut c = Config::open(&dir.join("config.json"));
        assert_eq!(curve_gap(&c), CURVE_GAP);
        assert!(Toggle::GreenHits.read(&c));
        c.set("ui", "curve_gap_s", 2.0).unwrap();
        assert_eq!(curve_gap(&c), CURVE_GAP_MAX);
        c.set("ui", "curve_gap_s", -1.0).unwrap();
        assert_eq!(curve_gap(&c), 0.0);
        std::fs::remove_dir_all(dir).unwrap();
    }
}
