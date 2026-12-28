//! A fila de músicas novas, do programa inteiro (não de uma tela). Entram nela:
//! - as escolhidas no USDB: baixa o `.txt` (um por vez; o cliente espera no mínimo 1 s entre pedidos ao site);
//! - com "Preparar músicas novas automaticamente" ligado (padrão), os `.txt` que a pessoa põe na pasta de entrada
//!   enquanto o programa está aberto (`usdb_queue_scan`; espera o arquivo ficar 2 s sem mudar, para não pegar uma
//!   cópia pela metade). Ao abrir, com mais de [`ASK_ABOVE`] esperando, a tela pergunta antes.
//!
//! Com a opção ligada, tudo segue para o preparo (áudio do YouTube e separação da voz), uma lista por vez. Música
//! que falhou não entra de novo sozinha (fica em `failed`, gravado), só pelo botão Preparar ou escolhendo de novo.
//!
//! A fila continua quando a pessoa sai da tela e é gravada em `<dados>/usdb-fila.json` (id, nome e arquivo; e os
//! arquivos que falharam): ao abrir o programa de novo, recomeça de onde parou.
//!
//! Nada de insistir: site fora do ar, sem login ou com página diferente param a fila (`blocked`) até a pessoa
//! mandar continuar. Uma música que falha (vídeo com restrição de idade, sem link do YouTube) não trava as outras.

use super::prepare::{self, InboxIssue, PrepState};
use super::usdb::{self, Here, UsdbSong};
use super::{AppError, Problem};
use crate::data::{data, lock};
use std::sync::Mutex;
use std::time::Duration;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum UsdbItemState {
    /// Esperando para baixar o `.txt`.
    Waiting,
    Downloading,
    /// Baixada, sem preparo automático: espera o botão Preparar.
    Downloaded,
    /// Baixada, na fila do preparo.
    WaitingPrep,
    Preparing,
    /// Pronta para cantar, na biblioteca.
    Ready,
    Failed,
}

#[derive(Clone, Debug)]
pub struct UsdbItem {
    /// Número da música no USDB; 0 = posta à mão na pasta de entrada.
    pub id: u32,
    pub artist: String,
    pub title: String,
    /// O `.txt` na pasta de entrada, depois de baixado.
    pub file: Option<String>,
    pub state: UsdbItemState,
    pub error: Option<AppError>,
    /// Por que não dá para preparar (sem link do YouTube...).
    pub issue: Option<InboxIssue>,
    /// Baixando: os segundos que faltam da contagem do site.
    pub wait: Option<u32>,
}

pub struct UsdbQueue {
    pub items: Vec<UsdbItem>,
    /// A pessoa parou a fila.
    pub paused: bool,
    /// A fila parou sozinha (site fora do ar, sem login, programa de separação ausente...).
    pub blocked: Option<AppError>,
}

struct Queue {
    english: bool,
    items: Vec<UsdbItem>,
    /// Por `.txt`: a lista de preparo em que ele entrou na fila; resultados de listas até esta não valem.
    generations: Vec<(String, u32)>,
    /// `.txt` que falharam e saíram da lista: não entram de novo sozinhos.
    failed: Vec<String>,
    /// Pedidas para ouvir uma sessão: preparam mesmo com o preparo automático desligado. Só nesta abertura.
    forced: Vec<u32>,
    /// `.txt` que a pessoa preferiu não preparar agora (a pergunta ao abrir): só nesta abertura.
    skip: Vec<String>,
    paused: bool,
    blocked: Option<AppError>,
    worker: bool,
    loaded: bool,
    /// Downloads contando ou baixando agora (cada um como uma aba do navegador).
    active: u32,
    /// Quantos downloads ao mesmo tempo; cai pela metade quando o site reclama.
    limit: u32,
}

/// No máximo tantos downloads ao mesmo tempo, cada um cumprindo a sua contagem (decisão do Bruno, 2026-12-21:
/// como abrir até 10 abas). Os pedidos ao site continuam um por vez, com 1 s ou mais entre eles.
pub const MAX_PARALLEL: u32 = 10;

