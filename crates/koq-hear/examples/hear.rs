//! Confere as redes com as do Studio em Python: `cargo run --release -p koq-hear --example hear -- MODELOS PASTA
//! [letters|whisper] [cpu]`, com a pasta feita por `scripts/compare_studio.py`.

use koq_hear::{Aligner, Place, Whisper};
use koq_studio::align::{Emissions, align};
use koq_studio::criteria::Criteria;
use koq_studio::order::guess;
use koq_studio::words::{Lang, clean, parse};
use serde_json::Value;
use std::path::{Path, PathBuf};
use std::time::Instant;

fn floats(path: &Path) -> Vec<f32> {
    let bytes = std::fs::read(path).unwrap();
    bytes
        .as_chunks::<4>()
        .0
        .iter()
        .map(|b| f32::from_le_bytes(*b))
        .collect()
}

fn letters(models: &Path, songs: &[PathBuf], place: Place) {
    let c = Criteria::default();
    for (lang, code) in [(Lang::English, "en"), (Lang::Portuguese, "pt")] {
        let mut net: Option<Aligner> = None;
        for path in songs {
            let s: Value = serde_json::from_slice(&std::fs::read(path).unwrap()).unwrap();
            if s["lang"] != code {
                continue;
            }
            let started = Instant::now();
            let net = net.get_or_insert_with(|| Aligner::open(models, lang, place).unwrap());
            let opened = started.elapsed();
            let voice = floats(&path.with_extension("voice"));
            let ours = net.hear(&voice, &c, |_| true).unwrap().unwrap();
            let took = started.elapsed() - opened;
            let theirs = Emissions {
                values: floats(&path.with_extension("emis")),
                symbols: ours.symbols,
            };
            let lines = parse(s["text"].as_str().unwrap(), lang, &c);
            let a = align(&ours, net.vocab(), &lines, &c);
            let b = align(&theirs, net.vocab(), &lines, &c);
            let mut gaps: Vec<f64> = a
                .iter()
                .zip(&b)
                .map(|(x, y)| (x.start - y.start).abs())
                .collect();
            gaps.sort_by(f64::total_cmp);
            println!(
                "{:40} {:?} quadros {} x {}, sílabas {}, fora do lugar {}, pior {:.2} s (abrir {opened:.1?}, ouvir {took:.1?})",
                s["name"].as_str().unwrap(),
                net.place(),
                ours.frames(),
                theirs.frames(),
                a.len(),
                gaps.iter().filter(|g| **g > 1e-6).count(),
                gaps.last().unwrap()
            );
        }
    }
}

/// Linhas iguais e na mesma ordem.
fn common(a: &[&String], b: &[String]) -> usize {
    let mut row = vec![0; b.len() + 1];
    for x in a {
        let mut before = 0;
        for (j, y) in b.iter().enumerate() {
            let up = row[j + 1];
            row[j + 1] = if *x == y { before + 1 } else { up.max(row[j]) };
            before = up;
        }
    }
    row[b.len()]
}

fn whisper(models: &Path, songs: &[PathBuf], place: Place) {
    let c = Criteria::default();
    let started = Instant::now();
    let mut net = Whisper::open(models, place).unwrap();
    println!("{:?}, abriu em {:.1?}", net.place(), started.elapsed());
    for path in songs {
        let s: Value = serde_json::from_slice(&std::fs::read(path).unwrap()).unwrap();
        let Some(theirs) = s["heard"].as_array() else {
            continue;
        };
        let voice = floats(&path.with_extension("voice"));
        let started = Instant::now();
        let lang = net.language(&voice, 3, &c).unwrap();
        let known = started.elapsed();
        let ours = net
            .transcribe(&voice, s["lang"].as_str().unwrap(), &c, |_| true)
            .unwrap()
            .unwrap();
        let took = started.elapsed() - known;
        let theirs: Vec<_> = theirs
            .iter()
            .map(|h| koq_studio::order::Heard {
                start: h[0].as_f64().unwrap(),
                end: h[1].as_f64().unwrap(),
                text: h[2].as_str().unwrap().to_owned(),
            })
            .collect();
        let equal = |h: &koq_studio::order::Heard| {
            theirs
                .iter()
                .any(|t| t.text == h.text && (t.start - h.start).abs() < 0.05)
        };
        // A letra com cada linha uma vez só: a ordem tem de sair do que foi ouvido.
        let sung = clean(s["text"].as_str().unwrap());
        let mut lines: Vec<String> = Vec::new();
        for l in &sung {
            if !lines.contains(l) {
                lines.push(l.clone());
            }
        }
        let right = |h| {
            let got = guess(h, &lines, &c);
            let same = common(&got.iter().map(|x| &lines[x.0]).collect::<Vec<_>>(), &sung);
            format!("{same} de {} (saíram {})", sung.len(), got.len())
        };
        println!(
            "{:40} idioma {lang:?} em {known:.1?}; trechos {} x {}, iguais {}; linhas no lugar: {} x {} ({took:.1?})",
            s["name"].as_str().unwrap(),
            ours.len(),
            theirs.len(),
            ours.iter().filter(|h| equal(h)).count(),
            right(&ours),
            right(&theirs)
        );
        for h in ours.iter().filter(|h| !equal(h)).take(0) {
            println!("    nosso  {:6.2} {:6.2} {}", h.start, h.end, h.text);
            if let Some(t) = theirs.iter().min_by(|a, b| {
                let d = |t: &koq_studio::order::Heard| (t.start - h.start).abs();
                d(a).total_cmp(&d(b))
            }) {
                println!("    deles  {:6.2} {:6.2} {}", t.start, t.end, t.text);
            }
        }
    }
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let models = PathBuf::from(&args[0]);
    let mut songs: Vec<PathBuf> = std::fs::read_dir(&args[1])
        .unwrap()
        .map(|f| f.unwrap().path())
        .filter(|p| p.extension().is_some_and(|e| e == "json"))
        .filter(|p| p.with_extension("voice").exists())
        .collect();
    songs.sort();
    let place = if args.last().is_some_and(|a| a == "cpu") {
        Place::Cpu
    } else {
        Place::Gpu
    };
    match args.get(2).map(String::as_str) {
        Some("whisper") => whisper(&models, &songs, place),
        _ => letters(&models, &songs, place),
    }
}
