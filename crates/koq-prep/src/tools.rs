//! yt-dlp e Deno, baixados dos sites oficiais na primeira vez. Sem um interpretador de JavaScript o
//! yt-dlp não lê o YouTube.

use crate::run::run;
use crate::{PrepError, Progress, Report, Step, fetch};
use std::ffi::OsString;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::atomic::AtomicBool;

const YTDLP: &str = "https://github.com/yt-dlp/yt-dlp/releases/latest/download/";
/// Navegadores de onde o yt-dlp sabe ler os cookies no Windows, com o nome que ele usa.
pub const BROWSERS: [&str; 7] = [
    "firefox", "chrome", "edge", "brave", "opera", "vivaldi", "chromium",
];

/// Conta do YouTube para vídeos com restrição de idade. O programa nunca guarda nem envia os cookies:
/// o yt-dlp os lê na hora de baixar.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub enum Cookies {
    #[default]
    Off,
    /// Um dos [`BROWSERS`].
    Browser(String),
    /// Arquivo `cookies.txt` (formato Netscape) exportado do navegador.
    File(PathBuf),
}

impl Cookies {
    /// Lê a escolha do config.json: `youtube.cookies` = navegador ou `"file"`, e `youtube.cookies_file`.
    pub fn from_config(how: Option<&str>, file: Option<&str>) -> Self {
        match how {
            Some("file") => file.map_or(Self::Off, |f| Self::File(f.into())),
            Some(b) if BROWSERS.contains(&b) => Self::Browser(b.to_owned()),
            _ => Self::Off,
        }
    }
}

const DENO: &str =
    "https://github.com/denoland/deno/releases/latest/download/deno-x86_64-pc-windows-msvc.zip";

fn folder(data: &Path) -> PathBuf {
    data.join("tools")
}

/// Falta baixar alguma?
pub fn missing(data: &Path) -> bool {
    let there = |exe| folder(data).join(exe).is_file();
    !there("yt-dlp.exe") || !there("deno.exe")
}

/// Baixa o que faltar: yt-dlp (~24 MB) e Deno (~44 MB).
pub fn install(data: &Path, progress: Progress, cancel: &AtomicBool) -> Result<(), PrepError> {
    let dir = folder(data);
    std::fs::create_dir_all(&dir)?;
    let at = |step| move |f| progress(Report::new(step, Some(f)));
    let no_sum = |what: &str| PrepError::Corrupted(format!("{what}: SHA-256"));
    let exe = dir.join("yt-dlp.exe");
    if !exe.is_file() {
        let sums = fetch::text(&format!("{YTDLP}SHA2-256SUMS"))?;
        let name = |l: &&str| l.split_whitespace().nth(1) == Some("yt-dlp.exe");
        let sha = sums.lines().find(name).and_then(fetch::find_sha256);
        let sha = sha.ok_or_else(|| no_sum("yt-dlp"))?;
        let part = dir.join("yt-dlp.part");
        let url = format!("{YTDLP}yt-dlp.exe");
        fetch::file(&url, &part, sha, &at(Step::Downloader), cancel)?;
        std::fs::rename(part, exe)?;
    }
    let exe = dir.join("deno.exe");
    if !exe.is_file() {
        let sums = fetch::text(&format!("{DENO}.sha256sum"))?;
        let sha = fetch::find_sha256(&sums).ok_or_else(|| no_sum("Deno"))?;
        let (zip, part) = (dir.join("deno.zip.part"), dir.join("deno.part"));
        fetch::file(DENO, &zip, sha, &at(Step::JsEngine), cancel)?;
        unzip(&zip, "deno.exe", &part)?;
        std::fs::rename(part, exe)?;
        std::fs::remove_file(zip)?;
    }
    Ok(())
}

fn unzip(zip: &Path, name: &str, to: &Path) -> Result<(), PrepError> {
    let wrong = |e: zip::result::ZipError| PrepError::Storage(e.to_string());
    let mut zip = zip::ZipArchive::new(std::fs::File::open(zip)?).map_err(wrong)?;
    let mut inside = zip.by_name(name).map_err(wrong)?;
    std::io::copy(&mut inside, &mut std::fs::File::create(to)?)?;
    Ok(())
}

