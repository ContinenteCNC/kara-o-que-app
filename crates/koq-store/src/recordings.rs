//! Gravações: um FLAC com a voz já alinhada e um JSON ao lado, no formato do Karaokê 1.x.

use crate::config::Config;
use crate::curve::SungCurve;
use crate::songs::Files;
use crate::{Result, StoreError, now, song_key, write_atomic};
use koq_core::summary::{chart, song_from_chart, song_hash};
use koq_core::ultrastar::Song;
use serde::{Deserialize, Serialize};
use serde_json::{Map, Value};
use std::path::{Path, PathBuf};
use std::time::UNIX_EPOCH;

/// Só arquivos com este `type` no JSON são nossos, e só eles podem ser apagados.
const MARKER: &str = "karaoke_recording";
pub const DEFAULT_MAX_MB: f64 = 2000.0;
/// Tamanho estimado do FLAC por segundo de música a 48 kHz (medido no 1.x: ~14 MB por música).
pub const BYTES_PER_SECOND: u64 = 60_000;

/// Arquivo usado na gravação; tamanho e data dizem depois se ainda é o mesmo.
#[derive(Clone, Debug, PartialEq, Eq, Serialize, Deserialize)]
pub struct FileMark {
    pub path: PathBuf,
    pub size: Option<u64>,
    pub mtime: Option<u64>,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum FileState {
    Same,
    Changed,
    Missing,
}

impl FileMark {
    pub fn of(path: &Path) -> Result<Self> {
        let path = std::path::absolute(path)?;
        let (size, mtime) = stat(&path).unzip();
        Ok(Self { path, size, mtime })
    }

    pub fn check(&self) -> FileState {
        match stat(&self.path) {
            None => FileState::Missing,
            Some((size, mtime)) if self.size == Some(size) && self.mtime == Some(mtime) => {
                FileState::Same
            }
            Some(_) if self.size.is_none() => FileState::Same,
            Some(_) => FileState::Changed,
        }
    }
}

fn stat(path: &Path) -> Option<(u64, u64)> {
    let m = std::fs::metadata(path).ok()?;
    let mtime = m.modified().ok()?.duration_since(UNIX_EPOCH).ok()?;
    Some((m.len(), mtime.as_secs()))
}

/// O JSON da gravação. O que não é usado aqui fica em `other`.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct Meta {
    /// Preenchidos por [`save`]: a marca de que é nosso e o nome do FLAC, na mesma pasta.
    #[serde(rename = "type")]
    pub kind: String,
    pub file: String,
    pub song_txt: PathBuf,
    pub artist: String,
    pub title: String,
    /// `None` = sem faixas separadas: tocou a música completa.
    pub instrumental: Option<FileMark>,
    pub vocals_original: Option<FileMark>,
    pub mix: Option<FileMark>,
    pub user: Option<String>,
    /// Hora local, `2026-12-17T21:30:00`.
    pub started_at: String,
    pub finished_at: Option<String>,
    pub samplerate: u32,
    pub channels: u32,
    pub length_samples: u64,
    pub sung_seconds: f64,
    /// Trechos cantados, na ordem: ponto da música quando a voz CHEGOU ao programa e duração, em
    /// amostras. No FLAC ela está `latency_applied_samples` antes.
    pub segments: Vec<[i64; 2]>,
    /// Algum trecho foi cantado mais de uma vez.
    pub retakes: bool,
    pub latency_applied_samples: i64,
    pub latency_applied_ms: f64,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub score: Option<i64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub score_pct: Option<f64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub score_calc: Option<i64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub precision: Option<f64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub coverage: Option<f64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub completed: Option<bool>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub ranked: Option<bool>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub seeks: Option<i64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub transpose: Option<i32>,
    /// Andamento em % do original; sem valor = original.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub speed: Option<u32>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub fold_octave: Option<bool>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub mic_delay_ms: Option<f64>,
    /// Dificuldade dos mostradores ([`koq_core::momentum::Mode::code`]); sem valor = de antes da 0.25.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub gauge_mode: Option<u8>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub karaoke_version: Option<String>,
    /// O que basta para ouvir a gravação se a música sair do PC. Desde a 0.20.4.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub recipe: Option<Recipe>,
    #[serde(flatten)]
    pub other: Map<String, Value>,
}

