//! Uma música criada aqui: o que a pessoa escreveu, o que a análise achou e o que a mão corrigiu.

use crate::files::{curve_bytes, read_curve, save};
use crate::studio::criteria::{self, Criteria, Stage as Redo};
use crate::studio::curve::Curve;
use crate::studio::edit::{self, Box};
use crate::studio::notes::Sung;
use crate::studio::review::{self, Options};
use crate::studio::txt;
use crate::studio::words::{Lang, clean, guess_lang};
use crate::{CreateError, Result};
use koq_prep::inbox::video_id;
use koq_store::recordings::safe_name;
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

/// Dentro da pasta da música; a lista de músicas pula as que começam com ponto.
pub const FOLDER: &str = ".studio";
const INFO: &str = "criacao.json";
const ANALYSIS: &str = "analise.json";
const CURVE: &str = "curva.bin";
const HAND: &str = "correcoes.json";
const NEEDLE: &str = "agulha.txt";
const FORMAT: &str = "koq-studio 1";
/// Sobe quando a análise muda sem mudar os critérios: as músicas de antes aparecem desatualizadas.
const RULES: u32 = 1;
/// Certeza mínima para avisar que a voz é de outro idioma.
const VOICE_SURE: f64 = 0.6;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Stage {
    /// Ainda não analisada.
    #[default]
    New,
    /// Falta a pessoa conferir a letra completa.
    Lyrics,
    /// Tem `.txt`: já dá para cantar.
    Ready,
}

#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct Audio {
    pub music: Option<String>,
    pub vocals: Option<String>,
    pub instrumental: Option<String>,
}

/// De onde veio a letra.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub struct Source {
    pub artist: String,
    pub title: String,
}

#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct Info {
    pub format: String,
    pub title: String,
    pub artist: String,
    /// `None` = nem a letra disse; a voz vai dizer.
    pub lang: Option<Lang>,
    pub lang_auto: bool,
    /// O que a pessoa colou.
    pub written: String,
    /// Achar pela gravação a ordem em que a letra é cantada.
    pub check_order: bool,
    /// A letra completa, uma frase por linha.
    pub lyrics: String,
    pub audio: Audio,
    /// Código do vídeo no YouTube.
    pub video: Option<String>,
    pub stage: Stage,
    /// Segundos desde 1970.
    pub created: u64,
    pub source: Option<Source>,
    /// O idioma que a voz parece ter, e a certeza.
    pub voice_lang: Option<(String, f64)>,
    /// O modelo que separou a voz, se foi o programa.
    pub separated_with: Option<String>,
    /// Os critérios de cada etapa já feita. `None` = não se sabe: não conta como desatualizada.
    pub heard_with: Option<Criteria>,
    pub made_with: Option<Criteria>,
    /// [`RULES`] da última análise.
    pub rules: Option<u32>,
    /// Alturas escolhidas para as sílabas em dúvida.
    pub choices: BTreeMap<usize, i32>,
    /// Correções que passaram para a última análise, e notas novas que saíram por causa delas.
    pub carried: Option<(usize, usize)>,
    /// Nome da pasta no Studio antigo, se veio de lá.
    pub from_old: Option<String>,
    /// SHA-256 do `.txt` que o programa gravou: diferente = alguém mexeu nele por fora.
    pub written_txt: Option<String>,
}

#[derive(Clone, Debug, Default, Serialize, Deserialize)]
pub struct Analysis {
    pub sung: Vec<Sung>,
    pub options: Vec<Options>,
}

/// O que a pessoa preenche na tela.
#[derive(Clone, Debug, Default)]
pub struct New {
    pub title: String,
    pub artist: String,
    pub lang: Option<Lang>,
    pub lyrics: String,
    pub check_order: bool,
    pub video: Option<String>,
    pub music: Option<PathBuf>,
    pub vocals: Option<PathBuf>,
    pub instrumental: Option<PathBuf>,
    pub source: Option<Source>,
}