static QUEUE: Mutex<Queue> = Mutex::new(Queue {
    english: false,
    items: Vec::new(),
    generations: Vec::new(),
    failed: Vec::new(),
    forced: Vec::new(),
    skip: Vec::new(),
    paused: false,
    blocked: None,
    worker: false,
    loaded: false,
    active: 0,
    limit: MAX_PARALLEL,
});

const FILE: &str = "usdb-fila.json";

/// Ao abrir, mais do que isto esperando na pasta de entrada: a tela pergunta antes de preparar tudo (é pesado).
pub const ASK_ABOVE: u32 = 5;

fn auto() -> bool {
    data().is_ok_and(|d| d.config.get("newsongs", "auto_prepare").unwrap_or(true))
}

impl Queue {
    /// Lê a fila gravada, uma vez por abertura do programa.
    fn load(&mut self) {
        if self.loaded {
            return;
        }
        self.loaded = true;
        let Ok(dir) = data().map(|d| d.dir.clone()) else {
            return;
        };
        let Ok(text) = std::fs::read_to_string(dir.join(FILE)) else {
            return;
        };
        let Ok(v) = serde_json::from_str::<serde_json::Value>(&text) else {
            return;
        };
        let failed = v["failed"].as_array().into_iter().flatten();
        self.failed
            .extend(failed.filter_map(|f| f.as_str().map(str::to_owned)));
        let items = v["items"].as_array().into_iter().flatten();
        for i in items {
            let Some(id) = i["id"].as_u64().and_then(|n| u32::try_from(n).ok()) else {
                continue;
            };
            let file = i["file"].as_str().map(str::to_owned);
            let known = |x: &UsdbItem| {
                if id == 0 { x.file == file } else { x.id == id }
            };
            if (id == 0 && file.is_none()) || self.items.iter().any(known) {
                continue;
            }
            // Baixada por uma versão que ainda não guardava os números (antes da 0.19.2).
            if let Some(f) = &file {
                usdb::remember_download(id, f.strip_suffix(".txt").unwrap_or(f));
            }
            self.items.push(UsdbItem {
                id,
                artist: i["artist"].as_str().unwrap_or_default().to_owned(),
                title: i["title"].as_str().unwrap_or_default().to_owned(),
                state: if file.is_some() {
                    UsdbItemState::WaitingPrep
                } else {
                    UsdbItemState::Waiting
                },
                file,
                error: None,
                issue: None,
                wait: None,
            });
        }
    }

    /// Grava só o que ainda falta fazer; sem nada, apaga o arquivo.
    fn save(&self) {
        let Ok(dir) = data().map(|d| d.dir.clone()) else {
            return;
        };
        let path = dir.join(FILE);
        let left: Vec<_> = self
            .items
            .iter()
            .filter(|i| {
                matches!(
                    i.state,
                    UsdbItemState::Waiting
                        | UsdbItemState::Downloading
                        | UsdbItemState::WaitingPrep
                        | UsdbItemState::Preparing
                )
            })
            .map(|i| {
                serde_json::json!({
                    "id": i.id, "artist": i.artist, "title": i.title, "file": i.file,
                })
            })
            .collect();
        let failed: Vec<&String> = self
            .failed
            .iter()
            .chain(
                self.items
                    .iter()
                    .filter(|i| i.state == UsdbItemState::Failed)
                    .filter_map(|i| i.file.as_ref()),
            )
            .collect();
        if left.is_empty() && failed.is_empty() {
            let _ = std::fs::remove_file(path);
        } else {
            let text = serde_json::json!({ "items": left, "failed": failed }).to_string();
            let _ = std::fs::write(path, text);
        }
    }

