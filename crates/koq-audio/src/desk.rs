//! O tocador do editor de músicas: a voz separada, os instrumentos e um tom por nota, também mais devagar ou mais depressa sem mudar a altura.
//! Toca pelo mesmo [`crate::playback::Player`] das gravações; aqui os pontos são amostras da SAÍDA, e a música anda
//! `speed` vezes isso.

use crate::output::Track;
use crate::playback::{BLOCK, Source};
use std::sync::Arc;

/// Pedaço que a versão noutra velocidade junta por vez: dois blocos (21 ms a 48 kHz).
const HOP: usize = 2 * BLOCK;
/// Até onde procura a emenda que menos se ouve, para cada lado.
const SEARCH: i64 = 512;
/// Volume do tom das notas.
const TONE: f32 = 0.18;
/// Subida e descida do tom (s).
const RISE: f64 = 0.015;
const FALL: f64 = 0.02;

/// Uma nota para ouvir, nos segundos da música.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Tone {
    pub start: f64,
    pub end: f64,
    pub hz: f64,
}

/// Volumes de 0 a 1.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Volumes {
    pub voice: f32,
    pub music: f32,
    pub notes: f32,
}

pub struct Desk {
    rate: u32,
    voice: Arc<Track>,
    music: Option<Arc<Track>>,
    /// Em ordem e sem se sobrepor.
    pub tones: Vec<Tone>,
    pub volumes: Volumes,
    /// Volumes no fim do bloco anterior: os novos entram em rampa.
    now: Volumes,
    speed: f64,
    slow: Slow,
}

/// A emenda em andamento da versão noutra velocidade (WSOLA).
#[derive(Default)]
struct Slow {
    /// Próxima amostra da saída que dá para continuar.
    next: Option<u64>,
    /// Onde começou o último pedaço, na música.
    last: i64,
    /// Voz e instrumentos já emendados, e quanto deles já saiu.
    ready: Vec<[f32; 4]>,
    used: usize,
}

impl Desk {
    pub fn new(rate: u32, voice: Arc<Track>, music: Option<Arc<Track>>, volumes: Volumes) -> Self {
        Self {
            rate,
            voice,
            music,
            tones: Vec::new(),
            volumes,
            now: volumes,
            speed: 1.0,
            slow: Slow::default(),
        }
    }

    /// 1 = normal. Muda onde cada amostra da saída cai na música: quem chama acerta o ponto.
    pub fn set_speed(&mut self, speed: f64) {
        self.speed = speed.clamp(0.1, 3.0);
        self.slow = Slow::default();
    }

    pub fn speed(&self) -> f64 {
        self.speed
    }

    pub fn set_music(&mut self, music: Option<Arc<Track>>) {
        self.music = music;
    }

    /// Voz e instrumentos na amostra `i` da música.
    fn song(&self, i: i64) -> [f32; 4] {
        let at = |t: &Track| u64::try_from(i).map_or((0.0, 0.0), |i| t.at(i));
        let v = at(&self.voice);
        let m = self.music.as_ref().map_or((0.0, 0.0), |m| at(m));
        [v.0, v.1, m.0, m.1]
    }

