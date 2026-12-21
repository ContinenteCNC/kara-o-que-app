//! Segredos pequenos no cofre do sistema: no Windows, o Gerenciador de Credenciais (só o usuário do
//! Windows lê, e o sistema guarda cifrado). Cada segredo tem um nome; os do programa começam por
//! [`PREFIX`]. Nos outros sistemas ainda não há cofre: as funções dizem `Unsupported` e quem chama
//! guarda de outro jeito.

use std::io;

/// Começo do nome de todo segredo do programa no cofre.
pub const PREFIX: &str = "Kara-o-que/";

/// O maior segredo que o Gerenciador de Credenciais aceita (5 x 512 bytes).
pub const MAX_BYTES: usize = 2560;

#[cfg(windows)]
mod imp {
    use super::{MAX_BYTES, PREFIX};
    use std::io;
    use windows_sys::Win32::Security::Credentials::{
        CRED_PERSIST_LOCAL_MACHINE, CRED_TYPE_GENERIC, CREDENTIALW, CredDeleteW, CredEnumerateW,
        CredFree, CredReadW, CredWriteW,
    };

    fn wide(s: &str) -> Vec<u16> {
        s.encode_utf16().chain([0]).collect()
    }

    /// Texto terminado em zero que o sistema devolveu.
    unsafe fn from_wide(p: *const u16) -> String {
        if p.is_null() {
            return String::new();
        }
        let mut n = 0;
        // SAFETY: o sistema devolve o texto terminado em zero.
        while unsafe { *p.add(n) } != 0 {
            n += 1;
        }
        // SAFETY: os `n` caracteres acima existem.
        String::from_utf16_lossy(unsafe { std::slice::from_raw_parts(p, n) })
    }

    unsafe fn blob(c: &CREDENTIALW) -> String {
        if c.CredentialBlob.is_null() {
            return String::new();
        }
        // SAFETY: o sistema diz o tamanho do que devolveu.
        let bytes =
            unsafe { std::slice::from_raw_parts(c.CredentialBlob, c.CredentialBlobSize as usize) };
        String::from_utf8_lossy(bytes).into_owned()
    }

    pub fn put(name: &str, secret: &str) -> io::Result<()> {
        if secret.len() > MAX_BYTES {
            return Err(io::Error::new(
                io::ErrorKind::InvalidInput,
                "segredo grande demais",
            ));
        }
        let mut target = wide(&format!("{PREFIX}{name}"));
        let mut user = wide("Kara-o-que?");
        let mut bytes = secret.as_bytes().to_vec();
        let c = CREDENTIALW {
            Type: CRED_TYPE_GENERIC,
            TargetName: target.as_mut_ptr(),
            CredentialBlobSize: bytes.len() as u32,
            CredentialBlob: bytes.as_mut_ptr(),
            Persist: CRED_PERSIST_LOCAL_MACHINE,
            UserName: user.as_mut_ptr(),
            ..Default::default()
        };
        // SAFETY: todos os ponteiros apontam para buffers vivos até o fim da chamada.
        if unsafe { CredWriteW(&c, 0) } == 0 {
            return Err(io::Error::last_os_error());
        }
        Ok(())
    }

    pub fn get(name: &str) -> io::Result<Option<String>> {
        let target = wide(&format!("{PREFIX}{name}"));
        let mut c: *mut CREDENTIALW = std::ptr::null_mut();
        // SAFETY: texto terminado em zero; o sistema aloca `c`, liberado abaixo.
        if unsafe { CredReadW(target.as_ptr(), CRED_TYPE_GENERIC, 0, &mut c) } == 0 {
            let e = io::Error::last_os_error();
            return if e.raw_os_error() == Some(1168) {
                Ok(None) // ERROR_NOT_FOUND
            } else {
                Err(e)
            };
        }
        // SAFETY: `c` veio do sistema e é liberado uma vez.
        let secret = unsafe { blob(&*c) };
        unsafe { CredFree(c.cast()) };
        Ok(Some(secret))
    }

    pub fn delete(name: &str) -> io::Result<()> {
        let target = wide(&format!("{PREFIX}{name}"));
        // SAFETY: texto terminado em zero.
        if unsafe { CredDeleteW(target.as_ptr(), CRED_TYPE_GENERIC, 0) } == 0 {
            let e = io::Error::last_os_error();
            if e.raw_os_error() != Some(1168) {
                return Err(e);
            }
        }
        Ok(())
    }

    pub fn list(start: &str) -> io::Result<Vec<(String, String)>> {
        let filter = wide(&format!("{PREFIX}{start}*"));
        let mut count = 0u32;
        let mut all: *mut *mut CREDENTIALW = std::ptr::null_mut();
        // SAFETY: o sistema aloca a lista, liberada abaixo.
        if unsafe { CredEnumerateW(filter.as_ptr(), 0, &mut count, &mut all) } == 0 {
            let e = io::Error::last_os_error();
            return if e.raw_os_error() == Some(1168) {
                Ok(Vec::new())
            } else {
                Err(e)
            };
        }
        let mut out = Vec::new();
        for i in 0..count as usize {
            // SAFETY: `count` itens válidos.
            let c = unsafe { &**all.add(i) };
            let name = unsafe { from_wide(c.TargetName) };
            if let Some(name) = name.strip_prefix(PREFIX) {
                out.push((name.to_owned(), unsafe { blob(c) }));
            }
        }
        // SAFETY: a lista veio do sistema e é liberada uma vez.
        unsafe { CredFree(all.cast()) };
        Ok(out)
    }
}

#[cfg(not(windows))]
mod imp {
    use std::io;

    fn none<T>() -> io::Result<T> {
        Err(io::Error::from(io::ErrorKind::Unsupported))
    }
    pub fn put(_: &str, _: &str) -> io::Result<()> {
        none()
    }
    pub fn get(_: &str) -> io::Result<Option<String>> {
        none()
    }
    pub fn delete(_: &str) -> io::Result<()> {
        none()
    }
    pub fn list(_: &str) -> io::Result<Vec<(String, String)>> {
        none()
    }
}

/// Guarda (ou troca) o segredo `name`.
pub fn put(name: &str, secret: &str) -> io::Result<()> {
    imp::put(name, secret)
}

/// O segredo `name`, se existir.
pub fn get(name: &str) -> io::Result<Option<String>> {
    imp::get(name)
}

/// Apaga o segredo `name` (não existir não é erro).
pub fn delete(name: &str) -> io::Result<()> {
    imp::delete(name)
}

/// Os segredos cujo nome começa por `start`: (nome sem o [`PREFIX`], segredo).
pub fn list(start: &str) -> io::Result<Vec<(String, String)>> {
    imp::list(start)
}

#[cfg(all(test, windows))]
mod tests {
    use super::*;

    #[test]
    fn a_secret_goes_in_and_out_of_the_vault() {
        let name = format!("teste-{}/x", std::process::id());
        put(&name, "segredo ação").unwrap();
        assert_eq!(get(&name).unwrap().as_deref(), Some("segredo ação"));
        put(&name, "outro").unwrap();
        let start = format!("teste-{}/", std::process::id());
        assert_eq!(list(&start).unwrap(), [(name.clone(), "outro".to_owned())]);
        delete(&name).unwrap();
        assert_eq!(get(&name).unwrap(), None);
        delete(&name).unwrap();
        assert!(list(&start).unwrap().is_empty());
    }
}
