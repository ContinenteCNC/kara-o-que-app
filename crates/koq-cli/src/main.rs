//! `koq`: medições e testes sem abrir a interface.

mod analyze;
mod args;
mod audio;
mod data;

use args::Args;
use std::process::ExitCode;

const USAGE: &str = "uso: koq COMANDO [opções]
  version
  devices                        lista microfones e saídas
  latency  [--seconds N] [--warmup N] [--wav ARQ]
                                 ida e volta: encoste o fone no microfone
  stress   [--minutes 30] [--load N] [--with \"COMANDO\"] [--music ARQ] [--no-monitor] [--monitor-gain 0..1] [--fx [--church]] [--wav ARQ]
                                 motor inteiro com N threads ocupando o processador
  play ARQ [--seconds N]         toca um arquivo
  decode ARQ --wav SAIDA         grava o que foi decodificado, a 48 kHz
  sim      [--minutes 30]        retorno ao vivo em placas simuladas, contra o do Open Karaoke
  song TXT [--csv ARQ] [--chart ARQ]
                                 notas e hash de uma música do UltraStar (--chart: texto do hash)
  curve ARQ [--gate F] [--yin F] [--csv ARQ]
                                 curva de afinação de uma voz
  score TXT --voice ARQ [--tone N] [--delay MS] [--latency MS] [--segments A-B,...]
        [--gate-db N] [--yin F] [--exact-octave] [--tolerance SEMITONS] [--csv ARQ]
        [--summary ARQ]          nota de uma gravação (--summary: resumo que iria ao ranking)
  fx ARQ --wav SAIDA [--gain DB] [--reverb N] [--room sala|palco|igreja] [--comp N]
        [--low N] [--mid N] [--high N] [--no-low-cut]
                                 voz com efeitos
  history [TXT] [--user NOME]    sessões cantadas
  top TXT                        recordes de uma música
  recordings [--user NOME]       gravações, inclusive as do 1.x
  record TXT [--user NOME] [--from S] [--seconds N] [--volume 0..1] [--hardware-ms N]
         [--dir PASTA] [--wav ARQ]
                                 toca a música e grava o microfone
  resave JSON --dir PASTA        abre uma gravação e salva outra igual
  scale PASTA [--scale maior|menor|harmonica|melodica|penta|penta-menor|cromatica|dorico|frigio|lidio|
        mixolidio|locrio] [--tonic 0..11] [--octave N] [--octaves 1|2] [--direction sobe|desce|ambos]
        [--note-ms N] [--gap-ms N] [--rest-ms N] [--repeats N] [--sound piano|sintetizado]
                                 escala de treino (.txt e .flac) numa pasta
dados: --data PASTA (padrão: %APPDATA%\\Kara-o-que)
dispositivos: --in NOME  --out NOME (parte do nome)  --buffer AMOSTRAS (saída)
modo de som: --sound exclusive|asio  --block MS ou AMOSTRAS  --driver NOME (ASIO)
              --loopback = ouve a própria saída em vez do microfone";

fn run() -> Result<(), String> {
    let mut argv = std::env::args().skip(1);
    let command = argv.next().unwrap_or_default();
    let rest: Vec<String> = argv.collect();
    let args = |own: &[&str]| {
        let device = [
            "in", "out", "buffer", "loopback", "sound", "block", "driver",
        ];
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
            "fx",
            "church",
            "monitor-gain",
            "wav",
        ])?),
        "play" => audio::play(&args(&["seconds"])?),
        "decode" => audio::decode(&args(&["wav"])?),
        "sim" => audio::sim(&args(&["minutes"])?),
        "song" => analyze::song(&args(&["csv", "chart"])?),
        "curve" => analyze::curve(&args(&["gate", "yin", "csv"])?),
        "score" => analyze::score(&args(&[
            "voice",
            "tone",
            "delay",
            "latency",
            "segments",
            "gate-db",
            "yin",
            "exact-octave",
            "tolerance",
            "csv",
            "summary",
        ])?),
        "fx" => analyze::effects(&args(&[
            "wav",
            "gain",
            "reverb",
            "room",
            "comp",
            "low",
            "mid",
            "high",
            "no-low-cut",
        ])?),
        "history" => data::history(&args(&["user", "data"])?),
        "top" => data::top(&args(&["data"])?),
        "recordings" => data::list(&args(&["user", "data"])?),
        "record" => data::record(&args(&[
            "user",
            "from",
            "seconds",
            "volume",
            "hardware-ms",
            "dir",
            "wav",
            "data",
        ])?),
        "resave" => data::resave(&args(&["dir"])?),
        "scale" => analyze::scale(&args(&[
            "scale",
            "tonic",
            "octave",
            "octaves",
            "direction",
            "note-ms",
            "gap-ms",
            "rest-ms",
            "repeats",
            "sound",
        ])?),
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
