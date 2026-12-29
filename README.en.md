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
- 〰️ **Continuous pitch curve** that goes from orange to green as you get closer to the note, so you see right away whether you are in tune.
- 🔥 **Momentum and coverage gauges**, like a car dashboard: they throw sparks, smoke and catch fire as you hit the notes. Easy, medium or hard, without touching the score.
- 🏆 **Score from 0 to 10,000**, golden notes, per-song scoreboard and each user's history.
- 📈 **Progress per song**: a chart with every time you sang it, to see your score and tuning improve.
- 🌍 **Optional world ranking**: create an account and send the scores you choose to the internet scoreboard. Several people can each be signed in to their own account on the same PC, and the program shows everyone's scoreboard. Only your username shows there. Without an account, everything works offline. Each score goes with your recorded voice, with your permission, and anyone with an account can listen to other people's sessions. [Privacy](PRIVACY.md#english).
- 🎙️ **Record your voice** and play it back with the instrumental, with reverb, EQ and compressor. Export to MP3 or WAV. Or export an MP4 **video** with the curve, the lyrics and the score going up.
- 🎚️ **Change the key** (-6 to +6 semitones) and the **tempo** (50% to 150%) of the song, together or separately, to practice or fit your voice.
- 🔊 **Same loudness for every song** and **live monitoring of your voice** through the speakers.
- 🎹 **Practice scales**: the program generates scales (major, minors, pentatonics, chromatic and modes) in any key and octave, played on a recorded grand piano, and adds them to your songs. Scores count on the local and world rankings.
- ✂️ **New songs**: splits the voice from the instrumental with [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- 🎼 **Create your own songs**: from a YouTube video or a file, plus the lyrics, the program separates the voice, fits each syllable, measures the pitch and makes the notes. Then you fix whatever you like in a note editor. For songs in Portuguese and English.
- 🌐 **In 10 languages**: Portuguese, English, Spanish, French, German, Italian, Dutch, Polish, Russian and Ukrainian.

![Result: score, golden notes, average tuning and the song's scoreboard](docs/img/resultado-en.png)

## Install

The Windows installer (`Kara-o-que-Setup.exe`, ~33 MB) needs no administrator rights and offers to install Ultimate Vocal Remover, which splits the voice and changes the key. **No songs are included**: bring your own. Download the latest installer from [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Tutorial

A tour of everything the program does, in the order you will need it. The footer of each screen shows what you can do there, and you just click it.

### 1. Install and open

1. Run `Kara-o-que-Setup.exe`. It asks for the language, installs into your user folder (no administrator rights) and offers to install **Ultimate Vocal Remover (UVR)**. UVR is optional, but without it the program can't change the key or split the voice of new songs. The installer suggests the right version for your graphics card.
2. The sidebar has four sections: **Sing**, **Recordings**, **Scores** and **Settings**. Click one to open it. **Close the program** is at the bottom of the bar. Full screen is in **Settings > Look and language**.
3. Use headphones. With speakers, the microphone hears the music and the detector gets confused.
4. When a new version comes out, the program tells you when it opens. Click **Download and install**: it downloads, checks and opens the installer. Your songs, scores, recordings and settings stay as they are.

### 2. Add your songs

The program reads songs in the **UltraStar Deluxe** format: one folder per song, with the `.txt` (notes and lyrics) and the audio it points to.

1. In **Settings > Songs and separation > Songs folder**, pick the folder where your songs are. Subfolders are included, and you can have several folders.
2. In **Sing**, each song shows its state:
   - **Ready**: it has the song, the separate vocals and the instrumental.
   - **No separate vocals**: you can sing it, but without the original voice curve and without turning the vocals down.
   - **No audio** or **Error in the .txt**: the audio file is missing or the `.txt` has an error (the message gives the line).
3. The search box at the top searches by title, artist or a piece of the lyrics. The filters at the top show **All**, **Ready**, **Duets**, **Never sung**, **With a record** and **Scales**.

No songs yet? See step 10.

![Songs: the list with the state of each one](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Set up the audio once

In **Settings > Audio**:

- **Microphone** and **Audio output**: choose your devices. If one of them is unplugged while the program is open, it tells you and goes back to it when you plug it in again.
- **Calibrate audio**: hold one side of the headphones against the microphone and stay quiet for 14 seconds. The program plays short sounds and measures the delay between the sound going out and coming back through the microphone. This lines up your curve with the notes. Do it again if you change microphone, headphones or sound card.
- **Delay compensation**: the delay measured by the calibration; you can adjust it by hand if the curve still looks early or late.
- **Same volume for every song**: evens out songs that were recorded louder or quieter (on by default).
- **Sound mode**: how the sound reaches your sound card. **Standard Windows** works alongside other programs. **Exclusive Windows** (the default on a new installation) greatly reduces the lag of your voice in the headphones, but other programs have no sound while it is in use. **ASIO (advanced)** is for sound cards with their own driver, or with [ASIO4ALL](https://asio4all.org/), which is free. After changing the mode or the block size, calibrate the audio.

![Settings > Audio: microphone, output, voice level, delay and calibration](docs/img/tutorial-en/11-configuracoes-audio.png)

In **Settings > Microphone and detection**:

- **Microphone sensitivity**: the minimum volume that counts as voice. If the curve disappears when you sing softly, lower it; if it shows up with room noise, raise it.
- **Accept any octave**: singing the same note an octave higher or lower also counts (on by default, as in UltraStar). Useful when the song's voice is in a different range from yours.

### 4. Pick the song and get ready

Click the song in **Sing** and the **Before you sing** screen appears:

- **Key**: -6 to +6 semitones, so the song fits your voice. The notes move with it. The first time in a new key, UVR takes about a minute to prepare the audio; after that it is kept. The program remembers each user's key for each song.
- **Tempo**: 50% to 150% of the original, in steps of 5, without changing the key. Key and tempo can change at the same time. Lyrics, notes and score follow the song. As with the key, the first time takes about a minute to prepare.
- In another key or tempo, the score stays **in the history only**, off the local and world rankings: the scoreboard compares everyone singing the original song.
- **Record my voice**: keeps your voice, without the music, to listen to later. There is a space limit (in **Settings > Recordings**); past it, the oldest recordings are deleted, and the program warns you first.
- **Music** and **Original voice**: the volume of each at the start. The original voice, kept low, works as a guide.
- **Hear my voice on the speaker**: live monitoring of your voice through the program's output, with the **Voice and effects** settings. Turn it off if your microphone already has its own monitoring.

Click **Continue** to choose who is singing, or **Change song** to go back to the list.

![Before you sing: record, monitoring, key and volumes](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. Who is singing?

After **Continue**, the last screen before singing asks who is singing, for every song. Click a user and the song starts. Whoever sang last is already selected: for them, just click **Sing**. **Back** returns to **Before you sing**. Each **user** has their own scores, records and recordings.

- **New user** asks for a **world ranking** account: click **Sign in with an account** if you have one, or **Create account**. The user takes the account's public username, and their scores can go to everyone's scoreboard. Several people can each be signed in to their own account on the same computer.
- To sing without an account, use the **Guest**, always in the list: their scores stay in the history only.
- Right-click a user for the options: **Sign in to an account** (a local user goes online and keeps all their history) and **Rename**.
- On the card, a green cloud means the account is connected. A grey, crossed-out cloud means the user has an account but nobody is signed in to it on this computer: scores wait in the queue until someone signs in again.
- To remove a user from the list, use **Settings > Users**. Their scores and recordings are kept, and adding the same name brings everything back.

![Who is singing? Local users and a user with an account (green cloud)](docs/img/tutorial-en/01-usuarios.png)

### 6. Singing

- The **boxes** are the song's notes: the box height is the pitch, the length is the duration. **Golden** boxes are worth double.
- The **white curve** is your voice, drawn all the time. Where you hit the note, the box and the curve change color: **green** right at the center, turning **orange** near the edge of what counts as a hit. Use the color to know whether you are in tune. Stripes during vibrato are normal. To turn it off, use **Hit colors** in **Settings > Starting volumes**.
- The **gauges** in the corner are just for fun and do not change the score. **Momentum** rises with every box you hit and falls with every miss; **coverage** is how much of the latest boxes you sang in tune. The gauges and the curve throw sparks, then smoke, then fire. On **hard**, one miss resets momentum. Difficulty and size are in **Settings > Starting volumes**; the difficulty is kept with the session, so whoever listens sees what you saw.
- The **original voice curve** (when the song has separate vocals) shows how the original singer did it. Click **original curve** in the footer to show or hide it.
- The button in the top left corner **pauses and resumes**.
- The **bar under the lyrics** shows the whole song. Click a point on it to go there.
- In the footer, the **−** and **+** signs next to **music**, **original voice** and **voice on speaker** change each volume while you keep singing.
- To leave midway, click **stop** in the footer. The program asks first: you can go on, **Restart** or **Save and leave**, for example.

![Singing: the white curve is the voice, the boxes are the notes](docs/img/cantar-en.png)

**How the score works.** Many times per second the program compares your voice with the note of that moment. You hit it when you are within half a semitone of the center of the note. Each note counts by the time you stayed on it; golden notes weigh double; *freestyle* and *rap* notes don't count. The final score goes from 0 to 10,000 and covers the whole song: skipping parts or stopping early lowers it. If you sang less than 80% of the notes, the session counts as **practice**.

### 7. Result

At the end you see the score, the golden notes, the average tuning (how close you stayed to the center of the notes), the best line and the song's scoreboard.

- **Save and send to the world ranking** is the main button when the score can go to the world ranking (the user has an account and the score beats the one already there). The score goes together with your recorded voice and the curve of what you sang. First, a window explains what is sent and, if the song was created here, offers to share the notes and lyrics too. With **Don’t ask again** checked, next time it goes straight away; to undo that, use **Ask again** in Settings > World ranking.
- **Save only** (or **Save**, when the score can’t go to the world ranking) keeps the score only on your computer. **Discard** throws the session away. If you skipped parts, you can choose **Save on the scoreboard** or **Save off the scoreboard** (history only).
- **Sing again** starts the same song again, with the same person.
- **Progress** shows the chart of your scores on this song (see step 8).

Only whole songs, with no skips and not practice, count for records. Skipping forward or back over a part with no notes, such as the intro or a solo, does not count as a skip.

![Result: score, golden notes, average tuning and the song's scoreboard](docs/img/resultado-en.png)

### 8. Scores

The **Scores** section has three tabs; click one:

- **History**: every session, newest first. The button at the top filters by user. Click a session to hear its recording. The cloud on each line shows its state in the world ranking: can be sent (grey), queued, sent (green) or refused. Click the cloud of a session that can go to send it; on the others, rest the mouse on it to see why.
- **Local**: the songs with this computer's 1st place; click a song and its top list appears next to it, with the **Progress** button.
- **World**: everyone's scoreboard. On the left, the overall list of songs with how many people sang them and who is 1st; the **All** and **Only mine** buttons filter the list. On the right, the top 20 of the chosen song, with this computer's users highlighted and their position even when they are outside the top. Each person shows up with their best result. The triangle next to a score plays that session with the song on your computer; it needs an account. If the song isn't on the computer, the program creates the scale, downloads the same USDB version or plays the voice only. **Remove**, on the scores of this computer's accounts, takes the whole session off the world ranking: score, voice and curve. **Share**, under **Notes and lyrics**, appears on songs you created on this computer with a YouTube link: if you say yes, anyone who listens to a session of it can set the song up on their own computer. **Stop sharing** takes it down right away.

**Progress**: in **Local** or on the result, click **Progress** to see one point for each time you sang the song, with the date below, the record highlighted and the trend line. The buttons change the measure:

- **Score**: from 0 to 10,000.
- **Tuning**: the typical distance between your voice and the note. Higher on the chart means closer.
- **Notes sung**: in how many notes your voice was heard.

Click a point to hear that day's recording. Sessions that can't be compared are dimmed and off the line, with the reason below: song stopped midway, another key or tempo, muted microphone.

![Scores > History: the sessions and the cloud of each one](docs/img/tutorial-en/09-placar-historico.png)

![Scores > Local](docs/img/tutorial-en/08-placar-recordes.png)

![Scores > World: the overall list and the song's top, with this computer's user highlighted](docs/img/tutorial-en/10-placar-online.png)

### 9. Play back recordings

In the **Recordings** section (or by clicking a History line), click a recording to listen:

- Plays your voice with the instrumental, in the key you sang, with your voice curve.
- The button in the top left corner pauses and resumes. Click the bar under the lyrics to go to another point of the song.
- In the footer, **−** and **+** change the volume of your voice, the music and the original voice, and **back** returns to the list.
- The **Effects** button at the top opens the panel with reverb, EQ, compression and the voice volume. The recorded file always keeps your original voice; effects only apply when listening and exporting.
- Click **export** in the footer to save the voice with the music or the voice only, as MP3 or WAV, as it is playing (with the current volumes and effects). Or an MP4 **video** (1080p or 720p, at 60 or 30 frames per second) with the curve, the lyrics and the score going up: it takes a few minutes and needs UVR installed.
- To delete a recording, move through the list to it with the arrows in the footer and click **delete**. The program asks you to confirm, and the score stays in the history.
- **Song missing**: the song is no longer on the computer. When you open the recording, the program creates the scale again or offers to download the same USDB version; if it doesn't know the version, it plays the voice only.

![Recordings: each user's recordings](docs/img/tutorial-en/06-gravacoes.png)

![Playing a recording, with the voice curve and the effects button](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. New songs

In **Sing**, click **Add songs**. There are two ways: **I have it or want to download it ready**, for UltraStar songs that already exist, and **Create from scratch**, to make a song nobody has made yet (see below).

![Add songs: the two ways](docs/img/tutorial-en/13-adicionar-caminhos.png)

In **I have it or want to download it ready**:

1. **Search USDB** searches [USDB](https://usdb.animux.de/), the site with UltraStar notes and lyrics, inside the program (it needs a free account on the site; you can create one from the program). **Open USDB** opens the site in the browser, if you prefer to download the `.txt` there.
2. **Open the folder** opens the input folder. Put the `.txt` there.
3. **Prepare**: the program downloads the YouTube audio named in the `.txt` (`#VIDEO` tag), splits the voice from the instrumental with UVR and puts the finished song in your songs folder. The bar shows the progress and the time left.

![Add songs: USDB, input folder and prepare](docs/img/tutorial-en/05-adicionar-musicas.png)

**Search USDB**: sign in with your account on the site (**Remember on this PC** keeps the password in the Windows Credential Manager; after that the box only shows dots and the program waits for you to click **Sign in**). Search by artist and title; **More search options** brings the same fields as the site (edition, language, genre, year, creator, order, songs per page, only with golden notes, only checked [SC]). Click a song to add it to the **queue**: the program waits the countdown the site asks for before each download, as in the browser (people who uploaded their own songs to USDB wait less), and the `.txt` goes into the input folder by itself. With **Prepare new songs automatically** (Settings > Songs and separation, on by default), each song goes straight to preparation: YouTube audio downloads run together (up to 5 by default) and the voice is separated one song at a time. The queue keeps going if you leave the screen or close the program. It shows collapsed in one line; click its title to see the list.

![Search USDB: more options and the queue with the site's countdown](docs/usdb/3-buscar-en.png)

> **USDB at your own risk.** Kara-o-que? is not part of USDB and is still waiting for the site team's approval. The program behaves like a person using the site: it only searches and downloads what you ask for, one request at a time at least 1 second apart, respects each download's wait and stops if the site refuses or changes. To turn it all off, put `"usdb": {"enabled": false}` in `config.json` in the data folder.

The first time, it asks to download **yt-dlp** and **Deno** (68 MB, to read YouTube) and the separation model (913 MB), always from the official sites and checking each file. Only download songs you have the right to use; the audio stays on your computer.

**Age-restricted video?** In **Settings > Songs and separation > YouTube account**, choose the browser where you are signed in to YouTube (**Firefox** is the most reliable; on Windows, Chrome and Edge usually block reading) or a `cookies.txt` file exported by an extension. The login is used only while downloading; the program doesn't keep or send anything.

In **Settings > Songs and separation > Separation model** you can change the UVR model. The default is MB-Roformer-Kim; other models are installed through UVR itself. With an NVIDIA graphics card, a 4-minute song takes about a minute and a half; with the processor alone, much longer.

![Settings > Songs and separation: folders, UVR and YouTube account](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Create from scratch**: click **Create a song** and fill it in:

1. Paste the **YouTube link** and click **Read the video**: the program fills in the title and the artist and looks for the lyrics in the free [LRCLIB](https://lrclib.net/) database. If they are not there, paste the lyrics, one phrase per line. You can also use an audio file from your computer.
2. Click **Create**. The program separates the voice with UVR, listens to what is sung and shows the full lyrics, with the repeated choruses. Check them and click **Make the notes**.
3. The finished song appears in **Sing**. Click **Edit notes** on its row to fix it: drag a note to change its pitch or place, drag its ends to change its length, and right-click to delete it. Every fix is saved at once, and **Back to the program's notes** undoes them all. The same button is there for songs from USDB and songs you brought in: the original file does not change, and your corrections become an “edited” version with its own scoreboard.

The first time, the program downloads the analysis models from [Hugging Face](https://huggingface.co/): 1.62 GB to hear the lyrics and 1.26 GB for each language. They stay on your computer, and the whole analysis runs there. With a graphics card it takes a few minutes per song. The notes come out good but not perfect: listen and fix them. **Analysis criteria** is for those who want to change the numbers behind the analysis.

![Create a song: the link, the lyrics and the language](docs/img/tutorial-en/14-criar-musica.png)

![Note editor: the boxes, the voice curve and the lyrics](docs/img/tutorial-en/15-editor-de-notas.png)

**Practice scales**: in **Sing**, click **Create scale** and choose the scale (major, natural, harmonic or melodic minor, major or minor pentatonic, chromatic, or the Dorian, Phrygian, Lydian, Mixolydian and Locrian modes), the key, the octave, the range (1 or 2 octaves), the direction (up, down, or up and down), the length of each note, the gap between notes, the repetitions, the **pause to breathe** between them (0.5 to 5 seconds) and the sound: **Piano** (the [Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) by Alexander Holm, CC-BY 3.0, tuned by the program to equal temperament) or **Synthesized**. The screen shows the notes and the total length. **Create and open** does the rest: the program writes the UltraStar `.txt` and the audio to `Practice scales` inside your songs folder and opens the scale to sing. A scale with the same notes and timing is not created again: the existing one opens. Scales that differ only in the pause share the same scoreboard. Scores on a scale count on the local ranking and can go to the world one, like any song.

### 11. Settings, one by one

| Category | What it has |
| --- | --- |
| **Audio** | Microphone, audio output, calibrate audio, same volume for every song. |
| **Microphone and detection** | Sensitivity, accept any octave. |
| **Voice and effects** | Voice monitoring on the speaker and its volume; reverb (small room, stage or church), EQ (bass, mids, treble), compression, cut low rumble and the recorded voice volume. They apply to live monitoring and to playing and exporting recordings. |
| **Starting volumes** | The volumes of music, original voice and your voice when singing starts and when playing recordings; show the original curve; momentum and coverage gauges, with their difficulty and size; hit colors; bridge short gaps in the curve. |
| **Recordings** | Start with recording on, maximum space, recordings and export folders. |
| **Songs and separation** | Songs folders, UVR and separation model, YouTube account. |
| **Look and language** | Language (10 options or the Windows one), full screen, version. |
| **World ranking** | Send every score automatically, one switch for every account (off by default), and the sending queue. |
| **Users** | The list of users, to remove the ones you no longer use. |

### 12. Where your data lives

- Scores, users and settings: `%APPDATA%\Kara-o-que`. Uninstalling the program doesn't delete them.
- Recordings and exports: in the folders chosen in **Settings > Recordings**.
- World ranking login: in the **Windows Credential Manager**, one entry per account. The password is never stored, only the token that renews the login. **Sign out** deletes the entry.
- The world ranking only receives the username, the country (if you choose one), the song (artist, title, the notes that score and its USDB number, when there is one), the score summary and your voice with the curve of what you sang, only with your permission. The audio is never sent. The lyrics are only sent if you share the notes of a song you created in the program. Details in [Privacy](PRIVACY.md#english).

### 13. When something goes wrong

- **The curve doesn't show or breaks a lot**: check the microphone in **Settings > Audio** (there is a level meter) and lower the **Microphone sensitivity**. While singing, the dot next to your name turns green when the program hears your voice.
- **The curve is early or late compared to the notes**: run **Calibrate audio** again.
- **The curve jumps an octave**: keep **Accept any octave** on.
- **The song doesn't change key, split the voice or export video**: UVR is missing. Click **Install UVR** in the message itself or in **Settings > Songs and separation**: the program picks the right version for your graphics card, downloads it and opens the installer. You can also get it from the [UVR page](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **The microphone or headphones were unplugged**: the program pauses and tells you. Plug them in again and click the resume button in the top left corner: the song resumes from the start of the line.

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
| `crates/koq-core` | UltraStar, pitch detection (SwiftF0), scoring, voice effects. No I/O. |
| `crates/koq-audio` | Audio engine (WASAPI), recording, live monitoring, latency. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Decoding and loudness, SQLite database and recordings, new songs. |
| `crates/koq-studio`, `koq-hear`, `koq-create` | Creating songs: the analysis that makes the notes, the networks that hear the voice, and the queue. |
| `crates/koq-api` | The only part Flutter sees ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | The Flutter interface. |
| `supabase/` | The world ranking: database, access rules and the function that checks each score. |

Kara-o-que? is the new version of the [Python karaoke](https://github.com/ContinenteCNC/Kara-oque).

## Support

Kara-o-que? is free and open source, and it will stay that way. If it helped you and you'd like to support its development, you can do so on [Ko-fi](https://ko-fi.com/continentecnc). It's optional: nothing in the app depends on it.

## License

[MIT](LICENSE). No songs come with the project. Third-party credits in [THIRD_PARTY.md](THIRD_PARTY.md).
