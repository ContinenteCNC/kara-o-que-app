//! Curva da voz original, tirada do vocal separado. Calculada uma vez por música aberta.

use crate::api::stage::OriginalVoice;
use crate::data::data;
use koq_core::pitch::{Curve, GATE, THRESHOLD};
use koq_core::score::Scorer;
use koq_core::ultrastar::Song;
use koq_media::decode;
use std::path::Path;
use std::sync::OnceLock;

/// Taxa da análise: a mesma do 1.x.
const RATE: u32 = 48_000;

/// Curva no tom do arquivo, com o limiar do YIN usado.
#[derive(Default)]
pub struct Original(OnceLock<Option<(Curve, f64)>>);

fn db(level: f64) -> f64 {
    20.0 * level.max(1e-6).log10()
}

fn extract(vocal: &Path) -> Option<(Curve, f64)> {
    let (gate, threshold) = data().map_or((None, None), |d| {
        (
            d.config.get("vocal", "gate_rel"),
            d.config.get("vocal", "yin"),
        )
    });
    let threshold = threshold.unwrap_or(THRESHOLD);
    let stereo = decode::load_stereo(vocal, RATE).ok()?;
    let mono = stereo.as_chunks::<2>().0.iter();
    let mono: Vec<f32> = mono.map(|f| (f[0] + f[1]) / 2.0).collect();
    let curve = Curve::extract(&mono, RATE, gate.unwrap_or(GATE), threshold, |_| {});
    Some((curve, threshold))
}

impl Original {
    /// `song` já está `tone` semitons acima do arquivo e com os segundos de `speed`% do andamento: a
    /// curva (do arquivo) é esticada do mesmo jeito. Demora cerca de 1 s na primeira vez.
    /// `gain_db`: ganho com que a voz toca (volume igual entre músicas); volumes e limiar vêm com ele,
    /// na mesma escala do microfone.
    pub fn voice(
        &self,
        vocal: &Path,
        song: &Song,
        tone: i32,
        speed: u32,
        any_octave: bool,
        gain_db: f64,
    ) -> Option<OriginalVoice> {
        let (c, threshold) = self.0.get_or_init(|| extract(vocal)).as_ref()?;
        let scorer = Scorer::new(song, any_octave);
        let hop_s = c.hop_s * 100.0 / f64::from(speed.max(1));
        let pitch = c.pitch.iter().enumerate().map(|(i, p)| {
            let p = f64::from(*p) + f64::from(tone);
            if any_octave && !p.is_nan() {
                scorer.fold(i as f64 * hop_s, p) as f32
            } else {
                p as f32
            }
        });
        Some(OriginalVoice {
            hop_s,
            pitch: pitch.collect(),
            level_db: c
                .rms
                .iter()
                .map(|v| (db(f64::from(*v)) + gain_db) as f32)
                .collect(),
            cmin: c.cmin.clone(),
            gate_db: db(c.gate) + gain_db,
            threshold: *threshold,
            coverage: c.coverage(),
        })
    }
}