/// O que mudou desde que a música foi feita.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Outdated {
    /// Modelo de separação de antes e de agora.
    pub model: Option<(String, String)>,
    /// Critério, valor de antes e de agora.
    pub lyrics: Vec<(&'static str, f64, f64)>,
    pub notes: Vec<(&'static str, f64, f64)>,
    /// A análise do programa mudou.
    pub rules: bool,
}

impl Outdated {
    pub fn any(&self) -> bool {
        self.model.is_some() || !self.lyrics.is_empty() || !self.notes.is_empty() || self.rules
    }
}

#[derive(Clone, Debug)]
pub struct Project {
    /// A pasta da música.
    pub dir: PathBuf,
    pub info: Info,
}

impl Project {
    pub fn open(dir: &Path) -> Result<Self> {
        let info: Info = serde_json::from_slice(&std::fs::read(dir.join(FOLDER).join(INFO))?)?;
        if info.format != FORMAT {
            return Err(CreateError::Storage(info.format));
        }
        Ok(Self {
            dir: dir.to_owned(),
            info,
        })
    }

    /// Cria a pasta da música em `root` e copia para ela os áudios escolhidos.
    /// A pasta da música criada aqui de que este `.txt` é o resultado.
    pub fn of_txt(txt: &Path) -> Option<PathBuf> {
        let dir = txt.parent()?;
        let ours = txt.file_stem() == dir.file_name() && dir.join(FOLDER).join(INFO).is_file();
        ours.then(|| dir.to_path_buf())
    }

    pub fn create(root: &Path, new: New) -> Result<Self> {
        let tidy = |t: &str| t.split_whitespace().collect::<Vec<_>>().join(" ");
        let (title, artist) = (tidy(&new.title), tidy(&new.artist));
        let lyrics = clean(&new.lyrics);
        if title.is_empty() || artist.is_empty() || lyrics.is_empty() {
            return Err(CreateError::MissingText);
        }
        let link = new.video.filter(|v| !v.trim().is_empty());
        let video = link
            .map(|v| video_id(v.trim()).ok_or(CreateError::NotAVideo))
            .transpose()?;
        if video.is_none() && new.music.is_none() && new.vocals.is_none() {
            return Err(CreateError::MissingAudio);
        }
        for file in [&new.music, &new.vocals, &new.instrumental]
            .into_iter()
            .flatten()
        {
            if koq_media::decode::duration(file).is_none_or(|s| s < 1.0) {
                let name = file.file_name().unwrap_or_default();
                return Err(CreateError::Unreadable(name.to_string_lossy().into_owned()));
            }
        }
        let dir = free_folder(root, &safe_name(&format!("{artist} - {title}")));
        std::fs::create_dir_all(dir.join(FOLDER))?;
        let mut project = Self {
            info: Info {
                format: FORMAT.into(),
                lang: new.lang.or_else(|| guess_lang(&new.lyrics)),
                lang_auto: new.lang.is_none(),
                title,
                artist,
                lyrics: lyrics.join("\n"),
                written: new.lyrics,
                check_order: new.check_order,
                video,
                created: now(),
                source: new.source,
                ..Info::default()
            },
            dir,
        };
        let copied = (|| {
            project.info.audio = Audio {
                music: project.bring(new.music.as_deref(), "")?,
                vocals: project.bring(new.vocals.as_deref(), " (Vocals)")?,
                instrumental: project.bring(new.instrumental.as_deref(), " (Instrumental)")?,
            };
            project.save()
        })();
        if copied.is_err() {
            // Acabou de nascer: nada da pessoa se perde.
            let _ = std::fs::remove_dir_all(&project.dir);
        }
        copied.map(|()| project)
    }

    fn bring(&self, from: Option<&Path>, end: &str) -> Result<Option<String>> {
        let Some(from) = from else { return Ok(None) };
        let ext = from.extension().unwrap_or_default().to_string_lossy();
        let name = format!("{}{end}.{}", self.name(), ext.to_lowercase());
        std::fs::copy(from, self.dir.join(&name))?;
        Ok(Some(name))
    }

    pub fn name(&self) -> String {
        let name = self.dir.file_name().unwrap_or_default();
        name.to_string_lossy().into_owned()
    }

    pub fn txt(&self) -> PathBuf {
        self.dir.join(format!("{}.txt", self.name()))
    }

    pub fn aux(&self, name: &str) -> PathBuf {
        self.dir.join(FOLDER).join(name)
    }

    pub fn file(&self, name: Option<&String>) -> Option<PathBuf> {
        name.map(|n| self.dir.join(n)).filter(|p| p.is_file())
    }

    pub fn save(&self) -> Result<()> {
        save(&self.aux(INFO), &serde_json::to_vec_pretty(&self.info)?)
    }

    /// O idioma da letra não é o da música, ou o da voz, com esta certeza.
    pub fn other_language(&self) -> Option<String> {
        let lang = self.info.lang?.code();
        let voice = self.info.voice_lang.as_ref();
        let voice = voice.filter(|(code, sure)| code != lang && *sure >= VOICE_SURE);
        let text = guess_lang(&self.info.lyrics)
            .map(Lang::code)
            .filter(|t| *t != lang);
        voice.map(|v| v.0.clone()).or(text.map(String::from))
    }

    /// `model` = o de separação escolhido no programa.
    pub fn outdated(&self, c: &Criteria, model: &str) -> Outdated {
        let changed = |with: &Option<Criteria>, stage: Redo| -> Vec<_> {
            let Some(with) = with else { return Vec::new() };
            let items = criteria::items().into_iter().filter(|i| i.stage == stage);
            items
                .filter_map(|i| Some((i.key, with.get(i.key)?, c.get(i.key)?)))
                .filter(|(_, was, now)| was != now)
                .collect()
        };
        let used = self.info.separated_with.as_deref();
        Outdated {
            model: used
                .filter(|m| *m != model)
                .map(|m| (m.to_owned(), model.to_owned())),
            lyrics: changed(&self.info.heard_with, Redo::Lyrics),
            notes: changed(&self.info.made_with, Redo::Notes),
            rules: self.info.rules.is_some_and(|r| r != RULES),
        }
    }

    pub fn analysis(&self) -> Result<Analysis> {
        Ok(serde_json::from_slice(&std::fs::read(self.aux(ANALYSIS))?)?)
    }

    pub fn curve(&self) -> Result<Curve> {
        read_curve(&self.aux(CURVE))
    }

    /// As notas do programa, com as alturas que a pessoa escolheu.
    pub fn program(&self, a: &Analysis) -> Vec<Box> {
        let mut sung = a.sung.clone();
        for (syllable, pitch) in &self.info.choices {
            if let Some(s) = sung.get_mut(*syllable) {
                review::choose(s, *pitch);
            }
        }
        edit::boxes(&sung)
    }

    pub fn corrected(&self) -> bool {
        self.aux(HAND).is_file()
    }

    /// Onde a pessoa parou no editor (s).
    pub fn needle(&self) -> f64 {
        let text = std::fs::read_to_string(self.aux(NEEDLE)).ok();
        text.and_then(|t| t.trim().parse().ok()).unwrap_or(0.0)
    }

    pub fn keep_needle(&self, t: f64) -> Result<()> {
        save(&self.aux(NEEDLE), format!("{t:.2}").as_bytes())
    }

    /// As notas corrigidas à mão, se houver.
    pub fn hand(&self) -> Result<Option<Vec<Box>>> {
        match std::fs::read(self.aux(HAND)) {
            Ok(bytes) => Ok(Some(serde_json::from_slice(&bytes)?)),
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => Ok(None),
            Err(e) => Err(e.into()),
        }
    }

    /// `None` volta às notas do programa. As correções de antes ficam guardadas ao lado.
    pub fn save_hand(&mut self, notes: Option<&[Box]>) -> Result<()> {
        if let Some(notes) = notes {
            // Recusa antes de gravar.
            edit::lines(notes)?;
            save(&self.aux(HAND), &serde_json::to_vec(notes)?)?;
        } else {
            self.put_away(HAND)?;
        }
        self.info.carried = None;
        self.write_txt()
    }

    /// `None` volta à altura do programa.
    pub fn choose(&mut self, syllable: usize, pitch: Option<i32>) -> Result<()> {
        match pitch {
            Some(p) => self.info.choices.insert(syllable, p),
            None => self.info.choices.remove(&syllable),
        };
        self.write_txt()
    }

    /// Análise pronta. As correções à mão passam para as notas novas.
    pub fn finish(&mut self, a: &Analysis, curve: &Curve, c: &Criteria) -> Result<()> {
        if a.sung.iter().all(|s| s.parts.is_empty()) {
            return Err(CreateError::NoNotes);
        }
        let mut carried = None;
        if let Some(hand) = self.hand()?
            && let Ok(old) = self.analysis()
        {
            let (old, new) = (self.program(&old), edit::boxes(&a.sung));
            let kept = edit::carry(&old, &hand, &new);
            self.put_away(HAND)?;
            if let Some(kept) = kept
                && edit::lines(&kept).is_ok()
            {
                let mine = edit::diff(&old, &hand).0.len();
                carried = Some((mine, (new.len() + mine).saturating_sub(kept.len())));
                save(&self.aux(HAND), &serde_json::to_vec(&kept)?)?;
            }
        }
        save(&self.aux(ANALYSIS), &serde_json::to_vec(a)?)?;
        save(&self.aux(CURVE), &curve_bytes(curve))?;
        self.info.choices.clear();
        self.info.carried = carried;
        self.info.made_with = Some(c.clone());
        self.info.rules = Some(RULES);
        self.info.stage = Stage::Ready;
        self.write_txt()
    }

    /// A letra vai ser conferida de novo: as correções à mão não servem mais e ficam guardadas.
    pub fn propose(&mut self, lyrics: Vec<String>, c: &Criteria) -> Result<()> {
        self.put_away(HAND)?;
        self.info.lyrics = lyrics.join("\n");
        self.info.heard_with = Some(c.clone());
        self.info.stage = Stage::Lyrics;
        self.save()
    }

    /// Grava o `.txt` que o karaokê canta, com as correções se houver. Um que alguém mudou por fora fica guardado.
    pub fn write_txt(&mut self) -> Result<()> {
        let analysis = self.analysis()?;
        let notes = match self.hand()? {
            Some(hand) => hand,
            None => self.program(&analysis),
        };
        let bpm = self
            .info
            .made_with
            .as_ref()
            .map_or_else(|| Criteria::default().bpm, |c| c.bpm);
        let lines = edit::lines(&notes)?;
        let i = &self.info;
        let audio = &i.audio;
        let main = audio.music.as_ref().or(audio.vocals.as_ref());
        let creator = format!("Kara-o-que? {}", env!("CARGO_PKG_VERSION"));
        let video = i.video.as_ref().map(|v| format!("v={v}"));
        let mut tags = vec![("TITLE", &*i.title), ("ARTIST", &*i.artist)];
        let optional = [
            ("MP3", main),
            ("VOCALS", audio.vocals.as_ref()),
            ("INSTRUMENTAL", audio.instrumental.as_ref()),
            ("VIDEO", video.as_ref()),
        ];
        tags.extend(
            optional
                .iter()
                .filter_map(|(tag, v)| Some((*tag, v.as_ref()?.as_str()))),
        );
        if let Some(lang) = i.lang {
            tags.push(("LANGUAGE", lang.tag()));
        }
        tags.push(("CREATOR", &creator));
        let text = txt::write(&lines, &tags, bpm).ok_or(CreateError::NoNotes)?;
        let out = self.txt();
        if let Ok(there) = std::fs::read(&out)
            && self.info.written_txt.as_ref() != Some(&digest(&there))
        {
            std::fs::copy(&out, self.aux(&format!("txt-{}.bak", now())))?;
        }
        save(&out, text.as_bytes())?;
        self.info.written_txt = Some(digest(text.as_bytes()));
        self.save()
    }

    fn put_away(&self, name: &str) -> Result<()> {
        let from = self.aux(name);
        if from.is_file() {
            std::fs::rename(from, self.aux(&format!("{}-{name}", now())))?;
        }
        Ok(())
    }

    /// Apaga uma música que nunca ficou pronta; com `.txt`, não mexe em nada.
    pub fn discard(self) -> Result<bool> {
        if self.info.stage == Stage::Ready || self.txt().is_file() {
            return Ok(false);
        }
        std::fs::remove_dir_all(&self.dir)?;
        Ok(true)
    }
}

/// As criadas aqui, da mais nova para a mais antiga. Só as pastas logo abaixo das de músicas.
pub fn list(roots: &[PathBuf]) -> Vec<Project> {
    let inside = roots.iter().filter_map(|r| std::fs::read_dir(r).ok());
    let mut all: Vec<Project> = inside
        .flat_map(|d| d.flatten())
        .filter_map(|e| Project::open(&e.path()).ok())
        .collect();
    all.sort_by_key(|p| std::cmp::Reverse(p.info.created));
    all.dedup_by(|a, b| a.dir == b.dir);
    all
}

pub(crate) fn free_folder(root: &Path, name: &str) -> PathBuf {
    let named = (2..).map(|n| format!("{name} ({n})"));
    let mut names = std::iter::once(name.to_owned()).chain(named);
    names
        .find_map(|n| Some(root.join(n)).filter(|p| !p.exists()))
        .expect("sempre há um nome livre")
}

pub(crate) fn format() -> String {
    FORMAT.into()
}

/// Guarda o que veio pronto do Studio antigo.
pub(crate) fn keep(p: &Project, a: &Analysis, curve: &Curve, hand: Option<&[Box]>) -> Result<()> {
    save(&p.aux(ANALYSIS), &serde_json::to_vec(a)?)?;
    save(&p.aux(CURVE), &curve_bytes(curve))?;
    if let Some(hand) = hand {
        save(&p.aux(HAND), &serde_json::to_vec(hand)?)?;
    }
    Ok(())
}

fn digest(bytes: &[u8]) -> String {
    let hash = Sha256::digest(bytes);
    hash.iter().map(|b| format!("{b:02x}")).collect()
}

pub(crate) fn now() -> u64 {
    let since = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH);
    since.map_or(0, |d| d.as_secs())
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::studio::notes::Part;
    use koq_core::ultrastar::Song;

    struct Folder(PathBuf);

    impl Folder {
        fn new(name: &str) -> Self {
            let id = std::process::id();
            let dir = std::env::temp_dir().join(format!("koq-create-{id}-{name}"));
            let _ = std::fs::remove_dir_all(&dir);
            std::fs::create_dir_all(&dir).unwrap();
            Self(dir)
        }

        fn new_song(&self) -> New {
            let voice = self.0.join("voz.flac");
            koq_media::flac::write_mono(&voice, &vec![0.1; 96_000], 48_000).unwrap();
            New {
                title: " Canção  nova".into(),
                artist: "A/B".into(),
                lyrics: "lá lá\n\n---\nlu".into(),
                vocals: Some(voice),
                lang: Some(Lang::Portuguese),
                ..New::default()
            }
        }
    }

    impl Drop for Folder {
        fn drop(&mut self) {
            let _ = std::fs::remove_dir_all(&self.0);
        }
    }

    fn analysis(pitches: [f64; 3]) -> Analysis {
        let sung = pitches.iter().enumerate().map(|(i, pitch)| {
            let mut s = Sung::default();
            s.syl.text = "lá".into();
            s.syl.start = i as f64;
            s.syl.word = i;
            s.syl.line = i / 2;
            s.end = i as f64 + 0.5;
            s.parts = vec![Part {
                start: i as f64,
                end: s.end,
                pitch: *pitch,
            }];
            s
        });
        Analysis {
            sung: sung.collect(),
            options: Vec::new(),
        }
    }

    fn pitches(p: &Project) -> Vec<i32> {
        let song = Song::parse(&std::fs::read(p.txt()).unwrap()).unwrap();
        song.notes.iter().map(|n| n.pitch).collect()
    }

    #[test]
    fn a_new_song_gets_its_own_folder_and_only_shows_when_ready() {
        let f = Folder::new("new");
        let root = f.0.join("musicas");
        let p = Project::create(&root, f.new_song()).unwrap();
        assert_eq!(
            (p.name(), &*p.info.title),
            ("A_B - Canção nova".into(), "Canção nova")
        );
        assert_eq!(p.info.lyrics, "lá lá\nlu");
        let again = Project::create(&root, f.new_song()).unwrap();
        assert_eq!(again.name(), "A_B - Canção nova (2)");
        let roots = [root];
        assert_eq!(list(&roots).len(), 2);
        assert!(koq_store::songs::scan(&roots).is_empty());
        assert!(again.discard().unwrap());
        assert_eq!(list(&roots).len(), 1);
    }

    #[test]
    fn says_what_is_missing() {
        let f = Folder::new("missing");
        let fails = |change: fn(&mut New)| {
            let mut new = f.new_song();
            change(&mut new);
            Project::create(&f.0.join("m"), new).unwrap_err()
        };
        assert_eq!(fails(|n| n.lyrics = "...".into()), CreateError::MissingText);
        assert_eq!(fails(|n| n.vocals = None), CreateError::MissingAudio);
        assert_eq!(
            fails(|n| n.video = Some("https://exemplo.com/a".into())),
            CreateError::NotAVideo
        );
        assert!(matches!(
            fails(|n| n.music = Some("nada.mp3".into())),
            CreateError::Unreadable(_)
        ));
        assert!(!f.0.join("m").exists());
    }

    #[test]
    fn corrections_reach_the_txt_and_survive_a_new_analysis() {
        let f = Folder::new("hand");
        let c = Criteria::default();
        let mut p = Project::create(&f.0, f.new_song()).unwrap();
        p.finish(&analysis([1.0, 2.0, 3.0]), &Curve::default(), &c)
            .unwrap();
        assert_eq!(pitches(&p), [1, 2, 3]);
        assert!(!p.outdated(&c, "outro").any(), "a voz veio pronta");

        let mut notes = p.program(&p.analysis().unwrap());
        notes[1].pitch = 7;
        p.save_hand(Some(&notes)).unwrap();
        assert_eq!(pitches(&p), [1, 7, 3]);
        assert!(p.save_hand(Some(&[])).is_err());
        assert_eq!(pitches(&p), [1, 7, 3]);

        p.finish(&analysis([1.0, 2.0, 5.0]), &Curve::default(), &c)
            .unwrap();
        assert_eq!((pitches(&p), p.info.carried), (vec![1, 7, 5], Some((1, 1))));
        p.save_hand(None).unwrap();
        assert_eq!(pitches(&p), [1, 2, 5]);

        p.choose(0, Some(4)).unwrap();
        assert_eq!(pitches(&Project::open(&p.dir).unwrap()), [4, 2, 5]);
        p.choose(0, None).unwrap();
        assert_eq!(pitches(&p), [1, 2, 5]);

        let other = Criteria { snap: 0.5, ..c };
        assert_eq!(p.outdated(&other, "").notes, [("snap", 0.2, 0.5)]);
        assert!(!p.clone().discard().unwrap() && p.txt().is_file());
    }

    #[test]
    fn a_txt_changed_outside_is_kept_aside() {
        let f = Folder::new("outside");
        let mut p = Project::create(&f.0, f.new_song()).unwrap();
        let c = Criteria::default();
        p.finish(&analysis([1.0, 2.0, 3.0]), &Curve::default(), &c)
            .unwrap();
        std::fs::write(p.txt(), "de fora").unwrap();
        p.write_txt().unwrap();
        let kept = std::fs::read_dir(p.dir.join(FOLDER)).unwrap().flatten();
        let kept = kept
            .map(|e| e.path())
            .find(|e| e.extension().is_some_and(|x| x == "bak"));
        assert_eq!(std::fs::read_to_string(kept.unwrap()).unwrap(), "de fora");
        assert_eq!(pitches(&p), [1, 2, 3]);
    }

    #[test]
    fn the_curve_comes_back() {
        let f = Folder::new("curve");
        let mut c = Curve::default();
        c.main.pitch = vec![1.5, -2.0];
        c.main.conf = vec![0.5, 1.0];
        (c.level, c.gate) = (vec![0.25, 0.5], 0.125);
        let path = f.0.join("c.bin");
        save(&path, &curve_bytes(&c)).unwrap();
        let got = read_curve(&path).unwrap();
        assert_eq!(
            (got.main.pitch, got.main.conf, got.level, got.gate),
            (c.main.pitch, c.main.conf, c.level, c.gate)
        );
        std::fs::write(&path, b"koqcurv1\x09\0\0\0").unwrap();
        assert!(read_curve(&path).is_err());
    }
}
