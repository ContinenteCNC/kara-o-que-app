//! A curva em disco e a gravação que não deixa arquivo pela metade.

use crate::studio::curve::{Curve, Track};
use crate::{CreateError, Result};
use std::path::Path;

const MARK: &[u8; 8] = b"koqcurv1";

/// Grava inteiro ou não grava.
pub fn save(path: &Path, bytes: &[u8]) -> Result<()> {
    let mut part = path.to_owned().into_os_string();
    part.push(".tmp");
    std::fs::write(&part, bytes)?;
    Ok(std::fs::rename(part, path)?)
}

pub fn curve_bytes(c: &Curve) -> Vec<u8> {
    let mut out = MARK.to_vec();
    out.extend((c.len() as u32).to_le_bytes());
    out.extend((c.gate as f32).to_le_bytes());
    for part in [&c.main.pitch, &c.main.conf, &c.level] {
        out.extend(part.iter().flat_map(|v| (*v as f32).to_le_bytes()));
    }
    out
}

/// Sem o segundo detector, que só a análise usa.
pub fn read_curve(path: &Path) -> Result<Curve> {
    let bytes = std::fs::read(path)?;
    let wrong = || CreateError::Storage(path.to_string_lossy().into_owned());
    let numbers = bytes.strip_prefix(MARK).ok_or_else(wrong)?;
    let (size, numbers) = numbers.split_first_chunk::<4>().ok_or_else(wrong)?;
    let n = u32::from_le_bytes(*size) as usize;
    let all: Vec<f64> = (numbers.as_chunks::<4>().0.iter())
        .map(|b| f64::from(f32::from_le_bytes(*b)))
        .collect();
    let [gate, all @ ..] = &all[..] else {
        return Err(wrong());
    };
    if all.len() != 3 * n {
        return Err(wrong());
    }
    let part = |i: usize| all[i * n..(i + 1) * n].to_vec();
    let main = Track {
        pitch: part(0),
        conf: part(1),
    };
    Ok(Curve {
        main,
        second: Track::default(),
        level: part(2),
        gate: *gate,
    })
}
