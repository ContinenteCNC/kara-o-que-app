//! A curva cantada, ponto a ponto, como foi medida ao vivo. Fica ao lado da gravação (`.curva`) e é o que se manda
//! quando a pessoa deixa outros ouvirem a sessão: quem ouve vê a mesma curva, sem analisar a voz de novo.
//!
//! Formato (números em little-endian): `KOQC`, versão (1 byte), opções (1 byte: o bit 0 = aceita qualquer oitava; os
//! outros 7 = dificuldade dos mostradores, [`Mode::code`]; até a 0.24 eram sempre 0), começo da primeira nota
//! que pontua no arquivo de quem cantou (`f64`, s), quantidade de pontos (`u32`) e os pontos: instante da música
//! (`i32`, décimos de ms) e altura (`i16`, centésimos de semitom, 0 = C4; -32768 = sem voz). ~85 KB em 4 min.
//! Escala cantada com outra pausa entre repetições (desde a 0.29): no fim, a pausa em ms (`u32`). O hash é o mesmo da
//! escala com a pausa padrão, então quem ouve precisa saber em que tempos ela foi cantada. Um programa de antes recusa
//! a curva em vez de tocar fora do lugar.

use koq_core::momentum::Mode;

const MAGIC: &[u8; 4] = b"KOQC";
const VERSION: u8 = 1;
const HEADER: usize = 18;
const POINT: usize = 6;
const REST: usize = 4;
const SILENCE: i16 = i16::MIN;
const TICKS: f64 = 10_000.0;
/// O arquivo pode vir de outra pessoa pela internet: uma hora de canto, a 60 pontos por segundo.
const MAX_POINTS: usize = 60 * 3600;
const MAX_T: f64 = 3600.0;

#[derive(Clone, Debug, Default, PartialEq)]
pub struct SungCurve {
    /// Começo da primeira nota que pontua (s). Outra cópia da mesma música pode ter outro `#GAP`.
    pub start_s: f64,
    pub any_octave: bool,
    /// A dificuldade em que foi cantada.
    pub mode: Mode,
    /// Pausa entre repetições de uma escala ([`koq_core::scale::rest_of`]); `None` = a padrão, ou não é escala.
    pub rest_ms: Option<u32>,
    /// (instante da música em s, semitons ou `None` = sem voz), em ordem.
    pub points: Vec<(f64, Option<f64>)>,
}

impl SungCurve {
    pub fn to_bytes(&self) -> Vec<u8> {
        let mut out = Vec::with_capacity(HEADER + POINT * self.points.len());
        out.extend(MAGIC);
        out.extend([VERSION, u8::from(self.any_octave) | self.mode.code() << 1]);
        out.extend(self.start_s.to_le_bytes());
        out.extend((self.points.len() as u32).to_le_bytes());
        for (t, pitch) in &self.points {
            out.extend(((t * TICKS).round() as i32).to_le_bytes());
            // `as` satura: uma altura absurda não vira "sem voz".
            let cents = pitch.map_or(SILENCE, |p| ((p * 100.0).round() as i16).max(SILENCE + 1));
            out.extend(cents.to_le_bytes());
        }
        if let Some(rest) = self.rest_ms {
            out.extend(rest.to_le_bytes());
        }
        out
    }

    /// `None` = não é uma curva, está cortada ou tem valores impossíveis.
    pub fn from_bytes(bytes: &[u8]) -> Option<Self> {
        let (head, body) = bytes.split_at_checked(HEADER)?;
        if head[..4] != *MAGIC || head[4] != VERSION {
            return None;
        }
        let start_s = f64::from_le_bytes(head[6..14].try_into().ok()?);
        let count = u32::from_le_bytes(head[14..18].try_into().ok()?) as usize;
        if !(-MAX_T..=MAX_T).contains(&start_s) || count > MAX_POINTS {
            return None;
        }
        let (body, tail) = body.split_at_checked(count * POINT)?;
        let rest_ms = match tail.len() {
            0 => None,
            REST => Some(u32::from_le_bytes(tail.try_into().ok()?)),
            _ => return None,
        };
        let (low, high) = koq_core::scale::REST_LIMITS_MS;
        if rest_ms.is_some_and(|r| !(low..=high).contains(&r)) {
            return None;
        }
        let points: Vec<_> = body
            .as_chunks::<POINT>()
            .0
            .iter()
            .map(|p| {
                let t = i32::from_le_bytes([p[0], p[1], p[2], p[3]]);
                let cents = i16::from_le_bytes([p[4], p[5]]);
                let pitch = (cents != SILENCE).then(|| f64::from(cents) / 100.0);
                (f64::from(t) / TICKS, pitch)
            })
            .collect();
        let fits = points.iter().all(|p| (-MAX_T..=MAX_T).contains(&p.0));
        (fits && points.is_sorted_by_key(|p| p.0)).then_some(Self {
            start_s,
            any_octave: head[5] & 1 != 0,
            mode: Mode::from_code(head[5] >> 1).unwrap_or_default(),
            rest_ms,
            points,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use koq_core::momentum::Level;

    #[test]
    fn goes_and_comes_back_and_refuses_what_is_not_a_curve() {
        let c = SungCurve {
            start_s: 12.345,
            any_octave: true,
            mode: Mode::now(Level::Hard),
            rest_ms: None,
            points: vec![(-0.5, None), (0.0167, Some(-3.21)), (239.9833, Some(24.0))],
        };
        let b = c.to_bytes();
        assert_eq!(b.len(), HEADER + 3 * POINT);
        assert_eq!(SungCurve::from_bytes(&b), Some(c.clone()));
        assert_eq!(SungCurve::from_bytes(&b[..b.len() - 1]), None);
        assert_eq!(SungCurve::from_bytes(b"KOQC"), None);
        assert_eq!(SungCurve::from_bytes(&[]), None);
        let slow = SungCurve {
            rest_ms: Some(3_000),
            ..c.clone()
        };
        let s = slow.to_bytes();
        assert_eq!(SungCurve::from_bytes(&s), Some(slow));
        assert_eq!(SungCurve::from_bytes(&s[..s.len() - 1]), None);
        let absurd = [&b[..], &90_000u32.to_le_bytes()].concat();
        assert_eq!(SungCurve::from_bytes(&absurd), None);
        // De antes de haver dificuldade: fácil.
        let mut old = b.clone();
        old[5] = 1;
        let old = SungCurve::from_bytes(&old).unwrap();
        assert_eq!((old.any_octave, old.mode), (true, Mode::default()));
        let mut newer = b.clone();
        newer[4] = 2;
        assert_eq!(SungCurve::from_bytes(&newer), None);
        let mut nan = b.clone();
        nan[6..14].copy_from_slice(&f64::NAN.to_le_bytes());
        assert_eq!(SungCurve::from_bytes(&nan), None);
        let back = SungCurve {
            points: vec![(1.0, None), (0.5, None)],
            ..c
        };
        assert_eq!(SungCurve::from_bytes(&back.to_bytes()), None);
    }
}
