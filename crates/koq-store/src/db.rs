//! Cantores, sessões e recordes num SQLite com as mesmas tabelas do Karaokê 1.x (`profiles.py`).

use crate::{Result, StoreError, now, song_key};
use rusqlite::{Connection, OptionalExtension, Row, params};
use std::collections::{HashMap, HashSet};
use std::path::Path;
use std::time::Duration;
use unicode_normalization::UnicodeNormalization;
use unicode_normalization::char::is_combining_mark;

pub const MAX_NAME: usize = 30;
/// Versão da conta da nota. 1 = antiga (só as notas por onde passou): não entra nos recordes.
pub const CALC: i64 = 2;
/// Cantou menos que isto das notas: é treino.
pub const PRACTICE_COVERAGE: f64 = 0.80;
const SCHEMA_VERSION: i64 = 1;

const SCHEMA: &str = "
CREATE TABLE IF NOT EXISTS users (
    id          INTEGER PRIMARY KEY,
    name        TEXT NOT NULL UNIQUE COLLATE NOCASE,
    created_at  TEXT NOT NULL,
    active      INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE IF NOT EXISTS sessions (
    id                  INTEGER PRIMARY KEY,
    user_id             INTEGER REFERENCES users(id),
    song_txt            TEXT NOT NULL,
    artist              TEXT,
    title               TEXT,
    started_at          TEXT NOT NULL,
    finished_at         TEXT,
    score_pct           REAL,
    score               INTEGER,
    ranked              INTEGER NOT NULL DEFAULT 1,
    precision           REAL,
    coverage            REAL,
    calc                INTEGER,
    completed           INTEGER NOT NULL DEFAULT 0,
    seeks               INTEGER NOT NULL DEFAULT 0,
    recording_flac      TEXT,
    recording_json      TEXT,
    recording_deleted_at TEXT,
    karaoke_version     TEXT,
    options             TEXT,
    transpose           INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS song_gains (
    user_id   INTEGER NOT NULL,
    song_txt  TEXT NOT NULL,
    db        INTEGER NOT NULL,
    PRIMARY KEY (user_id, song_txt)
);
CREATE TABLE IF NOT EXISTS song_tones (
    user_id   INTEGER NOT NULL,
    song_txt  TEXT NOT NULL,
    semitones INTEGER NOT NULL,
    PRIMARY KEY (user_id, song_txt)
);
CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT);
";
/// O que só existe aqui: versão do formato e de onde veio cada sessão importada.
const OURS: &str = "
CREATE TABLE IF NOT EXISTS schema_version (version INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS imported_sessions (
    old_id      INTEGER NOT NULL,
    started_at  TEXT NOT NULL,
    new_id      INTEGER NOT NULL,
    PRIMARY KEY (old_id, started_at)
);
CREATE INDEX IF NOT EXISTS sessions_user ON sessions(user_id, started_at);
CREATE INDEX IF NOT EXISTS sessions_song ON sessions(song_txt);
";

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct User {
    pub id: i64,
    pub name: String,
    pub active: bool,
}

/// Uma vez que alguém cantou.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Session {
    pub id: i64,
    /// `None` = sem cantor.
    pub user_id: Option<i64>,
    /// Só na leitura.
    pub user_name: Option<String>,
    pub song_txt: String,
    pub artist: String,
    pub title: String,
    /// Hora local, `2026-12-17T21:30:00`.
    pub started_at: String,
    pub finished_at: Option<String>,
    /// 0 a 10000.
    pub score: Option<i64>,
    pub precision: Option<f64>,
    pub coverage: Option<f64>,
    pub calc: i64,
    pub completed: bool,
    pub ranked: bool,
    pub seeks: i64,
    /// Semitons.
    pub transpose: i64,
    pub recording_flac: Option<String>,
    pub recording_json: Option<String>,
    pub recording_deleted_at: Option<String>,
    pub program_version: Option<String>,
}

impl Session {
    /// Cantou só um trecho da música.
    pub fn is_practice(&self) -> bool {
        self.calc == CALC && self.coverage.is_some_and(|c| c < PRACTICE_COVERAGE)
    }

    fn read(r: &Row) -> rusqlite::Result<Self> {
        Ok(Self {
            id: r.get("id")?,
            user_id: r.get("user_id")?,
            user_name: r.get("user_name")?,
            song_txt: r.get("song_txt")?,
            artist: r.get::<_, Option<String>>("artist")?.unwrap_or_default(),
            title: r.get::<_, Option<String>>("title")?.unwrap_or_default(),
            started_at: r.get("started_at")?,
            finished_at: r.get("finished_at")?,
            score: r.get("score")?,
            precision: r.get("precision")?,
            coverage: r.get("coverage")?,
            calc: r.get::<_, Option<i64>>("calc")?.unwrap_or(1),
            completed: r.get("completed")?,
            ranked: r.get("ranked")?,
            seeks: r.get("seeks")?,
            transpose: r.get("transpose")?,
            recording_flac: r.get("recording_flac")?,
            recording_json: r.get("recording_json")?,
            recording_deleted_at: r.get("recording_deleted_at")?,
            program_version: r.get("karaoke_version")?,
        })
    }
}

/// Melhor sessão de um cantor numa música.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Record {
    pub user_name: String,
    pub score: i64,
    pub transpose: i64,
    /// Última vez em que cantou a música valendo.
    pub last_at: String,
}

