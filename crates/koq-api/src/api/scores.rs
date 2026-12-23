//! Placar: recordes por música e histórico das sessões.

use super::AppError;
use super::online::{UploadStatus, status_of};
use super::share::{ShareStatus, share_of};
use crate::data::data;
use koq_store::db::CALC;
use std::path::Path;

pub struct SessionCard {
    pub id: i64,
    /// Ranking online.
    pub upload: UploadStatus,
    /// Se outros podem ouvi-la pelo placar mundial.
    pub share: ShareStatus,
    pub singer: Option<String>,
    pub artist: String,
    pub title: String,
    /// Hora local, `2026-12-17T21:30:00`.
    pub started_at: String,
    pub points: Option<i64>,
    /// Semitons.
    pub tone: i32,
    /// % do andamento original.
    pub speed: u32,
    pub completed: bool,
    /// Entra no placar, se foi até o fim.
    pub ranked: bool,
    /// Cantou menos de 80% da música.
    pub practice: bool,
    /// Nota da conta antiga do 1.x, que não se compara com as de hoje.
    pub old_count: bool,
    /// Gravação que ainda existe.
    pub recording: Option<String>,
    pub recording_deleted: bool,
}

/// Todas as sessões, da mais nova para a mais antiga.
pub fn list_sessions() -> Result<Vec<SessionCard>, AppError> {
    let (sessions, linked) = {
        let d = data()?;
        (d.db.history(None, None)?, d.db.linked_users()?)
    };
    let cards = sessions.into_iter().map(|s| SessionCard {
        id: s.id,
        upload: status_of(&s, &linked),
        share: share_of(&s, &linked),
        practice: s.is_practice(),
        old_count: s.calc != CALC,
        recording_deleted: s.recording_deleted_at.is_some(),
        recording: s.recording_json.filter(|j| Path::new(j).is_file()),
        singer: s.user_name,
        artist: s.artist,
        title: s.title,
        started_at: s.started_at,
        points: s.score,
        tone: s.transpose as i32,
        speed: s.speed.map_or(100, |v| v as u32),
        completed: s.completed,
        ranked: s.ranked,
    });
    Ok(cards.collect())
}

pub struct TopPlace {
    pub singer: String,
    pub points: i64,
    pub tone: i32,
    /// Última vez em que cantou a música valendo.
    pub last_at: String,
}

/// A melhor nota de cada cantor numa música.
pub fn song_top(txt: String) -> Result<Vec<TopPlace>, AppError> {
    // O arquivo é lido fora da trava.
    let txt = Path::new(&txt);
    let hash = koq_store::songs::hash_of(txt);
    let song = koq_store::db::SongRef {
        txt,
        hash: hash.as_deref(),
    };
    let top = data()?.db.top(song, 8)?;
    let places = top.into_iter().map(|r| TopPlace {
        singer: r.user_name,
        points: r.score,
        tone: r.transpose as i32,
        last_at: r.last_at,
    });
    Ok(places.collect())
}
