<div align="center">

# 🎤 Kara-o-que?

<a href="https://github.com/ContinenteCNC/kara-o-que-app/releases/latest/download/Kara-o-que-Setup.exe"><img src="docs/img/baixar-nl.png" width="560" alt="Download Kara-o-que? voor Windows hier"></a>

**De karaoke die je stem laat zien zoals hij echt is: als een doorlopende curve, niet alleen "in het vakje of ernaast".**

Speelt UltraStar Deluxe-nummers · Rust + Flutter · Windows · Gratis en open source

[Português](README.md) · [English](README.en.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · **Nederlands** · [Polski](README.pl.md) · [Русский](README.ru.md) · [Українська](README.uk.md)

![Tijdens het zingen: de witte curve is de stem, de vakjes zijn de noten](docs/img/cantar-en.png)

</div>

## Waarom nog een karaoke?

In de gewone karaokespellen wordt elke noot een ja of nee: je raakt het vakje of niet. **Kara-o-que?** tekent je toonhoogte **de hele tijd**, als een oscilloscoop voor je stem. Je ziet het vibrato, de late inzet op een noot, de glijder van de ene noot naar de andere en hoeveel je erboven of eronder zat. Wil je beter worden, dan zie je precies waar.

## Wat het doet

- 🎶 **Speelt je UltraStar-nummers** (`.txt` + audio) zoals ze zijn, in submappen.
- 〰️ **Doorlopende toonhoogtecurve**, met een stemnaald en "treffers in groen" om meteen te zien wat telde.
- 🔥 **Meters voor vaart en dekking**, zoals op een autodashboard: vonken, rook en dan vuur naarmate je de noten raakt. Makkelijk, gemiddeld of moeilijk, zonder de score te veranderen.
- 🏆 **Score van 0 tot 10.000**, gouden noten, scorebord per nummer en de geschiedenis van elke gebruiker.
- 🌍 **Optionele wereldranglijst**: maak een account en stuur de scores die je kiest naar het scorebord op internet. Meerdere mensen kunnen elk op hun eigen account ingelogd zijn op dezelfde pc. Alleen je gebruikersnaam is daar te zien. Zonder account werkt alles offline. Elke score gaat met je opgenomen stem, met jouw toestemming, en iedereen met een account kan naar sessies van anderen luisteren. [Privacy](PRIVACY.md#english).
- 🎙️ **Neem je stem op** en luister terug met de instrumentale versie, met galm, EQ en compressor. Exporteer naar MP3 of WAV. Of exporteer een MP4-**video** met de curve, de tekst en de oplopende score.
- 🎚️ **Verander de toonsoort** (-6 tot +6 halve tonen) en het **tempo** (50% tot 150%) van het nummer, samen of apart, om te oefenen of zodat het bij je stem past.
- 🔊 **Hetzelfde volume voor elk nummer** en **je stem live meeluisteren** via de luidsprekers.
- 🎹 **Oefentoonladders**: het programma maakt toonladders (majeur, mineur, pentatonisch, chromatisch en kerktoonladders) in elke toonsoort en elk octaaf, gespeeld op een opgenomen vleugel, en zet ze bij je nummers. De scores tellen mee in de lokale ranglijst en de wereldranglijst.
- ✂️ **Nieuwe nummers**: scheidt de stem van de instrumentale versie met [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Alles met toetsenbord of muis**, in 10 talen: Portugees, Engels, Spaans, Frans, Duits, Italiaans, Nederlands, Pools, Russisch en Oekraïens.

![Resultaat: score, gouden noten, gemiddelde zuiverheid en het scorebord van het nummer](docs/img/resultado-en.png)

## Installeren

Het Windows-installatieprogramma (`Kara-o-que-Setup.exe`, ~18 MB) heeft geen beheerdersrechten nodig en biedt aan om Ultimate Vocal Remover te installeren, dat de stem scheidt en de toonsoort verandert. **Er zitten geen nummers bij**: gebruik je eigen. Download het nieuwste installatieprogramma via [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Handleiding

Een rondleiding door alles wat het programma doet, in de volgorde waarin je het nodig hebt. Alles werkt met toetsenbord of muis; elk scherm toont onderaan zijn toetsen.

### 1. Installeren en openen

1. Start `Kara-o-que-Setup.exe`. Het vraagt de taal, installeert in je gebruikersmap (zonder beheerdersrechten) en biedt aan **Ultimate Vocal Remover (UVR)** te installeren. UVR is optioneel, maar zonder UVR kan het programma de toonsoort niet veranderen en de stem van nieuwe nummers niet scheiden. Het installatieprogramma stelt de juiste versie voor je videokaart voor.
2. Het startscherm heeft vier onderdelen: **Nummers**, **Opnames**, **Scores** en **Instellingen**. `Ctrl+1` tot `Ctrl+4` springen er vanuit elk scherm naartoe. `F11` zet volledig scherm aan en uit. **Programma sluiten** staat onderaan de zijbalk.
3. Gebruik een koptelefoon. Met luidsprekers hoort de microfoon de muziek en raakt de detectie in de war.
4. Als er een nieuwe versie is, meldt het programma dat bij het openen. Klik op **Downloaden en installeren**: het downloadt, controleert en opent het installatieprogramma. Je nummers, scores, opnamen en instellingen blijven zoals ze zijn.

### 2. Je nummers toevoegen

Het programma leest nummers in het formaat van **UltraStar Deluxe**: één map per nummer, met de `.txt` (noten en tekst) en de audio waarnaar die verwijst.

1. Kies in **Instellingen > Nummers en scheiding > Map met nummers** de map met je nummers. Submappen tellen mee, en je kunt meerdere mappen hebben.
2. Bij **Nummers** toont elk nummer zijn status:
   - **Klaar**: het heeft het nummer, de losse stem en de instrumentale versie.
   - **Zonder losse stem**: je kunt het zingen, maar zonder de curve van de originele stem en zonder de stem zachter te zetten.
   - **Zonder geluid** of **Fout in de .txt**: het audiobestand ontbreekt of de `.txt` bevat een fout (de melding noemt de regel).
3. `Ctrl+F` zoekt op titel, artiest of een stukje tekst. De filters bovenaan tonen **Alle**, **Klaar**, **Duetten**, **Nooit gezongen**, **Met record** en **Toonladders**.

Nog geen nummers? Zie stap 10.

![Nummers: de lijst en de status van elk](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Het geluid één keer instellen

In **Instellingen > Geluid**:

- **Microfoon** en **Geluidsuitgang**: kies je apparaten. Wordt er een losgekoppeld terwijl het programma openstaat, dan meldt het dat en neemt het hem weer zodra je hem terugsteekt.
- **Geluid kalibreren**: houd één kant van de koptelefoon tegen de microfoon en wees 14 seconden stil. Het programma speelt korte geluiden en meet de vertraging tussen het geluid dat eruit gaat en via de microfoon terugkomt. Zo ligt je curve op de noten. Herhaal dit als je van microfoon, koptelefoon of geluidskaart wisselt.
- **Vertragingscompensatie**: de door de kalibratie gemeten vertraging; je kunt hem met de hand bijstellen als de curve nog te vroeg of te laat lijkt.
- **Hetzelfde volume voor alle nummers**: compenseert nummers die luider of zachter zijn opgenomen (standaard aan).

![Instellingen > Geluid: microfoon, uitgang, stemniveau, vertraging en kalibratie](docs/img/tutorial-en/11-configuracoes-audio.png)

In **Instellingen > Microfoon en detectie**:

- **Gevoeligheid van de microfoon**: het minimale volume dat als stem telt. Verdwijnt de curve als je zacht zingt, verlaag hem dan; verschijnt hij bij geluid in de kamer, verhoog hem.
- **Elk octaaf accepteren**: dezelfde noot een octaaf hoger of lager zingen telt ook (standaard aan, zoals in UltraStar). Handig als de stem van het nummer in een ander bereik ligt dan de jouwe.
- **Strengheid van de detectie**: voor gevorderden. Hoger volgt de stem nauwer, met meer octaaffouten. De standaard is 0,15.

### 4. Het nummer kiezen en je voorbereiden

Kies het nummer bij **Nummers** (`Enter` of een klik) en het scherm **Voor het zingen** verschijnt. `Tab` gaat naar het volgende veld en `←` `→` stellen in:

- **Toonsoort**: -6 tot +6 halve tonen, zodat het nummer bij je stem past (`+` en `−` veranderen hem ook). De noten gaan mee omhoog of omlaag. De eerste keer in een nieuwe toonsoort heeft UVR ongeveer een minuut nodig om de audio voor te bereiden; daarna wordt die bewaard. Het programma onthoudt de toonsoort van elke gebruiker per nummer.
- **Tempo**: 50% tot 150% van het origineel, in stappen van 5 (`,` en `.` veranderen het ook), zonder de toonsoort te veranderen. Toonsoort en tempo kunnen tegelijk veranderen. Tekst, noten en score volgen het nummer. Net als bij de toonsoort duurt de eerste keer ongeveer een minuut.
- In een andere toonsoort of een ander tempo blijft de score **alleen in de geschiedenis**, buiten het lokale en de wereldranglijst: het scorebord vergelijkt iedereen op het originele nummer.
- **Mijn stem opnemen** (`G`): bewaart je stem, zonder de muziek, om later te beluisteren. Er is een ruimtelimiet (in **Instellingen > Opnames**); daarboven worden de oudste opnames gewist, met een waarschuwing vooraf.
- **Muziek** en **Originele stem**: het volume van elk bij de start. De zachte originele stem dient als gids.
- **Mijn stem in de luidspreker horen**: live meeluisteren van je stem via de uitgang van het programma, met de effecten uit **Stem en effecten**. Zet het uit als je microfoon al zelf kan meeluisteren.

`Enter` gaat verder naar de keuze wie er zingt. `Esc` gaat terug om een ander nummer te kiezen.

![Voor het zingen: opnemen, meeluisteren, toonsoort en volumes](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. Wie zingt er?

Na **Doorgaan** vraagt het laatste scherm voor het zingen bij elk nummer wie er zingt. Wie het laatst zong, is al gekozen: `Enter` of een klik op een gebruiker start het nummer. `Esc` gaat terug naar **Voor het zingen**. Elke **gebruiker** heeft eigen scores, records en opnames.

- **N** (*Nieuwe gebruiker*) vraagt om een account: log in op een bestaand account of maak er een. Zonder account zingen kan met de **Gast**, die altijd in de lijst staat: die scores blijven alleen in de geschiedenis.
- **E** (*Inloggen met een account*) en **C** (*Account maken*) gebruiken een account van de **wereldranglijst**. De gebruiker krijgt de openbare gebruikersnaam van het account, en zijn scores kunnen naar het scorebord van iedereen. Meerdere mensen kunnen elk op hun eigen account ingelogd zijn op dezelfde computer.
- Rechtsklik op een gebruiker (of de **Menu**-toets) opent de opties: **Inloggen op een account** (een lokale gebruiker gaat online en houdt zijn hele geschiedenis) en **Hernoemen**.
- Op de kaart betekent de groene wolk: account verbonden. De grijze, doorgestreepte wolk betekent dat de gebruiker een account heeft, maar dat niemand er op deze computer op is ingelogd: de scores wachten in de wachtrij tot iemand weer inlogt.
- Een gebruiker uit de lijst halen gaat via **Instellingen > Gebruikers**. Zijn scores en opnames blijven bewaard, en dezelfde naam opnieuw toevoegen haalt alles terug.

![Wie zingt er? Lokale gebruikers en een gebruiker met account (groene wolk)](docs/img/tutorial-en/01-usuarios.png)

### 6. Tijdens het zingen

- De **vakjes** zijn de noten van het nummer: de hoogte van het vakje is de toonhoogte, de lengte is de duur. **Gouden** vakjes tellen dubbel.
- De **witte curve** is je stem, de hele tijd getekend. Met **Treffers in groen** aan worden vakje en curve groen waar je raak zingt.
- De **stemnaald** toont -1 tot +1 halve toon vanaf het midden van de noot: boven het midden zing je te hoog, eronder te laag. Hij staat standaard uit; `P` toont hem.
- De **meters** in de hoek zijn alleen voor de lol en veranderen de score niet. **Vaart** stijgt met elk geraakt vak en daalt met elke misser; **dekking** is hoeveel van de laatste vakken je zuiver zong. De meters en de curve geven vonken, dan rook, dan vuur. Op **moeilijk** zet één misser de vaart op nul. Moeilijkheid en grootte staan in **Instellingen > Startvolumes**; de moeilijkheid wordt bij de sessie bewaard, dus wie luistert ziet wat jij zag.
- De **curve van de originele stem** (als het nummer een losse stem heeft) laat zien hoe de originele zanger het deed.

![Tijdens het zingen: de witte curve is de stem, de vakjes zijn de noten](docs/img/cantar-en.png)

Toetsen tijdens het nummer:

| Toets | Wat hij doet |
| --- | --- |
| `Spatie` | Pauze en verder |
| `←` `→` | Eén regel terug of vooruit |
| `M`, `V`, `G` | Muziek, originele stem of je stem in de luidspreker zachter (met `Shift` harder) |
| `C` | Curve van de originele stem tonen of verbergen |
| `P` | Stemnaald tonen of verbergen |
| `L` | Treffers in groen aan of uit |
| `D` | Diagnosepaneel: microfoonniveau, wat de detectie hoort en de gebruikte instellingen |
| `Esc` of `R` | Pauze met vraag: verder, opnieuw beginnen, opslaan en verlaten of verlaten |

**Hoe de score werkt.** Vele keren per seconde vergelijkt het programma je stem met de noot van dat moment. Je zit goed als je minder dan een halve halve toon van het midden van de noot zit. Elke noot telt naar de tijd dat je erop zat; gouden noten wegen dubbel; *freestyle*- en *rap*-noten tellen niet. De eindscore loopt van 0 tot 10.000 en gaat over het hele nummer: stukken overslaan of eerder stoppen verlaagt hem. Heb je minder dan 80% van de noten gezongen, dan telt de sessie als **oefening**.

### 7. Resultaat

Aan het eind zie je de score, de gouden noten, de gemiddelde zuiverheid (hoe dicht je bij het midden van de noten bleef), de beste regel en het scorebord van het nummer.

- **S** slaat op in het scorebord. **F** slaat op buiten het scorebord (blijft in de geschiedenis, maar telt niet voor records). **D** gooit weg.
- **O** stuurt naar de wereldranglijst (als de gebruiker een account heeft). De score gaat samen met je opgenomen stem en de curve van wat je zong, en het programma vraagt het eerst; zonder de stem gaat de score niet. Heb je daar al een gelijke of hogere score, dan is de knop grijs.
- **C** zingt opnieuw.

Alleen hele nummers, zonder overslaan en geen oefening, tellen voor records.

![Resultaat: score, gouden noten, gemiddelde zuiverheid en het scorebord van het nummer](docs/img/resultado-en.png)

### 8. Scores

Het onderdeel **Scores** heeft drie tabbladen (`Tab` wisselt):

- **Geschiedenis**: alle sessies, de nieuwste eerst. `←` `→` filteren op gebruiker. `Enter` speelt de opname van die sessie. De wolk op elke regel toont de status in de wereldranglijst: kan verstuurd worden (grijs), in de wachtrij, verstuurd (groen) of geweigerd; **O** verstuurt de gekozen sessie en legt bij een sessie die niet kan uit waarom.
- **Lokaal**: de nummers met de 1e plaats van deze computer; `↑` `↓` kiezen en de top van het nummer verschijnt. **O** opent hetzelfde nummer in de wereldranglijst.
- **Wereld**: het scorebord van iedereen. Links de algemene lijst van nummers met hoeveel mensen ze zongen en wie 1e is; `←` `→` wisselen tussen **Alle** en **Alleen de mijne**. Rechts de top 20 van het gekozen nummer, met de gebruikers van deze computer gemarkeerd en hun plaats, ook buiten de top. Iedereen staat er met zijn beste resultaat. Het driehoekje naast een score (of **O**) speelt die sessie met het nummer op jouw computer; daarvoor heb je een account nodig. Staat het nummer niet op de computer, dan maakt het programma de toonladder, downloadt het dezelfde USDB-versie of speelt het alleen de stem. **Weghalen** (of `Del`), bij scores van de accounts op deze computer, haalt de hele sessie van de wereldranglijst: score, stem en curve.

![Scores > Geschiedenis: de sessies en de wolk van elk](docs/img/tutorial-en/09-placar-historico.png)

![Scores > Lokaal](docs/img/tutorial-en/08-placar-recordes.png)

![Scores > Wereld: de algemene lijst en de top van het nummer, met de gebruiker van deze computer gemarkeerd](docs/img/tutorial-en/10-placar-online.png)

### 9. Opnames beluisteren

In het onderdeel **Opnames** (of met `Enter` op een regel van de Geschiedenis):

- Speelt je stem met de instrumentale versie, in de toonsoort waarin je zong, met de curve van je stem.
- `G`, `M` en `V` veranderen het volume van je stem, de muziek en de originele stem. `←` `→` springen per regel. `C` toont de originele curve.
- `T` zet de **effecten** aan en uit (galm, equalizer, compressie en het extra stemvolume). `F` stelt de effecten in. Het opgenomen bestand bewaart altijd je originele stem; effecten gelden alleen bij het luisteren en exporteren.
- `E` **exporteert**: stem en muziek of alleen stem, als MP3 of WAV, zoals het nu klinkt (met de huidige volumes en effecten). Of een MP4-**video** (1080p of 720p, met 60 of 30 beelden per seconde) met de curve, de tekst en de oplopende score: dat duurt een paar minuten en UVR moet geïnstalleerd zijn.
- `Delete` wist de opname, na bevestiging. De score blijft in de geschiedenis.
- **Nummer ontbreekt**: het nummer staat niet meer op de computer. Bij het openen maakt het programma de toonladder opnieuw of biedt het aan dezelfde USDB-versie te downloaden; kent het de versie niet, dan speelt het alleen de stem.

![Opnames: de opnames van elke gebruiker](docs/img/tutorial-en/06-gravacoes.png)

![Een opname beluisteren, met de toetsen voor volume, effecten en exporteren](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. Nieuwe nummers

In **Nummers > Nummers toevoegen** (`Ctrl+N`):

1. **B** zoekt in [USDB](https://usdb.animux.de/), de site met noten en teksten voor UltraStar, binnen het programma (gratis account van de site nodig; je kunt het in het programma aanmaken). **U** opent de site in de browser, als je de `.txt` liever daar downloadt.
2. **P** opent de **invoermap**. Zet de `.txt` daarin.
3. **Enter** bereidt voor: het programma downloadt de YouTube-audio die in de `.txt` staat (tag `#VIDEO`), scheidt met UVR de stem van de instrumentale versie en zet het klare nummer in je map met nummers. De balk toont de voortgang en de resterende tijd.

![Nummers toevoegen: USDB, invoermap en voorbereiden](docs/img/tutorial-en/05-adicionar-musicas.png)

**Zoeken in USDB**: meld je aan met je account van de site (**Onthouden op deze pc** bewaart het wachtwoord in Windows Referentiebeheer; daarna toont het veld alleen puntjes en wacht het programma tot je op **Aanmelden** klikt). Zoek op artiest en titel; **Meer zoekopties** geeft dezelfde velden als de site (editie, taal, genre, jaar, maker, volgorde, nummers per pagina, alleen met gouden noten, alleen gecontroleerd [SC]). Klik op een nummer om het in de **wachtrij** te zetten: het programma wacht vóór elke download het aftellen af dat de site vraagt, zoals in de browser (wie eigen nummers naar USDB heeft gestuurd, wacht korter), en de `.txt` gaat vanzelf naar de invoermap. Met **Nieuwe nummers automatisch voorbereiden** (Instellingen > Nummers en scheiding, standaard aan) gaat elk nummer meteen naar de voorbereiding: de YouTube-audio downloadt tegelijk (standaard tot 5) en de stem wordt één nummer tegelijk gescheiden. De wachtrij loopt door als je het scherm verlaat of het programma sluit. Ze is ingeklapt tot één regel; klik op de titel om de lijst te zien.

![Zoeken in USDB: meer opties en de wachtrij met het aftellen van de site](docs/usdb/3-buscar-en.png)

> **USDB op eigen risico.** Kara-o-que? hoort niet bij USDB en wacht nog op toestemming van het team van de site. Het programma gedraagt zich als iemand die de site gebruikt: het zoekt en downloadt alleen wat jij vraagt, één verzoek tegelijk met minstens 1 seconde ertussen, respecteert de wachttijd van elke download en stopt als de site weigert of verandert. Om alles uit te zetten, zet je `"usdb": {"enabled": false}` in `config.json` in de gegevensmap.

De eerste keer vraagt het om **yt-dlp** en **Deno** (68 MB, om YouTube te lezen) en het scheidingsmodel (913 MB) te downloaden, altijd van de officiële sites en met controle van elk bestand. Download alleen nummers die je mag gebruiken; de audio blijft op je computer.

**Video met leeftijdsgrens?** Kies in **Instellingen > Nummers en scheiding > YouTube-account** de browser waarin je bij YouTube bent ingelogd (**Firefox** is het betrouwbaarst; op Windows blokkeren Chrome en Edge het lezen meestal) of een `cookies.txt` die met een extensie is geëxporteerd. De login wordt alleen tijdens het downloaden gebruikt; het programma bewaart of verstuurt niets.

In **Instellingen > Nummers en scheiding > Scheidingsmodel** kun je het UVR-model wisselen. De standaard is MB-Roformer-Kim; andere modellen installeer je via UVR zelf. Met een NVIDIA-videokaart duurt een nummer van 4 minuten ongeveer anderhalve minuut; alleen met de processor veel langer.

![Instellingen > Nummers en scheiding: mappen, UVR en YouTube-account](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Oefentoonladders**: in **Nummers > Toonladder maken** (`Ctrl+E`) kies je de toonladder (majeur, natuurlijk, harmonisch of melodisch mineur, majeur- of mineur-pentatonisch, chromatisch, of de modi Dorisch, Frygisch, Lydisch, Mixolydisch en Locrisch), de grondtoon, het octaaf, de omvang (1 of 2 octaven), de richting (omhoog, omlaag, of omhoog en omlaag), de duur van elke noot, de ruimte tussen noten, de herhalingen en de klank: **Piano** (de [Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) van Alexander Holm, CC-BY 3.0, door het programma gelijkzwevend gestemd) of **Synthetisch**. Het scherm toont de noten en de totale duur. **C** maakt hem: het programma schrijft de UltraStar-`.txt` en de audio naar `Oefentoonladders` in je nummermap en opent de toonladder om te zingen. Een toonladder met dezelfde noten en tijden wordt niet opnieuw gemaakt: de bestaande gaat open. Scores op toonladders tellen mee in het lokale scorebord en kunnen naar de wereldranglijst, zoals bij elk nummer.

### 11. De instellingen, een voor een

| Categorie | Wat erin zit |
| --- | --- |
| **Geluid** | Microfoon, geluidsuitgang, geluid kalibreren, hetzelfde volume voor alle nummers. |
| **Microfoon en detectie** | Gevoeligheid, elk octaaf accepteren, strengheid van de detectie. |
| **Stem en effecten** | Meeluisteren van de stem in de luidspreker en het volume daarvan; galm (kleine kamer, podium of kerk), equalizer (lage, midden- en hoge tonen), compressie, laag gerommel wegsnijden en het volume van de opgenomen stem. Gelden voor live meeluisteren en voor het beluisteren en exporteren van opnames. |
| **Startvolumes** | De volumes van muziek, originele stem en je stem bij het begin van het zingen en bij het beluisteren van opnames; de originele curve en de naald tonen; meters voor vaart en dekking, met moeilijkheid en grootte; treffers in groen; korte gaten in de curve overbruggen. |
| **Opnames** | Beginnen met opnemen aan, maximale ruimte, map voor opnames en exportmap. |
| **Nummers en scheiding** | Mappen met nummers, UVR en scheidingsmodel, YouTube-account. |
| **Uiterlijk en taal** | Taal (10 keuzes of die van Windows), volledig scherm, versie. |
| **Wereldranglijst** | Alle scores automatisch versturen, één schakelaar voor alle accounts (standaard uit), en de wachtrij. |
| **Gebruikers** | De lijst met gebruikers, om weg te halen wie je niet meer gebruikt. |

### 12. Waar je gegevens staan

- Scores, gebruikers en instellingen: `%APPDATA%\Kara-o-que`. De-installeren wist ze niet.
- Opnames en exports: in de mappen gekozen in **Instellingen > Opnames**.
- Login van de wereldranglijst: in **Windows Referentiebeheer**, één item per account. Het wachtwoord wordt nooit bewaard, alleen het token dat de login vernieuwt. **Uitloggen** wist het item.
- De wereldranglijst krijgt alleen de gebruikersnaam, het land (als je er een kiest), het nummer (artiest, titel, de noten die punten geven en het USDB-nummer, als dat er is), de samenvatting van de score en je stem met de curve van wat je zong, alleen met jouw toestemming. De muziek en de tekst worden nooit verstuurd. Details in [Privacy](PRIVACY.md#english).

### 13. Als iets niet goed gaat

- **De curve verschijnt niet of valt vaak weg**: controleer de microfoon in **Instellingen > Geluid** (er is een niveaumeter) en verlaag de **Gevoeligheid van de microfoon**. Het paneel `D` toont in groen wanneer de detectie de stem hoort en in rood wat hem tegenhield.
- **De curve loopt voor of achter op de noten**: doe **Geluid kalibreren** opnieuw.
- **De curve springt een octaaf**: laat **Elk octaaf accepteren** aan.
- **Het nummer verandert niet van toonsoort, scheidt de stem niet of exporteert geen video**: UVR ontbreekt. Klik op **UVR installeren** in de melding zelf of in **Instellingen > Nummers en scheiding**: het programma kiest de juiste versie voor je videokaart, downloadt die en opent het installatieprogramma. Je kunt UVR ook downloaden via de [UVR-pagina](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **Microfoon of koptelefoon losgekoppeld**: het programma pauzeert en meldt het. Steek ze weer in en druk op `Spatie`: het nummer gaat verder vanaf het begin van de regel.

## Bouwen op Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

Het script installeert Rust, Flutter, Visual Studio Build Tools en de generator van de Rust ↔ Flutter-brug. Build Tools vraagt om beheerdersrechten en gebruikt een paar GB op de systeemschijf. In een nieuwe terminal:

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

Het installatieprogramma komt uit `installer\build.ps1` (vereist [Inno Setup 6](https://jrsoftware.org/isinfo.php)).

## Van binnen

| Onderdeel | Wat het doet |
| --- | --- |
| `crates/koq-core` | UltraStar, toonhoogtedetectie (YIN), score, stemeffecten. Geen I/O. |
| `crates/koq-audio` | Audio-engine (WASAPI), opnemen, live meeluisteren, latentie. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Decoderen en luidheid, SQLite-database en opnames, nieuwe nummers. |
| `crates/koq-api` | Het enige deel dat Flutter ziet ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | De Flutter-interface. |
| `supabase/` | De wereldranglijst: database, toegangsregels en de functie die elke score controleert. |

Kara-o-que? is de nieuwe versie van de [karaoke in Python](https://github.com/ContinenteCNC/Kara-oque).

## Steunen

Kara-o-que? is gratis en open source, en dat blijft zo. Heb je er iets aan gehad en wil je de ontwikkeling steunen, dan kan dat via [Ko-fi](https://ko-fi.com/continentecnc). Het is vrijwillig: niets in het programma hangt ervan af.

## Licentie

[MIT](LICENSE). Er zitten geen nummers bij het project. Vermeldingen van derden in [THIRD_PARTY.md](THIRD_PARTY.md).
