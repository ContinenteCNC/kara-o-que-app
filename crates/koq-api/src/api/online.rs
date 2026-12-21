//! Ranking online: conta ligada a um cantor e fila de envio. A rede e o login ficam no Flutter
//! (pacote `supabase`, Dart puro); aqui só o que é do banco local.
//!
//! Por padrão nada vai sozinho: a pessoa escolhe a sessão ("Enviar ao ranking online", no resultado e no
//! histórico). Com `online.auto_send` ligado, toda sessão que vale entra na fila ao ser salva.

use super::{AppError, Problem};
use crate::data::data;
use koq_store::db::{Account, Session, Upload as State};
use std::path::Path;

/// Liga o cantor à conta em que se entrou. Daqui em diante as notas dele que valem vão para a fila.
pub fn link_singer(singer: i64, account: String, username: String) -> Result<(), AppError> {
    let a = Account {
        id: account,
        username,
    };
    Ok(data()?.db.link_account(singer, Some(&a))?)
}

pub fn unlink_singer(singer: i64) -> Result<(), AppError> {
    Ok(data()?.db.link_account(singer, None)?)
}

/// O cantor ligado à conta, se houver.
pub fn linked_singer(account: String) -> Result<Option<i64>, AppError> {
    Ok(data()?.db.user_of_account(&account)?.map(|u| u.id))
}

/// Em que pé está uma sessão em relação ao ranking online.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum UploadStatus {
    /// Não vale: incompleta, fora do placar, com pulos, treino, de antes da 0.11 ou sem cantor.
    NotEligible,
    /// Completa e sem pulos, mas de antes da 0.11: falta o resumo nota por nota que o servidor confere.
    NoSummary,
    /// Valeria, mas o cantor não está ligado a uma conta.
    NoAccount,
    /// Pode ser enviada: falta a pessoa escolher.
    Ready,
    /// Na fila: sobe quando houver internet.
    Pending,
    Sent,
    /// O servidor recusou, ou a música sumiu ou mudou de notas.
    Refused,
}

pub(crate) fn status_of(s: &Session, linked: &[i64]) -> UploadStatus {
    match s.upload {
        Some(State::Pending) => UploadStatus::Pending,
        Some(State::Sent) => UploadStatus::Sent,
        Some(State::Refused) => UploadStatus::Refused,
        None if !s.counts_online() || s.user_id.is_none() => UploadStatus::NotEligible,
        None if !s.can_upload() => UploadStatus::NoSummary,
        None if s.user_id.is_some_and(|u| linked.contains(&u)) => UploadStatus::Ready,
        None => UploadStatus::NoAccount,
    }
}

/// O estado de uma sessão.
pub fn upload_status(session: i64) -> Result<UploadStatus, AppError> {
    let d = data()?;
    let s =
        d.db.session(session)?
            .ok_or(Problem::Storage.with("sessão não encontrada"))?;
    Ok(status_of(&s, &d.db.linked_users()?))
}

/// Põe a sessão na fila (a pessoa escolheu enviar). O Flutter chama `flush` logo depois. Se a música
/// mudou ou não confere com o resumo, a sessão fica como recusada e não vai.
pub fn send_session(session: i64) -> Result<UploadStatus, AppError> {
    let s = {
        let d = data()?;
        let s =
            d.db.session(session)?
                .ok_or(Problem::Storage.with("sessão não encontrada"))?;
        let status = status_of(&s, &d.db.linked_users()?);
        if status != UploadStatus::Ready {
            return Ok(status);
        }
        s
    };
    // O disco é lido fora da trava.
    let song = std::fs::read(&s.song_txt)
        .ok()
        .and_then(|b| koq_core::ultrastar::Song::parse(&b).ok());
    let summary = s.summary.as_deref().and_then(koq_store::summary::from_json);
    let problem = match (&song, &summary) {
        (None, _) => Some("missing"),
        (Some(song), _) if s.song_hash.as_deref() != Some(&koq_core::summary::song_hash(song)) => {
            Some("changed")
        }
        (Some(song), Some(summary)) if summary.check(song).is_ok() => None,
        _ => Some("summary"),
    };
    let d = data()?;
    Ok(match problem {
        Some(code) => {
            d.db.set_upload(session, State::Refused, Some(code))?;
            UploadStatus::Refused
        }
        None => {
            d.db.set_upload(session, State::Pending, None)?;
            UploadStatus::Pending
        }
    })
}

