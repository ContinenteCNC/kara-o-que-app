//! Única crate que o Flutter enxerga. `frb_generated.rs` é gerado pela ponte.
pub mod api;
mod data;
mod desk;
mod frb_generated;
mod mic;
mod original;
mod playback;
mod sound;
#[doc(hidden)]
pub mod stage;
mod tracks;

/// Chamada pelo `main.cpp` ao fechar o programa, quando o Dart já não roda.
#[unsafe(no_mangle)]
pub extern "C" fn koq_hush() {
    koq_platform::direct::hush();
}