    /// A música pedida entra na fila, ou volta a ela. `here` = onde ela já está no PC. `false` = não há o que fazer.
    fn request(
        &mut self,
        song: UsdbSong,
        here: Option<Here>,
        prepare: bool,
        generation: u32,
    ) -> bool {
        use UsdbItemState::{Downloaded, Failed, Ready, Waiting, WaitingPrep};
        // Terminou, mas a pessoa apagou do PC: começa do zero.
        if here.is_none() {
            let id = song.id;
            self.items
                .retain(|i| i.id != id || !matches!(i.state, Downloaded | Failed | Ready));
        }
        if prepare && !self.forced.contains(&song.id) {
            self.forced.push(song.id);
        }
        let mut file = None;
        if let Some(item) = self.items.iter_mut().find(|i| i.id == song.id) {
            match item.state {
                Ready => return false,
                Failed => {}
                Downloaded if prepare => {}
                _ => return true,
            }
            item.error = None;
            item.issue = None;
            item.state = if item.file.is_some() {
                WaitingPrep
            } else {
                Waiting
            };
            file.clone_from(&item.file);
        } else {
            match here {
                Some(Here::Inbox(f)) if prepare => file = Some(f),
                Some(_) => return false,
                None => {}
            }
            // O mesmo `.txt` pode já estar na fila, achado na pasta de entrada.
            if file.is_some() {
                self.items.retain(|i| i.file != file || i.id != 0);
            }
            self.items.push(UsdbItem {
                id: song.id,
                artist: song.artist,
                title: song.title,
                state: if file.is_some() { WaitingPrep } else { Waiting },
                file: file.clone(),
                error: None,
                issue: None,
                wait: None,
            });
        }
        if let Some(file) = file {
            self.failed.retain(|f| *f != file);
            self.set_generation(file, generation);
        }
        true
    }

    fn generation(&self, file: &str) -> u32 {
        self.generations
            .iter()
            .find(|(f, _)| f == file)
            .map_or(0, |(_, g)| *g)
    }

    fn set_generation(&mut self, file: String, generation: u32) {
        self.generations.retain(|(f, _)| *f != file);
        self.generations.push((file, generation));
    }

    fn view(&self) -> UsdbQueue {
        UsdbQueue {
            items: self.items.clone(),
            paused: self.paused,
            blocked: self.blocked.clone(),
        }
    }
}

/// Lê o resultado do preparo para as músicas da fila (também quando a pessoa usou o botão Preparar).
fn sync() {
    let Some((generation, status)) = prepare::status_now() else {
        return;
    };
    let mut q = lock(&QUEUE);
    let mut changed = false;
    let mut cancelled = Vec::new();
    let old: Vec<u32> = q
        .items
        .iter()
        .map(|i| i.file.as_deref().map_or(0, |f| q.generation(f)))
        .collect();
    for (item, since) in q.items.iter_mut().zip(old) {
        let waiting = matches!(
            item.state,
            UsdbItemState::Downloaded | UsdbItemState::WaitingPrep | UsdbItemState::Preparing
        );
        if !waiting || generation <= since {
            continue;
        }
        let Some(file) = &item.file else {
            continue;
        };
        let Some(row) = status
            .rows
            .iter()
            .find(|r| prepare::file_name(&r.txt) == *file)
        else {
            continue;
        };
        let before = item.state;
        match row.state {
            PrepState::Waiting => {}
            PrepState::Working | PrepState::Downloaded => item.state = UsdbItemState::Preparing,
            PrepState::Done => item.state = UsdbItemState::Ready,
            PrepState::Failed => match &row.error {
                Some(e) if e.problem == Problem::Cancelled => {
                    // Parada pela pessoa: volta para a fila, que fica parada.
                    item.state = UsdbItemState::WaitingPrep;
                    cancelled.push(file.clone());
                }
                e => {
                    item.state = UsdbItemState::Failed;
                    item.error = e.clone();
                }
            },
        }
        changed |= item.state != before;
    }
    if !cancelled.is_empty() {
        q.paused = true;
    }
    for file in cancelled {
        q.set_generation(file, generation);
    }
    if changed {
        q.save();
    }
}

fn spawn() {
    let mut q = lock(&QUEUE);
    if q.worker {
        return;
    }
    q.worker = true;
    drop(q);
    std::thread::spawn(work);
}

enum Job {
    Download { id: u32, english: bool },
    Prepare { files: Vec<String>, english: bool },
    Wait,
    Stop,
}

