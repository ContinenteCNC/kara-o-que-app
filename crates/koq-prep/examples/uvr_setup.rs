//! Mostra a versão do UVR para este computador, baixa a menor (DirectML) em PASTA, confere e apaga. Nunca abre
//! o instalador: `cargo run --release -p koq-prep --example uvr_setup -- PASTA`

use koq_prep::PrepError;
use koq_prep::setup::{Package, Setup, State};
use std::time::Duration;

fn main() {
    let cards = koq_platform::graphics_cards();
    println!("placas: {cards:?}");
    println!("versão: {:?}", Package::suggest(&cards));
    println!("UVR em: {:?}", koq_platform::uvr_folder(None));
    let folder = std::env::args().nth(1).expect("falta a PASTA");
    let folder = std::path::PathBuf::from(folder).join("koq-uvr-teste");
    let setup = Setup::start(Package::DirectMl, vec![folder.clone()], || false);
    loop {
        std::thread::sleep(Duration::from_secs(2));
        match setup.now() {
            State::Ready => {
                println!("baixado e conferido");
                setup.cancel();
            }
            State::Failed(PrepError::Cancelled) => break,
            State::Failed(e) => {
                println!("falhou: {e:?}");
                break;
            }
            other => println!("{other:?}"),
        }
    }
    println!("sobrou a pasta: {}", folder.exists());
}
