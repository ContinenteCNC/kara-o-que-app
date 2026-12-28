//! Placar: recordes por música e histórico das sessões.

use super::AppError;
use super::online::{UploadStatus, status_of};
use crate::data::data;
use koq_core::summary::{distance_cents, sung_part};
use koq_store::db::{CALC, Session};
use std::path::Path;

pub struct SessionCard {
    pub id: i64,
    /// Ranking online.
    pub upload: UploadStatus,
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
    /// Pulou ou repetiu alguma nota que pontua.
    pub jumped: bool,
    /// Nota de uma conta antiga (o YIN, até a 0.31, ou o 1.x), que não se compara com as de hoje.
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
        practice: s.is_practice(),
        jumped: s.seeks > 0,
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

/// Por que uma sessão fica fora da linha da evolução: a nota dela não se compara com as outras.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Apart {
    Incomplete,
    /// Outro tom ou andamento.
    Changed,
    /// Pulou trechos e ficou fora do placar.
    OffBoard,
    /// Nota de quando a conta ou a tolerância era outra.
    OldCount,
}

/// Uma sessão na evolução de uma pessoa numa música.
pub struct ProgressPoint {
    pub session: i64,
    pub singer: i64,
    pub singer_name: String,
    /// Hora local, `2026-12-17T21:30:00`.
    pub started_at: String,
    pub points: i64,
    /// Distância típica entre a voz e a nota (centésimos de semitom); `None` = sessão de antes da 0.11, sem o resumo.
    pub distance: Option<f64>,
    /// Parte das notas em que se ouviu voz, 0 a 1; `None` como acima.
    pub sung: Option<f64>,
    /// `None` = entra na linha.
    pub apart: Option<Apart>,
    /// Gravação que ainda existe.
    pub recording: Option<String>,
    pub recording_deleted: bool,
}

/// Todas as sessões de uma música, de todos os usuários menos o convidado, da mais antiga para a mais nova.
pub fn song_progress(txt: String) -> Result<Vec<ProgressPoint>, AppError> {
    // O arquivo é lido fora da trava.
    let txt = Path::new(&txt);
    let hash = koq_store::songs::hash_of(txt);
    let song = koq_store::db::SongRef {
        txt,
        hash: hash.as_deref(),
    };
    let sessions = data()?.db.progress(song)?;
    Ok(sessions.into_iter().filter_map(progress_point).collect())
}

fn progress_point(s: Session) -> Option<ProgressPoint> {
    let apart = apart(&s);
    let notes = (s.summary.as_deref())
        .and_then(koq_store::summary::from_json)
        .map(|s| s.notes)
        .unwrap_or_default();
    Some(ProgressPoint {
        session: s.id,
        singer: s.user_id?,
        singer_name: s.user_name?,
        started_at: s.started_at,
        points: s.score?,
        distance: distance_cents(&notes),
        sung: sung_part(&notes),
        apart,
        recording_deleted: s.recording_deleted_at.is_some(),
        recording: s.recording_json.filter(|j| Path::new(j).is_file()),
    })
}

fn apart(s: &Session) -> Option<Apart> {
    if !s.completed {
        Some(Apart::Incomplete)
    } else if s.transpose != 0 || s.speed.is_some_and(|v| v != 100) {
        Some(Apart::Changed)
    } else if !s.same_rules() {
        Some(Apart::OldCount)
    } else if !s.ranked {
        Some(Apart::OffBoard)
    } else {
        None
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn only_comparable_sessions_make_the_line() {
        let good = Session {
            calc: CALC,
            completed: true,
            ranked: true,
            program_version: Some("0.10.0".into()),
            ..Session::default()
        };
        assert_eq!(apart(&good), None);
        let of = |f: &dyn Fn(&mut Session)| {
            let mut s = good.clone();
            f(&mut s);
            apart(&s)
        };
        assert_eq!(of(&|s| s.completed = false), Some(Apart::Incomplete));
        assert_eq!(of(&|s| s.transpose = -2), Some(Apart::Changed));
        assert_eq!(of(&|s| s.speed = Some(80)), Some(Apart::Changed));
        assert_eq!(of(&|s| s.ranked = false), Some(Apart::OffBoard));
        // Do 1.x e do YIN.
        assert_eq!(of(&|s| s.calc = 1), Some(Apart::OldCount));
        assert_eq!(of(&|s| s.calc = 2), Some(Apart::OldCount));
    }
}
