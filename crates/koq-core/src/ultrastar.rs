//! Formato UltraStar (`.txt`): cabeçalho `#CHAVE:valor`, notas e quebras de linha.
//!
//! Um beat do arquivo dura 15/BPM segundos; altura em semitons, 0 = dó central (C4).

use std::collections::BTreeMap;
use std::ops::Range;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kind {
    /// `:`
    Normal,
    /// `*`, vale o dobro.
    Golden,
    /// `F`, não pontua.
    Freestyle,
    /// `R`, não pontua.
    Rap,
    /// `G`, não pontua.
    GoldenRap,
}

impl Kind {
    /// Tem altura para comparar com a voz?
    pub fn pitched(self) -> bool {
        matches!(self, Self::Normal | Self::Golden)
    }

    /// Peso na nota final; 0 = não conta.
    pub fn weight(self) -> f64 {
        match self {
            Self::Normal => 1.0,
            Self::Golden => 2.0,
            _ => 0.0,
        }
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct Note {
    pub kind: Kind,
    pub beat: i64,
    pub beats: i64,
    /// Semitons, 0 = C4.
    pub pitch: i32,
    /// Sílaba, com os espaços do arquivo: um espaço no começo separa palavras.
    pub text: String,
    /// Começo e fim, em segundos da música.
    pub start: f64,
    pub end: f64,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Warning {
    /// Só o primeiro cantor (P1) foi lido.
    Duet,
    /// Mudança de BPM no meio (linha `B`): ignorada.
    BpmChange,
    /// `#RELATIVE:YES`: os tempos saem errados.
    Relative,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum SongError {
    /// Sem `#BPM`, ou com um valor que não serve.
    Bpm,
    Gap,
    NoNotes,
    /// Linha do arquivo (a primeira é 1) com uma nota que não dá para ler.
    Note(usize),
}

#[derive(Clone, Debug)]
pub struct Song {
    /// Cabeçalho inteiro, com as chaves em maiúsculas.
    pub header: BTreeMap<String, String>,
    pub notes: Vec<Note>,
    /// Frases: intervalos de `notes`.
    pub lines: Vec<Range<usize>>,
    pub warnings: Vec<Warning>,
}

impl Song {
    pub fn parse(bytes: &[u8]) -> Result<Self, SongError> {
        let text = decode(bytes).replace("\r\n", "\n");
        let mut header = BTreeMap::new();
        let mut notes: Vec<Note> = Vec::new();
        let mut lines = Vec::new();
        let mut warnings = Vec::new();
        let mut first = 0;
        for (i, line) in text.split(['\n', '\r']).enumerate() {
            if line.trim().is_empty() {
                continue;
            }
            if let Some(tag) = line.strip_prefix('#') {
                let (key, value) = tag.split_once(':').unwrap_or((tag, ""));
                header.insert(key.trim().to_uppercase(), value.trim().to_owned());
                continue;
            }
            let kind = match line.as_bytes()[0] {
                b':' => Kind::Normal,
                b'*' => Kind::Golden,
                b'F' => Kind::Freestyle,
                b'R' => Kind::Rap,
                b'G' => Kind::GoldenRap,
                b'-' => {
                    if notes.len() > first {
                        lines.push(first..notes.len());
                        first = notes.len();
                    }
                    continue;
                }
                b'E' => break,
                b'B' => {
                    warn(&mut warnings, Warning::BpmChange);
                    continue;
                }
                _ if line.starts_with("P2") => {
                    warn(&mut warnings, Warning::Duet);
                    break;
                }
                _ => continue,
            };
            let (beat, beats, pitch, text) = fields(line).ok_or(SongError::Note(i + 1))?;
            notes.push(Note {
                kind,
                beat,
                beats,
                pitch,
                text,
                start: 0.0,
                end: 0.0,
            });
        }
        if notes.len() > first {
            lines.push(first..notes.len());
        }
        if notes.is_empty() {
            return Err(SongError::NoNotes);
        }
        let is_yes = |v: &String| v.eq_ignore_ascii_case("YES");
        if header.get("RELATIVE").is_some_and(is_yes) {
            warn(&mut warnings, Warning::Relative);
        }
        let bpm = header.get("BPM").and_then(|v| number(v));
        let bpm = bpm.filter(|b| *b > 0.0).ok_or(SongError::Bpm)?;
        let gap = match header.get("GAP") {
            Some(v) => number(v).ok_or(SongError::Gap)? / 1000.0,
            None => 0.0,
        };
        let beat_s = 15.0 / bpm;
        for n in &mut notes {
            n.start = gap + n.beat as f64 * beat_s;
            n.end = gap + (n.beat + n.beats) as f64 * beat_s;
        }
        Ok(Self {
            header,
            notes,
            lines,
            warnings,
        })
    }

    /// Valor de uma chave do cabeçalho, se existir e não for vazio.
    pub fn tag(&self, key: &str) -> Option<&str> {
        self.header.get(key).map(|v| &**v).filter(|v| !v.is_empty())
    }

    /// Fim da última nota, em segundos.
    pub fn end(&self) -> f64 {
        self.notes.last().map_or(0.0, |n| n.end)
    }

    /// Entre `from` e `to` (s), em qualquer sentido, só há música sem nota que pontua: ir de um para o outro não pula nem
    /// repete nenhuma.
    pub fn only_rests(&self, from: f64, to: f64) -> bool {
        let mut scored = self.notes.iter().filter(|n| n.kind.pitched());
        !scored.any(|n| n.end > from.min(to) && n.start < from.max(to))
    }

    /// Nota mais grave e mais aguda entre as que pontuam.
    pub fn range(&self) -> Option<(i32, i32)> {
        let scored = self.notes.iter().filter(|n| n.kind.pitched());
        let pitches = scored.map(|n| n.pitch);
        Some((pitches.clone().min()?, pitches.max()?))
    }

    /// Sobe ou desce todas as notas junto com o tom da música.
    pub fn transpose(&mut self, semitones: i32) {
        for n in &mut self.notes {
            n.pitch += semitones;
        }
    }

    /// Acompanha a música tocada em `percent`% do andamento (100 = como está): um ponto `t` do áudio
    /// original vai para `t * 100 / percent`. Só os segundos mudam; beats, BPM e cabeçalho ficam, e
    /// com eles o hash da música.
    pub fn retime(&mut self, percent: u32) {
        let stretch = 100.0 / f64::from(percent.max(1));
        for n in &mut self.notes {
            n.start *= stretch;
            n.end *= stretch;
        }
    }
}

fn warn(all: &mut Vec<Warning>, w: Warning) {
    if !all.contains(&w) {
        all.push(w);
    }
}

pub(crate) fn number(s: &str) -> Option<f64> {
    let v: f64 = s.trim().replace(',', ".").parse().ok()?;
    v.is_finite().then_some(v)
}

fn fields(line: &str) -> Option<(i64, i64, i32, String)> {
    let mut p = line.splitn(5, ' ').skip(1);
    let beat = p.next()?.trim().parse().ok()?;
    let beats = p.next()?.trim().parse().ok()?;
    let pitch = p.next()?.trim().parse().ok()?;
    Some((beat, beats, pitch, p.next().unwrap_or("").to_owned()))
}

/// UTF-8 (com ou sem BOM), senão Windows-1252, senão Latin-1: a mesma ordem do Python.
pub fn decode(bytes: &[u8]) -> String {
    let bytes = bytes.strip_prefix(b"\xEF\xBB\xBF").unwrap_or(bytes);
    if let Ok(s) = std::str::from_utf8(bytes) {
        return s.to_owned();
    }
    bytes
        .iter()
        .map(|b| cp1252(*b))
        .collect::<Option<String>>()
        .unwrap_or_else(|| bytes.iter().map(|b| char::from(*b)).collect())
}

/// O Windows-1252 só difere do Latin-1 entre 0x80 e 0x9F; cinco códigos não existem.
pub fn cp1252(b: u8) -> Option<char> {
    const HIGH: [char; 32] = [
        '€', '\0', '‚', 'ƒ', '„', '…', '†', '‡', 'ˆ', '‰', 'Š', '‹', 'Œ', '\0', 'Ž', '\0', '\0',
        '‘', '’', '“', '”', '•', '–', '—', '˜', '™', 'š', '›', 'œ', '\0', 'ž', 'Ÿ',
    ];
    match b {
        0x80..=0x9F => Some(HIGH[usize::from(b - 0x80)]).filter(|c| *c != '\0'),
        _ => Some(char::from(b)),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const SONG: &str = "#TITLE:Teste\r\n#ARTIST: Ninguém \r\n#BPM:300,5\r\n#GAP:1500\r\n\
        : 0 4 0 La\r\n* 4 4 2  lá\r\n- 10\r\nF 12 4 5 ei\r\n: 20 8 -3 ~\r\nE\r\n: 99 1 1 x\r\n";

    #[test]
    fn reads_notes_lines_and_times() {
        let s = Song::parse(SONG.as_bytes()).unwrap();
        assert_eq!(s.tag("TITLE"), Some("Teste"));
        assert_eq!(s.tag("ARTIST"), Some("Ninguém"));
        assert_eq!(s.lines, [0..2, 2..4]);
        assert_eq!(s.notes[1].text, " lá");
        assert_eq!(s.notes[1].kind, Kind::Golden);
        assert!((s.notes[3].start - (1.5 + 20.0 * 15.0 / 300.5)).abs() < 1e-12);
        assert!((s.end() - (1.5 + 28.0 * 15.0 / 300.5)).abs() < 1e-12);
        // O freestyle (5) não entra na faixa de alturas.
        assert_eq!(s.range(), Some((-3, 2)));
        assert!(s.warnings.is_empty());
    }

    #[test]
    fn a_skip_over_rests_is_not_over_notes() {
        // Notas em 2-3 e 6-7 s; um rap, que não pontua, em 4-5 s.
        let s = Song::parse(b"#BPM:15\n: 2 1 0 a\nR 4 1 0 b\n: 6 1 4 c\n").unwrap();
        for (from, to) in [
            (0.0, 1.5),
            (3.0, 6.0),
            (3.2, 4.5),
            (7.1, 30.0),
            (4.0, 4.0),
            (5.9, 3.1),
        ] {
            assert!(s.only_rests(from, to), "{from} {to}");
        }
        for (from, to) in [
            (0.0, 4.0),
            (2.9, 5.0),
            (3.5, 6.2),
            (3.5, 2.9),
            (0.0, 30.0),
            (7.5, 1.0),
        ] {
            assert!(!s.only_rests(from, to), "{from} {to}");
        }
    }

    #[test]
    fn follows_the_tempo_without_changing_the_song() {
        let s = Song::parse(SONG.as_bytes()).unwrap();
        let mut slow = s.clone();
        slow.retime(80);
        assert!((slow.notes[3].start - s.notes[3].start / 0.8).abs() < 1e-12);
        assert!((slow.end() - s.end() / 0.8).abs() < 1e-12);
        assert_eq!(slow.notes[3].beat, s.notes[3].beat);
        assert_eq!(slow.header, s.header);
        let mut same = s.clone();
        same.retime(100);
        assert_eq!(same.notes, s.notes);
    }

    #[test]
    fn reads_the_encodings_in_the_wild() {
        let body = b"#BPM:100\n: 0 1 0 ";
        let parse = |tail: &[u8]| {
            let song = Song::parse(&[body, tail].concat()).unwrap();
            song.notes[0].text.clone()
        };
        assert_eq!(parse("ação".as_bytes()), "ação");
        assert_eq!(parse(b"a\xE7\xE3o \x93x\x94"), "ação “x”");
        assert_eq!(parse(b"\xE9\x81"), "é\u{81}");
        let bom = [b"\xEF\xBB\xBF", &body[..], b"x"].concat();
        assert!(Song::parse(&bom).is_ok());
    }

    #[test]
    fn says_what_is_wrong() {
        let e = |s: &str| Song::parse(s.as_bytes()).unwrap_err();
        assert_eq!(e("#BPM:100\nE\n"), SongError::NoNotes);
        assert_eq!(e(": 0 1 0 a\n"), SongError::Bpm);
        assert_eq!(e("#BPM:0\n: 0 1 0 a\n"), SongError::Bpm);
        assert_eq!(e("#BPM:100\n#GAP:x\n: 0 1 0 a\n"), SongError::Gap);
        assert_eq!(e("#BPM:100\r\n\r\n: 0 1\r\n"), SongError::Note(3));
    }

    #[test]
    fn warns_about_what_is_not_supported() {
        let s = "#BPM:100\n#RELATIVE:yes\nP1\n: 0 1 0 a\nB 5 200\nB 6 100\nP2\n: 0 1 9 b\n";
        let s = Song::parse(s.as_bytes()).unwrap();
        assert_eq!(s.notes.len(), 1);
        let all = [Warning::BpmChange, Warning::Duet, Warning::Relative];
        assert_eq!(s.warnings, all);
    }
}
