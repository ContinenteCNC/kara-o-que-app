//! Curva da voz original pelo YIN e pelo SwiftF0, contra as notas do `.txt`. Só mostra números; nada é salvo.
//! `cargo run --release -p koq-cli --example original_curve -- PASTA [QUANTAS]`

use koq_core::pitch::{Curve, GATE, THRESHOLD};
use koq_core::ultrastar::Song;
use koq_store::songs::{self, Files};
use std::time::Instant;

const RATE: u32 = 48_000;

/// Em % do tempo das notas: sem altura, a até meio semitom (em qualquer oitava) e fora dessa faixa. Depois, saltos de
/// mais de 5 semitons por minuto de nota, quantos a oitava explica, e % do tempo sem nota em que há altura.
fn measure(name: &str, c: &Curve, song: &Song, seconds: f64) {
    let notes: Vec<_> = song.notes.iter().filter(|n| n.kind.pitched()).collect();
    let note = |i: usize| {
        let t = i as f64 * c.hop_s;
        let k = notes.partition_point(|n| n.start <= t).checked_sub(1)?;
        (t < notes[k].end).then_some(k)
    };
    let (mut inside, mut empty, mut hit, mut outside, mut there) = (0u32, 0u32, 0u32, 0u32, 0u32);
    let (mut jumps, mut octaves) = (0u32, 0u32);
    for (i, p) in c.pitch.iter().enumerate() {
        let Some(k) = note(i) else {
            outside += 1;
            there += u32::from(!p.is_nan());
            continue;
        };
        inside += 1;
        if p.is_nan() {
            empty += 1;
            continue;
        }
        let error = f64::from(*p) - f64::from(notes[k].pitch);
        hit += u32::from((error - 12.0 * (error / 12.0).round()).abs() <= 0.5);
        if i > 0 && note(i - 1) == Some(k) {
            let step = f64::from((p - c.pitch[i - 1]).abs());
            if step > 5.0 {
                jumps += 1;
                octaves += u32::from((step - 12.0 * (step / 12.0).round()).abs() < 1.0);
            }
        }
    }
    let part = |n: u32, of: u32| 100.0 * f64::from(n) / f64::from(of.max(1));
    let minutes = f64::from(inside) * c.hop_s / 60.0;
    println!(
        "  {name}: furos {:5.1}  certo {:5.1}  errado {:5.1}  saltos/min {:5.1} (oitava {:5.1})  sem nota {:5.1}  {seconds:.1} s",
        part(empty, inside),
        part(hit, inside),
        part(inside - empty - hit, inside),
        f64::from(jumps) / minutes,
        f64::from(octaves) / minutes,
        part(there, outside),
    );
}

fn main() {
    let mut args = std::env::args().skip(1);
    let folder = args.next().expect("qual pasta de músicas?");
    let most = args
        .next()
        .map_or(usize::MAX, |n| n.parse().expect("quantas?"));
    let mut done = 0;
    for entry in songs::scan(&[folder.into()]) {
        let Some(song) = std::fs::read(&entry.txt)
            .ok()
            .and_then(|b| Song::parse(&b).ok())
        else {
            continue;
        };
        let Some(vocal) = Files::of(&entry.txt, &song).vocals else {
            continue;
        };
        let Ok(stereo) = koq_media::decode::load_stereo(&vocal, RATE) else {
            continue;
        };
        let pairs = stereo.as_chunks::<2>().0.iter();
        let mono: Vec<f32> = pairs.map(|f| (f[0] + f[1]) / 2.0).collect();
        done += 1;
        println!(
            "{done}. {} - {}, {} s",
            entry.artist,
            entry.title,
            mono.len() / RATE as usize
        );
        let from = Instant::now();
        let yin = Curve::extract(&mono, RATE, GATE, THRESHOLD, |_| {});
        measure("YIN    ", &yin, &song, from.elapsed().as_secs_f64());
        let from = Instant::now();
        let swift = Curve::of_voice(&mono, RATE, GATE);
        measure("SwiftF0", &swift, &song, from.elapsed().as_secs_f64());
        if done == most {
            break;
        }
    }
}
