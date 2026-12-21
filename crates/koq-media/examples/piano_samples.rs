//! Prepara as amostras do piano das escalas a partir do Salamander Grand Piano V3 (CC-BY 3.0):
//! `cargo run --release -p koq-media --example piano_samples -- PASTA_DO_SALAMANDER`
//!
//! Pasta = clone de https://github.com/sfzinstruments/SalamanderGrandPiano (só `Samples/*v10.flac`).
//! Para cada nota gravada (de 3 em 3 semitons, de C1 a C8): camada de intensidade 10 de 16, os dois
//! microfones somados em mono, começo no ataque, 5 s com 0,3 s de saída suave, 16 bits a 48 kHz, em
//! `crates/koq-media/piano/`. Mede a afinação (pico da fundamental) e o volume (RMS dos primeiros 300 ms) de
//! cada uma e escreve a tabela em `src/piano_table.rs`, para o programa tocar cada nota exatamente no
//! temperamento igual e todas com o mesmo volume (as gravações variam até 8 dB entre vizinhas).

use koq_media::{decode, flac};
use realfft::RealFftPlanner;
use std::fmt::Write;
use std::path::Path;

const RATE: u32 = 48_000;
const SECONDS: f64 = 5.0;
const FADE: f64 = 0.3;
/// Notas gravadas usadas (MIDI): C1 (24) até C8 (108), de 3 em 3.
const FIRST: i32 = 24;
const LAST: i32 = 108;

fn name(midi: i32) -> String {
    const N: [&str; 12] = [
        "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B",
    ];
    format!("{}{}", N[(midi % 12) as usize], midi / 12 - 1)
}

/// Frequência do maior pico perto de `nominal` (±70 cents), com interpolação parabólica.
fn measure(x: &[f32], nominal: f64) -> f64 {
    let n = 1 << 21;
    let mut buf = vec![0.0f64; n];
    let len = x.len().min(n);
    for (i, v) in x[..len].iter().enumerate() {
        let w = 0.5 - 0.5 * (std::f64::consts::TAU * i as f64 / len as f64).cos();
        buf[i] = f64::from(*v) * w;
    }
    let fft = RealFftPlanner::<f64>::new().plan_fft_forward(n);
    let mut spec = fft.make_output_vec();
    fft.process(&mut buf, &mut spec).unwrap();
    let bin = f64::from(RATE) / n as f64;
    let lo = (nominal * 2f64.powf(-70.0 / 1200.0) / bin) as usize;
    let hi = (nominal * 2f64.powf(70.0 / 1200.0) / bin) as usize;
    let mag = |k: usize| spec[k].norm().max(1e-30).ln();
    let k = (lo..=hi)
        .max_by(|a, b| mag(*a).total_cmp(&mag(*b)))
        .unwrap();
    let (a, b, c) = (mag(k - 1), mag(k), mag(k + 1));
    let shift = 0.5 * (a - c) / (a - 2.0 * b + c);
    (k as f64 + shift) * bin
}

fn main() {
    let src = std::env::args().nth(1).expect("pasta do Salamander");
    let here = Path::new(env!("CARGO_MANIFEST_DIR"));
    let out = here.join("piano");
    std::fs::create_dir_all(&out).unwrap();
    let mut table = String::from(
        "//! Gerado por `examples/piano_samples.rs`: não editar à mão.\n\n\
         /// Nota gravada (MIDI), arquivo, erro de afinação medido (cents; + = acima do temperamento igual) e\n\
         /// ganho que iguala o volume do começo da nota (dB).\n\
         pub const SAMPLES: &[(i32, &[u8], f64, f64)] = &[\n",
    );
    let mut rows = Vec::new();
    for midi in (FIRST..=LAST).step_by(3) {
        let file = format!("{}v10.flac", name(midi));
        let path = Path::new(&src).join("Samples").join(&file);
        let stereo = decode::load_stereo(&path, RATE).unwrap();
        let mono: Vec<f32> = stereo
            .as_chunks::<2>()
            .0
            .iter()
            .map(|f| 0.5 * (f[0] + f[1]))
            .collect();
        let peak = mono.iter().fold(0.0f32, |m, v| m.max(v.abs()));
        let onset = mono.iter().position(|v| v.abs() > 0.02 * peak).unwrap();
        let start = onset.saturating_sub(RATE as usize / 1000);
        let len = (SECONDS * f64::from(RATE)) as usize;
        let mut cut: Vec<f32> = mono[start..(start + len).min(mono.len())].to_vec();
        let fade = (FADE * f64::from(RATE)) as usize;
        let total = cut.len();
        for (i, v) in cut[total - fade..].iter_mut().enumerate() {
            *v *= 0.5 + 0.5 * (std::f32::consts::PI * i as f32 / fade as f32).cos();
        }
        // Graves precisam de uma janela longa para separar a fundamental.
        let skip = (0.15 * f64::from(RATE)) as usize;
        let window = if midi < 48 { 3.0 } else { 1.0 };
        let from = start + skip;
        let to = (from + (window * f64::from(RATE)) as usize).min(mono.len());
        let nominal = 440.0 * 2f64.powf(f64::from(midi - 69) / 12.0);
        let hz = measure(&mono[from..to], nominal);
        let cents = 1200.0 * (hz / nominal).log2();
        let head = &cut[..(0.3 * f64::from(RATE)) as usize];
        let rms = (head.iter().map(|v| v * v).sum::<f32>() / head.len() as f32).sqrt();
        let rms_db = 20.0 * f64::from(rms).log10();
        println!(
            "{:>4} {:>8.3} Hz {:+6.1} cents, pico {:.3}, rms 300 ms {:.1} dB",
            name(midi),
            hz,
            cents,
            peak,
            rms_db
        );
        let out_name = format!("{}.flac", name(midi).replace('#', "s"));
        flac::write_mono(&out.join(&out_name), &cut, RATE).unwrap();
        rows.push((midi, out_name, cents, rms_db));
    }
    // Todas no volume da mediana.
    let mut levels: Vec<f64> = rows.iter().map(|r| r.3).collect();
    levels.sort_by(f64::total_cmp);
    let target = levels[levels.len() / 2];
    for (midi, out_name, cents, rms_db) in rows {
        // Até 8 dB: nos agudos extremos o som some rápido e a orelha é mais sensível; subir tudo soaria alto.
        let gain = (target - rms_db).clamp(-8.0, 8.0);
        let _ = writeln!(
            table,
            "    ({midi}, include_bytes!(\"../piano/{out_name}\"), {cents:.1}, {gain:.1}),"
        );
    }
    table.push_str("];\n");
    std::fs::write(here.join("src").join("piano_table.rs"), table).unwrap();
}
