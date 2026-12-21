<div align="center">

# 🎤 Kara-o-que?

**O karaokê que mostra a sua voz como ela é: uma curva contínua, não só "dentro ou fora da caixa".**

Compatível com as músicas do UltraStar Deluxe · Rust + Flutter · Windows · Grátis e de código aberto

**Português** · [English](README.en.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md)

![Cantando: a curva branca é a voz, as caixas são as notas](docs/img/cantar-pt.png)

</div>

## Por que outro karaokê?

Nos karaokês de sempre, cada nota vira um sim ou não: acertou a caixa ou não acertou. O **Kara-o-que?** desenha a sua afinação **o tempo todo**, como um osciloscópio da voz. Dá para ver o vibrato, a chegada atrasada numa nota, o deslize de uma nota para a outra e o quanto você ficou acima ou abaixo. Quem quer melhorar enxerga exatamente onde.

## O que ele faz

- 🎶 **Toca as suas músicas do UltraStar** (`.txt` + áudio), do jeito que já estão, em subpastas.
- 〰️ **Curva contínua da voz**, com ponteiro de afinação e "acertos em verde" para ver na hora o que valeu ponto.
- 🏆 **Nota de 0 a 10.000**, notas douradas, placar por música e histórico de cada usuário.
- 🌍 **Placar online opcional**: crie uma conta e mande as notas que quiser para o placar online. Várias pessoas podem estar cada uma na sua conta no mesmo PC, e no programa aparece o placar de todo mundo. Lá aparece só o seu nome de usuário. Sem conta, tudo funciona offline. [Privacidade](PRIVACY.md).
- 🎙️ **Grave a sua voz** e ouça depois com o instrumental, com reverb, equalizador e compressor. Exporte em MP3 ou WAV.
- 🎚️ **Mude o tom** da música (de -6 a +6 semitons) para caber na sua voz.
- 🔊 **Mesmo volume em todas as músicas** e **retorno da sua voz na caixa de som**, ao vivo.
- ✂️ **Músicas novas**: separa a voz do instrumental com o [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Tudo pelo teclado ou pelo mouse**, em 10 idiomas: português, inglês, espanhol, francês, alemão, italiano, holandês, polonês, russo e ucraniano.

![Resultado: nota, douradas, afinação média e placar da música](docs/img/resultado-pt.png)

## Instalar

O instalador para Windows (`Kara-o-que-Setup.exe`, ~14 MB) instala sem pedir administrador e oferece instalar o Ultimate Vocal Remover, que separa a voz e muda o tom. **Nenhuma música vem junto**: use as suas. Enquanto não há versão publicada em *Releases*, dá para compilar (abaixo).

## Compilar no Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

O script instala Rust, Flutter, Visual Studio Build Tools e o gerador da ponte Rust ↔ Flutter. O Build Tools pede administrador e usa alguns GB no disco do sistema. Num terminal novo:

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

O instalador sai de `installer\build.ps1` (precisa do [Inno Setup 6](https://jrsoftware.org/isinfo.php)).

## Por dentro

| Parte | O que faz |
| --- | --- |
| `crates/koq-core` | UltraStar, detecção de altura (YIN), pontuação, efeitos de voz. Sem E/S. |
| `crates/koq-audio` | Motor de áudio (WASAPI), gravação, retorno ao vivo, latência. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Decodificação e volume, banco SQLite e gravações, músicas novas. |
| `crates/koq-api` | A única parte que o Flutter enxerga ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | A interface em Flutter. |
| `supabase/` | O placar online: banco, regras de acesso e a função que confere cada nota. |

O Kara-o-que? é a versão nova do [Karaokê em Python](https://github.com/ContinenteCNC/Kara-oque).

## Licença

[MIT](LICENSE). Nenhuma música acompanha o projeto. Créditos de terceiros em [THIRD_PARTY.md](THIRD_PARTY.md).
