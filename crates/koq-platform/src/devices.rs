//! Avisa quando um dispositivo de áudio aparece, some ou vira o padrão. Uma thread olha a lista do
//! Windows duas vezes por segundo: só lê nomes, sem abrir nada, e não atrapalha quem está tocando.

use std::sync::Once;
use std::sync::atomic::{AtomicU64, Ordering::Relaxed};

static REVISION: AtomicU64 = AtomicU64::new(0);
static WATCH: Once = Once::new();

/// Muda a cada alteração. A primeira chamada começa a vigiar.
pub fn devices_revision() -> u64 {
    WATCH.call_once(|| {
        #[cfg(windows)]
        std::thread::spawn(windows_list::watch);
    });
    REVISION.load(Relaxed)
}

#[cfg(windows)]
mod windows_list {
    use super::{REVISION, Relaxed};
    use std::time::Duration;
    use windows::Win32::Media::Audio::{
        DEVICE_STATE_ACTIVE, IMMDeviceEnumerator, MMDeviceEnumerator, eCapture, eConsole, eRender,
    };
    use windows::Win32::System::Com::{
        CLSCTX_ALL, COINIT_MULTITHREADED, CoCreateInstance, CoInitializeEx, CoTaskMemFree,
    };
    use windows::core::{PWSTR, Result};

    const POLL: Duration = Duration::from_millis(500);

    pub fn watch() {
        // SAFETY: esta thread é só nossa e fica viva até o fim do programa.
        let devices = unsafe {
            let _ = CoInitializeEx(None, COINIT_MULTITHREADED);
            CoCreateInstance::<_, IMMDeviceEnumerator>(&MMDeviceEnumerator, None, CLSCTX_ALL)
        };
        let Ok(devices) = devices else { return };
        let mut last = read(&devices).ok();
        loop {
            std::thread::sleep(POLL);
            // Uma leitura que falha no meio de uma troca não é uma mudança.
            let Ok(now) = read(&devices) else { continue };
            if last.as_ref().is_some_and(|l| *l != now) {
                REVISION.fetch_add(1, Relaxed);
            }
            last = Some(now);
        }
    }

    /// Identificação de tudo o que está ligado, com os padrões na frente.
    pub fn read(devices: &IMMDeviceEnumerator) -> Result<Vec<String>> {
        let mut all = Vec::new();
        for flow in [eCapture, eRender] {
            // SAFETY: interfaces válidas; o Windows aloca o texto e nós o liberamos em `text`.
            unsafe {
                let default = devices.GetDefaultAudioEndpoint(flow, eConsole);
                all.push(default.and_then(|d| text(d.GetId()?)).unwrap_or_default());
                let list = devices.EnumAudioEndpoints(flow, DEVICE_STATE_ACTIVE)?;
                for i in 0..list.GetCount()? {
                    all.push(text(list.Item(i)?.GetId()?)?);
                }
            }
        }
        Ok(all)
    }

    /// # Safety
    /// `p` é um texto terminado em zero que o Windows alocou para nós.
    unsafe fn text(p: PWSTR) -> Result<String> {
        // SAFETY: garantido por quem chama.
        unsafe {
            let s = String::from_utf16_lossy(p.as_wide());
            CoTaskMemFree(Some(p.0.cast()));
            Ok(s)
        }
    }
}
