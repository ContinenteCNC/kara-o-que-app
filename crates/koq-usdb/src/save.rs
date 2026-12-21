//! Grava o `.txt` baixado em `<pasta de músicas>/Artista - Título/Artista - Título.txt`.

use crate::{SongTxt, UsdbError};
use std::path::{Path, PathBuf};

/// Nome de pasta/arquivo aceito no Windows, Android e iOS.
pub fn safe_name(s: &str) -> String {
    let cleaned: String = s
        .chars()
        .map(|c| match c {
            '<' | '>' | ':' | '"' | '/' | '\\' | '|' | '?' | '*' => '_',
            c if c.is_control() => '_',
            c => c,
        })
        .collect();
    let cleaned = cleaned.split_whitespace().collect::<Vec<_>>().join(" ");
    let cleaned = cleaned.trim_end_matches(['.', ' ']).to_string();
    let upper = cleaned.to_ascii_uppercase();
    let stem = upper.split('.').next().unwrap_or("");
    let reserved = matches!(stem, "CON" | "PRN" | "AUX" | "NUL")
        || (stem.len() == 4
            && (stem.starts_with("COM") || stem.starts_with("LPT"))
            && stem.as_bytes()[3].is_ascii_digit());
    match (cleaned.is_empty(), reserved) {
        (true, _) => "_".into(),
        (false, true) => format!("_{cleaned}"),
        _ => cleaned,
    }
}

/// O nome do `.txt` (sem extensão): "Artista - Título", aceito pelo sistema de arquivos.
pub fn song_name(song: &SongTxt) -> String {
    let artist = song.tag("ARTIST").unwrap_or("");
    let title = song.tag("TITLE").unwrap_or("");
    let name = match (artist.is_empty(), title.is_empty()) {
        (false, false) => format!("{artist} - {title}"),
        (true, true) => format!("USDB {}", song.id),
        _ => format!("{artist}{title}"),
    };
    safe_name(&name)
}

/// Grava e devolve o caminho do `.txt`, em `<pasta>/Artista - Título/Artista - Título.txt`. Nunca sobrescreve: se
/// já existe, devolve [`UsdbError::AlreadyExists`]. O texto vai em UTF-8 como veio do site (as tags, inclusive
/// `#VIDEO`, ficam como estão).
pub fn save_txt(songs_dir: &Path, song: &SongTxt) -> Result<PathBuf, UsdbError> {
    let name = song_name(song);
    let dir = songs_dir.join(&name);
    let file = dir.join(format!("{name}.txt"));
    if file.exists() {
        return Err(UsdbError::AlreadyExists(file));
    }
    std::fs::create_dir_all(&dir)?;
    write_new(&file, song)?;
    Ok(file)
}

/// Grava direto na pasta (`<pasta>/Artista - Título.txt`), como a pasta de entrada "Para baixar" espera.
/// Também nunca sobrescreve, nem quando já existe a PASTA de música com esse nome ao lado da entrada.
pub fn save_flat(dir: &Path, song: &SongTxt) -> Result<PathBuf, UsdbError> {
    let name = song_name(song);
    let file = dir.join(format!("{name}.txt"));
    if file.exists() {
        return Err(UsdbError::AlreadyExists(file));
    }
    let folder = dir.with_file_name(&name);
    if folder.is_dir() {
        return Err(UsdbError::AlreadyExists(folder));
    }
    std::fs::create_dir_all(dir)?;
    write_new(&file, song)?;
    Ok(file)
}

fn write_new(file: &Path, song: &SongTxt) -> Result<(), UsdbError> {
    let mut text = song.text.clone();
    if !text.ends_with('\n') {
        text.push('\n');
    }
    // create_new: se outro processo criou no meio-tempo, também não sobrescreve.
    use std::io::Write;
    let mut out = std::fs::File::options()
        .write(true)
        .create_new(true)
        .open(file)
        .map_err(|e| match e.kind() {
            std::io::ErrorKind::AlreadyExists => UsdbError::AlreadyExists(file.to_path_buf()),
            _ => e.into(),
        })?;
    out.write_all(text.as_bytes())?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::{safe_name, save_flat};
    use crate::{SongTxt, UsdbError};

    #[test]
    fn names() {
        assert_eq!(safe_name("AC/DC - What?"), "AC_DC - What_");
        assert_eq!(safe_name("Fim. "), "Fim");
        assert_eq!(safe_name("con"), "_con");
        assert_eq!(safe_name("  "), "_");
    }

    #[test]
    fn flat_never_overwrites() {
        let root = std::env::temp_dir().join(format!("koq-usdb-flat-{}", std::process::id()));
        let inbox = root.join("Para baixar");
        let song = SongTxt {
            id: 1,
            text: "#ARTIST:A\n#TITLE:B\nE".into(),
        };
        let file = save_flat(&inbox, &song).unwrap();
        assert_eq!(file, inbox.join("A - B.txt"));
        assert_eq!(
            std::fs::read_to_string(&file).unwrap(),
            "#ARTIST:A\n#TITLE:B\nE\n"
        );
        assert!(matches!(
            save_flat(&inbox, &song),
            Err(UsdbError::AlreadyExists(_))
        ));
        std::fs::remove_file(&file).unwrap();
        std::fs::create_dir_all(root.join("A - B")).unwrap();
        assert!(matches!(
            save_flat(&inbox, &song),
            Err(UsdbError::AlreadyExists(_))
        ));
        std::fs::remove_dir_all(&root).unwrap();
    }
}
