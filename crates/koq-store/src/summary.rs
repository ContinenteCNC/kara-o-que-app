//! Resumo da sessão em JSON: guardado em `sessions.summary` e, mais tarde, enviado ao ranking online.
//!
//! ```json
//! {"v":1,"song":"<hash>","points":8123,"precision":0.91,"coverage":1.0,"golden":[3,4],"tone":-2,
//!  "any_octave":true,"tolerance":0.5,"elapsed_s":215.4,"notes":[[1.0,0.12],[0.43,-0.61],[0.0,null]]}
//! ```
//!
//! `notes`: uma entrada por nota que pontua, na ordem da música: [parte acertada, voz menos nota em
//! semitons ou `null` sem voz]. Três casas decimais: ~4 KB numa música de 300 notas.

use koq_core::score::NoteResult;
use koq_core::summary::{NORMAL_SPEED, SUMMARY_VERSION, Summary};
use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize)]
struct Wire {
    v: u32,
    song: String,
    points: u32,
    precision: f64,
    coverage: f64,
    golden: [u32; 2],
    tone: i32,
    /// % do andamento original; só no resumo 2.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    speed: Option<u32>,
    any_octave: bool,
    tolerance: f64,
    elapsed_s: f64,
    notes: Vec<(f64, Option<f64>)>,
}

fn round(v: f64, places: i32) -> f64 {
    let scale = 10f64.powi(places);
    (v * scale).round() / scale
}

/// No andamento original sai como resumo 1, igual ao de antes; fora dele, 2 com `speed`: um servidor que
/// ainda não conhece o andamento recusa em vez de pôr a nota no placar como se fosse no original.
pub fn to_json(s: &Summary) -> String {
    let speed = (s.speed != NORMAL_SPEED).then_some(s.speed);
    let wire = Wire {
        v: if speed.is_some() { SUMMARY_VERSION } else { 1 },
        speed,
        song: s.song_hash.clone(),
        points: s.points,
        precision: round(s.precision, 4),
        coverage: round(s.coverage, 4),
        golden: [s.golden_hit, s.golden_total],
        tone: s.tone,
        any_octave: s.any_octave,
        tolerance: s.tolerance,
        elapsed_s: round(s.elapsed_s, 1),
        notes: (s.notes.iter())
            .map(|n| (round(n.hit, 3), n.offset.map(|o| round(o, 3))))
            .collect(),
    };
    serde_json::to_string(&wire).unwrap_or_default()
}

/// `None` = não é um resumo, ou é de uma versão que este programa não conhece.
pub fn from_json(text: &str) -> Option<Summary> {
    let w: Wire = serde_json::from_str(text).ok()?;
    let speed = match (w.v, w.speed) {
        (1, None) => NORMAL_SPEED,
        (SUMMARY_VERSION, Some(s)) => s,
        _ => return None,
    };
    Some(Summary {
        speed,
        song_hash: w.song,
        points: w.points,
        precision: w.precision,
        coverage: w.coverage,
        golden_hit: w.golden[0],
        golden_total: w.golden[1],
        tone: w.tone,
        any_octave: w.any_octave,
        tolerance: w.tolerance,
        elapsed_s: w.elapsed_s,
        notes: (w.notes.into_iter())
            .map(|(hit, offset)| NoteResult { hit, offset })
            .collect(),
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use koq_core::score::Scorer;
    use koq_core::ultrastar::Song;

    #[test]
    fn goes_and_comes_back_and_still_checks() {
        let song = Song::parse(b"#BPM:15\n: 0 1 0 a\n* 1 1 4 b\n: 2 1 7 c\n").unwrap();
        let mut scorer = Scorer::new(&song, true);
        for i in 0..=250 {
            let t = f64::from(i) / 100.0;
            let p: f64 = [0.0, 4.2, 7.0][t as usize];
            scorer.frame(t, Some(440.0 * ((p - 9.0) / 12.0).exp2()));
        }
        let s = Summary::new(&song, &scorer, -2, 2.6);
        let text = to_json(&s);
        assert!(text.starts_with(r#"{"v":1,"song":""#), "{text}");
        assert!(
            text.contains(r#""notes":[[0.99,0.0],[1.0,0.2],[0.51,0.0]]"#),
            "{text}"
        );
        let back = from_json(&text).unwrap();
        assert_eq!(
            (back.points, back.tone, back.notes.len()),
            (s.points, -2, 3)
        );
        assert_eq!(back.check(&song), Ok(()));
        assert!(from_json(&text.replace(r#""v":1"#, r#""v":9"#)).is_none());
        assert!(!text.contains("speed"));
        // Fora do andamento original: resumo 2, com o andamento.
        let slow = Summary {
            speed: 80,
            elapsed_s: 3.2,
            ..s
        };
        let text = to_json(&slow);
        assert!(
            text.starts_with(r#"{"v":2,"#) && text.contains(r#""speed":80"#),
            "{text}"
        );
        let back = from_json(&text).unwrap();
        assert_eq!(back.speed, 80);
        assert_eq!(back.check(&song), Ok(()));
        // Um resumo 1 com andamento, ou um 2 sem, não é um resumo.
        assert!(from_json(&text.replace(r#""v":2"#, r#""v":1"#)).is_none());
        assert!(from_json(&text.replace(r#""speed":80,"#, "")).is_none());
    }
}
