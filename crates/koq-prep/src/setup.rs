//! Baixa e abre o instalador do UVR 6, na versão certa para a placa de vídeo: o mesmo que o
//! Kara-o-que-Setup faz (`installer/kara-o-que.iss`), para quem ficou sem o UVR.
//!
//! O instalador só abre quando a interface pede ([`Setup::open`]): ninguém quer uma janela no meio da música.

use crate::release::Release;
use crate::{PrepError, fetch};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::sync::{Arc, Mutex, MutexGuard, PoisonError};
use std::time::{Duration, Instant};

/// Para usar um UVR mais novo: trocar aqui e no `kara-o-que.iss` (um teste compara os
/// dois).
#[cfg(test)]
const VERSION: &str = "6.0.2";
const RELEASES: &str =
    "https://github.com/Anjok07/ultimatevocalremovergui/releases/download/v6.0.2/";
/// Vezes seguidas que a conexão pode cair sem chegar nada antes de desistir.
const TRIES: u32 = 3;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Package {
    /// NVIDIA até a RTX 40, ou sem placa compatível (usa o processador).
    Standard,
    Rtx50,
    /// Radeon RX 7000 e RX 9000.
    Amd,
    /// Radeon RX 400 a RX 6000 e Intel Arc.
    DirectMl,
}

/// Nome no site e SHA-256.
type File = (&'static str, &'static str);

impl Package {
    /// A versão para as placas deste computador.
    pub fn suggest(cards: &[String]) -> Self {
        let cards = cards.join("; ").to_uppercase();
        let any = |list: &[&str]| list.iter().any(|w| cards.contains(w));
        if any(&["RTX 5050", "RTX 5060", "RTX 5070", "RTX 5080", "RTX 5090"]) {
            Self::Rtx50
        } else if any(&["NVIDIA"]) {
            Self::Standard
        } else if any(&["RX 76", "RX 77", "RX 78", "RX 79", "RX 90"]) {
            Self::Amd
        } else if any(&["RX 4", "RX 5", "RX 6", "INTEL(R) ARC"]) {
            Self::DirectMl
        } else {
            Self::Standard
        }
    }

    /// O primeiro é o que se abre; os outros ficam ao lado dele.
    fn files(self) -> &'static [File] {
        match self {
            Self::Standard => &[(
                "UVR_v6.0.2_setup.exe",
                "19de993f43bcc4a2440be0e65e5b334ce8a4a1de603c19b8c8244ee42d4990b0",
            )],
            Self::Rtx50 => &[
                (
                    "UVR_v6.0.2_RTX50_setup.exe",
                    "bfb928d6c6235072845b9a26fac4ff4991d6ef61560ddca97836696f77fa6f76",
                ),
                (
                    "UVR_v6.0.2_RTX50_setup-1.bin",
                    "6662eead9b1b9e7967ece424509d32713a293cc19062a4294f775c123df47bbf",
                ),
            ],
            Self::Amd => &[
                (
                    "UVR_v6.0.2_AMD_setup.exe",
                    "d996e7a3fa4b7e257529047930693b7b8b16f384712f5d8a49b149eb7fc94a60",
                ),
                (
                    "UVR_v6.0.2_AMD_setup-1.bin",
                    "61cd0aaa2a0b9dd38ddcd75480ed9c313618f0e7897c3927ac5876d2ad6f1169",
                ),
                (
                    "UVR_v6.0.2_AMD_setup-2.bin",
                    "594eef26ed761e17f241325d3855eaa6a352b04a3f879341b76146c0fb20c961",
                ),
            ],
            Self::DirectMl => &[(
                "UVR_v6.0.2_DirectML_setup.exe",
                "b4f052a7f18280333319eea62ba2c530669333ab4370e99a2653fbf8b066be1d",
            )],
        }
    }

    /// Tamanho do download, em MB.
    fn size_mb(self) -> u64 {
        match self {
            Self::Standard => 1740,
            Self::Rtx50 => 1885,
            Self::Amd => 3012,
            Self::DirectMl => 333,
        }
    }
}

