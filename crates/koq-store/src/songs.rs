//! Acha as músicas (`.txt` do UltraStar) nas pastas configuradas, com as mesmas regras do 1.x.

use crate::config::Config;
use crate::db::fold;
use crate::{Result, song_key};
use koq_core::ultrastar::{Kind, Song, SongError, Warning};
use std::collections::HashSet;
use std::path::{Path, PathBuf};

/// Pastas de entrada das músicas novas, ainda sem áudio: ficam fora da lista.
const INBOXES: [&str; 2] = ["para baixar", "to download"];
/// Um `.txt` maior que isto não é uma música (bytes).
const MAX_BYTES: u64 = 2 * 1024 * 1024;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Audio {
    /// Voz e instrumental separados.
    Split,
    /// Só a música completa.
    Mix,
    Missing,
}

/// Arquivos de áudio de uma música, ao lado do `.txt`.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Files {
    pub instrumental: Option<PathBuf>,
    pub vocals: Option<PathBuf>,
    pub mix: Option<PathBuf>,
}

impl Files {
    pub fn of(txt: &Path, song: &Song) -> Self {
        let file = |tags: &[&str]| {
            let mut paths = tags.iter().filter_map(|t| song.tag(t));
            paths.find_map(|n| Some(txt.with_file_name(n)).filter(|p| p.is_file()))
        };
        Self {
            instrumental: file(&["INSTRUMENTAL"]),
            vocals: file(&["VOCALS"]),
            mix: file(&["MP3", "AUDIO"]),
        }
    }

    /// O que toca por trás do cantor, e a voz original se ela puder ser ligada à parte.
    pub fn playable(&self) -> Option<(&Path, Option<&Path>)> {
        match (&self.instrumental, &self.vocals, &self.mix) {
            (Some(i), v, _) if v.is_some() || self.mix.is_none() => Some((i, v.as_deref())),
            (_, _, Some(m)) => Some((m, None)),
            _ => None,
        }
    }

    pub fn audio(&self) -> Audio {
        match self.playable() {
            Some((_, Some(_))) => Audio::Split,
            Some(_) => Audio::Mix,
            None => Audio::Missing,
        }
    }
}

#[derive(Clone, Debug)]
pub struct Entry {
    pub txt: PathBuf,
    pub artist: String,
    pub title: String,
    pub audio: Audio,
    /// O que toca, para medir a duração.
    pub music: Option<PathBuf>,
    /// Fim da última nota (s).
    pub end: f64,
    pub duet: bool,
    /// O `.txt` tem um erro e não dá para cantar.
    pub broken: bool,
    /// [`koq_core::summary::song_hash`]; `None` se o `.txt` tem erro.
    pub hash: Option<String>,
    /// Título, artista e letra sem acentos nem maiúsculas, para a busca.
    pub keys: [String; 3],
    /// A letra, uma frase por linha.
    pub lyrics: String,
    /// Escala de treino ([`koq_core::scale::is_exercise`]).
    pub exercise: bool,
    /// Pausa entre repetições da escala, se não é a padrão (ms): não entra no hash.
    pub rest_ms: Option<u32>,
}

/// Pastas de músicas do config.json ou, sem nenhuma, a padrão.
pub fn folders(config: &Config) -> Vec<PathBuf> {
    let dirs: Vec<PathBuf> = config.get("songs", "dirs").unwrap_or_default();
    if dirs.is_empty() {
        vec![default_folder()]
    } else {
        dirs
    }
}

/// `Documentos/Kara-o-que/Músicas`. Quem tem músicas numa pasta padrão de antes continua com ela.
fn default_folder() -> PathBuf {
    let old = [profile_documents(), system_documents()].map(|d| d.join("Karaoke"));
    first_with_songs(old.map(|d| d.join("Músicas"))).unwrap_or_else(|| documents().join("Músicas"))
}

fn first_with_songs(folders: impl IntoIterator<Item = PathBuf>) -> Option<PathBuf> {
    folders.into_iter().find(|f| has_songs(f))
}

/// `Documentos/Kara-o-que`, na pasta Documentos que o Windows informa.
pub fn documents() -> PathBuf {
    system_documents().join("Kara-o-que")
}

