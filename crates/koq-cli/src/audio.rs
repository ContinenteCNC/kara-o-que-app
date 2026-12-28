//! Medições de áudio na placa de som de verdade.

use crate::args::Args;
use koq_audio::engine::{Engine, Options, Sound, devices, open};
use koq_audio::faults::Fault;
use koq_audio::latency::{WARMUP, analyze, test_signal};
use koq_audio::output::{Command, Song, Track};
use koq_audio::record::Recorder;
use koq_audio::sim::{Arrangement, Rng, Scenario, run};
use koq_audio::worker::{MicBlock, MicWorker};
use std::path::PathBuf;
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::time::{Duration, Instant};

type Res = Result<(), String>;

fn text(e: impl std::fmt::Debug) -> String {
    format!("{e:?}")
}

pub fn list() -> Res {
    for (name, input, rate, dflt) in devices().map_err(text)? {
        let kind = if input { "ENTRADA" } else { "SAÍDA  " };
        let mark = if dflt { "  (padrão)" } else { "" };
        println!("{kind}  {rate:6} Hz  {name}{mark}");
    }
    Ok(())
}

fn sound(args: &Args) -> Result<Sound, String> {
    let block = args.number("block")?;
    match args.get("sound").as_deref() {
        None => Ok(Sound::Shared),
        Some("exclusive") => Ok(Sound::Exclusive(block.unwrap_or(3.0))),
        Some("asio") => Ok(Sound::Asio(block.unwrap_or(128.0) as u32)),
        Some(s) => Err(format!("--sound {s}: use exclusive ou asio")),
    }
}

pub fn start(args: &Args) -> Result<(Engine, MicWorker), String> {
    let opts = Options {
        input: args.get("in"),
        output: args.get("out"),
        loopback: args.has("loopback"),
        output_buffer: args.number("buffer")?.map(|b| b as u32),
        sound: sound(args)?,
        asio_driver: args.get("driver"),
    };
    let (engine, worker) = open(&opts).map_err(text)?;
    println!("entrada: {} ({} Hz)", engine.in_name, engine.in_rate);
    println!("saída:   {} ({} Hz)", engine.out_name, engine.out_rate);
    Ok((engine, worker))
}

/// Entrega o microfone a `sink` até `done` ou `limit`.
pub fn pump(
    engine: &Engine,
    worker: &mut MicWorker,
    limit: Duration,
    sink: &mut dyn FnMut(MicBlock),
    mut done: impl FnMut(&MicWorker) -> bool,
) -> Res {
    let from = Instant::now();
    while from.elapsed() < limit {
        worker.poll(sink);
        if engine.broken() {
            return Err("o dispositivo de áudio parou ou foi desconectado".into());
        }
        if done(worker) {
            break;
        }
        std::thread::sleep(Duration::from_millis(5));
    }
    Ok(())
}

pub fn report(engine: &Engine, worker: &MicWorker) {
    let t = &engine.timing;
    let (buffer, block) = engine.control.output.buffer();
    let (out_ms, in_ms) = t.reported_ms();
    let (gap_out, gap_in) = t.longest_gaps_ms();
    println!(
        "blocos: saída até {block} (buffer {buffer}), entrada até {}",
        t.in_block()
    );
    println!("latência informada pelo Windows: saída {out_ms:.1} ms, entrada {in_ms:.1} ms");
    println!("maior intervalo entre chamadas: saída {gap_out:.1} ms, entrada {gap_in:.1} ms");
    println!(
        "relógio contra o do PC: saída {:+.1} ppm, entrada {:+.1} ppm",
        worker.out_clock.ppm(),
        worker.mic_clock.ppm()
    );
    let pro = t.pro_audio();
    println!("prioridade Pro Audio: saída {}, entrada {}", pro.0, pro.1);
    for (kind, n) in engine.control.faults.all() {
        let at: Vec<String> = engine
            .control
            .faults
            .times(kind)
            .iter()
            .take(8)
            .map(|ns| format!("{:.1}s", *ns as f64 * 1e-9))
            .collect();
        println!("  {kind:?}: {n}  {}", at.join(" "));
    }
    for (hole, gap) in t.mic_jumps_ms() {
        println!(
            "    salto do microfone: faltam {hole:.2} ms; chamada {gap:.1} ms depois da anterior"
        );
    }
}

