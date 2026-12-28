//! A pasta de entrada: os `.txt` à espera do áudio.

use koq_core::ultrastar::{Song, cp1252, decode};
use koq_store::db::fold;
use std::path::{Path, PathBuf};

/// Os dois nomes valem sempre; o idioma só decide qual criar.
const NAMES: [&str; 2] = ["Para baixar", "To download"];

/// Dentro da primeira pasta de músicas. `english` = nome para criar, se nenhuma existir.
pub fn folder(songs: &Path, english: bool) -> PathBuf {
    let both = NAMES.map(|n| songs.join(n));
    let there = both.iter().find(|p| p.is_dir());
    there.unwrap_or(&both[usize::from(english)]).clone()
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Refusal {
    /// Não é um `.txt` do UltraStar que dê para cantar.
    NotASong,
    /// Sem link do YouTube na tag `#VIDEO`.
    NoVideo,
    FolderExists,
}

#[derive(Clone, Debug)]
pub struct Item {
    pub txt: PathBuf,
    /// Nome da pasta que vai ser criada.
    pub name: String,
    pub artist: String,
    pub title: String,
    /// Código do vídeo no YouTube, ou por que não dá para preparar.
    pub video: Result<String, Refusal>,
}

/// Os `.txt` da entrada, em ordem de nome.
pub fn pending(inbox: &Path) -> Vec<Item> {
    let files = std::fs::read_dir(inbox).into_iter().flatten().flatten();
    let mut all: Vec<Item> = files
        .map(|e| e.path())
        .filter(|p| p.extension().is_some_and(|x| x.eq_ignore_ascii_case("txt")) && p.is_file())
        .map(|p| item(inbox, p))
        .collect();
    all.sort_by_cached_key(|i| fold(&i.name));
    all
}

fn item(inbox: &Path, txt: PathBuf) -> Item {
    let name = txt.file_stem().unwrap_or_default().to_string_lossy();
    let name = name.trim_matches([' ', '.']).to_owned();
    let song = std::fs::read(&txt).ok().and_then(|b| Song::parse(&b).ok());
    let tag = |t| song.as_ref()?.tag(t).filter(|v| !v.is_empty());
    let video = match (tag("TITLE"), tag("VIDEO").and_then(video_id)) {
        _ if name.is_empty() => Err(Refusal::NotASong),
        (None, _) => Err(Refusal::NotASong),
        (_, None) => Err(Refusal::NoVideo),
        _ if inbox.with_file_name(&name).exists() => Err(Refusal::FolderExists),
        (_, Some(id)) => Ok(id),
    };
    Item {
        artist: tag("ARTIST").unwrap_or("?").to_owned(),
        title: tag("TITLE").unwrap_or(&name).to_owned(),
        txt,
        name,
        video,
    }
}

fn id_char(b: u8) -> bool {
    b.is_ascii_alphanumeric() || b == b'_' || b == b'-'
}

fn is_id(text: &str) -> bool {
    text.len() == 11 && text.bytes().all(id_char)
}

/// Código do vídeo na tag `#VIDEO`: `a=ID,co=...`, `v=ID,...`, só o ID ou um link do YouTube. `a=`, o
/// vídeo do áudio, manda sobre `v=`.
pub fn video_id(tag: &str) -> Option<String> {
    let field = |key: &str| {
        let mut all = tag.split(',').filter_map(|p| p.trim().split_once('='));
        all.find(|(k, _)| *k == key).map(|(_, v)| v.trim())
    };
    let alone = tag.split(',').next().map(str::trim);
    let mut plain = [field("a"), field("v"), alone].into_iter().flatten();
    if let Some(id) = plain.find(|v| is_id(v)) {
        return Some(id.to_owned());
    }
    let (_, link) = tag
        .split_once("youtu.be/")
        .or_else(|| tag.split_once("youtube.com/"))?;
    let after = link
        .strip_prefix("watch?")
        .and_then(|q| q.split('&').find_map(|p| p.strip_prefix("v=")))
        .or_else(|| link.strip_prefix("shorts/"))
        .or_else(|| link.strip_prefix("embed/"))
        .unwrap_or(link);
    let id = &after[..after.bytes().take_while(|b| id_char(*b)).count()];
    is_id(id).then(|| id.to_owned())
}

/// Troca ou inclui `#MP3`, `#VOCALS` e `#INSTRUMENTAL` sem mexer no resto: ficam a codificação e o
/// tipo de quebra de linha. Um nome que não cabe na codificação do arquivo passa tudo para UTF-8.
pub(crate) fn edit_txt(raw: &[u8], mp3: &str, vocals: &str, instrumental: &str) -> Vec<u8> {
    const BOM: &[u8] = b"\xEF\xBB\xBF";
    let utf8 = std::str::from_utf8(raw).is_ok();
    // Cinco bytes não existem no Windows-1252: com um deles, o arquivo foi lido como Latin-1.
    let latin1 = raw.iter().any(|b| cp1252(*b).is_none());
    let encode = |c: char| {
        if latin1 {
            u8::try_from(c).ok()
        } else {
            (0..=255).find(|b| cp1252(*b) == Some(c))
        }
    };
    let names = [mp3, vocals, instrumental];
    let to_utf8 = !utf8 && !names.iter().all(|n| n.chars().all(|c| encode(c).is_some()));

    let text = decode(raw);
    let newline = if text.contains("\r\n") { "\r\n" } else { "\n" };
    let lines: Vec<&str> = text.lines().collect();
    let key = |line: &str| {
        let (key, _) = line.strip_prefix('#')?.split_once(':')?;
        Some(key.trim().to_uppercase())
    };
    let notes = lines
        .iter()
        .position(|l| !l.trim().is_empty() && !l.starts_with('#'))
        .unwrap_or(lines.len());
    let (head, rest) = lines.split_at(notes);
    let mut tags = vec![
        ("MP3", mp3),
        ("VOCALS", vocals),
        ("INSTRUMENTAL", instrumental),
    ];
    // O formato novo do UltraStar tem as duas, iguais.
    if head.iter().any(|l| key(l).as_deref() == Some("AUDIO")) {
        tags.push(("AUDIO", mp3));
    }
    let mut out: Vec<String> = head
        .iter()
        .filter(|l| key(l).is_none_or(|k| tags.iter().all(|t| t.0 != k)))
        .map(|l| (*l).to_owned())
        .collect();
    let first = ["TITLE", "ARTIST", "VERSION", "ENCODING"];
    let at = out
        .iter()
        .rposition(|l| key(l).is_some_and(|k| first.contains(&&*k)))
        .map_or(0, |i| i + 1);
    out.splice(at..at, tags.iter().map(|(k, v)| format!("#{k}:{v}")));
    out.extend(rest.iter().map(|l| (*l).to_owned()));
    let text = out.join(newline) + newline;

    if utf8 || to_utf8 {
        let bom = to_utf8 || raw.starts_with(BOM);
        [if bom { BOM } else { b"" }, text.as_bytes()].concat()
    } else {
        text.chars().filter_map(encode).collect()
    }
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;
    use crate::testing::Folder;

    pub fn song(video: &str) -> String {
        format!(
            "#ARTIST:Ana\n#TITLE:Canção\n#MP3:x.mp3\n#BPM:300\n#GAP:0\n#VIDEO:{video}\n: 0 4 0 Lá \n- 8\nE\n"
        )
    }

    #[test]
    fn finds_the_video_in_every_form() {
        for tag in [
            "a=GcdFH6pAUPs,co=holy-land.jpg,bg=angra.jpg",
            "GcdFH6pAUPs",
            "GcdFH6pAUPs,co=x.jpg",
            "v=OSCSK8h_Mfk, a=GcdFH6pAUPs",
            "https://www.youtube.com/watch?t=3&v=GcdFH6pAUPs",
            "https://youtu.be/GcdFH6pAUPs?t=3",
            "https://www.youtube.com/shorts/GcdFH6pAUPs",
        ] {
            assert_eq!(video_id(tag).as_deref(), Some("GcdFH6pAUPs"), "{tag}");
        }
        for tag in [
            "",
            "v=,co=,bg=",
            "clip.avi",
            "co=abcdefghijk.jpg",
            "v=curto",
            "https://youtu.be/GcdFH6pAUPsX",
            "youtu.be/ção",
        ] {
            assert_eq!(video_id(tag), None, "{tag}");
        }
    }

    #[test]
    fn editing_keeps_the_rest_of_the_file() {
        let edit = |raw: &[u8], mp3| edit_txt(raw, mp3, "v.mp3", "i.mp3");
        let old: Vec<u8> = song("x")
            .replace('\n', "\r\n")
            .chars()
            .map(|c| c as u8)
            .collect();
        let want = "#ARTIST:Ana\r\n#TITLE:Canção\r\n#MP3:n.mp3\r\n#VOCALS:v.mp3\r\n\
                    #INSTRUMENTAL:i.mp3\r\n#BPM:300\r\n#GAP:0\r\n#VIDEO:x\r\n: 0 4 0 Lá \r\n- 8\r\nE\r\n";
        let new = edit(&old, "n.mp3");
        assert_eq!(decode(&new), want);
        assert!(std::str::from_utf8(&new).is_err());
        assert_eq!(edit(&new, "n.mp3"), new);
        // Um nome com acento vai na codificação do arquivo; um que não cabe passa tudo para UTF-8.
        let accent = edit(&old, "é.mp3");
        assert_eq!(decode(&accent), want.replace("n.mp3", "é.mp3"));
        assert!(std::str::from_utf8(&accent).is_err());
        let utf8 = edit(&old, "♬.mp3");
        assert!(utf8.starts_with(b"\xEF\xBB\xBF#ARTIST"));
        assert_eq!(decode(&utf8), want.replace("n.mp3", "♬.mp3"));
        // UTF-8 continua com ou sem a marca do começo.
        assert!(edit(song("x").as_bytes(), "♬.mp3").starts_with(b"#ARTIST"));
        let marked = [b"\xEF\xBB\xBF", song("x").as_bytes()].concat();
        assert!(edit(&marked, "n.mp3").starts_with(b"\xEF\xBB\xBF#ARTIST"));
        let audio = edit(b"#AUDIO:a\n#BPM:1\n: 0 1 0 a\n", "n.mp3");
        assert!(decode(&audio).contains("\n#AUDIO:n.mp3\n"));
    }

    #[test]
    fn says_why_a_file_cannot_be_prepared() {
        let d = Folder::new("inbox");
        assert!(folder(&d.0, true).ends_with("To download"));
        std::fs::create_dir(d.0.join("Para baixar")).unwrap();
        let inbox = folder(&d.0, true);
        assert!(inbox.ends_with("Para baixar"));
        std::fs::create_dir(d.0.join("b. Já há")).unwrap();
        for (name, text) in [
            ("a.TXT", song("v=AAAAAAAAAAA")),
            ("b. Já há.txt", song("AAAAAAAAAAA")),
            ("c.txt", song("v=,co=")),
            ("d.txt", "leia".into()),
            ("foto.jpg", String::new()),
        ] {
            std::fs::write(inbox.join(name), text).unwrap();
        }
        let got: Vec<_> = pending(&inbox).into_iter().map(|i| i.video).collect();
        assert_eq!(
            got,
            [
                Ok("AAAAAAAAAAA".to_owned()),
                Err(Refusal::FolderExists),
                Err(Refusal::NoVideo),
                Err(Refusal::NotASong)
            ]
        );
        assert!(pending(&d.0.join("nada")).is_empty());
    }
}
