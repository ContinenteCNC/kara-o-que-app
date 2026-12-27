//! Grava uma escala de treino como música comum: uma pasta com o `.txt` do UltraStar e o áudio.

use crate::flac;
use crate::instrument::{self, Instrument, RATE};
use koq_core::scale::{Exercise, TAG, rest_of};
use koq_core::summary::song_hash;
use koq_core::ultrastar::Song;
use std::path::{Path, PathBuf};

/// Textos que a interface escolhe no idioma da pessoa.
pub struct Names<'a> {
    pub title: &'a str,
    pub artist: &'a str,
    /// Nomes das 12 notas a partir do dó: a letra do exercício.
    pub notes: &'a [String],
}

#[derive(Debug)]
pub enum ExerciseError {
    Io(std::io::Error),
    Encode(String),
}

impl From<std::io::Error> for ExerciseError {
    fn from(e: std::io::Error) -> Self {
        Self::Io(e)
    }
}

/// O `.txt` de uma escala gravada.
#[derive(Debug, PartialEq, Eq)]
pub enum Created {
    New(PathBuf),
    /// Já havia uma escala com as mesmas notas e tempos (o mesmo hash) em `<pasta>`: nada foi gravado.
    Existing(PathBuf),
}

impl Created {
    pub fn path(&self) -> &Path {
        match self {
            Self::New(p) | Self::Existing(p) => p,
        }
    }
}

/// Cria `<pasta>/<título>/<título>.txt` e `.flac`. Se uma subpasta de `<pasta>` já tem um exercício com o
/// mesmo hash, a mesma pausa e o áudio dele, devolve esse. Uma pasta com o mesmo nome e outro exercício ganha
/// " (2)", " (3)"...
pub fn create(
    folder: &Path,
    exercise: &Exercise,
    names: &Names,
    sound: &dyn Instrument,
) -> Result<Created, ExerciseError> {
    let exercise = exercise.clamped();
    let base = file_name(names.title);
    let audio_name = format!("{base}.flac");
    let txt = exercise.txt(
        names.title,
        names.artist,
        &audio_name,
        names.notes,
        sound.name(),
    );
    if let Some(found) = same(folder, &txt, sound.name()) {
        return Ok(Created::Existing(found));
    }
    let mut n = 1;
    let dir = loop {
        let dir = folder.join(if n == 1 {
            base.clone()
        } else {
            format!("{base} ({n})")
        });
        if !dir.exists() {
            break dir;
        }
        n += 1;
    };
    std::fs::create_dir_all(&dir)?;
    let notes: Vec<_> = exercise.plan().into_iter().flatten().collect();
    let audio = instrument::render(sound, &notes, RATE);
    flac::write_mono(&dir.join(&audio_name), &audio, RATE).map_err(|e| match e {
        flac::FlacError::Io(e) => ExerciseError::Io(e),
        flac::FlacError::Encode(e) => ExerciseError::Encode(e),
    })?;
    // O `.txt` por último: sem ele a pasta não aparece na biblioteca pela metade.
    let path = dir.join(format!("{base}.txt"));
    std::fs::write(&path, txt)?;
    Ok(Created::New(path))
}

/// Um exercício com as mesmas notas, tempos (a pausa não entra no hash) e som, com o áudio no lugar, nas subpastas de `folder`.
fn same(folder: &Path, txt: &str, sound: &str) -> Option<PathBuf> {
    let of = |s: &Song| (song_hash(s), rest_of(s));
    let wanted = of(&Song::parse(txt.as_bytes()).ok()?);
    let dirs = std::fs::read_dir(folder).ok()?.flatten();
    let files = dirs
        .filter_map(|d| std::fs::read_dir(d.path()).ok())
        .flatten();
    files.flatten().map(|f| f.path()).find(|p| {
        let txt = p.extension().is_some_and(|e| e.eq_ignore_ascii_case("txt"));
        let Some(song) = txt.then(|| std::fs::read(p).ok()).flatten() else {
            return false;
        };
        let Ok(song) = Song::parse(&song) else {
            return false;
        };
        let audio = song
            .tag("MP3")
            .is_some_and(|a| p.with_file_name(a).is_file());
        let same_sound = song.tag(TAG).is_some_and(|t| t.eq_ignore_ascii_case(sound));
        same_sound && audio && of(&song) == wanted
    })
}

/// Um nome que serve de arquivo no Windows.
fn file_name(title: &str) -> String {
    let clean: String = title
        .chars()
        .map(|c| match c {
            '<' | '>' | ':' | '"' | '/' | '\\' | '|' | '?' | '*' => '-',
            c if c.is_control() => ' ',
            c => c,
        })
        .collect();
    let clean = clean.trim().trim_end_matches('.').trim();
    let short: String = clean.chars().take(80).collect();
    if short.is_empty() {
        "Exercicio".into()
    } else {
        short
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::instrument::SynthPiano;
    use koq_core::scale::{Direction, Scale};

    #[test]
    fn writes_a_song_the_library_can_read() {
        let dir = std::env::temp_dir().join(format!("koq-exercise-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        let ex = Exercise {
            scale: Scale::MajorPentatonic,
            tonic: 2,
            octave: 3,
            octaves: 1,
            direction: Direction::UpDown,
            note_ms: 300,
            gap_ms: 0,
            rest_ms: 1_500,
            repeats: 1,
        };
        let notes: Vec<String> = (0..12).map(|i| format!("n{i}")).collect();
        let names = Names {
            title: "Ré: pentatônica?",
            artist: "Escalas",
            notes: &notes,
        };
        let txt = create(&dir, &ex, &names, &SynthPiano).unwrap();
        let Created::New(txt) = txt else { panic!() };
        assert!(txt.ends_with("Ré- pentatônica-/Ré- pentatônica-.txt"));
        let song = Song::parse(&std::fs::read(&txt).unwrap()).unwrap();
        let audio = txt.with_file_name(song.tag("MP3").unwrap());
        let seconds = crate::decode::duration(&audio).unwrap();
        assert!(
            seconds > song.end() && seconds < song.end() + 2.0,
            "{seconds}"
        );
        // O mesmo exercício, mesmo com outro título, é o que já existe; outro ganha " (2)".
        let renamed = Names {
            title: "D pentatonic",
            ..names
        };
        let again = create(&dir, &ex, &renamed, &SynthPiano).unwrap();
        assert_eq!(again, Created::Existing(txt.clone()));
        // Com o outro som é outro exercício.
        let piano = create(&dir, &ex, &names, &crate::instrument::SampledPiano).unwrap();
        assert!(matches!(piano, Created::New(_)));
        let other = Exercise { repeats: 2, ..ex };
        let second = create(&dir, &other, &names, &SynthPiano).unwrap();
        assert!(matches!(second, Created::New(_)));
        assert!(
            second
                .path()
                .parent()
                .unwrap()
                .ends_with("Ré- pentatônica- (3)")
        );
        // Só a pausa muda: outro arquivo, no mesmo placar.
        let slower = Exercise {
            rest_ms: 3_000,
            ..other
        };
        let third = create(&dir, &slower, &names, &SynthPiano).unwrap();
        assert!(matches!(third, Created::New(_)));
        let read = |p: &Path| Song::parse(&std::fs::read(p).unwrap()).unwrap();
        let (second, third) = (read(second.path()), read(third.path()));
        assert_eq!(song_hash(&second), song_hash(&third));
        assert!(third.end() - second.end() > 1.4);
        std::fs::remove_dir_all(&dir).unwrap();
    }
}
