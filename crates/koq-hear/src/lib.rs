//! As redes que ouvem a voz separada: wav2vec2 (quando cada letra soa) e Whisper (o que foi cantado e em que idioma).
//!
//! Os grafos vão no programa, sem os pesos (`graphs/`, feitos por `scripts/studio_graphs.py`): cada peso aponta para o
//! lugar dele no arquivo que os autores publicaram no Hugging Face, baixado uma vez por [`koq_prep`]. Roda na placa de
//! vídeo pelo DirectML; se ela não der conta, no processador.
//!
//! [`koq_prep`]: https://github.com/ContinenteCNC/kara-o-que-app

#![forbid(unsafe_code)]

mod letters;
mod mel;
mod net;
mod whisper;

pub use letters::Aligner;
pub use net::{HearError, Model, Place};
pub use whisper::Whisper;

/// Taxa do áudio que as redes recebem, em mono.
pub const RATE: u32 = 16_000;