    /// Mais [`HOP`] amostras da saída a partir de `at`.
    fn stitch(&mut self, at: u64) {
        // Dentro do pedaço a música anda na velocidade normal: o meio dele é que fica no lugar certo.
        let hop = HOP as i64;
        let half = 0.5 * HOP as f64;
        let ideal = ((at as f64 + half) * self.speed - half).round() as i64;
        // O que viria depois do pedaço anterior: a emenda procura o trecho mais parecido com isto.
        let natural = if self.slow.next == Some(at) {
            self.slow.last + hop
        } else {
            ideal
        };
        let heard = |f: [f32; 4]| f[0] + f[1] + f[2] + f[3];
        let start = if natural == ideal {
            ideal
        } else {
            let want: Vec<f32> = (0..hop)
                .step_by(4)
                .map(|i| heard(self.song(natural + i)))
                .collect();
            let near: Vec<f32> = (-SEARCH..SEARCH + hop)
                .map(|i| heard(self.song(ideal + i)))
                .collect();
            let alike = |shift: usize| {
                let (mut both, mut power) = (0.0f32, 1e-6f32);
                for (k, w) in want.iter().enumerate() {
                    let x = near[shift + 4 * k];
                    both += w * x;
                    power += x * x;
                }
                // No silêncio e nos empates, o mais perto do lugar certo.
                let off = (shift as i64 - SEARCH).abs() as f32 / SEARCH as f32;
                both / power.sqrt() - 1e-3 * off
            };
            let best = (0..2 * SEARCH as usize)
                .step_by(2)
                .map(|s| (alike(s), s))
                .max_by(|a, b| a.0.total_cmp(&b.0));
            ideal - SEARCH + best.map_or(SEARCH, |b| b.1 as i64)
        };
        self.slow.ready.clear();
        for i in 0..hop {
            let w = 0.5 - 0.5 * (std::f32::consts::PI * (i as f32 + 0.5) / HOP as f32).cos();
            let (a, b) = (self.song(natural + i), self.song(start + i));
            let joined = std::array::from_fn(|c| a[c] * (1.0 - w) + b[c] * w);
            self.slow.ready.push(joined);
        }
        self.slow.used = 0;
        self.slow.last = start;
    }

    /// O tom da nota que soa neste ponto da saída (s da saída).
    fn tone(&self, t: f64) -> f32 {
        let song = t * self.speed;
        let i = self.tones.partition_point(|n| n.end <= song);
        let Some(n) = self.tones.get(i).filter(|n| n.start <= song) else {
            return 0.0;
        };
        let (since, left) = ((song - n.start) / self.speed, (n.end - song) / self.speed);
        let loud = (since / RISE).min(left / FALL).min(1.0) as f32;
        // Onda triangular: tem harmônicos bastantes para se ouvir a altura em caixa pequena.
        let phase = (since * n.hz).fract();
        loud * TONE * (4.0 * (phase - 0.5).abs() - 1.0) as f32
    }
}

impl Source for Desk {
    fn rate(&self) -> u32 {
        self.rate
    }

    fn frames(&self) -> u64 {
        let music = self.music.as_ref().map_or(0, |m| m.frames());
        (self.voice.frames().max(music) as f64 / self.speed) as u64
    }

