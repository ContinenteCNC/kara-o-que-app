//! Preparo de músicas: do `.txt` do UltraStar com um link do YouTube à pasta pronta para cantar.
//!
//! `<músicas>/Para baixar/<nome>.txt` vira `<músicas>/<nome>/` com o `.txt` e três mp3: a música, a
//! voz e o instrumental. O `.txt` só sai da entrada quando tudo deu certo.

pub mod batch;
pub mod fetch;
pub mod inbox;
#[cfg(windows)]
mod live;
pub mod lyrics;
mod pace;
#[cfg(windows)]
mod pickle;
pub mod release;
mod run;
pub mod setup;
pub mod tools;
pub mod uvr;

/// Página das letras e notas, para buscar os `.txt`.
pub const USDB: &str = "https://usdb.animux.de/";

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum PrepError {
    Cancelled,
    /// Já existe uma pasta com o nome da música.
    FolderExists,
    /// O yt-dlp não baixou a música.
    Download(String),
    /// O vídeo tem restrição de idade. `account`: os cookies de uma conta foram usados e não bastaram.
    AgeRestricted {
        account: bool,
        detail: String,
    },
    /// O yt-dlp não leu os cookies do navegador ou do arquivo escolhido.
    Cookies(String),
    /// O UVR não separou.
    Separation(String),
    /// O modelo escolhido (o detalhe) não separa a voz do resto.
    NoStems(String),
    Storage(String),
    /// Uma ferramenta ou o modelo não baixou.
    Network(String),
    /// O arquivo baixado não é o do site oficial.
    Corrupted(String),
    /// Falta espaço no disco desta pasta.
    DiskFull(String),
    /// O instalador (do UVR ou da versão nova) fechou sem instalar.
    Unfinished,
}

impl From<std::io::Error> for PrepError {
    fn from(e: std::io::Error) -> Self {
        Self::Storage(e.to_string())
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Step {
    Starting,
    /// Baixando o yt-dlp.
    Downloader,
    /// Baixando o Deno, que o yt-dlp usa.
    JsEngine,
    /// Baixando o modelo de separação.
    Model,
    Downloading,
    Converting,
    UpdatingDownloader,
    LoadingModel,
    Separating,
    Saving,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Report {
    pub step: Step,
    /// De 0 a 1; `None` = não dá para saber.
    pub done: Option<f64>,
    /// Quanto falta da separação (s).
    pub left: Option<f64>,
}

impl Report {
    pub fn new(step: Step, done: Option<f64>) -> Self {
        Self {
            step,
            done,
            left: None,
        }
    }
}

pub type Progress<'a> = &'a dyn Fn(Report);

#[cfg(test)]
mod testing {
    use std::path::PathBuf;

    /// Pasta temporária que some no fim do teste.
    pub struct Folder(pub PathBuf);

    impl Folder {
        pub fn new(name: &str) -> Self {
            let path = std::env::temp_dir().join(format!("koq-prep-{}-{name}", std::process::id()));
            let _ = std::fs::remove_dir_all(&path);
            std::fs::create_dir_all(&path).unwrap();
            Self(path)
        }
    }

    impl Drop for Folder {
        fn drop(&mut self) {
            let _ = std::fs::remove_dir_all(&self.0);
        }
    }
}
