# Kara-o-que? (Rust + Flutter)

Reescrita do karaokê em Python (ContinenteCNC/Kara-oque, na máquina do dono em `../karaoke-project`).
Plano aprovado, com etapas e critérios de pronto: https://claude.ai/artifact/23ZJUdsoo5r5J2NJebB5Po
O Python segue sendo o programa de uso até a etapa 7. As decisões já medidas estão no CLAUDE.md dele.

O dono é engenheiro mecânico (entende sinais, não teoria musical). Responda em português.

## Estrutura
- `crates/koq-core`: UltraStar, SwiftF0, YIN, pontuação, efeitos de voz. Só números entram e saem.
- `crates/koq-audio`: motor de áudio, gravação, latência. `koq-media`: decodificação, LUFS, tom.
- `crates/koq-store`: SQLite, config.json, gravações. `koq-prep`: baixar e separar músicas.
- `crates/koq-studio`: a análise que faz o `.txt` (só números). `koq-hear`: as redes que ouvem a voz (ONNX Runtime).
  `koq-create`: projetos e fila. Telas em `app/lib/screens/create*.dart`, `criteria.dart` e `editor*.dart`.
- `crates/koq-usdb`: conta, busca e download do `.txt` no USDB. Todo o HTML do site em `site.rs` ([S] = a confirmar).
  Na main desde a 0.14.0 (decisão do Bruno, por conta e risco dele, enquanto espera a autorização do pessoal do
  USDB). Testes só com `tests/fixtures`; o site de verdade só pelo programa, com a espera e o ritmo de `pace.rs`.
- `crates/koq-platform`: o que muda por sistema, atrás de traits; só de PC = feature `desktop`.
- `crates/koq-api`: única crate que o Flutter enxerga (flutter_rust_bridge 2.13.0).
- `crates/koq-cli`: comando `koq`, para medir em hardware sem interface.
- `app/`: Flutter. `scripts/setup.ps1`: monta o ambiente.

## Regras
- **Nenhuma música no repositório**, nem `.txt` do UltraStar nem áudio. O repositório é público. Testes
  usam arquivos sintéticos. O `.gitignore` barra essas extensões: não usar `git add -f`.
- Commits com o e-mail noreply do GitHub (já configurado neste clone).
- **koq-core sem E/S**: nada de arquivo, dispositivo, rede ou relógio, e nenhuma dependência de outra crate nossa
  (de fora, só `realfft`).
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
- 30 min na S/PDIF do PC de teste com `--loopback`, 8 threads de carga e 21 separações de voz na placa de
  vídeo: zero falhas, 86,4 milhões de amostras conferidas iguais, retorno estável em 13 ms de folga.
  Maior intervalo entre chamadas 16,2 ms (normal 10).
- SYNCO G2 PRO -> line-out (2026-12-16): ida e volta 66,6 ms estável; 30 min com 8 threads: no carregador e
  com retorno ao vivo, música 0 falhas mas 5 saltos do mic avisados pelo Windows e 3 faltas no retorno;
  só na bateria, 0 falhas em 3 testes de 30 min (com carga; sem carga; com carga e retorno a 10%, folga
  sempre em 13 ms). Causa muito provável: o carregador. Testar o SYNCO sempre fora dele. Escuta de 3 min sem estalo nem picote. Dono: latência fica para depois, o
  SYNCO é só para testes; testes de escuta com Silverchair, não Linkin Park (alto demais).
- Open Karaoke, simulado com as chamadas tremendo só ±0,2 ms e blocos de 480: ~2000 estalos em 30 min,
  em rajadas, quando as chamadas do mic e da saída coincidem. O nosso: zero. Falta ouvir no PC real.
