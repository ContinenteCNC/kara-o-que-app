<div align="center">

# 🎤 Kara-o-que?

**Le karaoké qui montre votre voix telle qu'elle est : une courbe continue, pas seulement "dans la case ou à côté".**

Compatible avec les chansons d'UltraStar Deluxe · Rust + Flutter · Windows · Gratuit et open source

[Português](README.md) · [English](README.en.md) · [Deutsch](README.de.md) · [Español](README.es.md) · **Français** · [Italiano](README.it.md)

![En chantant : la courbe blanche est la voix, les cases sont les notes](docs/img/cantar-en.png)

</div>

## Pourquoi un karaoké de plus ?

Dans les karaokés habituels, chaque note devient un oui ou un non : dans la case ou pas. **Kara-o-que?** dessine votre justesse **en continu**, comme un oscilloscope de la voix. On voit le vibrato, l'arrivée en retard sur une note, le glissement d'une note à l'autre et de combien vous étiez au-dessus ou en dessous. Pour progresser, vous voyez exactement où.

## Ce qu'il fait

- 🎶 **Joue vos chansons UltraStar** (`.txt` + audio) telles quelles, dans des sous-dossiers.
- 〰️ **Courbe continue de la voix**, avec aiguille de justesse et "réussites en vert" pour voir tout de suite ce qui a rapporté des points.
- 🏆 **Score de 0 à 10 000**, notes dorées, classement par chanson et historique de chaque chanteur.
- 🌍 **Classement en ligne facultatif** : créez un compte et envoyez les scores de votre choix au classement sur internet. Seul votre nom d'utilisateur y apparaît. Sans compte, tout fonctionne hors ligne. [Confidentialité](PRIVACY.md#english).
- 🎙️ **Enregistrez votre voix** et réécoutez-la avec l'instrumental, avec réverbération, égaliseur et compresseur. Export en MP3 ou WAV.
- 🎚️ **Changez la tonalité** (de -6 à +6 demi-tons) pour l'adapter à votre voix.
- 🔊 **Même volume pour toutes les chansons** et **retour de votre voix dans les enceintes**, en direct.
- ✂️ **Nouvelles chansons** : sépare la voix de l'instrumental avec [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Tout au clavier ou à la souris**, en 10 langues : portugais, anglais, espagnol, français, allemand, italien, néerlandais, polonais, russe et ukrainien.

![Résultat : score, notes dorées, justesse moyenne et classement de la chanson](docs/img/resultado-en.png)

## Installer

L'installateur Windows (`Kara-o-que-Setup.exe`, ~14 Mo) ne demande pas les droits d'administrateur et propose d'installer Ultimate Vocal Remover, qui sépare la voix et change la tonalité. **Aucune chanson n'est fournie** : utilisez les vôtres. Tant qu'aucune version n'est publiée dans *Releases*, vous pouvez le compiler (ci-dessous).

## Compiler sous Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

Le script installe Rust, Flutter, Visual Studio Build Tools et le générateur du pont Rust ↔ Flutter. Build Tools demande les droits d'administrateur et occupe quelques Go sur le disque système. Dans un nouveau terminal :

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

L'installateur sort de `installer\build.ps1` (nécessite [Inno Setup 6](https://jrsoftware.org/isinfo.php)).

## Sous le capot

| Partie | Rôle |
| --- | --- |
| `crates/koq-core` | UltraStar, détection de hauteur (YIN), score, effets de voix. Sans E/S. |
| `crates/koq-audio` | Moteur audio (WASAPI), enregistrement, retour en direct, latence. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Décodage et volume, base SQLite et enregistrements, nouvelles chansons. |
| `crates/koq-api` | La seule partie visible par Flutter ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | L'interface Flutter. |
| `supabase/` | Le classement en ligne : base, règles d'accès et la fonction qui vérifie chaque score. |

Kara-o-que? est la nouvelle version du [karaoké en Python](https://github.com/ContinenteCNC/Kara-oque).

## Licence

[MIT](LICENSE). Aucune chanson n'accompagne le projet. Composants tiers dans [THIRD_PARTY.md](THIRD_PARTY.md).
