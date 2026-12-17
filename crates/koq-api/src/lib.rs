//! Única crate que o Flutter enxerga. `frb_generated.rs` é gerado pela ponte.
pub mod api;
mod data;
mod frb_generated;
mod mic;
mod original;
mod playback;
#[doc(hidden)]
pub mod stage;
mod tracks;
