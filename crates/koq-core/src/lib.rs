//! Núcleo do Kara-o-que?: recebe números e devolve números.
//!
//! Sem arquivo, dispositivo, rede ou relógio, e sem depender das outras crates.
#![forbid(unsafe_code)]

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
