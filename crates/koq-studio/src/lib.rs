//! Criação de músicas: a letra e a voz viram o `.txt` do UltraStar.
//!
//! Veio do Kara-o-que Studio, em Python. A ordem é a mesma: letra em sílabas ([`words`]), encaixe no áudio
//! ([`align`]), afinação ([`curve`]) e notas ([`notes`]). [`order`] acha a ordem cantada de uma letra resumida e
//! [`edit`] guarda as correções à mão. Tudo aqui recebe e devolve números e textos.
#![forbid(unsafe_code)]

pub mod align;
pub mod criteria;
pub mod curve;
pub mod edit;
pub mod fuse;
mod math;
pub mod notes;
pub mod order;
mod repeats;
pub mod review;
mod shape;
pub mod txt;
pub mod words;