/// O que fazer agora. Marca a música que vai baixar.
fn next(q: &mut Queue, auto: bool, notice: bool) -> Job {
    let idle = if q.active > 0 { Job::Wait } else { Job::Stop };
    if q.paused || q.blocked.is_some() {
        return idle;
    }
    let english = q.english;
    if q.active < q.limit
        && let Some(item) = q
            .items
            .iter_mut()
            .find(|i| i.state == UsdbItemState::Waiting)
    {
        item.state = UsdbItemState::Downloading;
        q.active += 1;
        return Job::Download {
            id: item.id,
            english,
        };
    }
    // As que baixaram entram no preparo em andamento: os downloads do YouTube não esperam a separação.
    let preparing = q.items.iter().any(|i| i.state == UsdbItemState::Preparing);
    let files: Vec<String> = q
        .items
        .iter()
        .filter(|i| i.state == UsdbItemState::WaitingPrep && (auto || q.forced.contains(&i.id)))
        .filter_map(|i| i.file.clone())
        .collect();
    match () {
        _ if files.is_empty() || !notice => {
            if preparing {
                Job::Wait
            } else {
                idle
            }
        }
        _ => Job::Prepare { files, english },
    }
}

/// Erros do site que param a fila inteira (tentar de novo só bateria no site à toa).
fn stops_queue(e: &AppError) -> bool {
    matches!(
        e.problem,
        Problem::UsdbOff
            | Problem::UsdbNotLoggedIn
            | Problem::UsdbLoginInvalid
            | Problem::UsdbSiteChanged
            | Problem::UsdbBusy
            | Problem::UsdbUnreachable
    )
}

/// Um download, na sua própria thread (a contagem de um não segura os outros).
fn download_one(id: u32, english: bool, auto: bool) {
    let waiting = &mut |left: u32| {
        let mut q = lock(&QUEUE);
        if let Some(item) = q.items.iter_mut().find(|i| i.id == id) {
            item.wait = (left > 0).then_some(left);
        }
    };
    let mut result = usdb::download_with(id, english, waiting);
    // Sem login nesta abertura (a fila recomeçou sozinha): entra com a senha guardada, uma vez.
    if let Err(e) = &result
        && e.problem == Problem::UsdbNotLoggedIn
        && usdb::usdb_login_saved().unwrap_or(false)
    {
        result = usdb::download_with(id, english, waiting);
    }
    downloaded(id, english, result, auto);
}

fn work() {
    loop {
        sync();
        let (auto, notice) = (auto(), prepare::notice_seen());
        let job = {
            let mut q = lock(&QUEUE);
            let job = next(&mut q, auto, notice);
            if matches!(job, Job::Stop) {
                q.worker = false;
                q.save();
                return;
            }
            job
        };
        match job {
            Job::Download { id, english } => {
                std::thread::spawn(move || download_one(id, english, auto));
            }
            // Uma separação por vez: tenta de novo daqui a pouco.
            Job::Prepare { .. } if super::create::separating() => {}
            Job::Prepare { files, english } => {
                match prepare::prepare_only(english, &files) {
                    // A lista em andamento está fechando: tenta de novo daqui a pouco.
                    Ok((started, _)) if started.is_empty() && prepare::preparing() => {}
                    Ok((started, list)) => {
                        // `sync` só lê as linhas de listas mais novas que esta marca.
                        let generation = list.saturating_sub(1);
                        let mut q = lock(&QUEUE);
                        let mut now = Vec::new();
                        for item in &mut q.items {
                            let Some(file) = &item.file else { continue };
                            if item.state != UsdbItemState::WaitingPrep || !files.contains(file) {
                                continue;
                            }
                            if started.contains(file) {
                                item.state = UsdbItemState::Preparing;
                                now.push(file.clone());
                            } else {
                                // Sumiu da pasta de entrada (a pessoa tirou) ou não dá mais para preparar.
                                item.state = UsdbItemState::Failed;
                                item.issue = prepare::issue_of(english, file);
                                item.error =
                                    item.issue.is_none().then(|| Problem::Storage.with(file));
                            }
                        }
                        for file in now {
                            q.set_generation(file, generation);
                        }
                        q.save();
                    }
                    Err(e) => lock(&QUEUE).blocked = Some(e),
                }
            }
            Job::Wait | Job::Stop => {}
        }
        std::thread::sleep(Duration::from_millis(400));
    }
}

