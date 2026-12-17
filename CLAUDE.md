# Kara-o-que? (Rust + Flutter)

Reescrita do karaokê em Python (ContinenteCNC/Kara-oque, na máquina do Bruno em `../karaoke-project`).
Plano aprovado, com etapas e critérios de pronto: https://claude.ai/artifact/23ZJUdsoo5r5J2NJebB5Po
O Python segue sendo o programa de uso até a etapa 7. As decisões já medidas estão no CLAUDE.md dele.

O dono é engenheiro mecânico (entende sinais, não teoria musical). Responda em português.

## Estrutura
- `crates/koq-core`: UltraStar, YIN, pontuação, efeitos de voz. Só números entram e saem.
- `crates/koq-audio`: motor de áudio, gravação, latência. `koq-media`: decodificação, LUFS, tom.
- `crates/koq-store`: SQLite, config.json, importação do 1.x. `koq-prep`: baixar e separar músicas.
- `crates/koq-platform`: o que muda por sistema, atrás de traits; só de PC = feature `desktop`.
- `crates/koq-api`: única crate que o Flutter enxerga (flutter_rust_bridge 2.13.0).
- `crates/koq-cli`: comando `koq`, para medir em hardware sem interface.
- `app/`: Flutter. `scripts/setup.ps1`: monta o ambiente.

## Regras
- **Nenhuma música no repositório**, nem `.txt` do UltraStar nem áudio. O repositório é público. Testes
  usam arquivos sintéticos. O `.gitignore` barra essas extensões: não usar `git add -f`.
- Commits com o e-mail noreply do GitHub (já configurado neste clone).
- **koq-core sem E/S**: nada de arquivo, dispositivo, rede ou relógio, e nenhuma dependência de outra crate.
- **Dependências só para baixo**: koq-api usa as outras; nenhuma usa koq-api. O Flutter nunca vê cpal,
  SQLite nem caminhos do Windows.
- **Callbacks de áudio**: sem alocar, sem trava, sem arquivo, sem log, sem chamar o Dart. Parâmetros por
  atômicos, comandos por fila sem trava. O tamanho do bloco é lido em cada chamada, nunca suposto.
- A interface recebe retratos (até 60/s), não fluxo de áudio.
- O Rust devolve códigos (enum), não frases; o texto em português ou inglês é escolhido no Flutter.
- **Cada mudança sobe a versão** em `Cargo.toml`, `app/pubspec.yaml` e no topo do `CHANGELOG.md`
  (`crates/koq-cli/tests/version_sync.rs` falha se diferirem).
- Medir antes de propor heurística; a mesma entrada deve dar o resultado do Python, ou melhor, medido.
- Código copiado do Open Karaoke (MIT) leva aviso em `THIRD_PARTY.md`. Não copiar código GPL.

## Áudio: decisões e medidas (2026-12-16)
- Dois streams do cpal. O ponto da música de cada amostra do microfone vem dos instantes que o WASAPI
  informa (`clock.rs`), não da contagem de blocos. Só o atraso fora do Windows (conversores, ar, rádio)
  precisa ser medido, e ele não muda com o tamanho do buffer.
- `koq latency` mostra esse atraso e a ida e volta total. O total NÃO é comparável direto com os
  68-69 ms do Python: o PortAudio usa outros buffers. Comparar o alinhamento de uma gravação nos dois.
- O cpal não pede MMCSS por padrão, e a feature `realtime` pede só "Audio"; `koq-platform` pede "Pro Audio".
- O cpal não avisa underrun da saída no WASAPI. Regra nossa: pediram o buffer inteiro de novo = esvaziou.
- Retorno ao vivo: correção de até ±0,2% (o plano dizia 0,1%, que só empata com relógios a 1000 ppm).
- `--loopback` ouve a própria saída: `koq stress --loopback` confere amostra por amostra o que tocou.
- 30 min na S/PDIF do PC do Bruno com `--loopback`, 8 threads de carga e 21 separações de voz na placa de
  vídeo: zero falhas, 86,4 milhões de amostras conferidas iguais, retorno estável em 13 ms de folga.
  Maior intervalo entre chamadas 16,2 ms (normal 10).
- SYNCO G2 PRO -> line-out (2026-12-16): ida e volta 66,6 ms estável; 30 min com 8 threads: no carregador e
  com retorno ao vivo, música 0 falhas mas 5 saltos do mic avisados pelo Windows e 3 faltas no retorno;
  só na bateria, 0 falhas em 3 testes de 30 min (com carga; sem carga; com carga e retorno a 10%, folga
  sempre em 13 ms). Causa muito provável: o carregador. Testar o SYNCO sempre fora dele. Escuta de 3 min sem estalo nem picote. Bruno: latência fica para depois, o
  SYNCO é só para testes; testes de escuta com Silverchair, não Linkin Park (alto demais).
- Open Karaoke, simulado com as chamadas tremendo só ±0,2 ms e blocos de 480: ~2000 estalos em 30 min,
  em rajadas, quando as chamadas do mic e da saída coincidem. O nosso: zero. Falta ouvir no PC real.
- mp3: symphonia bate com o ffmpeg (até 1 amostra, 16 arquivos). O pygame do Python NÃO: começa
  47-51 ms atrasado (não corta o silêncio do codificador) e, quando o mp3 é 44,1 kHz e a placa 48 kHz,
  adianta ~0,5 ms por segundo (~110 ms em 220 s; confirmado com mp3 sintético). Importa na etapa 2
  (nota, #GAP) e na 3 (gravações antigas foram alinhadas com a música do pygame).

## Comandos
- `cargo run --release -p koq-cli -- devices` (e `latency`, `stress`, `play`, `decode`, `sim`)
- `cargo test --workspace`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo fmt --all`
- Depois de mudar `crates/koq-api/src/api`: `flutter_rust_bridge_codegen generate` em `app/`.
- `flutter test` e `flutter build windows` em `app/`.