#[derive(Clone, Debug, PartialEq)]
pub enum State {
    /// `done` de 0 a 1; `left` em segundos, quando dá para saber.
    Downloading {
        done: f64,
        left: Option<f64>,
    },
    /// Baixado e conferido, esperando [`Setup::open`].
    Ready,
    /// Abrindo o instalador do UVR: a janela ainda não apareceu (o antivírus lê o arquivo antes).
    Opening,
    /// A janela do instalador do UVR está aberta.
    Installing,
    Done,
    Failed(PrepError),
}

struct Job {
    base: String,
    files: Vec<(String, String)>,
    bytes: u64,
    /// Onde baixar, em ordem de preferência.
    folders: Vec<PathBuf>,
}

/// O download e a instalação, numa thread.
pub struct Setup {
    state: Arc<Mutex<State>>,
    cancel: Arc<AtomicBool>,
    open: Arc<AtomicBool>,
}

fn lock(state: &Mutex<State>) -> MutexGuard<'_, State> {
    state.lock().unwrap_or_else(PoisonError::into_inner)
}

impl Setup {
    /// `folders`: baixa na primeira em que couber. `installed` diz se o UVR já aparece no computador.
    pub fn start(
        package: Package,
        folders: Vec<PathBuf>,
        installed: impl Fn() -> bool + Send + 'static,
    ) -> Self {
        let files = package.files().iter();
        let job = Job {
            base: RELEASES.into(),
            files: files.map(|(n, s)| ((*n).into(), (*s).into())).collect(),
            bytes: package.size_mb() << 20,
            folders,
        };
        Self::with(job, koq_platform::run_installer, installed)
    }

    /// O instalador de uma versão nova do próprio Kara-o-que?. Nunca chega a [`State::Done`]: quando a janela dele aparece,
    /// é este programa que fecha.
    pub fn update(release: &Release, folder: PathBuf) -> Self {
        let job = Job {
            base: release.base.clone(),
            files: vec![(release.file.clone(), release.sha256.clone())],
            bytes: release.bytes,
            folders: vec![folder],
        };
        Self::with(job, koq_platform::run_installer, || false)
    }

    fn with(
        job: Job,
        run: impl Fn(&Path, &dyn Fn()) -> std::io::Result<()> + Send + 'static,
        installed: impl Fn() -> bool + Send + 'static,
    ) -> Self {
        let first = State::Downloading {
            done: 0.0,
            left: None,
        };
        let setup = Self {
            state: Arc::new(Mutex::new(first)),
            cancel: Arc::default(),
            open: Arc::default(),
        };
        let (state, cancel, open) = (
            setup.state.clone(),
            setup.cancel.clone(),
            setup.open.clone(),
        );
        std::thread::spawn(move || {
            let end = job.work(&state, &cancel, &open, run, installed);
            *lock(&state) = end.map_or_else(State::Failed, |()| State::Done);
        });
        setup
    }

    pub fn now(&self) -> State {
        lock(&self.state).clone()
    }

    pub fn running(&self) -> bool {
        !matches!(self.now(), State::Done | State::Failed(_))
    }

    /// Abre o instalador do UVR, se já estiver baixado.
    pub fn open(&self) {
        if self.now() == State::Ready {
            self.open.store(true, Relaxed);
        }
    }

    /// Para o download e apaga o que veio. Com a janela do UVR aberta, quem cancela é ela.
    pub fn cancel(&self) {
        self.cancel.store(true, Relaxed);
    }
}

impl Job {
    fn work(
        &self,
        state: &Mutex<State>,
        cancel: &AtomicBool,
        open: &AtomicBool,
        run: impl Fn(&Path, &dyn Fn()) -> std::io::Result<()>,
        installed: impl Fn() -> bool,
    ) -> Result<(), PrepError> {
        let folder = self.folder()?;
        let end = self.download(&folder, state, cancel).and_then(|()| {
            *lock(state) = State::Ready;
            while !open.load(Relaxed) {
                if cancel.load(Relaxed) {
                    return Err(PrepError::Cancelled);
                }
                std::thread::sleep(Duration::from_millis(100));
            }
            *lock(state) = State::Opening;
            let shown = || *lock(state) = State::Installing;
            run(&folder.join(&self.files[0].0), &shown)?;
            if installed() {
                Ok(())
            } else {
                Err(PrepError::Unfinished)
            }
        });
        // Se falhou, o que veio fica: tentar de novo continua dali.
        if matches!(end, Ok(()) | Err(PrepError::Cancelled)) {
            let _ = std::fs::remove_dir_all(&folder);
        }
        end
    }

