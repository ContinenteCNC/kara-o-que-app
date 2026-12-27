//! Curva, nota e efeitos a partir de arquivos: é o que `scripts/compare_python.py` confere.

use crate::args::Args;
use koq_core::fx::{self, MixLimiter, Room, Settings, VoiceFx, VoicePlayer};
use koq_core::pitch::{self, Curve, Yin};
use koq_core::score::Scorer;
use koq_core::ultrastar::Song;
use std::fmt::Write;
use std::path::Path;
use std::time::Instant;

type Res = Result<(), String>;

/// Quadros por segundo da análise de uma gravação, como a tela do Python.
const FPS: f64 = 60.0;
/// Bloco dos efeitos.
const BLOCK: usize = 512;

fn text(e: impl std::fmt::Debug) -> String {
    format!("{e:?}")
}

fn save(args: &Args, name: &str, content: &[u8]) -> Res {
    match args.get(name) {
        Some(path) => std::fs::write(path, content).map_err(text),
        None => Ok(()),
    }
}

fn mono(path: &str, rate: u32) -> Result<Vec<f32>, String> {
    let stereo = koq_media::decode::load_stereo(Path::new(path), rate).map_err(text)?;
    Ok(stereo
        .as_chunks::<2>()
        .0
        .iter()
        .map(|f| (f[0] + f[1]) / 2.0)
        .collect())
}

fn read_song(path: &str) -> Result<Song, String> {
    Song::parse(&std::fs::read(path).map_err(text)?).map_err(text)
}

/// Notas do `.txt`, com os tempos em segundos.
pub fn song(args: &Args) -> Res {
    let song = read_song(args.first().ok_or("qual .txt?")?)?;
    let mut out = String::new();
    for n in &song.notes {
        let _ = writeln!(
            out,
            "{:?};{};{};{};{:?}",
            n.kind, n.start, n.end, n.pitch, n.text
        );
    }
    save(args, "csv", out.as_bytes())?;
    save(args, "chart", koq_core::summary::chart(&song).as_bytes())?;
    println!("hash {}", koq_core::summary::song_hash(&song));
    println!(
        "{} - {}: {} notas em {} frases, {:.1} s, avisos {:?}",
        song.tag("ARTIST").unwrap_or("?"),
        song.tag("TITLE").unwrap_or("?"),
        song.notes.len(),
        song.lines.len(),
        song.end(),
        song.warnings
    );
    Ok(())
}

/// Escala de treino numa pasta, com os nomes das notas em português.
pub fn scale(args: &Args) -> Res {
    use koq_core::scale::{Direction, Exercise, Scale};
    let folder = args.first().ok_or("em que pasta?")?;
    let kinds = [
        "maior",
        "menor",
        "harmonica",
        "melodica",
        "penta",
        "penta-menor",
        "cromatica",
        "dorico",
        "frigio",
        "lidio",
        "mixolidio",
        "locrio",
    ];
    let kind = args.get("scale").unwrap_or_else(|| "maior".into());
    let at = kinds
        .iter()
        .position(|k| *k == kind)
        .ok_or("escala desconhecida")?;
    let direction = match args.get("direction").as_deref().unwrap_or("ambos") {
        "sobe" => Direction::Up,
        "desce" => Direction::Down,
        "ambos" => Direction::UpDown,
        _ => return Err("--direction: sobe, desce ou ambos".into()),
    };
    let int = |name: &str, default: f64| -> Result<f64, String> {
        Ok(args.number(name)?.unwrap_or(default))
    };
    let ex = Exercise {
        scale: Scale::ALL[at],
        tonic: int("tonic", 0.0)? as i32,
        octave: int("octave", 4.0)? as i32,
        octaves: int("octaves", 1.0)? as u32,
        direction,
        note_ms: int("note-ms", 600.0)? as u32,
        gap_ms: int("gap-ms", 100.0)? as u32,
        rest_ms: int("rest-ms", f64::from(koq_core::scale::REST_MS))? as u32,
        repeats: int("repeats", 2.0)? as u32,
    };
    let notes: Vec<String> = [
        "Dó", "Dó#", "Ré", "Ré#", "Mi", "Fá", "Fá#", "Sol", "Sol#", "Lá", "Lá#", "Si",
    ]
    .map(String::from)
    .to_vec();
    let title = format!("{} {kind}", notes[ex.tonic.rem_euclid(12) as usize]);
    let names = koq_media::exercise::Names {
        title: &title,
        artist: "Escalas de treino",
        notes: &notes,
    };
    let sound: &dyn koq_media::instrument::Instrument = match args.get("sound").as_deref() {
        None | Some("piano") => &koq_media::instrument::SampledPiano,
        Some("sintetizado") => &koq_media::instrument::SynthPiano,
        _ => return Err("--sound: piano ou sintetizado".into()),
    };
    let txt = koq_media::exercise::create(folder.as_ref(), &ex, &names, sound)
        .map_err(|e| format!("{e:?}"))?;
    println!("{:?}", txt);
    Ok(())
}