/// As notas da música e de onde ela veio: dá para criar a escala de novo, baixar a mesma versão ou mostrar as notas.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct Recipe {
    /// [`koq_core::summary::song_hash`].
    pub hash: String,
    /// [`koq_core::summary::chart`].
    pub chart: String,
    /// Começo da primeira nota (s), no andamento original.
    pub start_s: f64,
    /// Som da escala de treino ("piano", "synth").
    #[serde(skip_serializing_if = "Option::is_none")]
    pub sound: Option<String>,
    /// Pausa entre repetições da escala, se não é a padrão (ms): o `chart` é sempre o da padrão.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub rest_ms: Option<u32>,
    /// Número da música no USDB.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub usdb: Option<u32>,
}

impl Recipe {
    /// `song` no tom e no andamento originais.
    pub fn of(song: &Song, usdb: Option<u32>) -> Self {
        Self {
            hash: song_hash(song),
            chart: chart(song),
            start_s: start_of(song),
            sound: song.tag(koq_core::scale::TAG).map(str::to_owned),
            rest_ms: koq_core::scale::rest_of(song),
            usdb,
        }
    }
}

/// Começo da primeira nota que pontua (s).
pub fn start_of(song: &Song) -> f64 {
    let first = song.notes.iter().find(|n| n.kind.pitched());
    first.map_or(0.0, |n| n.start)
}

/// O que se sabe só depois de cantar.
#[derive(Clone, Copy, Debug)]
pub struct Sung<'a> {
    /// Amostras por segundo, e amostras da música inteira.
    pub rate: u32,
    pub length: usize,
    /// Trechos no tempo do FLAC: ponto da música e duração, em amostras.
    pub segments: &'a [[i64; 2]],
    pub retakes: bool,
    /// Atraso total já descontado.
    pub latency_ms: f64,
}

impl Meta {
    /// Uma gravação desta música, terminada agora. Faltam cantor, nota e programa.
    pub fn new(
        txt: &Path,
        song: &Song,
        files: &Files,
        started_at: String,
        sung: &Sung,
    ) -> Result<Self> {
        let mark = |p: &Option<PathBuf>| p.as_deref().map(FileMark::of).transpose();
        let latency = (sung.latency_ms / 1000.0 * f64::from(sung.rate)).round() as i64;
        let total: i64 = sung.segments.iter().map(|s| s[1]).sum();
        let hundredths = |v: f64| (v * 100.0).round() / 100.0;
        // O 1.x anota o ponto da música quando a voz chega; o nosso já vem sem a latência.
        let segments = sung.segments.iter().map(|s| [s[0] + latency, s[1]]);
        let mut meta = Self {
            song_txt: std::path::absolute(txt)?,
            artist: song.tag("ARTIST").unwrap_or("?").into(),
            title: song.tag("TITLE").unwrap_or("?").into(),
            mix: mark(&files.mix)?,
            started_at,
            finished_at: Some(now()),
            samplerate: sung.rate,
            channels: 1,
            length_samples: sung.length as u64,
            sung_seconds: hundredths(total as f64 / f64::from(sung.rate)),
            retakes: sung.retakes,
            segments: segments.collect(),
            latency_applied_samples: latency,
            latency_applied_ms: hundredths(sung.latency_ms),
            ..Self::default()
        };
        // Só as faixas que tocaram: sem a voz separada, foi a música completa.
        if files
            .playable()
            .is_some_and(|p| Some(p.0) != files.mix.as_deref())
        {
            meta.instrumental = mark(&files.instrumental)?;
            meta.vocals_original = mark(&files.vocals)?;
        }
        Ok(meta)
    }

    /// Quanta música foi pulada (s; o que se voltou desconta), se nenhum pulo passou por uma nota que pontua. `None` = algum
    /// passou, ou não dá para saber: sem a receita, ou fora do andamento (ou da pausa da escala) em que ela está.
    pub fn rests_skipped(&self) -> Option<f64> {
        /// Uma diferença menor é áudio perdido ou o acerto dos relógios, não um pulo (s).
        const AHEAD: f64 = 0.25;
        const BACK: f64 = 0.05;
        let recipe = self.recipe.as_ref()?;
        if self.speed.is_some_and(|s| s != 100) || recipe.rest_ms.is_some() || self.samplerate == 0
        {
            return None;
        }
        let song = song_from_chart(&recipe.chart, recipe.start_s, "", "")?;
        let seconds = |samples: i64| samples as f64 / f64::from(self.samplerate);
        let mut skipped = 0.0;
        for pair in self.segments.windows(2) {
            // Sem a latência, para voltar ao ponto da música em que a voz foi cantada.
            let from = seconds(pair[0][0] + pair[0][1] - self.latency_applied_samples);
            let to = seconds(pair[1][0] - self.latency_applied_samples);
            if (-BACK..AHEAD).contains(&(to - from)) {
                continue;
            }
            if !song.only_rests(from, to) {
                return None;
            }
            skipped += to - from;
        }
        Some(skipped)
    }

