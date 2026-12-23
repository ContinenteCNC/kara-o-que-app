//! Abre o instalador de outro programa.

use std::io;
use std::path::Path;

/// Abre o instalador e espera a janela dele fechar. Pelo Shell, que mostra o pedido de administrador do
/// Windows se o instalador precisar; recusar esse pedido conta como fechar a janela.
#[cfg(windows)]
pub fn run_installer(exe: &Path) -> io::Result<()> {
    use windows::Win32::Foundation::{CloseHandle, ERROR_CANCELLED};
    use windows::Win32::System::Threading::{INFINITE, WaitForSingleObject};
    use windows::Win32::UI::Shell::{
        SEE_MASK_NOASYNC, SEE_MASK_NOCLOSEPROCESS, SHELLEXECUTEINFOW, ShellExecuteExW,
    };
    use windows::Win32::UI::WindowsAndMessaging::SW_SHOWNORMAL;
    use windows::core::{HSTRING, PCWSTR};
    let file = HSTRING::from(exe);
    let mut info = SHELLEXECUTEINFOW {
        cbSize: size_of::<SHELLEXECUTEINFOW>() as u32,
        fMask: SEE_MASK_NOCLOSEPROCESS | SEE_MASK_NOASYNC,
        lpFile: PCWSTR(file.as_ptr()),
        nShow: SW_SHOWNORMAL.0,
        ..Default::default()
    };
    // SAFETY: `file` e `info` vivem durante a chamada; o processo devolvido é nosso e fechado aqui.
    unsafe {
        match ShellExecuteExW(&mut info) {
            Err(e) if e.code() == ERROR_CANCELLED.to_hresult() => return Ok(()),
            other => other?,
        }
        if !info.hProcess.is_invalid() {
            WaitForSingleObject(info.hProcess, INFINITE);
            let _ = CloseHandle(info.hProcess);
        }
    }
    Ok(())
}

#[cfg(not(windows))]
pub fn run_installer(_exe: &Path) -> io::Result<()> {
    Err(io::ErrorKind::Unsupported.into())
}