pub fn temp_wav(args: &Args) -> PathBuf {
    args.get("wav").map_or_else(
        || std::env::temp_dir().join(format!("koq-{}.wav", std::process::id())),
        PathBuf::from,
    )
}

/// O mesmo teste do `latency_test.py`: encoste o fone no microfone.
pub fn latency(args: &Args) -> Res {
    let (mut engine, mut worker) = start(args)?;
    let seconds = args.number("seconds")?.unwrap_or(0.0);
    let warmup = args.number("warmup")?.unwrap_or(WARMUP);
    let sig = test_signal(engine.out_rate, seconds, warmup);
    // Folga para enxergar também atrasos um pouco negativos (laço interno do Windows).
    const SHIFT_S: f64 = 0.1;
    worker.hardware_s = -SHIFT_S;
    let track = Track {
        samples: sig.signal.iter().flat_map(|s| [*s, *s]).collect(),
    };
    let frames = track.frames();
    let length = frames as f64 / f64::from(engine.out_rate);
    println!("tocando {length:.0} s, fique em silêncio...");
    engine.control.send(Command::Load(Song {
        instrumental: Arc::new(track),
        vocal: None,
        extra: None,
        looped: false,
    }));
    engine.control.send(Command::Play);
    let wav = temp_wav(args);
    let mut rec = Recorder::create(&wav, engine.in_rate).map_err(text)?;
    let mut failed = None;
    let limit = Duration::from_secs_f64(length + 1.0);
    let mut sink = |b: MicBlock| {
        if let Err(e) = rec.write(&b) {
            failed.get_or_insert(e);
        }
    };
    pump(&engine, &mut worker, limit, &mut sink, |_| false)?;
    if let Some(e) = failed {
        return Err(text(e));
    }
    let heard = rec.finish(frames as usize, 1.0).map_err(text)?.voice;
    if !args.has("wav") {
        let _ = std::fs::remove_file(&wav);
    }
    let r = analyze(&heard, &sig);
    let hardware = r.ms - SHIFT_S * 1000.0;
    let (out_ms, in_ms) = engine.timing.reported_ms();
    report(&engine, &worker);
    println!(
        "piados ouvidos: {}/{}, fundo {:.0} dBFS, pico {:.0} dBFS",
        r.heard, r.played, r.noise_db, r.peak_db
    );
    if r.ms.is_nan() {
        return Err("o microfone não ouviu os piados".into());
    }
    println!(
        "fora do Windows (conversores, ar, rádio): {hardware:.2} ms, desvio máx {:.2} ms, \
         deriva {:+.0} ppm, começo {:+.2} ms",
        r.max_resid_ms, r.drift_ppm, r.transient_ms
    );
    println!(
        "IDA E VOLTA: {:.1} ms  ({})",
        hardware + out_ms + in_ms,
        if r.ok {
            "estável"
        } else {
            "INSTÁVEL, repita"
        }
    );
    Ok(())
}

/// Confere, amostra por amostra, o que a placa tocou contra o que foi mandado.
struct Verifier {
    noise: Arc<Track>,
    gain: f64,
    /// Índice do ruído = índice do microfone + `offset`.
    offset: Option<i64>,
    next: u64,
    bad_run: u32,
    checked: u64,
    wrong: u64,
    resyncs: u64,
}

impl Verifier {
    fn at(&self, i: i64) -> f64 {
        let n = self.noise.frames() as i64;
        f64::from(self.noise.samples[2 * i.rem_euclid(n) as usize]) * self.gain
    }

