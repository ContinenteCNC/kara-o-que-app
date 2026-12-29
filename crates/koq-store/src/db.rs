//! Cantores, sessões e recordes num SQLite com as mesmas tabelas do Karaokê 1.x (`profiles.py`).

use crate::recordings::Recording;
use crate::{Result, StoreError, now, song_key};
use koq_core::momentum::{Momentum, Rules};
use rusqlite::{Connection, OptionalExtension, Row, params};
use std::collections::{HashMap, HashSet};
use std::path::Path;
use std::time::Duration;
use unicode_normalization::UnicodeNormalization;
use unicode_normalization::char::is_combining_mark;

pub const MAX_NAME: usize = 30;
/// Versão da conta da nota; só a de hoje entra nos recordes. 1 = só as notas por onde passou; 2 = voz medida pelo YIN
/// (até a 0.31); 3 = pelo SwiftF0.
pub const CALC: i64 = 3;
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
/// Desde a 0.11: o placar é por música (hash das notas), não por arquivo, e cada sessão guarda o resumo
/// que o ranking online vai receber. Só colunas novas, que um programa anterior ignora: o banco continua
/// na versão 1 e abre nos dois.
const BOARD: &str = "
ALTER TABLE sessions ADD COLUMN song_hash TEXT;
ALTER TABLE sessions ADD COLUMN summary TEXT;
CREATE INDEX IF NOT EXISTS sessions_hash ON sessions(song_hash);
";
/// Ranking online: a conta ligada a cada cantor e a fila de envio. Também só colunas novas.
const ONLINE: &str = "
ALTER TABLE users ADD COLUMN account TEXT;
ALTER TABLE users ADD COLUMN account_name TEXT;
ALTER TABLE sessions ADD COLUMN upload TEXT;
ALTER TABLE sessions ADD COLUMN upload_note TEXT;
CREATE INDEX IF NOT EXISTS sessions_upload ON sessions(upload) WHERE upload = 'pending';
";

/// Andamento (% do original) em que cantou, desde a 0.12. Também só uma coluna nova: sem valor = 100.
const SPEED: &str = "
ALTER TABLE sessions ADD COLUMN speed INTEGER;
";

/// Escala de treino, desde a 0.19: vale nos placares como qualquer música (pedido do dono). Sem valor =
/// sessão de antes, ainda não conferida (ver [`Db::mark_exercises`]).
const EXERCISE: &str = "
ALTER TABLE sessions ADD COLUMN exercise INTEGER;
";

/// A pessoa autorizou mandar a voz junto da nota (1), desde a 0.20. Sem isto, a nota não vai ao placar mundial.
const SHARED: &str = "
ALTER TABLE sessions ADD COLUMN shared INTEGER;
";

/// Onde a sessão está na fila do ranking online. Sem valor = não vai.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Upload {
    Pending,
    Sent,
    /// O servidor recusou ou a música sumiu: não tenta de novo. O motivo fica em `upload_note`.
    Refused,
}

impl Upload {
    fn code(self) -> &'static str {
        match self {
            Self::Pending => "pending",
            Self::Sent => "sent",
            Self::Refused => "refused",
        }
    }

    fn read(code: Option<String>) -> Option<Self> {
        match code.as_deref()? {
            "pending" => Some(Self::Pending),
            "sent" => Some(Self::Sent),
            "refused" => Some(Self::Refused),
            _ => None,
        }
    }
}

/// Conta do ranking online ligada a um cantor: id do Supabase e nome de usuário.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Account {
    pub id: String,
    pub username: String,
}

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
    /// Só os pulos que tiram do placar: para trás ou por cima de uma nota ([`koq_core::ultrastar::Song::only_rests`]).
    pub seeks: i64,
    /// Semitons.
    pub transpose: i64,
    /// % do andamento original; `None` = original.
    pub speed: Option<i64>,
    pub recording_flac: Option<String>,
    pub recording_json: Option<String>,
    pub recording_deleted_at: Option<String>,
    pub program_version: Option<String>,
    /// [`koq_core::summary::song_hash`] da música. `None` = sessão de antes da 0.11 que ainda não foi
    /// ligada à música (ver [`Db::fill_song_hashes`]).
    pub song_hash: Option<String>,
    /// JSON de [`crate::summary::to_json`].
    pub summary: Option<String>,
    pub upload: Option<Upload>,
    /// Número da nota no servidor, se foi enviada.
    pub remote: Option<i64>,
    /// Outros podem ouvir esta sessão pelo placar mundial.
    pub shared: bool,
    /// Escala de treino ([`koq_core::scale::is_exercise`]); vale nos placares.
    pub exercise: bool,
}

impl Session {
    /// Cantou só um trecho da música.
    pub fn is_practice(&self) -> bool {
        self.calc == CALC && self.coverage.is_some_and(|c| c < PRACTICE_COVERAGE)
    }

    /// Pode ir para o ranking online: a conta de hoje, completa, no placar, sem pulos, não é treino e tem o
    /// resumo que o servidor confere. Falta ainda o cantor ter conta e a música não ter mudado.
    pub fn can_upload(&self) -> bool {
        self.counts_online() && self.song_hash.is_some() && self.summary.is_some()
    }

    /// Valeria para o ranking online: a conta de hoje, completa, no placar, sem pulos, no tom e andamento
    /// originais e não é treino. Sem
    /// o resumo (sessões de antes da 0.11), mesmo assim não dá para enviar.
    pub fn counts_online(&self) -> bool {
        self.calc == CALC
            && self.score.is_some()
            && self.completed
            && self.ranked
            && self.seeks == 0
            && self.transpose == 0
            && self.speed.is_none_or(|s| s == 100)
            && self.coverage.is_some_and(|c| c >= PRACTICE_COVERAGE)
    }

