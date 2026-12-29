//! Canta uma música sem interface, para comparar a nota ao vivo com a calculada depois.
//!
//! `KOQ_DATA=PASTA cargo run --release -p koq-api --example sing -- MUSICA.txt [--voice VOZ.flac]
//! [--output NOME] [--seconds S] [--gain 0..1] [--tone N] [--speed %] [--record]`
//!
//! Com `--voice`, toca a voz gravada no lugar da música e ouve a própria saída: não precisa de microfone.

use koq_api::stage::{Options, Running};
use std::time::{Duration, Instant};

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let get = |name: &str| {
        let i = args.iter().position(|a| a == name)?;
        args.get(i + 1).cloned()
    };
    let txt = args.first().expect("falta o .txt");
    let number = |name: &str| get(name).map(|v| v.parse::<f64>().expect("número"));
    let voice = get("--voice");
    let options = Options {
        loopback: voice.is_some(),
        music: voice.map(Into::into),
        output: get("--output"),
    };
    let stage = Running::open(txt.into(), None, options).expect("abrir");
    let view = stage.view().expect("música");
    println!(
        "{} - {} | {:.1} s | {} -> {}",
        view.artist, view.title, view.seconds, view.microphone, view.output
    );
    let (tone, speed) = (number("--tone"), number("--speed"));
    if tone.is_some() || speed.is_some() {
        let (tone, speed) = (tone.unwrap_or(0.0) as i32, speed.unwrap_or(100.0) as u32);
        stage.set_tone(tone, speed).expect("mudar o tom");
    }
    stage.set_volumes(number("--gain").unwrap_or(1.0) as f32, 0.0);
    let record = args.iter().any(|a| a == "--record");
    stage.sing(record);
    let until = number("--seconds").unwrap_or(f64::INFINITY);
    let (start, mut slowest, mut back, mut last) = (Instant::now(), 0.0f64, 0.0f64, 0.0f64);
    loop {
        let asked = Instant::now();
        let f = stage.frame(4.0, 0.1);
        slowest = slowest.max(asked.elapsed().as_secs_f64() * 1e3);
        if last - f.t > 0.002 {
            println!("voltou {:.1} ms em {:.3} s", (last - f.t) * 1e3, f.t);
        }
        back = back.max(last - f.t);
        last = f.t;
        if f.ended || f.lost || f.t > until {
            println!(
                "fim em {:.2} s (relógio {:.2} s), acabou: {}, áudio perdido: {}",
                f.t,
                start.elapsed().as_secs_f64(),
                f.ended,
                f.lost
            );
            break;
        }
        std::thread::sleep(Duration::from_millis(16));
    }
    println!(
        "retrato mais lento {slowest:.2} ms, maior volta do tempo {:.2} ms",
        back * 1e3
    );
    let o = stage.outcome().expect("resultado");
    println!(
        "nota {} precisão {:.4} cobertura {:.4} pulos {} douradas {}/{} desvio {:?}",
        o.points, o.precision, o.coverage, o.jumps, o.golden, o.golden_total, o.cents
    );
    let saved = stage
        .save(true, true)
        .map(|s| (s.removed, s.session, s.upload));
    println!("gravações antigas apagadas, sessão, ranking online: {saved:?}");
}
