//! `koq`: medições e testes sem abrir a interface.

fn main() -> std::process::ExitCode {
    match std::env::args().nth(1).as_deref() {
        Some("version" | "--version") => {
            println!("koq {}", koq_core::VERSION);
            std::process::ExitCode::SUCCESS
        }
        _ => {
            eprintln!("uso: koq version");
            std::process::ExitCode::FAILURE
        }
    }
}