- mp3: symphonia bate com o ffmpeg (até 1 amostra, 16 arquivos). O pygame do Python NÃO: começa
  47-51 ms atrasado (não corta o silêncio do codificador) e, quando o mp3 é 44,1 kHz e a placa 48 kHz,
  adianta ~0,5 ms por segundo (~110 ms em 220 s; confirmado com mp3 sintético). Importa na etapa 2
  (nota, #GAP) e na 3 (gravações antigas foram alinhadas com a música do pygame).

## Núcleo: decisões e medidas (2026-12-17)
- `python scripts/compare_python.py ../karaoke-project` (antes, `cargo build --release -p koq-cli`; `--quick` =
  3 gravações): rodar ao mexer no koq-core. Só lê as gravações. Resultado na 0.3.0: 22 `.txt` iguais; nas 13
  gravações, 100% dos pontos da curva (maior diferença 0,000001 semitom) e a mesma nota; efeitos -125 dB ou menos.
- Vocal original em mp3, cada programa com o seu decodificador, a 48 kHz: 99,94-99,97% da curva igual (2 músicas).
  O Python analisa na taxa do mixer: comparar sempre na mesma taxa (a 44,1 kHz o passo da curva é outro).
- Analisar 3 min de voz: 0,8 s (Python 4 s). Bloco de 512 dos efeitos: 0,25 ms em média, pior 5,8 ms numa
  thread comum (tem 10,7 ms).
- A nota recalculada fica a até 5% da salva ao vivo (outros instantes de quadro), menos numa gravação com a saída
  no SYNCO (1066 contra 1190), que bate se a voz for adiantada ~35 ms. Causa não confirmada.
- No JSON do Python, `segments` é [posição, DURAÇÃO], em amostras.
- O reverb usa o mesmo ruído do numpy (PCG64, semente 7), para soar igual: não trocar o gerador.
- Ajustes dos efeitos: `Update::new` (lento) fora da thread de áudio, `VoiceFx::apply` nela, e o `Retired` volta
  para ser liberado fora.

## Dados: decisões e medidas (2026-12-17)
- Pasta de dados `%APPDATA%\Kara-o-que` (`KOQ_DATA` troca; testes DEVEM usar, ou `--data`). A do 1.x é só lida.
- Gravações do 1.x ficam onde estão (`recordings.old_dirs` no config.json), sem copiar (disco C quase cheio). As
  novas vão para `recordings.dir` (padrão: ver "Pasta Documentos"), e o limite de espaço só vale para elas.
- FLAC das gravações: no máximo 48 kHz. O flacenc 0.5.1 declara o último bloco como o menor do arquivo, e o symphonia
  0.6.1 não abre; `flac.rs` corrige o cabeçalho.
- No JSON, o nosso `segments` soma a latência informada, como o 1.x: no FLAC a voz está `latency_applied_samples` antes.

## Comandos
- `cargo run --release -p koq-cli -- devices` (e `latency`, `stress`, `play`, `decode`, `sim`, `song`, `curve`, `score`, `fx`, `history`, `top`,
  `recordings`, `record`, `resave`)
- `cargo test --workspace`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo fmt --all`
- Depois de mudar `crates/koq-api/src/api`: `flutter_rust_bridge_codegen generate` em `app/`.
- `flutter test` e `flutter build windows` em `app/`.

## Cantar e interface: decisões e medidas (2026-12-17)
- Uma thread (`koq-api/src/stage.rs`) é dona do áudio, da gravação e da análise; o Flutter pede um retrato por
  quadro (`Stage.frame`, síncrono; o mais lento levou 2 ms). Banco e configurações abrem uma vez (`data.rs`).
- Nota ao vivo conferida sem microfone: `cargo run --release -p koq-api --example sing -- MUSICA.txt --voice VOZ.flac
  --output "S/PDIF"` toca a voz gravada e ouve a própria saída. Duas gravações inteiras: 6233 (salva pelo Python
  6234, `koq score` 6220) e 5280 (5312 e 5293). Usar `KOQ_DATA` numa pasta temporária.
- `mic.delay_ms` é o atraso TOTAL, como no 1.x: descontamos o que o Windows informa e o resto vira `hardware_s`.
- A caixa da nota tem a altura da faixa de acerto (2 x TOLERANCE, `SongView.tolerance`): curva dentro da caixa é acerto.
- `StageScale` desenha tudo num palco de 1280x760 e amplia para a janela.
- Textos em `app/lib/l10n/app_pt.arb` e `app_en.arb` (sempre nos dois), usados como `tr.chave` (`texts.dart`);
  `flutter gen-l10n` refaz os `texts*.dart`. Nada de texto visível direto nas telas.
- Erros do Rust: `AppError { problem, detail }`. Enum com dados exigiria o pacote freezed.
- Testes da interface usam `RustLib.initMock` e carregam as fontes de verdade (sem elas nada cabe). Depois de mexer
  em `crates/koq-api/src/api`, rodar `flutter_rust_bridge_codegen generate` em `app/`.
- Fontes Sora e Inter em `app/assets/fonts`, com a licença OFL ao lado (`.md`, porque `.txt` é proibido aqui).

## Paridade (etapa 5): decisões e medidas (2026-12-17)
- Gravações: `koq-audio/playback.rs` (só saída; o mesmo `Mixer` toca e exporta) e `koq-api/playback.rs`. Efeitos e ganho
  só ao ouvir, nunca no FLAC, como no 1.x. O original nunca é exportado.
- Tom: `rubberband.exe` do UVR chamado por fora (a biblioteca é GPL). Cache em `cache/tone` (2 GB), separado do 1.x.
  Medido em 198 s de música: 42 s para preparar, 0 ms de atraso na voz original.
- Volume igual: LUFS do instrumental no tom original, -18 LUFS, +10/-24 dB. Mesma medida do Python (-9,50).
- `data()` é uma trava simples: chamar outra função que a usa com ela na mão congela o programa (aconteceu com
  `can_change_tone` dentro de `view`). `examples/listen.rs` passa por esse caminho com dados de verdade.
- Dispositivos: `koq-platform/devices.rs` lê a lista do Windows 2 vezes por segundo e soma 1 em `devices_revision`.
  `Stage.reconnect` reabre os MESMOS aparelhos e exige a mesma taxa. Só testado sem desligar nada de verdade.
- Tela cheia por Win32 (`koq-platform/window.rs`), sem plugin: plugin do Flutter no Windows exige o Modo Desenvolvedor.
- Enums e structs privados do Rust com nome igual ao de um da API confundem o gerador da ponte; `Switch` e `on` também
  colidem com o Dart.
- 0.6.1: curva original, forma de onda em camadas e diagnóstico faltaram na 0.6.0 e o dono sentiu falta: antes de dizer
  que há paridade, conferir tecla por tecla do 1.x.
- A caixa da nota tem exatamente a faixa de acerto (2 x tolerância). No 1.x ela tem pouco menos de 1 semitom e o acerto
  (±0,75) passa da borda. Até a 0.8.3 a tolerância era a mesma nos dois; desde a 0.8.4 o novo usa ±0,5.
- Nível do microfone e detecção, medido em 4 gravações de Miss You Love. Com bom nível (mediana -18 a -31 dB), baixar o
  volume mínimo de -50 para -60 dB ou dar +12 dB muda a nota em até 2 pontos: os quadros fracos também não são
  periódicos. Com o SYNCO em 0 dB (mediana -46, pico -21) o volume mínimo barrou 20% do tempo das notas, e -60 dB ou
  +12 dB dão 240 pontos a mais. Com o SYNCO em 15 dB a gravação estourou. Compressão não soma nada além do ganho
  (de -42 a +4 pontos sozinha). Efeitos ficam só na escuta; a detecção usa a voz limpa.
- O programa usa o canal 0 do microfone; o 1.x recebia a média dos dois canais, 6 dB mais baixa.

## Preparo de músicas (etapa 6): decisões e medidas (2026-12-17)
- `koq-prep`: `inbox` (lê a entrada), `tools` (yt-dlp e Deno em `tools/`, mesmos argumentos do 1.x), `uvr` (modelo,
  `list-models`, linha de comando), `live` (canal do processo filho do UVR: `--uvr6-child-job`, pipe nomeado com o
  aperto de mão do `multiprocessing` do Python 3.12 e mensagens em pickle), `batch` (thread; trabalho em
  `Para baixar/.kara-o-que-*`, apagado no fim e ao começar). A interface lê `prep_status` 4 vezes por segundo.
- Dados próprios do UVR em `<dados>/uvr` (`--user-data-dir`): não mexe nas configurações dele. Velocidade em
  `cache/uvr_speed.json`, separado do 1.x.
- Medido 2026-12-17 (RTX 2060, Miss You Love, 4 min): 137 s com o Kim (40 s carregando o modelo); voz e instrumental
  idênticos byte a byte aos que o 1.x fez. Cancelar no meio: para em menos de 1 s, sem UVR_CLI sobrando.
- `examples/separate.rs` separa um mp3 de verdade (usar `KOQ_DATA` temporário). Testes do download nunca baixam música:
  o yt-dlp foi conferido só com `--simulate`. Baixar de verdade fica para o dono.
- ONNX (separar sem o UVR) ficou para depois, como opção (decisão 4 do plano).
- Conta do YouTube (pedido do dono 2026-12-20, "Poly" do Nirvana tinha restrição de idade): `youtube.cookies` =
  navegador de `koq_prep::tools::BROWSERS` ou `"file"` (+ `youtube.cookies_file`), padrão desligado. O yt-dlp recebe
  `--cookies-from-browser` ou `--cookies` só ao baixar; o arquivo vai como CÓPIA na pasta de trabalho (o yt-dlp reescreve
  o arquivo no fim). O programa nunca guarda nem envia cookies. Aviso ao ligar (Cancelar é o padrão). Falhas lidas da
  saída do yt-dlp (`tools::why`): restrição de idade (`AgeRestricted`, com ou sem conta) e cookies não lidos
  (`CookiesFailed`), sem atualizar o yt-dlp e repetir. Chrome/Edge no Windows (127+) cifram os cookies para o próprio
  navegador (app-bound encryption) e o yt-dlp quase nunca lê: a tela recomenda Firefox ou arquivo. Só testado com
  mensagens copiadas do yt-dlp, sem baixar de verdade.

## Instalador (etapa 7): decisões (2026-12-18)
- `installer\build.ps1` -> `dist\Kara-o-que-Setup.exe` (fora do git). AppId próprio (nunca mudar), outro programa que o
  Karaokê 1.x: os dois podem ficar instalados. Por usuário, sem administrador, em %LOCALAPPDATA%\Programs\Kara-o-que.
- Idiomas do instalador = os do programa (pt, en). Ele grava `%APPDATA%\Kara-o-que\idioma-instalador.txt`; `startup()`
  usa esse idioma enquanto `ui.lang` não existir.
- Página do UVR copiada do 1.x (mesmas versões e SHA-256 da 6.0.2). Sem aviso de "UVR pendente" ao abrir: Adicionar
  músicas já leva ao site do UVR.
- Runtime do Visual C++ (msvcp140, vcruntime140, vcruntime140_1) instalado ao lado do .exe pelo CMake
  (InstallRequiredSystemLibraries); o build.ps1 confere.
- Importação do 1.x REMOVIDA na 0.8.11 (DECIDIDO pelo dono 2026-12-18): só ele usou o Python e já importou no PC; no
  notebook ele só copia as músicas e aceita perder o histórico. As gravações antigas continuam abrindo
  (`recordings.old_dirs`).
- Tolerância de acerto ±0,5 desde a 0.8.4 (pedido do dono, em teste; era ±0,75, valor sem origem registrada). Medido
  nas 4 Miss You Love inteiras: ±0,5 dá ~17% menos nota que ±0,75, e ±1,0 ~10% mais. Placares antigos são de ±0,75.

## Retorno ao vivo (etapa 8, 0.9.0)
- `monitor.on` (padrão false) e `monitor.gain_db` (-20..20) no config.json. Efeitos ao vivo = os de Voz e efeitos
  (`fx.*`) quando `fx.on`; nível típico fixo de -26 dB para o compressor (o plano previa medir por cantor: pendente).
- `LiveFx` (koq-audio/monitor.rs) roda na callback do MICROFONE em blocos de 128 (`LIVE_BLOCK`), antes da fila do
  retorno; troca por `MonitorControl::set_fx`, criado fora da thread de áudio e liberado fora.
- Simulado (koq sim, 30 cenários): 0 falhas, 0 estalos, atraso interno igual ao sem efeitos (8-13 ms). Medido o custo:
  0,23 ms por bloco de 128 (9%), pior 1,1 ms.
- Teste em laço (`--loopback`) nunca liga o retorno.

## Idiomas e aviso do UVR (0.10.0)
- 10 idiomas (`app/lib/l10n/app_*.arb`, lista em `app/lib/texts.dart` `languages`); o pt é o modelo. Texto novo vai
  nos 10. Idioma novo: .arb, `languages`, e [Languages]/[CustomMessages] do `installer/kara-o-que.iss`.
- `uvr-pendente.txt` em DATA_DIR: escrito pelo Setup quando o UVR não instalou; `startup().uvr_reminder` o lê e o apaga
  quando o UVR aparece; `forget_uvr_reminder()` = "Não lembrar mais".


## Placar e ranking online (0.11.0-0.11.1, branch `ranking`)
- Plano aprovado pelo dono em 2026-12-18: (1) hash e resumo no núcleo; (2) placar local por música, offline;
  (3) Supabase em São Paulo, email e senha com nome de usuário público, RLS e validação; (4) login opcional no
  Flutter, cantor local ligado à conta, fila de envio; (5) denunciar, excluir conta (LGPD), página de privacidade;
  (6) GitHub Actions diário para o projeto não pausar. Conta opcional; offline é o padrão; o placar mostra só o
  nome de usuário, nunca o email; a nota segue a conta de hoje (±0,5). Android fora por enquanto.
- `koq_core::summary::song_hash`: SHA-256 de `chart(song)` (texto `koq-song 1`, BPM e uma linha `N|G começo duração
  altura` por nota que pontua, começo contado da primeira). Letra, `#GAP`, quebras e F/R/G ficam fora. Mudar o texto
  = subir `HASH_VERSION`. SHA-256 próprio em `koq-core/sha256.rs` (o núcleo não usa crates de fora); o Postgres
  calcula o mesmo com `sha256(convert_to(texto, 'UTF8'))`.
- `Summary` (núcleo) e `koq_store::summary::to_json` (JSON `v:1`, ~4 KB em 300 notas): nota, precisão, cobertura,
  douradas, tom, regras (oitava, tolerância), tempo da sessão e, por nota, [acerto 0-1, voz menos nota]. O tempo vem do
  `Instant` do koq-api. `Summary::check` faz as contas que o servidor vai fazer: hash, regra ±0,5, nota recontada a até
  10 pontos, e o tempo não pode ser menor que o trecho cantado.
- Colunas novas `sessions.song_hash` e `sessions.summary`, sem subir a versão do banco (continua 1): a 0.10 da main
  abre o mesmo banco e ignora as colunas, então dá para alternar entre o branch e a main. Placar (`top`, `best`, `leaders`) por hash; sessão antiga sem
  hash vale pelo arquivo, e `fill_song_hashes` (chamada ao listar a Biblioteca) liga cada uma ao hash que o arquivo tem
  hoje. Sessões salvas pela 0.10 depois disso ficam sem hash até a próxima abertura da Biblioteca.
- Dificuldade não existe no programa: o placar é só por música.
- Supabase (etapa 3): projeto `kara-o-que`, região São Paulo, criado pelo dono em 2026-12-18 com "expor tabelas
  novas automaticamente" DESLIGADO: toda tabela ou função nova precisa de `grant` explícito. SQL em
  `supabase/migrations/` (aplicado colando no SQL Editor do painel; pode rodar de novo). Testes num Postgres comum:
  `sh supabase/tests/run.sh` (o `supabase_stub.sql` imita auth.users, auth.uid() e os papéis).
- Nenhuma tabela aceita escrita direta: só `submit_score` (com login), que repete `Summary::check` em SQL
  (`check_summary`) e guarda a música (`songs.chart`) no primeiro envio, depois de conferir o SHA-256. Leitura pública
  só por `top(hash)` (nome de usuário, nota, tom, data). Perfil nasce de um gatilho em auth.users com o `username`
  dos metadados do cadastro. Apagar o usuário apaga perfil e notas (cascade).
- Login e fila (etapa 4): pacote `supabase` (Dart puro), NÃO o `supabase_flutter`, que traz plugins (exigiriam o Modo
  Desenvolvedor no Windows). `app/lib/online.dart` (conta, `flush`, `top`) e `screens/online.dart` (categoria de
  Configurações). Login guardado em `<dados>/conta-online.json` pelo Rust (`saved_login`/`save_login`). Endereço e chave
  publicável no `online.dart` (públicos; trocam com `--dart-define=KOQ_SUPABASE_URL=...`).
- Banco local: `users.account`/`account_name` (uma conta = um cantor) e `sessions.upload` (`pending`, `sent`, `refused`) +
  `upload_note` (id no servidor ou o `hint` da recusa). Entra na fila só sessão completa, no placar, sem pulos, com 80% ou
  mais e que passa em `Summary::check`, de cantor com conta. Sem rede ou com limite de envios, a fila espera; recusa do
  servidor tira da fila. Notas de antes de ligar a conta não são enviadas.
- 0.11.1 (pedido do dono): envio ESCOLHIDO por padrão. `Session::can_upload` (completa, no placar, sem pulos, >= 80%,
  conta de hoje, com hash e resumo) + cantor ligado = `UploadStatus::Ready`; "Enviar ao ranking online" (tecla O) no
  resultado e no Placar > Histórico chama `send_session` (confere música e resumo e põe na fila) e depois `flush`.
  `online.auto_send` (Toggle::AutoUpload, padrão false) faz a sessão entrar na fila ao ser salva, como na 0.11.0.
  `Stage.save` devolve `Saved { removed, session, upload }`.
- Email de confirmação: `emailRedirectTo` = `confirmedPage` (PRIVACY.md na main do GitHub; só existe depois do merge).
  O Supabase só aceita o endereço se estiver em URL Configuration (Site URL e Redirect URLs). Modelo do email em
  `supabase/email/confirm-signup.html`, idioma por `user_metadata.lang` (o cadastro manda `tr.localeName`). SMTP próprio
  (Brevo) passo a passo em `supabase/EMAIL.md`; a chave SMTP fica só no painel. O fluxo é `implicit`: o link volta com
  os tokens no `#` do endereço (fica no navegador; o GitHub não recebe).
- Imagens do README (`docs/img`): `KOQ_SHOTS=1 flutter test test/app_test.dart --plain-name "imagens do README"
  --update-goldens` em `app/`, com a música sintética dos testes (nenhuma música de verdade). Sem `KOQ_SHOTS` o teste
  é pulado. Tutorial dos READMEs: mesmo comando com --plain-name "tutorial do
  README" (`docs/img/tutorial`, pt) e com `KOQ_SHOTS_LANG=en` (`docs/img/tutorial-en`, usado por todas as outras
  línguas; ~4 MB por língua, por isso não há imagens por língua); dados de demonstração, conferir cada imagem antes de
  subir. READMEs em pt (README.md), en, de, es, fr, it, nl, pl, ru, uk: manter juntos (`README.<lang>.md`).

