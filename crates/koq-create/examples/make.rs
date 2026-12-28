//! Refaz uma música do Studio antigo do começo, para comparar: `cargo run --release -p koq-create --example make --
//! DADOS ANTIGA DESTINO [ouvir]`. `DADOS` tem a pasta `modelos`; `DESTINO` é uma pasta vazia.

use koq_create::project::{New, Project};
use koq_create::studio::criteria::Criteria;
use koq_create::studio::edit::Box;
use koq_create::work::{Queue, Setting, Task};
use koq_create::{old, project};
use std::path::PathBuf;
use std::time::{Duration, Instant};

fn main() {
    let args: Vec<PathBuf> = std::env::args_os().skip(1).map(PathBuf::from).collect();
    let [data, from, root, listen @ ..] = &args[..] else {
        panic!("DADOS ANTIGA DESTINO [ouvir]")
    };
    let started = Instant::now();
    let theirs = old::bring(from, root).unwrap();
    println!(
        "trouxe em {:.1?}: {}",
        started.elapsed(),
        theirs.txt().display()
    );
    let there = theirs.program(&theirs.analysis().unwrap());
    let i = &theirs.info;
    let new = New {
        title: i.title.clone(),
        artist: i.artist.clone(),
        lyrics: if listen.is_empty() {
            &i.lyrics
        } else {
            &i.written
        }
        .clone(),
        vocals: theirs.file(i.audio.vocals.as_ref()),
        ..New::default()
    };
    let ours = Project::create(root, new).unwrap();
    let data = data.clone();
    let queue = Queue::new(move || {
        Ok(Setting {
            data: data.clone(),
            uvr: None,
            separation: koq_prep::uvr::Model::default(),
            cookies: koq_prep::tools::Cookies::Off,
            criteria: Criteria::default(),
            busy: || false,
        })
    });
    let run = |task| {
        let started = Instant::now();
        queue.add(&ours.dir, task).unwrap();
        let mut last = None;
        while queue.running() {
            let now = queue.now(&ours.dir).map(|n| n.doing);
            if now != last {
                println!("  {:.1?} {now:?}", started.elapsed());
                last = now;
            }
            std::thread::sleep(Duration::from_millis(50));
        }
        println!(
            "{task:?}: {:.1?}, falha {:?}",
            started.elapsed(),
            queue.failure(&ours.dir)
        );
    };
    if !listen.is_empty() {
        run(Task::Listen);
        let p = Project::open(&ours.dir).unwrap();
        println!("  letra igual: {}", p.info.lyrics == i.lyrics);
    }
    run(Task::Analyse);
    let p = Project::open(&ours.dir).unwrap();
    let here = p.program(&p.analysis().unwrap());
    let near = |a: &Box, b: &Box| (a.start - b.start).abs() < 0.03 && (a.end - b.end).abs() < 0.03;
    let found = here
        .iter()
        .filter(|a| there.iter().any(|b| near(a, b) && a.pitch == b.pitch))
        .count();
    println!(
        "caixas {} x {}, iguais {found}; idioma {:?}, voz {:?}; na lista {}",
        here.len(),
        there.len(),
        p.info.lang,
        p.info.voice_lang,
        project::list(std::slice::from_ref(root)).len()
    );
}
