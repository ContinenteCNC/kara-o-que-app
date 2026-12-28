//! Letra pela internet: LRCLIB (lrclib.net), banco aberto de letras. Só o artista e o título saem daqui.

use crate::{PrepError, fetch};
use serde_json::Value;

const SEARCH: &str = "https://lrclib.net/api/search?";
/// Diferença de duração que ainda é a mesma gravação (s).
const SAME_S: f64 = 3.0;

#[derive(Clone, Debug, PartialEq)]
pub struct Lyrics {
    /// Uma frase por linha, sem tempos.
    pub text: String,
    pub artist: String,
    pub title: String,
    pub album: String,
    pub seconds: f64,
    /// A duração bate com a do áudio.
    pub same_length: bool,
}

/// `seconds` = duração do áudio, se já se sabe. `None` = o site não tem a letra.
pub fn search(
    artist: &str,
    title: &str,
    seconds: Option<f64>,
) -> Result<Option<Lyrics>, PrepError> {
    let url = format!(
        "{SEARCH}artist_name={}&track_name={}",
        encode(artist),
        encode(title)
    );
    let found = fetch::text(&url)?;
    let found: Value =
        serde_json::from_str(&found).map_err(|e| PrepError::Network(e.to_string()))?;
    Ok(pick(found.as_array().map_or(&[], Vec::as_slice), seconds))
}

/// Entre as versões com a duração do áudio (ou todas, se nenhuma bate), o texto mais comum.
fn pick(found: &[Value], seconds: Option<f64>) -> Option<Lyrics> {
    let words = |v: &Value| v["plainLyrics"].as_str().unwrap_or_default().to_owned();
    let length = |v: &Value| v["duration"].as_f64().unwrap_or(0.0);
    let same = |v: &Value| seconds.is_some_and(|s| (length(v) - s).abs() <= SAME_S);
    let sung = |v: &&Value| !words(v).trim().is_empty() && v["instrumental"] != true;
    let all: Vec<&Value> = found.iter().filter(sung).collect();
    let near: Vec<&Value> = all.iter().copied().filter(|v| same(v)).collect();
    let near = if near.is_empty() { all } else { near };
    let votes = |v: &Value| near.iter().filter(|o| words(o) == words(v)).count();
    // No empate, a primeira: é a ordem do site.
    let best = near.iter().rev().max_by_key(|v| votes(v))?;
    let text = |key: &str| best[key].as_str().unwrap_or_default().to_owned();
    Some(Lyrics {
        text: words(best),
        artist: text("artistName"),
        title: text("trackName"),
        album: text("albumName"),
        seconds: length(best),
        same_length: same(best),
    })
}

fn encode(text: &str) -> String {
    use std::fmt::Write;
    let mut out = String::new();
    for b in text.bytes() {
        if b.is_ascii_alphanumeric() || b"-_.~".contains(&b) {
            out.push(char::from(b));
        } else {
            let _ = write!(out, "%{b:02X}");
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn the_most_common_version_with_the_same_length() {
        let v = |text: &str, seconds: f64| json!({"plainLyrics": text, "duration": seconds, "artistName": "A", "trackName": "T"});
        let all = [
            v("ao vivo", 300.0),
            v("b", 200.0),
            v("a", 201.0),
            v("a", 202.0),
            v("ao vivo", 300.0),
            v("ao vivo", 300.0),
        ];
        let got = pick(&all, Some(200.0)).unwrap();
        assert_eq!((&*got.text, got.same_length), ("a", true));
        assert_eq!(pick(&all, None).unwrap().text, "ao vivo");
        assert!(!pick(&all, Some(50.0)).unwrap().same_length);
        assert_eq!(
            pick(
                &[
                    json!({"plainLyrics": null}),
                    json!({"plainLyrics": "x", "instrumental": true})
                ],
                None
            ),
            None
        );
    }

    #[test]
    fn accents_travel_in_the_address() {
        assert_eq!(encode("É & o"), "%C3%89%20%26%20o");
    }
}