## Andamento (0.12.0, pedido do dono 2026-12-21)
- `rubberband -p TOM -t 100/ANDAMENTO` numa passada só (`koq_media::tone::shift`). Cache: `<chave>_<tom>.flac` no
  andamento original (mesmo nome de antes) e `<chave>_<tom>_a<andamento>.flac` fora dele. 50 a 150%, passo 5
  (`tone::clamp_speed`). Conferido com o rubberband 3.3 do Ubuntu: 440 Hz, -2 semitons a 80% = 392 Hz e duração 1,25x
  exata; o teste `changes_tone_and_tempo_together` só roda com um `rubberband` no PATH.
- `Song::retime(%)` divide os segundos das notas; beats, BPM e hash ficam. No `stage.rs`, `Opened.song` é o arquivo
  (hash, resumo) e `Opened.timed` (troca no `change_tone`) tem a música nos segundos do andamento, a duração e as
  formas de onda. A curva original usa `hop_s * 100 / andamento`.
- DECIDIDO pelo dono (0.12.1, 2026-12-21): placar (local e online) só no tom 0 e andamento 100. Outro tom ou andamento
  = só no histórico, inclusive as sessões antigas: o filtro está em `COUNTS`, `counts_online` e `pending_uploads` (o
  `ranked` salvo continua sendo a escolha da pessoa). `Outcome.changed` avisa no resultado. No Supabase,
  `*_original_only.sql` marca `hidden` nas notas com tom e uma restrição recusa novas. O resumo continua `v:1`, sem
  andamento (nunca é enviado fora do original).


