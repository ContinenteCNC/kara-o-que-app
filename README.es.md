<div align="center">

# 🎤 Kara-o-que?

**El karaoke que muestra tu voz como es: una curva continua, no solo "dentro o fuera de la caja".**

Compatible con las canciones de UltraStar Deluxe · Rust + Flutter · Windows · Gratis y de código abierto

[Português](README.md) · [English](README.en.md) · [Deutsch](README.de.md) · **Español** · [Français](README.fr.md) · [Italiano](README.it.md)

![Cantando: la curva blanca es la voz, las cajas son las notas](docs/img/cantar-en.png)

</div>

## ¿Por qué otro karaoke?

En los karaokes de siempre, cada nota es un sí o un no: diste en la caja o no. **Kara-o-que?** dibuja tu afinación **todo el tiempo**, como un osciloscopio de la voz. Se ve el vibrato, la llegada tarde a una nota, el deslizamiento de una nota a otra y cuánto quedaste por encima o por debajo. Quien quiere mejorar ve exactamente dónde.

## Qué hace

- 🎶 **Reproduce tus canciones de UltraStar** (`.txt` + audio) tal como están, en subcarpetas.
- 〰️ **Curva continua de la voz**, con aguja de afinación y "aciertos en verde" para ver al momento qué sumó puntos.
- 🏆 **Nota de 0 a 10.000**, notas doradas, marcador por canción e historial de cada cantante.
- 🌍 **Clasificación en línea opcional**: crea una cuenta y envía las notas que quieras al marcador de internet. Allí solo aparece tu nombre de usuario. Sin cuenta, todo funciona sin conexión. [Privacidad](PRIVACY.md#english).
- 🎙️ **Graba tu voz** y escúchala después con el instrumental, con reverberación, ecualizador y compresor. Exporta a MP3 o WAV.
- 🎚️ **Cambia el tono** de la canción (de -6 a +6 semitonos) para que encaje con tu voz.
- 🔊 **Mismo volumen en todas las canciones** y **retorno de tu voz por los altavoces**, en vivo.
- ✂️ **Canciones nuevas**: separa la voz del instrumental con [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Todo con teclado o ratón**, en 10 idiomas: portugués, inglés, español, francés, alemán, italiano, neerlandés, polaco, ruso y ucraniano.

![Resultado: nota, doradas, afinación media y marcador de la canción](docs/img/resultado-en.png)

## Instalar

El instalador para Windows (`Kara-o-que-Setup.exe`, ~14 MB) no pide administrador y ofrece instalar Ultimate Vocal Remover, que separa la voz y cambia el tono. **No incluye canciones**: usa las tuyas. Mientras no haya versión publicada en *Releases*, puedes compilarlo (abajo).

## Compilar en Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

El script instala Rust, Flutter, Visual Studio Build Tools y el generador del puente Rust ↔ Flutter. Build Tools pide administrador y usa algunos GB en el disco del sistema. En una terminal nueva:

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

El instalador sale de `installer\build.ps1` (necesita [Inno Setup 6](https://jrsoftware.org/isinfo.php)).

## Por dentro

| Parte | Qué hace |
| --- | --- |
| `crates/koq-core` | UltraStar, detección de altura (YIN), puntuación, efectos de voz. Sin E/S. |
| `crates/koq-audio` | Motor de audio (WASAPI), grabación, retorno en vivo, latencia. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Decodificación y volumen, base SQLite y grabaciones, canciones nuevas. |
| `crates/koq-api` | La única parte que Flutter ve ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | La interfaz en Flutter. |
| `supabase/` | La clasificación en línea: base de datos, reglas de acceso y la función que revisa cada nota. |

Kara-o-que? es la versión nueva del [karaoke en Python](https://github.com/ContinenteCNC/Kara-oque).

## Licencia

[MIT](LICENSE). El proyecto no incluye canciones. Créditos de terceros en [THIRD_PARTY.md](THIRD_PARTY.md).
