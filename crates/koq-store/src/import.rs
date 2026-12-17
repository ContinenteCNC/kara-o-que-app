//! Importação do Karaokê 1.x: copia cantores, sessões e configurações. Nada do 1.x é alterado, e dá
//! para repetir: só entra o que ainda não veio, e o que mudou aqui continua como está.

use crate::config::Config;
use crate::db::{Db, upgrade_old};
use crate::{Result, StoreError, song_key};
use rusqlite::{Connection, OpenFlags, OptionalExtension, backup::Backup, params};
use serde_json::{Map, Value, json};
use std::collections::HashMap;
use std::path::Path;
use std::time::Duration;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Imported {
    pub users: usize,
    pub sessions: usize,
    /// Tons e volumes por música.
    pub per_song: usize,
    pub settings: usize,
}

/// `old_dir`: pasta de dados do 1.x (`%APPDATA%\Karaoke`).
pub fn import(old_dir: &Path, db: &mut Db, config: &mut Config) -> Result<Imported> {
    let old_db = old_dir.join("karaoke.db");
    if !old_db.is_file() {
        return Err(StoreError::NotFound);
    }
    // Trabalha numa cópia em memória, feita pelo próprio SQLite: serve com o 1.x aberto.
    let mut old = Connection::open_in_memory()?;
    {
        let source = Connection::open_with_flags(&old_db, OpenFlags::SQLITE_OPEN_READ_ONLY)?;
        source.busy_timeout(Duration::from_secs(5))?;
        Backup::new(&source, &mut old)?.run_to_completion(1000, Duration::from_millis(20), None)?;
    }
    upgrade_old(&old)?;

    let mut out = Imported::default();
    let tx = db.sql.transaction()?;
    let mut users: HashMap<i64, i64> = HashMap::from([(0, 0)]);
    let mut q = old.prepare("SELECT id, name, created_at, active FROM users")?;
    let mut rows = q.query([])?;
    while let Some(r) = rows.next()? {
        let (id, name): (i64, String) = (r.get(0)?, r.get(1)?);
        out.users += tx.execute(
            "INSERT OR IGNORE INTO users (name, created_at, active) VALUES (?1, ?2, ?3)",
            params![name, r.get::<_, String>(2)?, r.get::<_, i64>(3)?],
        )?;
        let find = "SELECT id FROM users WHERE name = ?1";
        users.insert(id, tx.query_row(find, [name], |r| r.get(0))?);
    }

    const SAME: &str = "song_txt, artist, title, started_at, finished_at, score_pct, score, ranked, \
                        precision, coverage, calc, completed, seeks, recording_flac, recording_json, \
                        recording_deleted_at, karaoke_version, options, transpose";
    let columns = SAME.split(',').count();
    let marks: Vec<String> = (1..=columns + 1).map(|i| format!("?{i}")).collect();
    let insert = format!(
        "INSERT INTO sessions (user_id, {SAME}) VALUES ({})",
        marks.join(", ")
    );
    let mut q = old.prepare(&format!(
        "SELECT id, user_id, {SAME} FROM sessions ORDER BY id"
    ))?;
    let mut rows = q.query([])?;
    while let Some(r) = rows.next()? {
        let (old_id, started): (i64, String) = (r.get("id")?, r.get("started_at")?);
        let known: Option<i64> = tx
            .query_row(
                "SELECT new_id FROM imported_sessions WHERE old_id = ?1 AND started_at = ?2",
                params![old_id, started],
                |r| r.get(0),
            )
            .optional()?;
        if let Some(id) = known {
            // Gravação apagada no 1.x depois da última importação.
            tx.execute(
                "UPDATE sessions SET recording_deleted_at = ?2 \
                 WHERE id = ?1 AND recording_deleted_at IS NULL",
                params![id, r.get::<_, Option<String>>("recording_deleted_at")?],
            )?;
            continue;
        }
        let user: Option<i64> = r.get("user_id")?;
        let mut values = vec![rusqlite::types::Value::from(
            user.and_then(|u| users.get(&u)).copied(),
        )];
        for i in 0..columns {
            values.push(r.get(i + 2)?);
        }
        tx.execute(&insert, rusqlite::params_from_iter(values))?;
        tx.execute(
            "INSERT INTO imported_sessions (old_id, started_at, new_id) VALUES (?1, ?2, ?3)",
            params![old_id, started, tx.last_insert_rowid()],
        )?;
        out.sessions += 1;
    }

    for (table, value) in [("song_tones", "semitones"), ("song_gains", "db")] {
        let mut q = old.prepare(&format!("SELECT user_id, song_txt, {value} FROM {table}"))?;
        let mut rows = q.query([])?;
        while let Some(r) = rows.next()? {
            let Some(user) = users.get(&r.get(0)?) else {
                continue;
            };
            out.per_song += tx.execute(
                &format!(
                    "INSERT OR IGNORE INTO {table} (user_id, song_txt, {value}) VALUES (?1, ?2, ?3)"
                ),
                params![user, r.get::<_, String>(1)?, r.get::<_, i64>(2)?],
            )?;
        }
    }
    let last: Option<String> = old
        .query_row(
            "SELECT value FROM settings WHERE key = 'last_user'",
            [],
            |r| r.get(0),
        )
        .optional()?;
    if let Some(id) = last
        .and_then(|v| v.parse().ok())
        .and_then(|id: i64| users.get(&id))
    {
        tx.execute(
            "INSERT OR IGNORE INTO settings (key, value) VALUES ('last_user', ?1)",
            [id.to_string()],
        )?;
    }
    tx.commit()?;

    out.settings = import_config(old_dir, config)?;
    Ok(out)
}

