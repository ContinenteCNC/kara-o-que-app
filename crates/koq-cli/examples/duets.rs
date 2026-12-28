//! YIN e SwiftF0 na voz original, só onde o espectro mostra mais de uma voz. Só mostra números.
//! `cargo run --release -p koq-cli --example duets -- PASTA [QUANTAS]`, ou `--dump VOZ.wav SAIDA`.

use koq_core::pitch::{Curve, GATE, THRESHOLD};
use koq_core::score::Scorer;
use koq_core::ultrastar::Song;
use koq_store::songs::{self, Files};
use realfft::RealFftPlanner;
use std::fmt::Write as _;
use std::path::Path;

const RATE: u32 = 48_000;
const SIZE: usize = 4096;
/// Passo em que tudo é comparado (s).
const HOP_S: f64 = 0.016;

/// Parte do som de cada quadro que os harmônicos de uma voz só não explicam (0 a 1).
fn leftover(mono: &[f32], frames: usize) -> Vec<f64> {
    let fft = RealFftPlanner::<f32>::new().plan_fft_forward(SIZE);
    let (mut input, mut output) = (fft.make_input_vec(), fft.make_output_vec());
    let bin = f64::from(RATE) / SIZE as f64;
    let mut out = Vec::new();
    for i in 0..frames {
        let centre = (i as f64 * HOP_S * f64::from(RATE)) as isize;
        for (k, x) in input.iter_mut().enumerate() {
            let at = centre + k as isize - (SIZE / 2) as isize;
            let s = usize::try_from(at).ok().and_then(|a| mono.get(a));
            let w = 0.5 - 0.5 * (std::f32::consts::TAU * k as f32 / SIZE as f32).cos();
            *x = s.copied().unwrap_or(0.0) * w;
        }
        fft.process(&mut input, &mut output)
            .expect("tamanhos fixos");
        let m: Vec<f64> = output.iter().map(|c| f64::from(c.norm())).collect();
        let last = (2500.0 / bin) as usize;
        let top = m[5..last].iter().copied().fold(0.0, f64::max);
        let mut peaks = Vec::new();
        for k in 6..last {
            if m[k] > m[k - 1] && m[k] >= m[k + 1] && m[k] > top * 0.02 {
                let (a, b, c) = (m[k - 1].ln(), m[k].ln(), m[k + 1].ln());
                let shift = 0.5 * (a - c) / (a - 2.0 * b + c);
                peaks.push(((k as f64 + shift) * bin, m[k]));
            }
        }
        let total: f64 = peaks.iter().map(|p| p.1).sum();
        let mut best = 0.0f64;
        for (hz, _) in peaks.iter().take(6) {
            for part in 1..=3 {
                let f0 = hz / f64::from(part);
                if !(70.0..1100.0).contains(&f0) {
                    continue;
                }
                let (mut sum, mut there) = (0.0, std::collections::HashSet::new());
                for (p, size) in &peaks {
                    let n = (p / f0).round().max(1.0);
                    if (p - n * f0).abs() < (0.02 * p).min(0.2 * f0).max(0.6 * bin) {
                        sum += size;
                        there.insert(n as u32);
                    }
                }
                // Uma fundamental grave demais explicaria qualquer acorde, mas com harmônicos faltando.
                let high = there.iter().max().copied().unwrap_or(1).min(8);
                let filled = there.iter().filter(|n| **n <= high).count();
                if filled as f64 >= 0.7 * f64::from(high) {
                    best = best.max(sum);
                }
            }
        }
        out.push(if total > 0.0 { 1.0 - best / total } else { 0.0 });
    }
    // Mediana de 9 quadros: um instante só não é um dueto.
    (0..out.len())
        .map(|i| {
            let mut near = out[i.saturating_sub(4)..(i + 5).min(out.len())].to_vec();
            near.sort_unstable_by(f64::total_cmp);
            near[near.len() / 2]
        })
        .collect()
}

fn at(c: &Curve, i: usize) -> f64 {
    let k = (i as f64 * HOP_S / c.hop_s).round() as usize;
    c.pitch.get(k).map_or(f64::NAN, |p| f64::from(*p))
}

fn load(path: &Path) -> Option<(Vec<f32>, Curve, Curve, Vec<f64>)> {
    let stereo = koq_media::decode::load_stereo(path, RATE).ok()?;
    let pairs = stereo.as_chunks::<2>().0.iter();
    let mono: Vec<f32> = pairs.map(|f| (f[0] + f[1]) / 2.0).collect();
    let yin = Curve::extract(&mono, RATE, GATE, THRESHOLD, |_| {});
    let swift = Curve::of_voice(&mono, RATE, GATE);
    let left = leftover(&mono, swift.pitch.len());
    Some((mono, yin, swift, left))
}

