//! Hash da música e resumo de uma sessão: o que o placar guarda e o ranking online vai conferir.
//!
//! O hash sai só das notas que pontuam e do BPM. Título, capa, nomes de arquivo, letra, `#GAP` e
//! quebras de frase ficam de fora: a mesma música baixada de outro lugar, com a letra corrigida ou com
//! outro áudio (outro `#GAP`), cai no mesmo placar. Mudou uma nota, é outra música.

use crate::scale::{BEAT_MS, rest_shift};
use crate::score::{NoteResult, Scorer, TOLERANCE};
use crate::sha256;
use crate::ultrastar::{Kind, Song, number};

/// Muda se o texto de [`chart`] mudar: os hashes antigos deixam de bater.
pub const HASH_VERSION: u32 = 1;
/// Muda se os campos de [`Summary`] mudarem de sentido.
pub const SUMMARY_VERSION: u32 = 1;

/// Texto de onde sai o hash, uma linha por nota que pontua:
///
/// ```text
/// koq-song 1
/// bpm 300.5
/// N 0 4 0
/// G 4 4 2
/// ```
///
/// N = normal, G = dourada; depois começo (beats contados da primeira nota), duração (beats) e altura.
/// Numa escala com outra pausa entre repetições, os começos são os da pausa padrão ([`rest_shift`]): é o mesmo placar.
/// O BPM vai como o Rust escreve um `f64` (o menor texto que volta ao mesmo número: `300`, `300.5`).
pub fn chart(song: &Song) -> String {
    let bpm = song
        .header
        .get("BPM")
        .and_then(|v| number(v))
        .unwrap_or(0.0);
    let scored = song.notes.iter().filter(|n| n.kind.pitched());
    let first = scored.clone().map(|n| n.beat).min().unwrap_or(0);
    let shift = rest_shift(song).map_or_else(Vec::new, |s| s.1);
    let shift = shift.into_iter().chain(std::iter::repeat(0));
    let mut out = format!("koq-song {HASH_VERSION}\nbpm {bpm}\n");
    for (n, shift) in scored.zip(shift) {
        let kind = if n.kind == Kind::Golden { 'G' } else { 'N' };
        out += &format!(
            "{kind} {} {} {}\n",
            n.beat - first + shift,
            n.beats,
            n.pitch
        );
    }
    out
}

/// Uma música sem letra feita do texto de [`chart`], com a primeira nota em `start_s`: para mostrar a sessão de outra
/// pessoa a quem não tem a música. Uma pausa de [`PAUSE_S`] ou mais vira quebra de frase. `None` = texto inválido.
pub fn song_from_chart(chart: &str, start_s: f64, artist: &str, title: &str) -> Option<Song> {
    let mut lines = chart.lines();
    if lines.next()? != format!("koq-song {HASH_VERSION}") {
        return None;
    }
    let bpm: f64 = lines.next()?.strip_prefix("bpm ")?.parse().ok()?;
    if !(bpm > 0.0 && bpm.is_finite() && start_s.is_finite()) {
        return None;
    }
    let one_line = |t: &str| t.replace(['\r', '\n'], " ");
    let mut text = format!(
        "#ARTIST:{}\n#TITLE:{}\n#BPM:{bpm}\n#GAP:{}\n",
        one_line(artist),
        one_line(title),
        start_s * 1000.0
    );
    let pause = (PAUSE_S * bpm / 15.0).ceil() as i64;
    let mut end: Option<i64> = None;
    for line in lines {
        let (kind, rest) = line.split_once(' ')?;
        let numbers: Vec<i64> = rest
            .split(' ')
            .map(|n| n.parse().ok())
            .collect::<Option<_>>()?;
        let [beat, beats, pitch] = numbers[..] else {
            return None;
        };
        if let Some(e) = end
            && beat - e >= pause
        {
            text += &format!("- {e}\n");
        }
        let mark = if kind == "G" { '*' } else { ':' };
        text += &format!("{mark} {beat} {beats} {pitch} ~\n");
        end = Some(beat.checked_add(beats)?);
    }
    Song::parse(text.as_bytes()).ok()
}

/// Silêncio que separa duas frases em [`song_from_chart`] (s).
const PAUSE_S: f64 = 0.8;

/// SHA-256 de [`chart`], em hexadecimal (64 letras).
pub fn song_hash(song: &Song) -> String {
    sha256::hex(chart(song).as_bytes())
}

