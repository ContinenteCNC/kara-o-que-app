//! Escalas de treino: as notas de uma escala, no tempo, e o `.txt` do UltraStar que as canta.
//!
//! Alturas como no UltraStar: semitons, 0 = dó central (C4). O áudio é feito fora daqui (koq-media).

use crate::ultrastar::Song;
use std::fmt::Write;

/// Chave do cabeçalho que marca um exercício (vale nos placares como qualquer música). O valor é o som
/// ("piano", "synth").
pub const TAG: &str = "KOQ-EXERCISE";
/// Um beat do `.txt` dura 15/BPM s: com 600, 25 ms. Durações e espaços andam de 25 em 25 ms.
pub const BPM: u32 = 600;
pub const BEAT_MS: u32 = 15_000 / BPM;
/// Silêncio antes da primeira nota (ms).
pub const LEAD_MS: u32 = 2_000;
/// Pausa padrão entre uma repetição e a próxima (ms), além do espaço entre notas. É a do placar: ver [`rest_shift`].
pub const REST_MS: u32 = 1_500;
/// Chave do cabeçalho com a pausa (ms), só quando não é a padrão.
pub const REST_TAG: &str = "KOQ-REST";
/// Frase mais longa na tela; uma subida maior é dividida.
const MAX_LINE: usize = 13;

pub const NOTE_MS: (u32, u32) = (100, 4_000);
pub const GAP_MS: (u32, u32) = (0, 2_000);
pub const REST_LIMITS_MS: (u32, u32) = (500, 5_000);
pub const REPEATS: (u32, u32) = (1, 20);
/// Oitava da tônica (a do dó central é 4).
pub const OCTAVE: (i32, i32) = (1, 6);

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Scale {
    Major,
    NaturalMinor,
    HarmonicMinor,
    /// Sobe com a 6ª e a 7ª maiores e desce como a menor natural, como se estuda.
    MelodicMinor,
    MajorPentatonic,
    MinorPentatonic,
    Chromatic,
    Dorian,
    Phrygian,
    Lydian,
    Mixolydian,
    Locrian,
}

impl Scale {
    pub const ALL: [Self; 12] = [
        Self::Major,
        Self::NaturalMinor,
        Self::HarmonicMinor,
        Self::MelodicMinor,
        Self::MajorPentatonic,
        Self::MinorPentatonic,
        Self::Chromatic,
        Self::Dorian,
        Self::Phrygian,
        Self::Lydian,
        Self::Mixolydian,
        Self::Locrian,
    ];

