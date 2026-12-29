//! Editar à mão uma música que não foi criada aqui (do USDB ou trazida por `.txt`).
//!
//! O `.txt` original nunca muda: a versão editada é outro `.txt`, ao lado dele e com os mesmos áudios. As notas mudam, e
//! com elas o hash: para o placar é outra música. O que é só da edição fica em `.editadas/<original>`, que a lista de
//! músicas ignora.

use crate::files::save;
use crate::project::{digest, now};
use crate::studio::edit::{self, Box, MAX_PITCH, MAX_TEXT, MIN_LEN, Type};
use crate::studio::txt;
use crate::{CreateError, Result};
use koq_core::ultrastar::{Kind, Song};
use koq_store::recordings::safe_name;
use koq_store::songs::Files;
use serde::{Deserialize, Serialize};
use std::path::{Path, PathBuf};

const FOLDER: &str = ".editadas";
const INFO: &str = "edicao.json";
const ORIGINAL: &str = "original.txt";
const HAND: &str = "correcoes.json";
const NEEDLE: &str = "agulha.txt";
/// Maior batida (s) da versão editada: a grade precisa ser fina para guardar o que a mão fez.
const BEAT: f64 = 0.01;
/// Do cabeçalho original, o que deixa de valer: a grade muda, o texto sai em UTF-8 e só o primeiro cantor fica.
const DROPPED: [&str; 12] = [
    "TITLE",
    "BPM",
    "GAP",
    "RELATIVE",
    "ENCODING",
    "MEDLEYSTARTBEAT",
    "MEDLEYENDBEAT",
    "DUETSINGERP1",
    "DUETSINGERP2",
    "P1",
    "P2",
    "VERSION",
];

#[derive(Clone, Debug, Default, Serialize, Deserialize)]
struct Info {
    /// Nomes dos dois `.txt`, na mesma pasta.
    original: String,
    edited: String,
    /// O que vai no fim do título.
    mark: String,
    /// SHA-256 do `.txt` que o programa gravou: diferente = alguém mexeu nele por fora.
    written: Option<String>,
}

#[derive(Clone, Debug)]
pub struct Edited {
    /// A pasta dos dois `.txt`.
    dir: PathBuf,
    aux: PathBuf,
    info: Info,
}

fn name(path: &Path) -> String {
    let name = path.file_name().unwrap_or_default();
    name.to_string_lossy().into_owned()
}

fn read_info(aux: &Path) -> Option<Info> {
    serde_json::from_slice(&std::fs::read(aux.join(INFO)).ok()?).ok()
}

/// A edição de que este `.txt` é o resultado.
fn result_of(txt: &Path) -> Option<Edited> {
    let (dir, name) = (txt.parent()?, name(txt));
    let all = std::fs::read_dir(dir.join(FOLDER)).ok()?.flatten();
    all.map(|e| e.path()).find_map(|aux| {
        let info = read_info(&aux).filter(|i| i.edited == name)?;
        Some(Edited {
            dir: dir.to_owned(),
            aux,
            info,
        })
    })
}

/// Este `.txt` é uma versão editada, não o original.
pub fn is_edited(txt: &Path) -> bool {
    result_of(txt).is_some()
}

impl Edited {
    /// A edição desta música, a partir do original ou da versão editada. Nada é gravado até a primeira correção.
    /// `mark` vai no fim do título e do nome do arquivo de uma edição nova.
    pub fn of(txt: &Path, mark: &str) -> Result<Self> {
        if let Some(it) = result_of(txt) {
            return Ok(it);
        }
        let dir = txt.parent().unwrap_or(Path::new("")).to_owned();
        let stem = txt.file_stem().unwrap_or_default().to_string_lossy();
        let aux = dir.join(FOLDER).join(&*stem);
        let info = read_info(&aux).unwrap_or_else(|| {
            let base = safe_name(&format!("{stem} {mark}"));
            let named = (2..).map(|n| format!("{base} ({n}).txt"));
            let mut names = std::iter::once(format!("{base}.txt")).chain(named);
            Info {
                original: name(txt),
                edited: names
                    .find(|n| !dir.join(n).exists())
                    .expect("sempre há um nome livre"),
                mark: mark.to_owned(),
                written: None,
            }
        });
        Ok(Self { dir, aux, info })
    }