/// Uma vez que alguém cantou, em números. Só o que o placar e o ranking precisam; nada de áudio.
#[derive(Clone, Debug, PartialEq)]
pub struct Summary {
    pub song_hash: String,
    /// 0 a 10000.
    pub points: u32,
    pub precision: f64,
    pub coverage: f64,
    pub golden_hit: u32,
    pub golden_total: u32,
    /// Tom em que cantou, semitons.
    pub tone: i32,
    /// Aceita a nota em qualquer oitava.
    pub any_octave: bool,
    /// Semitons; o programa usa [`TOLERANCE`].
    pub tolerance: f64,
    /// Do começo ao fim da sessão, em segundos, medido por quem chama (o núcleo não tem relógio). Numa escala com outra
    /// pausa, como seria com a padrão, a mesma do [`chart`] contra o qual o tempo é conferido.
    pub elapsed_s: f64,
    /// Cada nota que pontua, na ordem da música.
    pub notes: Vec<NoteResult>,
}

/// Por que um resumo não serve para o placar.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Mismatch {
    /// O hash não é desta música.
    Song,
    /// Número de notas errado, ou valor fora de 0 a 1.
    Notes,
    /// A nota não bate com o acerto de cada nota.
    Points,
    /// Cantou as notas em menos tempo do que elas duram.
    TooFast,
    /// Regra de acerto diferente da do programa.
    Rules,
}

/// Diferença aceita entre a nota e a recontada (pontos), pelo arredondamento do acerto de cada nota.
pub const POINTS_SLACK: u32 = 10;

impl Summary {
    /// `song` é a música como está no arquivo, sem mudar o tom; `scorer` é o da sessão.
    pub fn new(song: &Song, scorer: &Scorer, tone: i32, elapsed_s: f64) -> Self {
        let (score, golden) = (scorer.score(), scorer.golden());
        Self {
            song_hash: song_hash(song),
            points: score.points,
            precision: score.precision,
            coverage: score.coverage,
            golden_hit: golden.hit,
            golden_total: golden.total,
            tone,
            any_octave: scorer.any_octave,
            tolerance: scorer.tolerance,
            elapsed_s: (elapsed_s + rest_seconds(song).last().unwrap_or(&0.0)).max(0.0),
            notes: scorer.notes().collect(),
        }
    }

    /// Nota recontada a partir do acerto de cada nota: a mesma conta do [`Scorer`].
    pub fn recount(&self, song: &Song) -> Option<u32> {
        let scored: Vec<_> = song.notes.iter().filter(|n| n.kind.pitched()).collect();
        if scored.len() != self.notes.len() {
            return None;
        }
        let weight = |n: &&crate::ultrastar::Note| (n.end - n.start) * n.kind.weight();
        let total: f64 = scored.iter().map(weight).sum();
        let got: f64 = scored
            .iter()
            .zip(&self.notes)
            .map(|(n, r)| weight(n) * r.hit)
            .sum();
        let ratio = if total > 0.0 {
            (got / total).min(1.0)
        } else {
            0.0
        };
        Some((crate::score::MAX_POINTS * ratio).round_ties_even() as u32)
    }

    /// Confere o resumo contra a música. O servidor do ranking vai fazer as mesmas contas.
    pub fn check(&self, song: &Song) -> Result<(), Mismatch> {
        if self.song_hash != song_hash(song) {
            return Err(Mismatch::Song);
        }
        if self.tolerance != TOLERANCE {
            return Err(Mismatch::Rules);
        }
        let fraction = |v: f64| (0.0..=1.0).contains(&v);
        let ok = self.notes.iter().all(|r| fraction(r.hit))
            && fraction(self.precision)
            && fraction(self.coverage);
        let recount = self.recount(song).filter(|_| ok).ok_or(Mismatch::Notes)?;
        if recount.abs_diff(self.points) > POINTS_SLACK {
            return Err(Mismatch::Points);
        }
        // Do começo da primeira nota cantada ao fim da última: não dá para levar menos tempo.
        let scored = song.notes.iter().filter(|n| n.kind.pitched());
        let late = rest_seconds(song).into_iter().chain(std::iter::repeat(0.0));
        let sung: Vec<_> = scored
            .zip(&self.notes)
            .zip(late)
            .filter(|((_, r), _)| r.offset.is_some() || r.hit > 0.0)
            .map(|((n, _), late)| (n.start + late, n.end + late))
            .collect();
        if let (Some(a), Some(b)) = (sung.first(), sung.last())
            && self.elapsed_s + 1.0 < b.1 - a.0
        {
            return Err(Mismatch::TooFast);
        }
        Ok(())
    }
}

