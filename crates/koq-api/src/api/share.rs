//! Ouvir a sessão de outra pessoa pelo placar mundial. A rede fica no Flutter (`online.dart`); aqui, o que se manda, o
//! que se guarda e achar a música.
//!
//! A nota só vai ao placar mundial com a voz comprimida e a curva medida ao vivo, e com autorização (pedido do dono).
//! Nunca a música. O `.txt`, só o de uma música criada aqui, e se quem criou deixar. Quem ouve vê a nota e a curva originais: nada é recalculado.

use super::{AppError, Problem, prepare, usdb};
use crate::data::data;
use koq_core::summary::song_hash;
use koq_core::ultrastar::{Song, decode};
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

// ---------------------------------------------------------------- o `.txt` de quem criou a música

const MAX_TXT: usize = 100_000;

/// O que vai de um `.txt`: título, artista, idioma, vídeo do YouTube, notas e letra. Nomes de arquivo e o resto ficam.
/// Quem recebe passa pelo mesmo filtro. `None` = não é uma música com vídeo do YouTube.
fn only_the_song(bytes: &[u8]) -> Option<String> {
    let song = Song::parse(bytes).ok()?;
    let video = koq_prep::inbox::video_id(song.tag("VIDEO")?)?;
    let mut out = String::new();
    for tag in ["TITLE", "ARTIST", "LANGUAGE", "CREATOR", "BPM", "GAP"] {
        if let Some(v) = song.tag(tag).map(str::trim).filter(|v| !v.is_empty()) {
            let v: String = v.chars().filter(|c| !c.is_control()).take(255).collect();
            out += &format!("#{tag}:{v}\n");
        }
    }
    out += &format!("#VIDEO:v={video}\n");
    for line in decode(bytes).lines() {
        if line.starts_with([':', '*', 'F', 'R', 'G', '-']) {
            out += line;
            out.push('\n');
        }
    }
    out += "E\n";
    let same = |s: Song| song_hash(&s) == song_hash(&song);
    let fits = out.len() <= MAX_TXT && Song::parse(out.as_bytes()).is_ok_and(same);
    fits.then_some(out)
}

/// O `.txt` a compartilhar da música com estas notas. `None` = não dá: não foi criada aqui (as do USDB e as trazidas
/// por `.txt` são de outras pessoas), não tem vídeo do YouTube ou não está mais neste PC.
pub fn txt_to_share(hash: String) -> Result<Option<String>, AppError> {
    let folders = songs::folders(&data()?.config);
    let found = songs::scan(&folders).into_iter().find(|s| {
        s.hash.as_deref() == Some(&*hash) && koq_create::project::Project::of_txt(&s.txt).is_some()
    });
    let bytes = found.and_then(|s| std::fs::read(s.txt).ok());
    Ok(bytes.and_then(|b| only_the_song(&b)))
}

/// Põe na pasta de entrada o `.txt` que alguém compartilhou, para ser preparado como os outros. Devolve o nome do
/// arquivo. `hash` = as notas cantadas: outro texto não serve.
pub fn receive_txt(txt: String, hash: String, english: bool) -> Result<String, AppError> {
    let text = only_the_song(txt.as_bytes()).ok_or(Problem::BrokenSong)?;
    let song = Song::parse(text.as_bytes()).map_err(|_| Problem::BrokenSong)?;
    if song_hash(&song) != hash {
        return Err(Problem::BrokenSong.into());
    }
    place_txt(&prepare::inbox_folder(english)?, &song, &text)
}

