//! Mostra a pasta de entrada e os modelos do UVR como a tela "Adicionar músicas" os vê. Não baixa nada.
//!
//! `KOQ_DATA=PASTA cargo run --release -p koq-api --example inbox`

use koq_api::api::prepare::{inbox, separation_models};

fn main() {
    let i = inbox(false).expect("entrada");
    println!("pasta: {}", i.folder);
    println!(
        "UVR: {:?} | faltam ferramentas: {} | falta modelo: {} | aviso lido: {}",
        i.uvr, i.tools_missing, i.model_missing, i.notice_seen
    );
    for s in &i.songs {
        println!("  {} - {} | {:?}", s.artist, s.title, s.issue);
    }
    for m in separation_models().expect("modelos") {
        let kind = if m.vr { "VR" } else { "MDX" };
        println!(
            "  modelo {kind} {}{}",
            m.name,
            if m.chosen { " (escolhido)" } else { "" }
        );
    }
}
