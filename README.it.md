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
- 〰️ **Curva continua della voce**, con lancetta dell'intonazione e "centri in verde" per vedere subito cosa ha fatto punti.
- 🔥 **Indicatori di slancio e copertura**, come nel cruscotto di un'auto: scintille, fumo e poi fuoco man mano che prendi le note. Facile, medio o difficile, senza toccare il punteggio.
- 🏆 **Punteggio da 0 a 10.000**, note d'oro, classifica per canzone e cronologia di ogni cantante.
- 🌍 **Classifica mondiale facoltativa**: crea un account e invia i punteggi che vuoi alla classifica su internet. Lì compare solo il tuo nome utente. Senza account tutto funziona offline. Ogni punteggio va con la tua voce registrata, con la tua autorizzazione, e chi ha un account può ascoltare le sessioni degli altri. [Privacy](PRIVACY.md#english).
- 🎙️ **Registra la tua voce** e riascoltala con la base, con riverbero, equalizzatore e compressore. Esporta in MP3 o WAV. Oppure esporta un **video** MP4 con la curva, il testo e il punteggio che sale.
- 🎚️ **Cambia tonalità** (da -6 a +6 semitoni) e **tempo** (dal 50% al 150%) della canzone, insieme o separatamente, per esercitarti o adattarla alla tua voce.
- 🔊 **Stesso volume per tutte le canzoni** e **la tua voce nelle casse**, dal vivo.
- 🎹 **Scale di esercizio**: il programma crea scale (maggiore, minori, pentatoniche, cromatica e modi) in qualsiasi tonalità e ottava, suonate con un pianoforte a coda registrato, e le aggiunge alle tue canzoni. I punteggi contano nella classifica locale e in quella mondiale.
- ✂️ **Canzoni nuove**: separa la voce dalla base con [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Tutto con tastiera o mouse**, in 10 lingue: portoghese, inglese, spagnolo, francese, tedesco, italiano, olandese, polacco, russo e ucraino.

![Risultato: punteggio, note d'oro, intonazione media e classifica della canzone](docs/img/resultado-en.png)

## Installare

L'installer per Windows (`Kara-o-que-Setup.exe`, ~18 MB) non chiede i diritti di amministratore e propone di installare Ultimate Vocal Remover, che separa la voce e cambia tonalità. **Nessuna canzone inclusa**: usa le tue. Scarica l'installer più recente da [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Guida

Un giro di tutto quello che fa il programma, nell'ordine in cui ti servirà. Tutto funziona con la tastiera o con il mouse; ogni schermata mostra i suoi tasti in basso.

### 1. Installare e aprire

1. Avvia `Kara-o-que-Setup.exe`. Chiede la lingua, installa nella tua cartella utente (senza permessi di amministratore) e propone di installare **Ultimate Vocal Remover (UVR)**. UVR è facoltativo, ma senza di lui il programma non cambia la tonalità e non separa la voce delle canzoni nuove. L'installatore suggerisce già la versione giusta per la tua scheda video.
2. La schermata iniziale ha quattro sezioni: **Canzoni**, **Registrazioni**, **Punteggi** e **Impostazioni**. `Ctrl+1` a `Ctrl+4` portano a ciascuna da qualsiasi schermata. `F11` attiva e disattiva lo schermo intero. **Chiudi il programma** è in fondo alla barra laterale.
3. Usa le cuffie. Con le casse, il microfono sente la musica e il rilevatore si confonde.
4. Quando esce una nuova versione, il programma ti avvisa all'apertura. Fai clic su **Scarica e installa**: scarica, verifica e apre il programma di installazione. Canzoni, punteggi, registrazioni e impostazioni restano come sono.

### 2. Aggiungere le tue canzoni

Il programma legge le canzoni nel formato di **UltraStar Deluxe**: una cartella per canzone, con il `.txt` (note e testo) e l'audio che indica.

1. In **Impostazioni > Canzoni e separazione > Cartella delle canzoni**, scegli la cartella dove sono le tue canzoni. Anche le sottocartelle contano, e puoi avere più cartelle.
2. In **Canzoni**, ogni canzone mostra il suo stato:
   - **Pronta**: ha la canzone, la voce separata e la base.
   - **Senza voce separata**: si può cantare, ma senza la curva della voce originale e senza abbassare la voce.
   - **Senza audio** o **Errore nel .txt**: manca il file audio o il `.txt` ha un errore (il messaggio indica la riga).
3. `Ctrl+F` cerca per titolo, artista o un pezzo del testo. I filtri in alto mostrano **Tutte**, **Pronte**, **Duetti**, **Mai cantate**, **Con record** e **Scale**.

Non hai ancora canzoni? Vedi il punto 10.

![Canzoni: l'elenco con lo stato di ciascuna](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Regolare l'audio una volta

In **Impostazioni > Audio**:

- **Microfono** e **Uscita audio**: scegli i tuoi dispositivi. Se uno viene scollegato con il programma aperto, avvisa e lo riprende quando lo ricolleghi.
- **Calibra audio**: appoggia un lato delle cuffie al microfono e resta in silenzio per 14 secondi. Il programma suona brevi suoni e misura il ritardo tra il suono che esce e quello che torna dal microfono. Così la tua curva si allinea alle note. Ripeti se cambi microfono, cuffie o scheda audio.
- **Compensazione del ritardo**: il ritardo misurato dalla calibrazione; puoi regolarlo a mano se la curva sembra ancora in anticipo o in ritardo.
- **Stesso volume per tutte le canzoni**: compensa canzoni registrate più forti o più piano (attivo di default).

![Impostazioni > Audio: microfono, uscita, livello della voce, ritardo e calibrazione](docs/img/tutorial-en/11-configuracoes-audio.png)

In **Impostazioni > Microfono e rilevamento**:

- **Sensibilità del microfono**: il volume minimo che conta come voce. Se la curva sparisce quando canti piano, abbassala; se compare con il rumore della stanza, alzala.
- **Accetta qualsiasi ottava**: cantare la stessa nota un'ottava sopra o sotto vale lo stesso (attivo di default, come in UltraStar). Utile quando la voce della canzone è in un registro diverso dal tuo.
- **Rigore del rilevamento**: avanzato. Più alto segue meglio la voce, con più errori di ottava. Il valore predefinito è 0,15.

### 4. Scegliere la canzone e prepararsi

Scegli la canzone in **Canzoni** (`Invio` o un clic) e appare la schermata **Prima di cantare**. `Tab` passa da un campo all'altro e `←` `→` regolano:

- **Tonalità**: da -6 a +6 semitoni, perché la canzone stia nella tua voce (anche `+` e `−` la cambiano). Le note salgono o scendono con lei. La prima volta in una tonalità nuova, UVR impiega circa un minuto a preparare l'audio; poi resta salvato. Il programma ricorda la tonalità di ogni utente per ogni canzone.
- **Tempo**: dal 50% al 150% dell'originale, a passi di 5 (anche `,` e `.` lo cambiano), senza cambiare la tonalità. Tonalità e tempo si possono cambiare insieme. Testo, note e punteggio seguono la canzone. Come per la tonalità, la prima volta richiede circa un minuto.
- In un'altra tonalità o un altro tempo il punteggio resta **solo nella cronologia**, fuori dalla classifica locale e mondiale: la classifica confronta tutti sulla canzone originale.
- **Registra la mia voce** (`G`): salva la tua voce, senza la musica, per ascoltarla dopo. C'è un limite di spazio (in **Impostazioni > Registrazioni**); oltre, le registrazioni più vecchie vengono cancellate, e il programma avvisa prima.
- **Musica** e **Voce originale**: il volume di ciascuna all'inizio. La voce originale bassa fa da guida.
- **Sentire la mia voce nella cassa**: ascolto dal vivo della tua voce dall'uscita del programma, con gli effetti di **Voce ed effetti**. Spegnilo se il tuo microfono ha già un ascolto proprio.

`Invio` passa alla scelta di chi canta. `Esc` torna indietro per cambiare canzone.

![Prima di cantare: registrare, ascolto, tonalità e volumi](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. Chi canta?

Dopo **Continua**, l'ultima schermata prima del canto chiede chi canta, a ogni canzone. Chi ha cantato per ultimo è già selezionato: `Invio` o un clic su un utente fa partire la canzone. `Esc` torna a **Prima di cantare**. Ogni **utente** ha i suoi punteggi, record e registrazioni.

- **N** (*Nuovo utente*) chiede un account: accedi a uno esistente o creane uno. Per cantare senza account usa l'**Ospite**, sempre nell'elenco: i suoi punteggi restano solo nella cronologia.
- **E** (*Accedi con un account*) e **C** (*Crea account*) usano un account della **classifica mondiale**. L'utente prende il nome utente pubblico dell'account, e i suoi punteggi possono andare nella classifica di tutti. Più persone possono stare, ciascuna nel proprio account, sullo stesso computer.
- Il clic destro su un utente (o il tasto **Menu**) apre le opzioni: **Accedi a un account** (un utente locale va online e tiene tutta la sua cronologia) e **Rinomina**.
- Sulla scheda, la nuvola verde vuol dire account collegato. La nuvola grigia barrata vuol dire che l'utente ha un account ma nessuno vi ha fatto l'accesso su questo computer: i punteggi aspettano in coda fino al prossimo accesso.
- Per togliere un utente dall'elenco, usa **Impostazioni > Utenti**. I suoi punteggi e registrazioni restano, e aggiungere lo stesso nome recupera tutto.

![Chi canta? Utenti locali e un utente con account (nuvola verde)](docs/img/tutorial-en/01-usuarios.png)

### 6. Mentre canti

- I **riquadri** sono le note della canzone: l'altezza del riquadro è la nota, la lunghezza è la durata. I riquadri **d'oro** valgono il doppio.
- La **curva bianca** è la tua voce, disegnata sempre. Con **Note prese in verde** attivo, riquadro e curva diventano verdi dove prendi la nota.
- La **lancetta dell'intonazione** mostra da -1 a +1 semitono rispetto al centro della nota: sopra il centro sei crescente; sotto, calante. All'inizio è disattivata; `P` la mostra.
- Gli **indicatori** nell'angolo sono solo per divertimento e non cambiano il punteggio. Lo **slancio** sale a ogni riquadro preso e scende a ogni errore; la **copertura** è quanto degli ultimi riquadri hai cantato intonato. Gli indicatori e la curva fanno scintille, poi fumo, poi fuoco. In **difficile**, un errore azzera lo slancio. Difficoltà e dimensione sono in **Impostazioni > Volumi iniziali**; la difficoltà resta salvata con la sessione, e chi ascolta vede quello che hai visto tu.
- La **curva della voce originale** (quando la canzone ha la voce separata) mostra come cantava l'interprete originale.

![Mentre canti: la curva bianca è la voce, i riquadri sono le note](docs/img/cantar-en.png)

Tasti durante la canzone:

| Tasto | Cosa fa |
| --- | --- |
| `Spazio` | Pausa e ripresa |
| `←` `→` | Indietro o avanti di una riga |
| `M`, `V`, `G` | Abbassano il volume della musica, della voce originale o della tua voce nella cassa (con `Maiusc`, lo alzano) |
| `C` | Mostra o nasconde la curva della voce originale |
| `P` | Mostra o nasconde la lancetta dell'intonazione |
| `L` | Attiva o disattiva le note prese in verde |
| `D` | Pannello di diagnostica: livello del microfono, cosa sente il rilevatore e le impostazioni in uso |
| `Esc` o `R` | Pausa e domanda: continuare, ricominciare, salvare e uscire o uscire |

**Come si calcola il punteggio.** Molte volte al secondo il programma confronta la tua voce con la nota di quell'istante. Prendi la nota quando sei a meno di mezzo semitono dal suo centro. Ogni nota vale per il tempo in cui ci sei rimasto; quelle d'oro pesano il doppio; le note *freestyle* e *rap* non contano. Il punteggio finale va da 0 a 10.000 e considera tutta la canzone: saltare parti o fermarsi prima lo abbassa. Se hai cantato meno dell'80% delle note, la sessione conta come **allenamento**.

### 7. Risultato

Alla fine compaiono il punteggio, le note d'oro, l'intonazione media (quanto sei rimasto vicino al centro delle note), la riga migliore e la classifica della canzone.

- **S** salva in classifica. **F** salva fuori classifica (resta nella cronologia ma non conta per i record). **D** scarta.
- **O** invia alla classifica mondiale (quando l'utente ha un account). Il punteggio va insieme alla tua voce registrata e alla curva di ciò che hai cantato, e il programma chiede prima; senza la voce, il punteggio non va. Se lì hai già un punteggio uguale o più alto, il pulsante è grigio.
- **C** canta di nuovo.

Contano per i record solo le canzoni intere, senza salti e che non sono allenamento.

![Risultato: punteggio, note d'oro, intonazione media e classifica della canzone](docs/img/resultado-en.png)

### 8. Punteggi

La sezione **Punteggi** ha tre schede (`Tab` cambia):

- **Cronologia**: tutte le sessioni, dalla più recente. `←` `→` filtrano per utente. `Invio` ascolta la registrazione della sessione. La nuvola di ogni riga mostra lo stato nella classifica mondiale: si può inviare (grigia), in coda, inviata (verde) o rifiutata; **O** invia la sessione scelta e, per una sessione che non può partire, spiega perché.
- **Locale**: le canzoni con il 1° posto di questo computer; `↑` `↓` scelgono e compare la top della canzone. **O** apre la stessa canzone nella classifica mondiale.
- **Mondiale**: la classifica di tutti. A sinistra, l'elenco generale delle canzoni con quante persone le hanno cantate e chi è 1°; `←` `→` passano da **Tutte** a **Solo le mie**. A destra, la top 20 della canzone scelta, con gli utenti di questo computer evidenziati e la loro posizione anche fuori dalla top. Ogni persona compare con il suo risultato migliore. Il triangolo accanto a un punteggio (o **O**) suona quella sessione con la canzone del tuo computer; serve un account. Se la canzone non è sul computer, il programma crea la scala, scarica la stessa versione di USDB o suona solo la voce. **Togli** (o `Canc`), sui punteggi degli account di questo computer, leva dalla classifica mondiale l'intera sessione: punteggio, voce e curva.

![Punteggi > Cronologia: le sessioni e la nuvola di ciascuna](docs/img/tutorial-en/09-placar-historico.png)

![Punteggi > Locale](docs/img/tutorial-en/08-placar-recordes.png)

![Punteggi > Mondiale: l'elenco generale e la top della canzone, con l'utente di questo computer evidenziato](docs/img/tutorial-en/10-placar-online.png)

### 9. Ascoltare le registrazioni

Nella sezione **Registrazioni** (o con `Invio` su una riga della Cronologia):

- Suona la tua voce con la base, nella tonalità in cui hai cantato, con la curva della tua voce.
- `G`, `M` e `V` cambiano il volume della tua voce, della musica e della voce originale. `←` `→` saltano di riga. `C` mostra la curva originale.
- `T` attiva e disattiva gli **effetti** (riverbero, equalizzatore, compressione e il volume extra della voce). `F` regola gli effetti. Il file registrato tiene sempre la tua voce originale; gli effetti valgono solo all'ascolto e all'esportazione.
- `E` **esporta**: voce e musica o solo voce, in MP3 o WAV, così come suona (con i volumi e gli effetti del momento). Oppure un **video** MP4 (1080p o 720p, a 60 o 30 fotogrammi al secondo) con la curva, il testo e il punteggio che sale: richiede qualche minuto e UVR installato.
- `Canc` cancella la registrazione, dopo conferma. Il punteggio resta nella cronologia.
- **Manca la canzone**: la canzone non è più sul computer. All'apertura, il programma crea di nuovo la scala o propone di scaricare la stessa versione di USDB; se non conosce la versione, suona solo la voce.

![Registrazioni: le registrazioni di ogni utente](docs/img/tutorial-en/06-gravacoes.png)

![Ascolto di una registrazione, con i tasti di volume, effetti ed esportazione](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. Canzoni nuove

In **Canzoni > Aggiungi canzoni** (`Ctrl+N`):

1. **B** cerca su [USDB](https://usdb.animux.de/), il sito con note e testi di UltraStar, dentro il programma (serve un account gratuito del sito; si può creare dal programma). **U** apre il sito nel browser, se preferisci scaricare lì il `.txt`.
2. **P** apre la **cartella di ingresso**. Metti lì il `.txt`.
3. **Invio** prepara: il programma scarica l'audio di YouTube indicato nel `.txt` (tag `#VIDEO`), separa la voce dalla base con UVR e mette la canzone pronta nella tua cartella delle canzoni. La barra mostra l'avanzamento e il tempo che manca.

![Aggiungi canzoni: USDB, cartella di ingresso e preparare](docs/img/tutorial-en/05-adicionar-musicas.png)

**Cerca su USDB**: entra con il tuo account del sito (**Ricorda su questo PC** salva la password in Gestione credenziali di Windows; dopo il campo mostra solo punti e il programma aspetta che tu clicchi su **Entra**). Cerca per artista e titolo; **Altre opzioni di ricerca** offre gli stessi campi del sito (edizione, lingua, genere, anno, autore, ordine, canzoni per pagina, solo con note dorate, solo verificate [SC]). Clicca una canzone per metterla in **coda**: il programma aspetta il conto alla rovescia che il sito chiede prima di ogni download, come nel browser (chi ha caricato canzoni proprie su USDB aspetta meno), e il `.txt` va da solo nella cartella di ingresso. Con **Prepara automaticamente le nuove canzoni** (Impostazioni > Canzoni e separazione, attivo di default), ogni canzone passa subito alla preparazione: gli audio di YouTube si scaricano insieme (fino a 5 di default) e la voce viene separata una canzone alla volta. La coda continua anche se esci dalla schermata o chiudi il programma. Appare compressa in una riga; fai clic sul titolo per vedere l’elenco.

![Cerca su USDB: altre opzioni e la coda con il conto alla rovescia del sito](docs/usdb/3-buscar-en.png)

> **USDB a tuo rischio.** Kara-o-que? non fa parte di USDB e aspetta ancora l’autorizzazione dello staff del sito. Il programma si comporta come una persona che usa il sito: cerca e scarica solo ciò che chiedi, una richiesta alla volta con almeno 1 secondo tra l’una e l’altra, rispetta l’attesa di ogni download e si ferma se il sito rifiuta o cambia. Per spegnere tutto, metti `"usdb": {"enabled": false}` nel `config.json` della cartella dei dati.

La prima volta chiede di scaricare **yt-dlp** e **Deno** (68 MB, per leggere YouTube) e il modello di separazione (913 MB), sempre dai siti ufficiali e controllando ogni file. Scarica solo canzoni che hai il diritto di usare; l'audio resta sul tuo computer.

**Video con limite di età?** In **Impostazioni > Canzoni e separazione > Account YouTube**, scegli il browser dove hai fatto l'accesso a YouTube (**Firefox** è il più affidabile; su Windows, Chrome ed Edge di solito bloccano la lettura) o un file `cookies.txt` esportato da un'estensione. L'accesso si usa solo durante il download; il programma non salva né invia nulla.

In **Impostazioni > Canzoni e separazione > Modello di separazione** puoi cambiare il modello di UVR. Quello predefinito è MB-Roformer-Kim; altri modelli si installano dallo stesso UVR. Con una scheda video NVIDIA, una canzone di 4 minuti richiede circa un minuto e mezzo; solo con il processore, molto di più.

![Impostazioni > Canzoni e separazione: cartelle, UVR e account YouTube](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Scale di esercizio**: in **Canzoni > Crea scala** (`Ctrl+E`) scegli la scala (maggiore, minore naturale, armonica o melodica, pentatonica maggiore o minore, cromatica, o i modi dorico, frigio, lidio, misolidio e locrio), la tonica, l’ottava, l’estensione (1 o 2 ottave), la direzione (sale, scende, o sale e scende), la durata di ogni nota, lo spazio tra le note, le ripetizioni e il suono: **Pianoforte** (il [Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) di Alexander Holm, CC-BY 3.0, accordato dal programma in temperamento equabile) o **Sintetizzato**. Lo schermo mostra le note e la durata totale. **C** la crea: il programma scrive il `.txt` UltraStar e l’audio in `Scale di esercizio`, nella tua cartella delle canzoni, e apre la scala per cantare. Una scala con le stesse note e gli stessi tempi non viene ricreata: si apre quella esistente. I punteggi sulle scale contano nella classifica locale e possono andare in quella mondiale, come per qualsiasi canzone.

### 11. Le impostazioni, una per una

| Categoria | Cosa contiene |
| --- | --- |
| **Audio** | Microfono, uscita audio, calibra audio, stesso volume per tutte le canzoni. |
| **Microfono e rilevamento** | Sensibilità, accetta qualsiasi ottava, rigore del rilevamento. |
| **Voce ed effetti** | Ascolto della voce nella cassa e il suo volume; riverbero (stanza piccola, palco o chiesa), equalizzatore (bassi, medi, acuti), compressione, taglia il rimbombo grave e il volume della voce registrata. Valgono per l'ascolto dal vivo e per ascoltare ed esportare le registrazioni. |
| **Volumi iniziali** | I volumi di musica, voce originale e tua voce all'inizio del canto e all'ascolto delle registrazioni; mostrare la curva originale e la lancetta; indicatori di slancio e copertura, con difficoltà e dimensione; note prese in verde; unire i buchi brevi della curva. |
| **Registrazioni** | Iniziare con la registrazione attiva, spazio massimo, cartelle delle registrazioni e di esportazione. |
| **Canzoni e separazione** | Cartelle delle canzoni, UVR e modello di separazione, account YouTube. |
| **Aspetto e lingua** | Lingua (10 scelte o quella di Windows), schermo intero, versione. |
| **Classifica mondiale** | Invia tutti i punteggi automaticamente, un solo interruttore per tutti gli account (spento di default), e la coda di invio. |
| **Utenti** | L'elenco degli utenti, per togliere quelli che non usi più. |

### 12. Dove stanno i tuoi dati

- Punteggi, utenti e impostazioni: `%APPDATA%\Kara-o-que`. Disinstallare il programma non li cancella.
- Registrazioni ed esportazioni: nelle cartelle scelte in **Impostazioni > Registrazioni**.
- Accesso alla classifica mondiale: nella **Gestione credenziali di Windows**, una voce per account. La password non viene mai salvata, solo il token che rinnova l'accesso. **Esci** cancella la voce.
- Alla classifica mondiale vanno solo il nome utente, il paese (se ne scegli uno), la canzone (artista, titolo, le note che danno punti e il numero USDB, se c'è), il riepilogo del punteggio e la tua voce con la curva di ciò che hai cantato, solo con la tua autorizzazione. La musica e il testo non vengono mai inviati. Dettagli in [Privacy](PRIVACY.md#english).

### 13. Quando qualcosa non va

- **La curva non compare o si interrompe spesso**: controlla il microfono in **Impostazioni > Audio** (c'è un indicatore di livello) e abbassa la **Sensibilità del microfono**. Il pannello `D` mostra in verde quando il rilevatore sente la voce e in rosso cosa l'ha bloccata.
- **La curva è in anticipo o in ritardo rispetto alle note**: ripeti **Calibra audio**.
- **La curva salta di un'ottava**: lascia attivo **Accetta qualsiasi ottava**.
- **La canzone non cambia tonalità, non separa la voce o non esporta il video**: manca UVR. Fai clic su **Installa UVR** nel messaggio stesso o in **Impostazioni > Canzoni e separazione**: il programma sceglie la versione giusta per la tua scheda video, la scarica e apre l'installazione. Puoi scaricarlo anche dalla [pagina di UVR](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **Il microfono o le cuffie sono stati scollegati**: il programma va in pausa e avvisa. Ricollegali e premi `Spazio`: la canzone riprende dall'inizio della riga.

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
| `supabase/` | La classifica mondiale: database, regole di accesso e la funzione che controlla ogni punteggio. |

Kara-o-que? è la nuova versione del [karaoke in Python](https://github.com/ContinenteCNC/Kara-oque).

## Sostenere

Kara-o-que? è gratuito e open source, e resterà così. Se ti è stato utile e vuoi sostenerne lo sviluppo, puoi farlo su [Ko-fi](https://ko-fi.com/continentecnc). È facoltativo: nulla nel programma dipende da questo.

## Licenza

[MIT](LICENSE). Il progetto non include canzoni. Componenti di terzi in [THIRD_PARTY.md](THIRD_PARTY.md).
