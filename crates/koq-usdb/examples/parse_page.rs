//! Lê uma página da lista guardada em `usdb-paginas` e mostra o que o programa entendeu (sem rede).
fn main() {
    let path = std::env::args().nth(1).expect("caminho da página");
    let html = koq_usdb::site::decode_body(&std::fs::read(path).expect("ler"));
    if html.contains("timeform") {
        println!("espera: {:?} s", koq_usdb::site::wait_seconds(&html));
        return;
    }
    match koq_usdb::site::parse_list(&html) {
        Ok(hits) => {
            for h in &hits {
                println!(
                    "{} | {} | {} | {}",
                    h.id,
                    h.artist,
                    h.title,
                    h.extra.join(" · ")
                );
            }
            println!("{} músicas", hits.len());
        }
        Err(e) => println!("erro: {e}"),
    }
}
