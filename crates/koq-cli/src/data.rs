//! Banco, configurações, importação do 1.x e gravações, sem interface.

use crate::args::Args;
use crate::audio::{pump, report, start, temp_wav};
use koq_audio::output::{Command, Song as Playing, Track};
use koq_audio::record::Recorder;
use koq_audio::worker::MicBlock;
use koq_core::ultrastar::Song;
use koq_store::StoreError;
use koq_store::config::Config;
use koq_store::db::Db;
use koq_store::recordings::{self, FileMark, Meta, Recording};
use std::path::{Path, PathBuf};
use std::sync::Arc;
use std::time::Duration;

/// Taxa máxima das gravações, como no 1.x: acima disso a voz não ganha nada e o arquivo cresce 4x.
const MAX_RATE: u32 = 48_000;

type Res = Result<(), String>;

fn text(e: impl std::fmt::Debug) -> String {
    format!("{e:?}")
}

fn data(args: &Args) -> PathBuf {
    args.get("data")
        .map_or_else(koq_store::data_dir, PathBuf::from)
}

fn config(args: &Args) -> Config {
    Config::open(&data(args).join("config.json"))
}

fn db(args: &Args) -> Result<Db, String> {
    Db::open(&data(args).join("karaoke.db")).map_err(text)
}

pub fn import(args: &Args) -> Res {
    let old = args
        .get("from")
        .map_or_else(koq_store::old_data_dir, PathBuf::from);
    let n = koq_store::import::import(&old, &mut db(args)?, &mut config(args)).map_err(text)?;
    println!(
        "de {} para {}: {} cantores, {} sessões, {} tons e volumes, {} configurações",
        old.display(),
        data(args).display(),
        n.users,
        n.sessions,
        n.per_song,
        n.settings
    );
    Ok(())
}

/// Uma sessão por linha, da mais nova para a mais antiga, com `;` entre os campos.
pub fn history(args: &Args) -> Res {
    let db = db(args)?;
    let user = match args.get("user") {
        Some(n) => Some(
            db.find_user(&n)
                .map_err(text)?
                .ok_or("cantor não encontrado")?
                .id,
        ),
        None => None,
    };
    let opt = |v: Option<f64>| v.map_or(String::new(), |v| v.to_string());
    for s in db
        .history(user, args.first().map(Path::new))
        .map_err(text)?
    {
        println!(
            "{};{};{};{};{};{};{};{};{};{};{}",
            s.started_at,
            s.user_name.unwrap_or_default(),
            s.score.map_or(String::new(), |v| v.to_string()),
            opt(s.precision),
            opt(s.coverage),
            s.calc,
            u8::from(s.completed),
            u8::from(s.ranked),
            s.transpose,
            s.recording_deleted_at.unwrap_or_default(),
            s.song_txt
        );
    }
    Ok(())
}

pub fn top(args: &Args) -> Res {
    let song = args.first().ok_or("qual .txt?")?;
    for r in db(args)?.top(Path::new(&song), 8).map_err(text)? {
        println!("{};{};{};{}", r.user_name, r.score, r.transpose, r.last_at);
    }
    Ok(())
}

pub fn list(args: &Args) -> Res {
    let config = config(args);
    let mut folders = vec![recordings::folder(&config, &data(args))];
    folders.extend(recordings::old_folders(&config));
    let all = recordings::list(&folders);
    for r in recordings::of(all, None, args.get("user").as_deref()) {
        print_recording(&r);
    }
    Ok(())
}

fn print_recording(r: &Recording) {
    println!(
        "{};{};{} - {};{:.1} s;nota {};{:.1} MB;{:?};{}",
        r.meta.started_at,
        r.meta.user.as_deref().unwrap_or(""),
        r.meta.artist,
        r.meta.title,
        r.meta.sung_seconds,
        r.meta.points().map_or("--".into(), |p| p.to_string()),
        r.bytes as f64 / 1_048_576.0,
        r.problem(),
        r.flac.display()
    );
}

/// Abre uma gravação e salva outra igual com o nosso FLAC e o nosso JSON.
pub fn resave(args: &Args) -> Res {
    let old = Recording::open(Path::new(&args.first().ok_or("qual .json?")?)).map_err(text)?;
    let rate = old.meta.samplerate;
    let voice: Vec<f32> = koq_media::decode::load_stereo(&old.flac, rate)
        .map_err(text)?
        .as_chunks::<2>()
        .0
        .iter()
        .map(|f| f[0])
        .collect();
    let dir = args.get("dir").ok_or("falta --dir PASTA")?;
    print_recording(&write(Path::new(&dir), old.meta, &voice, rate)?);
    Ok(())
}

