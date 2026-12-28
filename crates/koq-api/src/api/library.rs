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
    /// Nome de usuário da conta do placar online; `None` = usuário local.
    pub online: Option<String>,
    /// Id da conta no servidor.
    pub account: Option<String>,
    /// O convidado fixo: canta sem conta e fica fora de todo placar.
    pub guest: bool,
}

pub struct Singers {
    pub all: Vec<Singer>,
    pub last: Option<i64>,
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
    let mut accounts = d.db.accounts()?;
    let guest = d.db.guest_id()?;
    let all = d.db.users()?.into_iter().map(|u| {
        let (sessions, best) = stats.get(&u.id).copied().unwrap_or_default();
        Singer {
            id: u.id,
            name: u.name,
            sessions,
            best,
            account: accounts.get(&u.id).map(|a| a.id.clone()),
            online: accounts.remove(&u.id).map(|a| a.username),
            guest: guest == Some(u.id),
        }
    });
    Ok(Singers {
        all: all.collect(),
        last: d.db.last_user()?.map(|u| u.id),
    })
}

/// Cadastra um cantor; com um nome que já existe, devolve o mesmo.
pub fn add_singer(name: String) -> Result<i64, AppError> {
    Ok(data()?.db.add_user(&name)?.id)
}

/// O convidado, criado na primeira vez; `name` é o nome no idioma das telas (troca com ele).
pub fn guest_singer(name: String) -> Result<i64, AppError> {
    Ok(data()?.db.guest(&name)?.id)
}

/// Troca o nome de um usuário. Nome de outro usuário: [`super::Problem::NameTaken`].
pub fn rename_singer(id: i64, name: String) -> Result<(), AppError> {
    data()?.db.rename_user(id, &name)?;
    Ok(())
}

pub enum Situation {
    Ready,
    /// Só a música completa: a voz original não pode ser desligada.
    NoSplit,
    /// Escala de treino feita pelo programa.
    Exercise,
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
    /// Título, artista e letra como [`fold`] os deixa, para a busca.
    pub title_key: String,
    pub artist_key: String,
    pub lyrics_key: String,
    /// A letra, uma frase por linha.
    pub lyrics: String,
    /// Hash das notas: o mesmo código da música no placar online.
    pub hash: Option<String>,
    /// A pasta dela, se foi criada aqui: dá para editar as notas.
    pub created: Option<String>,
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
    let found = songs::scan(&folders);
    // Sessões de antes do placar por música ganham o hash do arquivo em que foram cantadas.
    let hashed = found
        .iter()
        .filter_map(|s| Some((&*s.txt, s.hash.as_deref()?)));
    let mut filled = data()?.db.fill_song_hashes(hashed)?;
    // Escalas de treino cantadas antes da 0.19 voltam ao placar.
    let exercises = found
        .iter()
        .filter(|s| s.exercise)
        .map(|s| (&*s.txt, s.hash.as_deref()));
    filled += data()?.db.mark_exercises(exercises)?;
    filled += data()?.db.forgive_skipped_rests()?;
    let leaders = if filled > 0 {
        data()?.db.leaders()?
    } else {
        leaders
    };
    let cards = found.into_iter().map(|s| {
        let [title_key, artist_key, lyrics_key] = s.keys;
        let path = koq_store::song_key(&s.txt).unwrap_or_default();
        let by_hash = s.hash.as_ref().and_then(|h| leaders.get(h));
        let leader = by_hash.or_else(|| leaders.get(&path));
        let seconds = s.music.as_deref().and_then(koq_media::decode::duration);
        let created = koq_create::project::Project::of_txt(&s.txt);
        let created = created.map(|d| d.to_string_lossy().into_owned());
        SongCard {
            txt: s.txt.to_string_lossy().into_owned(),
            artist: s.artist,
            title: s.title,
            seconds: seconds.unwrap_or(s.end),
            situation: match s.audio {
                _ if s.broken => Situation::Broken,
                Audio::Mix | Audio::Split if s.exercise => Situation::Exercise,
                Audio::Split => Situation::Ready,
                Audio::Mix => Situation::NoSplit,
                Audio::Missing => Situation::NoAudio,
            },
            duet: s.duet,
            sung: sung.contains(&path),
            record: leader.map(|r| r.score),
            record_by: leader.map(|r| r.user_name.clone()),
            title_key,
            artist_key,
            lyrics_key,
            lyrics: s.lyrics,
            hash: s.hash,
            created,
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
