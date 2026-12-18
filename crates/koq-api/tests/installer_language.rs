//! Idioma escolhido no Kara-o-que-Setup. Um só teste neste arquivo: a pasta de dados vem do ambiente.

use koq_api::api::settings::{Choice, INSTALLER_LANGUAGE, set_choice, startup};

#[test]
fn installer_language_counts_until_one_is_chosen() {
    let dir = std::env::temp_dir().join(format!("koq-lang-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    // SAFETY: só este teste roda neste processo, antes de qualquer leitura do ambiente.
    unsafe { std::env::set_var("KOQ_DATA", &dir) };
    assert_eq!(startup().unwrap().language, None);
    std::fs::write(dir.join(INSTALLER_LANGUAGE), "en\r\n").unwrap();
    assert_eq!(startup().unwrap().language.as_deref(), Some("en"));
    set_choice(Choice::Language, Some("pt".into())).unwrap();
    assert_eq!(startup().unwrap().language.as_deref(), Some("pt"));
    let _ = std::fs::remove_dir_all(&dir);
}