    /// 0 a 10000; as gravações mais antigas só tinham a nota em %.
    pub fn points(&self) -> Option<i64> {
        self.score
            .or_else(|| Some((self.score_pct? * 100.0).round_ties_even() as i64))
    }
}

#[derive(Clone, Debug)]
pub struct Recording {
    pub flac: PathBuf,
    pub json: PathBuf,
    /// Espaço em disco, com o JSON e o cache da curva.
    pub bytes: u64,
    pub meta: Meta,
}

/// Por que uma gravação não pode ser ouvida.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Problem {
    VoiceMissing,
    SongMissing,
    MusicMissing,
}

impl Recording {
    pub fn open(json: &Path) -> Result<Self> {
        let meta: Meta = serde_json::from_slice(&std::fs::read(json)?)?;
        if meta.kind != MARKER {
            return Err(StoreError::NotFound);
        }
        let file = if meta.file.is_empty() {
            json.with_extension("flac")
        } else {
            json.with_file_name(&meta.file)
        };
        let mut r = Self {
            flac: file,
            json: json.to_owned(),
            bytes: 0,
            meta,
        };
        r.bytes = r.files().iter().filter_map(|p| stat(p)).map(|s| s.0).sum();
        Ok(r)
    }

    fn files(&self) -> [PathBuf; 4] {
        let mut old_curve = self.flac.clone().into_os_string();
        old_curve.push(".pitch.npz");
        [
            self.flac.clone(),
            self.json.clone(),
            old_curve.into(),
            self.curve_file(),
        ]
    }

    /// A curva medida ao vivo, desde a 0.20.
    pub fn curve_file(&self) -> PathBuf {
        self.flac.with_extension("curva")
    }

    pub fn save_curve(&self, curve: &SungCurve) -> Result<()> {
        Ok(std::fs::write(self.curve_file(), curve.to_bytes())?)
    }

    /// `None` = gravação de antes da 0.20, ou o arquivo está estragado.
    pub fn curve(&self) -> Option<SungCurve> {
        SungCurve::from_bytes(&std::fs::read(self.curve_file()).ok()?)
    }

    pub fn problem(&self) -> Option<Problem> {
        let m = &self.meta;
        let music = m.instrumental.as_ref().or(m.mix.as_ref());
        if !self.flac.is_file() {
            Some(Problem::VoiceMissing)
        } else if !m.song_txt.is_file() {
            Some(Problem::SongMissing)
        } else if music.is_none_or(|f| f.check() == FileState::Missing) {
            Some(Problem::MusicMissing)
        } else {
            None
        }
    }

    /// Grava o JSON de novo, com o que mudou em `meta`.
    pub fn save_meta(&self) -> Result<()> {
        write_atomic(&self.json, &serde_json::to_vec_pretty(&self.meta)?)
    }

    /// A música voltou ao PC em `txt`: a gravação passa a usar esses arquivos. `false` = a música não tem áudio.
    pub fn relink(&mut self, txt: &Path, song: &Song) -> Result<bool> {
        let files = Files::of(txt, song);
        let Some((music, vocal)) = files.playable() else {
            return Ok(false);
        };
        self.meta.song_txt = std::path::absolute(txt)?;
        self.meta.instrumental = Some(FileMark::of(music)?);
        self.meta.vocals_original = vocal.map(FileMark::of).transpose()?;
        self.meta.mix = None;
        Ok(true)
    }

    /// Apaga o FLAC, o JSON e as curvas.
    pub fn delete(&self) -> Result<()> {
        for path in self.files() {
            match std::fs::remove_file(path) {
                Err(e) if e.kind() != std::io::ErrorKind::NotFound => return Err(e.into()),
                _ => {}
            }
        }
        Ok(())
    }
}

/// Pasta das gravações novas: a escolhida em Configurações ou `Documentos/Kara-o-que/Gravações`. Com uma pasta de dados de
/// teste, fica dentro dela: um teste nunca grava na Documentos de verdade.
pub fn folder(config: &Config, data_dir: &Path) -> PathBuf {
    match config.get::<PathBuf>("recordings", "dir") {
        Some(dir) => data_dir.join(dir),
        None if crate::is_standard(data_dir) => crate::songs::documents().join("Gravações"),
        None => first_folder(data_dir),
    }
}

