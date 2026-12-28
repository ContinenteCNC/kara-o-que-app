//! Confere a análise com a do Studio em Python: `cargo run --release -p koq-studio --example parity -- PASTA`, com a
//! pasta feita por `scripts/compare_studio.py`.

use koq_studio::align::{Emissions, Vocab, align};
use koq_studio::criteria::Criteria;
use koq_studio::curve::{Curve, Track};
use koq_studio::notes::{Source, build};
use koq_studio::words::{Lang, parse};
use koq_studio::{edit, txt};
use serde::Deserialize;
use std::collections::HashMap;
use std::path::Path;

type Syl = (String, usize, usize, f64, f64, f64, f64);
type Sung = (String, f64, f64, usize, usize, Vec<(f64, f64, f64)>);

#[derive(Deserialize)]
struct Song {
    name: String,
    lang: String,
    text: String,
    lines: Vec<Vec<Vec<String>>>,
    vocab: HashMap<String, usize>,
    symbols: usize,
    gate: f64,
    syls: Vec<Syl>,
    notes: Vec<Sung>,
}

fn floats<const N: usize, T>(path: &Path, of: fn([u8; N]) -> T) -> Vec<T> {
    let bytes = std::fs::read(path).unwrap();
    bytes.as_chunks::<N>().0.iter().map(|b| of(*b)).collect()
}

fn near(a: f64, b: f64) -> bool {
    (a - b).abs() < 1e-6
}

fn source(s: Source) -> &'static str {
    match s {
        Source::Curve => "curva",
        Source::Second => "detector2",
        Source::Repeat => "repeticao",
        Source::Neighbour => "vizinhas",
        Source::Chosen => "claude",
        Source::None => "nenhuma",
    }
}

