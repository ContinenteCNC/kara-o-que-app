//! Escalas de treino: o programa escreve o `.txt` e o áudio, e a escala aparece na Biblioteca.

use super::{AppError, Problem};
use crate::data::data;
use koq_core::scale::{self, Direction, Exercise, Scale};
use koq_media::exercise::{self as writer, Created, ExerciseError, Names};
use koq_media::instrument::{Instrument, SampledPiano, SynthPiano};
use koq_store::songs;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ScaleKind {
    Major,
    NaturalMinor,
    HarmonicMinor,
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

const KINDS: [ScaleKind; 12] = [
    ScaleKind::Major,
    ScaleKind::NaturalMinor,
    ScaleKind::HarmonicMinor,
    ScaleKind::MelodicMinor,
    ScaleKind::MajorPentatonic,
    ScaleKind::MinorPentatonic,
    ScaleKind::Chromatic,
    ScaleKind::Dorian,
    ScaleKind::Phrygian,
    ScaleKind::Lydian,
    ScaleKind::Mixolydian,
    ScaleKind::Locrian,
];

/// O som da escala.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ScaleSound {
    /// Piano gravado (Salamander Grand Piano).
    Piano,
    /// Timbre sintetizado parecido com piano.
    Synth,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ScaleDirection {
    Up,
    Down,
    UpDown,
}

const DIRECTIONS: [ScaleDirection; 3] = [
    ScaleDirection::Up,
    ScaleDirection::Down,
    ScaleDirection::UpDown,
];

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ScaleRequest {
    pub kind: ScaleKind,
    /// 0 = dó ... 11 = si.
    pub tonic: i32,
    /// Oitava da tônica (a do dó central é 4).
    pub octave: i32,
    /// 1 ou 2.
    pub octaves: u32,
    pub direction: ScaleDirection,
    pub note_ms: u32,
    pub gap_ms: u32,
    /// Pausa entre uma repetição e a próxima (ms).
    pub rest_ms: u32,
    pub repeats: u32,
    pub sound: ScaleSound,
}

/// Limites dos ajustes, para a tela.
pub struct ScaleLimits {
    pub note_ms: (u32, u32),
    pub gap_ms: (u32, u32),
    pub rest_ms: (u32, u32),
    pub repeats: (u32, u32),
    pub octave: (i32, i32),
    /// Passo dos tempos (ms).
    pub step_ms: u32,
}

pub struct ScalePreview {
    /// As alturas de uma repetição (UltraStar: 0 = C4).
    pub pitches: Vec<i32>,
    /// Duração do áudio inteiro (s).
    pub seconds: f64,
}

impl ScaleRequest {
    fn exercise(self) -> Exercise {
        let at = KINDS.iter().position(|k| *k == self.kind).unwrap_or(0);
        Exercise {
            scale: Scale::ALL[at],
            tonic: self.tonic,
            octave: self.octave,
            octaves: self.octaves,
            direction: match self.direction {
                ScaleDirection::Up => Direction::Up,
                ScaleDirection::Down => Direction::Down,
                ScaleDirection::UpDown => Direction::UpDown,
            },
            note_ms: self.note_ms,
            gap_ms: self.gap_ms,
            rest_ms: self.rest_ms,
            repeats: self.repeats,
        }
        .clamped()
    }

    fn numbers(self) -> [i64; 10] {
        let kind = KINDS.iter().position(|k| *k == self.kind).unwrap_or(0);
        let dir = DIRECTIONS.iter().position(|d| *d == self.direction);
        [
            kind as i64,
            i64::from(self.tonic),
            i64::from(self.octave),
            i64::from(self.octaves),
            dir.unwrap_or(2) as i64,
            i64::from(self.note_ms),
            i64::from(self.gap_ms),
            i64::from(self.repeats),
            i64::from(self.sound == ScaleSound::Synth),
            i64::from(self.rest_ms),
        ]
    }
}

#[flutter_rust_bridge::frb(sync)]
pub fn scale_limits() -> ScaleLimits {
    ScaleLimits {
        note_ms: scale::NOTE_MS,
        gap_ms: scale::GAP_MS,
        rest_ms: scale::REST_LIMITS_MS,
        repeats: scale::REPEATS,
        octave: scale::OCTAVE,
        step_ms: scale::BEAT_MS,
    }
}

/// Os últimos ajustes usados, ou Dó maior na oitava 3, subindo e descendo.
pub fn last_scale() -> ScaleRequest {
    let saved: Option<Vec<i64>> = data().ok().and_then(|d| d.config.get("exercise", "last"));
    let default = ScaleRequest {
        kind: ScaleKind::Major,
        tonic: 0,
        octave: 3,
        octaves: 1,
        direction: ScaleDirection::UpDown,
        note_ms: 800,
        gap_ms: 200,
        rest_ms: scale::REST_MS,
        repeats: 3,
        sound: ScaleSound::Piano,
    };
    let Some(n) = saved.filter(|n| n.len() >= 8) else {
        return default;
    };
    let int = |v: i64| i32::try_from(v).unwrap_or(0);
    let uint = |v: i64| u32::try_from(v).unwrap_or(0);
    ScaleRequest {
        kind: KINDS.get(n[0] as usize).copied().unwrap_or(default.kind),
        tonic: int(n[1]),
        octave: int(n[2]),
        octaves: uint(n[3]),
        direction: DIRECTIONS
            .get(n[4] as usize)
            .copied()
            .unwrap_or(default.direction),
        note_ms: uint(n[5]),
        gap_ms: uint(n[6]),
        // Ajustes salvos antes da 0.29 não têm a pausa.
        rest_ms: n.get(9).map_or(default.rest_ms, |v| uint(*v)),
        repeats: uint(n[7]),
        sound: if n.get(8) == Some(&1) {
            ScaleSound::Synth
        } else {
            ScaleSound::Piano
        },
    }
    .clamped()
}

impl ScaleRequest {
    /// Os mesmos valores que o gerador vai usar.
    fn clamped(self) -> Self {
        let e = self.exercise();
        Self {
            tonic: e.tonic,
            octave: e.octave,
            octaves: e.octaves,
            note_ms: e.note_ms,
            gap_ms: e.gap_ms,
            rest_ms: e.rest_ms,
            repeats: e.repeats,
            ..self
        }
    }
}

/// A escala com exatamente estas notas ([`koq_core::summary::chart`]), para quem ouve a sessão de outra pessoa sem ter a
/// escala, com a pausa em que ela foi cantada ([`super::share::shared_rest`]). O som não vai com a sessão: fica o piano. `None` = não é uma escala do programa.
#[flutter_rust_bridge::frb(sync)]
pub fn scale_of_chart(chart: String, rest_ms: Option<u32>) -> Option<ScaleRequest> {
    scale_with_sound(&chart, rest_ms, None)
}

/// `sound` = o valor da marca no `.txt`.
pub(crate) fn scale_with_sound(
    chart: &str,
    rest_ms: Option<u32>,
    sound: Option<&str>,
) -> Option<ScaleRequest> {
    let e = scale::from_chart(chart)?;
    let kind = Scale::ALL.iter().position(|s| *s == e.scale)?;
    Some(ScaleRequest {
        kind: KINDS[kind],
        tonic: e.tonic,
        octave: e.octave,
        octaves: e.octaves,
        direction: match e.direction {
            Direction::Up => ScaleDirection::Up,
            Direction::Down => ScaleDirection::Down,
            Direction::UpDown => ScaleDirection::UpDown,
        },
        note_ms: e.note_ms,
        gap_ms: e.gap_ms,
        rest_ms: rest_ms.unwrap_or(e.rest_ms),
        repeats: e.repeats,
        sound: if sound == Some(SynthPiano.name()) {
            ScaleSound::Synth
        } else {
            ScaleSound::Piano
        },
    })
}

#[flutter_rust_bridge::frb(sync)]
pub fn scale_preview(request: ScaleRequest) -> ScalePreview {
    let e = request.exercise();
    let one = Exercise { repeats: 1, ..e };
    let pitches = one.plan().into_iter().flatten().map(|n| n.pitch).collect();
    ScalePreview {
        pitches,
        seconds: f64::from(e.end_ms()) / 1000.0,
    }
}

pub struct ScaleCreated {
    pub txt: String,
    /// Já havia uma escala igual na pasta: é ela que volta, e nada foi gravado.
    pub existed: bool,
}

/// Grava a escala em `<primeira pasta de músicas>/<folder>/<title>/` e devolve o `.txt`. Os textos vêm da
/// interface, no idioma da pessoa; `note_names` são as 12 notas a partir do dó. `remember` = abrir a tela de escalas com
/// estes ajustes da próxima vez.
pub fn create_scale(
    request: ScaleRequest,
    folder: String,
    title: String,
    artist: String,
    note_names: Vec<String>,
    remember: bool,
) -> Result<ScaleCreated, AppError> {
    let root = {
        let mut d = data()?;
        if remember {
            d.config.set("exercise", "last", request.numbers())?;
        }
        songs::folders(&d.config).swap_remove(0)
    };
    let names = Names {
        title: &title,
        artist: &artist,
        notes: &note_names,
    };
    let sound: &dyn Instrument = match request.sound {
        ScaleSound::Piano => &SampledPiano,
        ScaleSound::Synth => &SynthPiano,
    };
    let created = writer::create(
        &root.join(folder.trim()),
        &request.exercise(),
        &names,
        sound,
    )
    .map_err(|e| match e {
        ExerciseError::Io(e) if e.kind() == std::io::ErrorKind::StorageFull => {
            Problem::DiskFull.with(root.display())
        }
        e => Problem::Storage.with(format!("{e:?}")),
    })?;
    Ok(ScaleCreated {
        txt: created.path().to_string_lossy().into_owned(),
        existed: matches!(created, Created::Existing(_)),
    })
}
