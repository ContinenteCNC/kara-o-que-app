//! Criar músicas dentro do programa (o que era o Kara-o-que Studio): cada uma é uma pasta de música comum, já no lugar
//! das outras, e o que é só da criação fica na subpasta `.studio` dela, que a lista de músicas ignora.
#![forbid(unsafe_code)]

pub mod edited;
mod files;
pub mod project;
pub mod work;

pub use files::{curve_bytes, read_curve, save};
pub use koq_hear::Model;
pub use koq_prep::PrepError;
pub use koq_studio as studio;

#[derive(Clone, Debug, PartialEq)]
pub enum CreateError {
    /// Título, artista ou letra em branco.
    MissingText,
    /// Sem vídeo, música nem voz para analisar.
    MissingAudio,
    /// O link não é de um vídeo do YouTube.
    NotAVideo,
    /// Nem a letra nem a voz dizem se é português ou inglês (o código do que a voz parece).
    UnknownLanguage(String),
    /// A letra não encaixou: nenhuma nota.
    NoNotes,
    /// As correções à mão não formam um `.txt`.
    Edit(studio::edit::EditError),
    /// Está na fila ou sendo analisada.
    Busy,
    Unreadable(String),
    UvrMissing,
    Network(String),
    Prep(PrepError),
    Storage(String),
}

impl From<std::io::Error> for CreateError {
    fn from(e: std::io::Error) -> Self {
        Self::Storage(e.to_string())
    }
}

impl From<serde_json::Error> for CreateError {
    fn from(e: serde_json::Error) -> Self {
        Self::Storage(e.to_string())
    }
}

impl From<PrepError> for CreateError {
    fn from(e: PrepError) -> Self {
        Self::Prep(e)
    }
}

impl From<studio::edit::EditError> for CreateError {
    fn from(e: studio::edit::EditError) -> Self {
        Self::Edit(e)
    }
}

pub type Result<T> = std::result::Result<T, CreateError>;
