<div align="center">

# 🎤 Kara-o-que?

<a href="https://github.com/ContinenteCNC/kara-o-que-app/releases/latest/download/Kara-o-que-Setup.exe"><img src="docs/img/baixar-it.png" width="560" alt="Scarica qui Kara-o-que? per Windows"></a>

**Il karaoke che mostra la tua voce com'è davvero: una curva continua, non solo "dentro o fuori dal riquadro".**

Compatibile con le canzoni di UltraStar Deluxe · Rust + Flutter · Windows · Gratuito e open source

[Português](README.md) · [English](README.en.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · **Italiano** · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Русский](README.ru.md) · [Українська](README.uk.md)

![Mentre canti: la curva bianca è la voce, i riquadri sono le note](docs/img/cantar-en.png)

</div>

## Perché un altro karaoke?

Nei karaoke di sempre ogni nota diventa un sì o un no: hai preso il riquadro o no. **Kara-o-que?** disegna la tua intonazione **di continuo**, come un oscilloscopio della voce. Si vedono il vibrato, l'arrivo in ritardo su una nota, lo scivolamento da una nota all'altra e quanto eri sopra o sotto. Chi vuole migliorare vede esattamente dove.

## Cosa fa

- 🎶 **Suona le tue canzoni UltraStar** (`.txt` + audio) così come sono, anche in sottocartelle.
- 〰️ **Curva continua della voce**, che va dall'arancione al verde man mano che ti avvicini alla nota. Si vede subito se sei intonato.
- 🔥 **Indicatori di slancio e copertura**, come nel cruscotto di un'auto: scintille, fumo e poi fuoco man mano che prendi le note. Facile, medio o difficile, senza toccare il punteggio.
- 🏆 **Punteggio da 0 a 10.000**, note d'oro, classifica per canzone e cronologia di ogni cantante.
- 📈 **Progressi per canzone**: un grafico con ogni volta che l'hai cantata, per vedere migliorare punteggio e intonazione.
- 🌍 **Classifica mondiale facoltativa**: crea un account e invia i punteggi che vuoi alla classifica su internet. Lì compare solo il tuo nome utente. Senza account tutto funziona offline. Ogni punteggio va con la tua voce registrata, con la tua autorizzazione, e chi ha un account può ascoltare le sessioni degli altri. [Privacy](PRIVACY.md#english).
- 🎙️ **Registra la tua voce** e riascoltala con la base, con riverbero, equalizzatore e compressore. Esporta in MP3 o WAV. Oppure esporta un **video** MP4 con la curva, il testo e il punteggio che sale.
- 🎚️ **Cambia tonalità** (da -6 a +6 semitoni) e **tempo** (dal 50% al 150%) della canzone, insieme o separatamente, per esercitarti o adattarla alla tua voce.
- 🔊 **Stesso volume per tutte le canzoni** e **la tua voce nelle casse**, dal vivo.
- 🎹 **Scale di esercizio**: il programma crea scale (maggiore, minori, pentatoniche, cromatica e modi) in qualsiasi tonalità e ottava, suonate con un pianoforte a coda registrato, e le aggiunge alle tue canzoni. I punteggi contano nella classifica locale e in quella mondiale.
- ✂️ **Canzoni nuove**: separa la voce dalla base con [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- 🎼 **Crea le tue canzoni**: da un video di YouTube o da un file, più il testo, il programma separa la voce, allinea ogni sillaba, misura l’altezza e fa le note. Poi correggi quello che vuoi in un editor di note. Per canzoni in portoghese e inglese.
- 🌐 **In 10 lingue**: portoghese, inglese, spagnolo, francese, tedesco, italiano, olandese, polacco, russo e ucraino.

![Risultato: punteggio, note d'oro, intonazione media e classifica della canzone](docs/img/resultado-en.png)

## Installare

L'installer per Windows (`Kara-o-que-Setup.exe`, ~33 MB) non chiede i diritti di amministratore e propone di installare Ultimate Vocal Remover, che separa la voce e cambia tonalità. **Nessuna canzone inclusa**: usa le tue. Scarica l'installer più recente da [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Guida

Un giro di tutto quello che fa il programma, nell'ordine in cui ti servirà. In basso, ogni schermata mostra cosa si può fare: basta un clic.

### 1. Installare e aprire

1. Avvia `Kara-o-que-Setup.exe`. Chiede la lingua, installa nella tua cartella utente (senza permessi di amministratore) e propone di installare **Ultimate Vocal Remover (UVR)**. UVR è facoltativo, ma senza di lui il programma non cambia la tonalità e non separa la voce delle canzoni nuove. L'installatore suggerisce già la versione giusta per la tua scheda video.
2. La barra laterale ha quattro sezioni: **Canta**, **Registrazioni**, **Punteggi** e **Impostazioni**. Fai clic su una per aprirla. **Chiudi il programma** è in fondo alla barra. Lo schermo intero si attiva in **Impostazioni > Aspetto e lingua**.
3. Usa le cuffie. Con le casse, il microfono sente la musica e il rilevatore si confonde.
4. Quando esce una nuova versione, il programma ti avvisa all'apertura. Fai clic su **Scarica e installa**: scarica, verifica e apre il programma di installazione. Canzoni, punteggi, registrazioni e impostazioni restano come sono.

### 2. Aggiungere le tue canzoni

Il programma legge le canzoni nel formato di **UltraStar Deluxe**: una cartella per canzone, con il `.txt` (note e testo) e l'audio che indica.

1. In **Impostazioni > Canzoni e separazione > Cartella delle canzoni**, scegli la cartella dove sono le tue canzoni. Anche le sottocartelle contano, e puoi avere più cartelle.
2. In **Canta**, ogni canzone mostra il suo stato:
   - **Pronta**: ha la canzone, la voce separata e la base.
   - **Senza voce separata**: si può cantare, ma senza la curva della voce originale e senza abbassare la voce.
   - **Senza audio** o **Errore nel .txt**: manca il file audio o il `.txt` ha un errore (il messaggio indica la riga).
3. Il campo di ricerca, in alto, cerca per titolo, artista o un pezzo del testo. I filtri in alto mostrano **Tutte**, **Pronte**, **Duetti**, **Mai cantate**, **Con record** e **Scale**.

Non hai ancora canzoni? Vedi il punto 10.

![Canzoni: l'elenco con lo stato di ciascuna](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Regolare l'audio una volta

In **Impostazioni > Audio**:

- **Microfono** e **Uscita audio**: scegli i tuoi dispositivi. Se uno viene scollegato con il programma aperto, avvisa e lo riprende quando lo ricolleghi.
- **Calibra audio**: appoggia un lato delle cuffie al microfono e resta in silenzio per 14 secondi. Il programma suona brevi suoni e misura il ritardo tra il suono che esce e quello che torna dal microfono. Così la tua curva si allinea alle note. Ripeti se cambi microfono, cuffie o scheda audio.
- **Compensazione del ritardo**: il ritardo misurato dalla calibrazione; puoi regolarlo a mano se la curva sembra ancora in anticipo o in ritardo.
- **Stesso volume per tutte le canzoni**: compensa canzoni registrate più forti o più piano (attivo di default).
- **Modalità audio**: come l’audio arriva alla scheda. **Windows normale** funziona insieme agli altri programmi. **Windows esclusivo** (predefinito in una nuova installazione) riduce molto il ritardo della tua voce nelle cuffie, ma gli altri programmi restano senza audio finché è in uso. **ASIO (avanzato)** è per schede con un proprio driver, o con [ASIO4ALL](https://asio4all.org/), che è gratuito. Dopo aver cambiato modalità o dimensione del blocco, calibra l’audio.

![Impostazioni > Audio: microfono, uscita, livello della voce, ritardo e calibrazione](docs/img/tutorial-en/11-configuracoes-audio.png)

In **Impostazioni > Microfono e rilevamento**:

- **Sensibilità del microfono**: il volume minimo che conta come voce. Se la curva sparisce quando canti piano, abbassala; se compare con il rumore della stanza, alzala.
- **Accetta qualsiasi ottava**: cantare la stessa nota un'ottava sopra o sotto vale lo stesso (attivo di default, come in UltraStar). Utile quando la voce della canzone è in un registro diverso dal tuo.

### 4. Scegliere la canzone e prepararsi

Fai clic sulla canzone, in **Canta**, e appare la schermata **Prima di cantare**:

- **Tonalità**: da -6 a +6 semitoni, perché la canzone stia nella tua voce. Le note salgono o scendono con lei. La prima volta in una tonalità nuova, UVR impiega circa un minuto a preparare l'audio; poi resta salvato. Il programma ricorda la tonalità di ogni utente per ogni canzone.
- **Tempo**: dal 50% al 150% dell'originale, a passi di 5, senza cambiare la tonalità. Tonalità e tempo si possono cambiare insieme. Testo, note e punteggio seguono la canzone. Come per la tonalità, la prima volta richiede circa un minuto.
- In un'altra tonalità o un altro tempo il punteggio resta **solo nella cronologia**, fuori dalla classifica locale e mondiale: la classifica confronta tutti sulla canzone originale.
- **Registra la mia voce**: salva la tua voce, senza la musica, per ascoltarla dopo. C'è un limite di spazio (in **Impostazioni > Registrazioni**); oltre, le registrazioni più vecchie vengono cancellate, e il programma avvisa prima.
- **Musica** e **Voce originale**: il volume di ciascuna all'inizio. La voce originale bassa fa da guida.
- **Sentire la mia voce nella cassa**: ascolto dal vivo della tua voce dall'uscita del programma, con gli effetti di **Voce ed effetti**. Spegnilo se il tuo microfono ha già un ascolto proprio.

Fai clic su **Continua** per scegliere chi canta, o su **Cambia canzone** per tornare all'elenco.

![Prima di cantare: registrare, ascolto, tonalità e volumi](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. Chi canta?

Dopo **Continua**, l'ultima schermata prima del canto chiede chi canta, per ogni canzone. Fai clic su un utente e la canzone comincia. Chi ha cantato per ultimo è già scelto: in quel caso basta un clic su **Canta**. **Indietro** riporta a **Prima di cantare**. Ogni **utente** ha i suoi punteggi, record e registrazioni.

- **Nuovo utente** chiede un account della **classifica mondiale**: fai clic su **Accedi con un account** se ne hai già uno, o su **Crea account**. L'utente prende il nome utente pubblico dell'account, e i suoi punteggi possono andare nella classifica di tutti. Più persone possono stare, ciascuna nel proprio account, sullo stesso computer.
- Per cantare senza account usa l'**Ospite**, sempre nell'elenco: i suoi punteggi restano solo nella cronologia.
- Il clic destro su un utente apre le opzioni: **Accedi a un account** (un utente locale va online e tiene tutta la sua cronologia) e **Rinomina**.
- Sulla scheda, la nuvola verde vuol dire account collegato. La nuvola grigia barrata vuol dire che l'utente ha un account ma nessuno vi ha fatto l'accesso su questo computer: i punteggi aspettano in coda fino al prossimo accesso.
- Per togliere un utente dall'elenco, usa **Impostazioni > Utenti**. I suoi punteggi e registrazioni restano, e aggiungere lo stesso nome recupera tutto.

![Chi canta? Utenti locali e un utente con account (nuvola verde)](docs/img/tutorial-en/01-usuarios.png)

### 6. Mentre canti

- I **riquadri** sono le note della canzone: l'altezza del riquadro è la nota, la lunghezza è la durata. I riquadri **d'oro** valgono il doppio.
- La **curva bianca** è la tua voce, disegnata sempre. Dove prendi la nota, il riquadro e la curva cambiano colore: **verde** proprio al centro della nota, poi **arancione** vicino al limite. Usa il colore per sapere se sei intonato. In un vibrato le strisce sono normali. Per disattivarlo, usa **Colori delle note prese** in **Impostazioni > Volumi iniziali**.
- Gli **indicatori** nell'angolo sono solo per divertimento e non cambiano il punteggio. Lo **slancio** sale a ogni riquadro preso e scende a ogni errore; la **copertura** è quanto degli ultimi riquadri hai cantato intonato. Gli indicatori e la curva fanno scintille, poi fumo, poi fuoco. In **difficile**, un errore azzera lo slancio. Difficoltà e dimensione sono in **Impostazioni > Volumi iniziali**; la difficoltà resta salvata con la sessione, e chi ascolta vede quello che hai visto tu.
- La **curva della voce originale** (quando la canzone ha la voce separata) mostra come cantava l'interprete originale. Fai clic su **curva originale**, in basso, per mostrarla o nasconderla.
- Il pulsante in alto a sinistra **mette in pausa e riprende**.
- La **barra sotto il testo** mostra tutta la canzone. Fai clic su un punto per andarci.
- In basso, i segni **−** e **+** accanto a **musica**, **voce originale** e **voce nella cassa** cambiano ogni volume senza smettere di cantare.
- Per uscire a metà, fai clic su **ferma**, in basso. Il programma chiede prima: puoi continuare, oppure scegliere per esempio **Ricomincia** o **Salva ed esci**.

![Mentre canti: la curva bianca è la voce, i riquadri sono le note](docs/img/cantar-en.png)

**Come si calcola il punteggio.** Molte volte al secondo il programma confronta la tua voce con la nota di quell'istante. Prendi la nota quando sei a meno di mezzo semitono dal suo centro. Ogni nota vale per il tempo in cui ci sei rimasto; quelle d'oro pesano il doppio; le note *freestyle* e *rap* non contano. Il punteggio finale va da 0 a 10.000 e considera tutta la canzone: saltare parti o fermarsi prima lo abbassa. Se hai cantato meno dell'80% delle note, la sessione conta come **allenamento**.

### 7. Risultato

Alla fine compaiono il punteggio, le note d'oro, l'intonazione media (quanto sei rimasto vicino al centro delle note), la riga migliore e la classifica della canzone.

- **Salva e invia alla classifica mondiale** è il pulsante principale quando il punteggio può andare alla classifica mondiale (l'utente ha un account e supera il punteggio che ha già lì). Il punteggio va insieme alla tua voce registrata e alla curva di ciò che hai cantato. Prima, una finestra spiega cosa viene inviato e, se la canzone è stata creata qui, propone di condividere anche le note e il testo. Con **Non chiedere più** spuntata, la volta dopo va subito; per tornare indietro, usa **Chiedi di nuovo** in Impostazioni > Classifica mondiale.
- **Salva soltanto** (o **Salva**, quando il punteggio non può andare alla classifica mondiale) conserva il punteggio solo sul tuo computer. **Scarta** butta via la sessione. Se hai saltato delle parti, puoi scegliere **Salva in classifica** o **Salva fuori classifica** (solo nella cronologia).
- **Canta di nuovo** ricomincia la stessa canzone, con la stessa persona.
- **Progressi** mostra il grafico dei tuoi punteggi in quella canzone (vedi il passo 8).

Contano per i record solo le canzoni intere, senza salti e che non sono allenamento. Saltare in avanti o indietro in una parte senza note, come l'introduzione o un assolo, non conta come salto.

![Risultato: punteggio, note d'oro, intonazione media e classifica della canzone](docs/img/resultado-en.png)

### 8. Punteggi

La sezione **Punteggi** ha tre schede; fai clic su una:

- **Cronologia**: tutte le sessioni, dalla più recente. Il pulsante in alto filtra per utente. Fai clic su una sessione per ascoltarne la registrazione. La nuvola di ogni riga mostra lo stato nella classifica mondiale: si può inviare (grigia), in coda, inviata (verde) o rifiutata. Fai clic sulla nuvola di una sessione che può partire per inviarla; sulle altre, ferma il mouse sopra per sapere il motivo.
- **Locale**: le canzoni con il 1° posto di questo computer; fai clic su una canzone e la sua top compare accanto, con il pulsante **Progressi**.
- **Mondiale**: la classifica di tutti. A sinistra, l'elenco generale delle canzoni con quante persone le hanno cantate e chi è 1°; i pulsanti **Tutte** e **Solo le mie** filtrano l'elenco. A destra, la top 20 della canzone scelta, con gli utenti di questo computer evidenziati e la loro posizione anche fuori dalla top. Ogni persona compare con il suo risultato migliore. Il triangolo accanto a un punteggio suona quella sessione con la canzone del tuo computer; serve un account. Se la canzone non è sul computer, il programma crea la scala, scarica la stessa versione di USDB o suona solo la voce. **Togli**, sui punteggi degli account di questo computer, leva dalla classifica mondiale l'intera sessione: punteggio, voce e curva. **Condividi**, in **Note e testo**, compare sulle canzoni che hai creato su questo computer con un link di YouTube: se accetti, chi ascolta una sessione può preparare la canzone sul proprio computer. **Smetti di condividere** la toglie subito.

**Progressi**: in **Locale** o nel risultato, fai clic su **Progressi** per vedere un punto per ogni volta che hai cantato la canzone, con la data sotto, il record in evidenza e la linea di tendenza. I pulsanti cambiano la misura:

- **Punteggio**: da 0 a 10.000.
- **Intonazione**: la distanza tipica tra la tua voce e la nota. Più in alto nel grafico, più vicino.
- **Note cantate**: in quante note si è sentita la tua voce.

Fai clic su un punto per ascoltare la registrazione di quel giorno. Le sessioni che non si possono confrontare sono attenuate e fuori dalla linea, con il motivo sotto: canzone fermata a metà, altra tonalità o altro tempo, microfono muto.

![Punteggi > Cronologia: le sessioni e la nuvola di ciascuna](docs/img/tutorial-en/09-placar-historico.png)

![Punteggi > Locale](docs/img/tutorial-en/08-placar-recordes.png)

![Punteggi > Mondiale: l'elenco generale e la top della canzone, con l'utente di questo computer evidenziato](docs/img/tutorial-en/10-placar-online.png)

### 9. Ascoltare le registrazioni

Nella sezione **Registrazioni** (o facendo clic su una riga della Cronologia), fai clic su una registrazione per ascoltarla:

- Suona la tua voce con la base, nella tonalità in cui hai cantato, con la curva della tua voce.
- Il pulsante in alto a sinistra mette in pausa e riprende. Fai clic sulla barra sotto il testo per andare in un altro punto della canzone.
- In basso, **−** e **+** cambiano il volume della tua voce, della musica e della voce originale, e **indietro** riporta all'elenco.
- Il pulsante **Effetti**, in alto, apre il pannello con riverbero, equalizzatore, compressione e volume della voce. Il file registrato tiene sempre la tua voce originale; gli effetti valgono solo all'ascolto e all'esportazione.
- Fai clic su **esporta**, in basso, per salvare la voce con la musica o solo la voce, in MP3 o WAV, così come suona (con i volumi e gli effetti del momento). Oppure un **video** MP4 (1080p o 720p, a 60 o 30 fotogrammi al secondo) con la curva, il testo e il punteggio che sale: richiede qualche minuto e UVR installato.
- Per cancellare una registrazione, raggiungila nell'elenco con le frecce in basso e fai clic su **cancella**. Il programma chiede conferma, e il punteggio resta nella cronologia.
- **Manca la canzone**: la canzone non è più sul computer. All'apertura, il programma crea di nuovo la scala o propone di scaricare la stessa versione di USDB; se non conosce la versione, suona solo la voce.

![Registrazioni: le registrazioni di ogni utente](docs/img/tutorial-en/06-gravacoes.png)

![Ascolto di una registrazione, con la curva della voce e il pulsante degli effetti](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. Canzoni nuove

In **Canta**, fai clic su **Aggiungi canzoni**. Ci sono due strade: **Ce l’ho già o voglio scaricarla pronta**, per le canzoni UltraStar che esistono già, e **Crea da zero**, per fare una canzone che nessuno ha ancora fatto (vedi sotto).

![Aggiungi canzoni: le due strade](docs/img/tutorial-en/13-adicionar-caminhos.png)

In **Ce l’ho già o voglio scaricarla pronta**:

1. **Cerca su USDB** cerca su [USDB](https://usdb.animux.de/), il sito con note e testi di UltraStar, dentro il programma (serve un account gratuito del sito; si può creare dal programma). **Apri USDB** apre il sito nel browser, se preferisci scaricare lì il `.txt`.
2. **Apri la cartella** apre la cartella di ingresso. Metti lì il `.txt`.
3. **Prepara**: il programma scarica l'audio di YouTube indicato nel `.txt` (tag `#VIDEO`), separa la voce dalla base con UVR e mette la canzone pronta nella tua cartella delle canzoni. La barra mostra l'avanzamento e il tempo che manca.

![Aggiungi canzoni: USDB, cartella di ingresso e preparare](docs/img/tutorial-en/05-adicionar-musicas.png)

**Cerca su USDB**: entra con il tuo account del sito (**Ricorda su questo PC** salva la password in Gestione credenziali di Windows; dopo il campo mostra solo punti e il programma aspetta che tu clicchi su **Entra**). Cerca per artista e titolo; **Altre opzioni di ricerca** offre gli stessi campi del sito (edizione, lingua, genere, anno, autore, ordine, canzoni per pagina, solo con note dorate, solo verificate [SC]). Clicca una canzone per metterla in **coda**: il programma aspetta il conto alla rovescia che il sito chiede prima di ogni download, come nel browser (chi ha caricato canzoni proprie su USDB aspetta meno), e il `.txt` va da solo nella cartella di ingresso. Con **Prepara automaticamente le nuove canzoni** (Impostazioni > Canzoni e separazione, attivo di default), ogni canzone passa subito alla preparazione: gli audio di YouTube si scaricano insieme (fino a 5 di default) e la voce viene separata una canzone alla volta. La coda continua anche se esci dalla schermata o chiudi il programma. Appare compressa in una riga; fai clic sul titolo per vedere l’elenco.

![Cerca su USDB: altre opzioni e la coda con il conto alla rovescia del sito](docs/usdb/3-buscar-en.png)

> **USDB a tuo rischio.** Kara-o-que? non fa parte di USDB e aspetta ancora l’autorizzazione dello staff del sito. Il programma si comporta come una persona che usa il sito: cerca e scarica solo ciò che chiedi, una richiesta alla volta con almeno 1 secondo tra l’una e l’altra, rispetta l’attesa di ogni download e si ferma se il sito rifiuta o cambia. Per spegnere tutto, metti `"usdb": {"enabled": false}` nel `config.json` della cartella dei dati.

La prima volta chiede di scaricare **yt-dlp** e **Deno** (68 MB, per leggere YouTube) e il modello di separazione (913 MB), sempre dai siti ufficiali e controllando ogni file. Scarica solo canzoni che hai il diritto di usare; l'audio resta sul tuo computer.

**Video con limite di età?** In **Impostazioni > Canzoni e separazione > Account YouTube**, scegli il browser dove hai fatto l'accesso a YouTube (**Firefox** è il più affidabile; su Windows, Chrome ed Edge di solito bloccano la lettura) o un file `cookies.txt` esportato da un'estensione. L'accesso si usa solo durante il download; il programma non salva né invia nulla.

In **Impostazioni > Canzoni e separazione > Modello di separazione** puoi cambiare il modello di UVR. Quello predefinito è MB-Roformer-Kim; altri modelli si installano dallo stesso UVR. Con una scheda video NVIDIA, una canzone di 4 minuti richiede circa un minuto e mezzo; solo con il processore, molto di più.

![Impostazioni > Canzoni e separazione: cartelle, UVR e account YouTube](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Crea da zero**: fai clic su **Crea una canzone** e compila:

1. Incolla il **Link di YouTube** e fai clic su **Leggi il video**: il programma compila il titolo e l’artista e cerca già il testo nel database libero [LRCLIB](https://lrclib.net/). Se non c’è, incolla il testo, una frase per riga. Puoi usare anche un file audio del tuo computer.
2. Fai clic su **Crea**. Il programma separa la voce con UVR, ascolta quello che viene cantato e mostra il testo completo, con i ritornelli ripetuti. Controllalo e fai clic su **Fai le note**.
3. La canzone pronta appare in **Canta**. Fai clic su **Modifica le note**, nella sua riga, per correggerla: trascina una nota per cambiarne l’altezza o la posizione, trascina le estremità per cambiarne la durata e fai clic destro per eliminarla. Ogni correzione viene salvata subito, e **Torna alle note del programma** le annulla tutte. Lo stesso pulsante c’è per le canzoni di USDB e per quelle portate da te: il file originale non cambia e le correzioni diventano una versione “modificata” con una classifica propria.

La prima volta il programma scarica i modelli di analisi da [Hugging Face](https://huggingface.co/): 1,62 GB per ascoltare il testo e 1,26 GB per ogni lingua. Restano sul tuo computer, e tutta l’analisi avviene lì. Con una scheda video servono alcuni minuti per canzone. Le note vengono bene, ma non perfette: ascoltale e correggile. **Criteri dell’analisi** è per chi vuole cambiare i numeri dell’analisi.

![Crea una canzone: il link, il testo e la lingua](docs/img/tutorial-en/14-criar-musica.png)

![Editor di note: i riquadri, la curva della voce e il testo](docs/img/tutorial-en/15-editor-de-notas.png)

**Scale di esercizio**: in **Canta**, fai clic su **Crea scala** e scegli la scala (maggiore, minore naturale, armonica o melodica, pentatonica maggiore o minore, cromatica, o i modi dorico, frigio, lidio, misolidio e locrio), la tonica, l’ottava, l’estensione (1 o 2 ottave), la direzione (sale, scende, o sale e scende), la durata di ogni nota, lo spazio tra le note, le ripetizioni, la **pausa per respirare** tra l’una e l’altra (da 0,5 a 5 secondi) e il suono: **Pianoforte** (il [Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) di Alexander Holm, CC-BY 3.0, accordato dal programma in temperamento equabile) o **Sintetizzato**. Lo schermo mostra le note e la durata totale. **Crea e apri** fa il resto: il programma scrive il `.txt` UltraStar e l’audio in `Scale di esercizio`, nella tua cartella delle canzoni, e apre la scala per cantare. Una scala con le stesse note e gli stessi tempi non viene ricreata: si apre quella esistente. Le scale che cambiano solo nella pausa condividono la stessa classifica. I punteggi sulle scale contano nella classifica locale e possono andare in quella mondiale, come per qualsiasi canzone.

### 11. Le impostazioni, una per una

| Categoria | Cosa contiene |
| --- | --- |
| **Audio** | Microfono, uscita audio, calibra audio, stesso volume per tutte le canzoni. |
| **Microfono e rilevamento** | Sensibilità, accetta qualsiasi ottava. |
| **Voce ed effetti** | Ascolto della voce nella cassa e il suo volume; riverbero (stanza piccola, palco o chiesa), equalizzatore (bassi, medi, acuti), compressione, taglia il rimbombo grave e il volume della voce registrata. Valgono per l'ascolto dal vivo e per ascoltare ed esportare le registrazioni. |
| **Volumi iniziali** | I volumi di musica, voce originale e tua voce all'inizio del canto e all'ascolto delle registrazioni; mostrare la curva originale; indicatori di slancio e copertura, con difficoltà e dimensione; colori delle note prese; unire i buchi brevi della curva. |
| **Registrazioni** | Iniziare con la registrazione attiva, spazio massimo, cartelle delle registrazioni e di esportazione. |
| **Canzoni e separazione** | Cartelle delle canzoni, UVR e modello di separazione, account YouTube. |
| **Aspetto e lingua** | Lingua (10 scelte o quella di Windows), schermo intero, versione. |
| **Classifica mondiale** | Invia tutti i punteggi automaticamente, un solo interruttore per tutti gli account (spento di default), e la coda di invio. |
| **Utenti** | L'elenco degli utenti, per togliere quelli che non usi più. |

### 12. Dove stanno i tuoi dati

- Punteggi, utenti e impostazioni: `%APPDATA%\Kara-o-que`. Disinstallare il programma non li cancella.
- Registrazioni ed esportazioni: nelle cartelle scelte in **Impostazioni > Registrazioni**.
- Accesso alla classifica mondiale: nella **Gestione credenziali di Windows**, una voce per account. La password non viene mai salvata, solo il token che rinnova l'accesso. **Esci** cancella la voce.
- Alla classifica mondiale vanno solo il nome utente, il paese (se ne scegli uno), la canzone (artista, titolo, le note che danno punti e il numero USDB, se c'è), il riepilogo del punteggio e la tua voce con la curva di ciò che hai cantato, solo con la tua autorizzazione. L'audio non viene mai inviato. Il testo solo se condividi le note di una canzone che hai creato nel programma. Dettagli in [Privacy](PRIVACY.md#english).

### 13. Quando qualcosa non va

- **La curva non compare o si interrompe spesso**: controlla il microfono in **Impostazioni > Audio** (c'è un indicatore di livello) e abbassa la **Sensibilità del microfono**. Mentre canti, il pallino accanto al tuo nome diventa verde quando il programma sente la tua voce.
- **La curva è in anticipo o in ritardo rispetto alle note**: ripeti **Calibra audio**.
- **La curva salta di un'ottava**: lascia attivo **Accetta qualsiasi ottava**.
- **La canzone non cambia tonalità, non separa la voce o non esporta il video**: manca UVR. Fai clic su **Installa UVR** nel messaggio stesso o in **Impostazioni > Canzoni e separazione**: il programma sceglie la versione giusta per la tua scheda video, la scarica e apre l'installazione. Puoi scaricarlo anche dalla [pagina di UVR](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **Il microfono o le cuffie sono stati scollegati**: il programma va in pausa e avvisa. Ricollegali e fai clic sul pulsante per riprendere, in alto a sinistra: la canzone riprende dall'inizio della riga.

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
| `crates/koq-core` | UltraStar, rilevamento dell'altezza (SwiftF0), punteggio, effetti voce. Senza I/O. |
| `crates/koq-audio` | Motore audio (WASAPI), registrazione, ascolto dal vivo, latenza. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Decodifica e volume, database SQLite e registrazioni, canzoni nuove. |
| `crates/koq-studio`, `koq-hear`, `koq-create` | Creare canzoni: l’analisi che fa le note, le reti che ascoltano la voce e la coda. |
| `crates/koq-api` | L'unica parte che Flutter vede ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | L'interfaccia in Flutter. |
| `supabase/` | La classifica mondiale: database, regole di accesso e la funzione che controlla ogni punteggio. |

Kara-o-que? è la nuova versione del [karaoke in Python](https://github.com/ContinenteCNC/Kara-oque).

## Sostenere

Kara-o-que? è gratuito e open source, e resterà così. Se ti è stato utile e vuoi sostenerne lo sviluppo, puoi farlo su [Ko-fi](https://ko-fi.com/continentecnc). È facoltativo: nulla nel programma dipende da questo.

## Licenza

[MIT](LICENSE). Il progetto non include canzoni. Componenti di terzi in [THIRD_PARTY.md](THIRD_PARTY.md).