/// Uma nota esperando envio, pronta para `submit_score`.
pub struct Upload {
    pub session: i64,
    pub song_hash: String,
    /// Texto das notas de onde sai o hash; o servidor guarda no primeiro envio da música.
    pub chart: String,
    /// JSON do resumo.
    pub summary: String,
    pub artist: String,
    pub title: String,
    pub program: String,
}

/// A fila da conta, da mais antiga para a mais nova. Se a música sumiu ou mudou de notas, a sessão sai
/// da fila como recusada ("missing" ou "changed").
pub fn pending_uploads(account: String) -> Result<Vec<Upload>, AppError> {
    let sessions = data()?.db.pending_uploads(&account)?;
    let mut out = Vec::new();
    // O disco é lido fora da trava.
    for s in sessions {
        let (Some(hash), Some(summary)) = (s.song_hash, s.summary) else {
            data()?
                .db
                .set_upload(s.id, State::Refused, Some("missing"))?;
            continue;
        };
        let song = std::fs::read(&s.song_txt)
            .ok()
            .and_then(|b| koq_core::ultrastar::Song::parse(&b).ok());
        let problem = match &song {
            None => Some("missing"),
            Some(song) if koq_core::summary::song_hash(song) != hash => Some("changed"),
            Some(_) => None,
        };
        if let Some(p) = problem {
            data()?.db.set_upload(s.id, State::Refused, Some(p))?;
            continue;
        }
        out.push(Upload {
            session: s.id,
            chart: koq_core::summary::chart(&song.expect("conferida acima")),
            song_hash: hash,
            summary,
            artist: s.artist,
            title: s.title,
            program: s.program_version.unwrap_or_default(),
        });
    }
    Ok(out)
}

/// Quantas esperam envio.
pub fn pending_count(account: String) -> Result<u32, AppError> {
    Ok(data()?.db.pending_uploads(&account)?.len() as u32)
}

/// O servidor aceitou; `remote` é o número da nota lá.
pub fn upload_sent(session: i64, remote: i64) -> Result<(), AppError> {
    let note = remote.to_string();
    Ok(data()?.db.set_upload(session, State::Sent, Some(&note))?)
}

/// O servidor recusou de vez (`code` = o `hint` do erro). Falta de rede NÃO chama isto: a nota fica na fila.
pub fn upload_refused(session: i64, code: String) -> Result<(), AppError> {
    Ok(data()?
        .db
        .set_upload(session, State::Refused, Some(&code))?)
}

/// As contas (id do Supabase) ligadas a algum usuário deste PC.
pub fn linked_accounts() -> Result<Vec<String>, AppError> {
    let mut all: Vec<String> = data()?.db.accounts()?.into_values().map(|a| a.id).collect();
    all.sort();
    Ok(all)
}

/// Nomes de usuário das contas ligadas aos cantores deste PC: ficam em destaque no placar online.
pub fn local_usernames() -> Result<Vec<String>, AppError> {
    Ok(data()?.db.account_names()?)
}

/// Hash das notas de uma música, para pedir o placar online dela.
pub fn song_hash(txt: String) -> Option<String> {
    koq_store::songs::hash_of(Path::new(&txt))
}

/// Arquivo do login guardado, na pasta de dados (como o navegador guarda o de um site).
const LOGIN_FILE: &str = "conta-online.json";

/// O login guardado da última vez (JSON da sessão do Supabase), para não pedir a senha a cada abertura.
pub fn saved_login() -> Option<String> {
    let dir = data().ok()?.dir.clone();
    std::fs::read_to_string(dir.join(LOGIN_FILE)).ok()
}