/// O que entra no recorde: completa, no ranking e na conta atual.
const COUNTS: &str = "s.completed = 1 AND s.ranked = 1 AND s.calc = 2 AND s.score IS NOT NULL";

pub struct Db {
    pub(crate) sql: Connection,
}

impl Db {
    pub fn open(path: &Path) -> Result<Self> {
        if let Some(dir) = path.parent() {
            std::fs::create_dir_all(dir)?;
        }
        Self::prepare(Connection::open(path)?)
    }

    fn prepare(sql: Connection) -> Result<Self> {
        sql.busy_timeout(Duration::from_secs(5))?;
        // Confere antes de mexer: um banco de um programa mais novo fica como está.
        let known = sql.table_exists(None, "schema_version")?;
        let version: Option<i64> = if known {
            sql.query_row("SELECT MAX(version) FROM schema_version", [], |r| r.get(0))?
        } else {
            None
        };
        if version.is_some_and(|v| v > SCHEMA_VERSION) {
            return Err(StoreError::NewerDatabase);
        }
        if version.is_none() {
            sql.execute_batch(&format!(
                "BEGIN; {SCHEMA} {OURS} INSERT INTO schema_version VALUES ({SCHEMA_VERSION}); COMMIT;"
            ))?;
        }
        Ok(Self { sql })
    }

    // ---------------------------------------------------------------- cantores

    /// Cantores ativos em ordem alfabética, sem diferenciar acentos.
    pub fn users(&self) -> Result<Vec<User>> {
        let mut q = self
            .sql
            .prepare("SELECT id, name, active FROM users WHERE active = 1")?;
        let mut all = q
            .query_map([], read_user)?
            .collect::<rusqlite::Result<Vec<_>>>()?;
        all.sort_by_cached_key(|u| (fold(&u.name), u.name.clone()));
        Ok(all)
    }

    pub fn find_user(&self, name: &str) -> Result<Option<User>> {
        Ok(self
            .sql
            .query_row(
                "SELECT id, name, active FROM users WHERE name = ?1",
                [clean_name(name)],
                read_user,
            )
            .optional()?)
    }

    /// Cadastra, ou traz de volta quem já existia com este nome.
    pub fn add_user(&self, name: &str) -> Result<User> {
        let name = clean_name(name);
        if name.is_empty() {
            return Err(StoreError::EmptyName);
        }
        self.sql.execute(
            "INSERT INTO users (name, created_at) VALUES (?1, ?2) \
             ON CONFLICT (name) DO UPDATE SET active = 1",
            params![name, now()],
        )?;
        self.find_user(&name)?.ok_or(StoreError::NotFound)
    }

    /// Tira o cantor da lista. Sessões, notas e gravações ficam.
    pub fn deactivate_user(&self, id: i64) -> Result<()> {
        self.sql
            .execute("UPDATE users SET active = 0 WHERE id = ?1", [id])?;
        if self.last_user()?.is_none() {
            self.set_last_user(None)?;
        }
        Ok(())
    }

    pub fn last_user(&self) -> Result<Option<User>> {
        Ok(self
            .sql
            .query_row(
                "SELECT id, name, active FROM users WHERE active = 1 AND CAST(id AS TEXT) = \
                 (SELECT value FROM settings WHERE key = 'last_user')",
                [],
                read_user,
            )
            .optional()?)
    }

    pub fn set_last_user(&self, id: Option<i64>) -> Result<()> {
        self.sql.execute(
            "INSERT OR REPLACE INTO settings (key, value) VALUES ('last_user', ?1)",
            [id.map_or(String::new(), |i| i.to_string())],
        )?;
        Ok(())
    }

    // ---------------------------------------------------------------- tom e volume por música

