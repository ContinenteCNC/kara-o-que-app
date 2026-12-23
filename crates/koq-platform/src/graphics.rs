//! Placas de vídeo do computador.

/// Os nomes das placas, inclusive a que não tem monitor ligado (notebook com duas).
pub fn graphics_cards() -> Vec<String> {
    #[cfg(windows)]
    {
        read().unwrap_or_default()
    }
    #[cfg(not(windows))]
    Vec::new()
}

#[cfg(windows)]
fn read() -> windows::core::Result<Vec<String>> {
    use windows::Win32::Graphics::Dxgi::{
        CreateDXGIFactory1, DXGI_ADAPTER_FLAG_SOFTWARE, IDXGIFactory1,
    };
    let mut names = Vec::new();
    // SAFETY: chamadas COM sem ponteiros nossos; os objetos se liberam sozinhos.
    unsafe {
        let factory: IDXGIFactory1 = CreateDXGIFactory1()?;
        for i in 0.. {
            let Ok(card) = factory.EnumAdapters1(i) else {
                break;
            };
            let about = card.GetDesc1()?;
            if about.Flags & DXGI_ADAPTER_FLAG_SOFTWARE.0 as u32 != 0 {
                continue;
            }
            let end = about.Description.iter().position(|&c| c == 0);
            let end = end.unwrap_or(about.Description.len());
            let name = String::from_utf16_lossy(&about.Description[..end]);
            let name = name.trim().to_owned();
            if !name.is_empty() && !names.contains(&name) {
                names.push(name);
            }
        }
    }
    Ok(names)
}