/// Contas de um detector: tempo de nota, sem altura, acerto em qualquer oitava, saltos de oitava como o
/// detector dá e trocas de mais de 3 semitons na tela (já na oitava da nota).
#[derive(Clone, Copy, Default)]
struct Sums {
    time: f64,
    empty: f64,
    hit: f64,
    raw: f64,
    shown: f64,
}

impl Sums {
    fn add(&mut self, o: &Self) {
        self.time += o.time;
        self.empty += o.empty;
        self.hit += o.hit;
        self.raw += o.raw;
        self.shown += o.shown;
    }

    fn line(&self) -> String {
        let minutes = self.time * HOP_S / 60.0;
        let voiced = (self.time - self.empty).max(1.0);
        format!(
            "buracos {:5.1}%  acerto onde há curva {:5.1}%  saltos de oitava/min {:5.1}  trocas de mais de 3 semitons na tela/min {:5.1}",
            100.0 * self.empty / self.time.max(1.0),
            100.0 * self.hit / voiced,
            self.raw / minutes.max(1e-9),
            self.shown / minutes.max(1e-9),
        )
    }
}

fn sums(c: &Curve, song: &Song, chosen: impl Fn(usize) -> bool) -> Sums {
    let scorer = Scorer::new(song, true);
    let notes: Vec<_> = song.notes.iter().filter(|n| n.kind.pitched()).collect();
    let mut s = Sums::default();
    // O último ponto com altura, enquanto o buraco for menor que 0,1 s.
    let mut last: Option<(usize, f64, f64)> = None;
    for i in 0..(c.pitch.len() as f64 * c.hop_s / HOP_S) as usize {
        let t = i as f64 * HOP_S;
        let k = notes.partition_point(|n| n.start <= t).checked_sub(1);
        let Some(note) = k.map(|k| notes[k]).filter(|n| t < n.end && chosen(i)) else {
            last = None;
            continue;
        };
        s.time += 1.0;
        let p = at(c, i);
        if p.is_nan() {
            s.empty += 1.0;
            continue;
        }
        let shown = scorer.fold(t, p);
        s.hit += f64::from(u8::from((shown - f64::from(note.pitch)).abs() <= 0.5));
        if let Some((_, raw, seen)) = last.filter(|l| i - l.0 <= 6) {
            let octave = |a: f64, b: f64| f64::from(u8::from((9.0..15.0).contains(&(a - b).abs())));
            s.raw += octave(p, raw);
            s.shown += f64::from(u8::from((shown - seen).abs() > 3.0));
        }
        last = Some((i, p, shown));
    }
    s
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    if args[0] == "--dump" {
        let (_, yin, swift, left) = load(args[1].as_ref()).expect("não abriu");
        let mut out = String::new();
        for (i, l) in left.iter().enumerate() {
            let t = i as f64 * HOP_S;
            let _ = writeln!(out, "{t:.3} {:.3} {:.3} {l:.3}", at(&yin, i), at(&swift, i));
        }
        std::fs::write(&args[2], out).expect("não gravou");
        return;
    }
    let most = args
        .get(1)
        .map_or(usize::MAX, |n| n.parse().expect("quantas?"));
    let mut all = songs::scan(&[args[0].clone().into()]);
    let mut seen = std::collections::HashSet::new();
    all.retain(|e| seen.insert(e.artist.to_lowercase()));
    let step = (all.len() / most.max(1)).max(1);
    let mut total = [[Sums::default(); 2]; 2];
    for e in all.into_iter().step_by(step).take(most) {
        let Some(song) = std::fs::read(&e.txt)
            .ok()
            .and_then(|b| Song::parse(&b).ok())
        else {
            continue;
        };
        let Some((_, yin, swift, left)) = Files::of(&e.txt, &song).vocals.and_then(|v| load(&v))
        else {
            continue;
        };
        println!("{} - {}", e.artist, e.title);
        for (d, many) in [(0, true), (1, false)] {
            let chosen = |i: usize| left.get(i).is_some_and(|l| (*l > LIMIT) == many);
            let (y, s) = (sums(&yin, &song, chosen), sums(&swift, &song, chosen));
            let name = if many {
                "várias vozes"
            } else {
                "uma voz     "
            };
            println!("  {name} ({:4.0} s) YIN     {}", y.time * HOP_S, y.line());
            println!("  {name} ({:4.0} s) SwiftF0 {}", s.time * HOP_S, s.line());
            total[d][0].add(&y);
            total[d][1].add(&s);
        }
    }
    for (d, name) in ["VÁRIAS VOZES", "UMA VOZ"].iter().enumerate() {
        println!("TOTAL {name} ({:.0} s)", total[d][1].time * HOP_S);
        println!(
            "  YIN     {}\n  SwiftF0 {}",
            total[d][0].line(),
            total[d][1].line()
        );
    }
}

/// Daqui para cima, mais de uma voz. Escolhido no dueto sintético e em voz sozinha.
const LIMIT: f64 = 0.2;
