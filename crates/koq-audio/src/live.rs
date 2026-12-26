//! Voz ao vivo: cada pedaço do microfone vira pontos da curva e nota, no ponto da música em que foi cantado.

use crate::worker::MicBlock;
use koq_core::pitch::{WINDOW, rms};
use koq_core::score::Scorer;
use koq_core::swiftf0::{self, SwiftF0};
use koq_core::ultrastar::Song;
use std::collections::VecDeque;

/// Para a frente, um salto menor que isto é áudio perdido, não um pulo do cantor (s).
const SEEK_AHEAD: f64 = 0.25;
/// Para trás, os relógios corrigem no máximo isto (s).
const SEEK_BACK: f64 = 0.02;
/// Depois de recomeçar, a voz só volta a valer quando chega ao primeiro segundo da música.
const RESTARTED: f64 = 1.0;

#[derive(Clone, Copy, Debug)]
pub struct Settings {
    /// Volume mínimo (RMS) para considerar que há voz.
    pub gate: f64,
    pub any_octave: bool,
}

impl Default for Settings {
    fn default() -> Self {
        Self {
            gate: 10f64.powf(-50.0 / 20.0),
            any_octave: true,
        }
    }
}

/// Um ponto da curva do cantor.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Point {
    /// Instante da música (s).
    pub t: f64,
    /// Semitons, 0 = C4. `None` = sem voz.
    pub pitch: Option<f64>,
    pub hit: bool,
}

/// O instante de cada ponto é este tanto depois do meio do quadro (s): é onde o YIN, o detector até a 0.29, os marcava,
/// e o atraso do microfone de cada PC foi acertado assim.
const MARK_S: f64 = 0.024;

/// O SwiftF0 e o que ele ainda vai responder: ponto da música e volume de cada leitura.
struct Swift {
    detector: SwiftF0,
    pending: VecDeque<(Option<f64>, f64)>,
    window: usize,
}

impl Swift {
    fn new(rate: u32) -> Self {
        Self {
            detector: SwiftF0::new(rate),
            pending: vec![(None, 0.0); swiftf0::BEHIND].into(),
            window: swiftf0::window(rate),
        }
    }

    fn reset(&mut self) {
        self.detector.reset();
        self.forget();
    }

    /// As leituras a caminho são de um trecho que não vale mais.
    fn forget(&mut self) {
        self.pending.iter_mut().for_each(|p| p.0 = None);
    }
}

/// Daqui para cima a amostra está no máximo da escala: o som foi cortado.
const FULL: f32 = 0.999;

pub struct Live {
    pub scorer: Scorer,
    settings: Settings,
    swift: Swift,
    window: VecDeque<f64>,
    frame: Vec<f64>,
    next_index: Option<u64>,
    /// Amostras da música por segundo.
    music_rate: f64,
    points: Vec<Point>,
    last: Option<f64>,
    restarting: bool,
    level: f64,
    /// Última análise: aperiodicidade (`NaN` = o volume barrou) e frequência.
    heard: (f64, Option<f64>),
    /// Maior amostra desde o começo da música (0 a 1) e quantas chegaram ao máximo da escala.
    peak: (f32, u32),
    jumps: u32,
    /// Soma do |desvio| nos quadros acertados e quantos foram.
    deviation: (f64, u32),
}

impl Live {
    pub fn new(song: &Song, settings: Settings, mic_rate: u32, music_rate: u32) -> Self {
        // Mesma duração de janela nos microfones acima de 48 kHz; abaixo, a do 1.x.
        let window = (WINDOW as f64 * (f64::from(mic_rate) / 48_000.0).max(1.0)) as usize;
        Self {
            scorer: Scorer::new(song, settings.any_octave),
            settings,
            swift: Swift::new(mic_rate),
            window: vec![0.0; window].into(),
            frame: vec![0.0; window],
            next_index: None,
            music_rate: f64::from(music_rate),
            points: Vec::new(),
            last: None,
            restarting: false,
            level: 0.0,
            heard: (f64::NAN, None),
            peak: (0.0, 0),
            jumps: 0,
            deviation: (0.0, 0),
        }
    }

    /// Devolve `false` se o pedaço ainda é de antes do recomeço e não deve ser gravado.
    pub fn feed(&mut self, b: &MicBlock) -> bool {
        if self.next_index.is_some_and(|n| n != b.index) {
            // Faltou áudio: a janela não pode emendar dois trechos diferentes.
            self.silence();
        }
        self.next_index = Some(b.index + b.samples.len() as u64);
        if self.restarting
            && let Some((at, _)) = b.music
            && at / self.music_rate < RESTARTED
        {
            self.restarting = false;
        }
        for (k, s) in b.samples.iter().enumerate() {
            self.peak.0 = self.peak.0.max(s.abs());
            self.peak.1 += u32::from(s.abs() >= FULL);
            self.window.pop_front();
            self.window.push_back(f64::from(*s));
            let at = b.music.map(|(p, step)| p + step * (k + 1) as f64);
            let at = at.map(|a| a / self.music_rate);
            if let Some(r) = self.swift.detector.push(*s) {
                self.read(r, at);
            }
        }
        !self.restarting
    }