fn place_txt(inbox: &Path, song: &Song, text: &str) -> Result<String, AppError> {
    let tag = |t| song.tag(t).unwrap_or("?");
    let base = format!("{} - {}", tag("ARTIST"), tag("TITLE"));
    let base = koq_usdb::save::safe_name(&base.chars().take(120).collect::<String>());
    let storage = |e: std::io::Error| Problem::Storage.with(e);
    std::fs::create_dir_all(inbox).map_err(storage)?;
    for n in 1.. {
        let name = if n == 1 {
            base.clone()
        } else {
            format!("{base} ({n})")
        };
        let file = inbox.join(format!("{name}.txt"));
        // Uma tentativa de antes que não terminou.
        let there = std::fs::read(&file).ok();
        let mine = there.as_deref() == Some(text.as_bytes());
        if inbox.with_file_name(&name).exists() || (file.exists() && !mine) {
            continue;
        }
        std::fs::write(&file, text).map_err(storage)?;
        return Ok(format!("{name}.txt"));
    }
    unreachable!("sempre há um nome livre")
}

/// Baixa o som e separa a voz do `.txt` recebido. `false` = ainda não dá (outra separação andando): tentar de novo.
pub fn prepare_received(file: String, english: bool) -> Result<bool, AppError> {
    if super::create::separating() {
        return Ok(false);
    }
    let going = |r: &prepare::PrepRow| {
        let over = matches!(
            r.state,
            prepare::PrepState::Done | prepare::PrepState::Failed
        );
        prepare::file_name(&r.txt) == file && !over
    };
    if prepare::prep_status().is_some_and(|s| s.running && s.rows.iter().any(going)) {
        return Ok(true);
    }
    let (started, _) = prepare::prepare_only(english, std::slice::from_ref(&file))?;
    if started.contains(&file) {
        Ok(true)
    } else if prepare::preparing() {
        Ok(false)
    } else {
        Err(Problem::Storage.with(file))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const MADE: &str = "#TITLE:Lua\n#ARTIST:Banda: ao vivo\n#MP3:C:\\pasta\\a.mp3\n#VOCALS:v.mp3\n\
        #VIDEO:v=abcDEF_-123\n#LANGUAGE:Portuguese\n#BPM:300\n#GAP:1500\n: 0 4 0 Lu\n: 4 4 -2 a \n- 9\n\
        F 10 2 0 oi \n* 12 8 4 cheia \nE\n";

    #[test]
    fn only_the_song_leaves_the_computer() {
        let text = only_the_song(MADE.as_bytes()).unwrap();
        assert_eq!(
            text,
            "#TITLE:Lua\n#ARTIST:Banda: ao vivo\n#LANGUAGE:Portuguese\n#BPM:300\n#GAP:1500\n\
             #VIDEO:v=abcDEF_-123\n: 0 4 0 Lu\n: 4 4 -2 a \n- 9\nF 10 2 0 oi \n* 12 8 4 cheia \nE\n"
        );
        assert_eq!(only_the_song(text.as_bytes()).unwrap(), text);
        // Sem o vídeo, quem ouve não teria de onde tirar o som.
        let silent = MADE.replace("v=abcDEF_-123", "clipe.avi");
        assert_eq!(only_the_song(silent.as_bytes()), None);
        assert_eq!(only_the_song(b"leia-me"), None);
    }

    #[test]
    fn a_received_song_never_replaces_another() {
        let dir = std::env::temp_dir().join(format!("koq-received-{}", std::process::id()));
        let inbox = dir.join("Para baixar");
        std::fs::create_dir_all(dir.join("Banda_ ao vivo - Lua")).unwrap();
        let text = only_the_song(MADE.as_bytes()).unwrap();
        let song = Song::parse(text.as_bytes()).unwrap();
        let name = place_txt(&inbox, &song, &text).unwrap();
        assert_eq!(name, "Banda_ ao vivo - Lua (2).txt");
        assert_eq!(place_txt(&inbox, &song, &text).unwrap(), name);
        std::fs::write(inbox.join(&name), "outro").unwrap();
        let other = place_txt(&inbox, &song, &text).unwrap();
        assert_eq!(other, "Banda_ ao vivo - Lua (3).txt");
        let ready = koq_prep::inbox::pending(&inbox);
        let ready = ready.iter().find(|i| i.name.ends_with("(3)")).unwrap();
        assert_eq!(ready.video, Ok("abcDEF_-123".into()));
        std::fs::remove_dir_all(&dir).unwrap();
    }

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