/// O padrão até a 0.28.1.
fn first_folder(data_dir: &Path) -> PathBuf {
    data_dir.join("recordings")
}

/// Os padrões de antes que existem: o até a 0.28.1 e o de um instalador de teste da 0.28.2.
fn earlier_folders(data_dir: &Path) -> Vec<PathBuf> {
    let mut all = vec![first_folder(data_dir)];
    if crate::is_standard(data_dir) {
        all.push(crate::songs::old_documents().join("Gravações"));
    }
    all.retain(|f| f.is_dir());
    all
}

/// Pastas de antes (do Karaokê 1.x, as trocadas em Configurações e o padrão até a 0.28.1): as gravações são ouvidas lá, e
/// o limite de espaço não vale para elas.
pub fn old_folders(config: &Config, data_dir: &Path) -> Vec<PathBuf> {
    let mut old: Vec<PathBuf> = config.get("recordings", "old_dirs").unwrap_or_default();
    for f in earlier_folders(data_dir) {
        if !old.contains(&f) {
            old.push(f);
        }
    }
    let now = folder(config, data_dir);
    old.retain(|f| *f != now);
    old
}

/// Gravação que este programa pode completar; as do 1.x são só lidas.
pub fn is_ours(json: &Path, config: &Config, data_dir: &Path) -> bool {
    let earlier = earlier_folders(data_dir);
    json.starts_with(folder(config, data_dir)) || earlier.iter().any(|f| json.starts_with(f))
}

/// Gravações das pastas dadas, da mais nova para a mais antiga. Arquivo que não é nosso é ignorado.
pub fn list<P: AsRef<Path>>(folders: &[P]) -> Vec<Recording> {
    let files = folders.iter().filter_map(|f| std::fs::read_dir(f).ok());
    let mut all: Vec<Recording> = files
        .flatten()
        .filter_map(|e| Some(e.ok()?.path()))
        .filter(|p| {
            p.extension()
                .is_some_and(|e| e.eq_ignore_ascii_case("json"))
        })
        .filter_map(|p| Recording::open(&p).ok())
        .collect();
    all.sort_by(|a, b| (&b.meta.started_at, &b.flac).cmp(&(&a.meta.started_at, &a.flac)));
    all
}

/// As mais antigas que precisam sair de `folder` para caberem mais `incoming` bytes em `max_mb`.
/// Não apaga nada: a tela avisa antes, e só se apaga depois de salvar a nova.
pub fn plan_cleanup(folder: &Path, max_mb: f64, incoming: u64) -> Vec<Recording> {
    let mut all = list(&[folder]);
    let limit = (max_mb * 1_048_576.0) as u64;
    let mut total = incoming + all.iter().map(|r| r.bytes).sum::<u64>();
    let mut out = Vec::new();
    while total > limit
        && let Some(oldest) = all.pop()
    {
        total -= oldest.bytes;
        out.push(oldest);
    }
    out
}

/// Salva uma gravação em `folder`. `write_flac` grava a voz no caminho que recebe. O JSON vem por
/// último: se algo falhar no meio, não sobra uma gravação pela metade na lista.
pub fn save<E: Into<StoreError>>(
    folder: &Path,
    mut meta: Meta,
    write_flac: impl FnOnce(&Path) -> std::result::Result<(), E>,
) -> Result<Recording> {
    std::fs::create_dir_all(folder)?;
    let stamp: String = meta
        .started_at
        .chars()
        .filter(|c| *c != ':')
        .map(|c| if c == 'T' { '_' } else { c })
        .collect();
    let base = format!(
        "{stamp}_{}",
        safe_name(&format!("{} - {}", meta.artist, meta.title))
    );
    let name = (1..)
        .map(|i| match i {
            1 => base.clone(),
            _ => format!("{base} ({i})"),
        })
        .find(|n| !folder.join(format!("{n}.flac")).exists())
        .expect("sempre há um nome livre");
    let flac = folder.join(format!("{name}.flac"));
    let part = folder.join(format!("{name}.flac.parte"));
    if let Err(e) = write_flac(&part) {
        let _ = std::fs::remove_file(&part);
        return Err(e.into());
    }
    std::fs::rename(&part, &flac)?;
    meta.kind = MARKER.into();
    meta.file = format!("{name}.flac");
    let json = folder.join(format!("{name}.json"));
    write_atomic(&json, &serde_json::to_vec_pretty(&meta)?)?;
    Recording::open(&json)
}