    /// Último tom em que o cantor cantou esta música (semitons, 0 = original).
    pub fn song_tone(&self, user: Option<i64>, song_txt: &Path) -> Result<i64> {
        let q = "SELECT semitones FROM song_tones WHERE user_id = ?1 AND song_txt = ?2";
        Ok(self.per_song(q, user, song_txt)?.clamp(-6, 6))
    }

    pub fn set_song_tone(&self, user: Option<i64>, song_txt: &Path, semitones: i64) -> Result<()> {
        self.sql.execute(
            "INSERT OR REPLACE INTO song_tones (user_id, song_txt, semitones) VALUES (?1, ?2, ?3)",
            params![
                user.unwrap_or(0),
                song_key(song_txt)?,
                semitones.clamp(-6, 6)
            ],
        )?;
        Ok(())
    }

    /// Ajuste do volume da voz gravada (dB, 0 = só o geral).
    pub fn song_gain(&self, user: Option<i64>, song_txt: &Path) -> Result<i64> {
        let q = "SELECT db FROM song_gains WHERE user_id = ?1 AND song_txt = ?2";
        self.per_song(q, user, song_txt)
    }

    pub fn set_song_gain(&self, user: Option<i64>, song_txt: &Path, db: i64) -> Result<()> {
        self.sql.execute(
            "INSERT OR REPLACE INTO song_gains (user_id, song_txt, db) VALUES (?1, ?2, ?3)",
            params![user.unwrap_or(0), song_key(song_txt)?, db],
        )?;
        Ok(())
    }

    fn per_song(&self, query: &str, user: Option<i64>, song_txt: &Path) -> Result<i64> {
        let key = params![user.unwrap_or(0), song_key(song_txt)?];
        let value = self.sql.query_row(query, key, |r| r.get(0)).optional()?;
        Ok(value.unwrap_or(0))
    }

    // ---------------------------------------------------------------- sessões

    /// Guarda uma sessão na conta atual da nota e devolve o número dela.
    pub fn add_session(&self, s: &Session) -> Result<i64> {
        let key = |p: &Option<String>| p.as_ref().map(|p| song_key(Path::new(p))).transpose();
        self.sql.execute(
            "INSERT INTO sessions (user_id, song_txt, artist, title, started_at, finished_at, \
             score_pct, score, ranked, completed, seeks, recording_flac, recording_json, \
             karaoke_version, precision, coverage, calc, transpose) \
             VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13, ?14, ?15, ?16, ?17, ?18)",
            params![
                s.user_id,
                song_key(Path::new(&s.song_txt))?,
                s.artist,
                s.title,
                s.started_at,
                s.finished_at.clone().unwrap_or_else(now),
                s.score.map(|v| v as f64 / 100.0),
                s.score,
                s.ranked,
                s.completed,
                s.seeks,
                key(&s.recording_flac)?,
                key(&s.recording_json)?,
                s.program_version,
                s.precision,
                s.coverage,
                CALC,
                s.transpose.clamp(-6, 6),
            ],
        )?;
        Ok(self.sql.last_insert_rowid())
    }