    /// A nota saiu das regras de hoje. A tolerância passou de ±0,75 para ±0,5 na 0.8.4 sem mudar o `calc`, e uma nota
    /// de antes sai ~20% maior; o resumo a guarda desde a 0.11, e antes dele vale a versão do programa.
    pub fn same_rules(&self) -> bool {
        if self.calc != CALC {
            return false;
        }
        if let Some(s) = self.summary.as_deref().and_then(crate::summary::from_json) {
            return s.tolerance == koq_core::score::TOLERANCE;
        }
        let version = self.program_version.as_deref().unwrap_or_default();
        let mut parts = version.split('.').map(|p| p.parse::<u32>().ok());
        let mut part = || parts.next().flatten();
        // 1.x em diante, sem resumo: o Karaokê em Python.
        matches!((part(), part(), part()), (Some(0), Some(b), Some(c)) if (b, c) >= (8, 4))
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
            speed: r.get::<_, Option<i64>>("speed")?.filter(|s| *s != 100),
            recording_flac: r.get("recording_flac")?,
            recording_json: r.get("recording_json")?,
            recording_deleted_at: r.get("recording_deleted_at")?,
            program_version: r.get("karaoke_version")?,
            song_hash: r.get("song_hash")?,
            summary: r.get("summary")?,
            upload: Upload::read(r.get("upload")?),
            remote: match Upload::read(r.get("upload")?) {
                Some(Upload::Sent) => r
                    .get::<_, Option<String>>("upload_note")?
                    .and_then(|n| n.parse().ok()),
                _ => None,
            },
            shared: r.get::<_, Option<bool>>("shared")?.unwrap_or(false),
            exercise: r.get::<_, Option<bool>>("exercise")?.unwrap_or(false),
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

/// No tom e no andamento originais (pedido do dono, 0.12.1): mais grave, mais agudo, mais lento ou mais
/// rápido fica só no histórico. Vale também para as sessões de antes, que continuam no histórico.
const ORIGINAL: &str = "s.transpose = 0 AND COALESCE(s.speed, 100) = 100";
/// O que entra no recorde: completa, no ranking, na conta atual e no tom e andamento originais.
/// O convidado nunca entra (pedido do dono, 0.16): nem nas sessões antigas dele.
const COUNTS: &str = "s.completed = 1 AND s.ranked = 1 AND s.calc = 3 AND s.score IS NOT NULL \
    AND s.transpose = 0 AND COALESCE(s.speed, 100) = 100 \
    AND COALESCE(s.user_id, 0) NOT IN \
        (SELECT CAST(value AS INTEGER) FROM settings WHERE key = 'guest_user')";
const NOT_GUEST: &str = "COALESCE(s.user_id, 0) NOT IN \
    (SELECT CAST(value AS INTEGER) FROM settings WHERE key = 'guest_user')";
/// A música `?1` (hash, pode ser NULL) que está no arquivo `?2`. Com hash, vale toda sessão com o mesmo
/// hash, de qualquer pasta, e as antigas deste arquivo ainda sem hash.
const SONG: &str = "((?1 IS NOT NULL AND s.song_hash = ?1) \
    OR (s.song_txt = ?2 AND (?1 IS NULL OR s.song_hash IS NULL)))";

/// Uma música no placar: o arquivo e o hash das notas, se deu para ler.
#[derive(Clone, Copy, Debug)]
pub struct SongRef<'a> {
    pub txt: &'a Path,
    pub hash: Option<&'a str>,
}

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
        if !sql.column_exists(None, "sessions", "song_hash")? {
            sql.execute_batch(&format!("BEGIN; {BOARD} COMMIT;"))?;
        }
        if !sql.column_exists(None, "sessions", "upload")? {
            sql.execute_batch(&format!("BEGIN; {ONLINE} COMMIT;"))?;
        }
        if !sql.column_exists(None, "sessions", "speed")? {
            sql.execute_batch(&format!("BEGIN; {SPEED} COMMIT;"))?;
        }
        if !sql.column_exists(None, "sessions", "exercise")? {
            sql.execute_batch(&format!("BEGIN; {EXERCISE} COMMIT;"))?;
        }
        if !sql.column_exists(None, "sessions", "shared")? {
            sql.execute_batch(&format!("BEGIN; {SHARED} COMMIT;"))?;
        }
        let db = Self { sql };
        db.unify_names()?;
        Ok(db)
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

    /// Troca o nome. Nome de outro usuário ativo: [`StoreError::NameTaken`]; de um apagado, ele cede
    /// o nome (ganha um número).
    pub fn rename_user(&self, id: i64, name: &str) -> Result<User> {
        let name = clean_name(name);
        if name.is_empty() {
            return Err(StoreError::EmptyName);
        }
        let tx = self.sql.unchecked_transaction()?;
        self.free_name(id, &name)?;
        let n = tx.execute(
            "UPDATE users SET name = ?2 WHERE id = ?1",
            params![id, name],
        )?;
        if n == 0 {
            return Err(StoreError::NotFound);
        }
        tx.commit()?;
        self.find_user(&name)?.ok_or(StoreError::NotFound)
    }

    /// Deixa `name` livre para `id`: um usuário apagado com esse nome ganha um número; um ativo
    /// impede ([`StoreError::NameTaken`]).
    fn free_name(&self, id: i64, name: &str) -> Result<()> {
        let other: Option<(i64, bool)> = self
            .sql
            .query_row(
                "SELECT id, active FROM users WHERE name = ?1 COLLATE NOCASE AND id <> ?2",
                params![name, id],
                |r| Ok((r.get(0)?, r.get(1)?)),
            )
            .optional()?;
        let Some((other, active)) = other else {
            return Ok(());
        };
        if active {
            return Err(StoreError::NameTaken);
        }
        self.give_way(other, name)
    }

    /// `id` deixa o nome `name` e passa a `name (2)`, `name (3)`... o primeiro livre.
    fn give_way(&self, id: i64, name: &str) -> Result<()> {
        for n in 2.. {
            let spare = format!("{name} ({n})");
            if self.find_user(&spare)?.is_none() {
                self.sql.execute(
                    "UPDATE users SET name = ?2 WHERE id = ?1",
                    params![id, spare],
                )?;
                break;
            }
        }
        Ok(())
    }