## Escalas de treino (0.13.0, pedido do dono 2026-12-21)
- `koq_core::scale` (escalas, tempos, `.txt`), `koq_media::instrument` (`Instrument`; por enquanto só `SynthPiano`),
  `koq_media::exercise::create` (pasta, FLAC mono 48 kHz, não repete um exercício com o mesmo hash), API em
  `koq-api/src/api/exercise.rs`, tela `app/lib/screens/scale.dart`. `koq scale PASTA` faz o mesmo pela linha de comando.
- `#BPM:600` (beat de 25 ms), `#GAP:2000`, `#KOQ-EXERCISE:scale` marca o exercício (`Outcome.exercise`,
  `SongView.exercise`, `Situation::Exercise`). DECIDIDO pelo dono (0.19.1, 2026-12-23): vale no
  placar local E no online, com as regras de qualquer música. `sessions.exercise` (1 = escala; NULL = sessão de antes da
  0.19) só serve para `Db::mark_exercises` (ao listar a Biblioteca) devolver as antigas ao placar uma vez, quando não
  tiveram pulos (até a 0.18 elas eram salvas sempre com `ranked` falso).
- Medido: o áudio sintetizado como "voz" contra o próprio `.txt` dá 9429 (`koq score --delay 0 --latency 0`).
- 0.13.1: `SampledPiano` (padrão) = Salamander Grand V3 (CC-BY 3.0), 29 notas de C1 a C8 em `crates/koq-media/piano`
  (2,1 MB, embutidas com `include_bytes!`; exceção no `.gitignore`), feitas por `examples/piano_samples.rs`. Afinação
  medida pelo pico da fundamental (-26 a +60 cents, afinação esticada) em `src/piano_table.rs`, corrigida ao tocar.
  `#KOQ-EXERCISE:` guarda o som (`piano`/`synth`); o mesmo hash com outro som é outro exercício.
