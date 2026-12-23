//! Ouvir a sessão de outra pessoa pelo placar mundial. A rede fica no Flutter (`online.dart`); aqui, o que se manda, o
//! que se guarda e achar a música.
//!
//! De quem cantou vão só a voz comprimida e a curva medida ao vivo, e só se a pessoa deixar, sessão por sessão. Nunca a
//! música nem o `.txt`. Quem ouve vê a nota e a curva originais: nada é recalculado.

use super::online::{UploadStatus, status_of};
use super::{AppError, Problem, usdb};
use crate::data::data;
use koq_store::db::Session;
use koq_store::recordings::Recording;
use koq_store::songs;
use std::path::{Path, PathBuf};

/// Se outros podem ouvir uma sessão pelo placar mundial.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ShareStatus {
    /// Não vale para o placar mundial, ou não foi gravada.
    No,
    /// Gravada antes da 0.20: falta a curva cantada.
    NoCurve,
    /// Falta a pessoa deixar.
    Ready,
    Shared,
}

pub(crate) fn share_of(s: &Session, linked: &[i64]) -> ShareStatus {
    let upload = status_of(s, linked);
    if s.shared && upload == UploadStatus::Sent {
        return ShareStatus::Shared;
    }
    let online = matches!(
        upload,
        UploadStatus::Ready | UploadStatus::Pending | UploadStatus::Sent
    );
    let recording = s.recording_json.as_deref().map(Path::new);
    match recording.filter(|j| online && j.is_file()) {
        None => ShareStatus::No,
        Some(json) if json.with_extension("curva").is_file() => ShareStatus::Ready,
        Some(_) => ShareStatus::NoCurve,
    }
}

pub fn share_status(session: i64) -> Result<ShareStatus, AppError> {
    let d = data()?;
    let s = d.db.session(session)?.ok_or(Problem::Storage)?;
    Ok(share_of(&s, &d.db.linked_users()?))
}

/// A nota de uma sessão no servidor e a conta dela.
pub struct ShareTarget {
    pub account: String,
    pub score: i64,
}

/// `None` = a sessão ainda não chegou ao placar mundial, ou o cantor saiu da conta.
pub fn share_target(session: i64) -> Result<Option<ShareTarget>, AppError> {
    let d = data()?;
    let s = d.db.session(session)?.ok_or(Problem::Storage)?;
    let account = d.db.account(s.user_id)?;
    Ok(account.zip(s.remote).map(|(a, score)| ShareTarget {
        account: a.id,
        score,
    }))
}

/// O que vai para o servidor.
pub struct ShareFiles {
    /// MP3 mono.
    pub voice: Vec<u8>,
    pub curve: Vec<u8>,
    /// Número da música no USDB, se foi baixada de lá pelo programa.
    pub usdb: Option<u32>,
}

/// Comprime a voz (cerca de 1 s) e junta a curva.
pub fn share_files(session: i64) -> Result<ShareFiles, AppError> {
    let s = {
        let d = data()?;
        d.db.session(session)?.ok_or(Problem::Storage)?
    };
    let json = s.recording_json.ok_or(Problem::VoiceMissing)?;
    let recording = Recording::open(Path::new(&json))?;
    let curve = recording.curve().ok_or(Problem::VoiceMissing)?;
    let rate = recording.meta.samplerate;
    let voice = crate::tracks::load_voice(&recording.flac, rate)?;
    let voice =
        koq_media::export::voice_mp3(&voice, rate).map_err(|e| Problem::ExportFailed.with(e))?;
    Ok(ShareFiles {
        voice,
        curve: curve.to_bytes(),
        usdb: usdb::number_of(&recording.meta.song_txt),
    })
}

/// O servidor liberou a sessão; `replaced` = as notas que deixaram de ser ouvidas por causa dela.
pub fn share_done(session: i64, replaced: Vec<i64>) -> Result<(), AppError> {
    let d = data()?;
    d.db.unshare_remote(&replaced)?;
    Ok(d.db.set_shared(session, true)?)
}

pub fn share_undone(session: i64) -> Result<(), AppError> {
    Ok(data()?.db.set_shared(session, false)?)
}

// ---------------------------------------------------------------- ouvir

/// Uma sessão liberada, como o servidor a descreve.
pub struct SharedSession {
    /// Número da nota.
    pub score: i64,
    pub username: String,
    pub points: i64,
    /// Hora local, `2026-12-17T21:30:00`.
    pub sung_at: String,
    pub artist: String,
    pub title: String,
    /// As notas que pontuam ([`koq_core::summary::chart`]).
    pub chart: String,
}

/// O `.txt` da biblioteca com estas notas e com áudio, se há um.
pub fn song_with_hash(hash: String) -> Result<Option<String>, AppError> {
    let folders = songs::folders(&data()?.config);
    // O disco é lido fora da trava.
    let mut found = songs::scan(&folders).into_iter();
    let song = found.find(|s| s.hash.as_deref() == Some(&*hash) && s.music.is_some());
    Ok(song.map(|s| s.txt.to_string_lossy().into_owned()))
}

