//! Prepara uma lista de músicas. A interface só lê o estado.
//!
//! Em duas etapas que andam juntas, como uma linha de montagem (pedido do Bruno, 2026-12-21): até `downloads`
//! threads baixam o áudio do YouTube (Configurações, 5 por padrão), enquanto outra separa a voz das músicas que já
//! baixaram, SEMPRE uma por vez (é o que pesa; fixo no código, decisão do Bruno). Quando a separação termina, pega a
//! próxima já baixada, ou espera o download. Até `downloads` áudios baixados esperam a separação.
//!
//! A lista cresce enquanto anda ([`Batch::add`]): uma música que chega do USDB entra nos downloads na hora, sem
//! esperar a separação em andamento (teste do Bruno, 2026-12-21). A lista fecha quando não há mais nada a fazer.

use crate::inbox::{Item, edit_txt};
use crate::tools::{self, Cookies};
use crate::uvr::{Model, Uvr};
use crate::{PrepError, Progress, Report, Step};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::sync::{Arc, Condvar, Mutex, MutexGuard, PoisonError};

/// Pastas de trabalho, dentro da entrada: no mesmo disco, mover é instantâneo.
const WORK: &str = ".kara-o-que-";

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum State {
    Waiting,
    /// Baixando o áudio ou separando a voz (ver `Entry::report`).
    Working,
    /// Áudio baixado, esperando a vez da separação.
    Downloaded,
    Done,
    Failed(PrepError),
}

#[derive(Clone, Debug)]
pub struct Entry {
    pub item: Item,
    pub state: State,
    /// A etapa desta música agora (só enquanto `Working`).
    pub report: Option<Report>,
}

#[derive(Clone, Debug)]
pub struct Snapshot {
    pub entries: Vec<Entry>,
    /// O que está acontecendo agora.
    pub report: Report,
    pub running: bool,
    /// Parou antes das músicas: uma ferramenta ou o modelo não veio.
    pub failure: Option<PrepError>,
}

struct Shared {
    now: Mutex<Snapshot>,
    cancel: AtomicBool,
    /// Quem pega a próxima música. Ordem dos cadeados: `plan` antes de `now`.
    plan: Mutex<Plan>,
    changed: Condvar,
}

#[derive(Default)]
struct Plan {
    /// A próxima música a baixar (índice em `entries`).
    next: usize,
    /// Músicas pegas e ainda não terminadas (baixando, baixadas ou separando).
    busy: usize,
    /// Não aceita mais músicas: acabou tudo, foi cancelada ou não começou.
    closed: bool,
}

impl Shared {
    fn now(&self) -> MutexGuard<'_, Snapshot> {
        self.now.lock().unwrap_or_else(PoisonError::into_inner)
    }

    fn plan(&self) -> MutexGuard<'_, Plan> {
        self.plan.lock().unwrap_or_else(PoisonError::into_inner)
    }

    fn close(&self) {
        self.plan().closed = true;
        self.changed.notify_all();
    }

    /// Uma música terminou (bem ou mal): sem outra pela frente, a lista fecha.
    fn finished_one(&self) {
        let mut plan = self.plan();
        plan.busy -= 1;
        if plan.busy == 0 && plan.next >= self.now().entries.len() {
            plan.closed = true;
        }
        drop(plan);
        self.changed.notify_all();
    }

    /// A próxima música para baixar; espera se ainda pode chegar outra. `None`: acabou.
    fn take(&self) -> Option<(usize, Item)> {
        let mut plan = self.plan();
        loop {
            if self.cancel.load(Relaxed) || plan.closed {
                return None;
            }
            let now = self.now();
            if let Some(entry) = now.entries.get(plan.next) {
                let taken = (plan.next, entry.item.clone());
                drop(now);
                plan.next += 1;
                plan.busy += 1;
                return Some(taken);
            }
            drop(now);
            plan = self
                .changed
                .wait(plan)
                .unwrap_or_else(PoisonError::into_inner);
        }
    }
}

pub struct Batch(Arc<Shared>);

/// O que baixa e o que separa, para os testes trocarem.
trait Tools: Sync {
    fn ready(&self, progress: Progress, cancel: &AtomicBool) -> Result<(), PrepError>;
    fn download(
        &self,
        video: &str,
        to: &Path,
        progress: Progress,
        cancel: &AtomicBool,
    ) -> Result<PathBuf, PrepError>;
    fn separate(
        &self,
        mix: &Path,
        to: &Path,
        progress: Progress,
        cancel: &AtomicBool,
    ) -> Result<(PathBuf, PathBuf), PrepError>;
}

