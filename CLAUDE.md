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

## Comandos
- `cargo test --workspace`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo fmt --all`
- Depois de mudar `crates/koq-api/src/api`: `flutter_rust_bridge_codegen generate` em `app/`.
- `flutter test` e `flutter build windows` em `app/`.