    /// Semitons acima da tônica dentro de uma oitava, subindo.
    pub fn steps(self, up: bool) -> &'static [i32] {
        match self {
            Self::Major => &[0, 2, 4, 5, 7, 9, 11],
            Self::NaturalMinor => &[0, 2, 3, 5, 7, 8, 10],
            Self::HarmonicMinor => &[0, 2, 3, 5, 7, 8, 11],
            Self::MelodicMinor if up => &[0, 2, 3, 5, 7, 9, 11],
            Self::MelodicMinor => Self::NaturalMinor.steps(up),
            Self::MajorPentatonic => &[0, 2, 4, 7, 9],
            Self::MinorPentatonic => &[0, 3, 5, 7, 10],
            Self::Chromatic => &[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11],
            Self::Dorian => &[0, 2, 3, 5, 7, 9, 10],
            Self::Phrygian => &[0, 1, 3, 5, 7, 8, 10],
            Self::Lydian => &[0, 2, 4, 6, 7, 9, 11],
            Self::Mixolydian => &[0, 2, 4, 5, 7, 9, 10],
            Self::Locrian => &[0, 1, 3, 5, 6, 8, 10],
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Direction {
    Up,
    Down,
    /// Sobe e desce sem repetir a nota de cima.
    UpDown,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Exercise {
    pub scale: Scale,
    /// 0 = dó ... 11 = si.
    pub tonic: i32,
    /// Oitava da tônica, como em C4.
    pub octave: i32,
    /// Quantas oitavas a escala cobre: 1 ou 2.
    pub octaves: u32,
    pub direction: Direction,
    /// Duração de cada nota (ms).
    pub note_ms: u32,
    /// Silêncio entre uma nota e a próxima (ms).
    pub gap_ms: u32,
    /// Pausa entre uma repetição e a próxima (ms), além do espaço entre notas.
    pub rest_ms: u32,
    pub repeats: u32,
}

/// Uma nota no tempo, em ms desde o começo do áudio.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Timed {
    pub start_ms: u32,
    pub ms: u32,
    pub pitch: i32,
}

impl Exercise {
    /// Os valores dentro dos limites, e os tempos em beats inteiros.
    pub fn clamped(mut self) -> Self {
        let beats = |ms: u32, (lo, hi): (u32, u32)| {
            let ms = ms.clamp(lo, hi);
            (ms + BEAT_MS / 2) / BEAT_MS * BEAT_MS
        };
        self.tonic = self.tonic.rem_euclid(12);
        self.octave = self.octave.clamp(OCTAVE.0, OCTAVE.1);
        self.octaves = self.octaves.clamp(1, 2);
        self.note_ms = beats(self.note_ms, NOTE_MS);
        self.gap_ms = beats(self.gap_ms, GAP_MS);
        self.rest_ms = beats(self.rest_ms, REST_LIMITS_MS);
        self.repeats = self.repeats.clamp(REPEATS.0, REPEATS.1);
        self
    }

    /// Altura da tônica no UltraStar.
    pub fn root(&self) -> i32 {
        (self.octave - 4) * 12 + self.tonic
    }

    /// Subida da tônica até a tônica de cima (incluída).
    fn ascending(&self) -> Vec<i32> {
        let root = self.root();
        let mut out = Vec::new();
        for o in 0..self.octaves as i32 {
            out.extend(self.scale.steps(true).iter().map(|s| root + 12 * o + s));
        }
        out.push(root + 12 * self.octaves as i32);
        out
    }

    /// Descida da tônica de cima até a de baixo (incluídas).
    fn descending(&self) -> Vec<i32> {
        let root = self.root();
        let mut out = vec![root + 12 * self.octaves as i32];
        for o in (0..self.octaves as i32).rev() {
            let steps = self.scale.steps(false).iter().rev();
            out.extend(steps.map(|s| root + 12 * o + s));
        }
        out
    }

    /// As alturas de uma repetição, em trechos que viram frases.
    pub fn runs(&self) -> Vec<Vec<i32>> {
        let runs = match self.direction {
            Direction::Up => vec![self.ascending()],
            Direction::Down => vec![self.descending()],
            Direction::UpDown => vec![self.ascending(), self.descending()[1..].to_vec()],
        };
        runs.into_iter().flat_map(split).collect()
    }

    /// Todas as notas, frase por frase, em ms desde o começo do áudio.
    pub fn plan(&self) -> Vec<Vec<Timed>> {
        let ex = self.clamped();
        let mut at = LEAD_MS;
        let mut lines = Vec::new();
        for r in 0..ex.repeats {
            if r > 0 {
                at += ex.rest_ms;
            }
            for run in ex.runs() {
                let mut line = Vec::new();
                for pitch in run {
                    line.push(Timed {
                        start_ms: at,
                        ms: ex.note_ms,
                        pitch,
                    });
                    at += ex.note_ms + ex.gap_ms;
                }
                lines.push(line);
            }
        }
        lines
    }

    /// Fim da última nota (ms).
    pub fn end_ms(&self) -> u32 {
        let plan = self.plan();
        plan.last()
            .and_then(|l| l.last())
            .map_or(LEAD_MS, |n| n.start_ms + n.ms)
    }

    /// O `.txt` do UltraStar. `names` são os nomes das 12 notas a partir do dó, que viram a letra; `sound`
    /// vai na marca [`TAG`].
    pub fn txt(
        &self,
        title: &str,
        artist: &str,
        audio: &str,
        names: &[String],
        sound: &str,
    ) -> String {
        let clean = |s: &str| s.replace(['\r', '\n'], " ").trim().to_owned();
        let mut out = String::new();
        let _ = writeln!(out, "#TITLE:{}", clean(title));
        let _ = writeln!(out, "#ARTIST:{}", clean(artist));
        let _ = writeln!(out, "#MP3:{}", clean(audio));
        let _ = writeln!(out, "#BPM:{BPM}");
        let _ = writeln!(out, "#GAP:{LEAD_MS}");
        let _ = writeln!(out, "#{TAG}:{}", clean(sound));
        let ex = self.clamped();
        if ex.repeats > 1 && ex.rest_ms != REST_MS {
            let _ = writeln!(out, "#{REST_TAG}:{}", ex.rest_ms);
        }
        let beat = |ms: u32| (ms - LEAD_MS) / BEAT_MS;
        for (i, line) in self.plan().iter().enumerate() {
            if i > 0 {
                let _ = writeln!(out, "- {}", beat(line[0].start_ms));
            }
            for n in line {
                let name = names
                    .get(n.pitch.rem_euclid(12) as usize)
                    .map_or_else(|| "~".to_owned(), |s| clean(s));
                let _ = writeln!(
                    out,
                    ": {} {} {} {name} ",
                    beat(n.start_ms),
                    n.ms / BEAT_MS,
                    n.pitch
                );
            }
        }
        out.push_str("E\n");
        out
    }
}

/// O exercício que dá exatamente as notas de um texto de [`crate::summary::chart`], se alguma escala dá: quem ouve a
/// sessão de outra pessoa pode criá-la de novo, com o mesmo hash. A pausa não está no texto: vem sempre a padrão. Duas escalas podem ter as mesmas notas (a menor melódica
/// e a natural, descendo); vale a primeira.
pub fn from_chart(chart: &str) -> Option<Exercise> {
    let song = crate::summary::song_from_chart(chart, 0.0, "", "")?;
    let [first, second, ..] = &song.notes[..] else {
        return None;
    };
    let ms = |beats: i64| u32::try_from(beats).ok()?.checked_mul(BEAT_MS);
    let note_ms = ms(first.beats)?;
    let gap_ms = ms(second.beat - first.beat - first.beats)?;
    let root = song.notes.iter().map(|n| n.pitch).min()?;
    for scale in Scale::ALL {
        for direction in [Direction::Up, Direction::Down, Direction::UpDown] {
            for octaves in [1, 2] {
                let one = Exercise {
                    scale,
                    tonic: root.rem_euclid(12),
                    octave: root.div_euclid(12) + 4,
                    octaves,
                    direction,
                    note_ms,
                    gap_ms,
                    rest_ms: REST_MS,
                    repeats: 1,
                };
                let notes: usize = one.runs().iter().map(Vec::len).sum();
                if !song.notes.len().is_multiple_of(notes) {
                    continue;
                }
                let e = Exercise {
                    repeats: u32::try_from(song.notes.len() / notes).ok()?,
                    ..one
                };
                // Fora dos limites do gerador, não foi feito aqui.
                if e != e.clamped() {
                    continue;
                }
                let made = Song::parse(e.txt("", "", "", &[], "").as_bytes());
                if made.is_ok_and(|s| crate::summary::chart(&s) == chart) {
                    return Some(e);
                }
            }
        }
    }
    None
}

/// O `.txt` é um exercício feito aqui.
pub fn is_exercise(song: &Song) -> bool {
    song.tag(TAG).is_some()
}

/// A pausa entre repetições de uma escala do programa, se não é a padrão (ms).
pub fn rest_of(song: &Song) -> Option<u32> {
    rest_shift(song).map(|(rest, _)| rest)
}

/// Escalas que só diferem na pausa entre repetições ficam no mesmo placar (pedido do dono, 0.29.0): o hash e as contas do
/// resumo usam a pausa padrão, [`REST_MS`]. Devolve a pausa do arquivo e quantos beats cada nota anda para ficar onde
/// estaria com a padrão. `None` = nada a mudar: música, pausa padrão ou um arquivo que não é exatamente do gerador.
pub(crate) fn rest_shift(song: &Song) -> Option<(u32, Vec<i64>)> {
    if !is_exercise(song) || song.tag("BPM")?.trim().parse() != Ok(BPM) {
        return None;
    }
    let rest: u32 = song.tag(REST_TAG)?.trim().parse().ok()?;
    let valid =
        (REST_LIMITS_MS.0..=REST_LIMITS_MS.1).contains(&rest) && rest.is_multiple_of(BEAT_MS);
    if !valid || rest == REST_MS || song.notes.iter().any(|n| !n.kind.pitched()) {
        return None;
    }
    let beats = |ms: u32| i64::from(ms / BEAT_MS);
    let mut gaps = (song.notes.windows(2)).map(|w| w[1].beat - w[0].beat - w[0].beats);
    // Dentro de uma repetição o espaço é sempre o mesmo; entre duas, ele mais a pausa.
    let gap = gaps.clone().next()?;
    let (mut shift, mut out) = (0, vec![0]);
    let ours = gaps.all(|g| {
        if g == gap + beats(rest) {
            shift += beats(REST_MS) - beats(rest);
        }
        out.push(shift);
        g == gap || g == gap + beats(rest)
    });
    (ours && shift != 0).then_some((rest, out))
}

/// Divide um trecho longo em partes quase iguais de até [`MAX_LINE`] notas.
fn split(run: Vec<i32>) -> Vec<Vec<i32>> {
    let parts = run.len().div_ceil(MAX_LINE);
    let size = run.len().div_ceil(parts);
    run.chunks(size).map(<[i32]>::to_vec).collect()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::summary::{Summary, chart, chart as chart_of, song_hash};

    fn ex(scale: Scale, direction: Direction) -> Exercise {
        Exercise {
            scale,
            tonic: 0,
            octave: 4,
            octaves: 1,
            direction,
            note_ms: 500,
            gap_ms: 100,
            rest_ms: REST_MS,
            repeats: 1,
        }
    }

    fn pitches(e: &Exercise) -> Vec<i32> {
        e.plan().into_iter().flatten().map(|n| n.pitch).collect()
    }

    #[test]
    fn major_up_and_down() {
        let e = ex(Scale::Major, Direction::UpDown);
        assert_eq!(
            pitches(&e),
            [0, 2, 4, 5, 7, 9, 11, 12, 11, 9, 7, 5, 4, 2, 0]
        );
        // Sobe numa frase e desce em outra.
        assert_eq!(e.plan().len(), 2);
    }

    #[test]
    fn melodic_minor_comes_down_natural() {
        let e = Exercise {
            tonic: 9,
            octave: 3,
            ..ex(Scale::MelodicMinor, Direction::UpDown)
        };
        // Lá menor melódica: fá# e sol# na subida, fá e sol na descida.
        assert_eq!(
            pitches(&e),
            [-3, -1, 0, 2, 4, 6, 8, 9, 7, 5, 4, 2, 0, -1, -3]
        );
    }

    #[test]
    fn every_scale_spans_its_octaves() {
        for scale in Scale::ALL {
            for up in [true, false] {
                let steps = scale.steps(up);
                assert_eq!(steps[0], 0);
                assert!(steps.windows(2).all(|w| w[0] < w[1] && w[1] < 12));
            }
            let e = Exercise {
                octaves: 2,
                ..ex(scale, Direction::Down)
            };
            let p = pitches(&e);
            assert_eq!((p[0], *p.last().unwrap()), (24, 0));
            assert_eq!(p.len(), scale.steps(false).len() * 2 + 1);
        }
    }

    #[test]
    fn the_notes_alone_give_the_scale_back() {
        let chart = |e: &Exercise| {
            let txt = e.txt("t", "a", "a.flac", &[], "piano");
            chart_of(&Song::parse(txt.as_bytes()).unwrap())
        };
        for scale in Scale::ALL {
            for direction in [Direction::Up, Direction::Down, Direction::UpDown] {
                for (octaves, tonic, octave, gap_ms, repeats) in
                    [(1, 0, 3, 200, 3), (2, 11, 1, 0, 1), (2, 1, 6, 2_000, 20)]
                {
                    let e = Exercise {
                        scale,
                        tonic,
                        octave,
                        octaves,
                        direction,
                        note_ms: 825,
                        gap_ms,
                        rest_ms: REST_MS,
                        repeats,
                    };
                    let found = from_chart(&chart(&e)).unwrap();
                    assert_eq!(chart(&found), chart(&e), "{e:?}");
                    let same = (found.tonic, found.octave, found.octaves, found.repeats);
                    assert_eq!(same, (tonic, octave, octaves, repeats));
                }
            }
        }
        // Uma nota trocada, outro BPM ou uma música: não é escala.
        let good = chart(&ex(Scale::Major, Direction::Up));
        assert!(from_chart(&good.replace("20 12\n", "20 13\n")).is_none());
        assert!(from_chart(&good.replace("bpm 600", "bpm 300")).is_none());
        assert!(from_chart("koq-song 1\nbpm 600\nN 0 4 0\n").is_none());
        assert!(from_chart("").is_none());
    }

    #[test]
    fn long_runs_become_several_lines() {
        let e = Exercise {
            octaves: 2,
            ..ex(Scale::Chromatic, Direction::Up)
        };
        let lines = e.plan();
        assert_eq!(lines.iter().map(Vec::len).collect::<Vec<_>>(), [13, 12]);
    }

    #[test]
    fn values_are_clamped_to_whole_beats() {
        let e = Exercise {
            tonic: -1,
            octave: 9,
            note_ms: 512,
            gap_ms: 5_000,
            rest_ms: 60_000,
            repeats: 0,
            ..ex(Scale::Major, Direction::Up)
        }
        .clamped();
        assert_eq!(
            (e.tonic, e.octave, e.note_ms, e.gap_ms, e.rest_ms, e.repeats),
            (11, 6, 500, 2_000, 5_000, 1)
        );
    }

    #[test]
    fn timing_with_repeats() {
        let e = Exercise {
            repeats: 2,
            ..ex(Scale::MajorPentatonic, Direction::Up)
        };
        let lines = e.plan();
        assert_eq!(lines.len(), 2);
        assert_eq!(lines[0][0].start_ms, LEAD_MS);
        assert_eq!(lines[0][1].start_ms, LEAD_MS + 600);
        // 6 notas de 600 ms e a pausa.
        assert_eq!(lines[1][0].start_ms, LEAD_MS + 6 * 600 + REST_MS);
        assert_eq!(e.end_ms(), LEAD_MS + 12 * 600 + REST_MS - 100);
    }

    #[test]
    fn another_rest_is_the_same_scale_on_the_board() {
        for direction in [Direction::Up, Direction::Down, Direction::UpDown] {
            for gap_ms in [0, 200, 1_500] {
                let of = |rest_ms, repeats| {
                    let e = Exercise {
                        rest_ms,
                        repeats,
                        gap_ms,
                        ..ex(Scale::Major, direction)
                    };
                    Song::parse(e.txt("t", "a", "a.flac", &[], "piano").as_bytes()).unwrap()
                };
                let standard = of(REST_MS, 4);
                assert_eq!((standard.tag(REST_TAG), rest_of(&standard)), (None, None));
                for rest in [500, 1_475, 3_000, 5_000] {
                    let other = of(rest, 4);
                    assert_ne!(other.end(), standard.end());
                    assert_eq!(rest_of(&other), Some(rest));
                    assert_eq!(chart(&other), chart(&standard));
                    // Mais uma repetição já é outra escala, e com uma só não há pausa.
                    assert_ne!(song_hash(&of(rest, 5)), song_hash(&standard));
                    assert_eq!(rest_of(&of(rest, 1)), None);
                    assert_eq!(chart(&of(rest, 1)), chart(&of(REST_MS, 1)));
                }
            }
        }
    }

    #[test]
    fn only_the_generator_can_hide_a_rest() {
        let e = Exercise {
            rest_ms: 3_000,
            repeats: 2,
            ..ex(Scale::Major, Direction::Up)
        };
        let txt = e.txt("t", "a", "a.flac", &[], "piano");
        let rest = |t: &str| rest_of(&Song::parse(t.as_bytes()).unwrap());
        assert_eq!(rest(&txt), Some(3_000));
        // Sem a marca de escala, com outra pausa anotada ou com uma nota fora do lugar: vale o que está no arquivo.
        assert_eq!(rest(&txt.replace("#KOQ-EXERCISE:piano\n", "")), None);
        assert_eq!(rest(&txt.replace("#KOQ-REST:3000", "#KOQ-REST:2000")), None);
        assert_eq!(rest(&txt.replace(": 24 20 2", ": 25 19 2")), None);
    }

    #[test]
    fn a_session_with_another_rest_passes_the_ranking_check() {
        for rest_ms in [500, 5_000] {
            let e = Exercise {
                rest_ms,
                repeats: 20,
                ..ex(Scale::Major, Direction::Up)
            };
            let song = Song::parse(e.txt("t", "a", "", &[], "piano").as_bytes()).unwrap();
            let mut scorer = crate::score::Scorer::new(&song, true);
            let mut t = 0.0;
            while t < song.end() {
                let p = song.notes.iter().find(|n| n.start <= t && t < n.end);
                scorer.frame(
                    t,
                    p.map(|n| 440.0 * ((f64::from(n.pitch) - 9.0) / 12.0).exp2()),
                );
                t += 0.01;
            }
            let s = Summary::new(&song, &scorer, 0, song.end());
            assert_eq!(s.check(&song), Ok(()), "{rest_ms}");
            // O servidor só conhece a versão com a pausa padrão: o tempo tem de caber nela também.
            let known = crate::summary::song_from_chart(&chart(&song), 0.0, "", "").unwrap();
            assert_eq!(s.check(&known), Ok(()), "{rest_ms}");
            let fast = Summary::new(&song, &scorer, 0, song.end() / 2.0);
            assert!(fast.check(&song).is_err() && fast.check(&known).is_err());
        }
    }

    #[test]
    fn txt_reads_back_as_the_same_notes() {
        let names: Vec<String> = [
            "Dó", "Dó#", "Ré", "Ré#", "Mi", "Fá", "Fá#", "Sol", "Sol#", "Lá", "Lá#", "Si",
        ]
        .map(String::from)
        .to_vec();
        let e = Exercise {
            repeats: 2,
            ..ex(Scale::Major, Direction::UpDown)
        };
        let text = e.txt("Dó maior\n", "Escalas", "dó maior.flac", &names, "piano");
        let song = Song::parse(text.as_bytes()).unwrap();
        assert_eq!(song.tag(TAG), Some("piano"));
        assert_eq!(song.tag("TITLE"), Some("Dó maior"));
        assert_eq!(song.tag("MP3"), Some("dó maior.flac"));
        let plan: Vec<Timed> = e.plan().into_iter().flatten().collect();
        assert_eq!(song.notes.len(), plan.len());
        for (n, p) in song.notes.iter().zip(&plan) {
            assert_eq!(n.pitch, p.pitch);
            assert!((n.start - f64::from(p.start_ms) / 1000.0).abs() < 1e-9);
            assert!((n.end - n.start - f64::from(p.ms) / 1000.0).abs() < 1e-9);
        }
        assert_eq!(song.lines.len(), 4);
        assert_eq!(song.notes[1].text, "Ré ");
    }
}
