//! A última versão publicada do Kara-o-que?, lida da página de Releases do GitHub.
//!
//! O pedido é o mesmo para todo mundo: não leva nada da pessoa, nem a versão instalada.

use crate::{PrepError, fetch};
use serde_json::Value;

const LATEST: &str = "https://api.github.com/repos/ContinenteCNC/kara-o-que-app/releases/latest";
/// O instalador só pode vir daqui.
const DOWNLOADS: &str = "https://github.com/ContinenteCNC/kara-o-que-app/releases/download/";
const SETUP: &str = "Kara-o-que-Setup.exe";

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Release {
    /// Sem o `v` da frente.
    pub version: String,
    /// Pasta do download, com a barra no fim.
    pub(crate) base: String,
    pub(crate) file: String,
    pub(crate) sha256: String,
    pub bytes: u64,
}

/// A última versão publicada; `None` = o Release não tem um instalador que dê para conferir.
pub fn latest() -> Result<Option<Release>, PrepError> {
    Ok(read(&fetch::text(LATEST)?))
}

fn read(json: &str) -> Option<Release> {
    let json: Value = serde_json::from_str(json).ok()?;
    let tag = json["tag_name"].as_str()?;
    let version = tag.strip_prefix('v').unwrap_or(tag);
    numbers(version)?;
    let base = format!("{DOWNLOADS}{tag}/");
    let mut assets = json["assets"].as_array()?.iter();
    let setup = assets.find(|a| {
        a["name"] == SETUP && a["browser_download_url"] == format!("{base}{SETUP}").as_str()
    })?;
    let sha256 = setup["digest"].as_str()?.strip_prefix("sha256:")?;
    if sha256.len() != 64 {
        return None;
    }
    Some(Release {
        version: version.into(),
        base,
        file: SETUP.into(),
        sha256: sha256.into(),
        bytes: setup["size"].as_u64()?,
    })
}

/// `a` é mais nova que `b`. Versão que não se entende nunca é.
pub fn newer(a: &str, b: &str) -> bool {
    matches!((numbers(a), numbers(b)), (Some(a), Some(b)) if a > b)
}

fn numbers(version: &str) -> Option<[u32; 3]> {
    let parts: Result<Vec<u32>, _> = version.split('.').map(str::parse).collect();
    parts.ok()?.try_into().ok()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn json(tag: &str, url: &str, digest: &str) -> String {
        format!(
            r#"{{"tag_name": "{tag}", "assets": [
                {{"name": "outro.zip", "size": 1, "digest": null, "browser_download_url": "x"}},
                {{"name": "{SETUP}", "size": 18162104, "digest": {digest},
                  "browser_download_url": "{url}"}}]}}"#
        )
    }

    #[test]
    fn reads_the_release_page() {
        let sha = "b7".repeat(32);
        let digest = format!("\"sha256:{sha}\"");
        let url = format!("{DOWNLOADS}v0.20.4/{SETUP}");
        let release = read(&json("v0.20.4", &url, &digest)).unwrap();
        assert_eq!(release.version, "0.20.4");
        assert_eq!(format!("{}{}", release.base, release.file), url);
        assert_eq!((release.sha256, release.bytes), (sha, 18_162_104));

        // Sem como conferir, de outro lugar ou com uma versão estranha: nada a oferecer.
        assert_eq!(read(&json("v0.20.4", &url, "null")), None);
        assert_eq!(read(&json("v0.20.4", "https://x.y/a.exe", &digest)), None);
        assert_eq!(read(&json("teste", &url, &digest)), None);
        assert_eq!(read(r#"{"message": "Not Found"}"#), None);
        assert_eq!(read("<html>"), None);
    }

    #[test]
    fn compares_numbers_not_letters() {
        assert!(newer("0.24.0", "0.23.2"));
        assert!(newer("0.10.0", "0.9.9"));
        assert!(newer("1.0.0", "0.99.99"));
        assert!(!newer("0.23.2", "0.23.2"));
        assert!(!newer("0.23.2", "0.24.0"));
        assert!(!newer("1.0", "0.23.2"));
    }
}