struct Real {
    uvr: Uvr,
    model: Model,
    cookies: Cookies,
}

impl Tools for Real {
    fn ready(&self, progress: Progress, cancel: &AtomicBool) -> Result<(), PrepError> {
        tools::install(&self.uvr.data, progress, cancel)?;
        if self.uvr.model_missing(&self.model) {
            self.uvr.install_model(progress, cancel)?;
        }
        Ok(())
    }

    fn download(
        &self,
        video: &str,
        to: &Path,
        progress: Progress,
        cancel: &AtomicBool,
    ) -> Result<PathBuf, PrepError> {
        let Uvr { dir, data } = &self.uvr;
        tools::download(data, dir, video, &self.cookies, to, progress, cancel)
    }

    fn separate(
        &self,
        mix: &Path,
        to: &Path,
        progress: Progress,
        cancel: &AtomicBool,
    ) -> Result<(PathBuf, PathBuf), PrepError> {
        let out = to.join("uvr");
        self.uvr.separate(mix, &out, &self.model, progress, cancel)
    }
}

impl Batch {
    /// Prepara `items`, que já devem ter vídeo; antes, baixa as ferramentas e o modelo se faltarem.
    pub fn start(
        uvr: Uvr,
        model: Model,
        cookies: Cookies,
        inbox: PathBuf,
        items: Vec<Item>,
        downloads: usize,
    ) -> Self {
        let real = Real {
            uvr,
            model,
            cookies,
        };
        Self::with(real, inbox, items, downloads).0
    }

    fn with(
        tools: impl Tools + Send + 'static,
        inbox: PathBuf,
        items: Vec<Item>,
        downloads: usize,
    ) -> (Self, std::thread::JoinHandle<()>) {
        let entries = items.into_iter().map(|item| Entry {
            item,
            state: State::Waiting,
            report: None,
        });
        let shared = Arc::new(Shared {
            now: Mutex::new(Snapshot {
                entries: entries.collect(),
                report: Report::new(Step::Starting, None),
                running: true,
                failure: None,
            }),
            cancel: AtomicBool::new(false),
            plan: Mutex::new(Plan::default()),
            changed: Condvar::new(),
        });
        let mine = shared.clone();
        let thread = std::thread::spawn(move || {
            // Mesmo se algo der errado aqui dentro, a interface precisa saber que acabou.
            let _end = End(&mine);
            work(&tools, &inbox, &mine, downloads.max(1));
        });
        (Self(shared), thread)
    }

    pub fn now(&self) -> Snapshot {
        self.0.now().clone()
    }

    pub fn running(&self) -> bool {
        self.0.now().running
    }

    /// A música em andamento volta a esperar, com o `.txt` intacto.
    pub fn cancel(&self) {
        self.0.cancel.store(true, Relaxed);
        self.0.close();
    }

    /// Põe estas músicas no fim da lista em andamento (as que já estão nela ficam de fora). `false`: a lista já
    /// fechou, e quem chama começa outra.
    pub fn add(&self, items: Vec<Item>) -> bool {
        let plan = self.0.plan();
        if plan.closed {
            return false;
        }
        let mut now = self.0.now();
        for item in items {
            if now.entries.iter().all(|e| e.item.txt != item.txt) {
                now.entries.push(Entry {
                    item,
                    state: State::Waiting,
                    report: None,
                });
            }
        }
        drop((now, plan));
        self.0.changed.notify_all();
        true
    }
}

struct End<'a>(&'a Shared);

impl Drop for End<'_> {
    fn drop(&mut self) {
        let plan = self.0.plan();
        self.0.now().running = false;
        drop(plan);
        self.0.close();
    }
}

/// Um áudio baixado, pronto para separar.
struct Fetched {
    index: usize,
    item: Item,
    work: Work,
    mix: PathBuf,
}

fn work(tools: &impl Tools, inbox: &Path, shared: &Shared, downloads: usize) {
    clean_leftovers(inbox);
    let progress = |r: Report| shared.now().report = r;
    if let Err(e) = tools.ready(&progress, &shared.cancel) {
        if e != PrepError::Cancelled {
            shared.now().failure = Some(e);
        }
        return;
    }
    if shared.now().entries.is_empty() {
        return;
    }
    let (send, receive) = std::sync::mpsc::sync_channel::<Fetched>(downloads);
    std::thread::scope(|scope| {
        for _ in 0..downloads {
            let send = send.clone();
            scope.spawn(move || download_all(tools, inbox, shared, send));
        }
        drop(send);
        // Separa na ordem em que baixou; o canal fecha quando os downloads acabam.
        for fetched in receive {
            let index = fetched.index;
            let state = if shared.cancel.load(Relaxed) {
                State::Waiting
            } else {
                set(
                    shared,
                    index,
                    State::Working,
                    Some(Report::new(Step::LoadingModel, None)),
                );
                let row = |r: Report| row_report(shared, index, r);
                match finish(tools, inbox, fetched, &row, &shared.cancel) {
                    Ok(()) => State::Done,
                    Err(PrepError::Cancelled) => State::Waiting,
                    // Uma falha não para as outras.
                    Err(e) => State::Failed(e),
                }
            };
            set(shared, index, state, None);
            shared.finished_one();
        }
    });
}