    /// A voz de antes não emenda com a que vem.
    fn silence(&mut self) {
        self.window.iter_mut().for_each(|s| *s = 0.0);
        self.swift.reset();
    }

    /// Volume da janela, que fica em `frame`.
    fn measure(&mut self) {
        for (f, w) in self.frame.iter_mut().zip(&self.window) {
            *f = *w;
        }
        self.level = rms(&self.frame);
    }

    /// Leitura do SwiftF0. Ela é de um quadro de antes, no ponto da música guardado naquela hora; `now` é o
    /// ponto da música agora.
    fn read(&mut self, r: swiftf0::Reading, now: Option<f64>) {
        self.measure();
        let now = now.filter(|_| !self.restarting);
        let swift = &mut self.swift;
        swift.pending.push_back((now, self.level));
        let at = swift.pending.pop_front().and_then(|p| p.0);
        // O volume é o da janela em volta do quadro, que acaba uma leitura depois do centro dele.
        let level = swift.pending.front().map_or(0.0, |p| p.1);
        self.heard = if level > self.settings.gate {
            let voiced = r.confidence >= swiftf0::CONFIDENCE;
            (1.0 - r.confidence, voiced.then_some(r.hz))
        } else {
            (f64::NAN, None)
        };
        self.mark(at.map(|t| t - swiftf0::DELAY_S + MARK_S));
    }

    /// O que foi ouvido vira ponto da curva e nota em `t`.
    fn mark(&mut self, t: Option<f64>) {
        let Some(t) = t.filter(|_| !self.restarting) else {
            return;
        };
        if let Some(last) = self.last
            && !(-SEEK_BACK..SEEK_AHEAD).contains(&(t - last))
        {
            self.jumps += 1;
            self.scorer.seek(t);
            self.points.retain(|p| p.t < t);
        }
        self.last = Some(t);
        let f = self.scorer.frame(t, self.heard.1);
        if f.hit
            && let (Some(p), Some(n)) = (f.pitch, f.note)
        {
            self.deviation.0 += (p - n).abs();
            self.deviation.1 += 1;
        }
        self.points.push(Point {
            t,
            pitch: f.pitch,
            hit: f.hit,
        });
    }

    /// Começa a música de novo, do zero.
    pub fn restart(&mut self) {
        self.scorer.restart();
        self.points.clear();
        self.last = None;
        self.restarting = true;
        self.swift.forget();
        self.peak = (0.0, 0);
        self.jumps = 0;
        self.deviation = (0.0, 0);
    }

    /// Um dispositivo caiu e voltou, e a música continua de `t`: não conta como pulo, e o que já foi
    /// cantado não é refeito.
    pub fn resume(&mut self, t: f64) {
        self.scorer.resume(t);
        self.points.retain(|p| p.t < t);
        self.last = None;
        self.next_index = None;
        self.silence();
    }

    /// Recomeçou e ainda não chegou voz do começo da música.
    pub fn waiting(&self) -> bool {
        self.restarting
    }

    /// Curva entre dois instantes da música.
    pub fn points(&self, from: f64, to: f64) -> impl Iterator<Item = &Point> {
        // Depois de um pulo para a frente e outro para trás a ordem se mantém: `mark` tira o que
        // vinha depois do ponto de volta.
        let first = self.points.partition_point(|p| p.t < from);
        self.points[first..].iter().take_while(move |p| p.t <= to)
    }

    /// Volume do microfone agora, em dB (0 = máximo).
    pub fn level_db(&self) -> f64 {
        20.0 * self.level.max(1e-6).log10()
    }

    /// Pico do microfone desde o começo da música (dB) e quantas amostras estouraram.
    pub fn peak(&self) -> (f64, u32) {
        (20.0 * f64::from(self.peak.0).max(1e-6).log10(), self.peak.1)
    }

    /// Aperiodicidade (1 menos a confiança da rede; `NaN` = o volume barrou) e frequência de agora.
    pub fn heard(&self) -> (f64, Option<f64>) {
        self.heard
    }

    /// Amostras do microfone que cada análise olha.
    pub fn window(&self) -> usize {
        self.swift.window
    }

    /// Dobra de oitava ligada.
    pub fn any_octave(&self) -> bool {
        self.settings.any_octave
    }

    /// Volume mínimo (dB) e aperiodicidade máxima (1 menos a confiança da rede).
    pub fn limits(&self) -> (f64, f64) {
        (20.0 * self.settings.gate.log10(), 1.0 - swiftf0::CONFIDENCE)
    }

    /// Quantas vezes o cantor pulou para outro ponto.
    pub fn jumps(&self) -> u32 {
        self.jumps
    }

