//! Quem já usava o programa continua no Windows comum. Um só teste neste arquivo: a pasta de dados vem do ambiente.

use koq_api::api::settings::{SoundMode, settings};

#[test]
fn updating_keeps_the_mode() {
    let dir = std::env::temp_dir().join(format!("koq-updating-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(dir.join("config.json"), r#"{"mic":{"delay_ms":67.0}}"#).unwrap();
    // SAFETY: só este teste roda neste processo, antes de qualquer leitura do ambiente.
    unsafe { std::env::set_var("KOQ_DATA", &dir) };
    assert!(matches!(settings().unwrap().sound_mode, SoundMode::Shared));
    let _ = std::fs::remove_dir_all(&dir);
}
