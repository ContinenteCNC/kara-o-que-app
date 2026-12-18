//! Placas de som de mentira, em tempo virtual: 30 minutos rodam em segundos.
//!
//! As callbacks são as mesmas do motor real. Cada dispositivo tem o seu relógio (ppm), o seu bloco e
//! um tremor no instante em que chama o programa. Também roda a fila de retorno do Open Karaoke, para
//! comparar os dois arranjos nas mesmas condições.

use crate::faults::Fault;
use crate::output::{Command, Song, Track};
use crate::record::Recorder;
use crate::wiring::wire;
use std::collections::VecDeque;
use std::sync::Arc;

pub const RATE: u32 = 48_000;

/// Gerador pseudoaleatório (xorshift64*): mesma semente, mesmo teste.
pub struct Rng(u64);

impl Rng {
    pub fn new(seed: u64) -> Self {
        Self(seed.wrapping_mul(0x9E37_79B9_7F4A_7C15) | 1)
    }

    pub fn next_u64(&mut self) -> u64 {
        self.0 ^= self.0 >> 12;
        self.0 ^= self.0 << 25;
        self.0 ^= self.0 >> 27;
        self.0.wrapping_mul(0x2545_F491_4F6C_DD1D)
    }

    pub fn range(&mut self, a: f64, b: f64) -> f64 {
        a + (b - a) * (self.next_u64() >> 11) as f64 / (1u64 << 53) as f64
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Arrangement {
    Koq,
    /// O nosso com os efeitos ao vivo (reverb da igreja, o mais pesado).
    KoqFx,
    /// Fila de `engine.rs` do Open Karaoke 0.2.1: folga de 128 amostras, excesso jogado fora a seco.
    OpenKaraoke,
}

#[derive(Clone, Copy, Debug)]
pub struct Scenario {
    pub minutes: f64,
    pub in_block: usize,
    pub out_block: usize,
    /// O programa é chamado com este erro, para mais ou para menos (ms).
    pub jitter_ms: f64,
    pub in_ppm: f64,
    pub out_ppm: f64,
    pub arrangement: Arrangement,
}

#[derive(Clone, Debug, Default)]
pub struct Report {
    pub output_underruns: u64,
    pub mic_lost: u64,
    /// Maior erro entre o ponto da música dado à gravação e o verdadeiro, depois de 5 s (ms).
    pub align_ms: f64,
    /// Vezes em que faltou voz no retorno: no total e depois do primeiro minuto.
    pub underruns: u64,
    pub late_underruns: u64,
    /// Vezes em que voz foi descartada.
    pub cuts: u64,
    /// Estalos: degraus no retorno de uma senoide pura.
    pub clicks: u64,
    /// Atraso do retorno dentro do programa, depois de 5 s: médio e máximo (ms).
    pub delay_ms: f64,
    pub delay_max_ms: f64,
}

/// Latência do hardware simulado (conversores, ar, rádio).
const HARDWARE_S: f64 = 0.015;
/// Erro dos instantes informados pela placa (ms, para mais ou para menos).
const STAMP_MS: f64 = 0.2;
const TONE_HZ: f64 = 440.0;
const TONE_AMP: f64 = 0.5;

/// Dispositivo: pede um bloco por período, com tremor, e sabe a hora verdadeira de cada amostra.
struct Device {
    rate: f64,
    block: usize,
    jitter: f64,
    start: f64,
    n: u64,
    next: f64,
}

impl Device {
    fn new(ppm: f64, block: usize, jitter_ms: f64, start: f64) -> Self {
        Self {
            rate: f64::from(RATE) * (1.0 + ppm * 1e-6),
            block,
            jitter: jitter_ms * 1e-3,
            start,
            n: 0,
            next: start,
        }
    }

    /// Marca a próxima chamada. O tremor nunca inverte a ordem.
    fn schedule(&mut self, rng: &mut Rng) {
        self.n += 1;
        let due = self.start + self.n as f64 * self.block as f64 / self.rate;
        self.next = (due + self.jitter + rng.range(-self.jitter, self.jitter)).max(self.next);
    }
}

/// A fila do Open Karaoke, só com a conta do retorno (`render` em engine.rs).
#[derive(Default)]
struct OpenKaraoke {
    ring: VecDeque<f32>,
    started: bool,
    underruns: u64,
    cuts: u64,
}

impl OpenKaraoke {
    fn render(&mut self, out: &mut [f32]) {
        let frames = out.len() / 2;
        let keep = frames + 128;
        if self.ring.len() > keep + 256 {
            self.ring.drain(..self.ring.len() - keep);
            self.cuts += 1;
        }
        self.started |= !self.ring.is_empty();
        if self.ring.len() < frames && self.started {
            self.underruns += 1;
        }
        for o in out.as_chunks_mut::<2>().0 {
            o.fill(self.ring.pop_front().unwrap_or(0.0));
        }
    }
}

/// Conta degraus: a segunda diferença de uma senoide é pequena; a de uma emenda seca, não.
struct Clicks {
    last: [f32; 2],
    hold: u32,
    count: u64,
}

impl Clicks {
    fn feed(&mut self, v: f32) {
        let bend = (v - 2.0 * self.last[0] + self.last[1]).abs();
        self.last = [v, self.last[0]];
        if self.hold > 0 {
            self.hold -= 1;
        } else if bend > 0.02 {
            self.count += 1;
            self.hold = 480;
        }
    }
}

pub fn run(s: &Scenario, seed: u64) -> Report {
    let mut rng = Rng::new(seed);
    let mut w = wire(RATE, RATE);
    w.worker.hardware_s = HARDWARE_S;
    w.control
        .monitor
        .set(s.arrangement != Arrangement::OpenKaraoke, 1.0);
    if s.arrangement == Arrangement::KoqFx {
        let fx = crate::monitor::LiveFx::new(
            koq_core::fx::Settings {
                room: koq_core::fx::Room::Church,
                ..koq_core::fx::Settings::default()
            },
            RATE,
            TONE_AMP as f32,
        );
        w.control.monitor.set_fx(Some(fx));
    }
    // Música muda de 60 s em laço: a posição é conferida, e o retorno fica sozinho na saída.
    let track = Arc::new(Track {
        samples: vec![0.0; 2 * 60 * RATE as usize],
    });
    let song_frames = track.frames();
    w.control.send(Command::Load(Song {
        instrumental: track,
        vocal: None,
        extra: None,
        looped: true,
    }));
    w.control.send(Command::Play);
    let mut theirs = OpenKaraoke::default();

    let mut mic = Device::new(s.in_ppm, s.in_block, s.jitter_ms, 1.0);
    let mut out = Device::new(
        s.out_ppm,
        s.out_block,
        s.jitter_ms,
        1.0 + rng.range(0.0, 0.01),
    );
    mic.schedule(&mut rng);
    let ms = |t: f64| (t * 1e9) as u64;
    let end = 1.0 + s.minutes * 60.0;
    let buffer = 2 * s.out_block.max(480);
    let (mut written, mut plays_from) = (0u64, 0.0);
    let mut inbuf = vec![0.0f32; s.in_block];
    let mut outbuf = vec![0.0f32; 2 * buffer];
    let mut mic_index = 0u64;
    let mut expected = 0u64;
    let mut clicks = Clicks {
        last: [0.0; 2],
        hold: 0,
        count: 0,
    };
    let mut r = Report::default();
    let (mut sum, mut blocks) = (0.0, 0u64);
    let mut poll_at = 1.0;

    while mic.next < end {
        if mic.next <= out.next && mic.next <= poll_at {
            let now = mic.next;
            for (k, v) in inbuf.iter_mut().enumerate() {
                let t = (mic_index + k as u64) as f64 / f64::from(RATE);
                *v = (TONE_AMP * (std::f64::consts::TAU * (TONE_HZ * t).fract()).sin()) as f32;
            }
            let capture = mic.start + mic_index as f64 / mic.rate;
            let stamp = rng.range(-STAMP_MS, STAMP_MS) * 1e-3;
            w.input.process(&inbuf, 1, ms(now), ms(capture + stamp));
            if s.arrangement == Arrangement::OpenKaraoke && theirs.ring.len() < 24_000 {
                theirs.ring.extend(&inbuf);
            }
            mic_index += s.in_block as u64;
            mic.schedule(&mut rng);
        } else if out.next <= poll_at {
            let now = out.next;
            // A placa consome em períodos inteiros; a primeira chamada enche o buffer.
            let frames = if written == 0 {
                plays_from = now;
                buffer
            } else {
                let periods = ((now - plays_from) * out.rate / s.out_block as f64 + 1e-6) as u64;
                let played = periods * s.out_block as u64;
                if played > written {
                    plays_from += (played - written) as f64 / out.rate;
                    buffer
                } else {
                    buffer - (written - played) as usize
                }
            };
            if frames > 0 {
                let block = &mut outbuf[..2 * frames];
                let stamp = rng.range(-STAMP_MS, STAMP_MS) * 1e-3;
                let playback = plays_from + written as f64 / out.rate + stamp;
                let before = mic_index as f64 / f64::from(RATE);
                w.output.process(block, 2, ms(now), ms(playback));
                let queued = if s.arrangement == Arrangement::OpenKaraoke {
                    let q = theirs.ring.len();
                    let short = theirs.underruns;
                    theirs.render(block);
                    if now > 61.0 {
                        r.late_underruns += theirs.underruns - short;
                    }
                    q as f64 / f64::from(RATE)
                } else {
                    w.control.monitor.status().delay_ms / 1000.0
                };
                if before > 5.0 {
                    sum += queued;
                    blocks += 1;
                    r.delay_max_ms = r.delay_max_ms.max(queued * 1000.0);
                }
                for o in block.as_chunks::<2>().0 {
                    clicks.feed(o[0]);
                }
                written += frames as u64;
            }
            out.schedule(&mut rng);
        } else {
            let now = poll_at;
            w.worker.poll(&mut |b| {
                r.mic_lost += b.index - expected;
                expected = b.index + b.samples.len() as u64;
                let captured = mic.start + b.index as f64 / mic.rate;
                if captured < 6.0 {
                    return;
                }
                let truth = (captured - HARDWARE_S - plays_from) * out.rate;
                let len = song_frames as f64;
                let at = truth.rem_euclid(len);
                let Some((music, _)) = b.music else {
                    // Na volta do laço, até 1 ms fica sem posição; em outro lugar é erro.
                    if at > 100.0 && at < len - 100.0 {
                        r.align_ms = f64::INFINITY;
                    }
                    return;
                };
                let e = (music - truth).rem_euclid(len);
                r.align_ms = r.align_ms.max(e.min(len - e) / f64::from(RATE) * 1000.0);
            });
            // Uma vez por minuto o disco (ou a análise) trava por 1,5 s.
            let stall = (now / 60.0) as u64 != ((now + 0.01) / 60.0) as u64;
            poll_at += if stall { 1.5 } else { 0.01 };
        }
    }
    let f = &w.control.faults;
    r.output_underruns = f.count(Fault::OutputUnderrun);
    r.mic_lost += f.count(Fault::MicOverrun);
    (r.underruns, r.cuts) = match s.arrangement {
        Arrangement::Koq | Arrangement::KoqFx => {
            (f.count(Fault::MonitorUnderrun), f.count(Fault::MonitorCut))
        }
        Arrangement::OpenKaraoke => (theirs.underruns, theirs.cuts),
    };
    if s.arrangement != Arrangement::OpenKaraoke {
        let times = f.times(Fault::MonitorUnderrun);
        r.late_underruns = times.iter().filter(|t| **t > 61_000_000_000).count() as u64;
    }
    r.clicks = clicks.count;
    r.delay_ms = sum / blocks.max(1) as f64 * 1000.0;
    r
}

/// Toca `song` (mono) para um "cantor" que é o próprio alto-falante, com 15 ms de atraso, e devolve
/// a gravação alinhada. `events`: (instante em s, comando).
pub fn record_song(
    song: &[f32],
    seconds: f64,
    ppm: (f64, f64),
    mut events: Vec<(f64, Command)>,
    wav: &std::path::Path,
) -> Result<Vec<f32>, hound::Error> {
    let mut rng = Rng::new(11);
    let mut w = wire(RATE, RATE);
    w.worker.hardware_s = HARDWARE_S;
    w.control.send(Command::Load(Song {
        instrumental: Arc::new(Track {
            samples: song.iter().flat_map(|s| [*s, *s]).collect(),
        }),
        vocal: None,
        extra: None,
        looped: false,
    }));
    events.sort_by(|a, b| b.0.total_cmp(&a.0));
    let mut rec = Recorder::create(wav, RATE)?;
    let mut mic = Device::new(ppm.0, 480, 1.0, 1.0);
    let mut out = Device::new(ppm.1, 480, 1.0, 1.0);
    mic.schedule(&mut rng);
    let mut heard: Vec<f32> = Vec::new();
    let mut plays_from = 0.0;
    let mut index = 0u64;
    let mut failed = None;
    let ms = |t: f64| (t * 1e9) as u64;
    while mic.next < 1.0 + seconds {
        if out.next < mic.next {
            while events.last().is_some_and(|e| e.0 + 1.0 <= out.next) {
                let (_, cmd) = events.pop().expect("conferido acima");
                w.control.send(cmd);
            }
            if heard.is_empty() {
                plays_from = out.next;
            }
            let frames = if heard.is_empty() { 1440 } else { 480 };
            let mut block = [0.0; 2880];
            let playback = plays_from + heard.len() as f64 / out.rate;
            w.output
                .process(&mut block[..2 * frames], 2, ms(out.next), ms(playback));
            heard.extend(block[..2 * frames].iter().step_by(2));
            out.schedule(&mut rng);
        } else {
            let mut block = [0.0; 480];
            for (k, v) in block.iter_mut().enumerate() {
                let t = mic.start + (index + k as u64) as f64 / mic.rate - HARDWARE_S;
                let x = (t - plays_from) * out.rate;
                if x >= 0.0 {
                    let (i, f) = (x as usize, x.fract() as f32);
                    let at = |i: usize| heard.get(i).copied().unwrap_or(0.0);
                    *v = at(i) * (1.0 - f) + at(i + 1) * f;
                }
            }
            let capture = mic.start + index as f64 / mic.rate;
            w.input.process(&block, 1, ms(mic.next), ms(capture));
            index += 480;
            w.worker.poll(&mut |b| {
                if let Err(e) = rec.write(&b) {
                    failed.get_or_insert(e);
                }
            });
            mic.schedule(&mut rng);
        }
    }
    match failed {
        Some(e) => Err(e),
        None => Ok(rec.finish(song.len(), 1.0)?.voice),
    }
}