    /// Usuário com conta tem um nome só: o de usuário do placar online (desde a 0.11.6). Quem ainda
    /// tem o nome antigo e não briga com outro ativo passa a usar o da conta.
    fn unify_names(&self) -> Result<()> {
        let mut q = self.sql.prepare(
            "SELECT id, account_name FROM users
             WHERE account IS NOT NULL AND account_name IS NOT NULL AND name <> account_name",
        )?;
        let pending = q
            .query_map([], |r| Ok((r.get::<_, i64>(0)?, r.get::<_, String>(1)?)))?
            .collect::<rusqlite::Result<Vec<_>>>()?;
        drop(q);
        for (id, name) in pending {
            match self.rename_user(id, &name) {
                Ok(_) | Err(StoreError::NameTaken) => {}
                Err(e) => return Err(e),
            }
        }
        Ok(())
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

    // ---------------------------------------------------------------- ranking online

    /// Liga o usuário a uma conta (`None` desliga). Uma conta fica ligada a um só usuário: quem a tinha a
    /// perde. Ao ligar, o nome passa a ser o de usuário da conta; se outro usuário ativo já o usa,
    /// [`StoreError::NameTaken`] e nada muda. Quem saiu da lista e entra de novo na conta volta a ela.
    pub fn link_account(&self, user: i64, account: Option<&Account>) -> Result<()> {
        let tx = self.sql.unchecked_transaction()?;
        if let Some(a) = account {
            // Quem tinha a conta e o nome dela cede o nome: a conta muda de usuário.
            if let Some(h) = self.user_of_account(&a.id)?
                && h.id != user
                && h.name.eq_ignore_ascii_case(&clean_name(&a.username))
            {
                self.give_way(h.id, &h.name)?;
            }
            self.free_name(user, &a.username)?;
            tx.execute(
                "UPDATE users SET name = ?2 WHERE id = ?1",
                params![user, clean_name(&a.username)],
            )?;
            tx.execute(
                "UPDATE users SET account = NULL, account_name = NULL WHERE account = ?1",
                [&a.id],
            )?;
        }
        let n = tx.execute(
            "UPDATE users SET account = ?2, account_name = ?3, \
             active = CASE WHEN ?2 IS NULL THEN active ELSE 1 END WHERE id = ?1",
            params![user, account.map(|a| &a.id), account.map(|a| &a.username)],
        )?;
        if n == 0 {
            return Err(StoreError::NotFound);
        }
        // O que esperava na fila de quem saiu da conta não vai mais.
        tx.execute(
            "UPDATE sessions SET upload = NULL WHERE upload = 'pending' AND user_id NOT IN \
             (SELECT id FROM users WHERE account IS NOT NULL)",
            [],
        )?;
        tx.commit()?;
        Ok(())
    }

    pub fn account(&self, user: Option<i64>) -> Result<Option<Account>> {
        let found = self
            .sql
            .query_row(
                "SELECT account, account_name FROM users WHERE id = ?1 AND account IS NOT NULL",
                [user],
                |r| {
                    Ok(Account {
                        id: r.get(0)?,
                        username: r.get::<_, Option<String>>(1)?.unwrap_or_default(),
                    })
                },
            )
            .optional()?;
        Ok(found)
    }

    /// O cantor ligado à conta, se houver.
    pub fn user_of_account(&self, account: &str) -> Result<Option<User>> {
        Ok(self
            .sql
            .query_row(
                "SELECT id, name, active FROM users WHERE account = ?1",
                [account],
                read_user,
            )
            .optional()?)
    }

    /// Sessões esperando envio da conta, da mais antiga para a mais nova.
    pub fn pending_uploads(&self, account: &str) -> Result<Vec<Session>> {
        // Não saem mais: em outro tom (na fila desde antes da 0.12.1) ou com a nota do YIN (antes da 0.32).
        let mut q = self.sql.prepare(&format!(
            "SELECT s.*, u.name AS user_name FROM sessions s JOIN users u ON u.id = s.user_id \
             WHERE s.upload = 'pending' AND s.calc = {CALC} AND s.shared = 1 AND u.account = ?1 AND {ORIGINAL} \
             ORDER BY s.started_at, s.id"
        ))?;
        let rows = q.query_map([account], Session::read)?;
        Ok(rows.collect::<rusqlite::Result<_>>()?)
    }

    /// Uma sessão pelo número.
    pub fn session(&self, id: i64) -> Result<Option<Session>> {
        Ok(self
            .sql
            .query_row(
                "SELECT s.*, u.name AS user_name FROM sessions s LEFT JOIN users u ON u.id = s.user_id \
                 WHERE s.id = ?1",
                [id],
                Session::read,
            )
            .optional()?)
    }

    /// O hash da música de uma gravação, pela sessão dela.
    pub fn hash_of_recording(&self, json: &str) -> Result<Option<String>> {
        let found: Option<Option<String>> = self
            .sql
            .query_row(
                "SELECT song_hash FROM sessions WHERE recording_json = ?1",
                [json],
                |r| r.get(0),
            )
            .optional()?;
        Ok(found.flatten())
    }

    /// Cantores ligados a uma conta do ranking online.
    pub fn linked_users(&self) -> Result<Vec<i64>> {
        let mut q = self
            .sql
            .prepare("SELECT id FROM users WHERE account IS NOT NULL")?;
        let rows = q.query_map([], |r| r.get(0))?;
        Ok(rows.collect::<rusqlite::Result<_>>()?)
    }

    /// As contas ligadas, por usuário.
    pub fn accounts(&self) -> Result<std::collections::HashMap<i64, Account>> {
        let mut q = self
            .sql
            .prepare("SELECT id, account, account_name FROM users WHERE account IS NOT NULL")?;
        let rows = q.query_map([], |r| {
            Ok((
                r.get::<_, i64>(0)?,
                Account {
                    id: r.get(1)?,
                    username: r.get::<_, Option<String>>(2)?.unwrap_or_default(),
                },
            ))
        })?;
        Ok(rows.collect::<rusqlite::Result<_>>()?)
    }

    /// Nomes de usuário das contas ligadas a algum cantor deste PC, para destacar no placar online.
    pub fn account_names(&self) -> Result<Vec<String>> {
        let mut q = self.sql.prepare(
            "SELECT account_name FROM users WHERE account IS NOT NULL AND account_name IS NOT NULL
             ORDER BY account_name",
        )?;
        let rows = q.query_map([], |r| r.get(0))?;
        Ok(rows.collect::<rusqlite::Result<_>>()?)
    }

    pub fn set_upload(&self, session: i64, state: Upload, note: Option<&str>) -> Result<()> {
        self.sql.execute(
            "UPDATE sessions SET upload = ?2, upload_note = ?3 WHERE id = ?1",
            params![session, state.code(), note],
        )?;
        Ok(())
    }

    /// A pessoa autorizou mandar a nota com a voz (`shared`): entra na fila.
    pub fn queue_upload(&self, session: i64) -> Result<()> {
        self.sql.execute(
            "UPDATE sessions SET upload = 'pending', upload_note = NULL, shared = 1 WHERE id = ?1",
            [session],
        )?;
        Ok(())
    }

    /// Não está mais na fila nem no placar mundial: pode ser enviada de novo.
    pub fn clear_upload(&self, session: i64) -> Result<()> {
        self.sql.execute(
            "UPDATE sessions SET upload = NULL, upload_note = NULL, shared = 0 WHERE id = ?1",
            [session],
        )?;
        Ok(())
    }

    /// O servidor tirou estas notas (números de lá): um recorde novo tomou o lugar delas.
    pub fn clear_remote(&self, remote: &[i64]) -> Result<()> {
        for id in remote {
            self.sql.execute(
                "UPDATE sessions SET upload = NULL, upload_note = NULL, shared = 0 \
                 WHERE upload = 'sent' AND upload_note = ?1",
                [id.to_string()],
            )?;
        }
        Ok(())
    }

    /// Mandar sozinho as notas com a voz, em todas as contas deste PC. Até a 0.27 era uma escolha por conta
    /// (`auto_voice:<conta>`): na primeira leitura, só começa ligado se TODAS as contas ligadas já tinham autorizado.
    pub fn auto_voice(&self) -> Result<bool> {
        if let Some(on) = self.flag("auto_voice")? {
            return Ok(on);
        }
        let accounts = self.accounts()?;
        let mut on = !accounts.is_empty();
        for a in accounts.values() {
            on &= self.flag(&format!("auto_voice:{}", a.id))? == Some(true);
        }
        self.set_auto_voice(on)?;
        Ok(on)
    }

    pub fn set_auto_voice(&self, on: bool) -> Result<()> {
        self.set_flag("auto_voice", on)
    }

    /// "Não perguntar de novo" ao enviar pelo resultado, por conta (a voz é de cada pessoa): mandar a nota com a voz, e
    /// as notas com a letra das músicas criadas aqui (`None` = ainda não respondeu).
    pub fn sharing(&self, account: &str) -> Result<(bool, Option<bool>)> {
        let voice = self.flag(&format!("share_voice:{account}"))?;
        Ok((
            voice == Some(true),
            self.flag(&format!("share_txt:{account}"))?,
        ))
    }

    pub fn set_sharing(&self, account: &str, voice: bool, txt: Option<bool>) -> Result<()> {
        self.set_flag(&format!("share_voice:{account}"), voice)?;
        let key = format!("share_txt:{account}");
        match txt {
            Some(on) => self.set_flag(&key, on),
            None => {
                self.sql
                    .execute("DELETE FROM settings WHERE key = ?1", [key])?;
                Ok(())
            }
        }
    }

    fn flag(&self, key: &str) -> Result<Option<bool>> {
        let value: Option<String> = self
            .sql
            .query_row("SELECT value FROM settings WHERE key = ?1", [key], |r| {
                r.get(0)
            })
            .optional()?;
        Ok(value.map(|v| v == "1"))
    }

    fn set_flag(&self, key: &str, on: bool) -> Result<()> {
        self.sql.execute(
            "INSERT OR REPLACE INTO settings (key, value) VALUES (?1, ?2)",
            params![key, if on { "1" } else { "0" }],
        )?;
        Ok(())
    }

    // ---------------------------------------------------------------- convidado

    /// O cantor fixo "Convidado", para cantar sem conta: fica só no histórico, nunca em placar nenhum
    /// (ver [`COUNTS`]). O id fica em `settings` (`guest_user`), sem mudar o formato do banco. Criado
    /// na primeira vez, com `name`; depois só troca para o nome do idioma atual (se não for de outro).
    pub fn guest(&self, name: &str) -> Result<User> {
        let name = clean_name(name);
        if name.is_empty() {
            return Err(StoreError::EmptyName);
        }
        if let Some(id) = self.guest_id()? {
            self.sql
                .execute("UPDATE users SET active = 1 WHERE id = ?1", [id])?;
            match self.rename_user(id, &name) {
                Ok(u) => return Ok(u),
                Err(StoreError::NameTaken) => return self.user(id)?.ok_or(StoreError::NotFound),
                Err(StoreError::NotFound) => {}
                Err(e) => return Err(e),
            }
        }
        // Um cantor de verdade já com esse nome continua com ele: o convidado ganha um número.
        let mut chosen = name.clone();
        for n in 2.. {
            match self.find_user(&chosen)? {
                None => break,
                Some(u) if !u.active => {
                    self.give_way(u.id, &chosen)?;
                    break;
                }
                Some(_) => chosen = format!("{name} ({n})"),
            }
        }
        self.sql.execute(
            "INSERT INTO users (name, created_at) VALUES (?1, ?2)",
            params![chosen, now()],
        )?;
        let id = self.sql.last_insert_rowid();
        self.sql.execute(
            "INSERT OR REPLACE INTO settings (key, value) VALUES ('guest_user', ?1)",
            [id.to_string()],
        )?;
        self.user(id)?.ok_or(StoreError::NotFound)
    }

    /// O id do convidado, se já foi criado.
    pub fn guest_id(&self) -> Result<Option<i64>> {
        let v: Option<String> = self
            .sql
            .query_row(
                "SELECT value FROM settings WHERE key = 'guest_user'",
                [],
                |r| r.get(0),
            )
            .optional()?;
        Ok(v.and_then(|v| v.parse().ok()))
    }

    fn user(&self, id: i64) -> Result<Option<User>> {
        Ok(self
            .sql
            .query_row(
                "SELECT id, name, active FROM users WHERE id = ?1",
                [id],
                read_user,
            )
            .optional()?)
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
             karaoke_version, precision, coverage, calc, transpose, song_hash, summary, upload, speed, \
             exercise, shared) \
             VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13, ?14, ?15, ?16, ?17, ?18, \
             ?19, ?20, ?21, ?22, ?23, ?24)",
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
                s.song_hash,
                s.summary,
                s.upload.map(Upload::code),
                s.speed.filter(|s| *s != 100),
                s.exercise,
                s.shared,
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