/// Curva de afinação de um arquivo de voz.
pub fn curve(args: &Args) -> Res {
    let voice = mono(args.first().ok_or("qual arquivo?")?, 48_000)?;
    let gate = args.number("gate")?.unwrap_or(pitch::GATE);
    let yin = args.number("yin")?.unwrap_or(pitch::THRESHOLD);
    let from = Instant::now();
    let c = Curve::extract(&voice, 48_000, gate, yin, |_| {});
    let mut out = String::new();
    for ((p, r), m) in c.pitch.iter().zip(&c.rms).zip(&c.cmin) {
        let _ = writeln!(out, "{p};{r};{m}");
    }
    save(args, "csv", out.as_bytes())?;
    println!(
        "{} pontos, {:.1}% com voz, volume mínimo {:.5}, em {:.2} s",
        c.pitch.len(),
        100.0 * c.coverage(),
        c.gate,
        from.elapsed().as_secs_f64()
    );
    Ok(())
}

/// Nota de uma gravação já alinhada com a música, como se fosse cantada agora a 60 quadros/s.
pub fn score(args: &Args) -> Res {
    let original = read_song(args.first().ok_or("qual .txt?")?)?;
    let tone = args.number("tone")?.unwrap_or(0.0) as i32;
    let mut song = original.clone();
    song.transpose(tone);
    let voice = mono(&args.get("voice").ok_or("falta --voice ARQ")?, 48_000)?;
    let rate = 48_000.0;
    // O cantor ouviu o ponto `t` da música; a voz dele foi emitida `delay` antes e o arquivo, ao ser
    // alinhado, já descontou `latency`.
    let delay = args.number("delay")?.unwrap_or(0.0) / 1000.0;
    let latency = args.number("latency")?.unwrap_or(0.0) / 1000.0;
    let gate = 10f64.powf(args.number("gate-db")?.unwrap_or(-50.0) / 20.0);
    let threshold = args.number("yin")?.unwrap_or(pitch::THRESHOLD);
    let segments = match args.get("segments") {
        Some(s) => s
            .split(',')
            .map(|p| {
                let (a, b) = p.split_once('-')?;
                Some((a.parse::<u64>().ok()?, b.parse::<u64>().ok()?))
            })
            .collect::<Option<Vec<_>>>()
            .ok_or("--segments: use COMEÇO-FIM,COMEÇO-FIM em amostras")?,
        None => vec![(0, voice.len() as u64)],
    };
    let mut scorer = Scorer::new(&song, !args.has("exact-octave"));
    if let Some(t) = args.number("tolerance")? {
        scorer.tolerance = t;
    }
    let mut yin = Yin::new(48_000, pitch::WINDOW);
    let mut window = vec![0.0f64; pitch::WINDOW];
    let mut out = String::new();
    for (k, (from, to)) in segments.iter().enumerate() {
        let start = *from as f64 / rate;
        if k > 0 {
            scorer.seek(start);
        }
        let frames = ((*to - *from) as f64 / rate * FPS) as u32;
        for i in 0..=frames {
            let now = start + f64::from(i) / FPS;
            let end = ((now - latency) * rate).round_ties_even() as i64;
            for (j, w) in window.iter_mut().enumerate() {
                let at = usize::try_from(end - pitch::WINDOW as i64 + j as i64).ok();
                *w = at.and_then(|i| voice.get(i)).map_or(0.0, |v| f64::from(*v));
            }
            let hz = if pitch::rms(&window) > gate {
                yin.detect(&window, threshold).hz
            } else {
                None
            };
            let f = scorer.frame(now - delay, hz);
            let _ = writeln!(out, "{};{}", f.pitch.unwrap_or(f64::NAN), u8::from(f.hit));
        }
    }
    save(args, "csv", out.as_bytes())?;
    // Tempo da sessão = o que foi analisado.
    let elapsed = segments.iter().map(|(a, b)| (b - a) as f64 / rate).sum();
    let summary = koq_core::summary::Summary::new(&original, &scorer, tone, elapsed);
    save(
        args,
        "summary",
        koq_store::summary::to_json(&summary).as_bytes(),
    )?;
    let s = scorer.score();
    println!(
        "nota {} precisão {:.6} cobertura {:.6}",
        s.points, s.precision, s.coverage
    );
    Ok(())
}