fn downloaded(id: u32, english: bool, result: Result<String, AppError>, auto: bool) {
    let generation = prepare::status_now().map_or(0, |(g, _)| g);
    let issue = result
        .as_ref()
        .ok()
        .and_then(|f| prepare::issue_of(english, f));
    let mut q = lock(&QUEUE);
    q.active = q.active.saturating_sub(1);
    let auto = auto || q.forced.contains(&id);
    let stop = result.as_ref().err().filter(|e| stops_queue(e)).cloned();
    if let Ok(file) = &result {
        q.set_generation(file.clone(), generation);
    }
    if let Some(item) = q.items.iter_mut().find(|i| i.id == id) {
        item.wait = None;
        match result {
            Ok(file) => {
                item.file = Some(file);
                item.issue = issue;
                item.state = match (issue, auto) {
                    (Some(_), _) => UsdbItemState::Failed,
                    (None, true) => UsdbItemState::WaitingPrep,
                    (None, false) => UsdbItemState::Downloaded,
                };
            }
            // A música volta para a fila, que para até a pessoa mandar continuar.
            Err(_) if stop.is_some() => item.state = UsdbItemState::Waiting,
            Err(e) => {
                item.state = UsdbItemState::Failed;
                item.error = Some(e);
            }
        }
    }
    if stop.is_some() {
        // O site reclamou: menos downloads ao mesmo tempo, e a fila para até a pessoa mandar continuar.
        q.limit = (q.limit / 2).max(1);
        q.blocked = stop;
    }
    q.save();
}

/// Põe uma música do USDB na fila. Escolher de novo uma que falhou tenta de novo; uma que ficou pronta e foi apagada do
/// PC baixa outra vez. `prepare` = preparar mesmo com o preparo automático desligado (falta para ouvir a sessão de
/// alguém). `false` = não entrou: a música (mesmo número no USDB) já está no PC.
pub fn usdb_enqueue(song: UsdbSong, english: bool, prepare: bool) -> bool {
    let here = usdb::where_is(song.id);
    let generation = prepare::status_now().map_or(0, |(g, _)| g);
    let mut q = lock(&QUEUE);
    q.load();
    let fits = q.request(song, here, prepare, generation);
    if fits {
        q.english = english;
        q.paused = false;
        q.blocked = None;
        q.save();
        drop(q);
        spawn();
    }
    fits
}

/// A fila agora (para a tela; também lê o resultado do preparo).
#[flutter_rust_bridge::frb(sync)]
pub fn usdb_queue() -> UsdbQueue {
    sync();
    lock(&QUEUE).view()
}

/// Continua a fila: ao abrir o programa (o que ficou da última vez), depois de parar, de entrar no USDB ou de
/// aceitar o aviso. `english` = nome da pasta de entrada, como nas outras telas.
pub fn usdb_queue_resume(english: bool) {
    let mut q = lock(&QUEUE);
    q.load();
    q.english = english;
    q.paused = false;
    q.blocked = None;
    let pending = q.items.iter().any(|i| {
        matches!(
            i.state,
            UsdbItemState::Waiting | UsdbItemState::WaitingPrep | UsdbItemState::Downloaded
        )
    });
    drop(q);
    if pending {
        spawn();
    }
}

/// Para a fila: o `.txt` em preparo volta para a entrada intacto, e nada mais sai até continuar.
#[flutter_rust_bridge::frb(sync)]
pub fn usdb_queue_pause() {
    let mut q = lock(&QUEUE);
    q.paused = true;
    let ours = q.items.iter().any(|i| i.state == UsdbItemState::Preparing);
    drop(q);
    if ours {
        prepare::stop_preparing();
    }
}

/// Tira da lista o que já terminou (pronta, com erro, baixada sem preparo).
#[flutter_rust_bridge::frb(sync)]
pub fn usdb_queue_clear() {
    let mut q = lock(&QUEUE);
    let failed: Vec<String> = q
        .items
        .iter()
        .filter(|i| i.state == UsdbItemState::Failed)
        .filter_map(|i| i.file.clone())
        .collect();
    q.failed.extend(failed);
    q.items.retain(|i| {
        !matches!(
            i.state,
            UsdbItemState::Ready | UsdbItemState::Failed | UsdbItemState::Downloaded
        )
    });
    q.save();
}

