//! Volume percebido (LUFS, EBU R128) e o ajuste fixo que deixa as músicas no mesmo volume.

use crate::cache;
use ebur128::{EbuR128, Mode};
use std::collections::BTreeMap;
use std::path::Path;

/// Alvo (LUFS) e limites do ajuste (dB), decididos no 1.x.
const TARGET: f64 = -18.0;
const MAX_UP: f64 = 10.0;
const MAX_DOWN: f64 = 24.0;

/// LUFS da música inteira. `None` = silêncio ou curta demais.
pub fn measure(stereo: &[f32], rate: u32) -> Option<f64> {
    let mut meter = EbuR128::new(2, rate, Mode::I).ok()?;
    meter.add_frames_f32(stereo).ok()?;
    meter.loudness_global().ok().filter(|l| l.is_finite())
}

/// Ajuste fixo da música, em dB.
pub fn gain_db(lufs: Option<f64>) -> f64 {
    lufs.map_or(0.0, |l| (TARGET - l).clamp(-MAX_DOWN, MAX_UP))
}

/// [`measure`] de um arquivo já decodificado, guardando o resultado em `cache_file`.
pub fn of_file(path: &Path, stereo: &[f32], rate: u32, cache_file: &Path) -> Option<f64> {
    let mut known: BTreeMap<String, Option<f64>> = std::fs::read_to_string(cache_file)
        .map(|t| t.lines().filter_map(parse).collect())
        .unwrap_or_default();
    let key = cache::key(path, "lufs")?;
    if let Some(l) = known.get(&key) {
        return *l;
    }
    let lufs = measure(stereo, rate);
    known.insert(key, lufs);
    let line = |(k, v): (&String, &Option<f64>)| {
        format!("{k} {}\n", v.map_or("-".into(), |v| format!("{v:.3}")))
    };
    // Sem escrita, só mede de novo na próxima vez.
    if let Some(dir) = cache_file.parent() {
        let _ = std::fs::create_dir_all(dir);
    }
    let _ = std::fs::write(cache_file, known.iter().map(line).collect::<String>());
    lufs
}

fn parse(line: &str) -> Option<(String, Option<f64>)> {
    let (key, value) = line.split_once(' ')?;
    let value = match value {
        "-" => None,
        v => Some(v.parse().ok()?),
    };
    Some((key.to_owned(), value))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_tone_measures_what_the_norm_says() {
        // 1 kHz a -20 dBFS nos dois canais: -20 LUFS.
        let x: Vec<f32> = (0..48_000 * 5)
            .flat_map(|i| {
                let v = 0.1 * (std::f64::consts::TAU * 1000.0 * f64::from(i) / 48_000.0).sin();
                [v as f32; 2]
            })
            .collect();
        let l = measure(&x, 48_000).unwrap();
        assert!((l + 20.0).abs() < 0.1, "{l}");
        assert!((gain_db(Some(l)) - 2.0).abs() < 0.1);
        assert_eq!(measure(&[0.0; 96_000], 48_000), None);
        assert_eq!(gain_db(Some(-60.0)), 10.0);

        let dir = std::env::temp_dir().join(format!("koq-lufs-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let (song, file) = (dir.join("a.mp3"), dir.join("cache.txt"));
        std::fs::write(&song, "x").unwrap();
        let first = of_file(&song, &x, 48_000, &file).unwrap();
        let again = of_file(&song, &[], 48_000, &file).unwrap();
        std::fs::remove_dir_all(&dir).unwrap();
        assert!((first - again).abs() < 0.001);
    }
}