fn main() {
    let dir = std::env::args().nth(1).expect("falta a pasta");
    let mut files: Vec<_> = std::fs::read_dir(dir)
        .unwrap()
        .map(|f| f.unwrap().path())
        .filter(|p| p.extension().is_some_and(|e| e == "json"))
        .collect();
    files.sort();
    let c = Criteria::default();
    let mut total = [0usize; 8];
    for path in files {
        let s: Song = serde_json::from_str(&std::fs::read_to_string(&path).unwrap()).unwrap();
        let lang = if s.lang == "pt" {
            Lang::Portuguese
        } else {
            Lang::English
        };
        let lines = parse(&s.text, lang, &c);
        let words = |l: &Vec<Vec<Vec<String>>>| l.iter().flatten().cloned().collect::<Vec<_>>();
        let (ours, theirs) = (words(&lines), words(&s.lines));
        let split = ours.iter().zip(&theirs).filter(|(a, b)| a != b).count()
            + ours.len().abs_diff(theirs.len());
        for (a, b) in ours.iter().zip(&theirs).filter(|(a, b)| a != b).take(3) {
            println!("    palavra {a:?} x {b:?}");
        }

        let e = Emissions {
            values: floats(&path.with_extension("emis"), f32::from_le_bytes),
            symbols: s.symbols,
        };
        let started = std::time::Instant::now();
        let vocab = Vocab::new(s.vocab.clone()).unwrap();
        let syls = align(&e, &vocab, &s.lines, &c);
        let aligned = started.elapsed();
        let same = |(a, b): &(&koq_studio::align::Syl, &Syl)| {
            a.text == b.0
                && (a.line, a.word) == (b.1, b.2)
                && near(a.start, b.3)
                && near(a.vowel, b.4)
                && near(a.coda.unwrap_or(0.0), b.5)
                && (a.score - b.6).abs() < 1e-4
        };
        let moved = syls.iter().zip(&s.syls).filter(|p| !same(p)).count()
            + syls.len().abs_diff(s.syls.len());

        let raw = floats(&path.with_extension("curve"), f64::from_le_bytes);
        let n = raw.len() / 5;
        let part = |i: usize| raw[i * n..(i + 1) * n].to_vec();
        let track = |i| Track {
            pitch: part(i),
            conf: part(i + 1),
        };
        let curve = Curve {
            main: track(0),
            level: part(2),
            second: track(3),
            gate: s.gate,
        };
        let started = std::time::Instant::now();
        let sung = build(&syls, &curve, &c);
        let built = started.elapsed();
        let mut wrong = 0;
        for (a, b) in sung.iter().zip(&s.notes) {
            let parts = a.parts.len() == b.5.len()
                && a.parts
                    .iter()
                    .zip(&b.5)
                    .all(|(x, y)| near(x.start, y.0) && near(x.end, y.1) && near(x.pitch, y.2));
            let rest = source(a.source) == b.0
                && near(a.end, b.1)
                && (a.conf - b.2).abs() < 1e-4
                && (a.melody, a.voted) == (b.3, b.4);
            if !parts || !rest {
                wrong += 1;
                if wrong <= 2 {
                    println!(
                        "    {} {:.2}: {:?} {} {:.3} {:.4} {} {}\n      x {:?}",
                        a.syl.text,
                        a.syl.start,
                        a.parts
                            .iter()
                            .map(|p| (p.start, p.end, p.pitch))
                            .collect::<Vec<_>>(),
                        source(a.source),
                        a.end,
                        a.conf,
                        a.melody,
                        a.voted,
                        b
                    );
                }
            }
        }
        wrong += sung.len().abs_diff(s.notes.len());

        let file = edit::lines(&edit::boxes(&sung))
            .ok()
            .and_then(|l| txt::write(&l, &[("TITLE", "t")], c.bpm));
        let expected = std::fs::read_to_string(path.with_extension("out")).unwrap();
        let rows = file.as_deref().map_or(9999, |f| {
            f.lines()
                .zip(expected.lines())
                .filter(|(a, b)| a != b)
                .count()
                + f.lines().count().abs_diff(expected.lines().count())
        });
        println!(
            "{:44} palavras {split}/{}  encaixe {moved}/{}  notas {wrong}/{}  .txt {rows}  ({aligned:.0?}, {built:.0?})",
            s.name.chars().take(44).collect::<String>(),
            theirs.len(),
            s.syls.len(),
            s.notes.len()
        );
        let sums = [
            split,
            theirs.len(),
            moved,
            s.syls.len(),
            wrong,
            s.notes.len(),
            rows,
            1,
        ];
        for (t, x) in total.iter_mut().zip(sums) {
            *t += x;
        }

        let voice = path.with_extension("voice");
        if voice.exists() {
            let started = std::time::Instant::now();
            let read = Curve::read(&floats(&voice, f32::from_le_bytes), &c);
            let took = started.elapsed();
            let off = |a: &Track, b: &Track, limit: f64| {
                // A cada 8 pontos há um a igual distância de dois quadros do SwiftF0: vale qualquer um dos dois.
                let both: Vec<_> = (0..n.min(a.pitch.len()))
                    .filter(|i| i % 8 != 4)
                    .filter(|i| a.conf[*i] >= limit || b.conf[*i] >= limit)
                    .collect();
                let far = |i: &&usize| {
                    (a.pitch[**i] - b.pitch[**i]).abs() > 0.01
                        || (a.conf[**i] - b.conf[**i]).abs() > 0.01
                };
                (both.iter().filter(far).count(), both.len())
            };
            println!(
                "    curva: pontos {} x {n}, SwiftF0 {:?}, YIN {:?}, limite {:.6} x {:.6} ({took:.1?})",
                read.len(),
                off(&read.main, &curve.main, c.conf),
                off(&read.second, &curve.second, c.fill_conf),
                read.gate,
                curve.gate
            );
        }
    }
    println!(
        "TOTAL de {} músicas: palavras {}/{}, encaixe {}/{}, notas {}/{}, linhas do .txt {}",
        total[7], total[0], total[1], total[2], total[3], total[4], total[5], total[6]
    );
}
