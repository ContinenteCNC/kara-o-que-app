//! yt-dlp e Deno, baixados dos sites oficiais na primeira vez. Sem um interpretador de JavaScript o
//! yt-dlp não lê o YouTube.

use crate::run::run;
use crate::{PrepError, Progress, Report, Step, fetch};
use std::ffi::OsString;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::atomic::AtomicBool;

const YTDLP: &str = "https://github.com/yt-dlp/yt-dlp/releases/latest/download/";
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
pub(crate) fn install(
    data: &Path,
    progress: Progress,
    cancel: &AtomicBool,
) -> Result<(), PrepError> {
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
pub(crate) fn download(
    data: &Path,
    uvr: &Path,
    video: &str,
    to: &Path,
    progress: Progress,
    cancel: &AtomicBool,
) -> Result<PathBuf, PrepError> {
    let tools = folder(data);
    let out = to.join("mix.mp3");
    let on_line = |line: &str| {
        if let Some(percent) = line.strip_prefix("PCT") {
            if let Ok(p) = percent.trim().trim_end_matches('%').parse::<f64>() {
                progress(Report::new(Step::Downloading, Some(p / 100.0)));
            }
        } else if line.starts_with("[ExtractAudio]") {
            progress(Report::new(Step::Converting, None));
        }
    };
    let mut failure = String::new();
    for attempt in 0..2 {
        progress(Report::new(Step::Downloading, None));
        let end = run(&mut ytdlp(&tools, uvr, video, to), cancel, on_line, || {})?;
        if end.status.success() && out.is_file() {
            return Ok(out);
        }
        failure = end.error();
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

fn ytdlp(tools: &Path, uvr: &Path, video: &str, to: &Path) -> Command {
    let mut deno = OsString::from("deno:");
    deno.push(tools.join("deno.exe"));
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
        .arg(deno)
        .arg("--ffmpeg-location")
        .arg(uvr.join("ffmpeg.exe"))
        .args(["-f", "bestaudio/best", "-x"])
        .args(["--audio-format", "mp3", "--audio-quality", "0"])
        .arg("-o")
        .arg(template)
        .arg(format!("https://www.youtube.com/watch?v={video}"));
    c
}
