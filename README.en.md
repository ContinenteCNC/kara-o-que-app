<div align="center">

# 🎤 Kara-o-que?

**The karaoke that shows your voice as it really is: a continuous curve, not just "inside or outside the box".**

Plays UltraStar Deluxe songs · Rust + Flutter · Windows · Free and open source

[Português](README.md) · **English** · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md)

![Singing: the white curve is the voice, the boxes are the notes](docs/img/cantar-en.png)

</div>

## Why another karaoke?

In the usual karaoke games, each note becomes a yes or no: you hit the box or you didn't. **Kara-o-que?** draws your pitch **all the time**, like an oscilloscope for your voice. You can see the vibrato, the late arrival on a note, the slide from one note to the next and how far above or below you were. If you want to improve, you see exactly where.

## What it does

- 🎶 **Plays your UltraStar songs** (`.txt` + audio) as they are, in subfolders.
- 〰️ **Continuous pitch curve**, with a tuning needle and "hits in green" to see right away what scored.
- 🏆 **Score from 0 to 10,000**, golden notes, per-song scoreboard and each singer's history.
- 🌍 **Optional online ranking**: create an account and send the scores you choose to the internet scoreboard. Several people can each be signed in to their own account on the same PC, and the program shows everyone's scoreboard. Only your username shows there. Without an account, everything works offline. [Privacy](PRIVACY.md#english).
- 🎙️ **Record your voice** and play it back with the instrumental, with reverb, EQ and compressor. Export to MP3 or WAV.
- 🎚️ **Change the key** of the song (-6 to +6 semitones) to fit your voice.
- 🔊 **Same loudness for every song** and **live monitoring of your voice** through the speakers.
- ✂️ **New songs**: splits the voice from the instrumental with [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Everything by keyboard or mouse**, in 10 languages: Portuguese, English, Spanish, French, German, Italian, Dutch, Polish, Russian and Ukrainian.

![Result: score, golden notes, average tuning and the song's scoreboard](docs/img/resultado-en.png)

## Install

The Windows installer (`Kara-o-que-Setup.exe`, ~14 MB) needs no administrator rights and offers to install Ultimate Vocal Remover, which splits the voice and changes the key. **No songs are included**: bring your own. Until a version is published under *Releases*, you can build it (below).

## Build on Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

The script installs Rust, Flutter, Visual Studio Build Tools and the Rust ↔ Flutter bridge generator. Build Tools asks for administrator rights and uses a few GB on the system drive. In a new terminal:

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

The installer comes from `installer\build.ps1` (needs [Inno Setup 6](https://jrsoftware.org/isinfo.php)).

## Inside

| Part | What it does |
| --- | --- |
| `crates/koq-core` | UltraStar, pitch detection (YIN), scoring, voice effects. No I/O. |
| `crates/koq-audio` | Audio engine (WASAPI), recording, live monitoring, latency. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Decoding and loudness, SQLite database and recordings, new songs. |
| `crates/koq-api` | The only part Flutter sees ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | The Flutter interface. |
| `supabase/` | The online ranking: database, access rules and the function that checks each score. |

Kara-o-que? is the new version of the [Python karaoke](https://github.com/ContinenteCNC/Kara-oque).

## License

[MIT](LICENSE). No songs come with the project. Third-party credits in [THIRD_PARTY.md](THIRD_PARTY.md).
