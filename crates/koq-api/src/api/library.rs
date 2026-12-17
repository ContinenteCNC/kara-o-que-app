//! Cantores e músicas.

use super::AppError;
use crate::data::data;
use koq_store::db::CALC;
use koq_store::songs::{self, Audio};
use std::collections::{HashMap, HashSet};

pub struct Singer {
    pub id: i64,
    pub name: String,
    pub sessions: u32,
    pub best: Option<i64>,
}

pub struct Singers {
    pub all: Vec<Singer>,
    pub last: Option<i64>,
    /// Há dados do Karaokê 1.x neste computador para trazer.
    pub can_import: bool,
}

pub fn singers() -> Result<Singers, AppError> {
    let d = data()?;
    let mut stats: HashMap<i64, (u32, Option<i64>)> = HashMap::new();
    for s in d.db.history(None, None)? {
        let Some(id) = s.user_id else { continue };
        let entry = stats.entry(id).or_default();
        entry.0 += 1;
        if s.completed && s.ranked && s.calc == CALC {
            entry.1 = entry.1.max(s.score);
        }
    }
    let all = d.db.users()?.into_iter().map(|u| {
        let (sessions, best) = stats.get(&u.id).copied().unwrap_or_default();
        Singer {
            id: u.id,
            name: u.name,
            sessions,
            best,
        }
    });
    Ok(Singers {
        all: all.collect(),
        last: d.db.last_user()?.map(|u| u.id),
        can_import: koq_store::old_data_dir().join("karaoke.db").is_file(),
    })
}

/// Cadastra um cantor; com um nome que já existe, devolve o mesmo.
pub fn add_singer(name: String) -> Result<i64, AppError> {
    Ok(data()?.db.add_user(&name)?.id)
}

pub struct Imported {
    pub singers: u32,
    pub sessions: u32,
}

/// Copia os dados do Karaokê 1.x. Pode repetir: só entra o que é novo.
pub fn import_old() -> Result<Imported, AppError> {
    let d = &mut *data()?;
    let old = koq_store::old_data_dir();
    let n = koq_store::import::import(&old, &mut d.db, &mut d.config)?;
    Ok(Imported {
        singers: n.users as u32,
        sessions: n.sessions as u32,
    })
}

pub enum Situation {
    Ready,
    /// Só a música completa: a voz original não pode ser desligada.
    NoSplit,
    NoAudio,
    Broken,
}

pub struct SongCard {
    pub txt: String,
    pub artist: String,
    pub title: String,
    pub seconds: f64,
    pub situation: Situation,
    pub duet: bool,
    pub sung: bool,
    /// Primeiro lugar.
    pub record: Option<i64>,
    pub record_by: Option<String>,
    /// Artista, título e letra como [`fold`] os deixa, para a busca.
    pub key: String,
}

pub struct Library {
    pub songs: Vec<SongCard>,
    pub folders: Vec<String>,
}

pub fn list_songs() -> Result<Library, AppError> {
    // A varredura do disco fica fora da trava.
    let (folders, leaders, sung) = {
        let d = data()?;
        let history = d.db.history(None, None)?;
        let sung: HashSet<String> = history.into_iter().map(|s| s.song_txt).collect();
        (songs::folders(&d.config), d.db.leaders()?, sung)
    };
    let cards = songs::scan(&folders).into_iter().map(|s| {
        let path = koq_store::song_key(&s.txt).unwrap_or_default();
        let leader = leaders.get(&path);
        let seconds = s.music.as_deref().and_then(koq_media::decode::duration);
        SongCard {
            txt: s.txt.to_string_lossy().into_owned(),
            artist: s.artist,
            title: s.title,
            seconds: seconds.unwrap_or(s.end),
            situation: match s.audio {
                _ if s.broken => Situation::Broken,
                Audio::Split => Situation::Ready,
                Audio::Mix => Situation::NoSplit,
                Audio::Missing => Situation::NoAudio,
            },
            duet: s.duet,
            sung: sung.contains(&path),
            record: leader.map(|r| r.score),
            record_by: leader.map(|r| r.user_name.clone()),
            key: s.key,
        }
    });
    let name = |f: &std::path::PathBuf| f.to_string_lossy().into_owned();
    Ok(Library {
        songs: cards.collect(),
        folders: folders.iter().map(name).collect(),
    })
}

/// Sem acentos nem maiúsculas.
#[flutter_rust_bridge::frb(sync)]
pub fn fold(text: String) -> String {
    koq_store::db::fold(&text)
}