/// Baixa o áudio de um vídeo como `to/mix.mp3`. O ffmpeg é o do UVR.
pub fn download(
    data: &Path,
    uvr: &Path,
    video: &str,
    cookies: &Cookies,
    to: &Path,
    progress: Progress,
    cancel: &AtomicBool,
) -> Result<PathBuf, PrepError> {
    let tools = folder(data);
    // O yt-dlp reescreve o arquivo de cookies no fim: vai uma cópia, na pasta de trabalho, que é apagada.
    let cookies = match cookies {
        Cookies::File(file) => {
            let copy = to.join("cookies.txt");
            std::fs::copy(file, &copy)
                .map_err(|e| PrepError::Cookies(format!("{}: {e}", file.display())))?;
            Cookies::File(copy)
        }
        other => other.clone(),
    };
    let out = to.join("mix.mp3");
    // O yt-dlp recomeça a porcentagem a cada parte que baixa (e na 2ª tentativa): a barra só anda para a frente.
    let shown = std::cell::Cell::new(0.0_f64);
    let on_line = |line: &str| {
        if let Some(percent) = line.strip_prefix("PCT") {
            if let Ok(p) = percent.trim().trim_end_matches('%').parse::<f64>() {
                let p = (p / 100.0).clamp(0.0, 1.0).max(shown.get());
                shown.set(p);
                progress(Report::new(Step::Downloading, Some(p)));
            }
        } else if line.starts_with("[ExtractAudio]") {
            progress(Report::new(Step::Converting, None));
        }
    };
    let mut failure = String::new();
    for attempt in 0..2 {
        progress(Report::new(
            Step::Downloading,
            (shown.get() > 0.0).then(|| shown.get()),
        ));
        let mut command = ytdlp(&tools, uvr, video, &cookies, to);
        let end = run(&mut command, cancel, on_line, || {})?;
        if end.status.success() && out.is_file() {
            return Ok(out);
        }
        failure = end.error();
        // Atualizar o yt-dlp não resolve estas.
        if let Some(e) = why(end.lines(), &cookies, &failure) {
            return Err(e);
        }
        if attempt == 0 {
            // O YouTube muda sempre: atualiza o yt-dlp e repete.
            progress(Report::new(Step::UpdatingDownloader, None));
            let mut update = Command::new(tools.join("yt-dlp.exe"));
            update.args(["--ignore-config", "-U"]);
            run(&mut update, cancel, |_| {}, || {})?;
        }
    }
    Err(PrepError::Download(failure))
}

/// Falhas que pedem outra coisa ao usuário: a conta do YouTube, ou outro jeito de ler os cookies.
fn why(lines: &[String], cookies: &Cookies, failure: &str) -> Option<PrepError> {
    let low: Vec<String> = lines.iter().map(|l| l.to_lowercase()).collect();
    let has = |words: &[&str]| low.iter().any(|l| words.iter().any(|w| l.contains(w)));
    let account = *cookies != Cookies::Off;
    // Sem ler os cookies, o yt-dlp segue sem conta e a falha seguinte engana.
    if account
        && low.iter().any(|l| {
            l.contains("dpapi")
                || l.contains("cookies file")
                || l.starts_with("error") && l.contains("cookie")
        })
    {
        let line = lines
            .iter()
            .zip(&low)
            .find(|(_, l)| l.contains("cookie") || l.contains("dpapi"));
        let detail = line.map_or(failure, |(l, _)| l.as_str());
        return Some(PrepError::Cookies(detail.chars().take(200).collect()));
    }
    let age = [
        "confirm your age",
        "age-restricted",
        "age restricted",
        "inappropriate for some users",
    ];
    has(&age).then(|| PrepError::AgeRestricted {
        account,
        detail: failure.to_owned(),
    })
}

/// O que o YouTube diz de um vídeo.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct About {
    pub video_title: String,
    pub title: String,
    pub artist: String,
    pub seconds: f64,
}

/// Lê título, artista e duração de um vídeo, sem baixar.
pub fn about(data: &Path, video: &str, cancel: &AtomicBool) -> Result<About, PrepError> {
    let tools = folder(data);
    let mut command = Command::new(tools.join("yt-dlp.exe"));
    command
        .args(["--ignore-config", "--no-playlist", "--no-warnings"])
        .arg("--js-runtimes")
        .arg(deno(&tools))
        .args(["-J", "--skip-download"])
        .arg(watch(video));
    let mut json = None;
    let on_line = |line: &str| {
        if line.starts_with('{') {
            json = serde_json::from_str::<serde_json::Value>(line).ok();
        }
    };
    let end = run(&mut command, cancel, on_line, || {})?;
    match json {
        Some(json) if end.status.success() => Ok(read_about(&json)),
        _ => Err(PrepError::Download(end.error())),
    }
}

