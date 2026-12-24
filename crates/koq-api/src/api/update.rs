//! Versão nova do Kara-o-que?: avisar, baixar e abrir o instalador.

use super::prepare::{UvrSetupStatus, setup_status};
use super::{AppError, Problem};
use crate::data::{data, lock};
use koq_prep::release::{self, Release};
use koq_prep::setup::Setup;
use std::sync::Mutex;

/// Onde o instalador é baixado, na pasta de dados; `startup` apaga o que sobrou.
pub(crate) const UPDATE_FOLDER: &str = "atualizacao";

/// O que o GitHub respondeu nesta abertura do programa.
static FOUND: Mutex<Option<Release>> = Mutex::new(None);
static SETUP: Mutex<Option<Setup>> = Mutex::new(None);

pub struct NewVersion {
    pub version: String,
    pub size_mb: f64,
    /// A janela com o aviso desta versão já apareceu.
    pub told: bool,
}

/// A versão instalada. `KOQ_AS_VERSION` finge outra, para testar o aviso.
fn installed() -> String {
    std::env::var("KOQ_AS_VERSION").unwrap_or_else(|_| koq_core::VERSION.into())
}

/// Pergunta ao GitHub se há uma versão mais nova. Sem internet, ou se algo der errado, `None`: não é problema de quem
/// quer cantar.
pub fn check_update() -> Option<NewVersion> {
    let found = release::latest().ok()??;
    if !release::newer(&found.version, &installed()) {
        return None;
    }
    let told = data().ok()?.config.get::<String>("updates", "told");
    let new = NewVersion {
        size_mb: found.bytes as f64 / 1_048_576.0,
        told: told.as_ref() == Some(&found.version),
        version: found.version.clone(),
    };
    *lock(&FOUND) = Some(found);
    Some(new)
}

/// A janela com o aviso não abre mais sozinha para esta versão.
pub fn update_told(version: String) -> Result<(), AppError> {
    Ok(data()?.config.set("updates", "told", version)?)
}

/// Começa a baixar a versão que `check_update` achou; com um download já andando, não faz nada.
pub fn start_update() -> Result<(), AppError> {
    let release = lock(&FOUND).clone().ok_or(Problem::NetworkFailed)?;
    let folder = data()?.dir.join(UPDATE_FOLDER);
    let mut now = lock(&SETUP);
    if !now.as_ref().is_some_and(Setup::running) {
        *now = Some(Setup::update(&release, folder));
    }
    Ok(())
}

/// `None` = nada foi pedido desde que o programa abriu, ou o pedido foi cancelado.
#[flutter_rust_bridge::frb(sync)]
pub fn update_status() -> Option<UvrSetupStatus> {
    setup_status(&SETUP, Problem::UpdateUnfinished)
}

/// Abre o instalador, se já estiver baixado. Quando a janela dele aparece (`Installing`), este programa deve fechar.
#[flutter_rust_bridge::frb(sync)]
pub fn open_update() {
    if let Some(s) = &*lock(&SETUP) {
        s.open();
    }
}

/// Para o download e apaga o que veio.
#[flutter_rust_bridge::frb(sync)]
pub fn cancel_update() {
    if let Some(s) = &*lock(&SETUP) {
        s.cancel();
    }
}