/// Troca o que o Windows não aceita em nomes de arquivo.
pub fn safe_name(text: &str) -> String {
    let clean: String = text
        .chars()
        .map(|c| match c {
            '<' | '>' | ':' | '"' | '/' | '\\' | '|' | '?' | '*' | '\0'..='\x1f' => '_',
            c => c,
        })
        .collect();
    let clean: String = clean.trim_matches([' ', '.']).chars().take(80).collect();
    let clean = clean.trim_end_matches([' ', '.']);
    if clean.is_empty() { "musica" } else { clean }.to_owned()
}

/// Gravações de uma música e/ou de um cantor.
pub fn of(all: Vec<Recording>, song_txt: Option<&Path>, user: Option<&str>) -> Vec<Recording> {
    let song = song_txt.and_then(|s| song_key(s).ok());
    let mut all = all;
    all.retain(|r| {
        let name = r.meta.user.as_deref().unwrap_or("");
        song.as_ref()
            .is_none_or(|s| song_key(&r.meta.song_txt).is_ok_and(|k| k == *s))
            && user.is_none_or(|u| name.to_lowercase() == u.to_lowercase())
    });
    all
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::tests::Folder;

    fn meta(at: &str, user: &str) -> Meta {
        Meta {
            started_at: at.into(),
            artist: "AC/DC".into(),
            title: "O quê?".into(),
            user: Some(user.into()),
            song_txt: "musica.txt".into(),
            ..Meta::default()
        }
    }

    fn write(bytes: usize) -> impl FnOnce(&Path) -> std::io::Result<()> {
        move |p| std::fs::write(p, vec![0; bytes])
    }

    #[test]
    fn a_recording_finds_its_song_again() {
        let dir = Folder::new("recipe");
        let d = &dir.path;
        let text =
            "#ARTIST:A\n#TITLE:T\n#MP3:a.mp3\n#BPM:300\n#GAP:1500\n: 0 4 2 la\n* 4 4 5 la\nE\n";
        let song = Song::parse(text.as_bytes()).unwrap();
        let mut m = meta("2026-12-23T10:00:00", "Ana");
        m.recipe = Some(Recipe::of(&song, Some(77)));
        let saved = save(d, m, write(10)).unwrap();
        assert_eq!(saved.problem(), Some(Problem::SongMissing));
        let mut r = Recording::open(&saved.json).unwrap();
        let recipe = r.meta.recipe.clone().unwrap();
        assert_eq!((recipe.usdb, recipe.start_s), (Some(77), 1.5));
        assert_eq!(recipe.sound, None);
        // Voltou, noutra pasta.
        let folder = d.join("outra");
        std::fs::create_dir_all(&folder).unwrap();
        let txt = folder.join("m.txt");
        std::fs::write(&txt, text).unwrap();
        assert!(!r.relink(&txt, &song).unwrap());
        std::fs::write(folder.join("a.mp3"), "x").unwrap();
        assert!(r.relink(&txt, &song).unwrap());
        r.save_meta().unwrap();
        let again = Recording::open(&saved.json).unwrap();
        assert_eq!(again.problem(), None);
        assert_eq!(again.meta.recipe, r.meta.recipe);
        assert_eq!(again.meta.user.as_deref(), Some("Ana"));
    }

    #[test]
    fn new_recordings_go_to_documents_and_the_old_ones_stay_listed() {
        let dir = Folder::new("recordings-folders");
        let d = &dir.path;
        let mut c = Config::open(&d.join("config.json"));
        // Pasta de dados de teste: tudo dentro dela.
        let first = d.join("recordings");
        assert_eq!(folder(&c, d), first);
        std::fs::create_dir_all(&first).unwrap();
        assert!(old_folders(&c, d).is_empty());
        // A de verdade: Documentos.
        let real = crate::own_folder("Kara-o-que");
        assert_eq!(
            folder(&c, &real),
            crate::songs::documents().join("Gravações")
        );
        // Com outra pasta escolhida, a de antes continua na lista, uma vez só, e ainda é nossa.
        let chosen = d.join("outra");
        c.set("recordings", "dir", &chosen).unwrap();
        assert_eq!(folder(&c, d), chosen);
        assert_eq!(old_folders(&c, d), std::slice::from_ref(&first));
        c.set("recordings", "old_dirs", [&first, &chosen]).unwrap();
        assert_eq!(old_folders(&c, d), std::slice::from_ref(&first));
        assert!(is_ours(&first.join("a.json"), &c, d));
        assert!(!is_ours(&d.join("do 1.x").join("a.json"), &c, d));
    }

    #[test]
    fn saves_lists_and_makes_room_from_the_oldest() {
        let dir = Folder::new("recordings");
        let d = &dir.path;
        for (i, user) in ["Ana", "Beto", "Ana"].iter().enumerate() {
            let m = meta(&format!("2026-12-0{}T10:00:00", i + 1), user);
            save(d, m, write(1_000_000)).unwrap();
        }
        std::fs::write(d.join("outro.json"), r#"{"type": "x"}"#).unwrap();
        std::fs::write(d.join("quebrado.json"), "{").unwrap();
        let all = list(&[d]);
        assert_eq!(all.len(), 3);
        assert!(
            all[0]
                .flac
                .ends_with("2026-12-03_100000_AC_DC - O quê_.flac")
        );
        assert!(all[0].bytes > 1_000_000);
        assert_eq!(of(all.clone(), None, Some("ana")).len(), 2);
        assert_eq!(of(all, Some(Path::new("./musica.txt")), None).len(), 3);

        assert!(plan_cleanup(d, 10.0, 1_000_000).is_empty());
        let out = plan_cleanup(d, 3.0, 1_000_000);
        assert_eq!(out.len(), 1);
        assert_eq!(out[0].meta.started_at, "2026-12-01T10:00:00");
        // A curva cantada anda com a gravação.
        assert_eq!(out[0].curve(), None);
        let curve = SungCurve {
            points: vec![(1.0, Some(2.0))],
            ..SungCurve::default()
        };
        out[0].save_curve(&curve).unwrap();
        assert_eq!(out[0].curve(), Some(curve));
        out[0].delete().unwrap();
        assert!(!out[0].curve_file().exists());
        assert_eq!(list(&[d]).len(), 2);
        assert!(d.join("outro.json").exists());
    }

    #[test]
    fn failing_or_repeating_never_loses_a_recording() {
        let dir = Folder::new("recordings-fail");
        let d = &dir.path;
        let m = meta("2026-12-01T10:00:00", "Ana");
        let fail = |p: &Path| {
            std::fs::write(p, "x")?;
            Err(std::io::Error::other("disco cheio"))
        };
        assert!(save(d, m.clone(), fail).is_err());
        assert_eq!(std::fs::read_dir(d).unwrap().count(), 0);
        let a = save(d, m.clone(), write(1)).unwrap();
        let b = save(d, m, write(2)).unwrap();
        assert_ne!(a.flac, b.flac);
        assert_eq!(list(&[d]).len(), 2);
    }

    #[test]
    fn reads_the_old_json_and_keeps_its_extras() {
        let text = r#"{"type": "karaoke_recording", "file": "a.flac", "instrumental": null,
            "user": null, "score_pct": 62.345, "segments": [[0, 10], [5, 3]], "error": null,
            "mic_delay_ms": 60, "gain_baked_db": 3}"#;
        let m: Meta = serde_json::from_str(text).unwrap();
        assert_eq!(m.points(), Some(6234));
        assert_eq!(m.segments[1], [5, 3]);
        assert_eq!(m.other["gain_baked_db"], 3);
        let again: Meta = serde_json::from_str(&serde_json::to_string(&m).unwrap()).unwrap();
        assert_eq!(again, m);
    }

    #[test]
    fn says_why_it_cannot_play() {
        let dir = Folder::new("recordings-problem");
        let d = &dir.path;
        let (txt, mp3) = (d.join("m.txt"), d.join("m.mp3"));
        std::fs::write(&txt, "x").unwrap();
        std::fs::write(&mp3, "x").unwrap();
        let mut m = meta("2026-12-01T10:00:00", "Ana");
        m.song_txt = txt.clone();
        m.mix = Some(FileMark::of(&mp3).unwrap());
        let r = save(d, m, write(1)).unwrap();
        assert_eq!(r.problem(), None);
        std::fs::write(&mp3, "mudou").unwrap();
        assert_eq!(r.meta.mix.as_ref().unwrap().check(), FileState::Changed);
        std::fs::remove_file(&mp3).unwrap();
        assert_eq!(r.problem(), Some(Problem::MusicMissing));
        std::fs::remove_file(&txt).unwrap();
        assert_eq!(r.problem(), Some(Problem::SongMissing));
        std::fs::remove_file(&r.flac).unwrap();
        assert_eq!(r.problem(), Some(Problem::VoiceMissing));
    }
}