    /// Desvio médio da voz nas notas acertadas, em semitons.
    pub fn deviation(&self) -> Option<f64> {
        (self.deviation.1 > 0).then(|| self.deviation.0 / f64::from(self.deviation.1))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const RATE: u32 = 48_000;

    /// 8 notas de 1 s, todas em A4 (9 semitons); a última é dourada.
    fn song() -> Song {
        let mut t = String::from("#BPM:15\n");
        for k in 0..8 {
            let kind = if k == 7 { '*' } else { ':' };
            t += &format!("{kind} {k} 1 9 a\n");
        }
        Song::parse(t.as_bytes()).unwrap()
    }

    /// Canta A4 de `from` a `to` segundos da música.
    fn sing(live: &mut Live, index: &mut u64, from: f64, to: f64) -> bool {
        let rate = f64::from(RATE);
        let mut kept = true;
        for b in 0..((to - from) * 100.0).round() as u64 {
            let samples: Vec<f32> = (0..480)
                .map(|k| {
                    let t = (*index + k) as f64 / rate;
                    // Com harmônicos, como uma voz: um seno puro o SwiftF0 não toma por canto.
                    let p = t * 440.0 * std::f64::consts::TAU;
                    let wave = (1..=8).map(|h| (p * f64::from(h)).sin() / f64::from(h));
                    wave.sum::<f64>() as f32 * 0.2
                })
                .collect();
            kept = live.feed(&MicBlock {
                index: *index,
                samples: &samples,
                music: Some((from * rate + (b * 480) as f64, 1.0)),
            });
            *index += 480;
        }
        kept
    }

    #[test]
    fn a_perfect_song_scores_almost_everything() {
        let mut live = Live::new(&song(), Settings::default(), RATE, RATE);
        let mut i = 0;
        sing(&mut live, &mut i, 0.0, 8.2);
        assert!(
            live.scorer.score().points > 9850,
            "{:?}",
            live.scorer.score()
        );
        assert_eq!((live.scorer.golden().hit, live.jumps()), (1, 0));
        assert!(live.deviation().unwrap() < 0.1);
        assert!((62..=63).contains(&live.points(2.0, 3.0).count()));
    }

    #[test]
    fn a_jump_counts_and_cuts_the_curve() {
        let mut live = Live::new(&song(), Settings::default(), RATE, RATE);
        let mut i = 0;
        sing(&mut live, &mut i, 0.0, 4.0);
        i += 4800; // 100 ms perdidos não são um pulo
        sing(&mut live, &mut i, 4.1, 5.0);
        assert_eq!(live.jumps(), 0);
        sing(&mut live, &mut i, 2.0, 3.0);
        assert_eq!(live.jumps(), 1);
        assert_eq!(live.points(3.1, 9.0).count(), 0);
        assert!(live.points(0.0, 2.0).count() > 100);
    }

    #[test]
    fn what_was_sung_before_the_restart_does_not_count() {
        let mut live = Live::new(&song(), Settings::default(), RATE, RATE);
        let mut i = 0;
        sing(&mut live, &mut i, 0.0, 5.0);
        live.restart();
        assert!(!sing(&mut live, &mut i, 5.0, 5.2));
        assert_eq!(live.scorer.score().points, 0);
        assert!(sing(&mut live, &mut i, 0.0, 2.0));
        assert_eq!(live.jumps(), 0);
        assert!((live.scorer.score().coverage - 2.0 / 9.0).abs() < 0.01);
    }

    /// Cada leitura do SwiftF0 cai no ponto da música em que foi cantada, e não no de quando saiu.
    #[test]
    fn each_reading_marks_the_moment_it_was_sung() {
        let mut live = Live::new(&song(), Settings::default(), RATE, RATE);
        let mut i = 0;
        let silence = [0.0; 480];
        for b in 0..200 {
            live.feed(&MicBlock {
                index: i,
                samples: &silence,
                music: Some((f64::from(b * 480), 1.0)),
            });
            i += 480;
        }
        sing(&mut live, &mut i, 2.0, 3.0);
        let first = live.points(0.0, 9.0).find(|p| p.pitch.is_some());
        let error = first.unwrap().t - MARK_S - 2.0;
        assert!(error.abs() < 0.025, "{error}");
    }

    #[test]
    fn forgets_what_came_before_a_restart_or_a_jump() {
        let mut live = Live::new(&song(), Settings::default(), RATE, RATE);
        let mut i = 0;
        sing(&mut live, &mut i, 0.0, 5.0);
        live.restart();
        assert!(!sing(&mut live, &mut i, 5.0, 5.2));
        assert!(sing(&mut live, &mut i, 0.0, 2.0));
        assert_eq!(live.jumps(), 0);
        assert!(live.points(2.1, 9.0).next().is_none());
        sing(&mut live, &mut i, 1.0, 1.5);
        assert_eq!(live.jumps(), 1);
        assert!(live.points(1.6, 9.0).next().is_none());
    }
}
