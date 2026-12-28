//! Traz para cá as músicas feitas no Kara-o-que Studio em Python. A pasta de lá é só lida.

use crate::project::{Analysis, Audio, Info, Project, Source, Stage, format, free_folder, keep};
use crate::studio::align::Syl;
use crate::studio::criteria::Criteria;
use crate::studio::curve::Curve;
use crate::studio::edit::{Box, Type};
use crate::studio::notes::{Mark, Part, Source as From, Sung};
use crate::studio::review::Options;
use crate::studio::words::Lang;
use crate::work::voice;
use crate::{CreateError, Result};
use koq_core::ultrastar::Song;
use koq_prep::inbox::video_id;
use serde_json::Value;
use std::path::{Path, PathBuf};

/// Uma música pronta do Studio antigo.
#[derive(Clone, Debug, PartialEq)]
pub struct Old {
    pub dir: PathBuf,
    pub title: String,
    pub artist: String,
}

fn json(path: &Path) -> Option<Value> {
    serde_json::from_slice(&std::fs::read(path).ok()?).ok()
}

fn text(v: &Value) -> String {
    v.as_str().unwrap_or_default().to_owned()
}

fn number(v: &Value) -> f64 {
    v.as_f64().unwrap_or(0.0)
}

fn index(v: &Value) -> usize {
    v.as_u64().unwrap_or(0) as usize
}

fn rows(v: &Value) -> &[Value] {
    v.as_array().map_or(&[], Vec::as_slice)
}

/// As prontas de `folder`, por artista e título, menos as que já vieram para alguma de `roots`.
pub fn list(folder: &Path, roots: &[PathBuf]) -> Vec<Old> {
    let here: Vec<String> = crate::project::list(roots)
        .into_iter()
        .filter_map(|p| p.info.from_old)
        .collect();
    let dirs = std::fs::read_dir(folder).into_iter().flatten().flatten();
    let mut all: Vec<Old> = dirs
        .filter(|d| !here.contains(&d.file_name().to_string_lossy().into_owned()))
        .filter_map(|d| {
            let info = json(&d.path().join(".studio/projeto.json"))?;
            (info["stage"] == "pronto").then(|| Old {
                dir: d.path(),
                title: text(&info["title"]),
                artist: text(&info["artist"]),
            })
        })
        .collect();
    all.sort_by_cached_key(|o| (o.artist.to_lowercase(), o.title.to_lowercase()));
    all
}

/// Copia a música, as notas e as correções para `root`. Se ela já tinha sido exportada para lá, fica na mesma pasta.
pub fn bring(old: &Path, root: &Path) -> Result<Project> {
    let aux = old.join(".studio");
    let missing = |what: &str| CreateError::Storage(what.to_owned());
    let info = json(&aux.join("projeto.json")).ok_or_else(|| missing("projeto.json"))?;
    let notes = json(&aux.join("notas.json")).ok_or_else(|| missing("notas.json"))?;
    let name = old
        .file_name()
        .unwrap_or_default()
        .to_string_lossy()
        .into_owned();
    let exported = root.join(&name);
    let dir = if made_by_studio(&exported.join(format!("{name}.txt")))
        && Project::open(&exported).is_err()
    {
        exported
    } else {
        free_folder(root, &name)
    };
    let file = |kind: &str| -> Result<Option<String>> {
        let Some(name) = info["files"][kind].as_str() else {
            return Ok(None);
        };
        let (from, to) = (old.join(name), dir.join(name));
        if !to.is_file() {
            std::fs::copy(from, to)?;
        }
        Ok(Some(name.to_owned()))
    };
    let new = !dir.exists();
    std::fs::create_dir_all(dir.join(crate::project::FOLDER))?;
    let done = (|| {
        let audio = Audio {
            music: file("mp3")?,
            vocals: file("vocal")?,
            instrumental: file("instrumental")?,
        };
        let source = &info["fonte_da_letra"];
        let mut project = Project {
            dir: dir.clone(),
            info: Info {
                format: format(),
                title: text(&info["title"]),
                artist: text(&info["artist"]),
                lang: Lang::from_code(info["lang"].as_str().unwrap_or_default()),
                lang_auto: info["lang_auto"] == true,
                written: text(&info["written"]),
                check_order: info["short"] == true,
                lyrics: text(&info["lyrics"]),
                audio,
                video: info["video"].as_str().and_then(video_id),
                stage: Stage::Ready,
                created: number(&info["created"]) as u64,
                source: source.is_object().then(|| Source {
                    artist: text(&source["artista"]),
                    title: text(&source["titulo"]),
                }),
                voice_lang: info["lang_voz"]["lang"]
                    .as_str()
                    .map(|l| (l.to_owned(), number(&info["lang_voz"]["p"]))),
                choices: choices(&info["choices"], &notes["escolhas"]),
                from_old: Some(name),
                ..Info::default()
            },
        };
        let vocals = project.file(project.info.audio.vocals.as_ref());
        let curve = Curve::read(
            &voice(&vocals.ok_or(CreateError::MissingAudio)?)?,
            &Criteria::default(),
        );
        let analysis = Analysis {
            sung: rows(&notes["silabas"]).iter().map(sung).collect(),
            options: rows(&notes["escolhas"]).iter().map(options).collect(),
        };
        let hand = json(&aux.join("editado.json"));
        let hand: Option<Vec<Box>> = hand.map(|h| rows(&h).iter().map(corrected).collect());
        keep(&project, &analysis, &curve, hand.as_deref())?;
        project.write_txt()?;
        Ok(project)
    })();
    if done.is_err() && new {
        let _ = std::fs::remove_dir_all(&dir);
    }
    done
}

