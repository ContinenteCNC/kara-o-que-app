//! Separa uma música como o programa faz, mostrando o andamento:
//! `cargo run --release -p koq-prep --example separate -- MUSICA.mp3 PASTA_DE_SAIDA`
//! Um 3º argumento cancela depois de tantos segundos. Usar `KOQ_DATA` numa pasta temporária.

use koq_prep::uvr::{Model, Uvr};
use std::cell::Cell;
use std::path::Path;
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::time::{Duration, Instant};

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let uvr = Uvr {
        dir: koq_platform::uvr_folder(None).expect("UVR não encontrado"),
        data: koq_store::data_dir(),
    };
    let cancel = Arc::new(AtomicBool::new(false));
    if let Some(after) = args.get(3).and_then(|s| s.parse().ok()) {
        let cancel = cancel.clone();
        std::thread::spawn(move || {
            std::thread::sleep(Duration::from_secs(after));
            cancel.store(true, Relaxed);
        });
    }
    let start = Instant::now();
    let shown = Cell::new(-1.0);
    let progress = |r: koq_prep::Report| {
        let t = start.elapsed().as_secs_f64();
        if t - shown.get() > 3.0 {
            shown.set(t);
            println!(
                "{t:6.1} s  {:?} {:.2?} faltam {:.0?}",
                r.step, r.done, r.left
            );
        }
    };
    let (mix, out) = (Path::new(&args[1]), Path::new(&args[2]));
    let result = uvr.separate(mix, out, &Model::default(), &progress, &cancel);
    println!("{:.1} s  {result:?}", start.elapsed().as_secs_f64());
}
