pub mod app;
pub mod library;
pub mod recordings;
pub mod scores;
pub mod settings;
pub mod stage;

/// O que pode dar errado. A frase é escolhida na interface.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Problem {
    NoMicrophone,
    NoOutput,
    /// O dispositivo existe, mas não abriu.
    AudioDevice,
    /// O `.txt` não dá para ler; o detalhe é a linha, quando se sabe.
    BrokenSong,
    MusicMissing,
    MusicUnreadable,
    EmptyName,
    NewerDatabase,
    NothingToImport,
    Storage,
    /// Sem o UVR, que traz o programa que muda o tom.
    ToneToolMissing,
    ToneFailed,
    Cancelled,
    /// O arquivo da gravação sumiu.
    VoiceMissing,
    ExportFailed,
    /// A calibração tocou, mas o microfone não ouviu.
    NotHeard,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct AppError {
    pub problem: Problem,
    /// Para quem for investigar; não é frase para o cantor.
    pub detail: Option<String>,
}

impl Problem {
    pub(crate) fn with(self, detail: impl std::fmt::Display) -> AppError {
        AppError {
            problem: self,
            detail: Some(detail.to_string()),
        }
    }
}

impl From<Problem> for AppError {
    fn from(problem: Problem) -> Self {
        Self {
            problem,
            detail: None,
        }
    }
}
