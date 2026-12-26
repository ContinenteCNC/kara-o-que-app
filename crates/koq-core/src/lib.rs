//! Núcleo do Kara-o-que?: recebe números e devolve números.
//!
//! Sem arquivo, dispositivo, rede ou relógio, e sem depender das outras crates.
#![forbid(unsafe_code)]

pub mod conv;
pub mod fx;
pub mod momentum;
pub mod noise;
pub mod pitch;
pub mod scale;
pub mod score;
pub mod sha256;
pub mod summary;
pub mod swiftf0;
pub mod ultrastar;

/// Versão do programa, única para todo o workspace.
pub const VERSION: &str = env!("CARGO_PKG_VERSION");

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn version_has_three_numbers() {
        let parts: Vec<_> = VERSION.split('.').collect();
        assert_eq!(parts.len(), 3);
        assert!(parts.iter().all(|p| p.parse::<u32>().is_ok()));
    }
}