/// O estado de uma música (e a etapa dela, que também vira a etapa geral).
fn set(shared: &Shared, index: usize, state: State, report: Option<Report>) {
    let mut now = shared.now();
    if let Some(r) = report {
        now.report = r;
    }
    now.entries[index].state = state;
    now.entries[index].report = report;
}

fn row_report(shared: &Shared, index: usize, r: Report) {
    let mut now = shared.now();
    now.entries[index].report = Some(r);
    now.report = r;
}

/// Um dos baixadores: pega a próxima música da lista, baixa e entrega à separação; para quando a separação já tem
/// `downloads` áudios esperando, até ela pegar o próximo.
fn download_all(
    tools: &impl Tools,
    inbox: &Path,
    shared: &Shared,
    send: std::sync::mpsc::SyncSender<Fetched>,
) {
    while let Some((index, item)) = shared.take() {
        set(
            shared,
            index,
            State::Working,
            Some(Report::new(Step::Starting, None)),
        );
        let row = |r: Report| row_report(shared, index, r);
        match fetch(tools, &item, inbox, &row, &shared.cancel) {
            Ok((work, mix)) => {
                // Antes de entregar: depois, a separação já pode ter mudado o estado.
                set(shared, index, State::Downloaded, None);
                let fetched = Fetched {
                    index,
                    item,
                    work,
                    mix,
                };
                if send.send(fetched).is_err() {
                    set(shared, index, State::Waiting, None);
                    shared.finished_one();
                    return;
                }
            }
            Err(e) => {
                let state = match e {
                    PrepError::Cancelled => State::Waiting,
                    e => State::Failed(e),
                };
                set(shared, index, state, None);
                shared.finished_one();
            }
        }
    }
}

/// Primeira etapa: o áudio do YouTube numa pasta de trabalho.
fn fetch(
    tools: &impl Tools,
    item: &Item,
    inbox: &Path,
    progress: Progress,
    cancel: &AtomicBool,
) -> Result<(Work, PathBuf), PrepError> {
    let target = inbox.with_file_name(&item.name);
    if target.exists() {
        return Err(PrepError::FolderExists);
    }
    let video = item.video.as_deref().unwrap_or_default();
    let work = Work::new(inbox)?;
    let mix = tools.download(video, &work.0, progress, cancel)?;
    Ok((work, mix))
}

/// Segunda etapa: separa, monta a pasta da música e tira o `.txt` da entrada.
fn finish(
    tools: &impl Tools,
    inbox: &Path,
    fetched: Fetched,
    progress: Progress,
    cancel: &AtomicBool,
) -> Result<(), PrepError> {
    let Fetched {
        item, work, mix, ..
    } = fetched;
    let item = &item;
    let target = inbox.with_file_name(&item.name);
    if target.exists() {
        return Err(PrepError::FolderExists);
    }
    let (vocals, instrumental) = tools.separate(&mix, &work.0, progress, cancel)?;
    let ready = work.0.join("pronta");
    std::fs::create_dir(&ready)?;
    let names = ["", " (Vocals)", " (Instrumental)"].map(|s| format!("{}{s}.mp3", item.name));
    for (from, name) in [mix, vocals, instrumental].iter().zip(&names) {
        std::fs::rename(from, ready.join(name))?;
    }
    let raw = std::fs::read(&item.txt)?;
    let text = edit_txt(&raw, &names[0], &names[1], &names[2]);
    std::fs::write(ready.join(format!("{}.txt", item.name)), text)?;
    if cancel.load(Relaxed) {
        return Err(PrepError::Cancelled);
    }
    // A pasta aparece pronta, de uma vez; só então o .txt sai da entrada.
    std::fs::rename(ready, target)?;
    Ok(std::fs::remove_file(&item.txt)?)
}

/// Pasta de trabalho de uma música, apagada no fim.
struct Work(PathBuf);