    /// Procura o deslocamento que casa o bloco com o ruído, perto do previsto pelos relógios.
    fn sync(&mut self, b: &MicBlock, channel: &[f32]) {
        let Some((music, _)) = b.music else { return };
        if channel.len() < 256 {
            return;
        }
        let guess = music.round() as i64 - b.index as i64;
        let score = |off: i64| {
            let (mut xy, mut xx, mut yy) = (0.0, 1e-30, 1e-30);
            for (k, s) in channel.iter().take(256).enumerate() {
                let x = self.at(b.index as i64 + k as i64 + off) / self.gain;
                let y = f64::from(*s);
                xy += x * y;
                xx += x * x;
                yy += y * y;
            }
            (xy / (xx * yy).sqrt(), xy / xx)
        };
        let best = (guess - 9600..guess + 9600)
            .map(|o| (score(o), o))
            .max_by(|a, b| a.0.0.total_cmp(&b.0.0));
        if let Some(((match_, gain), off)) = best
            && match_ > 0.99
        {
            self.gain = gain;
            self.offset = Some(off);
            self.resyncs += 1;
        }
    }

    fn feed(&mut self, b: &MicBlock) {
        if b.index != self.next {
            self.offset = None;
        }
        self.next = b.index + b.samples.len() as u64;
        if self.offset.is_none() {
            self.sync(b, b.samples);
        }
        let Some(off) = self.offset else { return };
        for (k, s) in b.samples.iter().enumerate() {
            let want = self.at(b.index as i64 + k as i64 + off);
            self.checked += 1;
            if (f64::from(*s) - want).abs() > 0.02 * AMP * self.gain {
                self.wrong += 1;
                self.bad_run += 1;
            } else {
                self.bad_run = 0;
            }
        }
        if self.bad_run > 64 {
            self.offset = None;
            self.bad_run = 0;
        }
    }
}

/// -50 dBFS: quase inaudível, e de sobra para conferir em ponto flutuante.
const AMP: f64 = 0.003;

fn noise(rate: u32) -> Arc<Track> {
    let mut rng = Rng::new(5);
    let samples = (0..60 * rate)
        .flat_map(|_| [rng.range(-AMP, AMP) as f32; 2])
        .collect();
    Arc::new(Track { samples })
}