    /// O `.txt` editado; só existe se há correções.
    pub fn txt(&self) -> PathBuf {
        self.dir.join(&self.info.edited)
    }

    fn original_bytes(&self) -> Result<Vec<u8>> {
        // A cópia: as correções foram feitas em cima dela, mesmo que o original mude ou suma.
        let kept = std::fs::read(self.aux.join(ORIGINAL));
        Ok(kept.or_else(|_| std::fs::read(self.dir.join(&self.info.original)))?)
    }

    pub fn original(&self) -> Result<Song> {
        let song = Song::parse(&self.original_bytes()?);
        song.map_err(|e| CreateError::Unreadable(format!("{e:?}")))
    }

    pub fn files(&self, original: &Song) -> Files {
        Files::of(&self.dir.join(&self.info.original), original)
    }

    /// As correções. Apagar o `.txt` editado é desistir delas.
    pub fn hand(&self) -> Result<Option<Vec<Box>>> {
        if !self.txt().is_file() {
            return Ok(None);
        }
        match std::fs::read(self.aux.join(HAND)) {
            Ok(bytes) => Ok(Some(serde_json::from_slice(&bytes)?)),
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => Ok(None),
            Err(e) => Err(e.into()),
        }
    }

    /// Onde a pessoa parou no editor (s).
    pub fn needle(&self) -> f64 {
        let text = std::fs::read_to_string(self.aux.join(NEEDLE)).ok();
        text.and_then(|t| t.trim().parse().ok()).unwrap_or(0.0)
    }

    pub fn keep_needle(&self, t: f64) -> Result<()> {
        if self.aux.is_dir() {
            save(&self.aux.join(NEEDLE), format!("{t:.2}").as_bytes())?;
        }
        Ok(())
    }

    /// `None` ou as notas do original = sem versão editada: a de antes fica guardada em `.editadas`.
    pub fn save_hand(&mut self, notes: Option<&[Box]>) -> Result<()> {
        let bytes = self.original_bytes()?;
        let song = self.original()?;
        let changed = notes.filter(|n| {
            let program = boxes(&song);
            n.len() != program.len() || edit::diff(&program, n) != (Vec::new(), Vec::new()) || {
                // O fim de palavra e de frase não contam em `diff`, mas mudam a letra.
                let marks = |b: &Box| (b.word_end, b.line_start);
                !n.iter().map(marks).eq(program.iter().map(marks))
            }
        });
        let Some(notes) = changed else {
            return self.put_away();
        };
        let text = self.write(&song, notes)?;
        std::fs::create_dir_all(&self.aux)?;
        if !self.aux.join(ORIGINAL).is_file() {
            save(&self.aux.join(ORIGINAL), &bytes)?;
        }
        let out = self.txt();
        if let Ok(there) = std::fs::read(&out)
            && self.info.written.as_ref() != Some(&digest(&there))
        {
            std::fs::copy(&out, self.aux.join(format!("txt-{}.bak", now())))?;
        }
        save(&self.aux.join(HAND), &serde_json::to_vec(notes)?)?;
        // Antes do `.txt`: sem isto ele passaria por uma música qualquer.
        self.info.written = Some(digest(text.as_bytes()));
        save(
            &self.aux.join(INFO),
            &serde_json::to_vec_pretty(&self.info)?,
        )?;
        save(&out, text.as_bytes())
    }

    fn put_away(&self) -> Result<()> {
        for (from, to) in [(self.txt(), "editada.txt"), (self.aux.join(HAND), HAND)] {
            if self.aux.is_dir() && from.is_file() {
                std::fs::rename(from, self.aux.join(format!("{}-{to}", now())))?;
            }
        }
        Ok(())
    }

