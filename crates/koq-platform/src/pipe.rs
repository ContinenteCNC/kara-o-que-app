//! Canal local com outro programa, mensagem por mensagem (named pipe do Windows).

#[cfg(windows)]
pub use windows_pipe::Pipe;

#[cfg(windows)]
mod windows_pipe {
    use std::io;
    use std::os::windows::io::{AsRawHandle, FromRawHandle, OwnedHandle};
    use windows::Win32::Foundation::{
        ERROR_MORE_DATA, ERROR_PIPE_CONNECTED, ERROR_PIPE_LISTENING, HANDLE,
    };
    use windows::Win32::Storage::FileSystem::{
        FILE_FLAG_FIRST_PIPE_INSTANCE, PIPE_ACCESS_DUPLEX, ReadFile, WriteFile,
    };
    use windows::Win32::System::Pipes::{
        ConnectNamedPipe, CreateNamedPipeW, PIPE_NOWAIT, PIPE_READMODE_MESSAGE,
        PIPE_REJECT_REMOTE_CLIENTS, PIPE_TYPE_MESSAGE, PIPE_WAIT, PeekNamedPipe,
        SetNamedPipeHandleState,
    };
    use windows::core::HSTRING;

    const BUFFER: u32 = 65_536;

    /// O lado que espera a conexão. Nada aqui bloqueia esperando o outro lado falar.
    pub struct Pipe {
        handle: OwnedHandle,
        connected: bool,
    }

    impl Pipe {
        /// `name` começa com `\\.\pipe\`.
        pub fn new(name: &str) -> io::Result<Self> {
            // SAFETY: o nome vive durante a chamada, e só este objeto fecha o identificador.
            let handle = unsafe {
                let h = CreateNamedPipeW(
                    &HSTRING::from(name),
                    PIPE_ACCESS_DUPLEX | FILE_FLAG_FIRST_PIPE_INSTANCE,
                    PIPE_TYPE_MESSAGE
                        | PIPE_READMODE_MESSAGE
                        | PIPE_NOWAIT
                        | PIPE_REJECT_REMOTE_CLIENTS,
                    1,
                    BUFFER,
                    BUFFER,
                    0,
                    None,
                );
                if h.is_invalid() {
                    return Err(io::Error::last_os_error());
                }
                OwnedHandle::from_raw_handle(h.0)
            };
            Ok(Self {
                handle,
                connected: false,
            })
        }

        fn raw(&self) -> HANDLE {
            HANDLE(self.handle.as_raw_handle())
        }

        /// O outro programa já abriu o canal?
        pub fn connected(&mut self) -> io::Result<bool> {
            if self.connected {
                return Ok(true);
            }
            // SAFETY: o identificador está aberto.
            match unsafe { ConnectNamedPipe(self.raw(), None) } {
                Err(e) if e.code() == ERROR_PIPE_CONNECTED.to_hresult() => {}
                Err(e) if e.code() == ERROR_PIPE_LISTENING.to_hresult() => return Ok(false),
                Err(e) => return Err(e.into()),
                // Sem espera, sucesso só quer dizer que o canal ficou pronto para alguém.
                Ok(()) => return Ok(false),
            }
            let mode = PIPE_READMODE_MESSAGE | PIPE_WAIT;
            // SAFETY: idem; `mode` vive durante a chamada.
            unsafe { SetNamedPipeHandleState(self.raw(), Some(&mode), None, None)? };
            self.connected = true;
            Ok(true)
        }

        /// A próxima mensagem inteira. `None` = nada por enquanto; erro = o outro lado fechou.
        pub fn receive(&mut self) -> io::Result<Option<Vec<u8>>> {
            let mut waiting = 0;
            // SAFETY: identificador aberto, ponteiro válido.
            unsafe { PeekNamedPipe(self.raw(), None, 0, None, Some(&mut waiting), None)? };
            if waiting == 0 {
                return Ok(None);
            }
            let (mut message, mut part) = (Vec::new(), vec![0; BUFFER as usize]);
            loop {
                let mut n = 0;
                // SAFETY: `part` e `n` vivem durante a leitura, que não é assíncrona.
                let read = unsafe { ReadFile(self.raw(), Some(&mut part), Some(&mut n), None) };
                message.extend_from_slice(&part[..n as usize]);
                match read {
                    Ok(()) => return Ok(Some(message)),
                    Err(e) if e.code() == ERROR_MORE_DATA.to_hresult() => {}
                    Err(e) => return Err(e.into()),
                }
            }
        }

        pub fn send(&mut self, message: &[u8]) -> io::Result<()> {
            let mut n = 0;
            // SAFETY: `message` e `n` vivem durante a escrita, que não é assíncrona.
            unsafe { WriteFile(self.raw(), Some(message), Some(&mut n), None)? };
            Ok(())
        }
    }

    #[cfg(test)]
    mod tests {
        use super::*;
        use std::io::{Read, Write};

        #[test]
        fn messages_arrive_whole() {
            let name = format!(r"\\.\pipe\koq-test-{}", std::process::id());
            let mut pipe = Pipe::new(&name).unwrap();
            assert!(!pipe.connected().unwrap());
            let big = vec![7; 200_000];
            let sent = big.clone();
            let other = std::thread::spawn(move || {
                let mut f = std::fs::File::options()
                    .read(true)
                    .write(true)
                    .open(name)
                    .unwrap();
                f.write_all(b"oi").unwrap();
                f.write_all(&sent).unwrap();
                let mut answer = [0; 3];
                f.read_exact(&mut answer).unwrap();
                answer
            });
            let mut got = Vec::new();
            while got.len() < 2 {
                if pipe.connected().unwrap()
                    && let Some(m) = pipe.receive().unwrap()
                {
                    got.push(m);
                }
                std::thread::yield_now();
            }
            assert_eq!(got, [b"oi".to_vec(), big]);
            pipe.send(b"sim").unwrap();
            assert_eq!(&other.join().unwrap(), b"sim");
            // O outro lado fechou.
            assert!(pipe.receive().is_err());
        }
    }
}
