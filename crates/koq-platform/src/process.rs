//! Programas externos: sem janela, sem atrapalhar a música, e que nunca sobram rodando.

use std::io;
use std::process::{Child, Command, ExitStatus};

/// Um programa e tudo o que ele abrir. Ao sair de uso, ou se o nosso programa cair, todos terminam.
pub struct Tool {
    child: Child,
    #[cfg(windows)]
    group: windows_job::Job,
}

impl Tool {
    pub fn spawn(command: &mut Command) -> io::Result<Self> {
        #[cfg(windows)]
        {
            use std::os::windows::process::CommandExt;
            // Sem janela preta, e com prioridade abaixo do normal.
            command.creation_flags(0x0800_0000 | 0x0000_4000);
            let group = windows_job::Job::new()?;
            let child = command.spawn()?;
            let tool = Self { child, group };
            tool.group.add(&tool.child)?;
            Ok(tool)
        }
        #[cfg(not(windows))]
        Ok(Self {
            child: command.spawn()?,
        })
    }

    pub fn child(&mut self) -> &mut Child {
        &mut self.child
    }

    /// `None` = ainda rodando.
    pub fn finished(&mut self) -> io::Result<Option<ExitStatus>> {
        self.child.try_wait()
    }
}

impl Drop for Tool {
    fn drop(&mut self) {
        #[cfg(windows)]
        self.group.end();
        let _ = self.child.kill();
        // Só depois disto os arquivos que ele usava ficam livres.
        let _ = self.child.wait();
    }
}

#[cfg(windows)]
mod windows_job {
    use std::io;
    use std::os::windows::io::{AsRawHandle, FromRawHandle, OwnedHandle};
    use std::process::Child;
    use windows::Win32::Foundation::HANDLE;
    use windows::Win32::System::JobObjects::{
        AssignProcessToJobObject, CreateJobObjectW, JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE,
        JOBOBJECT_EXTENDED_LIMIT_INFORMATION, JobObjectExtendedLimitInformation,
        SetInformationJobObject, TerminateJobObject,
    };

    pub struct Job(OwnedHandle);

    impl Job {
        pub fn new() -> io::Result<Self> {
            let mut limits = JOBOBJECT_EXTENDED_LIMIT_INFORMATION::default();
            limits.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
            // SAFETY: o grupo acabou de ser criado e só este objeto o fecha; `limits` vive até o fim.
            unsafe {
                let job = CreateJobObjectW(None, None)?;
                let owned = Self(OwnedHandle::from_raw_handle(job.0));
                SetInformationJobObject(
                    job,
                    JobObjectExtendedLimitInformation,
                    (&raw const limits).cast(),
                    size_of_val(&limits) as u32,
                )?;
                Ok(owned)
            }
        }

        fn handle(&self) -> HANDLE {
            HANDLE(self.0.as_raw_handle())
        }

        pub fn add(&self, child: &Child) -> io::Result<()> {
            // SAFETY: os dois identificadores estão abertos.
            unsafe { AssignProcessToJobObject(self.handle(), HANDLE(child.as_raw_handle()))? };
            Ok(())
        }

        pub fn end(&self) {
            // SAFETY: o identificador está aberto.
            let _ = unsafe { TerminateJobObject(self.handle(), 1) };
        }
    }
}