/// `.txt` novos na pasta de entrada que dão para preparar e não estão na fila (nem falharam, nem a pessoa
/// dispensou), parados há pelo menos 2 s.
fn new_files(q: &Queue, english: bool) -> Vec<(String, String, String)> {
    let Ok(folder) = prepare::inbox_folder(english) else {
        return Vec::new();
    };
    let settled = |p: &std::path::Path| {
        std::fs::metadata(p)
            .and_then(|m| m.modified())
            .ok()
            .and_then(|t| t.elapsed().ok())
            .is_some_and(|age| age >= Duration::from_secs(2))
    };
    koq_prep::inbox::pending(&folder)
        .into_iter()
        .filter(|i| i.video.is_ok())
        .filter_map(|i| {
            let file = prepare::file_name(&i.txt.to_string_lossy());
            let known = q.items.iter().any(|x| x.file.as_ref() == Some(&file))
                || q.failed.contains(&file)
                || q.skip.contains(&file);
            (!known && settled(&i.txt)).then_some((file, i.artist, i.title))
        })
        .collect()
}

/// Quantos `.txt` novos esperam na pasta de entrada (ao abrir: acima de [`ASK_ABOVE`], perguntar antes).
pub fn usdb_queue_new_count(english: bool) -> u32 {
    let mut q = lock(&QUEUE);
    q.load();
    if !auto() || !prepare::notice_seen() {
        return 0;
    }
    new_files(&q, english).len() as u32
}

