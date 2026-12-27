//! Curva da voz original pelo YIN e pelo SwiftF0, contra as notas do `.txt`. Só mostra números; nada é salvo.
//! `cargo run --release -p koq-cli --example original_curve -- PASTA [QUANTAS]`
//! Uma música de cada artista, espalhadas pela lista.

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

/// Onde as duas têm altura dentro de uma nota: % de acerto de cada uma. Depois, % de acerto da segunda onde só ela tem.
fn together(yin: &Curve, swift: &Curve, song: &Song) {
    let (mut both, mut first, mut second, mut alone, mut right) = (0u32, 0u32, 0u32, 0u32, 0u32);
    for (i, p) in swift.pitch.iter().enumerate() {
        let t = i as f64 * swift.hop_s;
        let note = song
            .notes
            .iter()
            .find(|n| n.kind.pitched() && (n.start..n.end).contains(&t));
        let (Some(note), false) = (note, p.is_nan()) else {
            continue;
        };
        let hit = |p: f32| {
            let error = f64::from(p) - f64::from(note.pitch);
            u32::from((error - 12.0 * (error / 12.0).round()).abs() <= 0.5)
        };
        let other = yin.pitch.get((t / yin.hop_s).round() as usize);
        if let Some(other) = other.filter(|p| !p.is_nan()) {
            both += 1;
            first += hit(*other);
            second += hit(*p);
        } else {
            alone += 1;
            right += hit(*p);
        }
    }
    let part = |n: u32, of: u32| 100.0 * f64::from(n) / f64::from(of.max(1));
    println!(
        "  onde os dois têm altura: YIN {:.1}, SwiftF0 {:.1}; onde só o SwiftF0 tem: {:.1}",
        part(first, both),
        part(second, both),
        part(right, alone),
    );
}

fn main() {
    let mut args = std::env::args().skip(1);
    let folder = args.next().expect("qual pasta de músicas?");
    let most = args
        .next()
        .map_or(usize::MAX, |n| n.parse().expect("quantas?"))
        .max(1);
    let mut done = 0;
    let mut all = songs::scan(&[folder.into()]);
    let mut seen = std::collections::HashSet::new();
    all.retain(|e| seen.insert(e.artist.to_lowercase()));
    let step = (all.len() / most).max(1);
    for entry in all.into_iter().step_by(step) {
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
        together(&yin, &swift, &song);
        if done == most {
            break;
        }
    }
}