    fn write(&self, song: &Song, notes: &[Box]) -> Result<String> {
        let title = song.tag("TITLE").unwrap_or("?");
        let title = format!("{title} {}", self.info.mark);
        let mut tags = vec![("TITLE", &*title)];
        let rest = song.header.iter().map(|(k, v)| (&**k, &**v));
        tags.extend(rest.filter(|(k, v)| !v.is_empty() && !DROPPED.contains(k)));
        let bpm = 15.0 / beat_of(song);
        // Um múltiplo do BPM original: as notas que ninguém mexeu continuam exatamente no lugar.
        let times = (15.0 / bpm / BEAT - 1e-6).ceil().max(1.0);
        txt::write(&edit::lines(notes)?, &tags, bpm * times).ok_or(CreateError::NoNotes)
    }
}

/// Duração de uma batida (s).
fn beat_of(song: &Song) -> f64 {
    let bpm = song.tag("BPM").map(|v| v.trim().replace(',', "."));
    15.0 / bpm.and_then(|v| v.parse::<f64>().ok()).unwrap_or(300.0)
}

/// As notas do arquivo, como o editor as mostra. Só uma nota por vez: de duas no mesmo instante, fica a última.
pub fn boxes(song: &Song) -> Vec<Box> {
    let mut out: Vec<Box> = Vec::new();
    for (l, line) in song.lines.iter().enumerate() {
        for i in line.clone() {
            let n = &song.notes[i];
            let next = song.notes[..line.end].get(i + 1);
            // O espaço que separa as palavras vem no fim de uma sílaba ou no começo da outra.
            let word_end =
                next.is_none_or(|next| n.text.ends_with(' ') || next.text.starts_with(' '));
            let text = n.text.split_whitespace().collect::<Vec<_>>().join(" ");
            let text: String = text.chars().take(MAX_TEXT).collect();
            let start = n.start.max(0.0);
            out.push(Box {
                start,
                end: n.end.max(start + MIN_LEN),
                // Há arquivos com erro de digitação (320 no lugar de 20).
                pitch: n.pitch.clamp(-MAX_PITCH, MAX_PITCH),
                text: if text.is_empty() { "~".into() } else { text },
                kind: match n.kind {
                    Kind::Normal => Type::Normal,
                    Kind::Golden => Type::Golden,
                    Kind::Freestyle => Type::Freestyle,
                    // Nenhum dos dois vale pontos, e o editor só tem um rap.
                    Kind::Rap | Kind::GoldenRap => Type::Rap,
                },
                word_end,
                line_start: l > 0 && i == line.start,
            });
        }
    }
    out.sort_by(|a, b| a.start.total_cmp(&b.start));
    let mut one: Vec<Box> = Vec::with_capacity(out.len());
    for mut b in out {
        if let Some(last) = one.last_mut() {
            if b.start - last.start < MIN_LEN {
                b.line_start |= last.line_start;
                one.pop();
            } else {
                last.end = last.end.min(b.start);
            }
        }
        one.push(b);
    }
    one
}

#[cfg(test)]
mod tests {
    use super::*;
    use koq_core::summary::song_hash;

    const SONG: &str = "#ARTIST:A\n#TITLE:Lua\n#ENCODING:CP1252\n#MP3:a.mp3\n#BPM:250,5\n#GAP:1234,5\n\
        : 0 4 0 Lu\n: 4 4 2 a\n* 10 6 5  cheia\n- 18\nF 20 4 0 mar\n: 24 0 3 ~\n: 30 5 -3  azul \nE\n";

    struct Folder(PathBuf);

    impl Folder {
        fn new(name: &str) -> Self {
            let id = std::process::id();
            let dir = std::env::temp_dir().join(format!("koq-edited-{id}-{name}"));
            let _ = std::fs::remove_dir_all(&dir);
            std::fs::create_dir_all(&dir).unwrap();
            std::fs::write(dir.join("A - Lua.txt"), SONG).unwrap();
            std::fs::write(dir.join("a.mp3"), "").unwrap();
            Self(dir)
        }

