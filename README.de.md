<div align="center">

# 🎤 Kara-o-que?

**Das Karaoke, das deine Stimme zeigt, wie sie wirklich ist: als durchgehende Kurve, nicht nur "in der Box oder daneben".**

Spielt UltraStar-Deluxe-Songs · Rust + Flutter · Windows · Kostenlos und quelloffen

[Português](README.md) · [English](README.en.md) · **Deutsch** · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md)

![Beim Singen: die weiße Kurve ist die Stimme, die Kästen sind die Noten](docs/img/cantar-en.png)

</div>

## Warum noch ein Karaoke?

In üblichen Karaoke-Spielen wird jede Note zu Ja oder Nein: Box getroffen oder nicht. **Kara-o-que?** zeichnet deine Tonhöhe **die ganze Zeit**, wie ein Oszilloskop für die Stimme. Du siehst das Vibrato, den verspäteten Einsatz, das Gleiten von einer Note zur nächsten und wie weit du darüber oder darunter lagst. Wer besser werden will, sieht genau, wo.

## Was es kann

- 🎶 **Spielt deine UltraStar-Songs** (`.txt` + Audio) so, wie sie sind, auch in Unterordnern.
- 〰️ **Durchgehende Tonhöhenkurve**, mit Stimmnadel und "Treffer in Grün", um sofort zu sehen, was gezählt hat.
- 🏆 **Punkte von 0 bis 10.000**, goldene Noten, Bestenliste pro Song und Verlauf jeder Person.
- 🌍 **Optionale Online-Rangliste**: Konto anlegen und die Ergebnisse, die du willst, an die Internet-Bestenliste senden. Dort steht nur dein Benutzername. Ohne Konto läuft alles offline. [Datenschutz](PRIVACY.md#english).
- 🎙️ **Nimm deine Stimme auf** und hör sie später mit dem Instrumental, mit Hall, Equalizer und Kompressor. Export als MP3 oder WAV.
- 🎚️ **Tonart ändern** (-6 bis +6 Halbtöne), passend zu deiner Stimme.
- 🔊 **Gleiche Lautstärke für alle Songs** und **deine Stimme live über die Lautsprecher**.
- ✂️ **Neue Songs**: trennt Gesang und Instrumental mit [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Alles mit Tastatur oder Maus**, in 10 Sprachen: Portugiesisch, Englisch, Spanisch, Französisch, Deutsch, Italienisch, Niederländisch, Polnisch, Russisch und Ukrainisch.

![Ergebnis: Punkte, goldene Noten, mittlere Intonation und Bestenliste des Songs](docs/img/resultado-en.png)

## Installieren

Der Windows-Installer (`Kara-o-que-Setup.exe`, ~14 MB) braucht keine Administratorrechte und bietet an, Ultimate Vocal Remover zu installieren, der Gesang trennt und die Tonart ändert. **Es sind keine Songs dabei**: Nimm deine eigenen. Solange unter *Releases* nichts veröffentlicht ist, kannst du es selbst bauen (unten).

## Unter Windows bauen

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

Das Skript installiert Rust, Flutter, die Visual Studio Build Tools und den Generator der Rust ↔ Flutter-Brücke. Die Build Tools brauchen Administratorrechte und einige GB auf dem Systemlaufwerk. In einem neuen Terminal:

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

Der Installer entsteht mit `installer\build.ps1` (braucht [Inno Setup 6](https://jrsoftware.org/isinfo.php)).

## Aufbau

| Teil | Aufgabe |
| --- | --- |
| `crates/koq-core` | UltraStar, Tonhöhenerkennung (YIN), Bewertung, Stimmeffekte. Keine Ein-/Ausgabe. |
| `crates/koq-audio` | Audio-Engine (WASAPI), Aufnahme, Live-Monitoring, Latenz. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Dekodierung und Lautheit, SQLite-Datenbank und Aufnahmen, neue Songs. |
| `crates/koq-api` | Der einzige Teil, den Flutter sieht ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | Die Flutter-Oberfläche. |
| `supabase/` | Die Online-Rangliste: Datenbank, Zugriffsregeln und die Funktion, die jedes Ergebnis prüft. |

Kara-o-que? ist die neue Version des [Karaoke in Python](https://github.com/ContinenteCNC/Kara-oque).

## Lizenz

[MIT](LICENSE). Dem Projekt liegen keine Songs bei. Fremde Komponenten in [THIRD_PARTY.md](THIRD_PARTY.md).