fn read_about(json: &serde_json::Value) -> About {
    let text = |key: &str| json[key].as_str().unwrap_or_default().trim().to_owned();
    let first = |keys: [String; 2]| keys.into_iter().find(|t| !t.is_empty()).unwrap_or_default();
    let channel = text("uploader");
    let channel = channel
        .strip_suffix(" - Topic")
        .unwrap_or(&channel)
        .to_owned();
    let artist = first([text("artist"), channel]);
    let (title, artist) = match text("track") {
        track if track.is_empty() => tidy(&text("title"), &artist),
        track => (track, artist),
    };
    About {
        video_title: text("title"),
        title,
        artist,
        seconds: json["duration"].as_f64().unwrap_or(0.0),
    }
}

/// O que aparece entre parênteses no título de um vídeo e não é da música.
const EXTRAS: [&str; 13] = [
    "official", "oficial", "video", "vídeo", "lyric", "letra", "audio", "áudio", "4k", "hd",
    "remaster", "clipe", "upgrade",
];

/// Título do vídeo -> título da música e artista: tira "(Official Video)", "[4K]"... e o nome do artista.
fn tidy(title: &str, artist: &str) -> (String, String) {
    let mut clean = String::new();
    let mut rest = title;
    while let Some(open) = rest.find(['(', '[']) {
        let Some(size) = rest[open..].find([')', ']']) else {
            break;
        };
        let end = open + size + 1;
        clean.push_str(&rest[..open]);
        let inside = rest[open..end].to_lowercase();
        if !EXTRAS.iter().any(|w| inside.contains(w)) {
            clean.push_str(&rest[open..end]);
        }
        rest = &rest[end..];
    }
    clean.push_str(rest);
    let clean = clean.split_whitespace().collect::<Vec<_>>().join(" ");
    let dashes = [" - ", " – ", " — ", " | "];
    let mut parts = vec![clean.as_str()];
    for dash in dashes {
        parts = parts
            .iter()
            .flat_map(|p| p.split(dash))
            .map(str::trim)
            .collect();
    }
    parts.retain(|p| !p.is_empty());
    let [first, second] = parts[..] else {
        return (clean.clone(), artist.to_owned());
    };
    let who = artist.to_lowercase();
    let who = who.strip_suffix("vevo").unwrap_or(&who).trim();
    let is_artist = |part: &str| !who.is_empty() && part.to_lowercase().contains(who);
    // "Artista - Música" é o mais comum.
    if is_artist(second) && !is_artist(first) {
        (first.to_owned(), second.to_owned())
    } else {
        (second.to_owned(), first.to_owned())
    }
}

fn deno(tools: &Path) -> OsString {
    let mut deno = OsString::from("deno:");
    deno.push(tools.join("deno.exe"));
    deno
}

fn watch(video: &str) -> String {
    format!("https://www.youtube.com/watch?v={video}")
}

fn ytdlp(tools: &Path, uvr: &Path, video: &str, cookies: &Cookies, to: &Path) -> Command {
    // Um % no caminho seria lido como um campo do modelo.
    let template = to.join("mix.").to_string_lossy().replace('%', "%%") + "%(ext)s";
    let mut c = Command::new(tools.join("yt-dlp.exe"));
    c.args(["--ignore-config", "--no-playlist", "--newline"])
        .arg("--no-mtime")
        .args([
            "--progress-template",
            "download:PCT %(progress._percent_str)s",
        ])
        .arg("--js-runtimes")
        .arg(deno(tools))
        .arg("--ffmpeg-location")
        .arg(uvr.join("ffmpeg.exe"))
        .args(["-f", "bestaudio/best", "-x"])
        .args(["--audio-format", "mp3", "--audio-quality", "0"]);
    match cookies {
        Cookies::Off => {}
        Cookies::Browser(b) => {
            c.arg("--cookies-from-browser").arg(b);
        }
        Cookies::File(f) => {
            c.arg("--cookies").arg(f);
        }
    }
    c.arg("-o").arg(template).arg(watch(video));
    c
}

#[cfg(test)]
mod tests {
    use super::*;