/// Motor inteiro por muito tempo, com o processador ocupado e, se pedido, outro programa pesado.
pub fn stress(args: &Args) -> Res {
    let minutes = args.number("minutes")?.unwrap_or(30.0);
    let threads = args.number("load")?.unwrap_or(0.0) as usize;
    let loopback = args.has("loopback");
    let (mut engine, mut worker) = start(args)?;
    let instrumental = match args.get("music") {
        Some(p) => Arc::new(Track {
            samples: koq_media::decode::load_stereo(p.as_ref(), engine.out_rate).map_err(text)?,
        }),
        None => noise(engine.out_rate),
    };
    let mut check = (loopback && args.get("music").is_none() && engine.in_rate == engine.out_rate)
        .then(|| Verifier {
            noise: instrumental.clone(),
            gain: 1.0,
            offset: None,
            next: 0,
            bad_run: 0,
            checked: 0,
            wrong: 0,
            resyncs: 0,
        });
    engine.control.send(Command::Load(Song {
        instrumental,
        vocal: None,
        extra: None,
        looped: true,
    }));
    engine.control.send(Command::Play);
    // No laço o retorno realimentaria: roda com volume zero, só para contar as falhas.
    // Com o fone perto do microfone, volume baixo evita a microfonia sem mudar o caminho medido.
    let gain = match args.number("monitor-gain")? {
        _ if loopback => 0.0,
        Some(g) if !(0.0..=1.0).contains(&g) => return Err("--monitor-gain vai de 0 a 1".into()),
        g => g.unwrap_or(1.0) as f32,
    };
    engine.control.monitor.set(!args.has("no-monitor"), gain);
    if args.has("fx") {
        // Efeitos padrão (reverb de palco), com o reverb da igreja se pedido: o caso mais pesado.
        let mut s = koq_core::fx::Settings::default();
        if args.has("church") {
            s.room = koq_core::fx::Room::Church;
        }
        let live = koq_audio::monitor::LiveFx::new(s, engine.in_rate, 0.05);
        engine.control.monitor.set_fx(Some(live));
    }
    let stop = Arc::new(AtomicBool::new(false));
    let burners: Vec<_> = (0..threads)
        .map(|i| {
            let stop = stop.clone();
            std::thread::spawn(move || {
                let mut rng = Rng::new(i as u64);
                let mut x = 0.0;
                while !stop.load(Relaxed) {
                    for _ in 0..10_000 {
                        x += rng.range(-1.0, 1.0);
                    }
                }
                std::hint::black_box(x);
            })
        })
        .collect();
    // Outro programa pesado (ex.: separação de voz na placa de vídeo), repetido até o fim.
    let other = args.get("with").map(|cmd| {
        let stop = stop.clone();
        std::thread::spawn(move || {
            let mut runs = 0;
            while !stop.load(Relaxed) {
                let status = shell(&cmd).status();
                match status {
                    Ok(s) if s.success() => runs += 1,
                    e => {
                        println!("o comando de --with falhou: {e:?}");
                        break;
                    }
                }
            }
            runs
        })
    });
    let wav = temp_wav(args);
    let mut rec = Recorder::create(&wav, engine.in_rate).map_err(text)?;
    let mut failed = None;
    let mut sink = |b: MicBlock| {
        if let Err(e) = rec.write(&b) {
            failed.get_or_insert(e);
        }
        if let Some(c) = &mut check {
            c.feed(&b);
        }
    };
    let from = Instant::now();
    let mut next = 60;
    let monitor = engine.control.monitor.clone();
    let faults = engine.control.faults.clone();
    let result = pump(
        &engine,
        &mut worker,
        Duration::from_secs_f64(minutes * 60.0),
        &mut sink,
        |_| {
            if from.elapsed().as_secs() >= next {
                let m = monitor.status();
                let n: Vec<u64> = faults.all().map(|f| f.1).collect();
                println!(
                    "{:3} min  falhas {n:?}  retorno {:.1} ms (alvo {:.1}, correção {:+.0} ppm)",
                    next / 60,
                    m.delay_ms,
                    m.target_ms,
                    m.correction_ppm
                );
                next += 60;
            }
            false
        },
    );
    // A medição acaba aqui: daqui em diante ninguém esvazia a fila do microfone.
    let clean = [
        Fault::OutputUnderrun,
        Fault::MicOverrun,
        Fault::MicDeviceGap,
    ]
    .iter()
    .all(|k| engine.control.faults.count(*k) == 0);
    stop.store(true, Relaxed);
    for b in burners {
        let _ = b.join();
    }
    report(&engine, &worker);
    let lost = rec.lost;
    drop(rec);
    if !args.has("wav") {
        let _ = std::fs::remove_file(&wav);
    }
    if let Some(o) = other {
        println!(
            "execuções completas do comando ao lado: {:?}",
            o.join().ok()
        );
    }
    result?;
    if let Some(e) = failed {
        return Err(text(e));
    }
    println!("microfone: {lost} amostras perdidas na gravação");
    let mut ok = lost == 0 && clean;
    if let Some(c) = &check {
        println!(
            "conferência do que tocou: {} amostras, {} erradas, {} sincronismos, volume {:.3}",
            c.checked, c.wrong, c.resyncs, c.gain
        );
        ok &= c.checked > 0 && c.wrong == 0 && c.resyncs == 1;
    }
    if ok {
        println!("PASSOU: zero falhas na música e no microfone");
        Ok(())
    } else {
        Err("houve falhas".into())
    }
}

