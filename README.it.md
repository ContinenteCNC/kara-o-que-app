<div align="center">

# 🎤 Kara-o-que?

**Il karaoke che mostra la tua voce com'è davvero: una curva continua, non solo "dentro o fuori dal riquadro".**

Compatibile con le canzoni di UltraStar Deluxe · Rust + Flutter · Windows · Gratuito e open source

[Português](README.md) · [English](README.en.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · **Italiano**

![Mentre canti: la curva bianca è la voce, i riquadri sono le note](docs/img/cantar-en.png)

</div>

## Perché un altro karaoke?

Nei karaoke di sempre ogni nota diventa un sì o un no: hai preso il riquadro o no. **Kara-o-que?** disegna la tua intonazione **di continuo**, come un oscilloscopio della voce. Si vedono il vibrato, l'arrivo in ritardo su una nota, lo scivolamento da una nota all'altra e quanto eri sopra o sotto. Chi vuole migliorare vede esattamente dove.

## Cosa fa

- 🎶 **Suona le tue canzoni UltraStar** (`.txt` + audio) così come sono, anche in sottocartelle.
- 〰️ **Curva continua della voce**, con lancetta dell'intonazione e "centri in verde" per vedere subito cosa ha fatto punti.
- 🏆 **Punteggio da 0 a 10.000**, note d'oro, classifica per canzone e cronologia di ogni cantante.
- 🌍 **Classifica online facoltativa**: crea un account e invia i punteggi che vuoi alla classifica su internet. Lì compare solo il tuo nome utente. Senza account tutto funziona offline. [Privacy](PRIVACY.md#english).
- 🎙️ **Registra la tua voce** e riascoltala con la base, con riverbero, equalizzatore e compressore. Esporta in MP3 o WAV.
- 🎚️ **Cambia tonalità** (da -6 a +6 semitoni) per adattarla alla tua voce.
- 🔊 **Stesso volume per tutte le canzoni** e **la tua voce nelle casse**, dal vivo.
- ✂️ **Canzoni nuove**: separa la voce dalla base con [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Tutto con tastiera o mouse**, in 10 lingue: portoghese, inglese, spagnolo, francese, tedesco, italiano, olandese, polacco, russo e ucraino.

![Risultato: punteggio, note d'oro, intonazione media e classifica della canzone](docs/img/resultado-en.png)

## Installare

L'installer per Windows (`Kara-o-que-Setup.exe`, ~14 MB) non chiede i diritti di amministratore e propone di installare Ultimate Vocal Remover, che separa la voce e cambia tonalità. **Nessuna canzone inclusa**: usa le tue. Finché non c'è una versione pubblicata in *Releases*, puoi compilarlo (sotto).

## Compilare su Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

Lo script installa Rust, Flutter, Visual Studio Build Tools e il generatore del ponte Rust ↔ Flutter. Build Tools chiede i diritti di amministratore e occupa qualche GB sul disco di sistema. In un nuovo terminale:

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

L'installer nasce da `installer\build.ps1` (serve [Inno Setup 6](https://jrsoftware.org/isinfo.php)).

## Com'è fatto

| Parte | Cosa fa |
| --- | --- |
| `crates/koq-core` | UltraStar, rilevamento dell'altezza (YIN), punteggio, effetti voce. Senza I/O. |
| `crates/koq-audio` | Motore audio (WASAPI), registrazione, ascolto dal vivo, latenza. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Decodifica e volume, database SQLite e registrazioni, canzoni nuove. |
| `crates/koq-api` | L'unica parte che Flutter vede ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | L'interfaccia in Flutter. |
| `supabase/` | La classifica online: database, regole di accesso e la funzione che controlla ogni punteggio. |

Kara-o-que? è la nuova versione del [karaoke in Python](https://github.com/ContinenteCNC/Kara-oque).

## Licenza

[MIT](LICENSE). Il progetto non include canzoni. Componenti di terzi in [THIRD_PARTY.md](THIRD_PARTY.md).