/// Põe na fila os `.txt` novos da pasta de entrada (com o preparo automático ligado). `take = false`: a pessoa
/// preferiu não preparar agora os que estão lá; ficam para o botão Preparar.
pub fn usdb_queue_scan(english: bool, take: bool) {
    let status = prepare::status_now();
    let generation = status.as_ref().map_or(0, |(g, _)| *g);
    let mut q = lock(&QUEUE);
    q.load();
    // Sem o aviso de direitos aceito (botão Preparar), nada da pasta entra sozinho.
    if !auto() || !prepare::notice_seen() {
        return;
    }
    let found = new_files(&q, english);
    if found.is_empty() {
        return;
    }
    if !take {
        q.skip.extend(found.into_iter().map(|(f, _, _)| f));
        return;
    }
    q.english = english;
    for (file, artist, title) in found {
        // Já numa lista andando (o botão Preparar): o resultado dela vale para a fila.
        let running = status
            .as_ref()
            .filter(|(_, s)| s.running)
            .is_some_and(|(_, s)| s.rows.iter().any(|r| prepare::file_name(&r.txt) == file));
        q.set_generation(file.clone(), generation - u32::from(running));
        q.items.push(UsdbItem {
            id: 0,
            artist,
            title,
            file: Some(file),
            state: if running {
                UsdbItemState::Preparing
            } else {
                UsdbItemState::WaitingPrep
            },
            error: None,
            issue: None,
            wait: None,
        });
    }
    q.save();
    let stopped = q.paused || q.blocked.is_some();
    drop(q);
    if !stopped {
        spawn();
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn queue(states: &[UsdbItemState]) -> Queue {
        Queue {
            english: false,
            items: states
                .iter()
                .enumerate()
                .map(|(n, s)| UsdbItem {
                    id: n as u32,
                    artist: "A".into(),
                    title: format!("{n}"),
                    file: (*s != UsdbItemState::Waiting).then(|| format!("{n}.txt")),
                    state: *s,
                    error: None,
                    issue: None,
                    wait: None,
                })
                .collect(),
            generations: Vec::new(),
            failed: Vec::new(),
            forced: Vec::new(),
            skip: Vec::new(),
            paused: false,
            blocked: None,
            worker: true,
            loaded: true,
            active: 0,
            limit: MAX_PARALLEL,
        }
    }

    #[test]
    fn downloads_first_then_prepares_one_list_at_a_time() {
        use UsdbItemState::*;
        let mut q = queue(&[WaitingPrep, Waiting, Waiting]);
        assert!(matches!(
            next(&mut q, true, true),
            Job::Download { id: 1, .. }
        ));
        assert_eq!(q.items[1].state, Downloading);
        q.items[1].state = WaitingPrep;
        q.items[1].file = Some("1.txt".into());
        assert!(matches!(
            next(&mut q, true, true),
            Job::Download { id: 2, .. }
        ));
        q.items[2].state = Failed;
        match next(&mut q, true, true) {
            Job::Prepare { files, .. } => assert_eq!(files, ["0.txt", "1.txt"]),
            _ => panic!("devia preparar"),
        }
        // Preparando e nada novo: espera. Chegou outra baixada: entra no preparo em andamento já.
        q.items[0].state = Preparing;
        q.items[1].state = Preparing;
        assert!(matches!(next(&mut q, true, true), Job::Wait));
        q.items[2].state = WaitingPrep;
        q.items[2].file = Some("2.txt".into());
        match next(&mut q, true, true) {
            Job::Prepare { files, .. } => assert_eq!(files, ["2.txt"]),
            _ => panic!("devia juntar ao preparo em andamento"),
        }
    }

    fn song(id: u32) -> UsdbSong {
        UsdbSong {
            id,
            artist: "A".into(),
            title: "T".into(),
            extra: Vec::new(),
            have: usdb::UsdbHave::No,
        }
    }

    #[test]
    fn a_song_asked_for_a_session_is_always_prepared() {
        use UsdbItemState::*;
        let inbox = || Some(Here::Inbox("A - T.txt".into()));
        // Preparo automático desligado: só a pedida é preparada.
        let mut q = queue(&[WaitingPrep]);
        assert!(q.request(song(5), inbox(), true, 3));
        assert_eq!(q.items[1].state, WaitingPrep);
        assert_eq!(q.generation("A - T.txt"), 3);
        match next(&mut q, false, true) {
            Job::Prepare { files, .. } => assert_eq!(files, ["A - T.txt"]),
            _ => panic!("devia preparar"),
        }
        // Já baixada, esperando o botão Preparar.
        let mut q = queue(&[Downloaded]);
        assert!(q.request(song(0), inbox(), true, 0));
        assert_eq!(q.items[0].state, WaitingPrep);
        // Pronta nesta abertura: continua no PC, ou foi apagada e baixa de novo.
        let mut q = queue(&[Ready]);
        assert!(!q.request(song(0), Some(Here::Library), true, 0));
        assert!(q.request(song(0), None, true, 0));
        assert_eq!((q.items.len(), q.items[0].state), (1, Waiting));
        assert_eq!(q.items[0].file, None);
        // Pela busca, a que já está no PC não entra.
        let mut q = queue(&[]);
        assert!(!q.request(song(5), inbox(), false, 0));
        assert!(!q.request(song(5), Some(Here::Library), false, 0));
        assert!(q.request(song(5), None, false, 0));
    }

    #[test]
    fn at_most_ten_countdowns_at_once() {
        use UsdbItemState::*;
        let mut q = queue(&[Waiting; 12]);
        for n in 0..10 {
            assert!(matches!(next(&mut q, true, true), Job::Download { id, .. } if id == n));
        }
        // A 11ª espera uma vaga; parar não larga os downloads que já estão contando.
        assert!(matches!(next(&mut q, true, true), Job::Wait));
        q.paused = true;
        assert!(matches!(next(&mut q, true, true), Job::Wait));
        q.paused = false;
        q.active -= 1;
        assert!(matches!(
            next(&mut q, true, true),
            Job::Download { id: 10, .. }
        ));
    }

    #[test]
    fn stops_without_auto_notice_or_when_paused() {
        use UsdbItemState::*;
        let mut q = queue(&[WaitingPrep]);
        assert!(matches!(next(&mut q, false, true), Job::Stop));
        assert!(matches!(next(&mut q, true, false), Job::Stop));
        q.paused = true;
        q.items.push(UsdbItem {
            state: Waiting,
            file: None,
            ..q.items[0].clone()
        });
        assert!(matches!(next(&mut q, true, true), Job::Stop));
        q.paused = false;
        q.blocked = Some(Problem::UsdbUnreachable.into());
        assert!(matches!(next(&mut q, true, true), Job::Stop));
    }
}
