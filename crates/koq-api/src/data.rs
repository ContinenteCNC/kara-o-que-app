//! Banco e configurações do programa, abertos uma vez.

use crate::api::{AppError, Problem};
use koq_store::StoreError;
use koq_store::config::Config;
use koq_store::db::Db;
use koq_store::recordings::{self, Recording};
use std::path::PathBuf;
use std::sync::{Mutex, MutexGuard, OnceLock, PoisonError};

/// Limite de espaço das gravações novas, quando o config.json não diz (MB), como no 1.x.
pub const MAX_MB: f64 = 2000.0;

/// Atraso total do microfone quando ninguém o ajustou (ms), como no 1.x.
pub const DELAY_MS: f64 = 60.0;
/// Volume mínimo para haver voz (dB), como no 1.x.
pub const GATE_DB: f64 = -50.0;

pub struct Data {
    pub dir: PathBuf,
    pub db: Db,
    pub config: Config,
}

impl Data {
    /// (MB no máximo, gravações que sairiam para caber mais `incoming` bytes).
    pub fn cleanup(&self, incoming: u64) -> (f64, Vec<Recording>) {
        let max_mb = self.config.get("recordings", "max_mb").unwrap_or(MAX_MB);
        let folder = recordings::folder(&self.config, &self.dir);
        (max_mb, recordings::plan_cleanup(&folder, max_mb, incoming))
    }

    pub fn singer_name(&self, id: Option<i64>) -> Result<Option<String>, AppError> {
        let users = self.db.users()?;
        let user = users.into_iter().find(|u| Some(u.id) == id);
        Ok(user.map(|u| u.name))
    }
}

static DATA: OnceLock<Mutex<Data>> = OnceLock::new();

/// Uma falha noutra thread não estraga estes dados: segue com o que havia.
pub fn lock<T>(m: &Mutex<T>) -> MutexGuard<'_, T> {
    m.lock().unwrap_or_else(PoisonError::into_inner)
}

pub fn data() -> Result<MutexGuard<'static, Data>, AppError> {
    if let Some(d) = DATA.get() {
        return Ok(lock(d));
    }
    let dir = koq_store::data_dir();
    let (db, config) = (dir.join("karaoke.db"), dir.join("config.json"));
    let first_time = !db.exists() && !config.exists();
    let db = Db::open(&db)?;
    let mut config = Config::open(&config);
    if first_time {
        // Sem isto o programa abre do mesmo jeito, no modo comum.
        let _ = crate::sound::first_time(&mut config);
    }
    let data = Data { dir, db, config };
    Ok(lock(DATA.get_or_init(|| Mutex::new(data))))
}

impl From<StoreError> for AppError {
    fn from(e: StoreError) -> Self {
        match e {
            StoreError::EmptyName => Problem::EmptyName.into(),
            StoreError::NameTaken => Problem::NameTaken.into(),
            StoreError::NewerDatabase => Problem::NewerDatabase.into(),
            e => Problem::Storage.with(format!("{e:?}")),
        }
    }
}