    /// Todas as sessões de uma música com nota e com usuário, da mais antiga para a mais nova: a evolução de cada um.
    /// O convidado fica de fora, porque pode ser qualquer pessoa.
    pub fn progress(&self, song: SongRef) -> Result<Vec<Session>> {
        let mut q = self.sql.prepare(&format!(
            "SELECT s.*, u.name AS user_name FROM sessions s JOIN users u ON u.id = s.user_id \
             WHERE {SONG} AND s.score IS NOT NULL AND {NOT_GUEST} ORDER BY s.started_at, s.id"
        ))?;
        let rows = q.query_map(params![song.hash, song_key(song.txt)?], Session::read)?;
        Ok(rows.collect::<rusqlite::Result<_>>()?)
    }

    /// Liga as sessões antigas (sem hash) de cada arquivo à música que ele tem hoje. Devolve quantas mudaram.
    pub fn fill_song_hashes<'a>(
        &self,
        songs: impl IntoIterator<Item = (&'a Path, &'a str)>,
    ) -> Result<usize> {
        let tx = self.sql.unchecked_transaction()?;
        let mut n = 0;
        {
            let mut q = tx.prepare(
                "UPDATE sessions SET song_hash = ?1 WHERE song_txt = ?2 AND song_hash IS NULL",
            )?;
            for (txt, hash) in songs {
                n += q.execute(params![hash, song_key(txt)?])?;
            }
        }
        tx.commit()?;
        Ok(n)
    }

    /// Sessões de antes da 0.19 nas escalas de treino `songs` (arquivo e hash, se houver): ficam marcadas
    /// como escala e, até ali salvas sempre fora do placar, voltam ao placar quando não tiveram
    /// pulos (o que a tela de resultado teria salvo). Devolve quantas mudaram.
    pub fn mark_exercises<'a>(
        &self,
        songs: impl IntoIterator<Item = (&'a Path, Option<&'a str>)>,
    ) -> Result<usize> {
        let tx = self.sql.unchecked_transaction()?;
        let mut n = 0;
        {
            let mut q = tx.prepare(
                "UPDATE sessions SET exercise = 1, ranked = (seeks = 0) \
                 WHERE exercise IS NULL AND (song_txt = ?2 OR (?1 IS NOT NULL AND song_hash = ?1))",
            )?;
            for (txt, hash) in songs {
                n += q.execute(params![hash, song_key(txt)?])?;
            }
        }
        tx.commit()?;
        Ok(n)
    }

    /// Até a 0.32 todo pulo tirava a sessão do placar mundial e, na 0.33.0, toda volta. Nas guardadas para o placar, os trechos da gravação dizem
    /// se os pulos só passaram por partes sem nota: essas passam a valer, como as de hoje. Devolve quantas mudaram.
    pub fn forgive_skipped_rests(&self) -> Result<usize> {
        let mut q = self.sql.prepare(
            "SELECT id, recording_json, summary, karaoke_version FROM sessions WHERE seeks > 0 AND ranked = 1 \
             AND completed = 1 AND calc = ?1 AND recording_json IS NOT NULL \
             AND (karaoke_version LIKE '0.32.%' OR karaoke_version = '0.33.0')",
        )?;
        let rows = q.query_map([CALC], |r| Ok((r.get(0)?, r.get(1)?, r.get(2)?, r.get(3)?)))?;
        let rows: Vec<(i64, String, Option<String>, String)> =
            rows.collect::<rusqlite::Result<_>>()?;
        let mut n = 0;
        for (id, json, summary, version) in rows {
            let recording = Recording::open(Path::new(&json)).ok();
            let Some(skipped) = recording.and_then(|r| r.meta.rests_skipped()) else {
                continue;
            };
            // O tempo é conferido contra a música inteira, como se o trecho pulado tivesse tocado. A 0.33.0 já o somava.
            let skipped = if version == "0.33.0" { 0.0 } else { skipped };
            let summary = summary.map(|text| match crate::summary::from_json(&text) {
                Some(mut s) => {
                    s.elapsed_s += skipped;
                    crate::summary::to_json(&s)
                }
                None => text,
            });
            n += self.sql.execute(
                "UPDATE sessions SET seeks = 0, summary = ?1 WHERE id = ?2",
                params![summary, id],
            )?;
        }
        Ok(n)
    }

    /// Melhor nota do cantor na música.
    pub fn best(&self, user: i64, song: SongRef) -> Result<Option<i64>> {
        Ok(self.sql.query_row(
            &format!(
                "SELECT MAX(score) FROM sessions s WHERE user_id = ?3 AND {SONG} AND {COUNTS}"
            ),
            params![song.hash, song_key(song.txt)?, user],
            |r| r.get(0),
        )?)
    }

    /// O maior embalo do cantor nas sessões da música que valem no placar, recontado pelo resumo de cada uma com os
    /// mesmos critérios, qualquer que tenha sido a dificuldade.
    pub fn best_momentum(&self, user: i64, song: SongRef, rules: &Rules) -> Result<Option<u32>> {
        let mut q = self.sql.prepare(&format!(
            "SELECT s.summary FROM sessions s WHERE s.user_id = ?3 AND s.summary IS NOT NULL \
             AND {SONG} AND {COUNTS}"
        ))?;
        let rows = q.query_map(params![song.hash, song_key(song.txt)?, user], |r| {
            r.get::<_, String>(0)
        })?;
        let mut best = None;
        for text in rows {
            if let Some(s) = crate::summary::from_json(&text?) {
                best = best.max(Some(
                    Momentum::of(rules, s.notes.iter().map(|n| n.hit)).peak,
                ));
            }
        }
        Ok(best)
    }

    /// A melhor sessão de cada cantor na música, da maior nota para a menor.
    pub fn top(&self, song: SongRef, n: usize) -> Result<Vec<Record>> {
        let mut q = self.sql.prepare(&format!(
            "SELECT s.user_id, u.name, s.score, s.transpose, \
             MAX(s.started_at) OVER (PARTITION BY s.user_id) \
             FROM sessions s JOIN users u ON u.id = s.user_id \
             WHERE {SONG} AND {COUNTS} ORDER BY s.score DESC, s.started_at"
        ))?;
        let mut rows = q.query(params![song.hash, song_key(song.txt)?])?;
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

    /// O primeiro lugar de cada música: hash das notas (ou, sem ele, chave de [`song_key`]) e recorde.
    pub fn leaders(&self) -> Result<HashMap<String, Record>> {
        let mut q = self.sql.prepare(&format!(
            "SELECT COALESCE(s.song_hash, s.song_txt), u.name, s.score, s.transpose, s.started_at \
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
    fn only_full_honest_sessions_can_go_online() {
        let user = User {
            id: 1,
            name: "A".into(),
            active: true,
        };
        let good = Session {
            calc: CALC,
            song_hash: Some("h".into()),
            summary: Some("{}".into()),
            ..session(&user, "x/T.txt", "2026-12-01T10:00:00", 5000)
        };
        assert!(good.can_upload());
        let changes: [fn(&mut Session); 10] = [
            |s| s.transpose = 2,
            |s| s.speed = Some(80),
            |s| s.calc = CALC - 1,
            |s| s.score = None,
            |s| s.completed = false,
            |s| s.ranked = false,
            |s| s.seeks = 1,
            |s| s.coverage = Some(0.79),
            |s| s.song_hash = None,
            |s| s.summary = None,
        ];
        for change in changes {
            let mut s = good.clone();
            change(&mut s);
            assert!(!s.can_upload());
        }
    }

    #[test]
    fn old_sessions_that_only_skipped_rests_count() {
        use crate::recordings::{Meta, Recipe, Sung, save};
        use koq_core::score::Scorer;
        use koq_core::summary::Summary;
        use koq_core::ultrastar::Song;
        // Notas de 1 s em 10 e 11 e, depois de um solo, em 40.
        let song =
            Song::parse(b"#BPM:15\n#GAP:10000\n: 0 1 0 a\n: 1 1 4 b\n- 2\n: 30 1 7 c\n").unwrap();
        let folder = std::env::temp_dir().join(format!("koq-pulos-{}", std::process::id()));
        std::fs::create_dir_all(&folder).unwrap();
        let db = db();
        let user = db.add_user("A").unwrap();
        let add = |k: u32, segments: &[[i64; 2]], ranked, version: &str| {
            let at = format!("2026-12-27T10:00:0{k}");
            let sung = Sung {
                rate: 100,
                length: 6000,
                segments,
                retakes: false,
                latency_ms: 50.0,
            };
            let files = crate::songs::Files::default();
            let mut meta =
                Meta::new(Path::new("m/M.txt"), &song, &files, at.clone(), &sung).unwrap();
            meta.recipe = Some(Recipe::of(&song, None));
            let saved = save(&folder, meta, |p| std::fs::write(p, b"flac")).unwrap();
            let summary = Summary::new(&song, &Scorer::new(&song, true), 0, 20.0);
            let s = Session {
                seeks: 1,
                ranked,
                program_version: Some(version.into()),
                recording_json: Some(saved.json.to_string_lossy().into_owned()),
                summary: Some(crate::summary::to_json(&summary)),
                song_hash: Some(summary.song_hash),
                ..session(&user, "m/M.txt", &at, 5000)
            };
            db.add_session(&s).unwrap()
        };
        // Introdução e solo pulados: 5 s + 25 s.
        let clean = add(1, &[[0, 300], [800, 500], [3800, 2000]], true, "0.32.1");
        // Avançou até quase a primeira nota e voltou, ainda na introdução.
        let intro = add(6, &[[0, 300], [900, 50], [500, 5500]], true, "0.33.0");
        // Por cima da segunda nota; de volta por cima de notas; fora do placar por escolha; feita já com a regra nova.
        let over = add(2, &[[0, 1100], [3800, 2000]], true, "0.32.1");
        let back = add(3, &[[0, 3000], [1050, 4950]], true, "0.32.1");
        let chosen = add(4, &[[0, 300], [800, 5000]], false, "0.32.1");
        let new = add(5, &[[0, 300], [800, 5000]], true, "0.33.1");
        assert_eq!(db.forgive_skipped_rests().unwrap(), 2);
        assert_eq!(db.forgive_skipped_rests().unwrap(), 0);
        let read = |id| db.session(id).unwrap().unwrap();
        assert!(read(clean).can_upload());
        assert!(read(intro).can_upload());
        let summary = crate::summary::from_json(&read(clean).summary.unwrap()).unwrap();
        assert!((summary.elapsed_s - 50.0).abs() < 0.01, "{summary:?}");
        for id in [over, back, chosen, new] {
            assert_eq!(read(id).seeks, 1, "{id}");
        }
        std::fs::remove_dir_all(&folder).unwrap();
    }

    #[test]
    fn exercises_count_like_songs() {
        let db = db();
        let a = db.add_user("A").unwrap();
        let b = db.add_user("B").unwrap();
        let song = |txt| SongRef {
            txt: Path::new(txt),
            hash: None,
        };
        // Nova (0.19): marcada como escala, vale no placar.
        let new = Session {
            calc: CALC,
            exercise: true,
            ..session(&a, "e/Escala.txt", "2026-12-23T10:00:00", 7000)
        };
        let id = db.add_session(&new).unwrap();
        assert!(db.session(id).unwrap().unwrap().exercise);
        // Antigas (antes da 0.19): salvas fora do placar, sem a marca.
        let old = |at: &str, seeks| Session {
            calc: CALC,
            ranked: false,
            seeks,
            ..session(&b, "e/Escala.txt", at, 8000)
        };
        let clean = db.add_session(&old("2026-12-22T10:00:00", 0)).unwrap();
        let jumped = db.add_session(&old("2026-12-22T11:00:00", 2)).unwrap();
        let other = db.add_session(&old("2026-12-22T12:00:00", 0)).unwrap();
        db.sql
            .execute(
                "UPDATE sessions SET song_txt = 'm/Musica.txt' WHERE id = ?1",
                [other],
            )
            .unwrap();
        db.sql
            .execute(
                "UPDATE sessions SET exercise = NULL WHERE id IN (?1, ?2, ?3)",
                [clean, jumped, other],
            )
            .unwrap();
        let names = |db: &Db| -> Vec<String> {
            let top = db.top(song("e/Escala.txt"), 6).unwrap();
            top.into_iter().map(|r| r.user_name).collect()
        };
        assert_eq!(names(&db), ["A"]);
        let marked = db
            .mark_exercises([(Path::new("e/Escala.txt"), None)])
            .unwrap();
        assert_eq!(marked, 2);
        assert_eq!(names(&db), ["B", "A"]);
        let read = |id| db.session(id).unwrap().unwrap();
        assert!(read(clean).exercise && read(clean).ranked);
        assert!(read(clean).counts_online() && !read(jumped).counts_online());
        assert!(read(jumped).exercise && !read(jumped).ranked);
        assert!(!read(other).exercise && !read(other).ranked);
        // Só uma vez: a escolha de depois não é desfeita.
        assert_eq!(
            db.mark_exercises([(Path::new("e/Escala.txt"), None)])
                .unwrap(),
            0
        );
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
    fn guest_stays_out_of_every_board() {
        let db = db();
        let a = db.add_user("Convidado").unwrap();
        let g = db.guest("Convidado").unwrap();
        // Um cantor de verdade com o mesmo nome fica com ele.
        assert_eq!(
            (g.name.as_str(), db.guest_id().unwrap()),
            ("Convidado (2)", Some(g.id))
        );
        // Depois só troca para o nome do idioma, e volta se foi tirado da lista.
        db.deactivate_user(g.id).unwrap();
        let en = db.guest("Guest").unwrap();
        assert_eq!((en.id, en.name.as_str(), en.active), (g.id, "Guest", true));
        let song = SongRef {
            txt: Path::new("C:/Músicas/Teste.txt"),
            hash: None,
        };
        db.add_session(&session(
            &en,
            "C:/Músicas/Teste.txt",
            "2026-12-01T10:00:00",
            9900,
        ))
        .unwrap();
        db.add_session(&session(
            &a,
            "C:/Músicas/Teste.txt",
            "2026-12-02T10:00:00",
            5000,
        ))
        .unwrap();
        let top = db.top(song, 5).unwrap();
        assert_eq!(top.len(), 1);
        assert_eq!(top[0].user_name, "Convidado");
        assert_eq!(db.best(en.id, song).unwrap(), None);
        assert!(
            db.leaders()
                .unwrap()
                .values()
                .all(|l| l.user_name != "Guest")
        );
        assert_eq!(db.history(Some(en.id), None).unwrap().len(), 1);
    }

    #[test]
    fn only_complete_ranked_sessions_make_records() {
        let db = db();
        let (a, b) = (db.add_user("A").unwrap(), db.add_user("B").unwrap());
        let song = SongRef {
            txt: Path::new("C:/Músicas/Teste.txt"),
            hash: None,
        };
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
        // Outro andamento, como outro tom: só no histórico, mesmo marcada como valendo.
        let slow = add(&a, "2026-12-06T10:00:00", 9800, &|s| s.speed = Some(70));
        let read = db.history(Some(a.id), None).unwrap();
        let slow = read.iter().find(|s| s.id == slow).unwrap();
        assert_eq!(slow.speed, Some(70));
        assert!(!slow.counts_online());
        let old = add(&a, "2026-11-01T10:00:00", 9900, &|_| {});
        db.sql
            .execute("UPDATE sessions SET calc = 1 WHERE id = ?1", [old])
            .unwrap();
        assert_eq!(db.best(a.id, song).unwrap(), Some(7000));
        let other = SongRef {
            txt: Path::new("outra.txt"),
            hash: None,
        };
        assert_eq!(db.best(a.id, other).unwrap(), None);
        let top = db.top(song, 5).unwrap();
        // A nota de B 2 tons abaixo fica só no histórico.
        assert_eq!(top.len(), 1);
        assert_eq!(
            (&*top[0].user_name, top[0].score, &*top[0].last_at),
            ("A", 7000, "2026-12-05T10:00:00")
        );
        let leaders = db.leaders().unwrap();
        assert_eq!(leaders[&song_key(song.txt).unwrap()].score, 7000);
        let all = db.history(None, Some(song.txt)).unwrap();
        assert_eq!((all.len(), all[0].score), (7, Some(9800)));
        assert_eq!(db.history(Some(b.id), None).unwrap().len(), 3);
    }

    #[test]
    fn progress_is_every_session_of_the_song_in_order() {
        let db = db();
        let (a, b) = (db.add_user("A").unwrap(), db.add_user("B").unwrap());
        let guest = db.guest("Convidado").unwrap();
        let txt = "C:/Músicas/Teste.txt";
        let add = |u: &User, at: &str, score, f: &dyn Fn(&mut Session)| {
            let mut s = session(u, txt, at, score);
            s.song_hash = Some("h".into());
            f(&mut s);
            db.add_session(&s).unwrap();
        };
        add(&a, "2026-12-05T10:00:00", 6000, &|_| {});
        add(&a, "2026-12-01T10:00:00", 5000, &|s| s.completed = false);
        // A mesma música noutra pasta.
        add(&b, "2026-12-02T10:00:00", 8000, &|s| {
            s.song_txt = "D:/Outra/Teste.txt".into();
        });
        add(&guest, "2026-12-03T10:00:00", 9000, &|_| {});
        add(&a, "2026-12-04T10:00:00", 1, &|s| s.score = None);
        add(&a, "2026-12-04T10:00:00", 7000, &|s| {
            (s.song_txt, s.song_hash) = ("x.txt".into(), Some("outra".into()));
        });
        let song = SongRef {
            txt: Path::new(txt),
            hash: Some("h"),
        };
        let all = db.progress(song).unwrap();
        let got: Vec<_> = (all.iter())
            .map(|s| (s.user_name.as_deref().unwrap(), s.score.unwrap()))
            .collect();
        assert_eq!(got, [("A", 5000), ("B", 8000), ("A", 6000)]);
    }

    #[test]
    fn scores_from_before_the_tolerance_change_are_apart() {
        let of = |version: &str, calc| Session {
            program_version: Some(version.into()),
            calc,
            ..Session::default()
        };
        for (version, same) in [
            ("0.8.4", true),
            ("0.10.7", true),
            ("0.8.3", false),
            ("0.7.12", false),
            ("1.4.2", false),
            ("6.0.2", false),
            ("", false),
        ] {
            assert_eq!(of(version, CALC).same_rules(), same, "{version}");
        }
        assert!(!of("0.8.4", 1).same_rules());
    }

    #[test]
    fn best_momentum_comes_from_the_summaries_that_count() {
        let db = db();
        let ana = db.add_user("Ana").unwrap();
        let song = SongRef {
            txt: Path::new("a.txt"),
            hash: None,
        };
        let rules = koq_core::momentum::Mode::default().rules();
        assert_eq!(db.best_momentum(ana.id, song, rules).unwrap(), None);
        let sung = |hits: &[f64], transpose| {
            let summary = koq_core::summary::Summary {
                song_hash: String::new(),
                points: 5000,
                precision: 0.5,
                coverage: 1.0,
                golden_hit: 0,
                golden_total: 0,
                tone: 0,
                any_octave: true,
                tolerance: 0.5,
                elapsed_s: 60.0,
                notes: (hits.iter())
                    .map(|h| koq_core::score::NoteResult {
                        hit: *h,
                        offset: None,
                    })
                    .collect(),
            };
            let s = Session {
                summary: Some(crate::summary::to_json(&summary)),
                calc: CALC,
                transpose,
                ..session(&ana, "a.txt", "2026-12-24T10:00:00", 5000)
            };
            db.add_session(&s).unwrap();
        };
        sung(&[1.0, 1.0, 1.0, 0.0, 1.0], 0);
        sung(&[1.0, 0.0], 0);
        // Outro tom fica fora do placar, e do recorde.
        sung(&[1.0; 9], -2);
        assert_eq!(db.best_momentum(ana.id, song, rules).unwrap(), Some(3));
    }

    #[test]
    fn the_same_song_in_two_folders_shares_the_board() {
        let db = db();
        let (a, b, c) = (
            db.add_user("A").unwrap(),
            db.add_user("B").unwrap(),
            db.add_user("C").unwrap(),
        );
        let (here, there) = (Path::new("x/Teste.txt"), Path::new("y/Teste.txt"));
        let hash = "ab".repeat(32);
        // Antiga, sem hash, no arquivo de cá; nova, com hash, no de lá; outra versão das notas, lá também.
        db.add_session(&session(&a, "x/Teste.txt", "2026-12-01T10:00:00", 5000))
            .unwrap();
        let mut s = session(&b, "y/Teste.txt", "2026-12-02T10:00:00", 6000);
        s.song_hash = Some(hash.clone());
        s.summary = Some("{}".into());
        db.add_session(&s).unwrap();
        let mut s = session(&c, "y/Teste.txt", "2026-12-03T10:00:00", 9000);
        s.song_hash = Some("cd".repeat(32));
        db.add_session(&s).unwrap();
        let names = |song| -> Vec<String> {
            let top = db.top(song, 5).unwrap();
            top.into_iter().map(|r| r.user_name).collect()
        };
        let here_ref = SongRef {
            txt: here,
            hash: Some(&hash),
        };
        assert_eq!(names(here_ref), ["B", "A"]);
        // Sem conseguir ler as notas, vale o arquivo.
        let blind = SongRef {
            txt: there,
            hash: None,
        };
        assert_eq!(names(blind), ["C", "B"]);
        assert_eq!(db.best(a.id, here_ref).unwrap(), Some(5000));
        assert_eq!(db.fill_song_hashes([(here, &*hash)]).unwrap(), 1);
        assert_eq!(db.fill_song_hashes([(here, &*hash)]).unwrap(), 0);
        let leaders = db.leaders().unwrap();
        assert_eq!((leaders.len(), leaders[&hash].score), (2, 6000));
        let all = db.history(Some(b.id), None).unwrap();
        assert_eq!(all[0].summary.as_deref(), Some("{}"));
    }

    #[test]
    fn a_singer_linked_to_an_account_queues_sessions() {
        let db = db();
        let (a, b) = (db.add_user("A").unwrap(), db.add_user("B").unwrap());
        let bia = Account {
            id: "u-1".into(),
            username: "Bia".into(),
        };
        db.link_account(a.id, Some(&bia)).unwrap();
        assert_eq!(db.account(Some(a.id)).unwrap(), Some(bia.clone()));
        // Um nome só: o usuário passa a se chamar como a conta.
        assert_eq!(db.find_user("Bia").unwrap().unwrap().id, a.id);
        assert_eq!(db.accounts().unwrap()[&a.id], bia);
        assert_eq!(db.account(None).unwrap(), None);
        let mut s = session(&a, "x/T.txt", "2026-12-01T10:00:00", 5000);
        (s.upload, s.shared) = (Some(Upload::Pending), true);
        let first = db.add_session(&s).unwrap();
        s.started_at = "2026-12-02T10:00:00".into();
        let second = db.add_session(&s).unwrap();
        // Escala de treino vai como qualquer música (0.19.1).
        let scale = Session {
            exercise: true,
            started_at: "2026-11-29T10:00:00".into(),
            ..s.clone()
        };
        let scale = db.add_session(&scale).unwrap();
        // Em outro tom, mesmo já na fila, não sai mais (0.12.1).
        let toned = Session {
            transpose: 2,
            started_at: "2026-11-30T10:00:00".into(),
            ..s.clone()
        };
        db.add_session(&toned).unwrap();
        let ids = |db: &Db| -> Vec<i64> {
            let all = db.pending_uploads("u-1").unwrap();
            all.into_iter().map(|s| s.id).collect()
        };
        // Na fila desde antes da 0.20, sem autorização para a voz: não sai.
        let silent = Session {
            shared: false,
            started_at: "2026-11-28T10:00:00".into(),
            ..s.clone()
        };
        let silent = db.add_session(&silent).unwrap();
        assert_eq!(ids(&db), [scale, first, second]);
        db.queue_upload(silent).unwrap();
        assert_eq!(ids(&db), [silent, scale, first, second]);
        db.clear_upload(silent).unwrap();
        assert_eq!(ids(&db), [scale, first, second]);
        db.set_upload(first, Upload::Sent, Some("17")).unwrap();
        assert_eq!(ids(&db), [scale, second]);
        assert_eq!(
            db.history(None, None).unwrap()[1].upload,
            Some(Upload::Sent)
        );
        // A conta passa para B: a fila de A deixa de ir.
        db.link_account(b.id, Some(&bia)).unwrap();
        assert_eq!(db.account(Some(a.id)).unwrap(), None);
        assert_eq!(db.user_of_account("u-1").unwrap().unwrap().id, b.id);
        assert_eq!(
            db.account_names().unwrap(),
            std::slice::from_ref(&bia.username)
        );
        assert!(ids(&db).is_empty());
        assert_eq!(db.linked_users().unwrap(), [b.id]);
        assert_eq!(
            db.session(first).unwrap().unwrap().upload,
            Some(Upload::Sent)
        );
        // Um recorde novo tirou a nota 17 do servidor.
        db.clear_remote(&[17]).unwrap();
        let cleared = db.session(first).unwrap().unwrap();
        assert!(cleared.upload.is_none() && !cleared.shared);
        assert!(db.session(999).unwrap().is_none());
        db.link_account(b.id, None).unwrap();
        assert_eq!(db.user_of_account("u-1").unwrap(), None);
        assert!(db.linked_users().unwrap().is_empty());
        assert!(matches!(
            db.link_account(99, None),
            Err(StoreError::NotFound)
        ));
    }

    #[test]
    fn one_name_per_user_with_an_account() {
        let db = db();
        let (a, b) = (db.add_user("Ana").unwrap(), db.add_user("Bia").unwrap());
        let bia = Account {
            id: "u-1".into(),
            username: "bia".into(),
        };
        // Outro usuário ativo já se chama "Bia": nada muda até ele trocar de nome.
        assert!(matches!(
            db.link_account(a.id, Some(&bia)),
            Err(StoreError::NameTaken)
        ));
        assert_eq!(db.account(Some(a.id)).unwrap(), None);
        db.rename_user(b.id, "Beatriz").unwrap();
        db.link_account(a.id, Some(&bia)).unwrap();
        assert_eq!(db.find_user("bia").unwrap().unwrap().id, a.id);
        // Um apagado cede o nome.
        let c = db.add_user("Caio").unwrap();
        db.deactivate_user(c.id).unwrap();
        let caio = Account {
            id: "u-2".into(),
            username: "caio".into(),
        };
        db.link_account(b.id, Some(&caio)).unwrap();
        assert_eq!(db.find_user("caio").unwrap().unwrap().id, b.id);
        assert!(db.find_user("Caio (2)").unwrap().is_some());
        assert!(matches!(
            db.rename_user(b.id, "bia"),
            Err(StoreError::NameTaken)
        ));
    }

    #[test]
    fn signing_out_and_back_in_brings_the_user_back() {
        let db = db();
        let u = db.add_user("Ana").unwrap();
        let ana = Account {
            id: "u-1".into(),
            username: "Ana".into(),
        };
        db.link_account(u.id, Some(&ana)).unwrap();
        // "Sair": some da lista, mas continua ligado à conta.
        db.deactivate_user(u.id).unwrap();
        assert!(db.users().unwrap().is_empty());
        assert_eq!(db.user_of_account("u-1").unwrap().unwrap().id, u.id);
        db.link_account(u.id, Some(&ana)).unwrap();
        assert_eq!(db.users().unwrap()[0].id, u.id);
    }

    #[test]
    fn opening_gives_linked_users_the_account_name() {
        let path = std::env::temp_dir().join(format!("koq-unify-{}.db", std::process::id()));
        let _ = std::fs::remove_file(&path);
        {
            let db = Db::open(&path).unwrap();
            let u = db.add_user("Ana").unwrap();
            db.add_user("Ana 2").unwrap();
            db.sql
                .execute(
                    "UPDATE users SET account = 'u-9', account_name = 'bia_canta' WHERE id = ?1",
                    [u.id],
                )
                .unwrap();
        }
        let db = Db::open(&path).unwrap();
        let names: Vec<String> = db.users().unwrap().into_iter().map(|u| u.name).collect();
        assert_eq!(names, ["Ana 2", "bia_canta"]);
        drop(db);
        std::fs::remove_file(&path).unwrap();
    }

    #[test]
    fn an_older_database_gains_the_new_columns_and_stays_version_1() {
        let sql = Connection::open_in_memory().unwrap();
        sql.execute_batch(&format!(
            "{SCHEMA} {OURS} INSERT INTO schema_version VALUES (1); \
             INSERT INTO users (name, created_at) VALUES ('A', 'x'); \
             INSERT INTO sessions (user_id, song_txt, started_at, score, calc, completed) \
             VALUES (1, 'x/Teste.txt', '2026-12-01T10:00:00', 7000, 2, 1);"
        ))
        .unwrap();
        let db = Db::prepare(sql).unwrap();
        let v: i64 = db
            .sql
            .query_row("SELECT MAX(version) FROM schema_version", [], |r| r.get(0))
            .unwrap();
        let old = &db.history(None, None).unwrap()[0];
        assert_eq!(
            (v, old.score, old.song_hash.as_deref()),
            (1, Some(7000), None)
        );
        // Abrir de novo não mexe em nada.
        let db = Db::prepare(db.sql).unwrap();
        assert_eq!(db.history(None, None).unwrap().len(), 1);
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

    #[test]
    fn one_automatic_sending_only_starts_on_if_every_account_had_agreed() {
        // As escolhas por conta da 0.27, e com o que o interruptor único começa.
        for (old, starts) in [
            (vec![], false),
            (vec![Some(true)], true),
            (vec![Some(true), Some(true)], true),
            (vec![Some(true), Some(false)], false),
            (vec![Some(true), None], false),
        ] {
            let db = Db::prepare(Connection::open_in_memory().unwrap()).unwrap();
            for (i, choice) in old.iter().enumerate() {
                let user = db.add_user(&format!("pessoa {i}")).unwrap();
                let account = Account {
                    id: format!("u-{i}"),
                    username: format!("pessoa_{i}"),
                };
                db.link_account(user.id, Some(&account)).unwrap();
                if let Some(on) = choice {
                    db.set_flag(&format!("auto_voice:u-{i}"), *on).unwrap();
                }
            }
            assert_eq!(db.auto_voice().unwrap(), starts, "{old:?}");
            db.set_auto_voice(!starts).unwrap();
            assert_eq!(db.sharing("u-0").unwrap(), (false, None));
            db.set_sharing("u-0", true, Some(false)).unwrap();
            assert_eq!(db.sharing("u-0").unwrap(), (true, Some(false)));
            assert_eq!(db.sharing("u-1").unwrap(), (false, None), "por conta");
            db.set_sharing("u-0", false, None).unwrap();
            assert_eq!(db.sharing("u-0").unwrap(), (false, None));
            assert_eq!(db.auto_voice().unwrap(), !starts);
        }
    }
}