#[cfg(windows)]
fn shell(cmd: &str) -> std::process::Command {
    use std::os::windows::process::CommandExt;
    let mut c = std::process::Command::new("cmd");
    c.raw_arg(format!("/S /C \"{cmd}\""));
    c.stdout(std::process::Stdio::null());
    c
}

#[cfg(not(windows))]
fn shell(cmd: &str) -> std::process::Command {
    let mut c = std::process::Command::new("sh");
    c.args(["-c", cmd]).stdout(std::process::Stdio::null());
    c
}

/// Compara os dois arranjos do retorno ao vivo em placas simuladas.
pub fn sim(args: &Args) -> Res {
    let minutes = args.number("minutes")?.unwrap_or(30.0);
    println!("{minutes} min por linha; falhas do retorno depois do 1º minuto\n");
    println!("blocos   tremor  relógio | arranjo       faltas  cortes  estalos  atraso médio/máx");
    for (in_block, out_block) in [(480, 480), (256, 256)] {
        for jitter_ms in [0.2, 1.0, 3.0] {
            for in_ppm in [20.0, 1000.0] {
                for arrangement in [
                    Arrangement::OpenKaraoke,
                    Arrangement::Koq,
                    Arrangement::KoqFx,
                ] {
                    let s = Scenario {
                        minutes,
                        in_block,
                        out_block,
                        jitter_ms,
                        in_ppm,
                        out_ppm: 0.0,
                        arrangement,
                    };
                    let r = run(&s, 1);
                    println!(
                        "{in_block}/{out_block}  ±{jitter_ms:.1} ms  {in_ppm:4} ppm | {:12} \
                         {:7} {:7} {:8}  {:5.1} / {:.1} ms",
                        format!("{arrangement:?}"),
                        r.late_underruns,
                        r.cuts,
                        r.clicks,
                        r.delay_ms,
                        r.delay_max_ms
                    );
                }
            }
        }
    }
    Ok(())
}

/// Grava a música decodificada em WAV, para comparar com outro decodificador.
pub fn decode(args: &Args) -> Res {
    let path = args.first().ok_or("qual arquivo?")?;
    let out = args.get("wav").ok_or("falta --wav SAIDA")?;
    let samples = koq_media::decode::load_stereo(path.as_ref(), 48_000).map_err(text)?;
    let spec = hound::WavSpec {
        channels: 2,
        sample_rate: 48_000,
        bits_per_sample: 32,
        sample_format: hound::SampleFormat::Float,
    };
    let mut w = hound::WavWriter::create(out, spec).map_err(text)?;
    for s in samples {
        w.write_sample(s).map_err(text)?;
    }
    w.finalize().map_err(text)
}

pub fn play(args: &Args) -> Res {
    let path = args.first().ok_or("qual arquivo?")?;
    let mut opts = Options {
        output: args.get("out"),
        loopback: true,
        ..Options::default()
    };
    opts.output_buffer = args.number("buffer")?.map(|b| b as u32);
    let (mut engine, mut worker) = open(&opts).map_err(text)?;
    let from = Instant::now();
    let track = Track {
        samples: koq_media::decode::load_stereo(path.as_ref(), engine.out_rate).map_err(text)?,
    };
    let seconds = track.frames() as f64 / f64::from(engine.out_rate);
    println!(
        "{seconds:.1} s de música, aberta em {:.2} s",
        from.elapsed().as_secs_f64()
    );
    engine.control.send(Command::Load(Song {
        instrumental: Arc::new(track),
        vocal: None,
        extra: None,
        looped: false,
    }));
    engine.control.send(Command::Play);
    let limit = Duration::from_secs_f64(args.number("seconds")?.unwrap_or(seconds + 0.2));
    pump(&engine, &mut worker, limit, &mut |_| {}, |_| false)?;
    report(&engine, &worker);
    Ok(())
}