    fn render(&mut self, at: u64, out: &mut [f32; 2 * BLOCK]) {
        let normal = self.speed == 1.0;
        if !normal {
            if self.slow.next != Some(at) || self.slow.used >= self.slow.ready.len() {
                self.stitch(at);
            }
            self.slow.next = Some(at + BLOCK as u64);
        }
        for (k, o) in out.as_chunks_mut::<2>().0.iter_mut().enumerate() {
            let s = if normal {
                self.song((at + k as u64) as i64)
            } else {
                self.slow.ready[self.slow.used + k]
            };
            let t = k as f32 / BLOCK as f32;
            let g = |a: f32, b: f32| a + (b - a) * t;
            let voice = g(self.now.voice, self.volumes.voice);
            let music = g(self.now.music, self.volumes.music);
            let notes = g(self.now.notes, self.volumes.notes);
            let tone = if notes > 0.0 {
                notes * self.tone((at + k as u64) as f64 / f64::from(self.rate))
            } else {
                0.0
            };
            o[0] = (voice * s[0] + music * s[2] + tone).clamp(-1.0, 1.0);
            o[1] = (voice * s[1] + music * s[3] + tone).clamp(-1.0, 1.0);
        }
        if !normal {
            self.slow.used += BLOCK;
        }
        self.now = self.volumes;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const RATE: u32 = 48_000;
    const ALL: Volumes = Volumes {
        voice: 1.0,
        music: 0.0,
        notes: 0.0,
    };

    fn sine(hz: f64, seconds: f64) -> Arc<Track> {
        let n = (seconds * f64::from(RATE)) as usize;
        let at =
            |i: usize| (std::f64::consts::TAU * hz * i as f64 / f64::from(RATE)).sin() as f32 * 0.5;
        Arc::new(Track {
            samples: (0..n).flat_map(|i| [at(i), at(i)]).collect(),
        })
    }

    fn left(d: &mut Desk, from: u64, blocks: u64) -> Vec<f32> {
        let mut out = [0.0; 2 * BLOCK];
        let mut all = Vec::new();
        for b in 0..blocks {
            d.render(from + b * BLOCK as u64, &mut out);
            all.extend(out.as_chunks::<2>().0.iter().map(|f| f[0]));
        }
        all
    }

    /// Frequência pelas passagens por zero.
    fn hz(x: &[f32]) -> f64 {
        let ups: Vec<usize> = (1..x.len())
            .filter(|i| x[i - 1] < 0.0 && x[*i] >= 0.0)
            .collect();
        (ups.len() - 1) as f64 * f64::from(RATE) / (ups[ups.len() - 1] - ups[0]) as f64
    }

    #[test]
    fn normal_speed_is_the_file() {
        let track = sine(220.0, 1.0);
        let mut d = Desk::new(RATE, track.clone(), None, ALL);
        let x = left(&mut d, 1000, 4);
        assert!(
            x.iter()
                .enumerate()
                .all(|(i, v)| *v == track.samples[2 * (1000 + i)])
        );
    }

    #[test]
    fn slow_keeps_the_pitch_and_the_level() {
        for speed in [0.75, 0.5, 0.25, 1.25, 1.5, 2.0, 3.0] {
            let mut d = Desk::new(RATE, sine(220.0, 2.0), None, ALL);
            d.set_speed(speed);
            assert_eq!(d.frames(), (96_000.0 / speed) as u64);
            let x = left(&mut d, 0, (90.0 / speed.max(1.0)) as u64 / 2 * 2);
            assert!((hz(&x) - 220.0).abs() < 1.5, "{speed}: {}", hz(&x));
            // Emendas fora de fase apagariam o som.
            for part in x.chunks(BLOCK) {
                let peak = part.iter().fold(0.0f32, |m, v| m.max(v.abs()));
                assert!(peak > 0.45, "{speed}: {peak}");
            }
        }
    }

    #[test]
    fn slow_stays_at_the_right_place() {
        // Só há som no segundo 1: a meia velocidade ele sai no segundo 2.
        let mut samples = vec![0.0; 2 * 96_000];
        samples[96_000..96_000 + 9_600].fill(0.5);
        let mut d = Desk::new(RATE, Arc::new(Track { samples }), None, ALL);
        d.set_speed(0.5);
        let x = left(&mut d, 0, 220);
        let first = |x: &[f32]| x.iter().position(|v| *v > 0.25).unwrap() as f64;
        let at = first(&x) / f64::from(RATE);
        assert!((at - 2.0).abs() < 0.03, "{at}");
        d.set_speed(3.0);
        let at = first(&left(&mut d, 0, 60)) / f64::from(RATE);
        assert!((at - 1.0 / 3.0).abs() < 0.03, "{at}");
    }

    #[test]
    fn notes_sound_at_their_pitch_and_only_there() {
        let silence = Arc::new(Track {
            samples: vec![0.0; 2 * 96_000],
        });
        let volumes = Volumes {
            notes: 1.0,
            ..Volumes::default()
        };
        let mut d = Desk::new(RATE, silence, None, volumes);
        d.tones = vec![Tone {
            start: 0.5,
            end: 1.0,
            hz: 330.0,
        }];
        let x = left(&mut d, 0, 150);
        assert!(x[..23_900].iter().chain(&x[48_100..]).all(|v| *v == 0.0));
        assert!((hz(&x[26_000..46_000]) - 330.0).abs() < 1.0);
    }
}
