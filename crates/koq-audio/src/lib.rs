//! Motor de áudio: música, microfone, gravação e retorno ao vivo.
//!
//! Dentro das callbacks: sem alocar, sem trava, sem arquivo, sem log. Elas são duas structs comuns
//! ([`input::InputPath`] e [`output::OutputPath`]), então o simulador ([`sim`]) roda o mesmo código
//! que a placa de som ([`engine`]).

pub mod clock;
pub mod desk;
pub mod engine;
pub mod faults;
pub mod input;
pub mod latency;
pub mod live;
pub mod monitor;
pub mod output;
pub mod playback;
pub mod record;
pub mod sim;
pub mod wiring;
pub mod worker;

/// Emendas (pausa, pulo, corte no retorno) são sempre suavizadas por este tempo.
pub const FADE_S: f64 = 0.005;

/// Interpolação cúbica (Hermite) entre `x[1]` e `x[2]`, com `t` de 0 a 1.
#[inline]
pub(crate) fn hermite(x: [f32; 4], t: f32) -> f32 {
    let c1 = 0.5 * (x[2] - x[0]);
    let c2 = x[0] - 2.5 * x[1] + 2.0 * x[2] - 0.5 * x[3];
    let c3 = 0.5 * (x[3] - x[0]) + 1.5 * (x[1] - x[2]);
    ((c3 * t + c2) * t + c1) * t + x[1]
}