/// Quanto cada nota de uma escala anda (s) para ficar onde estaria com a pausa padrão; vazio = nada muda.
fn rest_seconds(song: &Song) -> Vec<f64> {
    let beats = rest_shift(song).map_or_else(Vec::new, |s| s.1);
    let seconds = |b: i64| b as f64 * f64::from(BEAT_MS) / 1000.0;
    beats.into_iter().map(seconds).collect()
}

/// Distância típica entre a voz e a nota, em centésimos de semitom: a mediana entre as notas em que se ouviu voz. Vale
/// também para as notas erradas, então melhora antes da pontuação. `None` = nenhuma voz.
pub fn distance_cents(notes: &[NoteResult]) -> Option<f64> {
    let mut all: Vec<f64> = notes
        .iter()
        .filter_map(|n| n.offset)
        .map(f64::abs)
        .collect();
    all.sort_by(f64::total_cmp);
    let half = all.len() / 2;
    let high = all.get(half)?;
    let low = if all.len().is_multiple_of(2) {
        all[half - 1]
    } else {
        *high
    };
    Some((low + high) * 50.0)
}

/// Parte das notas em que se ouviu voz, 0 a 1. `None` = música sem notas.
pub fn sung_part(notes: &[NoteResult]) -> Option<f64> {
    let sung = notes.iter().filter(|n| n.offset.is_some()).count();
    (!notes.is_empty()).then_some(sung as f64 / notes.len() as f64)
}

#[cfg(test)]
mod tests {
    use super::*;

    const SONG: &str =
        "#TITLE:Teste\n#BPM:15\n#GAP:0\n: 0 1 0 a\n* 1 1 4 b\n- 2\n: 2 1 7 c\nR 3 1 0 d\n";

    fn song(text: &str) -> Song {
        Song::parse(text.as_bytes()).unwrap()
    }

    fn hz(semitones: f64) -> f64 {
        440.0 * ((semitones - 9.0) / 12.0).exp2()
    }

    #[test]
    fn the_chart_has_only_what_scores() {
        assert_eq!(
            chart(&song(SONG)),
            "koq-song 1\nbpm 15\nN 0 1 0\nG 1 1 4\nN 2 1 7\n"
        );
        let same = [
            // Outro título, outra letra, outro GAP, notas deslocadas, sem quebra de frase, rap a mais.
            "#TITLE:Outro\r\n#BPM:15,0\r\n#GAP:900\r\n: 10 1 0 x\r\n* 11 1 4 y\r\n: 12 1 7 z\r\nF 30 2 1 w\r\n",
            "#BPM:15\n#ARTIST:A\n: 0 1 0 a\n* 1 1 4 b\n- 2\n: 2 1 7 c\nE\n: 50 1 3 depois do fim\n",
        ];
        for other in same {
            assert_eq!(song_hash(&song(other)), song_hash(&song(SONG)), "{other}");
        }
        let different = [
            "#BPM:16\n: 0 1 0 a\n* 1 1 4 b\n: 2 1 7 c\n",
            "#BPM:15\n: 0 1 0 a\n: 1 1 4 b\n: 2 1 7 c\n",
            "#BPM:15\n: 0 1 0 a\n* 1 1 5 b\n: 2 1 7 c\n",
            "#BPM:15\n: 0 1 0 a\n* 1 2 4 b\n: 3 1 7 c\n",
        ];
        for other in different {
            assert_ne!(song_hash(&song(other)), song_hash(&song(SONG)), "{other}");
        }
        assert_eq!(
            song_hash(&song(SONG)),
            sha256::hex(b"koq-song 1\nbpm 15\nN 0 1 0\nG 1 1 4\nN 2 1 7\n")
        );
    }

