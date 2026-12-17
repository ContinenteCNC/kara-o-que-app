//! `koq`: medições e testes sem abrir a interface.

mod args;
mod audio;

use args::Args;
use std::process::ExitCode;

const USAGE: &str = "uso: koq COMANDO [opções]
  version
  devices                        lista microfones e saídas
  latency  [--seconds N] [--warmup N] [--wav ARQ]
                                 ida e volta: encoste o fone no microfone
  stress   [--minutes 30] [--load N] [--with \"COMANDO\"] [--music ARQ] [--no-monitor] [--monitor-gain 0..1] [--wav ARQ]
                                 motor inteiro com N threads ocupando o processador
  play ARQ [--seconds N]         toca um arquivo
  decode ARQ --wav SAIDA         grava o que foi decodificado, a 48 kHz
  sim      [--minutes 30]        retorno ao vivo em placas simuladas, contra o do Open Karaoke
dispositivos: --in NOME  --out NOME (parte do nome)  --buffer AMOSTRAS (saída)
              --loopback = ouve a própria saída em vez do microfone";

fn run() -> Result<(), String> {
    let mut argv = std::env::args().skip(1);
    let command = argv.next().unwrap_or_default();
    let rest: Vec<String> = argv.collect();
    let args = |own: &[&str]| {
        let device = ["in", "out", "buffer", "loopback"];
        Args::new(rest, &[own, &device].concat())
    };
    match command.as_str() {
        "version" | "--version" => {
            println!("koq {}", koq_core::VERSION);
            Ok(())
        }
        "devices" => audio::list(),
        "latency" => audio::latency(&args(&["seconds", "warmup", "wav"])?),
        "stress" => audio::stress(&args(&[
            "minutes",
            "load",
            "with",
            "music",
            "no-monitor",
            "monitor-gain",
            "wav",
        ])?),
        "play" => audio::play(&args(&["seconds"])?),
        "decode" => audio::decode(&args(&["wav"])?),
        "sim" => audio::sim(&args(&["minutes"])?),
        _ => Err(USAGE.into()),
    }
}

fn main() -> ExitCode {
    match run() {
        Ok(()) => ExitCode::SUCCESS,
        Err(e) => {
            eprintln!("{e}");
            ExitCode::FAILURE
        }
    }
}