/// Voz com efeitos num WAV de 32 bits.
pub fn effects(args: &Args) -> Res {
    let voice = mono(args.first().ok_or("qual arquivo?")?, 48_000)?;
    let d = Settings::default();
    let int = |name: &str, default: i32| -> Result<i32, String> {
        Ok(args.number(name)?.map_or(default, |v| v as i32))
    };
    let band = |name: &str| int(name, 0).map(|v| v.clamp(-12, 12) as i8);
    let settings = Settings {
        reverb: int("reverb", d.reverb.into())?.clamp(0, 100) as u8,
        compression: int("comp", d.compression.into())?.clamp(0, 100) as u8,
        room: match args.get("room").as_deref() {
            None | Some("palco") => Room::Stage,
            Some("sala") => Room::Small,
            Some("igreja") => Room::Church,
            Some(r) => return Err(format!("sala desconhecida: {r}")),
        },
        low: band("low")?,
        mid: band("mid")?,
        high: band("high")?,
        low_cut: !args.has("no-low-cut"),
    };
    let gain = 10f64.powf(args.number("gain")?.unwrap_or(0.0) / 20.0) as f32;
    let typical = fx::typical_level(&voice, 48_000);
    let chain = VoiceFx::new(settings, 48_000, BLOCK, typical);
    let mut player = VoicePlayer::new(chain, gain);
    let mut mix = MixLimiter::new(48_000);
    let mut source = |from: i64, x: &mut [f32]| {
        for (k, v) in x.iter_mut().enumerate() {
            let at = usize::try_from(from + k as i64).ok();
            *v = at.and_then(|i| voice.get(i)).copied().unwrap_or(0.0);
        }
    };
    let spec = hound::WavSpec {
        channels: 2,
        sample_rate: 48_000,
        bits_per_sample: 32,
        sample_format: hound::SampleFormat::Float,
    };
    let path = args.get("wav").ok_or("falta --wav SAIDA")?;
    let mut wav = hound::WavWriter::create(path, spec).map_err(text)?;
    let mut block = [0.0f32; 2 * BLOCK];
    let (mut worst, mut total) = (0.0f64, 0.0);
    let blocks = voice.len().div_ceil(BLOCK);
    for k in 0..blocks {
        let from = Instant::now();
        player.render(&mut source, (k * BLOCK) as i64, gain, &mut block);
        mix.process(&mut block);
        let ms = from.elapsed().as_secs_f64() * 1000.0;
        total += ms;
        // O primeiro bloco refaz a história inteira.
        worst = if k > 0 { worst.max(ms) } else { worst };
        for s in block {
            wav.write_sample(s).map_err(text)?;
        }
    }
    wav.finalize().map_err(text)?;
    println!(
        "nível típico {typical:.6}; bloco de {BLOCK}: {:.3} ms em média, pior {worst:.3} ms",
        total / blocks.max(1) as f64
    );
    Ok(())
}