    /// A primeira pasta em que o download cabe, contando o que já veio.
    fn folder(&self) -> Result<PathBuf, PrepError> {
        let mut full = None;
        for folder in &self.folders {
            if std::fs::create_dir_all(folder).is_err() {
                continue;
            }
            let need = self.bytes.saturating_sub(self.have(folder)) + (200 << 20);
            if koq_platform::free_space(folder).is_none_or(|free| free >= need) {
                return Ok(folder.clone());
            }
            if self.have(folder) == 0 {
                let _ = std::fs::remove_dir(folder);
            }
            full.get_or_insert_with(|| folder.to_string_lossy().into_owned());
        }
        Err(full.map_or_else(
            || PrepError::Storage("sem pasta para baixar".into()),
            PrepError::DiskFull,
        ))
    }

    fn have(&self, folder: &Path) -> u64 {
        let size = |name: &String| std::fs::metadata(folder.join(name)).map_or(0, |m| m.len());
        self.files.iter().map(|(name, _)| size(name)).sum()
    }

    fn download(
        &self,
        folder: &Path,
        state: &Mutex<State>,
        cancel: &AtomicBool,
    ) -> Result<(), PrepError> {
        // Só o que chegar agora conta para o tempo que falta.
        let clock = std::cell::Cell::new(None::<(Instant, u64)>);
        let mut before = 0;
        for (name, sha) in &self.files {
            let to = folder.join(name);
            let progress = |have: u64, _| {
                let all = before + have;
                let (start, first) = clock.get().unwrap_or((Instant::now(), all));
                clock.set(Some((start, first)));
                let (spent, came) = (start.elapsed().as_secs_f64(), (all - first) as f64);
                let missing = self.bytes.saturating_sub(all) as f64;
                *lock(state) = State::Downloading {
                    done: (all as f64 / self.bytes as f64).min(1.0),
                    left: (spent > 3.0 && came > 0.0).then_some(missing * spent / came),
                };
            };
            let size = || std::fs::metadata(&to).map_or(0, |m| m.len());
            let mut tries = 0;
            loop {
                let had = size();
                let url = format!("{}{name}", self.base);
                match fetch::file_bytes(&url, &to, sha, &progress, cancel) {
                    Ok(()) => break,
                    Err(PrepError::Network(e)) => {
                        tries = if size() > had { 1 } else { tries + 1 };
                        if tries >= TRIES {
                            return Err(PrepError::Network(e));
                        }
                        for _ in 0..20 {
                            if cancel.load(Relaxed) {
                                return Err(PrepError::Cancelled);
                            }
                            std::thread::sleep(Duration::from_millis(100));
                        }
                    }
                    Err(e) => return Err(e),
                }
            }
            before += size();
        }
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::fetch::tests::site;
    use crate::testing::Folder;
    use sha2::{Digest, Sha256};

    fn suggest(cards: &[&str]) -> Package {
        let cards: Vec<String> = cards.iter().map(|c| (*c).into()).collect();
        Package::suggest(&cards)
    }

    #[test]
    fn picks_the_version_for_the_card() {
        for (card, want) in [
            ("NVIDIA GeForce RTX 2060", Package::Standard),
            ("NVIDIA GeForce RTX 5070 Ti", Package::Rtx50),
            ("NVIDIA GeForce GTX 1050", Package::Standard),
            ("AMD Radeon RX 7900 XTX", Package::Amd),
            ("AMD Radeon RX 9070", Package::Amd),
            ("AMD Radeon RX 6600", Package::DirectMl),
            ("Radeon RX 580 Series", Package::DirectMl),
            ("Intel(R) Arc(TM) A770 Graphics", Package::DirectMl),
            ("Intel(R) UHD Graphics 630", Package::Standard),
        ] {
            assert_eq!(suggest(&[card]), want, "{card}");
        }
        assert_eq!(suggest(&[]), Package::Standard);
        // Notebook com duas placas.
        let both = [
            "Intel(R) UHD Graphics",
            "NVIDIA GeForce RTX 5060 Laptop GPU",
        ];
        assert_eq!(suggest(&both), Package::Rtx50);
    }

    /// O instalador e o programa baixam os mesmos arquivos.
    #[test]
    fn matches_the_installer() {
        let iss = include_str!("../../../installer/kara-o-que.iss");
        assert!(iss.contains(&format!("#define UvrVer \"{VERSION}\"")));
        assert!(RELEASES.ends_with(&format!("/v{VERSION}/")));
        let all = [
            Package::Standard,
            Package::Rtx50,
            Package::Amd,
            Package::DirectMl,
        ];
        for package in all {
            assert!(iss.contains(&format!("SizeMB := {};", package.size_mb())));
            for (name, sha) in package.files() {
                assert!(iss.contains(&name.replace(VERSION, "{#UvrVer}")), "{name}");
                assert!(iss.contains(sha), "{name}");
            }
        }
    }

    fn job(d: &Folder) -> (Job, PathBuf) {
        let data = vec![7_u8; 700_000];
        let sha = Sha256::digest(&data);
        let sha: String = sha.iter().map(|b| format!("{b:02x}")).collect();
        let (url, _) = site(data);
        let folder = d.0.join("uvr");
        let job = Job {
            base: url,
            files: vec![("a.exe".into(), sha.clone()), ("a-1.bin".into(), sha)],
            bytes: 1_400_000,
            folders: vec![folder.clone()],
        };
        (job, folder)
    }

    fn wait(setup: &Setup, until: impl Fn(&State) -> bool) -> State {
        let start = Instant::now();
        loop {
            let now = setup.now();
            if until(&now) {
                return now;
            }
            assert!(start.elapsed().as_secs() < 20, "{now:?}");
            std::thread::sleep(Duration::from_millis(10));
        }
    }

    #[test]
    fn opens_only_when_asked_with_every_file_there() {
        let d = Folder::new("setup-ok");
        let (job, folder) = job(&d);
        let opened = Arc::new(AtomicBool::new(false));
        let (seen, found) = (opened.clone(), opened.clone());
        let run = move |exe: &Path, shown: &dyn Fn()| {
            assert!(exe.ends_with("a.exe") && exe.with_file_name("a-1.bin").is_file());
            seen.store(true, Relaxed);
            shown();
            std::thread::sleep(Duration::from_millis(300));
            Ok(())
        };
        let setup = Setup::with(job, run, move || found.load(Relaxed));
        wait(&setup, |s| *s == State::Ready);
        std::thread::sleep(Duration::from_millis(200));
        assert!(!opened.load(Relaxed) && setup.running());
        setup.open();
        wait(&setup, |s| *s == State::Installing);
        wait(&setup, |s| *s == State::Done);
        assert!(!folder.exists());
    }

    #[test]
    fn keeps_the_files_when_the_window_is_closed_early() {
        let d = Folder::new("setup-closed");
        let (job, folder) = job(&d);
        let setup = Setup::with(job, |_, _| Ok(()), || false);
        wait(&setup, |s| *s == State::Ready);
        setup.open();
        let end = wait(&setup, |_| !setup.running());
        assert_eq!(end, State::Failed(PrepError::Unfinished));
        assert!(folder.join("a.exe").is_file());
    }

    #[test]
    fn cancelling_removes_the_files() {
        let d = Folder::new("setup-cancel");
        let (job, folder) = job(&d);
        let setup = Setup::with(job, |_, _| panic!("não era para abrir"), || false);
        wait(&setup, |s| *s == State::Ready);
        setup.cancel();
        let end = wait(&setup, |_| !setup.running());
        assert_eq!(end, State::Failed(PrepError::Cancelled));
        assert!(!folder.exists());
    }
}
