//! Voz ao vivo: cada pedaço do microfone vira pontos da curva e nota, no ponto da música em que foi cantado.

use crate::worker::MicBlock;
use koq_core::pitch::{MAX_HZ, MIN_HZ, THRESHOLD, WINDOW, Yin, rms};
use koq_core::score::Scorer;
use koq_core::swiftf0::{self, SwiftF0};
use koq_core::ultrastar::Song;
use std::collections::VecDeque;

/// Análises por segundo de voz, como a tela do 1.x. Aqui elas não dependem da tela.
/// TESTE 0.10.7: 60, como o 1.x (na 0.10.2 a 0.10.6 eram 120).
pub const FPS: f64 = 60.0;
/// Para a frente, um salto menor que isto é áudio perdido, não um pulo do cantor (s).
const SEEK_AHEAD: f64 = 0.25;
/// Para trás, os relógios corrigem no máximo isto (s).
const SEEK_BACK: f64 = 0.02;
/// Depois de recomeçar, a voz só volta a valer quando chega ao primeiro segundo da música.
const RESTARTED: f64 = 1.0;

/// Quem acha a altura da voz.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Detector {
    #[default]
    Yin,
    /// EM TESTE: a nota sai diferente da do YIN, então não vai a placar nenhum.
    SwiftF0,
}

impl Detector {
    fn other(self) -> Self {
        match self {
            Self::Yin => Self::SwiftF0,
            Self::SwiftF0 => Self::Yin,
        }
    }
}

#[derive(Clone, Copy, Debug)]
pub struct Settings {
    pub detector: Detector,
    /// Volume mínimo (RMS) para considerar que há voz.
    pub gate: f64,
    /// Limiar do YIN.
    pub threshold: f64,
    pub any_octave: bool,
    /// Comparar: o outro detector ouve a mesma voz, com a curva e a nota dele ([`Live::rival`]).
    pub compare: bool,
}