/// Espaço das sessões de outros guardadas para não baixar de novo (bytes).
const KEEP: u64 = 200 * 1024 * 1024;

fn heard_folder() -> Result<PathBuf, AppError> {
    Ok(data()?.dir.join("cache").join("sessoes"))
}

/// Voz e curva de uma sessão de outra pessoa, na pasta de cache.
pub(crate) fn heard_files(score: i64) -> Result<[PathBuf; 2], AppError> {
    let dir = heard_folder()?;
    Ok(["mp3", "curva"].map(|e| dir.join(format!("{score}.{e}"))))
}

/// Já foi baixada.
pub fn has_shared(score: i64) -> Result<bool, AppError> {
    Ok(heard_files(score)?.iter().all(|f| f.is_file()))
}

/// Guarda uma sessão baixada; as mais antigas saem quando passa de [`KEEP`].
pub fn keep_shared(score: i64, voice: Vec<u8>, curve: Vec<u8>) -> Result<(), AppError> {
    let storage = |e: std::io::Error| Problem::Storage.with(e);
    if koq_store::curve::SungCurve::from_bytes(&curve).is_none() {
        return Err(Problem::Storage.with("a curva recebida não serve"));
    }
    let [voice_file, curve_file] = heard_files(score)?;
    let dir = heard_folder()?;
    std::fs::create_dir_all(&dir).map_err(storage)?;
    trim(
        &dir,
        KEEP.saturating_sub((voice.len() + curve.len()) as u64),
    );
    // A curva por último: sem ela, a sessão não conta como baixada.
    std::fs::write(voice_file, voice).map_err(storage)?;
    std::fs::write(curve_file, curve).map_err(storage)
}

/// Apaga as mais antigas até sobrar no máximo `limit` bytes.
fn trim(dir: &Path, limit: u64) {
    let files = std::fs::read_dir(dir).into_iter().flatten().flatten();
    let mut files: Vec<_> = files
        .filter_map(|e| {
            let m = e.metadata().ok()?;
            Some((m.modified().ok()?, m.len(), e.path()))
        })
        .collect();
    files.sort();
    let mut total: u64 = files.iter().map(|f| f.1).sum();
    for (_, size, path) in files {
        if total <= limit {
            break;
        }
        if std::fs::remove_file(path).is_ok() {
            total -= size;
        }
    }
}

/// A pessoa tirou a sessão do placar: a cópia daqui também sai.
pub fn forget_shared(score: i64) -> Result<(), AppError> {
    for f in heard_files(score)? {
        let _ = std::fs::remove_file(f);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use koq_store::db::{CALC, Upload};

    #[test]
    fn only_a_recorded_session_that_counts_can_be_shared() {
        let dir = std::env::temp_dir().join(format!("koq-share-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let json = dir.join("a.json");
        std::fs::write(&json, "{}").unwrap();
        let s = Session {
            user_id: Some(1),
            calc: CALC,
            score: Some(5000),
            coverage: Some(1.0),
            completed: true,
            ranked: true,
            song_hash: Some("h".into()),
            summary: Some("{}".into()),
            recording_json: Some(json.to_string_lossy().into_owned()),
            ..Session::default()
        };
        assert_eq!(share_of(&s, &[1]), ShareStatus::NoCurve);
        std::fs::write(dir.join("a.curva"), "").unwrap();
        assert_eq!(share_of(&s, &[1]), ShareStatus::Ready);
        // Sem conta, com pulos ou sem gravação, não.
        assert_eq!(share_of(&s, &[]), ShareStatus::No);
        let jumped = Session {
            seeks: 1,
            ..s.clone()
        };
        assert_eq!(share_of(&jumped, &[1]), ShareStatus::No);
        let silent = Session {
            recording_json: None,
            ..s.clone()
        };
        assert_eq!(share_of(&silent, &[1]), ShareStatus::No);
        // Liberada continua liberada mesmo que a gravação saia do PC.
        let shared = Session {
            upload: Some(Upload::Sent),
            shared: true,
            ..silent
        };
        assert_eq!(share_of(&shared, &[1]), ShareStatus::Shared);
        std::fs::remove_dir_all(&dir).unwrap();
    }

    #[test]
    fn the_oldest_heard_sessions_make_room() {
        let dir = std::env::temp_dir().join(format!("koq-heard-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        for (i, name) in ["1.mp3", "2.mp3", "3.mp3"].iter().enumerate() {
            let path = dir.join(name);
            std::fs::write(&path, [0; 100]).unwrap();
            let at = std::time::UNIX_EPOCH + std::time::Duration::from_secs(1000 + i as u64);
            let file = std::fs::File::options().write(true).open(&path).unwrap();
            file.set_modified(at).unwrap();
        }
        trim(&dir, 250);
        assert!(!dir.join("1.mp3").exists() && dir.join("2.mp3").exists());
        trim(&dir, 0);
        assert_eq!(std::fs::read_dir(&dir).unwrap().count(), 0);
        std::fs::remove_dir_all(&dir).unwrap();
    }
}