        fn original(&self) -> PathBuf {
            self.0.join("A - Lua.txt")
        }
    }

    impl Drop for Folder {
        fn drop(&mut self) {
            let _ = std::fs::remove_dir_all(&self.0);
        }
    }

    fn parse(p: &Path) -> Song {
        Song::parse(&std::fs::read(p).unwrap()).unwrap()
    }

    #[test]
    fn the_edited_version_is_another_song_and_the_original_stays() {
        let f = Folder::new("another");
        let mut e = Edited::of(&f.original(), "(editada)").unwrap();
        let mut notes = boxes(&e.original().unwrap());
        assert!(e.hand().unwrap().is_none());
        e.keep_needle(3.0).unwrap();
        assert!(!f.0.join(FOLDER).exists(), "só olhar não grava nada");

        notes[1].pitch = 7;
        e.save_hand(Some(&notes)).unwrap();
        assert_eq!(std::fs::read_to_string(f.original()).unwrap(), SONG);
        let (was, now) = (parse(&f.original()), parse(&e.txt()));
        assert_eq!(now.tag("TITLE"), Some("Lua (editada)"));
        assert_eq!((now.tag("MP3"), now.tag("ENCODING")), (Some("a.mp3"), None));
        assert_ne!(song_hash(&was), song_hash(&now));
        assert_eq!(now.lines.len(), was.lines.len());
        for (a, b) in was.notes.iter().zip(&now.notes) {
            assert!((a.start - b.start).abs() < 6e-4, "{a:?} {b:?}");
            assert_eq!(a.kind, b.kind);
        }
        let text: String = now.notes.iter().map(|n| &*n.text).collect();
        assert_eq!(text, "Lua cheia mar~ azul ");
        let found = koq_store::songs::scan(std::slice::from_ref(&f.0));
        assert_eq!(found.len(), 2);

        // Pelo original ou pela editada, é a mesma edição.
        assert!(is_edited(&e.txt()) && !is_edited(&f.original()));
        for txt in [f.original(), e.txt()] {
            let again = Edited::of(&txt, "(edited)").unwrap();
            assert_eq!(again.txt(), e.txt());
            assert_eq!(again.hand().unwrap().unwrap(), notes);
            assert_eq!(boxes(&again.original().unwrap())[1].pitch, 2);
        }
    }

    #[test]
    fn undoing_everything_takes_the_edited_version_away() {
        let f = Folder::new("undo");
        let mut e = Edited::of(&f.original(), "(editada)").unwrap();
        let program = boxes(&e.original().unwrap());
        e.save_hand(Some(&program)).unwrap();
        assert!(!e.txt().exists() && !f.0.join(FOLDER).exists());
        let mut notes = program.clone();
        // Só a divisão das palavras mudou: também é uma correção.
        notes[0].word_end = true;
        e.save_hand(Some(&notes)).unwrap();
        assert!(e.txt().is_file());
        e.save_hand(Some(&program)).unwrap();
        assert!(!e.txt().exists() && e.hand().unwrap().is_none());
        e.save_hand(Some(&notes)).unwrap();
        assert_eq!(e.hand().unwrap().unwrap(), notes);
        // Apagada à mão: abre de novo como o original.
        std::fs::remove_file(e.txt()).unwrap();
        assert!(e.hand().unwrap().is_none());
    }

    #[test]
    fn odd_files_still_open() {
        let song = "#TITLE:T\n#BPM:100\n#GAP:-500\n: 0 4 0 a\n: 2 4 1 b\n- 9\n: 10 0 2 c\n\
            : 10 3 320 d\n";
        let all = boxes(&Song::parse(song.as_bytes()).unwrap());
        let got: Vec<_> = all.iter().map(|b| (&*b.text, b.line_start)).collect();
        assert_eq!(got, [("b", false), ("d", true)]);
        assert!(edit::lines(&all).is_ok());
    }
}
