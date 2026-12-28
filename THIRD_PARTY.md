# Código e bibliotecas de terceiros

O Kara-o-que? é MIT ([LICENSE](LICENSE)). O instalador põe esta lista e os textos das licenças em
`<pasta do programa>\licencas`.

## LAME (exportar em MP3)

`mp3lame-encoder` e `mp3lame-sys` (LGPL-3.0) e LAME 3.100 (LGPL-2.0 ou posterior), ligados ao programa. Fontes:
https://github.com/DoumanAsh/mp3lame-sys e https://lame.sourceforge.io. Textos: `LGPL-3.0.txt`, `GPL-3.0.txt` (a LGPL-3.0
se apoia nela) e `LAME-LGPL-2.0.txt`. O código do Kara-o-que? é público, então dá para trocar a biblioteca e recompilar.

## Symphonia (ler MP3, OGG, FLAC, AAC)

`symphonia` e os módulos `symphonia-*` (MPL-2.0), sem alterações. Fonte: https://github.com/pdeljanov/Symphonia.
Texto: `MPL-2.0.txt`.

## Salamander Grand Piano (piano das escalas de treino)

Amostras do Salamander Grand Piano V3, de Alexander Holm, sob Creative Commons Attribution 3.0 (CC-BY 3.0). Fonte:
https://archive.org/details/SalamanderGrandPianoV3 (FLAC de https://github.com/sfzinstruments/SalamanderGrandPiano).
Alteradas: uma camada de intensidade, 29 notas, mono, cortadas em 5 s (detalhes em `crates/koq-media/piano/README.md`).
Texto: `Salamander-CC-BY-3.0.md`.

## SwiftF0 (detector de afinação)

SwiftF0 0.3.0, de Lars Nieradzik (MIT). Fonte: https://github.com/lars76/swift-f0. Os pesos do modelo, sem alterações, estão em
`crates/koq-core/swiftf0/weights.bin`; as contas foram refeitas em Rust. Texto: `SwiftF0-MIT.md`.

## Dicionários de sílabas (criar músicas)

Em `crates/koq-studio/data`:

- `moby-en.gz`: Moby Hyphenator II, de Grady Ward (domínio público), https://www.gutenberg.org/ebooks/3204. Só as palavras simples.
- `cmudict-silabas.gz`: número de sílabas por palavra, contado no CMUdict (BSD), https://github.com/cmusphinx/cmudict. Texto:
  `CMUdict-BSD.md`.
- `hyph_en_US.dic`: hifenização do inglês, do LibreOffice, sem alterações (uso livre com o aviso). Texto: `hyph-en-US.md`.
- `hyph_pt_BR.dic`: DivSilab 1.0.8, de Raimundo Santos Moura, copyright 2008-2013 (LGPLv3 e MPL), sem alterações. Fonte:
  https://github.com/LibreOffice/dictionaries. Textos: `LGPL-3.0.txt` e `MPL-2.0.txt`.

## ONNX Runtime e DirectML (criar músicas)

- ONNX Runtime, da Microsoft (MIT), https://github.com/microsoft/onnxruntime, dentro de `koq_api.dll` pela biblioteca `ort` (MIT ou
  Apache-2.0), https://github.com/pykeio/ort. Texto: `ONNXRuntime-MIT.md`.
- `DirectML.dll`, da Microsoft, sem alterações, ao lado do programa. Distribuída sob a licença do pacote Microsoft.AI.DirectML:
  https://www.nuget.org/packages/Microsoft.AI.DirectML.

## Fontes Inter e Sora

SIL Open Font License 1.1. Textos: `Inter-OFL.md` e `Sora-OFL.md`.

## Demais bibliotecas Rust

Cerca de 160 pacotes do crates.io sob MIT, Apache-2.0, BSD, Zlib, ISC, Unicode-3.0, Unlicense ou CC0 (por exemplo
`windows-sys`, `rusqlite`/SQLite (domínio público), `hound`, `rustfft`, `ureq`, `serde`, `flutter_rust_bridge`). Os
certificados raiz de `webpki-root-certs` são CDLA-Permissive-2.0. A lista completa sai de `cargo metadata`.

## Flutter e pacotes Dart

Flutter (BSD-3-Clause) e os pacotes Dart, entre eles `supabase` (MIT). Os avisos de licença de todos eles vão dentro do
programa, em `data/flutter_assets/NOTICES.Z`, como o Flutter gera.

## Bandeiras e nomes de países (placar online)

Bandeiras do pacote Dart `country_flags` (MIT), desenhadas pelo projeto flag-icons (MIT,
https://github.com/lipis/flag-icons), mostradas por `jovial_svg` (BSD-3-Clause); os avisos vão no `NOTICES.Z` do
Flutter. Nomes dos países em `app/lib/countries.dart`, tirados do Unicode CLDR (licença Unicode-3.0,
https://www.unicode.org/license.txt) por `scripts/countries.py`.

## Baixados pelo programa, não incluídos

- Ultimate Vocal Remover (MIT), https://github.com/Anjok07/ultimatevocalremovergui, instalado à parte.
- Modelo MelBandRoformer de Kimberley Jensen (MIT), https://huggingface.co/KimberleyJSN/melbandroformer.
- wav2vec2 em inglês, `facebook/wav2vec2-large-960h-lv60-self` (Apache-2.0), e em português,
  `jonatasgrosman/wav2vec2-large-xlsr-53-portuguese` (Apache-2.0), em https://huggingface.co.
- Whisper `openai/whisper-large-v3-turbo` (MIT), em https://huggingface.co.
- yt-dlp (Unlicense), https://github.com/yt-dlp/yt-dlp, e Deno (MIT), https://deno.com.
