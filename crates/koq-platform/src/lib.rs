//! O que muda por sistema fica aqui, atrás de traits ou de funções com versão para cada um.

/// Pede ao Windows a prioridade "Pro Audio" (MMCSS) para a thread atual, até ela terminar. O cpal não
/// pede nada por padrão, e com a feature `realtime` pede só a classe "Audio".
#[cfg(windows)]
pub fn promote_audio_thread() -> bool {
    use windows_sys::Win32::System::Threading::AvSetMmThreadCharacteristicsW;
    let mut task = 0;
    // SAFETY: texto constante terminado em zero e ponteiro válido; o sistema desfaz no fim da thread.
    unsafe { !AvSetMmThreadCharacteristicsW(windows_sys::w!("Pro Audio"), &mut task).is_null() }
}

/// Nos outros sistemas a própria camada de áudio cuida da prioridade.
#[cfg(not(windows))]
pub fn promote_audio_thread() -> bool {
    false
}

#[cfg(all(test, windows))]
mod tests {
    #[test]
    fn windows_grants_pro_audio() {
        assert!(
            std::thread::spawn(super::promote_audio_thread)
                .join()
                .unwrap()
        );
    }
}