fn write(dir: &Path, meta: Meta, voice: &[f32], rate: u32) -> Result<Recording, String> {
    recordings::save(dir, meta, |p| {
        koq_media::flac::write_mono(p, voice, rate)
            .map_err(|e| StoreError::Io(std::io::Error::other(format!("{e:?}"))))
    })
    .map_err(text)
}

/// Toca a música e grava o microfone, como o programa vai fazer.
pub fn record(args: &Args) -> Res {
    let txt = PathBuf::from(args.first().ok_or("qual .txt?")?);
    let song = Song::parse(&std::fs::read(&txt).map_err(text)?).map_err(text)?;
    let file = |tags: &[&str]| {
        let name = tags.iter().find_map(|t| song.tag(t))?;
        Some(txt.with_file_name(name)).filter(|p| p.is_file())
    };
    let (instrumental, mix) = (file(&["INSTRUMENTAL"]), file(&["MP3", "AUDIO"]));
    let music = instrumental
        .as_ref()
        .or(mix.as_ref())
        .ok_or("não achei o áudio da música")?;
    let volume = args.number("volume")?.unwrap_or(1.0) as f32;
    let hardware_ms = args.number("hardware-ms")?.unwrap_or(0.0);

    let (mut engine, mut worker) = start(args)?;
    worker.hardware_s = hardware_ms / 1000.0;
    let mut samples = koq_media::decode::load_stereo(music, engine.out_rate).map_err(text)?;
    for s in &mut samples {
        *s *= volume;
    }
    let track = Track { samples };
    let frames = track.frames();
    let total = frames as f64 / f64::from(engine.out_rate);
    let from = args.number("from")?.unwrap_or(0.0).clamp(0.0, total);
    let seconds = args.number("seconds")?.unwrap_or(total - from);
    let wav = temp_wav(args);
    let mut rec = Recorder::create(&wav, engine.in_rate).map_err(text)?;
    let started_at = koq_store::now();
    engine.control.send(Command::Load(Playing {
        instrumental: Arc::new(track),
        vocal: None,
        looped: false,
    }));
    engine
        .control
        .send(Command::Seek((from * f64::from(engine.out_rate)) as u64));
    engine.control.send(Command::Play);
    let mut failed = None;
    let mut sink = |b: MicBlock| {
        if let Err(e) = rec.write(&b) {
            failed.get_or_insert(e);
        }
    };
    let limit = Duration::from_secs_f64(seconds);
    pump(&engine, &mut worker, limit, &mut sink, |_| false)?;
    if let Some(e) = failed {
        return Err(text(e));
    }
    report(&engine, &worker);
    let rate = engine.out_rate.min(MAX_RATE);
    let scale = f64::from(rate) / f64::from(engine.out_rate);
    let length = (frames as f64 * scale).round() as usize;
    let (out_ms, in_ms) = engine.timing.reported_ms();
    let latency_ms = hardware_ms + out_ms + in_ms;
    let latency = (latency_ms / 1000.0 * f64::from(rate)).round() as i64;
    let take = rec.finish(length, scale).map_err(text)?;
    if !args.has("wav") {
        let _ = std::fs::remove_file(&wav);
    }
    let sung: i64 = take.segments.iter().map(|s| s[1]).sum();
    if sung == 0 {
        return Err("nada foi gravado".into());
    }
    let mark = |p: &Option<PathBuf>| p.as_deref().map(FileMark::of).transpose().map_err(text);
    let mut meta = Meta {
        song_txt: std::path::absolute(&txt).map_err(text)?,
        artist: song.tag("ARTIST").unwrap_or("?").into(),
        title: song.tag("TITLE").unwrap_or("?").into(),
        instrumental: mark(&instrumental)?,
        vocals_original: mark(&file(&["VOCALS"]))?,
        mix: mark(&mix)?,
        user: args.get("user"),
        started_at,
        finished_at: Some(koq_store::now()),
        samplerate: rate,
        channels: 1,
        length_samples: length as u64,
        sung_seconds: (sung as f64 / f64::from(rate) * 100.0).round() / 100.0,
        retakes: take.retakes(),
        // O 1.x anota o ponto da música quando a voz chega; o nosso já vem sem a latência.
        segments: take
            .segments
            .iter()
            .map(|s| [s[0] + latency, s[1]])
            .collect(),
        latency_applied_samples: latency,
        latency_applied_ms: (latency_ms * 100.0).round() / 100.0,
        karaoke_version: Some(koq_core::VERSION.into()),
        ..Meta::default()
    };
    for (key, value) in [
        ("program", "kara-o-que"),
        ("input_device", &engine.in_name),
        ("output_device", &engine.out_name),
    ] {
        meta.other.insert(key.into(), value.into());
    }
    let dir = args.get("dir").map_or_else(
        || recordings::folder(&config(args), &data(args)),
        PathBuf::from,
    );
    print_recording(&write(&dir, meta, &take.voice, rate)?);
    Ok(())
}