impl Default for Settings {
    fn default() -> Self {
        Self {
            detector: Detector::default(),
            gate: 10f64.powf(-50.0 / 20.0),
            threshold: THRESHOLD,
            any_octave: true,
            compare: false,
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

/// Onde fica, no canto, o meio da voz que o YIN mede: este tanto antes do fim da janela (s). Os pontos do
/// SwiftF0, que têm centro exato, são marcados com a mesma folga, para a nota comparar os mesmos instantes.
const YIN_CENTRE: f64 = 0.024;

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
    yin: Yin,
    /// Só quando é ele que mede.
    swift: Option<Swift>,
    rival: Option<Box<Live>>,
    window: VecDeque<f64>,
    frame: Vec<f64>,
    /// Amostras do microfone entre duas análises, e quantas faltam para a próxima.
    hop: usize,
    left: usize,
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
        let hop = (f64::from(mic_rate) / FPS).round() as usize;
        Self {
            scorer: Scorer::new(song, settings.any_octave),
            settings,
            yin: Yin::new(mic_rate, window),
            swift: (settings.detector == Detector::SwiftF0).then(|| Swift::new(mic_rate)),
            rival: settings.compare.then(|| {
                let other = Settings {
                    detector: settings.detector.other(),
                    compare: false,
                    ..settings
                };
                Box::new(Self::new(song, other, mic_rate, music_rate))
            }),
            window: vec![0.0; window].into(),
            frame: vec![0.0; window],
            hop,
            left: hop,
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
        if let Some(r) = &mut self.rival {
            r.feed(b);
        }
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
            if let Some(swift) = &mut self.swift {
                if let Some(r) = swift.detector.push(*s) {
                    self.read(r, at);
                }
                continue;
            }
            self.left -= 1;
            if self.left == 0 {
                self.left = self.hop;
                self.analyze(at);
            }
        }
        !self.restarting
    }

    /// A voz de antes não emenda com a que vem.
    fn silence(&mut self) {
        self.window.iter_mut().for_each(|s| *s = 0.0);
        if let Some(s) = &mut self.swift {
            s.reset();
        }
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
        let Some(swift) = &mut self.swift else { return };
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
        self.mark(at.map(|t| t - swiftf0::DELAY_S + YIN_CENTRE));
    }

    fn analyze(&mut self, t: Option<f64>) {
        self.measure();
        self.heard = if self.level > self.settings.gate {
            let d = self.yin.detect(&self.frame, self.settings.threshold);
            (d.cmin, d.hz)
        } else {
            (f64::NAN, None)
        };
        self.mark(t);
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
        if let Some(r) = &mut self.rival {
            r.restart();
        }
        self.scorer.restart();
        self.points.clear();
        self.last = None;
        self.restarting = true;
        if let Some(s) = &mut self.swift {
            s.forget();
        }
        self.peak = (0.0, 0);
        self.jumps = 0;
        self.deviation = (0.0, 0);
    }

    /// Um dispositivo caiu e voltou, e a música continua de `t`: não conta como pulo, e o que já foi
    /// cantado não é refeito.
    pub fn resume(&mut self, t: f64) {
        if let Some(r) = &mut self.rival {
            r.resume(t);
        }
        self.scorer.resume(t);
        self.points.retain(|p| p.t < t);
        self.last = None;
        self.next_index = None;
        self.silence();
    }

    /// O outro detector, quando se comparam os dois. Ele recebe os mesmos pedaços da voz e responde no tempo dele,
    /// como sozinho.
    pub fn rival(&self) -> Option<&Live> {
        self.rival.as_deref()
    }

    /// Recomeçou e ainda não chegou voz do começo da música.
    pub fn waiting(&self) -> bool {
        self.restarting
    }

    /// Curva entre dois instantes da música.
    pub fn points(&self, from: f64, to: f64) -> impl Iterator<Item = &Point> {
        // Depois de um pulo para a frente e outro para trás a ordem se mantém: `analyze` tira o que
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

    /// Aperiodicidade (`NaN` = o volume barrou) e frequência de agora.
    pub fn heard(&self) -> (f64, Option<f64>) {
        self.heard
    }

    /// Análises por segundo, amostras do microfone que cada uma olha e a faixa (Hz).
    pub fn analyses(&self) -> (f64, usize, (f64, f64)) {
        match &self.swift {
            None => (FPS, self.yin.window(), (MIN_HZ, MAX_HZ)),
            Some(s) => (
                1.0 / swiftf0::HOP_S,
                s.window,
                (swiftf0::MIN_HZ, swiftf0::MAX_HZ),
            ),
        }
    }

    /// Dobra de oitava ligada.
    pub fn any_octave(&self) -> bool {
        self.settings.any_octave
    }

    /// Volume mínimo (dB) e limiar de periodicidade.
    pub fn limits(&self) -> (f64, f64) {
        let threshold = match self.settings.detector {
            Detector::Yin => self.settings.threshold,
            Detector::SwiftF0 => 1.0 - swiftf0::CONFIDENCE,
        };
        (20.0 * self.settings.gate.log10(), threshold)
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
        sing(&mut live, &mut i, 0.0, 8.0);
        assert!(
            live.scorer.score().points > 9900,
            "{:?}",
            live.scorer.score()
        );
        assert_eq!((live.scorer.golden().hit, live.jumps()), (1, 0));
        assert!(live.deviation().unwrap() < 0.02);
        assert!(live.points(2.0, 3.0).count() >= 59);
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

    fn swift() -> Live {
        let settings = Settings {
            detector: Detector::SwiftF0,
            ..Settings::default()
        };
        Live::new(&song(), settings, RATE, RATE)
    }

    #[test]
    fn swiftf0_scores_the_same_notes() {
        let mut live = swift();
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

    /// Cada leitura do SwiftF0 cai no ponto da música em que foi cantada, e não no de quando saiu.
    #[test]
    fn swiftf0_marks_the_moment_it_was_sung() {
        let mut live = swift();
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
        let error = first.unwrap().t - YIN_CENTRE - 2.0;
        assert!(error.abs() < 0.025, "{error}");
    }

    #[test]
    fn swiftf0_forgets_what_came_before_a_restart_or_a_jump() {
        let mut live = swift();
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

    /// Comparando, cada detector dá os mesmos pontos e a mesma nota que daria sozinho, também depois de
    /// áudio perdido, de um pulo e de recomeçar.
    #[test]
    fn comparing_changes_nothing_in_either_detector() {
        let run = |detector, compare| {
            let settings = Settings {
                detector,
                compare,
                ..Settings::default()
            };
            let mut live = Live::new(&song(), settings, RATE, RATE);
            let mut i = 0;
            sing(&mut live, &mut i, 0.0, 3.0);
            live.restart();
            sing(&mut live, &mut i, 0.0, 3.0);
            i += 4800;
            sing(&mut live, &mut i, 3.1, 6.0);
            sing(&mut live, &mut i, 5.0, 7.0);
            live
        };
        let seen = |l: &Live| {
            let points = l.points(-1.0, 99.0).map(|p| (p.t, p.pitch));
            (points.collect::<Vec<_>>(), l.scorer.score().points)
        };
        let both = run(Detector::Yin, true);
        assert_eq!(seen(&both), seen(&run(Detector::Yin, false)));
        let alone = run(Detector::SwiftF0, false);
        assert_eq!(seen(both.rival().unwrap()), seen(&alone));
        assert!(alone.rival().is_none());
    }
}
