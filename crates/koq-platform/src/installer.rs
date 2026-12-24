//! Abre o instalador de outro programa.

use std::io;
use std::path::Path;

/// Abre o instalador e espera a janela dele fechar. Pelo Shell, que mostra o pedido de administrador do
/// Windows se o instalador precisar; recusar esse pedido conta como fechar a janela.
///
/// A janela pode demorar (o antivírus lê o arquivo inteiro antes: 29 s medidos com 1,7 GB). Quando ela aparece,
/// vem para a frente e `shown` é chamada, uma vez.
#[cfg(windows)]
pub fn run_installer(exe: &Path, shown: &dyn Fn()) -> io::Result<()> {
    use std::sync::atomic::Ordering::Relaxed;
    use windows::Win32::Foundation::{CloseHandle, ERROR_CANCELLED, WAIT_TIMEOUT};
    use windows::Win32::System::Threading::{GetProcessId, WaitForSingleObject};
    use windows::Win32::UI::Shell::{
        SEE_MASK_NOASYNC, SEE_MASK_NOCLOSEPROCESS, SHELLEXECUTEINFOW, ShellExecuteExW,
    };
    use windows::Win32::UI::WindowsAndMessaging::SW_SHOWNORMAL;
    use windows::core::{HSTRING, PCWSTR};
    let file = HSTRING::from(exe);
    let mut info = SHELLEXECUTEINFOW {
        cbSize: size_of::<SHELLEXECUTEINFOW>() as u32,
        fMask: SEE_MASK_NOCLOSEPROCESS | SEE_MASK_NOASYNC,
        // Com a nossa janela, o pedido de administrador abre na frente dela.
        hwnd: crate::window::own_window().unwrap_or_default(),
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
            front::RUNNING.store(GetProcessId(info.hProcess), Relaxed);
            let mut seen = false;
            while WaitForSingleObject(info.hProcess, 250) == WAIT_TIMEOUT {
                if !seen && installer_to_front() {
                    seen = true;
                    shown();
                }
            }
            front::RUNNING.store(0, Relaxed);
            let _ = CloseHandle(info.hProcess);
        }
    }
    Ok(())
}

#[cfg(not(windows))]
pub fn run_installer(_exe: &Path, _shown: &dyn Fn()) -> io::Result<()> {
    Err(io::ErrorKind::Unsupported.into())
}

/// Traz para a frente a janela do instalador aberto por [`run_installer`]. `false` = ela ainda não apareceu. Se a
/// pessoa está noutro programa, o Windows só a faz piscar na barra de tarefas.
pub fn installer_to_front() -> bool {
    #[cfg(windows)]
    return front::bring();
    #[cfg(not(windows))]
    false
}

#[cfg(windows)]
mod front {
    use std::sync::atomic::{AtomicU32, Ordering::Relaxed};
    use windows::Win32::Foundation::{CloseHandle, HWND, LPARAM, RECT};
    use windows::Win32::System::Diagnostics::ToolHelp::{
        CreateToolhelp32Snapshot, PROCESSENTRY32W, Process32FirstW, Process32NextW,
        TH32CS_SNAPPROCESS,
    };
    use windows::Win32::UI::WindowsAndMessaging::{
        EnumWindows, GetLastActivePopup, GetWindowRect, GetWindowThreadProcessId, IsIconic,
        IsWindowVisible, SW_RESTORE, SetForegroundWindow, ShowWindow,
    };
    use windows::core::BOOL;

    /// O processo do instalador aberto; 0 = nenhum.
    pub static RUNNING: AtomicU32 = AtomicU32::new(0);

    pub fn bring() -> bool {
        let first = RUNNING.load(Relaxed);
        if first == 0 {
            return false;
        }
        let Some(window) = window_of(&family(first)) else {
            return false;
        };
        // SAFETY: só chamadas com uma janela que pode até já ter fechado; nesse caso elas falham sem efeito.
        unsafe {
            let window = GetLastActivePopup(window);
            if IsIconic(window).as_bool() {
                let _ = ShowWindow(window, SW_RESTORE);
            }
            let _ = SetForegroundWindow(window);
        }
        true
    }

    /// O processo e os que ele abriu: a janela do Inno Setup é de um filho do `.exe`.
    fn family(first: u32) -> Vec<u32> {
        let mut pairs = Vec::new();
        // SAFETY: a estrutura tem o tamanho declarado e a lista é fechada aqui.
        unsafe {
            if let Ok(list) = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0) {
                let mut entry = PROCESSENTRY32W {
                    dwSize: size_of::<PROCESSENTRY32W>() as u32,
                    ..Default::default()
                };
                let mut more = Process32FirstW(list, &mut entry).is_ok();
                while more {
                    pairs.push((entry.th32ParentProcessID, entry.th32ProcessID));
                    more = Process32NextW(list, &mut entry).is_ok();
                }
                let _ = CloseHandle(list);
            }
        }
        let mut all = vec![first];
        let mut i = 0;
        while i < all.len() {
            for &(parent, child) in &pairs {
                if parent == all[i] && !all.contains(&child) {
                    all.push(child);
                }
            }
            i += 1;
        }
        all
    }

    struct Search<'a> {
        processes: &'a [u32],
        found: Option<HWND>,
    }

    fn window_of(processes: &[u32]) -> Option<HWND> {
        unsafe extern "system" fn look(window: HWND, search: LPARAM) -> BOOL {
            // SAFETY: `search` aponta para o `Search` de `window_of`, vivo durante a enumeração.
            unsafe {
                let search = &mut *(search.0 as *mut Search<'_>);
                let mut process = 0;
                GetWindowThreadProcessId(window, Some(&mut process));
                if !search.processes.contains(&process) || !IsWindowVisible(window).as_bool() {
                    return true.into();
                }
                // O Inno Setup tem também uma janela "visível" de tamanho zero.
                let mut r = RECT::default();
                let sized = GetWindowRect(window, &mut r).is_ok();
                let sized = sized && r.right - r.left > 50 && r.bottom - r.top > 50;
                if !sized && !IsIconic(window).as_bool() {
                    return true.into();
                }
                search.found = Some(window);
            }
            false.into()
        }
        let mut search = Search {
            processes,
            found: None,
        };
        // SAFETY: `look` só usa o ponteiro durante esta chamada. Parar no meio devolve erro, de propósito.
        let _ = unsafe { EnumWindows(Some(look), LPARAM(&raw mut search as isize)) };
        search.found
    }

    #[cfg(test)]
    mod tests {
        use super::*;

        #[test]
        fn finds_the_programs_a_program_opened() {
            let mut tool = std::process::Command::new("cmd")
                .args(["/c", "ping -n 5 127.0.0.1 > nul"])
                .spawn()
                .unwrap();
            std::thread::sleep(std::time::Duration::from_secs(1));
            assert!(family(tool.id()).len() >= 2);
            assert!(!bring());
            tool.kill().unwrap();
            tool.wait().unwrap();
        }
    }
}
