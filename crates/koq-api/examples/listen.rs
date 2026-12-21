//! Ouve e exporta uma gravação sem interface, e prepara a música dela em outro tom.
//!
//! `KOQ_DATA=PASTA cargo run --release -p koq-api --example listen -- GRAVACAO.json [--tone N [--speed %]]`

use koq_api::api::recordings::{Playback, busy_progress, voice_settings};
use koq_api::stage::{Options, Running};
use std::time::{Duration, Instant};

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let json = args.first().expect("falta o .json");
    let start = Instant::now();
    let p = Playback::open(json.clone()).expect("abrir");
    let view = p.view().expect("gravação");
    println!(
        "{} - {} | {:?} {} | {:?} pontos, tom {} | mudou: {} | abriu em {:.1} s",
        view.song.artist,
        view.song.title,
        view.singer,
        view.started_at,
        view.points,
        view.song.tone,
        view.music_changed,
        start.elapsed().as_secs_f64()
    );
    let start = Instant::now();
    p.analyze();
    let all = p.frame(1e6, 1e6);
    let voiced = all.curve_pitch.iter().filter(|p| !p.is_nan()).count();
    println!(
        "curva de {} pontos ({voiced} com voz), {} trechos certos, em {:.1} s",
        all.curve_t.len(),
        all.hits.len() / 3,
        start.elapsed().as_secs_f64()
    );
    p.seek(30.0);
    p.play();
    std::thread::sleep(Duration::from_secs(3));
    let f = p.frame(0.0, 0.0);
    println!(
        "3 s depois de tocar em 30 s: {:.2} s, perdido: {}",
        f.t, f.lost
    );
    p.pause();
    for (effects, music, mp3) in [
        (false, false, false),
        (true, true, false),
        (true, true, true),
    ] {
        let mut v = voice_settings().expect("ajustes");
        v.enabled = effects;
        p.set_voice(v, 3);
        let start = Instant::now();
        let suffix = format!("teste {effects}");
        let file = p.export(music, mp3, suffix).expect("exportar");
        println!("{file} em {:.1} s", start.elapsed().as_secs_f64());
    }
    p.close();

    let Some(i) = args.iter().position(|a| a == "--tone") else {
        return;
    };
    let tone = args[i + 1].parse().expect("tom");
    let speed = args.iter().position(|a| a == "--speed");
    let speed = speed.map_or(100, |i| args[i + 1].parse().expect("andamento"));
    let text = std::fs::read_to_string(json).expect("json");
    let meta: serde_json::Value = serde_json::from_str(&text).expect("json");
    let txt = meta["song_txt"].as_str().expect("música");
    let stage = Running::open(txt.into(), None, Options::default()).expect("abrir");
    let before = stage.view().expect("música");
    println!(
        "tom {tone}, andamento {speed}% pronto antes: {}",
        stage.tone_ready(tone, speed)
    );
    let start = Instant::now();
    std::thread::scope(|s| {
        let job = s.spawn(|| stage.set_tone(tone, speed));
        let mut shown = 0.0;
        while !job.is_finished() {
            let done = busy_progress().unwrap_or(0.0);
            if done - shown > 0.2 {
                println!(
                    "  {:.0}% em {:.1} s",
                    done * 100.0,
                    start.elapsed().as_secs_f64()
                );
                shown = done;
            }
            std::thread::sleep(Duration::from_millis(50));
        }
        job.join().expect("thread").expect("mudar o tom");
    });
    let after = stage.view().expect("música");
    println!(
        "preparado em {:.1} s; primeira nota {} -> {} ({:.2} s -> {:.2} s); pronto agora: {}",
        start.elapsed().as_secs_f64(),
        before.notes[0].pitch,
        after.notes[0].pitch,
        before.notes[0].start,
        after.notes[0].start,
        stage.tone_ready(tone, speed)
    );
}
