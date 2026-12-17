//! Nome de um arquivo no cache: muda se o original mudar.

use std::path::Path;
use std::time::UNIX_EPOCH;

/// `None` se o arquivo não existe.
pub fn key(path: &Path, salt: &str) -> Option<String> {
    let m = std::fs::metadata(path).ok()?;
    let time = m.modified().ok()?.duration_since(UNIX_EPOCH).ok()?;
    let full = std::path::absolute(path).ok()?;
    let name = full.to_string_lossy().to_lowercase();
    let text = format!("{name}|{}|{}|{salt}", m.len(), time.as_nanos());
    // FNV-1a de 128 bits: precisa ser igual em toda versão do programa, o que a std não garante.
    let hash = text
        .bytes()
        .fold(0x6c62272e07bb014262b821756295c58d_u128, |h, b| {
            (h ^ u128::from(b)).wrapping_mul(0x0000000001000000000000000000013b)
        });
    Some(format!("{hash:032x}"))
}