impl Work {
    fn new(inbox: &Path) -> Result<Self, PrepError> {
        // Vários downloads criam pastas ao mesmo tempo: quem perde a corrida pelo nome tenta o seguinte.
        for n in 0.. {
            let dir = match n {
                0 => inbox.join(format!("{WORK}{}", std::process::id())),
                n => inbox.join(format!("{WORK}{}-{n}", std::process::id())),
            };
            match std::fs::create_dir(&dir) {
                Ok(()) => return Ok(Self(dir)),
                Err(e) if e.kind() == std::io::ErrorKind::AlreadyExists => continue,
                Err(e) => return Err(e.into()),
            }
        }
        unreachable!("sempre há um nome livre")
    }
}

impl Drop for Work {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

/// Apaga o que sobrou de uma vez em que o programa caiu: só as nossas pastas, pelo nome.
fn clean_leftovers(inbox: &Path) {
    for e in std::fs::read_dir(inbox).into_iter().flatten().flatten() {
        if e.file_name().to_string_lossy().starts_with(WORK) {
            let _ = std::fs::remove_dir_all(e.path());
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::inbox::{self, tests::song};
    use crate::testing::Folder;
    use koq_store::songs::{self, Audio};
    use std::sync::mpsc::{Receiver, channel};

    /// Baixa e separa de mentira. O vídeo `B...` falha; com `hold`, espera para separar.
    #[derive(Default)]
    struct Fake {
        broken: bool,
        hold: Option<Mutex<Receiver<()>>>,
    }

    impl Tools for Fake {
        fn ready(&self, _: Progress, _: &AtomicBool) -> Result<(), PrepError> {
            if self.broken {
                return Err(PrepError::Network("sem rede".into()));
            }
            Ok(())
        }

        fn download(
            &self,
            video: &str,
            to: &Path,
            _: Progress,
            _: &AtomicBool,
        ) -> Result<PathBuf, PrepError> {
            if video.starts_with('B') {
                return Err(PrepError::Download("fora do ar".into()));
            }
            std::fs::write(to.join("mix.mp3"), "m")?;
            Ok(to.join("mix.mp3"))
        }

        fn separate(
            &self,
            _: &Path,
            to: &Path,
            progress: Progress,
            _: &AtomicBool,
        ) -> Result<(PathBuf, PathBuf), PrepError> {
            progress(Report::new(Step::Separating, Some(0.5)));
            if let Some(hold) = &self.hold {
                hold.lock().unwrap().recv().unwrap();
            }
            let (v, i) = (to.join("v.mp3"), to.join("i.mp3"));
            std::fs::write(&v, "v")?;
            std::fs::write(&i, "i")?;
            Ok((v, i))
        }
    }

    fn inbox_with(d: &Folder, songs: &[(&str, &str)]) -> PathBuf {
        let inbox = d.0.join("Para baixar");
        std::fs::create_dir(&inbox).unwrap();
        for (name, video) in songs {
            std::fs::write(inbox.join(format!("{name}.txt")), song(video)).unwrap();
        }
        inbox
    }

    fn names(dir: &Path) -> Vec<String> {
        let all = std::fs::read_dir(dir).unwrap().flatten();
        let mut all: Vec<_> = all
            .map(|e| e.file_name().to_string_lossy().into_owned())
            .collect();
        all.sort();
        all
    }

    #[test]
    fn good_songs_move_and_failures_stay() {
        let d = Folder::new("batch");
        let inbox = inbox_with(&d, &[("Boa v. 2", "AAAAAAAAAAA"), ("Falha", "BBBBBBBBBBB")]);
        std::fs::create_dir(inbox.join(format!("{WORK}velha"))).unwrap();
        let items = inbox::pending(&inbox);
        let (batch, thread) = Batch::with(Fake::default(), inbox.clone(), items, 5);
        thread.join().unwrap();
        let end = batch.now();
        assert!(!end.running && end.failure.is_none());
        assert_eq!(end.entries[0].state, State::Done);
        let failed = PrepError::Download("fora do ar".into());
        assert_eq!(end.entries[1].state, State::Failed(failed));
        assert_eq!(names(&inbox), ["Falha.txt"]);
        let ready = names(&d.0.join("Boa v. 2"));
        let want = [
            "Boa v. 2 (Instrumental).mp3",
            "Boa v. 2 (Vocals).mp3",
            "Boa v. 2.mp3",
            "Boa v. 2.txt",
        ];
        assert_eq!(ready, want);
        let found = songs::scan(std::slice::from_ref(&d.0));
        assert_eq!((found.len(), found[0].audio), (1, Audio::Split));
    }

    #[test]
    fn cancelling_leaves_everything_as_it_was() {
        let d = Folder::new("batch-cancel");
        let inbox = inbox_with(&d, &[("Boa", "AAAAAAAAAAA"), ("Outra", "CCCCCCCCCCC")]);
        let (go, hold) = channel();
        let fake = Fake {
            hold: Some(Mutex::new(hold)),
            ..Fake::default()
        };
        let items = inbox::pending(&inbox);
        let (batch, thread) = Batch::with(fake, inbox.clone(), items, 1);
        while batch.now().entries[0].report.map(|r| r.step) != Some(Step::Separating) {
            std::thread::yield_now();
        }
        assert!(batch.running() && batch.now().entries[0].state == State::Working);
        batch.cancel();
        go.send(()).unwrap();
        thread.join().unwrap();
        let end = batch.now();
        assert!(!end.running && end.entries.iter().all(|e| e.state == State::Waiting));
        assert_eq!(names(&d.0), ["Para baixar"]);
        assert_eq!(names(&inbox), ["Boa.txt", "Outra.txt"]);
        assert_eq!(
            std::fs::read(inbox.join("Boa.txt")).unwrap(),
            song("AAAAAAAAAAA").as_bytes()
        );
    }

    #[test]
    fn the_next_song_downloads_while_one_is_separated() {
        let d = Folder::new("batch-pipeline");
        let inbox = inbox_with(&d, &[("Boa", "AAAAAAAAAAA"), ("Outra", "CCCCCCCCCCC")]);
        let (go, hold) = channel();
        let fake = Fake {
            hold: Some(Mutex::new(hold)),
            ..Fake::default()
        };
        let items = inbox::pending(&inbox);
        let (batch, thread) = Batch::with(fake, inbox.clone(), items, 1);
        // A primeira separa (presa) e a segunda já baixou, esperando a vez.
        // São duas threads: qualquer uma das duas coisas pode acontecer antes.
        let separating =
            |b: &Batch| b.now().entries[0].report.map(|r| r.step) == Some(Step::Separating);
        while batch.now().entries[1].state != State::Downloaded || !separating(&batch) {
            std::thread::yield_now();
        }
        let now = batch.now();
        assert_eq!(now.entries[0].state, State::Working);
        assert_eq!(
            now.entries[0].report.map(|r| r.step),
            Some(Step::Separating)
        );
        go.send(()).unwrap();
        go.send(()).unwrap();
        thread.join().unwrap();
        let end = batch.now();
        assert!(end.entries.iter().all(|e| e.state == State::Done));
        assert_eq!(names(&inbox), Vec::<String>::new());
    }

    #[test]
    fn a_song_added_later_downloads_without_waiting_the_separation() {
        let d = Folder::new("batch-add");
        let inbox = inbox_with(&d, &[("Boa", "AAAAAAAAAAA")]);
        let (go, hold) = channel();
        let fake = Fake {
            hold: Some(Mutex::new(hold)),
            ..Fake::default()
        };
        let items = inbox::pending(&inbox);
        let (batch, thread) = Batch::with(fake, inbox.clone(), items, 5);
        while batch.now().entries[0].report.map(|r| r.step) != Some(Step::Separating) {
            std::thread::yield_now();
        }
        // Chega outra do USDB com a primeira separando: baixa já, e espera a vez de separar.
        std::fs::write(inbox.join("Nova.txt"), song("CCCCCCCCCCC")).unwrap();
        let nova: Vec<_> = inbox::pending(&inbox)
            .into_iter()
            .filter(|i| i.txt.ends_with("Nova.txt"))
            .collect();
        assert!(batch.add(nova));
        while batch.now().entries[1].state != State::Downloaded {
            std::thread::yield_now();
        }
        assert_eq!(batch.now().entries[0].state, State::Working);
        go.send(()).unwrap();
        go.send(()).unwrap();
        thread.join().unwrap();
        let end = batch.now();
        assert_eq!(end.entries.len(), 2);
        assert!(end.entries.iter().all(|e| e.state == State::Done));
        // Terminou: a próxima música começa outra lista.
        assert!(!batch.add(inbox::pending(&inbox)));
    }

    #[test]
    fn without_the_tools_nothing_starts() {
        let d = Folder::new("batch-tools");
        let inbox = inbox_with(&d, &[("Boa", "AAAAAAAAAAA")]);
        let fake = Fake {
            broken: true,
            hold: None,
        };
        let items = inbox::pending(&inbox);
        let (batch, thread) = Batch::with(fake, inbox, items, 5);
        thread.join().unwrap();
        let end = batch.now();
        assert_eq!(end.failure, Some(PrepError::Network("sem rede".into())));
        assert!(!end.running && end.entries[0].state == State::Waiting);
    }
}
