<div align="center">

# 🎤 Kara-o-que?

<a href="https://github.com/ContinenteCNC/kara-o-que-app/releases/latest/download/Kara-o-que-Setup.exe"><img src="docs/img/baixar-en.png" width="560" alt="Download Kara-o-que? for Windows here"></a>

**The karaoke that shows your voice as it really is: a continuous curve, not just "inside or outside the box".**

Plays UltraStar Deluxe songs · Rust + Flutter · Windows · Free and open source

[Português](README.md) · **English** · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Русский](README.ru.md) · [Українська](README.uk.md)

![Singing: the white curve is the voice, the boxes are the notes](docs/img/cantar-en.png)

</div>

## Why another karaoke?

In the usual karaoke games, each note becomes a yes or no: you hit the box or you didn't. **Kara-o-que?** draws your pitch **all the time**, like an oscilloscope for your voice. You can see the vibrato, the late arrival on a note, the slide from one note to the next and how far above or below you were. If you want to improve, you see exactly where.

## What it does

- 🎶 **Plays your UltraStar songs** (`.txt` + audio) as they are, in subfolders.
- 〰️ **Continuous pitch curve**, with a tuning needle and "hits in green" to see right away what scored.
- 🔥 **Momentum and coverage gauges**, like a car dashboard: they throw sparks, smoke and catch fire as you hit the notes. Easy, medium or hard, without touching the score.
- 🏆 **Score from 0 to 10,000**, golden notes, per-song scoreboard and each user's history.
- 🌍 **Optional world ranking**: create an account and send the scores you choose to the internet scoreboard. Several people can each be signed in to their own account on the same PC, and the program shows everyone's scoreboard. Only your username shows there. Without an account, everything works offline. Each score goes with your recorded voice, with your permission, and anyone with an account can listen to other people's sessions. [Privacy](PRIVACY.md#english).
- 🎙️ **Record your voice** and play it back with the instrumental, with reverb, EQ and compressor. Export to MP3 or WAV. Or export an MP4 **video** with the curve, the lyrics and the score going up.
- 🎚️ **Change the key** (-6 to +6 semitones) and the **tempo** (50% to 150%) of the song, together or separately, to practice or fit your voice.
- 🔊 **Same loudness for every song** and **live monitoring of your voice** through the speakers.
- 🎹 **Practice scales**: the program generates scales (major, minors, pentatonics, chromatic and modes) in any key and octave, played on a recorded grand piano, and adds them to your songs. Scores count on the local and world rankings.
- ✂️ **New songs**: splits the voice from the instrumental with [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Everything by keyboard or mouse**, in 10 languages: Portuguese, English, Spanish, French, German, Italian, Dutch, Polish, Russian and Ukrainian.

![Result: score, golden notes, average tuning and the song's scoreboard](docs/img/resultado-en.png)

## Install

The Windows installer (`Kara-o-que-Setup.exe`, ~18 MB) needs no administrator rights and offers to install Ultimate Vocal Remover, which splits the voice and changes the key. **No songs are included**: bring your own. Download the latest installer from [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Tutorial

A tour of everything the program does, in the order you will need it. Everything works with the keyboard or the mouse; each screen lists its keys at the bottom.

### 1. Install and open

1. Run `Kara-o-que-Setup.exe`. It asks for the language, installs into your user folder (no administrator rights) and offers to install **Ultimate Vocal Remover (UVR)**. UVR is optional, but without it the program can't change the key or split the voice of new songs. The installer suggests the right version for your graphics card.
2. The main screen has four sections: **Songs**, **Recordings**, **Scores** and **Settings**. `Ctrl+1` to `Ctrl+4` jump to each of them from any screen. `F11` toggles full screen. **Close the program** is at the bottom of the sidebar.
3. Use headphones. With speakers, the microphone hears the music and the detector gets confused.
4. When a new version comes out, the program tells you when it opens. Click **Download and install**: it downloads, checks and opens the installer. Your songs, scores, recordings and settings stay as they are.

### 2. Add your songs

The program reads songs in the **UltraStar Deluxe** format: one folder per song, with the `.txt` (notes and lyrics) and the audio it points to.

1. In **Settings > Songs and separation > Songs folder**, pick the folder where your songs are. Subfolders are included, and you can have several folders.
2. In **Songs**, each song shows its state:
   - **Ready**: it has the song, the separate vocals and the instrumental.
   - **No separate vocals**: you can sing it, but without the original voice curve and without turning the vocals down.
   - **No audio** or **Error in the .txt**: the audio file is missing or the `.txt` has an error (the message gives the line).
3. `Ctrl+F` searches by title, artist or a piece of the lyrics. The filters at the top show **All**, **Ready**, **Duets**, **Never sung**, **With a record** and **Scales**.

No songs yet? See step 10.

![Songs: the list with the state of each one](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Set up the audio once

In **Settings > Audio**:

- **Microphone** and **Audio output**: choose your devices. If one of them is unplugged while the program is open, it tells you and goes back to it when you plug it in again.
- **Calibrate audio**: hold one side of the headphones against the microphone and stay quiet for 14 seconds. The program plays short sounds and measures the delay between the sound going out and coming back through the microphone. This lines up your curve with the notes. Do it again if you change microphone, headphones or sound card.
- **Delay compensation**: the delay measured by the calibration; you can adjust it by hand if the curve still looks early or late.
- **Same volume for every song**: evens out songs that were recorded louder or quieter (on by default).

![Settings > Audio: microphone, output, voice level, delay and calibration](docs/img/tutorial-en/11-configuracoes-audio.png)

In **Settings > Microphone and detection**:

- **Microphone sensitivity**: the minimum volume that counts as voice. If the curve disappears when you sing softly, lower it; if it shows up with room noise, raise it.
- **Accept any octave**: singing the same note an octave higher or lower also counts (on by default, as in UltraStar). Useful when the song's voice is in a different range from yours.
- **Detection strictness**: advanced. Higher follows the voice more closely, with more octave errors. The default is 0.15.

### 4. Pick the song and get ready

Pick the song in **Songs** (`Enter` or a click) and the **Before you sing** screen appears. `Tab` moves between fields and `←` `→` adjust them:

- **Key**: -6 to +6 semitones, so the song fits your voice (`+` and `−` change it too). The notes move with it. The first time in a new key, UVR takes about a minute to prepare the audio; after that it is kept. The program remembers each user's key for each song.
- **Tempo**: 50% to 150% of the original, in steps of 5 (`,` and `.` change it too), without changing the key. Key and tempo can change at the same time. Lyrics, notes and score follow the song. As with the key, the first time takes about a minute to prepare.
- In another key or tempo, the score stays **in the history only**, off the local and world rankings: the scoreboard compares everyone singing the original song.
- **Record my voice** (`G`): keeps your voice, without the music, to listen to later. There is a space limit (in **Settings > Recordings**); past it, the oldest recordings are deleted, and the program warns you first.
- **Music** and **Original voice**: the volume of each at the start. The original voice, kept low, works as a guide.
- **Hear my voice on the speaker**: live monitoring of your voice through the program's output, with the **Voice and effects** settings. Turn it off if your microphone already has its own monitoring.

`Enter` goes on to choosing who is singing. `Esc` goes back to change the song.

![Before you sing: record, monitoring, key and volumes](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. Who is singing?

After **Continue**, the last screen before singing asks who is singing, for every song. Whoever sang last is already selected: `Enter` or a click on a user starts the song. `Esc` goes back to **Before you sing**. Each **user** has their own scores, records and recordings.

- **N** (*New user*) asks for an account: sign in to an existing one or create one. To sing without an account, use the **Guest**, always in the list: their scores stay in the history only.
- **E** (*Sign in with an account*) and **C** (*Create account*) use a **world ranking** account. The user takes the account's public username, and their scores can go to everyone's scoreboard. Several people can each be signed in to their own account on the same computer.
- Right-click a user (or press the **Menu** key) for the options: **Sign in to an account** (a local user goes online and keeps all their history) and **Rename**.
- On the card, a green cloud means the account is connected. A grey, crossed-out cloud means the user has an account but nobody is signed in to it on this computer: scores wait in the queue until someone signs in again.
- To remove a user from the list, use **Settings > Users**. Their scores and recordings are kept, and adding the same name brings everything back.

![Who is singing? Local users and a user with an account (green cloud)](docs/img/tutorial-en/01-usuarios.png)

### 6. Singing

- The **boxes** are the song's notes: the box height is the pitch, the length is the duration. **Golden** boxes are worth double.
- The **white curve** is your voice, drawn all the time. With **Hits in green** on, the box and the curve turn green where you hit the note.
- The **tuning needle** shows -1 to +1 semitone from the center of the note: above the center you are sharp; below, flat. It is off by default; `P` shows it.
- The **gauges** in the corner are just for fun and do not change the score. **Momentum** rises with every box you hit and falls with every miss; **coverage** is how much of the latest boxes you sang in tune. The gauges and the curve throw sparks, then smoke, then fire. On **hard**, one miss resets momentum. Difficulty and size are in **Settings > Starting volumes**; the difficulty is kept with the session, so whoever listens sees what you saw.
- The **original voice curve** (when the song has separate vocals) shows how the original singer did it.

![Singing: the white curve is the voice, the boxes are the notes](docs/img/cantar-en.png)

Keys while singing:

| Key | What it does |
| --- | --- |
| `Space` | Pause and resume |
| `←` `→` | Back or forward one line |
| `M`, `V`, `G` | Turn down the music, the original voice or your voice on the speaker (with `Shift`, turn up) |
| `C` | Show or hide the original voice curve |
| `P` | Show or hide the tuning needle |
| `L` | Hits in green on or off |
| `D` | Diagnostics panel: microphone level, what the detector hears and the settings in use |
| `Esc` or `R` | Pause and ask: continue, restart, save and leave, or leave |

**How the score works.** Many times per second the program compares your voice with the note of that moment. You hit it when you are within half a semitone of the center of the note. Each note counts by the time you stayed on it; golden notes weigh double; *freestyle* and *rap* notes don't count. The final score goes from 0 to 10,000 and covers the whole song: skipping parts or stopping early lowers it. If you sang less than 80% of the notes, the session counts as **practice**.

### 7. Result

At the end you see the score, the golden notes, the average tuning (how close you stayed to the center of the notes), the best line and the song's scoreboard.

- **S** saves on the scoreboard. **F** saves off the scoreboard (it stays in the history but doesn't count for records). **D** discards.
- **O** sends it to the world ranking (when the user has an account). The score goes together with your recorded voice and the curve of what you sang, and the program asks first; without the voice, the score doesn't go. If you already have an equal or higher score there, the button is grey.
- **C** sings again.

Only whole songs, with no skips and not practice, count for records.

![Result: score, golden notes, average tuning and the song's scoreboard](docs/img/resultado-en.png)

### 8. Scores

The **Scores** section has three tabs (`Tab` switches):

- **History**: every session, newest first. `←` `→` filter by user. `Enter` plays that session's recording. The cloud on each line shows its state in the world ranking: can be sent (grey), queued, sent (green) or refused; **O** sends the chosen session, and on a session that can't go it explains why.
- **Local**: the songs with this computer's 1st place; `↑` `↓` choose and the song's top list appears. **O** opens the same song in the world ranking.
- **World**: everyone's scoreboard. On the left, the overall list of songs with how many people sang them and who is 1st; `←` `→` switch between **All** and **Only mine**. On the right, the top 20 of the chosen song, with this computer's users highlighted and their position even when they are outside the top. Each person shows up with their best result. The triangle next to a score (or **O**) plays that session with the song on your computer; it needs an account. If the song isn't on the computer, the program creates the scale, downloads the same USDB version or plays the voice only. **Remove** (or `Del`), on the scores of this computer's accounts, takes the whole session off the world ranking: score, voice and curve.

![Scores > History: the sessions and the cloud of each one](docs/img/tutorial-en/09-placar-historico.png)

![Scores > Local](docs/img/tutorial-en/08-placar-recordes.png)

![Scores > World: the overall list and the song's top, with this computer's user highlighted](docs/img/tutorial-en/10-placar-online.png)

### 9. Play back recordings

In the **Recordings** section (or with `Enter` on a History line):

- Plays your voice with the instrumental, in the key you sang, with your voice curve.
- `G`, `M` and `V` change the volume of your voice, the music and the original voice. `←` `→` jump between lines. `C` shows the original curve.
- `T` turns the **effects** on and off (reverb, EQ, compression and the extra voice volume). `F` adjusts the effects. The recorded file always keeps your original voice; effects only apply when listening and exporting.
- `E` **exports**: voice and music or voice only, as MP3 or WAV, as it is playing (with the current volumes and effects). Or an MP4 **video** (1080p or 720p, at 60 or 30 frames per second) with the curve, the lyrics and the score going up: it takes a few minutes and needs UVR installed.
- `Delete` deletes the recording, after confirming. The score stays in the history.
- **Song missing**: the song is no longer on the computer. When you open the recording, the program creates the scale again or offers to download the same USDB version; if it doesn't know the version, it plays the voice only.

![Recordings: each user's recordings](docs/img/tutorial-en/06-gravacoes.png)

![Playing a recording, with the volume, effects and export keys](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. New songs

In **Songs > Add songs** (`Ctrl+N`):

1. **B** searches [USDB](https://usdb.animux.de/), the site with UltraStar notes and lyrics, inside the program (it needs a free account on the site; you can create one from the program). **U** opens the site in the browser, if you prefer to download the `.txt` there.
2. **P** opens the **input folder**. Put the `.txt` there.
3. **Enter** prepares it: the program downloads the YouTube audio named in the `.txt` (`#VIDEO` tag), splits the voice from the instrumental with UVR and puts the finished song in your songs folder. The bar shows the progress and the time left.

![Add songs: USDB, input folder and prepare](docs/img/tutorial-en/05-adicionar-musicas.png)

**Search USDB**: sign in with your account on the site (**Remember on this PC** keeps the password in the Windows Credential Manager; after that the box only shows dots and the program waits for you to click **Sign in**). Search by artist and title; **More search options** brings the same fields as the site (edition, language, genre, year, creator, order, songs per page, only with golden notes, only checked [SC]). Click a song to add it to the **queue**: the program waits the countdown the site asks for before each download, as in the browser (people who uploaded their own songs to USDB wait less), and the `.txt` goes into the input folder by itself. With **Prepare new songs automatically** (Settings > Songs and separation, on by default), each song goes straight to preparation: YouTube audio downloads run together (up to 5 by default) and the voice is separated one song at a time. The queue keeps going if you leave the screen or close the program. It shows collapsed in one line; click its title to see the list.

![Search USDB: more options and the queue with the site's countdown](docs/usdb/3-buscar-en.png)

> **USDB at your own risk.** Kara-o-que? is not part of USDB and is still waiting for the site team's approval. The program behaves like a person using the site: it only searches and downloads what you ask for, one request at a time at least 1 second apart, respects each download's wait and stops if the site refuses or changes. To turn it all off, put `"usdb": {"enabled": false}` in `config.json` in the data folder.

The first time, it asks to download **yt-dlp** and **Deno** (68 MB, to read YouTube) and the separation model (913 MB), always from the official sites and checking each file. Only download songs you have the right to use; the audio stays on your computer.

**Age-restricted video?** In **Settings > Songs and separation > YouTube account**, choose the browser where you are signed in to YouTube (**Firefox** is the most reliable; on Windows, Chrome and Edge usually block reading) or a `cookies.txt` file exported by an extension. The login is used only while downloading; the program doesn't keep or send anything.

In **Settings > Songs and separation > Separation model** you can change the UVR model. The default is MB-Roformer-Kim; other models are installed through UVR itself. With an NVIDIA graphics card, a 4-minute song takes about a minute and a half; with the processor alone, much longer.

![Settings > Songs and separation: folders, UVR and YouTube account](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Practice scales**: in **Songs > Create scale** (`Ctrl+E`), choose the scale (major, natural, harmonic or melodic minor, major or minor pentatonic, chromatic, or the Dorian, Phrygian, Lydian, Mixolydian and Locrian modes), the key, the octave, the range (1 or 2 octaves), the direction (up, down, or up and down), the length of each note, the gap between notes, the repetitions and the sound: **Piano** (the [Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) by Alexander Holm, CC-BY 3.0, tuned by the program to equal temperament) or **Synthesized**. The screen shows the notes and the total length. **C** creates it: the program writes the UltraStar `.txt` and the audio to `Practice scales` inside your songs folder and opens the scale to sing. A scale with the same notes and timing is not created again: the existing one opens. Scores on a scale count on the local ranking and can go to the world one, like any song.

### 11. Settings, one by one

| Category | What it has |
| --- | --- |
| **Audio** | Microphone, audio output, calibrate audio, same volume for every song. |
| **Microphone and detection** | Sensitivity, accept any octave, detection strictness. |
| **Voice and effects** | Voice monitoring on the speaker and its volume; reverb (small room, stage or church), EQ (bass, mids, treble), compression, cut low rumble and the recorded voice volume. They apply to live monitoring and to playing and exporting recordings. |
| **Starting volumes** | The volumes of music, original voice and your voice when singing starts and when playing recordings; show the original curve and the needle; momentum and coverage gauges, with their difficulty and size; hits in green; bridge short gaps in the curve. |
| **Recordings** | Start with recording on, maximum space, recordings and export folders. |
| **Songs and separation** | Songs folders, UVR and separation model, YouTube account. |
| **Look and language** | Language (10 options or the Windows one), full screen, version. |
| **World ranking** | Send every score automatically, one switch for every account (off by default), and the sending queue. |
| **Users** | The list of users, to remove the ones you no longer use. |

### 12. Where your data lives

- Scores, users and settings: `%APPDATA%\Kara-o-que`. Uninstalling the program doesn't delete them.
- Recordings and exports: in the folders chosen in **Settings > Recordings**.
- World ranking login: in the **Windows Credential Manager**, one entry per account. The password is never stored, only the token that renews the login. **Sign out** deletes the entry.
- The world ranking only receives the username, the country (if you choose one), the song (artist, title, the notes that score and its USDB number, when there is one), the score summary and your voice with the curve of what you sang, only with your permission. The music and the lyrics are never sent. Details in [Privacy](PRIVACY.md#english).

### 13. When something goes wrong

- **The curve doesn't show or breaks a lot**: check the microphone in **Settings > Audio** (there is a level meter) and lower the **Microphone sensitivity**. The `D` panel shows in green when the detector hears the voice and in red what blocked it.
- **The curve is early or late compared to the notes**: run **Calibrate audio** again.
- **The curve jumps an octave**: keep **Accept any octave** on.
- **The song doesn't change key, split the voice or export video**: UVR is missing. Click **Install UVR** in the message itself or in **Settings > Songs and separation**: the program picks the right version for your graphics card, downloads it and opens the installer. You can also get it from the [UVR page](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **The microphone or headphones were unplugged**: the program pauses and tells you. Plug them in again and press `Space`: the song resumes from the start of the line.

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
| `supabase/` | The world ranking: database, access rules and the function that checks each score. |

Kara-o-que? is the new version of the [Python karaoke](https://github.com/ContinenteCNC/Kara-oque).

## Support

Kara-o-que? is free and open source, and it will stay that way. If it helped you and you'd like to support its development, you can do so on [Ko-fi](https://ko-fi.com/continentecnc). It's optional: nothing in the app depends on it.

## License

[MIT](LICENSE). No songs come with the project. Third-party credits in [THIRD_PARTY.md](THIRD_PARTY.md).