    fn lines(all: &[&str]) -> Vec<String> {
        all.iter().map(|l| (*l).to_owned()).collect()
    }

    const AGE: &str = "ERROR: [youtube] abc: Sign in to confirm your age. This video may be inappropriate for some users.";

    #[test]
    fn song_and_artist_from_the_video_title() {
        let t = |title, artist| tidy(title, artist);
        let want = |a: &str, b: &str| (a.to_owned(), b.to_owned());
        assert_eq!(
            t("Banda X - Canção (Official Video) [4K]", "BandaXVEVO"),
            want("Canção", "Banda X")
        );
        assert_eq!(t("Canção | Banda X", "Banda X"), want("Canção", "Banda X"));
        assert_eq!(
            t("Canção (Ao Vivo)", "Banda X"),
            want("Canção (Ao Vivo)", "Banda X")
        );
        let json =
            serde_json::json!({"title": "x", "track": "Canção", "artist": "Banda", "duration": 61});
        let got = read_about(&json);
        assert_eq!(
            (&*got.title, &*got.artist, got.seconds),
            ("Canção", "Banda", 61.0)
        );
    }

    #[test]
    fn reads_the_choice() {
        let c = |how, file| Cookies::from_config(how, file);
        assert_eq!(c(None, None), Cookies::Off);
        assert_eq!(c(Some("firefox"), None), Cookies::Browser("firefox".into()));
        // Só os navegadores conhecidos: nada do config.json vira argumento solto.
        assert_eq!(c(Some("--exec calc"), None), Cookies::Off);
        assert_eq!(c(Some("file"), None), Cookies::Off);
        assert_eq!(
            c(Some("file"), Some("C:/c.txt")),
            Cookies::File("C:/c.txt".into())
        );
    }

    #[test]
    fn passes_the_cookies_only_when_chosen() {
        let args = |cookies| {
            let c = ytdlp(
                Path::new("t"),
                Path::new("u"),
                "v",
                &cookies,
                Path::new("w"),
            );
            let all: Vec<String> = c
                .get_args()
                .map(|a| a.to_string_lossy().into_owned())
                .collect();
            all
        };
        let off = args(Cookies::Off);
        assert!(!off.iter().any(|a| a.contains("cookies")));
        let edge = args(Cookies::Browser("edge".into()));
        let at = edge
            .iter()
            .position(|a| a == "--cookies-from-browser")
            .unwrap();
        assert_eq!(edge[at + 1], "edge");
        let file = args(Cookies::File("w/cookies.txt".into()));
        let at = file.iter().position(|a| a == "--cookies").unwrap();
        assert_eq!(file[at + 1], "w/cookies.txt");
        // O endereço continua por último.
        assert!(file.last().unwrap().ends_with("watch?v=v"));
    }

    #[test]
    fn tells_age_restriction_and_cookie_failures() {
        let off = Cookies::Off;
        let firefox = Cookies::Browser("firefox".into());
        let age = lines(&["[youtube] abc: Downloading webpage", AGE]);
        assert_eq!(
            why(&age, &off, AGE),
            Some(PrepError::AgeRestricted {
                account: false,
                detail: AGE.into()
            })
        );
        assert!(matches!(
            why(&age, &firefox, AGE),
            Some(PrepError::AgeRestricted { account: true, .. })
        ));
        let chrome = lines(&[
            "WARNING: failed to decrypt with DPAPI. See https://github.com/yt-dlp/yt-dlp/issues/10927",
            AGE,
        ]);
        let got = why(&chrome, &Cookies::Browser("chrome".into()), AGE);
        assert!(matches!(got, Some(PrepError::Cookies(d)) if d.contains("DPAPI")));
        let locked = lines(&["ERROR: Could not copy Chrome cookie database. See https://x"]);
        assert!(matches!(
            why(&locked, &firefox, "x"),
            Some(PrepError::Cookies(_))
        ));
        let bad = lines(&["ERROR: 'c.txt' does not look like a Netscape format cookies file"]);
        let file = Cookies::File("c.txt".into());
        assert!(matches!(why(&bad, &file, "x"), Some(PrepError::Cookies(_))));
        // Outras falhas seguem o caminho de sempre (atualiza o yt-dlp e tenta de novo).
        let other = lines(&["ERROR: [youtube] abc: Video unavailable"]);
        assert_eq!(why(&other, &firefox, "x"), None);
        assert_eq!(why(&other, &off, "x"), None);
    }
}
