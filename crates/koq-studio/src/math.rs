//! Contas pequenas com os mesmos arredondamentos do numpy, para dar as notas do Studio em Python.

/// Trechos `true`: começo e fim (exclusivo).
pub fn runs(mask: impl IntoIterator<Item = bool>) -> Vec<(usize, usize)> {
    let mut out = Vec::new();
    let mut start = None;
    let mut n = 0;
    for (i, on) in mask.into_iter().enumerate() {
        match (on, start) {
            (true, None) => start = Some(i),
            (false, Some(a)) => {
                out.push((a, i));
                start = None;
            }
            _ => {}
        }
        n = i + 1;
    }
    out.extend(start.map(|a| (a, n)));
    out
}

/// Percentil com interpolação linear (`q` de 0 a 100). Vazio = NaN.
pub fn percentile(values: &[f64], q: f64) -> f64 {
    let mut v = values.to_vec();
    v.sort_by(f64::total_cmp);
    let Some(last) = v.len().checked_sub(1) else {
        return f64::NAN;
    };
    let at = q / 100.0 * last as f64;
    let low = at.floor() as usize;
    v[low] + (v[(low + 1).min(last)] - v[low]) * (at - low as f64)
}

pub fn median(values: &[f64]) -> f64 {
    percentile(values, 50.0)
}

/// Quantil com pesos (0,5 = mediana).
pub fn weighted_quantile(values: &[f64], weights: &[f64], q: f64) -> f64 {
    let mut order: Vec<usize> = (0..values.len()).collect();
    order.sort_by(|a, b| values[*a].total_cmp(&values[*b]));
    let mut sum = 0.0;
    let sums: Vec<f64> = order
        .iter()
        .map(|i| {
            sum += weights[*i];
            sum
        })
        .collect();
    let at = sums.partition_point(|s| *s < sum * q);
    values[order[at.min(values.len() - 1)]]
}

/// Distância em semitons sem contar a oitava.
pub fn fold(d: f64) -> f64 {
    ((d + 6.0).rem_euclid(12.0) - 6.0).abs()
}

/// Média circular, em semitons, da parte que passa da nota inteira: o desafino comum da música.
pub fn detune(values: impl Iterator<Item = (f64, f64)>) -> f64 {
    let (mut re, mut im) = (0.0, 0.0);
    for (v, w) in values {
        let a = std::f64::consts::TAU * v;
        re += w * a.cos();
        im += w * a.sin();
    }
    im.atan2(re) / std::f64::consts::TAU
}

/// Índice do menor (o primeiro, se empatar).
pub fn argmin(values: impl IntoIterator<Item = f64>) -> usize {
    let mut best = (0, f64::INFINITY);
    for (i, v) in values.into_iter().enumerate() {
        if v < best.1 {
            best = (i, v);
        }
    }
    best.0
}

/// Índice do maior (o primeiro, se empatar).
pub fn argmax(values: impl IntoIterator<Item = f64>) -> usize {
    argmin(values.into_iter().map(|v| -v))
}

pub fn mean(values: &[f64]) -> f64 {
    values.iter().sum::<f64>() / values.len() as f64
}

/// Parte de `true`.
pub fn share(mask: &[bool]) -> f64 {
    mask.iter().filter(|m| **m).count() as f64 / mask.len() as f64
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn same_as_numpy() {
        assert_eq!(runs([true, false, true, true]), [(0, 1), (2, 4)]);
        assert_eq!(percentile(&[4.0, 1.0, 3.0, 2.0], 25.0), 1.75);
        assert_eq!(median(&[3.0, 1.0]), 2.0);
        assert_eq!(
            weighted_quantile(&[3.0, 1.0, 2.0], &[1.0, 1.0, 4.0], 0.5),
            2.0
        );
        assert_eq!(fold(13.0), 1.0);
        assert_eq!(fold(-11.0), 1.0);
        assert!((detune([(4.1, 1.0), (7.1, 2.0)].into_iter()) - 0.1).abs() < 1e-12);
        assert_eq!((argmin([2.0, 1.0, 1.0]), argmax([1.0, 3.0, 3.0])), (1, 1));
    }
}
