//! Ouvir a sessão de outra pessoa pelo placar mundial. A rede fica no Flutter (`online.dart`); aqui, o que se manda, o
//! que se guarda e achar a música.
//!
//! A nota só vai ao placar mundial com a voz comprimida e a curva medida ao vivo, e com autorização (pedido do dono).
//! Nunca a música nem o `.txt`. Quem ouve vê a nota e a curva originais: nada é recalculado.

use super::{AppError, Problem, usdb};
use crate::data::data;
use koq_store::recordings::Recording;
use koq_store::songs;
use std::path::{Path, PathBuf};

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
        usdb: (recording.meta.recipe.as_ref().and_then(|r| r.usdb))
            .or_else(|| usdb::number_of(&recording.meta.song_txt)),
    })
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

/// A pausa entre repetições de uma sessão de escala já baixada, se não é a padrão (ms).
pub fn shared_rest(score: i64) -> Result<Option<u32>, AppError> {
    let [_, curve] = heard_files(score)?;
    let bytes = std::fs::read(curve).map_err(|_| Problem::VoiceMissing)?;
    Ok(koq_store::curve::SungCurve::from_bytes(&bytes).and_then(|c| c.rest_ms))
}

/// O `.txt` da biblioteca com estas notas e com áudio, se há um. `rest_ms` = a pausa da escala cantada, se não é a
/// padrão: com outra pausa a voz ficaria fora do lugar.
pub fn song_with_hash(hash: String, rest_ms: Option<u32>) -> Result<Option<String>, AppError> {
    let folders = songs::folders(&data()?.config);
    // O disco é lido fora da trava.
    let mut found = songs::scan(&folders).into_iter();
    let song = found
        .find(|s| s.hash.as_deref() == Some(&*hash) && s.rest_ms == rest_ms && s.music.is_some());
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

/// A pessoa retirou a sessão do placar: a cópia daqui também sai.
pub fn forget_shared(score: i64) -> Result<(), AppError> {
    for f in heard_files(score)? {
        let _ = std::fs::remove_file(f);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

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
