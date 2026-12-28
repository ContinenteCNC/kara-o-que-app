//! O que muda por sistema fica aqui, atrás de traits ou de funções com versão para cada um.

#[cfg(windows)]
mod asio;
mod devices;
pub mod direct;
#[cfg(windows)]
mod exclusive;
mod graphics;
mod installer;
mod pipe;
mod process;
pub mod secrets;
mod window;

pub use devices::devices_revision;
pub use graphics::graphics_cards;
pub use installer::{installer_to_front, run_installer};
#[cfg(windows)]
pub use pipe::Pipe;
pub use process::Tool;
use std::path::{Path, PathBuf};
pub use window::{close_window, set_full_screen};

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

/// Pasta do Ultimate Vocal Remover 6: `chosen` (do config.json), a do instalador dele ou a padrão.
/// Com `KOQ_NO_UVR` no ambiente, finge que não há nenhum: para testar as telas num PC que já o tem.
#[cfg(windows)]
pub fn uvr_folder(chosen: Option<PathBuf>) -> Option<PathBuf> {
    use winreg::RegKey;
    use winreg::enums::{HKEY_CURRENT_USER, HKEY_LOCAL_MACHINE, KEY_READ, KEY_WOW64_64KEY};
    if std::env::var_os("KOQ_NO_UVR").is_some() {
        return None;
    }
    let mut found: Vec<PathBuf> = chosen.into_iter().collect();
    for root in [HKEY_CURRENT_USER, HKEY_LOCAL_MACHINE] {
        let path = r"Software\Microsoft\Windows\CurrentVersion\Uninstall";
        let Ok(list) =
            RegKey::predef(root).open_subkey_with_flags(path, KEY_READ | KEY_WOW64_64KEY)
        else {
            continue;
        };
        for app in list.enum_keys().flatten() {
            let Ok(app) = list.open_subkey(app) else {
                continue;
            };
            let name: String = app.get_value("DisplayName").unwrap_or_default();
            if name.starts_with("Ultimate Vocal Remover")
                && let Ok(dir) = app.get_value::<String, _>("InstallLocation")
            {
                found.push(dir.into());
            }
        }
    }
    if let Some(base) = std::env::var_os("LOCALAPPDATA") {
        found.push(PathBuf::from(base).join(r"Programs\Ultimate Vocal Remover 6"));
    }
    found.into_iter().find(|d| d.join("UVR_CLI.exe").is_file())
}

#[cfg(not(windows))]
pub fn uvr_folder(_chosen: Option<PathBuf>) -> Option<PathBuf> {
    None
}

/// Pasta Documentos da pessoa, onde quer que ela esteja (outro disco, OneDrive). `None` = o sistema não disse.
pub fn documents_folder() -> Option<PathBuf> {
    #[cfg(windows)]
    {
        use std::os::windows::ffi::OsStringExt;
        use windows::Win32::System::Com::CoTaskMemFree;
        use windows::Win32::UI::Shell::{
            FOLDERID_Documents, KF_FLAG_DEFAULT, SHGetKnownFolderPath,
        };
        // SAFETY: o texto que o Windows devolve termina em zero; é copiado antes de ser liberado, uma vez só.
        unsafe {
            let text = SHGetKnownFolderPath(&FOLDERID_Documents, KF_FLAG_DEFAULT, None).ok()?;
            let path = std::ffi::OsString::from_wide(text.as_wide());
            CoTaskMemFree(Some(text.0.cast()));
            Some(path.into())
        }
    }
    #[cfg(not(windows))]
    None
}

/// Mostra um arquivo, já selecionado, no gerenciador de arquivos.
pub fn reveal(path: &Path) {
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        let select = format!("/select,\"{}\"", path.display());
        let _ = std::process::Command::new("explorer")
            .raw_arg(select)
            .spawn();
    }
    #[cfg(not(windows))]
    let _ = path;
}

/// Abre uma página no navegador, ou uma pasta no gerenciador de arquivos.
pub fn open(target: &str) {
    #[cfg(windows)]
    let _ = std::process::Command::new("explorer").arg(target).spawn();
    #[cfg(not(windows))]
    let _ = target;
}

/// Espaço livre (bytes) no disco de uma pasta que já existe; `None` se não der para saber.
pub fn free_space(folder: &Path) -> Option<u64> {
    #[cfg(windows)]
    {
        use windows::Win32::Storage::FileSystem::GetDiskFreeSpaceExW;
        let mut free = 0;
        let folder = windows::core::HSTRING::from(folder);
        // SAFETY: o caminho e o número vivem durante a chamada.
        unsafe { GetDiskFreeSpaceExW(&folder, Some(&mut free), None, None).ok()? };
        Some(free)
    }
    #[cfg(not(windows))]
    {
        let _ = folder;
        None
    }
}

#[cfg(all(test, windows))]
mod tests {
    #[test]
    fn programs_end_with_everything_they_opened() {
        let start = std::time::Instant::now();
        let mut tool = super::Tool::spawn(
            std::process::Command::new("cmd").args(["/c", "ping -n 30 127.0.0.1 > nul"]),
        )
        .unwrap();
        assert!(tool.finished().unwrap().is_none());
        drop(tool);
        assert!(start.elapsed().as_secs() < 5);
        assert!(super::free_space(&std::env::temp_dir()).is_some());
    }

    #[test]
    fn windows_says_where_documents_is() {
        assert!(super::documents_folder().unwrap().is_absolute());
    }

    #[test]
    fn windows_grants_pro_audio() {
        assert!(
            std::thread::spawn(super::promote_audio_thread)
                .join()
                .unwrap()
        );
    }
}