- 0.13.2: volume igual entre notas: ganho por gravação (RMS dos primeiros 300 ms igual à mediana, limite ±8 dB) na
  tabela. Medido na escala de dó3: 15 notas a 0,2 dB (antes, até 8 dB; fá#3 e lá3 eram as baixas).
- Detector (YIN, 70-1100 Hz) não ouve abaixo de ~D2: escala na oitava 2 com piano deu 8016 contra o próprio `.txt`;
  oitavas 3 e 4 deram 9397 e 9587.
- Textos novos só em pt e en durante os testes; os 10 idiomas antes de juntar na main (combinado com o dono). Nomes
  das notas por idioma em `scaleNoteNames` (12, separados por vírgula): entram no título e no nome da pasta.

## Ouvir o microfone e conta obrigatória (0.15.0, pedido do dono 2026-12-22)
- `MicTest.listen(on, effects)`: o `MicTest` das Configurações liga o mesmo retorno do canto (`MonitorControl`, volume
  `monitor.gain_db`); com `effects`, os de Voz e efeitos (`stage::live_fx`, só se `fx.on`). Ligado só enquanto a
  categoria (Microfone e detecção, voz limpa; Voz e efeitos, com efeitos) está aberta; nada salvo. A calibração cala o
  retorno enquanto mede. O medidor também fica em Áudio (tirado na 0.15.0, de volta na 0.16.0 a pedido do dono).
- Novo usuário = entrar ou criar conta (`_NewUser` em `singers.dart`). Usuário só com nome apenas sem Supabase
  configurado (`Online.available` falso); os antigos continuam.

## Convidado, bandeiras e Ko-fi (0.16.0, pedido do dono 2026-12-22)
- Convidado (DECIDIDO pelo dono): um só, fixo, NUNCA em placar nenhum (local nem online), só histórico. Id em
  `settings.guest_user` (`Db::guest`, `guest_id`), filtro em `COUNTS`; `Opened.guest` tira do placar no resultado e
  salva `ranked` falso. Nome = `tr.guest`, trocado a cada abertura da tela de usuários (`guest_singer`).
- País: `profiles.country` (ISO, duas letras, opcional) no Supabase; `top`, `board` (`leader_country`) e `places`
  devolvem o país; `set_country` troca. O app lê com `select()` (todas as colunas) para funcionar antes do SQL.
  Bandeira = `Flag` em `app/lib/country.dart` (pacote `country_flags`, imagens; o Windows não tem emoji de bandeira).
  Nomes em `app/lib/countries.dart`, gerado por `scripts/countries.py` (Babel/CLDR) nos 10 idiomas.
- Não existe tela "Sobre": o Ko-fi (`Site::KoFi`) fica em Configurações > Aparência e idioma, junto da versão.

## Editar a conta (0.17.0, pedido do dono 2026-12-22)
- `app/lib/screens/account.dart` (`editAccount`, `forgotPassword`) e os métodos de `Online`: `changeUsername` (RPC
  `set_username`, depois `link_singer` renomeia o usuário local), `changeEmail`/`changePassword`/`deleteAccount` num
  cliente à parte com `signInWithPassword` (confere a senha e evita o "reautenticar"), `sendPasswordCode` +
  `resetPassword` (`verifyOTP` tipo recovery com o CÓDIGO do email; o modelo `reset-password.html` usa `{{ .Token }}`,
  porque o link não teria onde pôr a senha num programa de PC). Excluir: RPC `delete_account` (apaga `auth.users`,
  cascade) e `unlink_singer`.

## Usuários e contas (0.18.0, pedido do dono 2026-12-22)
- "Editar conta" e "Sair" SÓ em Configurações > Usuários (decisão do dono), uma linha por usuário (`ActionsRow`).
  "Sair" = sai da conta e `remove_singer` (o usuário fica ligado à conta, inativo); `link_account` reativa, e `linkTo`
  chama `link_singer` também para quem já tinha a conta. Convidado sem botões, sempre primeiro.

## Placar mundial (0.19.1, pedido do dono 2026-12-23)
- O placar online se chama "Placar mundial" (en "World ranking") em todo texto visível. No código, nas chaves dos textos
  e nas seções antigas deste arquivo continua `online`.

## USDB já baixadas, Ko-fi e abas do Placar (0.19.2-0.19.4, pedidos do dono 2026-12-23)
- "Já baixada" vale pelo NÚMERO da música no USDB, nunca pelo nome: `<dados>/usdb-baixadas.json` (número -> nome do `.txt`,
  gravado em `download_with`) e o arquivo ou a pasta ainda no PC (`have_of` em `api/usdb.rs`). `usdb_enqueue` confere de
  novo. Baixadas antes da 0.19.2 não têm número: mesmo artista e título = `UsdbHave::SameName`, só um aviso.
- Ko-fi: só o ícone, ao lado da versão na barra lateral (`home.dart`), além do link em Configurações.
- Abas do Placar: Histórico, Local, Mundial (`_View`, na ordem das abas); abre em Local. No código, Local é `records`.

## Nota com a voz e ouvir sessões pelo placar mundial (0.20.0, pedidos do dono 2026-12-23)
- DECIDIDO pelo dono: a nota só vai ao placar mundial com a voz, com autorização (sem ela não vai nenhuma das duas), e
  retirar tira a sessão inteira, nunca só a voz. As notas sem voz são apagadas no Release (começar do zero).
- Vão a voz (MP3 mono VBR V5, com o tag do LAME: abre alinhado amostra a amostra; medido 2,25 MB em 240 s) e a curva
  (`.curva`, `koq_store::curve`, ao lado do FLAC em toda gravação desde a 0.20). Nunca a música nem o `.txt`. Nada é
  recalculado ao ouvir.
- `sessions.shared` = a pessoa autorizou a voz. `sent` ou `pending` sem `shared` é de antes da 0.20 e volta a `Ready`,
  `NoCurve` ou `NoRecording`. Envio automático: ver a 0.28.0.
- SQL `20261223200000_shared_sessions.sql`: bucket privado `sessoes` (`<conta>/<código>.mp3|.curva`). `submit_session`
  exige os dois arquivos e apaga as outras notas da pessoa na música; `withdraw_score`; `session_check` antes de enviar;
  total de 900 MB (`sessions_limit`, ~400 sessões de 4 min); ouvir pede login. `20261223210000_voice_required.sql` (só no
  Release): fecha o `submit_score` da 0.19 e APAGA as notas sem voz.
- Ouvir: `Online.hear` baixa para `cache/sessoes` (200 MB) e confere sempre se ainda é permitido; `song_with_hash` acha a
  música e `Playback::open_shared` desloca voz e curva se o `#GAP` for outro. Sem a música: só a voz, com o `chart`.
- Sem a música (0.20.3, pedidos do dono): escala é criada de novo a partir do `chart` (`scale::from_chart`, mesmo hash, som
  de piano); com o número do USDB, `FetchSong` baixa, prepara e abre a sessão (o hash tem de bater); sem o número, só a voz.
  Nunca mandar a pessoa escolher a versão no site.
- Gravação sem a música (0.20.4): `Meta.recipe` (hash, `chart`, começo, som da escala, número do USDB) no JSON; as de antes
  ganham em `list_recordings` (nunca as do 1.x). `lost_song` diz o que dá para fazer, `_bring` (share.dart) faz, o mesmo do
  placar mundial, e `Session::open_lost` abre e grava os caminhos novos.
- Retirar (`withdraw_score`) só em Placar > Mundial, nas contas com login neste PC (Tirar ou Del), nunca no resultado
  nem no Histórico; enviar pelo resultado volta à Biblioteca (decisões do dono, 0.20.1).
- Excluir a conta apaga os arquivos ANTES do `delete_account` (o banco não apaga do Storage).
- Email da conta: `Online.refreshEmails` (ao abrir Usuários e Editar conta, ao voltar ao programa e a cada 10 s por 15 min
  depois de pedir a troca).

## Instalar o UVR pelo programa (0.22.0, pedido do dono 2026-12-23)
- `koq_prep::setup`: versão pela placa (`Package::suggest`), nomes, tamanhos e SHA-256 IGUAIS aos do `kara-o-que.iss` (o teste
  `matches_the_installer` compara). UVR novo: trocar nos dois. Placas por DXGI (`koq_platform::graphics_cards`), que vê a placa
  sem monitor dos notebooks.
- Baixa em `<dados>/uvr-instalador` ou, se não couber, em `Para baixar/.kara-o-que-uvr`. Falha ou janela do UVR fechada antes do
  fim guardam o download; "Parar o download" apaga. `startup()` limpa a sobra quando o UVR aparece.
- Só `_checkUvr` (home.dart) chama `open_uvr_setup`, e nunca cantando. Mensagem nova que dependa do UVR: `UvrButton` ou
  `installUvr` (`screens/uvr_setup.dart`), com `needsUvr(erro)`; `uvrInstalled` avisa quem está na tela.
- A janela do instalador demora (29 s medidos com 1,7 GB: provavelmente o antivírus): `Opening` até ela aparecer, `Installing`
  depois. `installer_to_front` a acha pelos processos filhos (a janela do Inno é de um `.tmp`) e a traz para a frente.
- Testar num PC que já tem o UVR: abrir o programa com `KOQ_NO_UVR=1`. `cargo run --release -p koq-prep --example uvr_setup --
  PASTA` mostra a placa e a versão, baixa a menor (333 MB), confere e apaga, sem abrir o instalador.

## Vídeo da sessão (0.21.0, pedido do dono 2026-12-23)
- Montado depois de cantar, nunca filmado: `VideoStage` (`app/lib/screens/video_stage.dart`) é desenhado fora da tela
  por `VideoRenderer` (árvore de widgets própria, 1280x720 ampliado), quadro a quadro, com `Playback::video_scene(t)`. Os
  quadros RGBA vão para o `VideoExport` (Rust), que os passa ao `ffmpeg.exe` do UVR por um pipe (`koq_media::video`).
- DECIDIDO pelo dono: usar o ffmpeg do UVR e supor o UVR instalado; sem ele, `Problem::VideoToolMissing`.
- O ffmpeg do UVR 6.0.2 NÃO tem libx264. Medido no PC do dono (i7-4790, RTX 2060): `h264_mf` ok; `h264_nvenc` exige driver
  610+; `libopenh264` ok, mais lento. `ENCODERS` testa cada um e usa o primeiro que funciona.
- DECIDIDO pelo dono: a música sai inteira, com as partes puladas e o resto de quem parou no meio.
- A nota que sobe é a recontada, na proporção da salva (`running_points`).
- Medir sem as telas: `app/tool/export_video.dart`.

## Versão nova (0.24.0, pedido do dono 2026-12-24)
- `koq_prep::release` lê o último Release do GitHub (uma vez por abertura, sem nada da pessoa nem a versão instalada); sem
  `Kara-o-que-Setup.exe` com `digest` (SHA-256) no Release, não oferece nada.
- **Todo Release tem de seguir este formato, senão o aviso some em silêncio nos programas já instalados**: tag `vX.Y.Z` (só
  números), marcado como Latest (nem rascunho nem pre-release), e o anexo com o nome exato `Kara-o-que-Setup.exe`. O SHA-256
  (`digest`) é o GitHub que calcula. Conferir depois de publicar: `gh api repos/ContinenteCNC/kara-o-que-app/releases/latest`.
- `Setup::update` baixa em `<dados>/atualizacao` (apagada em `startup()`). `showUpdate` (`screens/update.dart`) só abre o
  instalador com a janela à vista e `_busyWith` vazio; a `Home` fecha o programa quando a janela dele aparece (`Installing`).
  Trabalho novo que não possa ser cortado: pôr em `_busyWith`.
- A janela aparece sozinha uma vez por versão (`updates.told` no config.json); depois, só a linha na barra lateral.
- Testar: abrir o programa com `KOQ_AS_VERSION=0.1.0`, que finge uma versão antiga.

## Mostradores de embalo e cobertura (0.25.0, pedido do dono 2026-12-24)
- `koq_core::momentum`: tudo o que a dificuldade muda está em `EDITIONS` (parte da caixa que vale como acerto, degraus,
  caixas que um erro tira, níveis da cobertura). A tolerância da nota (±0,5) nunca muda por causa dele. Só mostra: não dá
  pontos.
- DECIDIDO pelo dono (0.25.1): fácil, médio e difícil. Um erro tira 3 caixas no fácil, 6 no médio (um nível) e zera no
  difícil. Na 0.25.0 descia um nível.
- DECIDIDO pelo dono: a dificuldade fica com a sessão, e ouvir (aqui ou no placar mundial) e exportar usam sempre a de quem
  cantou, sem opção de trocar; não muda no meio da música nem aparece no placar. `Mode::code` vai no JSON (`gauge_mode`) e
  nos 7 bits livres do byte de opções da `.curva` (sem SQL). Sem valor = fácil.
- **Depois de um Release, nunca editar uma edição de `EDITIONS`: acrescentar outra**, senão sessões antigas mudam de cara.
- Fácil calibrado com as sessões do dono, que está aprendendo; médio e difícil com cantores SIMULADOS (nenhum dado real).
  O iniciante simulado foi ajustado para errar como ele (47% das caixas curtas, 24% das longas). Chega ao fogo, em 283 / 60
  caixas: fácil, iniciante 87/25%, razoável 100/91%; médio, iniciante 5/0%, razoável 80/29%, bom 100/100%; difícil,
  iniciante e razoável quase nunca, bom 100/82%. Em música com menos de 20 caixas o embalo não chega ao fogo no médio nem
  no difícil.
- `Scorer::momentum(t)` reconta do zero a cada quadro, só com as caixas já terminadas: um pulo para trás desfaz sozinho.
  Recorde pessoal = `Db::best_momentum`, recontado pelos resumos já salvos (nada novo no banco).
- Regra da 0.25.0 medida no histórico (9 sessões de uma música de 283 caixas; 27 de escalas): com os degraus 5/15/30
  ninguém chega ao fogo; com 4/10/16 e 10% da caixa, 8 de 9 chegam (e 23 de 27 nas escalas); com 20% ou mais, ninguém.
- Cobertura = média das últimas `RECENT` (8) caixas; dois mostradores (`Gauges`), nunca fundidos num só: pedido do dono.
  Níveis em 30/45/60%, medidos na mesma amostra: as 9 sessões chegam ao fogo, aceso em 7,5% das caixas (30/50/70: 1,8%).
  Metade das passagens durava uma caixa só: por isso o nível só desce 5 pontos abaixo do degrau (`_slack`).
- DECIDIDO pelo dono: nos dois, faíscas no nível 2, fumaça com faíscas no 3, fogo no 4; moldura de painel de carro. A fumaça
  só quer dizer "fogo perto": a queda por erro é um tranco do ponteiro e o aro vermelho.
- A animação (`screens/momentum.dart` e `_trail` em `stage_painters.dart`) anda com o tempo da música: para na pausa e sai igual no
  vídeo. Nas gravações e no vídeo o embalo é recontado (`Analysis::momentum`) da curva medida ao vivo; só as
  gravações sem `.curva` (antes da 0.20) saem da análise da voz e podem diferir um pouco.
- DECIDIDO pelo dono (0.25.1): tamanho em Configurações (`Number::GaugeScale`; médio = 1); efeitos na curva fortes na ponta e
  esmaecendo ao longo dela; caixas muito curtas contam como as outras (dono edita o `.txt`).

## Fila do USDB recolhida e fechar o programa (0.26.0, pedidos do dono 2026-12-24)
- Em Buscar no USDB a fila começa recolhida a cada visita (`_queueOpen`), com o resumo em uma linha (`queueNow`, o mesmo da
  barra lateral). Fila bloqueada, falha do preparo e "Instalar o UVR" aparecem mesmo recolhida.
- "Fechar o programa" na barra lateral chama `closeProgram`, o mesmo caminho do X da janela (`onExitRequested`).

## Quem vai cantar por último (0.27.0, pedido do dono 2026-12-25)
- Ordem: música, "Antes de cantar", "Quem vai cantar?" (`OpenSong.choosing`), canto. Cantar e
  Biblioteca são uma seção só, "Músicas" (0.27.1, pedido do dono; no código, `library`). O tom é preparado ANTES da escolha (`_prepareTone`): nada demora entre ela e o canto.
- `Stage.open` recebe quem cantou por último (só para o tom lembrado) e `Stage.setSinger` troca para o escolhido; o tom é
  guardado no nome dele em `sing`. `OpenSong.singer` só existe depois da escolha: não usar em "Antes de cantar".
- "Cantar de novo" não pergunta: é a mesma pessoa.

## Salvando, envio automático único e lista de usuários (0.28.0, pedidos do dono 2026-12-25 e 26)
- `whileSaving` (`widgets.dart`) cobre o programa com a roda enquanto algo é salvo, no mínimo 0,5 s. Tudo o que demora para salvar
  passa por ela; o que já tem barra de andamento (exportar, preparar) não.
- Envio automático: UM interruptor para todas as contas (`settings` `auto_voice`, `Db::auto_voice`). Na primeira leitura
  começa ligado só se TODAS as contas ligadas tinham autorizado na 0.27 (`auto_voice:<conta>`).
- Filtro por usuário em Gravações e Histórico = `SingerPicker` (`screens/singer_filter.dart`). `Chips` é só para poucas opções
  fixas.
- Botões "Baixe aqui" dos READMEs: `docs/img/baixar-<lang>.png`, feitos por `scripts/download_buttons.mjs`. O link
  `releases/latest/download/Kara-o-que-Setup.exe` depende do nome exato do anexo do Release.

## Pasta Documentos (0.28.2, pedido do dono 2026-12-25)
- Sempre por `koq_platform::documents_folder` (o Windows informa; a do dono fica no D:), nunca `%USERPROFILE%\Documents`.
  O programa usa `Documentos\Kara-o-que` (`Músicas`, `Gravações`, `Exportadas`); até a 0.28.1 era `Documentos\Karaoke`, do 1.x.
  Exceção: a pasta padrão de músicas continua na antiga enquanto houver um `.txt` lá (`default_folder` em `songs.rs`).
- Gravações novas: `Documentos\Kara-o-que\Gravações` (`recordings::folder`), a não ser com `KOQ_DATA` ou `--data`, que as deixam na
  pasta de dados. O padrão até a 0.28.1 (`<dados>/recordings`) entra sozinho em `old_folders`, sem mover nada.

## Fechar o programa (0.28.2, pedido do dono 2026-12-26)
- Nunca `exitApplication` no Windows: derruba o programa na `flutter_windows.dll` (Flutter 3.50.3, 0xc0000005) e o registro da
  falha o segura 3,5 a 5,2 s (6 de 6 medidas). `closeProgram` manda WM_CLOSE (`koq_platform::close_window`), o caminho do X:
  0,10 a 0,14 s, passando pelo `onExitRequested`.
- O instalador espera em `WaitForApp` (`kara-o-que.iss`) até 15 s e só encerra à força o que travou ou ficou sem janela.

## Detector SwiftF0 (0.32.0, decidido pelo dono 2026-12-26)
- DECIDIDO pelo dono, depois de comparar cantando: o SwiftF0 no lugar do YIN no microfone, para todos e sem opção. O YIN fica nas
  gravações sem `.curva` (cantadas com ele) e no `koq curve`/`koq score`/`compare_python.py`. Na voz original, ver a 0.33.0.
- `koq-core/swiftf0.rs`: a rede do SwiftF0 0.3.0 refeita em Rust, em fluxo, sem ONNX Runtime. Pesos em
  `koq-core/swiftf0/weights.bin`, tirados do `model.onnx` por `scripts/swiftf0_weights.py`. Conferido contra o ONNX Runtime
  (0 diferenças de voz, menos de 0,4 cent; o teste `same_numbers_as_the_original_network` guarda alguns valores).
- 2 quadros à frente (32 ms), confiança 0,7 e ganho automático só para a rede. Mais quadros acertam um pouco mais e atrasam.
- Cada leitura é de 3 passos antes; o ponto da música daquela hora fica em `Swift::pending`. Os pontos são marcados 24 ms depois
  do centro (`MARK_S`), como os do YIN, porque o atraso do microfone de cada PC foi acertado assim.
- DECIDIDO pelo dono: o chiado no fim das frases aparece na curva de propósito. Não filtrar nem subir a confiança para escondê-lo.
- `CALC` 3 (YIN = 2): os placares recomeçaram; gravações e histórico ficam ("Cálculo antigo", nota em cinza, fora da linha da Evolução). As notas mudam: +261 pontos em
  média em 17 gravações. No servidor, `20261226060000_swiftf0.sql` (só na hora do Release) apaga as notas de antes da 0.32 (a 0.31 de teste ainda era YIN) e
  recusa as de programas antigos (`hint` `version`); os arquivos soltos somem no próximo envio de cada conta (`_sweep`).
- O modo de comparar YIN e SwiftF0 só existe no branch `teste-swiftf0` (0.29.2).

## Evolução, pausa da escala e cores do acerto (0.31.0, pedidos do dono 2026-12-27)
- `Db::progress` + `api/scores.rs` (`song_progress`, `Apart` = por que a sessão fica fora da linha) e `screens/evolution.dart`.
  Sessões em ordem, com espaço igual (muitas caem no mesmo dia). Sessões de antes da 0.8.4 (tolerância ±0,75) e do 1.x ficam fora.
- A precisão salva é igual à nota em música inteira, e a cobertura salva fica quase sempre em 100%: por isso o gráfico usa
  `Summary::distance_cents` (mediana) e `sung_part`, do resumo por nota. Sessões sem resumo (antes da 0.11) só têm a nota.
- DECIDIDO pelo dono: escalas que só mudam na pausa entre repetições ficam no MESMO placar. `summary::chart` e `elapsed_s` contam
  como se a pausa fosse a padrão (1,5 s), então os hashes de antes não mudam e o servidor não precisou de SQL. A pausa vai em
  `#KOQ-REST` (só quando não é a padrão), no `Recipe.rest_ms` e em 4 bytes no fim da `.curva` (o programa antigo recusa essa
  curva em vez de tocar fora do lugar).
- Fora do padrão (0.31.1): `oddOnes` em `evolution.dart`, por medida. Sem voz em 80% das notas, ou pior que a mediana das 5 de cada
  lado por mais de 3 desvios (e do piso `Measure.floor`). Só para pior, e nunca nas 2 primeiras (começo do aprendizado).
- Cor do acerto: `hitColor` em `stage_painters.dart`, ponto a ponto, sem média no tempo (0.31.1, pedido do dono). Só mostra: nunca mexe na nota.
- O menu lateral diz "Cantar" (`sectionSing`); o título da tela continua "Músicas".
- Nada só pelo teclado (0.31.2, pedido do dono): `KeyHints` é clicável e aperta a tecla por `pressKey`, pelo mesmo caminho do foco.
  Tecla nova no rodapé funciona sozinha; com nome novo, pôr em `KeyHints._named`.
- READMEs (pedido do dono): NUNCA citar atalhos de teclado; orientar por botões e cliques ("no rodapé, clique em ...").

## Pulos, ponteiro e busca (0.33.0, pedidos do dono 2026-12-27)
- `Song::only_rests`: pulo, para a frente ou (0.33.1) para trás, que não passa por nenhuma nota que pontua não conta em `seeks` (`Order::Seek`). `sessions.seeks` e
  `Outcome.jumps` são só os pulos que tiram do placar; tudo o que olha `seeks == 0` continua igual.
- O trecho pulado soma em `Summary.elapsed_s`, como se tivesse tocado: `TooFast` (aqui e no `check_summary` do servidor) mede contra a
  música inteira, e um solo pulado no meio seria recusado. Por isso não precisou de SQL.
- `Db::forgive_skipped_rests` (ao listar as músicas) refaz a conta das sessões da 0.32 e da 0.33.0 pelos `segments` do JSON
  (`Meta::rests_skipped`). Só as salvas com `ranked`: quem escolheu "fora do placar" fica fora.
- O ponteiro de afinação foi removido de propósito; `start.show_needle` num config.json antigo é ignorado.
- Curva da voz original pelo SwiftF0 (`Curve::of_voice`, `swiftf0::read_all`): a rede vê 7 quadros para cada lado, sem alisar nem
  tirar trecho curto (o dono quer ver o que a voz faz). Nada fica em disco: ela sai do vocal a cada música aberta. Contra o gabarito
  exato (212 s, voz limpa / de festa): furos 11,2 -> 8,3% / 33,0 -> 16,4%; oitava errada 1,5 -> 0% / 4,8 -> 0%; altura onde não há nota
  0 -> 0% / 1,6 -> 12,9%. Em 16 músicas do dono, de 16 artistas (média, % do tempo das notas): furos 48,7 -> 32,5; perto da nota do
  `.txt` 29,6 -> 37,3; longe 21,7 -> 30,2; saltos por minuto 52 -> 12 (de oitava, 41 -> 3). Onde os dois têm altura acertam igual
  (56,6 e 57,3%); onde só o SwiftF0 tem, 42,9%. Leva 2 a 7 s por música (YIN, 1 s). Medir em músicas: `cargo run --release -p koq-cli --example original_curve -- PASTA [QUANTAS]`.
- Ouvir uma gravação daqui usa a `.curva` para tudo (até a 0.32 só o embalo; a curva e a nota eram refeitas pelo YIN).
- Busca (`_Match` em `library.dart`): começo do título, palavra do título, título ou artista, só a letra (com a frase achada).

## Modo de som (0.34.0, pedido do dono 2026-12-27)
- `audio.mode` no config.json (`exclusive`, `asio`; sem valor = comum, o padrão). `koq-platform/direct.rs` (`Duplex`), `exclusive.rs` e
  `asio.rs`; `engine::Sound` e `open_direct`. Nos diretos, microfone e saída andam na MESMA thread, com os mesmos `InputPath` e
  `OutputPath`; o relógio é `direct::clock_ns`. Com `loopback`, sempre o comum.
- ASIO sem o SDK da Steinberg: tabela de métodos escrita à mão. O driver vive numa thread só, que dura até o programa fechar (janela
  dele, reinício pedido por ele). Não confiar na latência que ele informa. O ASIO4ALL não vai no instalador: só o link do site.
- Medido pelo dono (microfone na Q22, fone na placa-mãe), ida e volta: comum 43,3 e 52,0 ms; exclusivo de 3 ms, 12,4; ASIO4ALL 512,
  24,6; 128, 8,3 (uma vez abriu com 23,9); 64, 7,4, mas chiou uma vez (pode ter sido o plugue do fone, que estava mal encaixado).
- Compensação de atraso por modo E bloco (`koq-api/src/sound.rs`, `delay_keys`), escolhida pelo que abriu DE VERDADE
  (`Engine::sound`), nunca pelo escolhido.
- Quem abre um dispositivo direto impede qualquer outro uso dele, até por este programa: `direct::wait_closed` antes de abrir e
  `Listening`/`Thread::lend` (a música parada por trás empresta os dispositivos a uma gravação). Gravações tocam sempre pelo comum.
- O microfone de Configurações abre só no modo escolhido (`open_chosen`, `Problem::SoundMode`), senão o comum ocuparia os aparelhos e o
  painel do ASIO não os pegaria; `_watchSound` tenta de novo a cada 2 s. Só o canto troca pelo comum (`open_audio`).
- Chiado no ASIO4ALL depois de um tempo (dono, 2026-12-28; microfone na Q22 e fone na placa-mãe), com 0 falhas registradas. O nosso
  retorno fica limpo em 10 min simulados (`koq-audio/tests/direct_monitor.rs`). No exclusivo, a mesma música inteira não chiou.
  Suspeita: os dois relógios, que o ASIO4ALL junta.
- DECIDIDO pelo dono: o ASIO fica, para quem precisar ("avançado"). O uso dele é a mistura pronta (instrumental e voz com efeitos) na
  saída da placa-mãe, e a Q22 só para o retorno direto.
- DECIDIDO pelo dono: o retorno da voz continua ligado no resultado, para a pessoa comentar a nota no microfone. Só para ao fechar a
  música.
- `koq latency --sound exclusive|asio --block N --driver NOME`. Conferido com um driver ASIO de mentira no Wine (300 amostras de atraso,
  6,25 ms): mediu 6,2 com blocos de 64 e de 128. O exclusivo só dá para testar no Windows.
- Parar nos modos diretos (0.34.2): a placa repete os últimos blocos até o `Stop`, e o dono ouviu isso como um zumbido curto. `direct::Ending`
  baixa o som em 15 ms e entrega silêncio antes; a saída para antes do microfone. Ao fechar o programa, `main.cpp` chama `koq_hush`.
- DECIDIDO pelo dono (0.34.4): instalação nova começa no exclusivo. `data()` grava `audio.mode` quando não há nem banco nem config.json
  (`sound::first_time`); config.json sem o valor é de quem já usava e continua no comum.

## Criar músicas, o antigo Studio (0.35.0, pedido do dono 2026-12-28)
- Portado do Kara-o-que Studio 0.7.32 (Python). Conferido em 112 músicas com as mesmas entradas: 0 notas diferentes. O encaixe na placa
  de vídeo difere em 4 de 2.328 sílabas, por um quadro de 20 ms. Regra que mude o resultado sem criar critério: subir `RULES`
  (`koq-create/project.rs`), para as músicas aparecerem como desatualizadas.
- Cada música é uma pasta normal da pasta de músicas, com os dados do editor em `.studio`. Sem exportar: o `.txt` já aparece em Cantar.
- Modelos em `<dados>/modelos`, do endereço dos autores, com a revisão fixa. `DirectML.dll` vai ao lado do programa (CMake e build.ps1).
- Uma separação por vez na placa de vídeo: o preparo e a criação esperam um pelo outro (`Problem::SongBusy`).
- DECIDIDO pelo dono (0.35.1): fica dentro de Cantar > Adicionar músicas (`screens/add_choice.dart`, dois caminhos), fora do menu
  lateral, porque não é de uso frequente. `Home._adding` diz a tela. "Editar notas" na lista de Cantar vem de `SongCard.created`.
- A música nova vive em `SongDraft` (`create_draft.dart`), fora da tela; a página aberta, em `CreateScreen._page`. Tela aberta a partir de
  outra usa `BackPage` (`widgets.dart`): sem ela, Esc se perde quando nada tem o foco.
- DECIDIDO pelo dono (0.35.1): conferir a ordem da letra pela voz vem sempre ligado, então a primeira música baixa também o Whisper.
- Importação do Studio antigo REMOVIDA na 0.35.3 (pedido do dono): era só para ele. As músicas já trazidas continuam abrindo.
- Letra pela voz (0.35.4): o Whisper inventa frases em trechos curtos. `order::TOO_FAST` (7 palavras por segundo) ignora esses
  trechos. Medido em 18 músicas: canto de verdade até 5,1; inventado a partir de 7,9. Só uma letra mudou, e ficou certa. Não subiu
  `RULES`: refazer as notas de uma letra já conferida dá o mesmo resultado.
- Imagens 14 e 15 do tutorial: o mesmo comando das outras, com `test/create_test.dart`.
- Critérios: `koq-studio/criteria.rs`; nome, unidade e explicação nos `.arb`, um texto por grupo, uma linha por critério
  (`create_test.dart` confere que nenhum falta).
- Ficaram fora, por decisão ainda NÃO confirmada pelo dono: critérios que estavam desligados ou em teste, pedido ao Claude por
  copiar e colar, comparar com outro `.txt`, e marcar à mão as estruturas vocais.
- Ver as telas: `KOQ_SEE=PASTA flutter test test/create_test.dart --update-goldens` em `app/`.

## Editar as músicas do USDB e de `.txt`, e ouvir a letra (0.36.0, pedidos do dono 2026-12-29)
- `koq-create/edited.rs` (`Edited`): o `.txt` original NUNCA muda. A versão editada é outro `.txt` na mesma pasta (mesmos áudios), com
  "(editada)" no título. DECIDIDO pelo dono: é outra música no placar, o que já sai do hash. As correções ficam em
  `.editadas/<original>`; notas iguais às do original ou "Voltar às notas originais" tiram a versão da lista (guardada em `.editadas`).
- A grade é um múltiplo do BPM original (batida de até 10 ms): nota que ninguém mexeu fica no lugar. Conferido em cópias das 123
  músicas do dono: mesmas notas, tempos a menos de 1 ms, frases e palavras iguais. Só diferem: rap dourado vira rap (nenhum dos dois
  vale pontos aqui), sílaba em branco vira "~", e altura impossível (erro de digitação) é limitada a 60.
- A versão editada não tem número do USDB (`number_of`). Escalas de treino não têm "Editar notas".
- A curva da voz (3 s para 4 min) fica em `cache/curvas`; é levada por oitavas inteiras para perto das notas, porque muitos `.txt`
  estão uma oitava fora da voz. Sem a voz separada, não há curva.
- `Editor::listen` e `screens/song_player.dart`: o som da tela da letra. `Desk::set_speed` vai de 0,1 a 3; o editor continua até 1.

## Compartilhar o `.txt` das músicas criadas (0.37.0, pedido do dono 2026-12-29)
- DECIDIDO pelo dono (2026-12-28): só músicas criadas no programa (`Project::of_txt`; nunca as do USDB, as trazidas por `.txt` nem as
  "(editada)"), só com a permissão de quem criou e com como tirar do ar. Sem link do YouTube, quem ouve fica só com a voz.
- DECIDIDO pelo dono (2026-12-29), o programa inclinado a compartilhar: uma janela só (`askShare`, `share.dart`) para a voz e o `.txt`,
  com "Compartilhar" com o foco e a caixa do `.txt` já marcada. "Não perguntar de novo" vem DESMARCADA (decisão dele, no mesmo dia).
- A resposta é lembrada por conta (`share_voice:`, `share_txt:` em `settings`; `Sharing`) e só quando a pessoa compartilha. `txt` nulo =
  ainda não perguntado: a janela volta na primeira música criada aqui. "Voltar a perguntar" em Configurações apaga as duas.
- O resultado: "Salvar e enviar" (`_saveAndSend`) ou "Só salvar" (`_justSave`, nunca manda, nem com o envio automático). `Outcome.upload`
  e `target` dizem antes de salvar se a nota pode ir. Esc e sair pelo menu salvam sem mandar, a não ser com o envio automático ligado,
  que nunca compartilha o `.txt`.
- `only_the_song` (`api/share.rs`) filtra o que sai e o que chega: etiquetas conhecidas, vídeo e notas; nunca nome de arquivo. O
  servidor confere de novo contra o `chart` (`txt_matches`). O recebido entra na pasta de entrada e é preparado como os outros; não
  tem `.studio`, então não pode ser recompartilhado.
- Tabela `shared_txts` (música + conta), só pelas funções `share_txt`, `unshare_txt`, `my_txts` e `song_txt`; `hidden` serve para tirar
  do ar pelo painel. `withdraw_score` e excluir a conta levam o `.txt`. Servidor sem o SQL: `sharedTxts` devolve `null` e nada aparece.
- Os testes do SQL rodam no GitHub a cada push que mexe em `supabase/` (`.github/workflows/supabase.yml`).