/// Um login guardado no cofre: a conta e o token que renova a entrada sem pedir a senha.
pub struct SavedLogin {
    pub account: String,
    pub token: String,
}

/// Nome do login de uma conta no cofre.
const VAULT: &str = "conta/";

/// Sem cofre no sistema, os logins ficam neste arquivo da pasta de dados.
const LOGINS_FILE: &str = "contas-online.json";

fn logins_file() -> Result<std::collections::BTreeMap<String, String>, AppError> {
    let path = data()?.dir.join(LOGINS_FILE);
    Ok(std::fs::read_to_string(path)
        .ok()
        .and_then(|t| serde_json::from_str(&t).ok())
        .unwrap_or_default())
}

/// Os logins de todas as contas que entraram neste PC.
pub fn saved_logins() -> Result<Vec<SavedLogin>, AppError> {
    let found = match koq_platform::secrets::list(VAULT) {
        Ok(all) => all
            .into_iter()
            .filter_map(|(name, token)| {
                let account = name.strip_prefix(VAULT)?.to_owned();
                Some((account, token))
            })
            .collect(),
        Err(_) => logins_file()?.into_iter().collect::<Vec<_>>(),
    };
    Ok(found
        .into_iter()
        .map(|(account, token)| SavedLogin { account, token })
        .collect())
}

/// Guarda o token de uma conta (`None` = saiu dela neste PC).
pub fn save_token(account: String, token: Option<String>) -> Result<(), AppError> {
    let name = format!("{VAULT}{account}");
    let vault = match &token {
        Some(t) => koq_platform::secrets::put(&name, t),
        None => koq_platform::secrets::delete(&name),
    };
    if vault.is_ok() {
        return Ok(());
    }
    let mut all = logins_file()?;
    match token {
        Some(t) => all.insert(account, t),
        None => all.remove(&account),
    };
    let path = data()?.dir.join(LOGINS_FILE);
    let text = serde_json::to_string_pretty(&all).unwrap_or_default();
    std::fs::write(path, text).map_err(|e| super::Problem::Storage.with(e))
}

/// Guarda o login antigo (0.11.0 a 0.11.5, uma conta só); `None` apaga.
pub fn save_login(session: Option<String>) -> Result<(), AppError> {
    let path = data()?.dir.join(LOGIN_FILE);
    let done = match session {
        Some(text) => std::fs::write(&path, text),
        None => match std::fs::remove_file(&path) {
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => Ok(()),
            other => other,
        },
    };
    done.map_err(|e| super::Problem::Storage.with(e))
}

#[cfg(test)]
mod tests {
    use super::*;
    use koq_store::db::{CALC, Session};

    #[test]
    fn the_status_says_why_a_session_cannot_go() {
        let full = Session {
            user_id: Some(1),
            calc: CALC,
            score: Some(5000),
            coverage: Some(1.0),
            completed: true,
            ranked: true,
            song_hash: Some("h".into()),
            summary: Some("{}".into()),
            ..Session::default()
        };
        assert_eq!(status_of(&full, &[1]), UploadStatus::Ready);
        assert_eq!(status_of(&full, &[2]), UploadStatus::NoAccount);
        let old = Session {
            summary: None,
            ..full.clone()
        };
        assert_eq!(status_of(&old, &[1]), UploadStatus::NoSummary);
        let cut = Session {
            completed: false,
            ..full.clone()
        };
        assert_eq!(status_of(&cut, &[1]), UploadStatus::NotEligible);
        let nobody = Session {
            user_id: None,
            ..full.clone()
        };
        assert_eq!(status_of(&nobody, &[1]), UploadStatus::NotEligible);
        let sent = Session {
            upload: Some(State::Sent),
            ..old
        };
        assert_eq!(status_of(&sent, &[1]), UploadStatus::Sent);
    }
}
