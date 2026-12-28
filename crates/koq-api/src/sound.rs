//! Por onde o som passa: o Windows comum, o modo exclusivo dele ou um driver ASIO.

use crate::data::DELAY_MS;
use koq_audio::engine::Sound;
use koq_store::config::Config;
use std::sync::atomic::{AtomicU32, Ordering::SeqCst};

/// Tamanhos de bloco oferecidos: ms no exclusivo, amostras no ASIO.
pub const EXCLUSIVE_MS: [f64; 3] = [3.0, 5.0, 10.0];
pub const ASIO_FRAMES: [f64; 4] = [64.0, 128.0, 256.0, 512.0];
/// Medido no PC do Bruno (2026-12-27): 64 deu 7,4 ms, mas chiou depois de um tempo; 128 deu 8,3.
const ASIO_DEFAULT: f64 = 128.0;

/// Conversores, cabo e ar, que nenhum modo informa: ponto de partida até a pessoa calibrar (ms).
const HARDWARE_MS: f64 = 5.0;

/// O modo escolhido em Configurações.
pub fn chosen(c: &Config) -> Sound {
    let one_of = |key, all: &[f64], default| {
        let v = c.get("audio", key).unwrap_or(default);
        if all.contains(&v) { v } else { default }
    };
    match c.get::<String>("audio", "mode").as_deref() {
        Some("exclusive") => {
            Sound::Exclusive(one_of("exclusive_ms", &EXCLUSIVE_MS, EXCLUSIVE_MS[0]))
        }
        Some("asio") => Sound::Asio(one_of("asio_block", &ASIO_FRAMES, ASIO_DEFAULT) as u32),
        _ => Sound::Shared,
    }
}

/// Instalação nova começa no exclusivo. Quem já usava o programa fica como estava: sem nada escrito, o comum.
pub fn first_time(c: &mut Config) -> koq_store::Result<()> {
    c.set("audio", "mode", "exclusive")
}

/// Onde ficam a compensação de atraso e a data da medida. O atraso muda com o modo e com o bloco: uma para cada.
pub fn delay_keys(s: Sound) -> (String, String) {
    let end = match s {
        Sound::Shared => String::new(),
        Sound::Exclusive(ms) => format!("_exclusive_{ms}"),
        Sound::Asio(frames) => format!("_asio_{frames}"),
    };
    (format!("delay_ms{end}"), format!("calibrated_at{end}"))
}

/// Compensação de atraso neste modo (ms): a medida, a ajustada à mão ou a estimada.
pub fn delay_ms(c: &Config, s: Sound) -> f64 {
    let default = match s {
        Sound::Shared => DELAY_MS,
        Sound::Exclusive(ms) => (2.0 * ms + HARDWARE_MS).round(),
        Sound::Asio(frames) => (2.0 * f64::from(frames) / 48.0 + HARDWARE_MS).round(),
    };
    c.get("mic", &delay_keys(s).0).unwrap_or(default)
}

static LISTENING: AtomicU32 = AtomicU32::new(0);

/// Enquanto existir, a música aberta por trás larga os dispositivos que só ela poderia usar.
pub struct Listening(());

impl Listening {
    pub fn start() -> Self {
        LISTENING.fetch_add(1, SeqCst);
        Self(())
    }

    pub fn any() -> bool {
        LISTENING.load(SeqCst) > 0
    }
}

impl Drop for Listening {
    fn drop(&mut self) {
        LISTENING.fetch_sub(1, SeqCst);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn each_mode_keeps_its_own_delay() {
        let dir = std::env::temp_dir().join(format!("koq-sound-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let mut c = Config::open(&dir.join("config.json"));
        assert_eq!(chosen(&c), Sound::Shared);
        assert_eq!(delay_ms(&c, chosen(&c)), DELAY_MS);
        c.set("mic", "delay_ms", 45.0).unwrap();
        c.set("audio", "mode", "asio").unwrap();
        assert_eq!(chosen(&c), Sound::Asio(128));
        assert_eq!(delay_ms(&c, chosen(&c)), 10.0);
        c.set("mic", "delay_ms_asio_128", 8.0).unwrap();
        assert_eq!(delay_ms(&c, chosen(&c)), 8.0);
        c.set("audio", "asio_block", 64.0).unwrap();
        assert_eq!(
            delay_ms(&c, chosen(&c)),
            8.0f64.max(2.0 * 64.0 / 48.0 + 5.0).round()
        );
        c.set("audio", "asio_block", 7.0).unwrap();
        assert_eq!(chosen(&c), Sound::Asio(128));
        c.set("audio", "mode", "exclusive").unwrap();
        assert_eq!(delay_keys(chosen(&c)).0, "delay_ms_exclusive_3");
        assert_eq!(delay_ms(&c, chosen(&c)), 11.0);
        assert_eq!(delay_ms(&c, Sound::Shared), 45.0);
        let mut new = Config::open(&dir.join("nova.json"));
        first_time(&mut new).unwrap();
        assert_eq!(chosen(&new), Sound::Exclusive(3.0));
        std::fs::remove_dir_all(dir).unwrap();
    }
}