fn import_config(old_dir: &Path, config: &mut Config) -> Result<usize> {
    let mut old = Config::open(&old_dir.join("config.json")).map;
    // O motor de áudio é outro: a latência medida pelo 1.x não vale aqui.
    old.remove("latency");
    // As gravações antigas são ouvidas onde estão. As novas vão para outra pasta: assim o limite de
    // espaço de um programa nunca apaga as gravações do outro.
    let section = old
        .get_mut("recordings")
        .and_then(Value::as_object_mut)
        .and_then(|r| r.remove("dir"));
    let chosen = section.as_ref().and_then(Value::as_str).is_some();
    let dir = section
        .as_ref()
        .and_then(Value::as_str)
        .map_or_else(|| old_dir.join("recordings"), |d| old_dir.join(d));
    let mut added = 0;
    config.update(|new| {
        for (name, values) in old {
            let Value::Object(values) = values else {
                if !new.contains_key(&name) {
                    new.insert(name, values);
                    added += 1;
                }
                continue;
            };
            let section = new.entry(name).or_insert_with(|| Value::Object(Map::new()));
            let Some(section) = section.as_object_mut() else {
                continue;
            };
            for (key, value) in values {
                if !section.contains_key(&key) {
                    section.insert(key, value);
                    added += 1;
                }
            }
        }
        if !dir.is_dir() {
            return;
        }
        let recordings = new.entry("recordings").or_insert_with(|| json!({}));
        let Some(recordings) = recordings.as_object_mut() else {
            return;
        };
        let known = recordings.entry("old_dirs").or_insert_with(|| json!([]));
        let same = |v: &Value| {
            let path = v.as_str().map(|p| song_key(Path::new(p)));
            matches!((path, song_key(&dir)), (Some(Ok(a)), Ok(b)) if a == b)
        };
        if let Some(known) = known.as_array_mut()
            && !known.iter().any(same)
        {
            known.push(json!(dir));
        }
        // Quem escolheu a pasta no 1.x (outro disco, por exemplo) continua nela, numa subpasta.
        if chosen {
            let new_dir = json!(dir.join("Kara-o-que"));
            recordings.entry("dir").or_insert(new_dir);
        }
    })?;
    Ok(added)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::tests::Folder;

    /// Banco como o da primeira versão do 1.x: nota só em %, sem tom nem conta.
    const FIRST: &str = "
        CREATE TABLE users (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE COLLATE NOCASE,
            created_at TEXT NOT NULL, active INTEGER NOT NULL DEFAULT 1);
        CREATE TABLE sessions (id INTEGER PRIMARY KEY, user_id INTEGER, song_txt TEXT NOT NULL,
            artist TEXT, title TEXT, started_at TEXT NOT NULL, finished_at TEXT, score_pct REAL,
            completed INTEGER NOT NULL DEFAULT 0, seeks INTEGER NOT NULL DEFAULT 0,
            recording_flac TEXT, recording_json TEXT, recording_deleted_at TEXT,
            karaoke_version TEXT, options TEXT);
        CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT);
        INSERT INTO users VALUES (1, 'Ana', '2026-01-01T00:00:00', 1), (2, 'Beto', '2026-01-01T00:00:00', 0);
        INSERT INTO settings VALUES ('last_user', '1');
        INSERT INTO sessions (id, user_id, song_txt, started_at, score_pct, completed, recording_flac) VALUES
            (1, 1, 'x.txt', '2026-01-02T00:00:00', 45.67, 1, 'a.flac'),
            (2, NULL, 'x.txt', '2026-01-03T00:00:00', NULL, 0, NULL);";

    #[test]
    fn imports_twice_without_repeating_or_touching_the_old() {
        let dir = Folder::new("import");
        let (old_dir, new_dir) = (dir.path.join("velho"), dir.path.join("novo"));
        std::fs::create_dir_all(old_dir.join("recordings")).unwrap();
        let old = Connection::open(old_dir.join("karaoke.db")).unwrap();
        old.execute_batch(FIRST).unwrap();
        let text = r#"{"mic": {"yin": 0.2, "gate_db": -45}, "latency": {"a": 1}, "recordings": {"max_mb": 500}}"#;
        std::fs::write(old_dir.join("config.json"), text).unwrap();
        let before = std::fs::read(old_dir.join("karaoke.db")).unwrap();

        let mut db = Db::open(&new_dir.join("karaoke.db")).unwrap();
        // Quem já se cadastrou no novo com o mesmo nome é a mesma pessoa.
        let beto = db.add_user("beto").unwrap();
        let mut config = Config::open(&new_dir.join("config.json"));
        config.set("mic", "yin", 0.1).unwrap();
        let first = import(&old_dir, &mut db, &mut config).unwrap();
        assert_eq!((first.users, first.sessions, first.settings), (1, 2, 2));
        assert_eq!(std::fs::read(old_dir.join("karaoke.db")).unwrap(), before);
        assert_eq!(config.get("mic", "yin"), Some(0.1));
        assert_eq!(config.get("mic", "gate_db"), Some(-45));
        assert!(!config.map.contains_key("latency"));
        assert_eq!(config.get::<String>("recordings", "dir"), None);
        assert_eq!(
            config
                .get::<Vec<String>>("recordings", "old_dirs")
                .unwrap()
                .len(),
            1
        );
        assert_eq!(db.last_user().unwrap().unwrap().name, "Ana");
        assert_eq!(db.find_user("BETO").unwrap(), Some(beto));
        let all = db.history(None, None).unwrap();
        assert_eq!((all[1].score, all[1].calc), (Some(4567), 1));
        assert_eq!((all[0].user_id, all[0].score), (None, None));

        old.execute_batch(
            "UPDATE sessions SET recording_deleted_at = '2026-02-01T00:00:00' WHERE id = 1;
             INSERT INTO sessions (id, user_id, song_txt, started_at) VALUES (3, 1, 'y.txt', '2026-02-02T00:00:00');",
        )
        .unwrap();
        let second = import(&old_dir, &mut db, &mut config).unwrap();
        assert_eq!((second.users, second.sessions, second.settings), (0, 1, 0));
        let all = db.history(None, None).unwrap();
        assert_eq!(all.len(), 3);
        assert!(all[2].recording_deleted_at.is_some());
        assert_eq!(
            config
                .get::<Vec<String>>("recordings", "old_dirs")
                .unwrap()
                .len(),
            1
        );
    }

    #[test]
    fn a_chosen_recordings_folder_is_kept() {
        let dir = Folder::new("import-dir");
        let (old_dir, voices) = (dir.path.join("velho"), dir.path.join("vozes"));
        std::fs::create_dir_all(&old_dir).unwrap();
        std::fs::create_dir_all(&voices).unwrap();
        let old = Connection::open(old_dir.join("karaoke.db")).unwrap();
        old.execute_batch(FIRST).unwrap();
        let text = json!({"recordings": {"dir": voices}}).to_string();
        std::fs::write(old_dir.join("config.json"), text).unwrap();
        let mut db = Db::open(&dir.path.join("novo.db")).unwrap();
        let mut config = Config::open(&dir.path.join("config.json"));
        import(&old_dir, &mut db, &mut config).unwrap();
        let new = crate::recordings::folder(&config, &dir.path);
        assert_eq!(new, voices.join("Kara-o-que"));
        assert_eq!(crate::recordings::old_folders(&config), [voices]);
    }

    #[test]
    fn nothing_to_import() {
        let dir = Folder::new("import-none");
        let mut db = Db::open(&dir.path.join("novo.db")).unwrap();
        let mut config = Config::open(&dir.path.join("config.json"));
        let result = import(&dir.path, &mut db, &mut config);
        assert!(matches!(result, Err(StoreError::NotFound)));
        assert!(!dir.path.join("karaoke.db").exists());
    }
}
