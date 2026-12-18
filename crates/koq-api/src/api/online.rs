//! Ranking online: conta ligada a um cantor e fila de envio. A rede e o login ficam no Flutter
//! (`supabase_flutter`); aqui só o que é do banco local.

use super::AppError;
use crate::data::data;
use koq_store::db::{Account, Upload as State};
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

/// Guarda o login; `None` apaga (saiu da conta).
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
