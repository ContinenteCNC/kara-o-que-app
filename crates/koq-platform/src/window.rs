//! Tela cheia da janela do programa.

/// Cobre o monitor em que a janela está, ou volta ao tamanho de antes. Não chamar da thread da janela.
pub fn set_full_screen(on: bool) {
    #[cfg(windows)]
    let _ = windows_window::set(on);
    #[cfg(not(windows))]
    let _ = on;
}

#[cfg(windows)]
pub use windows_window::own_window;

#[cfg(windows)]
mod windows_window {
    use std::sync::Mutex;
    use windows::Win32::Foundation::{HWND, LPARAM};
    use windows::Win32::Graphics::Gdi::{
        GetMonitorInfoW, MONITOR_DEFAULTTONEAREST, MONITORINFO, MonitorFromWindow,
    };
    use windows::Win32::UI::WindowsAndMessaging::{
        EnumWindows, GWL_STYLE, GetWindowLongPtrW, GetWindowPlacement, GetWindowThreadProcessId,
        HWND_TOP, IsWindowVisible, SWP_FRAMECHANGED, SWP_NOMOVE, SWP_NOOWNERZORDER, SWP_NOSIZE,
        SWP_NOZORDER, SetWindowLongPtrW, SetWindowPlacement, SetWindowPos, WINDOWPLACEMENT,
        WS_OVERLAPPEDWINDOW,
    };
    use windows::core::{BOOL, Error, Result};

    /// Posição e tamanho antes da tela cheia; `None` = em janela.
    static BEFORE: Mutex<Option<WINDOWPLACEMENT>> = Mutex::new(None);

    /// A primeira janela visível deste processo.
    pub fn own_window() -> Option<HWND> {
        unsafe extern "system" fn look(window: HWND, found: LPARAM) -> BOOL {
            let mut process = 0;
            // SAFETY: `found` aponta para o HWND de `own_window`, vivo durante a enumeração.
            unsafe {
                GetWindowThreadProcessId(window, Some(&mut process));
                if process != std::process::id() || !IsWindowVisible(window).as_bool() {
                    return true.into();
                }
                *(found.0 as *mut HWND) = window;
            }
            false.into()
        }
        let mut found = HWND::default();
        // SAFETY: `look` só usa o ponteiro durante esta chamada. Parar no meio devolve erro, de propósito.
        let _ = unsafe { EnumWindows(Some(look), LPARAM(&raw mut found as isize)) };
        (!found.is_invalid()).then_some(found)
    }

    pub fn set(on: bool) -> Result<()> {
        let mut before = BEFORE.lock().unwrap_or_else(|e| e.into_inner());
        if on == before.is_some() {
            return Ok(());
        }
        let window = own_window().ok_or_else(Error::empty)?;
        let frame = WS_OVERLAPPEDWINDOW.0 as isize;
        // SAFETY: janela nossa e estruturas com o tamanho declarado.
        unsafe {
            let style = GetWindowLongPtrW(window, GWL_STYLE);
            if let Some(place) = before.take() {
                SetWindowLongPtrW(window, GWL_STYLE, style | frame);
                SetWindowPlacement(window, &place)?;
                let keep = SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER;
                let flags = keep | SWP_NOOWNERZORDER | SWP_FRAMECHANGED;
                return SetWindowPos(window, None, 0, 0, 0, 0, flags);
            }
            let mut place = WINDOWPLACEMENT {
                length: size_of::<WINDOWPLACEMENT>() as u32,
                ..Default::default()
            };
            GetWindowPlacement(window, &mut place)?;
            let mut monitor = MONITORINFO {
                cbSize: size_of::<MONITORINFO>() as u32,
                ..Default::default()
            };
            let at = MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST);
            GetMonitorInfoW(at, &mut monitor).ok()?;
            SetWindowLongPtrW(window, GWL_STYLE, style & !frame);
            *before = Some(place);
            let r = monitor.rcMonitor;
            let (w, h) = (r.right - r.left, r.bottom - r.top);
            let flags = SWP_NOOWNERZORDER | SWP_FRAMECHANGED;
            SetWindowPos(window, Some(HWND_TOP), r.left, r.top, w, h, flags)
        }
    }
}
