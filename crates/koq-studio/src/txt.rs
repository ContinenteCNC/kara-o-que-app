//! O `.txt` do UltraStar, a partir de notas em segundos.

use koq_core::ultrastar::Kind;
use std::fmt::Write;

#[derive(Clone, Debug, PartialEq)]
pub struct Note {
    pub kind: Kind,
    pub start: f64,
    pub end: f64,
    /// Semitons, 0 = C4.
    pub pitch: i32,
    /// Como no arquivo: espaço no fim acaba a palavra; "~" continua a sílaba.
    pub text: String,
}

fn symbol(kind: Kind) -> char {
    match kind {
        Kind::Normal => ':',
        Kind::Golden => '*',
        Kind::Freestyle => 'F',
        Kind::Rap => 'R',
        Kind::GoldenRap => 'G',
    }
}

/// O arquivo inteiro. `#GAP` é o começo da primeira nota, em ms, e cada batida vale 15/BPM s. `None` sem notas.
pub fn write(lines: &[Vec<Note>], tags: &[(&str, &str)], bpm: f64) -> Option<String> {
    let first = lines.iter().flatten().next()?;
    let beat = 15.0 / bpm;
    let gap = (first.start * 1000.0).round_ties_even();
    let mut out = String::new();
    for (key, value) in tags {
        // Uma quebra no valor viraria outra linha do arquivo.
        let value = value.split_whitespace().collect::<Vec<_>>().join(" ");
        let _ = writeln!(out, "#{key}:{value}");
    }
    let _ = writeln!(out, "#BPM:{bpm}\n#GAP:{gap}");
    let mut last = 0i64;
    for (i, line) in lines.iter().filter(|l| !l.is_empty()).enumerate() {
        if i > 0 {
            let _ = writeln!(out, "- {last}");
        }
        for n in line {
            let at = |t: f64| ((t - gap / 1000.0) / beat).round_ties_even() as i64;
            let start = at(n.start).max(last);
            last = at(n.end).max(start + 1);
            let kind = symbol(n.kind);
            let _ = writeln!(
                out,
                "{kind} {start} {} {} {}",
                last - start,
                n.pitch,
                n.text
            );
        }
    }
    out.push_str("E\n");
    Some(out)
}

#[cfg(test)]
mod tests {
    use super::*;
    use koq_core::ultrastar::Song;

    #[test]
    fn the_program_reads_what_we_write() {
        let note = |start, end, pitch, text: &str| Note {
            kind: Kind::Normal,
            start,
            end,
            pitch,
            text: text.into(),
        };
        let lines = [
            vec![note(1.0, 1.375, 5, "la"), note(1.375, 1.38, -3, "~ ")],
            vec![note(2.0, 3.0, 7, "lá ")],
        ];
        let txt = write(&lines, &[("TITLE", "Uma\ncoisa"), ("MP3", "a.mp3")], 400.0).unwrap();
        let song = Song::parse(txt.as_bytes()).unwrap();
        assert_eq!(
            (song.tag("TITLE"), song.tag("GAP")),
            (Some("Uma coisa"), Some("1000"))
        );
        assert_eq!(song.lines, [0..2, 2..3]);
        assert!((song.notes[1].start - 1.375).abs() < 1e-9);
        // A nota curta demais ocupa uma batida.
        assert_eq!((song.notes[1].beats, song.notes[2].pitch), (1, 7));
        assert!((song.end() - 3.0).abs() < 0.02);
        assert_eq!(write(&[], &[], 400.0), None);
    }
}