/// Um `.txt` com o mesmo nome pode ser de outra origem (USDB): nesse não se mexe.
fn made_by_studio(txt: &Path) -> bool {
    let song = std::fs::read(txt).ok().and_then(|b| Song::parse(&b).ok());
    song.is_some_and(|s| {
        s.tag("CREATOR")
            .is_some_and(|c| c.starts_with("Kara-o-que Studio"))
    })
}

/// Lá a escolha é uma letra (A, B...) para o número da dúvida, contado do 1.
fn choices(chosen: &Value, options: &Value) -> std::collections::BTreeMap<usize, i32> {
    let options = rows(options);
    let all = chosen.as_object().into_iter().flatten();
    all.filter_map(|(number, letter)| {
        let option = options.get(number.parse::<usize>().ok()?.checked_sub(1)?)?;
        let which = usize::from(letter.as_str()?.bytes().next()?.checked_sub(b'A')?);
        Some((index(&option[0]), option[1][which].as_i64()? as i32))
    })
    .collect()
}

fn options(v: &Value) -> Options {
    Options {
        syllable: index(&v[0]),
        pitches: rows(&v[1]).iter().map(|p| number(p) as i32).collect(),
        repeat: number(&v[2]) as i32,
    }
}

/// `[sílaba, linha, palavra, começo, fim, pedaços, o que reconheceu, melodia, votos]`.
fn sung(v: &Value) -> Sung {
    let parts = rows(&v[5]).iter().map(|p| Part {
        start: number(&p[0]),
        end: number(&p[1]),
        pitch: number(&p[2]),
    });
    let marks = rows(&v[6]).iter();
    Sung {
        syl: Syl {
            text: text(&v[0]),
            line: index(&v[1]),
            word: index(&v[2]),
            start: number(&v[3]),
            vowel: number(&v[3]),
            coda: None,
            score: 1.0,
        },
        end: number(&v[4]),
        parts: parts.collect(),
        source: From::Curve,
        conf: 1.0,
        marks: marks
            .filter_map(|m| Some((number(&m[0]), number(&m[1]), mark(m[2].as_str()?)?)))
            .collect(),
        melody: index(&v[7]),
        voted: index(&v[8]),
        octave: false,
    }
}

fn mark(name: &str) -> Option<Mark> {
    Some(match name {
        "patamar" => Mark::Steady,
        "rampa" => Mark::Ramp,
        "vibrato" => Mark::Vibrato,
        "buraco" => Mark::Gap,
        "fora" => Mark::Outside,
        "entrada" => Mark::SlideIn,
        "saida" => Mark::SlideOut,
        "deslize" => Mark::Slide,
        "melisma" => Mark::Melisma,
        "sem_afinacao" => Mark::NoPitch,
        "fonte" => Mark::Borrowed,
        _ => return None,
    })
}

fn corrected(v: &Value) -> Box {
    Box {
        start: number(&v["t0"]),
        end: number(&v["t1"]),
        pitch: number(&v["p"]) as i32,
        text: text(&v["text"]),
        kind: match v["kind"].as_str() {
            Some("*") => Type::Golden,
            Some("F") => Type::Freestyle,
            Some("R") => Type::Rap,
            _ => Type::Normal,
        },
        word_end: v["sp"] == true,
        line_start: v["br"] == true,
    }
}
