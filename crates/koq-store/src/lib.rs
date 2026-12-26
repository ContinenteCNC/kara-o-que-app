//! Dados do usuário: banco SQLite, `config.json` e gravações.

pub mod config;
pub mod curve;
pub mod db;
pub mod recordings;
pub mod songs;
pub mod summary;

use std::path::{Path, PathBuf};

#[derive(Debug)]
pub enum StoreError {
    Sqlite(rusqlite::Error),
    Io(std::io::Error),
    Json(serde_json::Error),
    /// Nome de cantor vazio.
    EmptyName,
    /// Outro usuário ativo já tem esse nome.
    NameTaken,
    /// O banco é de uma versão mais nova do programa.
    NewerDatabase,
    NotFound,
}

pub type Result<T> = std::result::Result<T, StoreError>;

impl From<rusqlite::Error> for StoreError {
    fn from(e: rusqlite::Error) -> Self {
        Self::Sqlite(e)
    }
}

impl From<std::io::Error> for StoreError {
    fn from(e: std::io::Error) -> Self {
        Self::Io(e)
    }
}

impl From<serde_json::Error> for StoreError {
    fn from(e: serde_json::Error) -> Self {
        Self::Json(e)
    }
}

/// Pasta de dados no PC: `KOQ_DATA`, senão `%APPDATA%\Kara-o-que`, senão `~/.kara-o-que`.
/// No celular quem diz a pasta é o sistema.
pub fn data_dir() -> PathBuf {
    folder("KOQ_DATA", "Kara-o-que")
}

fn folder(variable: &str, name: &str) -> PathBuf {
    std::env::var_os(variable).map_or_else(|| own_folder(name), PathBuf::from)
}

/// `dir` é a pasta de dados de verdade, e não uma de teste (`KOQ_DATA`, `--data`).
pub(crate) fn is_standard(dir: &Path) -> bool {
    dir == own_folder("Kara-o-que")
}

fn own_folder(name: &str) -> PathBuf {
    match std::env::var_os("APPDATA") {
        Some(base) => PathBuf::from(base).join(name),
        None => std::env::home_dir()
            .unwrap_or_default()
            .join(format!(".{}", name.to_lowercase())),
    }
}

/// Um caminho como o 1.x guarda no banco, para o mesmo arquivo dar sempre o mesmo texto: completo e,
/// no Windows, em minúsculas e com barras invertidas.
pub fn song_key(path: &Path) -> Result<String> {
    let full = std::path::absolute(path)?.to_string_lossy().into_owned();
    if !cfg!(windows) {
        return Ok(full);
    }
    // Letra por letra: só trocas de um por um, como as do Windows.
    let lower = |c: char| {
        let mut all = c.to_lowercase();
        match (all.next(), all.next()) {
            (Some(l), None) => l,
            _ => c,
        }
    };
    Ok(full
        .chars()
        .map(|c| if c == '/' { '\\' } else { lower(c) })
        .collect())
}

/// Agora, na hora local, como vai para o banco e para o JSON.
pub fn now() -> String {
    chrono::Local::now().format("%Y-%m-%dT%H:%M:%S").to_string()
}

/// Escreve ao lado e troca: se o programa cair no meio, fica o arquivo antigo ou o novo, nunca metade.
fn write_atomic(path: &Path, bytes: &[u8]) -> Result<()> {
    if let Some(dir) = path.parent() {
        std::fs::create_dir_all(dir)?;
    }
    let mut part = path.as_os_str().to_owned();
    part.push(".tmp");
    std::fs::write(&part, bytes)?;
    Ok(std::fs::rename(&part, path)?)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Pasta temporária que some no fim do teste.
    pub struct Folder {
        pub path: PathBuf,
    }

    impl Folder {
        pub fn new(name: &str) -> Self {
            let path = std::env::temp_dir().join(format!("koq-{}-{name}", std::process::id()));
            let _ = std::fs::remove_dir_all(&path);
            std::fs::create_dir_all(&path).unwrap();
            Self { path }
        }
    }

    impl Drop for Folder {
        fn drop(&mut self) {
            let _ = std::fs::remove_dir_all(&self.path);
        }
    }

    #[cfg(windows)]
    #[test]
    fn same_file_same_key() {
        let key = |p: &str| song_key(Path::new(p)).unwrap();
        assert_eq!(key(r"D:\Músicas\ÁGUA\x.TXT"), r"d:\músicas\água\x.txt");
        assert_eq!(
            key("D:/Músicas/a/../ÁGUA/x.txt"),
            key(r"d:\MÚSICAS\água\X.txt")
        );
    }

    #[test]
    fn time_has_the_old_format() {
        let t = now();
        assert_eq!((t.len(), &t[10..11]), (19, "T"));
    }
}