    /// As gravações foram apagadas; sessão e nota ficam. Devolve quantas sessões mudaram.
    pub fn mark_recordings_deleted<'a>(
        &self,
        flacs: impl IntoIterator<Item = &'a Path>,
    ) -> Result<usize> {
        let mut n = 0;
        for p in flacs {
            n += self.sql.execute(
                "UPDATE sessions SET recording_deleted_at = ?1 \
                 WHERE recording_flac = ?2 AND recording_deleted_at IS NULL",
                params![now(), song_key(p)?],
            )?;
        }
        Ok(n)
    }

    /// Sessões, da mais nova para a mais antiga, de todos ou de um cantor, de todas as músicas ou uma.
    pub fn history(&self, user: Option<i64>, song_txt: Option<&Path>) -> Result<Vec<Session>> {
        let song = song_txt.map(song_key).transpose()?;
        let mut q = self.sql.prepare(
            "SELECT s.*, u.name AS user_name FROM sessions s LEFT JOIN users u ON u.id = s.user_id \
             WHERE (?1 IS NULL OR s.user_id = ?1) AND (?2 IS NULL OR s.song_txt = ?2) \
             ORDER BY s.started_at DESC, s.id DESC",
        )?;
        let rows = q.query_map(params![user, song], Session::read)?;
        Ok(rows.collect::<rusqlite::Result<_>>()?)
    }

    /// Melhor nota do cantor na música.
    pub fn best(&self, user: i64, song_txt: &Path) -> Result<Option<i64>> {
        Ok(self.sql.query_row(
            &format!("SELECT MAX(score) FROM sessions s WHERE user_id = ?1 AND song_txt = ?2 AND {COUNTS}"),
            params![user, song_key(song_txt)?],
            |r| r.get(0),
        )?)
    }

    /// A melhor sessão de cada cantor na música, da maior nota para a menor.
    pub fn top(&self, song_txt: &Path, n: usize) -> Result<Vec<Record>> {
        let mut q = self.sql.prepare(&format!(
            "SELECT s.user_id, u.name, s.score, s.transpose, \
             MAX(s.started_at) OVER (PARTITION BY s.user_id) \
             FROM sessions s JOIN users u ON u.id = s.user_id \
             WHERE s.song_txt = ?1 AND {COUNTS} ORDER BY s.score DESC, s.started_at"
        ))?;
        let mut rows = q.query([song_key(song_txt)?])?;
        let (mut seen, mut out) = (HashSet::new(), Vec::new());
        while let Some(r) = rows.next()? {
            if out.len() < n && seen.insert(r.get::<_, i64>(0)?) {
                out.push(Record {
                    user_name: r.get(1)?,
                    score: r.get(2)?,
                    transpose: r.get(3)?,
                    last_at: r.get(4)?,
                });
            }
        }
        Ok(out)
    }

    /// O primeiro lugar de cada música: chave de [`song_key`] e recorde.
    pub fn leaders(&self) -> Result<HashMap<String, Record>> {
        let mut q = self.sql.prepare(&format!(
            "SELECT s.song_txt, u.name, s.score, s.transpose, s.started_at \
             FROM sessions s JOIN users u ON u.id = s.user_id \
             WHERE {COUNTS} ORDER BY s.score DESC, s.started_at"
        ))?;
        let mut rows = q.query([])?;
        let mut out = HashMap::new();
        while let Some(r) = rows.next()? {
            let record = Record {
                user_name: r.get(1)?,
                score: r.get(2)?,
                transpose: r.get(3)?,
                last_at: r.get(4)?,
            };
            out.entry(r.get(0)?).or_insert(record);
        }
        Ok(out)
    }
}

/// Deixa um banco do 1.x, de qualquer versão, com as colunas atuais. Só numa CÓPIA.
pub(crate) fn upgrade_old(sql: &Connection) -> Result<()> {
    sql.execute_batch(SCHEMA)?;
    let columns: HashSet<String> = sql
        .prepare("SELECT name FROM pragma_table_info('sessions')")?
        .query_map([], |r| r.get(0))?
        .collect::<rusqlite::Result<_>>()?;
    for (name, kind) in [
        ("score", "INTEGER"),
        ("ranked", "INTEGER NOT NULL DEFAULT 1"),
        ("precision", "REAL"),
        ("coverage", "REAL"),
        ("calc", "INTEGER"),
        ("transpose", "INTEGER NOT NULL DEFAULT 0"),
    ] {
        if !columns.contains(name) {
            sql.execute_batch(&format!("ALTER TABLE sessions ADD COLUMN {name} {kind}"))?;
        }
    }
    sql.execute_batch(
        "UPDATE sessions SET score = CAST(ROUND(score_pct * 100) AS INTEGER) \
         WHERE score IS NULL AND score_pct IS NOT NULL; \
         UPDATE sessions SET calc = 1 WHERE calc IS NULL;",
    )?;
    Ok(())
}

fn read_user(r: &Row) -> rusqlite::Result<User> {
    Ok(User {
        id: r.get(0)?,
        name: r.get(1)?,
        active: r.get(2)?,
    })
}

/// Espaços a mais fora e no máximo 30 letras.
fn clean_name(name: &str) -> String {
    let words: Vec<&str> = name.split_whitespace().collect();
    words.join(" ").chars().take(MAX_NAME).collect()
}