/// `Documentos/Karaoke`, o nome do 1.x, usado até a 0.28.1.
pub(crate) fn old_documents() -> PathBuf {
    system_documents().join("Karaoke")
}

fn system_documents() -> PathBuf {
    koq_platform::documents_folder().unwrap_or_else(profile_documents)
}

/// Onde a Documentos ficava sempre, para o programa, até a 0.28.1.
fn profile_documents() -> PathBuf {
    let home = std::env::var_os("USERPROFILE").or_else(|| std::env::var_os("HOME"));
    PathBuf::from(home.unwrap_or_default()).join("Documents")
}

/// Há algum `.txt` na pasta ou nas subpastas, também nas de entrada ("Para baixar").
fn has_songs(root: &Path) -> bool {
    let mut pending = vec![root.to_path_buf()];
    while let Some(dir) = pending.pop() {
        for e in std::fs::read_dir(&dir).into_iter().flatten().flatten() {
            if e.file_type().is_ok_and(|t| t.is_dir()) {
                pending.push(e.path());
            } else if e
                .path()
                .extension()
                .is_some_and(|x| x.eq_ignore_ascii_case("txt"))
            {
                return true;
            }
        }
    }
    false
}

/// Todas as músicas das pastas, com as subpastas, por artista e título.
pub fn scan(folders: &[PathBuf]) -> Vec<Entry> {
    let (mut seen, mut out) = (HashSet::new(), Vec::new());
    for root in folders {
        let mut pending = vec![root.clone()];
        while let Some(dir) = pending.pop() {
            let Ok(entries) = std::fs::read_dir(&dir) else {
                continue;
            };
            for e in entries.flatten() {
                let (path, name) = (e.path(), e.file_name().to_string_lossy().to_lowercase());
                // Atalhos para pastas não são seguidos: poderiam dar voltas.
                if e.file_type().is_ok_and(|t| t.is_dir()) {
                    let inbox = dir == *root && INBOXES.contains(&&*name);
                    if !name.starts_with('.') && !inbox {
                        pending.push(path);
                    }
                } else if name.ends_with(".txt")
                    && song_key(&path).is_ok_and(|k| seen.insert(k))
                    && let Ok(Some(entry)) = read(&path)
                {
                    out.push(entry);
                }
            }
        }
    }
    out.sort_by_cached_key(|s| (fold(&s.artist), fold(&s.title), s.txt.clone()));
    out
}

/// Hash das notas de um `.txt` ([`koq_core::summary::song_hash`]); `None` se não dá para ler.
pub fn hash_of(txt: &Path) -> Option<String> {
    let bytes = std::fs::read(txt).ok()?;
    Song::parse(&bytes)
        .ok()
        .map(|s| koq_core::summary::song_hash(&s))
}

/// `None` = não é uma música.
fn read(txt: &Path) -> Result<Option<Entry>> {
    if std::fs::metadata(txt)?.len() > MAX_BYTES {
        return Ok(None);
    }
    let bytes = std::fs::read(txt)?;
    let song = match Song::parse(&bytes) {
        Ok(song) if song.tag("TITLE").is_some() => song,
        Err(SongError::Note(_)) if has_header(&bytes) => {
            let title = txt.file_stem().unwrap_or_default().to_string_lossy();
            return Ok(Some(Entry {
                txt: txt.to_owned(),
                artist: "?".into(),
                keys: [fold(&title), String::new(), String::new()],
                lyrics: String::new(),
                title: title.into_owned(),
                audio: Audio::Missing,
                music: None,
                end: 0.0,
                duet: false,
                broken: true,
                hash: None,
                exercise: false,
                rest_ms: None,
            }));
        }
        _ => return Ok(None),
    };
    let files = Files::of(txt, &song);
    let artist = song.tag("ARTIST").unwrap_or("?").to_owned();
    let title = song.tag("TITLE").unwrap_or("?").to_owned();
    let lyrics = lyrics(&song);
    Ok(Some(Entry {
        txt: txt.to_owned(),
        keys: [&title, &artist, &lyrics].map(|t| fold(t)),
        lyrics,
        artist,
        title,
        audio: files.audio(),
        music: files.playable().map(|p| p.0.to_owned()),
        end: song.end(),
        duet: song.warnings.contains(&Warning::Duet),
        broken: false,
        hash: Some(koq_core::summary::song_hash(&song)),
        exercise: koq_core::scale::is_exercise(&song),
        rest_ms: koq_core::scale::rest_of(&song),
    }))
}