    #[test]
    fn a_song_comes_back_from_its_chart() {
        let a = song("#BPM:300,5\n#GAP:1500\n: 8 4 0 a\n* 12 4 -4 b\n: 60 1 7 c\n");
        let start = a.notes[0].start;
        let b = song_from_chart(&chart(&a), start, "Eu", "Uma\nduas").unwrap();
        assert_eq!(song_hash(&a), song_hash(&b));
        assert_eq!(b.lines.len(), 2);
        assert_eq!(b.tag("TITLE"), Some("Uma duas"));
        for (x, y) in a.notes.iter().zip(&b.notes) {
            assert!((x.start - y.start).abs() < 1e-9 && (x.end - y.end).abs() < 1e-9);
        }
        for bad in [
            "",
            "koq-song 2\nbpm 1\n",
            "koq-song 1\nbpm 0\n",
            "koq-song 1\nbpm 9\nN 0 x 1\n",
        ] {
            assert!(song_from_chart(bad, 0.0, "", "").is_none(), "{bad}");
        }
    }

    /// Canta as notas certas, meio semitom acima na última, de `from` a `to` segundos.
    fn sing(scorer: &mut Scorer, from: f64, to: f64) {
        for i in (from * 100.0) as u32..=(to * 100.0) as u32 {
            let t = f64::from(i) / 100.0;
            let p = [0.0, 4.0, 7.3, 0.0, 0.0][t as usize];
            scorer.frame(t, Some(hz(p)));
        }
    }

    #[test]
    fn a_summary_tells_each_note() {
        let song = song(SONG);
        let mut scorer = Scorer::new(&song, true);
        sing(&mut scorer, 0.0, 3.0);
        let s = Summary::new(&song, &scorer, 0, 3.2);
        assert_eq!(s.notes.len(), 3);
        assert!(s.notes.iter().all(|n| n.hit > 0.95), "{s:?}");
        let offset = s.notes[2].offset.unwrap();
        assert!((offset - 0.3).abs() < 1e-6, "{offset}");
        assert_eq!((s.golden_hit, s.golden_total), (1, 1));
        assert_eq!(s.recount(&song), Some(s.points));
        assert_eq!(s.check(&song), Ok(()));
    }

    #[test]
    fn distance_and_part_sung() {
        let of = |offsets: &[Option<f64>]| -> Vec<NoteResult> {
            let one = |offset: &Option<f64>| NoteResult {
                hit: 0.0,
                offset: *offset,
            };
            offsets.iter().map(one).collect()
        };
        assert_eq!((distance_cents(&[]), sung_part(&[])), (None, None));
        let silent = of(&[None, None]);
        assert_eq!(
            (distance_cents(&silent), sung_part(&silent)),
            (None, Some(0.0))
        );
        // Acima e abaixo da nota contam igual, e uma nota perdida não arrasta o resto.
        let odd = of(&[Some(-0.2), Some(0.5), Some(5.9), None]);
        assert_eq!(
            (distance_cents(&odd), sung_part(&odd)),
            (Some(50.0), Some(0.75))
        );
        assert_eq!(distance_cents(&of(&[Some(-0.25), Some(0.75)])), Some(50.0));
    }

    #[test]
    fn a_forged_summary_does_not_pass() {
        let song = song(SONG);
        let mut scorer = Scorer::new(&song, true);
        sing(&mut scorer, 0.0, 1.0);
        let good = Summary::new(&song, &scorer, 2, 1.2);
        assert!(good.points < 5000 && good.notes[2].offset.is_none());
        assert_eq!(good.check(&song), Ok(()));
        let bad = |f: &dyn Fn(&mut Summary)| {
            let mut s = good.clone();
            f(&mut s);
            s.check(&song).unwrap_err()
        };
        assert_eq!(bad(&|s| s.points = 10_000), Mismatch::Points);
        assert_eq!(bad(&|s| s.notes[1].hit = 1.5), Mismatch::Notes);
        assert_eq!(bad(&|s| s.notes.pop().map(drop).unwrap()), Mismatch::Notes);
        assert_eq!(bad(&|s| s.song_hash = "0".repeat(64)), Mismatch::Song);
        assert_eq!(bad(&|s| s.tolerance = 1.0), Mismatch::Rules);
        // Tudo acertado, mas em meio segundo para 3 s de notas.
        let fast = |s: &mut Summary| {
            for n in &mut s.notes {
                n.hit = 1.0;
            }
            s.points = 10_000;
            s.elapsed_s = 0.5;
        };
        assert_eq!(bad(&fast), Mismatch::TooFast);
    }
}