/// Minúsculas e sem acentos: para ordenar e buscar como no dicionário.
pub fn fold(text: &str) -> String {
    text.nfkd()
        .filter(|c| !is_combining_mark(*c))
        .collect::<String>()
        .to_lowercase()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn db() -> Db {
        Db::prepare(Connection::open_in_memory().unwrap()).unwrap()
    }

    fn session(user: &User, song: &str, at: &str, score: i64) -> Session {
        Session {
            user_id: Some(user.id),
            song_txt: song.into(),
            title: "Título".into(),
            started_at: at.into(),
            score: Some(score),
            precision: Some(0.5),
            coverage: Some(1.0),
            completed: true,
            ranked: true,
            ..Session::default()
        }
    }

    #[test]
    fn singers_come_and_go() {
        let db = db();
        assert!(matches!(db.add_user("  "), Err(StoreError::EmptyName)));
        let zoe = db.add_user("  Zoé   Silva ").unwrap();
        assert_eq!(zoe.name, "Zoé Silva");
        db.add_user("Bia").unwrap();
        db.add_user("Álvaro").unwrap();
        let names =
            |db: &Db| -> Vec<String> { db.users().unwrap().into_iter().map(|u| u.name).collect() };
        assert_eq!(names(&db), ["Álvaro", "Bia", "Zoé Silva"]);
        db.set_last_user(Some(zoe.id)).unwrap();
        assert_eq!(db.last_user().unwrap(), Some(zoe.clone()));
        db.deactivate_user(zoe.id).unwrap();
        assert_eq!(names(&db).len(), 2);
        // Voltou: é o mesmo cantor, mas não é mais o último.
        assert_eq!(db.add_user("ZOé silva").unwrap(), zoe);
        assert_eq!(db.last_user().unwrap(), None);
        let long = db.add_user(&"á".repeat(40)).unwrap();
        assert_eq!(long.name.chars().count(), MAX_NAME);
    }

    #[test]
    fn only_complete_ranked_sessions_make_records() {
        let db = db();
        let (a, b) = (db.add_user("A").unwrap(), db.add_user("B").unwrap());
        let song = Path::new("C:/Músicas/Teste.txt");
        let add = |u: &User, at: &str, score, f: &dyn Fn(&mut Session)| {
            let mut s = session(u, "C:/Músicas/Teste.txt", at, score);
            f(&mut s);
            db.add_session(&s).unwrap()
        };
        add(&a, "2026-12-01T10:00:00", 7000, &|_| {});
        add(&a, "2026-12-05T10:00:00", 6000, &|_| {});
        add(&b, "2026-12-02T10:00:00", 8000, &|s| s.transpose = -2);
        add(&b, "2026-12-03T10:00:00", 9000, &|s| s.completed = false);
        add(&b, "2026-12-04T10:00:00", 9500, &|s| s.ranked = false);
        let old = add(&a, "2026-11-01T10:00:00", 9900, &|_| {});
        db.sql
            .execute("UPDATE sessions SET calc = 1 WHERE id = ?1", [old])
            .unwrap();
        assert_eq!(db.best(a.id, song).unwrap(), Some(7000));
        assert_eq!(db.best(a.id, Path::new("outra.txt")).unwrap(), None);
        let top = db.top(song, 5).unwrap();
        assert_eq!((&*top[0].user_name, top[0].transpose), ("B", -2));
        assert_eq!(
            (top[1].score, &*top[1].last_at),
            (7000, "2026-12-05T10:00:00")
        );
        assert_eq!(db.top(song, 1).unwrap().len(), 1);
        let leaders = db.leaders().unwrap();
        assert_eq!(leaders[&song_key(song).unwrap()].score, 8000);
        let all = db.history(None, Some(song)).unwrap();
        assert_eq!((all.len(), all[0].score), (6, Some(6000)));
        assert_eq!(db.history(Some(b.id), None).unwrap().len(), 3);
    }

    #[test]
    fn tone_gain_and_deleted_recordings() {
        let db = db();
        let a = db.add_user("A").unwrap();
        let song = Path::new("x/Teste.txt");
        db.set_song_tone(Some(a.id), song, -9).unwrap();
        db.set_song_gain(None, song, 4).unwrap();
        assert_eq!(db.song_tone(Some(a.id), song).unwrap(), -6);
        assert_eq!(db.song_tone(None, song).unwrap(), 0);
        assert_eq!(db.song_gain(None, song).unwrap(), 4);
        let mut s = session(&a, "x/Teste.txt", "2026-12-01T10:00:00", 1);
        s.recording_flac = Some("x/Voz.flac".into());
        s.coverage = Some(0.5);
        db.add_session(&s).unwrap();
        let gone = [Path::new("x/Voz.flac")];
        assert_eq!(db.mark_recordings_deleted(gone).unwrap(), 1);
        assert_eq!(db.mark_recordings_deleted(gone).unwrap(), 0);
        let s = &db.history(None, None).unwrap()[0];
        assert!(s.recording_deleted_at.is_some() && s.is_practice());
    }

    #[test]
    fn refuses_a_database_from_the_future() {
        let sql = Connection::open_in_memory().unwrap();
        sql.execute_batch(
            "CREATE TABLE schema_version (version); INSERT INTO schema_version VALUES (99);",
        )
        .unwrap();
        assert!(matches!(Db::prepare(sql), Err(StoreError::NewerDatabase)));
    }
}