fn has_header(bytes: &[u8]) -> bool {
    let text = String::from_utf8_lossy(bytes).to_uppercase();
    text.contains("#TITLE:") && text.contains("#BPM:")
}

/// A letra, uma frase por linha. `~` prolonga a sílaba anterior e não é texto.
fn lyrics(song: &Song) -> String {
    let mut out = String::new();
    for line in &song.lines {
        for n in &song.notes[line.clone()] {
            if n.kind != Kind::Normal || n.text.trim() != "~" {
                out.push_str(&n.text);
            }
        }
        out.push('\n');
    }
    out.replace('~', "")
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::tests::Folder;

    #[test]
    fn an_old_folder_only_counts_with_songs() {
        let f = Folder::new("old-songs");
        assert!(!has_songs(&f.path.join("nao-existe")));
        let inbox = f.path.join("Para baixar").join("a");
        std::fs::create_dir_all(&inbox).unwrap();
        std::fs::write(inbox.join("capa.jpg"), "").unwrap();
        assert!(!has_songs(&f.path));
        std::fs::write(inbox.join("a.TXT"), "").unwrap();
        assert!(has_songs(&f.path));
        // A primeira que tem músicas; sem nenhuma, vale a pasta nova.
        let empty = f.path.join("vazia");
        let both = [empty.clone(), f.path.clone()];
        assert_eq!(first_with_songs(both), Some(f.path.clone()));
        assert_eq!(first_with_songs([empty]), None);
    }

    #[test]
    fn finds_songs_and_ignores_the_rest() {
        let f = Folder::new("songs");
        let song = |title: &str, extra: &str| {
            format!(
                "#ARTIST:Ébano\n#TITLE:{title}\n#BPM:300\n{extra}: 0 4 0 Co\n: 4 4 0 ra\n: 8 4 0 ~\n: 12 4 0 ção\nE\n"
            )
        };
        for (path, text) in [
            ("b/b.txt", song("B", "#MP3:b.mp3\n")),
            (
                "a/a.txt",
                song("A", "#VOCALS:v.mp3\n#INSTRUMENTAL:i.mp3\n#MP3:m.mp3\n"),
            ),
            ("c/c.txt", song("C", "#MP3:sumiu.mp3\n")),
            ("d/ruim.txt", "#TITLE:D\n#BPM:300\n: 0 x 0 a\n".into()),
            ("leia.txt", "Faça assim: 1 2 3\n".into()),
            ("Para baixar/n.txt", song("N", "")),
            (".git/g.txt", song("G", "")),
        ] {
            let p = f.path.join(path);
            std::fs::create_dir_all(p.parent().unwrap()).unwrap();
            std::fs::write(p, text).unwrap();
        }
        for a in ["b/b.mp3", "a/v.mp3", "a/i.mp3", "a/m.mp3"] {
            std::fs::write(f.path.join(a), "").unwrap();
        }
        // A mesma pasta duas vezes não repete nada.
        let all = scan(&[f.path.clone(), f.path.join("a")]);
        let got: Vec<_> = all.iter().map(|s| (&*s.title, s.audio, s.broken)).collect();
        assert_eq!(
            got,
            [
                ("ruim", Audio::Missing, true),
                ("A", Audio::Split, false),
                ("B", Audio::Mix, false),
                ("C", Audio::Missing, false),
            ]
        );
        let keys = all[1].keys.each_ref().map(|k| k.trim());
        assert_eq!(keys, ["a", "ebano", "coracao"]);
        assert_eq!(all[1].lyrics.trim(), "Coração");
        assert!(all[1].music.as_ref().unwrap().ends_with("i.mp3"));
        // A e B têm as mesmas notas: a mesma música para o placar.
        assert_eq!(all[1].hash.as_ref().map(String::len), Some(64));
        assert_eq!(all[1].hash, all[2].hash);
        assert_eq!(all[0].hash, None);
    }
}
