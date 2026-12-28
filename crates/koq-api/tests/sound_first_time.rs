//! Instalação nova começa no exclusivo. Um só teste neste arquivo: a pasta de dados vem do ambiente.

use koq_api::api::settings::{INSTALLER_LANGUAGE, SoundMode, set_sound_mode, settings};

#[test]
fn a_new_installation_starts_exclusive() {
    let dir = std::env::temp_dir().join(format!("koq-first-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    // O instalador já deixa este arquivo: a pasta existir não quer dizer que o programa já foi usado.
    std::fs::write(dir.join(INSTALLER_LANGUAGE), "pt").unwrap();
    // SAFETY: só este teste roda neste processo, antes de qualquer leitura do ambiente.
    unsafe { std::env::set_var("KOQ_DATA", &dir) };
    assert!(matches!(
        settings().unwrap().sound_mode,
        SoundMode::Exclusive
    ));
    set_sound_mode(SoundMode::Shared).unwrap();
    assert!(matches!(settings().unwrap().sound_mode, SoundMode::Shared));
    let _ = std::fs::remove_dir_all(&dir);
}
