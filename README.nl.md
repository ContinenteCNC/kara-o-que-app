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
- 〰️ **Doorlopende toonhoogtecurve** die van oranje naar groen gaat naarmate je dichter bij de noot komt. Zo zie je meteen of je zuiver zingt.
- 🔥 **Meters voor vaart en dekking**, zoals op een autodashboard: vonken, rook en dan vuur naarmate je de noten raakt. Makkelijk, gemiddeld of moeilijk, zonder de score te veranderen.
- 🏆 **Score van 0 tot 10.000**, gouden noten, scorebord per nummer en de geschiedenis van elke gebruiker.
- 📈 **Verloop per nummer**: een grafiek met elke keer dat je het zong, om je score en zuiverheid te zien verbeteren.
- 🌍 **Optionele wereldranglijst**: maak een account en stuur de scores die je kiest naar het scorebord op internet. Meerdere mensen kunnen elk op hun eigen account ingelogd zijn op dezelfde pc. Alleen je gebruikersnaam is daar te zien. Zonder account werkt alles offline. Elke score gaat met je opgenomen stem, met jouw toestemming, en iedereen met een account kan naar sessies van anderen luisteren. [Privacy](PRIVACY.md#english).
- 🎙️ **Neem je stem op** en luister terug met de instrumentale versie, met galm, EQ en compressor. Exporteer naar MP3 of WAV. Of exporteer een MP4-**video** met de curve, de tekst en de oplopende score.
- 🎚️ **Verander de toonsoort** (-6 tot +6 halve tonen) en het **tempo** (50% tot 150%) van het nummer, samen of apart, om te oefenen of zodat het bij je stem past.
- 🔊 **Hetzelfde volume voor elk nummer** en **je stem live meeluisteren** via de luidsprekers.
- 🎹 **Oefentoonladders**: het programma maakt toonladders (majeur, mineur, pentatonisch, chromatisch en kerktoonladders) in elke toonsoort en elk octaaf, gespeeld op een opgenomen vleugel, en zet ze bij je nummers. De scores tellen mee in de lokale ranglijst en de wereldranglijst.
- ✂️ **Nieuwe nummers**: scheidt de stem van de instrumentale versie met [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- 🎼 **Maak je eigen nummers**: met een YouTube-video of een bestand, plus de tekst, scheidt het programma de stem, plaatst het elke lettergreep, meet het de toonhoogte en maakt het de noten. Daarna verbeter je wat je wilt in een noteneditor. Voor nummers in het Portugees en Engels.
- 🌐 **In 10 talen**: Portugees, Engels, Spaans, Frans, Duits, Italiaans, Nederlands, Pools, Russisch en Oekraïens.

![Resultaat: score, gouden noten, gemiddelde zuiverheid en het scorebord van het nummer](docs/img/resultado-en.png)

## Installeren

Het Windows-installatieprogramma (`Kara-o-que-Setup.exe`, ~33 MB) heeft geen beheerdersrechten nodig en biedt aan om Ultimate Vocal Remover te installeren, dat de stem scheidt en de toonsoort verandert. **Er zitten geen nummers bij**: gebruik je eigen. Download het nieuwste installatieprogramma via [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Handleiding

Een rondleiding door alles wat het programma doet, in de volgorde waarin je het nodig hebt. Onderaan elk scherm staat wat je er kunt doen: gewoon klikken.

### 1. Installeren en openen

1. Start `Kara-o-que-Setup.exe`. Het vraagt de taal, installeert in je gebruikersmap (zonder beheerdersrechten) en biedt aan **Ultimate Vocal Remover (UVR)** te installeren. UVR is optioneel, maar zonder UVR kan het programma de toonsoort niet veranderen en de stem van nieuwe nummers niet scheiden. Het installatieprogramma stelt de juiste versie voor je videokaart voor.
2. De zijbalk heeft vier onderdelen: **Zingen**, **Opnames**, **Scores** en **Instellingen**. Klik op een onderdeel om het te openen. **Programma sluiten** staat onderaan de balk. Volledig scherm zet je aan in **Instellingen > Uiterlijk en taal**.
3. Gebruik een koptelefoon. Met luidsprekers hoort de microfoon de muziek en raakt de detectie in de war.
4. Als er een nieuwe versie is, meldt het programma dat bij het openen. Klik op **Downloaden en installeren**: het downloadt, controleert en opent het installatieprogramma. Je nummers, scores, opnamen en instellingen blijven zoals ze zijn.

### 2. Je nummers toevoegen

Het programma leest nummers in het formaat van **UltraStar Deluxe**: één map per nummer, met de `.txt` (noten en tekst) en de audio waarnaar die verwijst.

1. Kies in **Instellingen > Nummers en scheiding > Map met nummers** de map met je nummers. Submappen tellen mee, en je kunt meerdere mappen hebben.
2. Bij **Zingen** toont elk nummer zijn status:
   - **Klaar**: het heeft het nummer, de losse stem en de instrumentale versie.
   - **Zonder losse stem**: je kunt het zingen, maar zonder de curve van de originele stem en zonder de stem zachter te zetten.
   - **Zonder geluid** of **Fout in de .txt**: het audiobestand ontbreekt of de `.txt` bevat een fout (de melding noemt de regel).
3. Het zoekveld bovenaan zoekt op titel, artiest of een stukje tekst. De filters bovenaan tonen **Alle**, **Klaar**, **Duetten**, **Nooit gezongen**, **Met record** en **Toonladders**.

Nog geen nummers? Zie stap 10.

![Nummers: de lijst en de status van elk](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Het geluid één keer instellen

In **Instellingen > Geluid**:

- **Microfoon** en **Geluidsuitgang**: kies je apparaten. Wordt er een losgekoppeld terwijl het programma openstaat, dan meldt het dat en neemt het hem weer zodra je hem terugsteekt.
- **Geluid kalibreren**: houd één kant van de koptelefoon tegen de microfoon en wees 14 seconden stil. Het programma speelt korte geluiden en meet de vertraging tussen het geluid dat eruit gaat en via de microfoon terugkomt. Zo ligt je curve op de noten. Herhaal dit als je van microfoon, koptelefoon of geluidskaart wisselt.
- **Vertragingscompensatie**: de door de kalibratie gemeten vertraging; je kunt hem met de hand bijstellen als de curve nog te vroeg of te laat lijkt.
- **Hetzelfde volume voor alle nummers**: compenseert nummers die luider of zachter zijn opgenomen (standaard aan).
- **Geluidsmodus**: hoe het geluid bij de geluidskaart komt. **Windows standaard** werkt naast andere programma’s. **Windows exclusief** (standaard bij een nieuwe installatie) verkleint de vertraging van je stem in de koptelefoon flink, maar andere programma’s hebben zolang geen geluid. **ASIO (gevorderd)** is voor geluidskaarten met een eigen stuurprogramma, of met het gratis [ASIO4ALL](https://asio4all.org/). Kalibreer het geluid nadat je de modus of de blokgrootte hebt gewijzigd.

![Instellingen > Geluid: microfoon, uitgang, stemniveau, vertraging en kalibratie](docs/img/tutorial-en/11-configuracoes-audio.png)

In **Instellingen > Microfoon en detectie**:

- **Gevoeligheid van de microfoon**: het minimale volume dat als stem telt. Verdwijnt de curve als je zacht zingt, verlaag hem dan; verschijnt hij bij geluid in de kamer, verhoog hem.
- **Elk octaaf accepteren**: dezelfde noot een octaaf hoger of lager zingen telt ook (standaard aan, zoals in UltraStar). Handig als de stem van het nummer in een ander bereik ligt dan de jouwe.

### 4. Het nummer kiezen en je voorbereiden

Klik bij **Zingen** op het nummer en het scherm **Voor het zingen** verschijnt:

- **Toonsoort**: -6 tot +6 halve tonen, zodat het nummer bij je stem past. De noten gaan mee omhoog of omlaag. De eerste keer in een nieuwe toonsoort heeft UVR ongeveer een minuut nodig om de audio voor te bereiden; daarna wordt die bewaard. Het programma onthoudt de toonsoort van elke gebruiker per nummer.
- **Tempo**: 50% tot 150% van het origineel, in stappen van 5, zonder de toonsoort te veranderen. Toonsoort en tempo kunnen tegelijk veranderen. Tekst, noten en score volgen het nummer. Net als bij de toonsoort duurt de eerste keer ongeveer een minuut.
- In een andere toonsoort of een ander tempo blijft de score **alleen in de geschiedenis**, buiten het lokale en de wereldranglijst: het scorebord vergelijkt iedereen op het originele nummer.
- **Mijn stem opnemen**: bewaart je stem, zonder de muziek, om later te beluisteren. Er is een ruimtelimiet (in **Instellingen > Opnames**); daarboven worden de oudste opnames gewist, met een waarschuwing vooraf.
- **Muziek** en **Originele stem**: het volume van elk bij de start. De zachte originele stem dient als gids.
- **Mijn stem in de luidspreker horen**: live meeluisteren van je stem via de uitgang van het programma, met de effecten uit **Stem en effecten**. Zet het uit als je microfoon al zelf kan meeluisteren.

Klik op **Doorgaan** om te kiezen wie er zingt, of op **Ander nummer** om terug te gaan naar de lijst.

![Voor het zingen: opnemen, meeluisteren, toonsoort en volumes](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. Wie zingt er?

Na **Doorgaan** vraagt het laatste scherm voor het zingen bij elk nummer wie er zingt. Klik op een gebruiker en het nummer begint. Wie het laatst zong, is al gekozen: dan volstaat een klik op **Zingen**. **Terug** gaat naar **Voor het zingen**. Elke **gebruiker** heeft eigen scores, records en opnames.

- **Nieuwe gebruiker** vraagt om een account van de **wereldranglijst**: klik op **Inloggen met een account** als je er een hebt, of op **Account maken**. De gebruiker krijgt de openbare gebruikersnaam van het account, en zijn scores kunnen naar het scorebord van iedereen. Meerdere mensen kunnen elk op hun eigen account ingelogd zijn op dezelfde computer.
- Zonder account zingen kan met de **Gast**, die altijd in de lijst staat: die scores blijven alleen in de geschiedenis.
- Rechtsklik op een gebruiker opent de opties: **Inloggen op een account** (een lokale gebruiker gaat online en houdt zijn hele geschiedenis) en **Hernoemen**.
- Op de kaart betekent de groene wolk: account verbonden. De grijze, doorgestreepte wolk betekent dat de gebruiker een account heeft, maar dat niemand er op deze computer op is ingelogd: de scores wachten in de wachtrij tot iemand weer inlogt.
- Een gebruiker uit de lijst halen gaat via **Instellingen > Gebruikers**. Zijn scores en opnames blijven bewaard, en dezelfde naam opnieuw toevoegen haalt alles terug.

![Wie zingt er? Lokale gebruikers en een gebruiker met account (groene wolk)](docs/img/tutorial-en/01-usuarios.png)

### 6. Tijdens het zingen

- De **vakjes** zijn de noten van het nummer: de hoogte van het vakje is de toonhoogte, de lengte is de duur. **Gouden** vakjes tellen dubbel.
- De **witte curve** is je stem, de hele tijd getekend. Waar je raak zingt, veranderen vakje en curve van kleur: **groen** precies in het midden van de noot, naar **oranje** bij de grens. Aan de kleur zie je of je zuiver zingt. Strepen bij vibrato zijn normaal. Uitzetten doe je met **Trefferkleuren** in **Instellingen > Startvolumes**.
- De **meters** in de hoek zijn alleen voor de lol en veranderen de score niet. **Vaart** stijgt met elk geraakt vak en daalt met elke misser; **dekking** is hoeveel van de laatste vakken je zuiver zong. De meters en de curve geven vonken, dan rook, dan vuur. Op **moeilijk** zet één misser de vaart op nul. Moeilijkheid en grootte staan in **Instellingen > Startvolumes**; de moeilijkheid wordt bij de sessie bewaard, dus wie luistert ziet wat jij zag.
- De **curve van de originele stem** (als het nummer een losse stem heeft) laat zien hoe de originele zanger het deed. Klik onderaan op **originele curve** om hem te tonen of te verbergen.
- De knop linksboven **pauzeert en gaat verder**.
- De **balk onder de tekst** toont het hele nummer. Klik op een punt om erheen te gaan.
- Onderaan veranderen de tekens **−** en **+** naast **muziek**, **originele stem** en **stem via speaker** elk volume terwijl je doorzingt.
- Om halverwege te stoppen, klik je onderaan op **stoppen**. Het programma vraagt het eerst: je kunt doorgaan, of bijvoorbeeld **Opnieuw beginnen** of **Opslaan en verlaten** kiezen.

![Tijdens het zingen: de witte curve is de stem, de vakjes zijn de noten](docs/img/cantar-en.png)

**Hoe de score werkt.** Vele keren per seconde vergelijkt het programma je stem met de noot van dat moment. Je zit goed als je minder dan een halve halve toon van het midden van de noot zit. Elke noot telt naar de tijd dat je erop zat; gouden noten wegen dubbel; *freestyle*- en *rap*-noten tellen niet. De eindscore loopt van 0 tot 10.000 en gaat over het hele nummer: stukken overslaan of eerder stoppen verlaagt hem. Heb je minder dan 80% van de noten gezongen, dan telt de sessie als **oefening**.

### 7. Resultaat

Aan het eind zie je de score, de gouden noten, de gemiddelde zuiverheid (hoe dicht je bij het midden van de noten bleef), de beste regel en het scorebord van het nummer.

- **Opslaan en naar de wereldranglijst sturen** is de hoofdknop als de score naar de wereldranglijst kan (de gebruiker heeft een account en verbetert zijn score daar). De score gaat samen met je opgenomen stem en de curve van wat je zong. Eerst legt een venster uit wat er wordt verstuurd en biedt het bij hier gemaakte nummers aan om ook de noten en de tekst te delen. Met **Niet meer vragen** aangevinkt gaat het de volgende keer meteen; terugdraaien kan met **Weer vragen** in Instellingen > Wereldranglijst.
- **Alleen opslaan** (of **Opslaan**, als de score niet naar de wereldranglijst kan) bewaart de score alleen op je computer. **Weggooien** gooit de sessie weg. Heb je stukken overgeslagen, dan kun je **Op het scorebord opslaan** of **Buiten het scorebord opslaan** (alleen in de geschiedenis) kiezen.
- **Opnieuw zingen** begint hetzelfde nummer opnieuw, met dezelfde persoon.
- **Verloop** toont de grafiek van je scores bij dit nummer (zie stap 8).

Alleen hele nummers, zonder overslaan en geen oefening, tellen voor records. Vooruit of terug springen over een stuk zonder noten, zoals het intro of een solo, telt niet als overslaan.

![Resultaat: score, gouden noten, gemiddelde zuiverheid en het scorebord van het nummer](docs/img/resultado-en.png)

### 8. Scores

Het onderdeel **Scores** heeft drie tabbladen; klik op een ervan:

- **Geschiedenis**: alle sessies, de nieuwste eerst. De knop bovenaan filtert op gebruiker. Klik op een sessie om de opname te horen. De wolk op elke regel toont de status in de wereldranglijst: kan verstuurd worden (grijs), in de wachtrij, verstuurd (groen) of geweigerd. Klik op de wolk van een sessie die kan om haar te versturen; houd bij de andere de muis erop om te zien waarom niet.
- **Lokaal**: de nummers met de 1e plaats van deze computer; klik op een nummer en de top ervan verschijnt ernaast, met de knop **Verloop**.
- **Wereld**: het scorebord van iedereen. Links de algemene lijst van nummers met hoeveel mensen ze zongen en wie 1e is; de knoppen **Alle** en **Alleen de mijne** filteren de lijst. Rechts de top 20 van het gekozen nummer, met de gebruikers van deze computer gemarkeerd en hun plaats, ook buiten de top. Iedereen staat er met zijn beste resultaat. Het driehoekje naast een score speelt die sessie met het nummer op jouw computer; daarvoor heb je een account nodig. Staat het nummer niet op de computer, dan maakt het programma de toonladder, downloadt het dezelfde USDB-versie of speelt het alleen de stem. **Weghalen**, bij scores van de accounts op deze computer, haalt de hele sessie van de wereldranglijst: score, stem en curve. **Delen**, onder **Noten en tekst**, verschijnt bij nummers die je op deze computer met een YouTube-link hebt gemaakt: als je ja zegt, kan iedereen die naar een sessie luistert het nummer op de eigen computer klaarzetten. **Niet meer delen** haalt het meteen weg.

**Verloop**: klik bij **Lokaal** of in het resultaat op **Verloop** voor een punt voor elke keer dat je het nummer zong, met de datum eronder, het record gemarkeerd en de trendlijn. De knoppen wisselen de maat:

- **Score**: van 0 tot 10.000.
- **Zuiverheid**: de typische afstand tussen je stem en de noot. Hoger in de grafiek is dichterbij.
- **Gezongen noten**: bij hoeveel noten je stem te horen was.

Klik op een punt om de opname van die dag te horen. Sessies die niet te vergelijken zijn, staan vaag en buiten de lijn, met de reden eronder: nummer halverwege gestopt, andere toonsoort of ander tempo, stille microfoon.

![Scores > Geschiedenis: de sessies en de wolk van elk](docs/img/tutorial-en/09-placar-historico.png)

![Scores > Lokaal](docs/img/tutorial-en/08-placar-recordes.png)

![Scores > Wereld: de algemene lijst en de top van het nummer, met de gebruiker van deze computer gemarkeerd](docs/img/tutorial-en/10-placar-online.png)

### 9. Opnames beluisteren

Klik in het onderdeel **Opnames** op een opname (of in de Geschiedenis op een regel) om te luisteren:

- Speelt je stem met de instrumentale versie, in de toonsoort waarin je zong, met de curve van je stem.
- De knop linksboven pauzeert en gaat verder. Klik op de balk onder de tekst om naar een ander punt van het nummer te gaan.
- Onderaan veranderen **−** en **+** het volume van je stem, de muziek en de originele stem, en **terug** gaat naar de lijst.
- De knop **Effecten** bovenaan opent het paneel met galm, equalizer, compressie en het stemvolume. Het opgenomen bestand bewaart altijd je originele stem; effecten gelden alleen bij het luisteren en exporteren.
- Klik onderaan op **exporteren** om de stem met de muziek of alleen de stem op te slaan, als MP3 of WAV, zoals het nu klinkt (met de huidige volumes en effecten). Of een MP4-**video** (1080p of 720p, met 60 of 30 beelden per seconde) met de curve, de tekst en de oplopende score: dat duurt een paar minuten en UVR moet geïnstalleerd zijn.
- Om een opname te verwijderen, ga je er in de lijst heen met de pijlen onderaan en klik je op **verwijderen**. Het programma vraagt om bevestiging, en de score blijft in de geschiedenis.
- **Nummer ontbreekt**: het nummer staat niet meer op de computer. Bij het openen maakt het programma de toonladder opnieuw of biedt het aan dezelfde USDB-versie te downloaden; kent het de versie niet, dan speelt het alleen de stem.

![Opnames: de opnames van elke gebruiker](docs/img/tutorial-en/06-gravacoes.png)

![Een opname beluisteren, met de stemcurve en de knop voor de effecten](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. Nieuwe nummers

Klik bij **Zingen** op **Nummers toevoegen**. Er zijn twee wegen: **Ik heb het al of wil het kant-en-klaar downloaden**, voor UltraStar-nummers die al bestaan, en **Zelf maken**, voor een nummer dat nog niemand heeft gemaakt (zie verderop).

![Nummers toevoegen: de twee wegen](docs/img/tutorial-en/13-adicionar-caminhos.png)

Bij **Ik heb het al of wil het kant-en-klaar downloaden**:

1. **Zoeken in USDB** zoekt in [USDB](https://usdb.animux.de/), de site met noten en teksten voor UltraStar, binnen het programma (gratis account van de site nodig; je kunt het in het programma aanmaken). **USDB openen** opent de site in de browser, als je de `.txt` liever daar downloadt.
2. **De map openen** opent de invoermap. Zet de `.txt` daarin.
3. **Voorbereiden**: het programma downloadt de YouTube-audio die in de `.txt` staat (tag `#VIDEO`), scheidt met UVR de stem van de instrumentale versie en zet het klare nummer in je map met nummers. De balk toont de voortgang en de resterende tijd.

![Nummers toevoegen: USDB, invoermap en voorbereiden](docs/img/tutorial-en/05-adicionar-musicas.png)

**Zoeken in USDB**: meld je aan met je account van de site (**Onthouden op deze pc** bewaart het wachtwoord in Windows Referentiebeheer; daarna toont het veld alleen puntjes en wacht het programma tot je op **Aanmelden** klikt). Zoek op artiest en titel; **Meer zoekopties** geeft dezelfde velden als de site (editie, taal, genre, jaar, maker, volgorde, nummers per pagina, alleen met gouden noten, alleen gecontroleerd [SC]). Klik op een nummer om het in de **wachtrij** te zetten: het programma wacht vóór elke download het aftellen af dat de site vraagt, zoals in de browser (wie eigen nummers naar USDB heeft gestuurd, wacht korter), en de `.txt` gaat vanzelf naar de invoermap. Met **Nieuwe nummers automatisch voorbereiden** (Instellingen > Nummers en scheiding, standaard aan) gaat elk nummer meteen naar de voorbereiding: de YouTube-audio downloadt tegelijk (standaard tot 5) en de stem wordt één nummer tegelijk gescheiden. De wachtrij loopt door als je het scherm verlaat of het programma sluit. Ze is ingeklapt tot één regel; klik op de titel om de lijst te zien.

![Zoeken in USDB: meer opties en de wachtrij met het aftellen van de site](docs/usdb/3-buscar-en.png)

> **USDB op eigen risico.** Kara-o-que? hoort niet bij USDB en wacht nog op toestemming van het team van de site. Het programma gedraagt zich als iemand die de site gebruikt: het zoekt en downloadt alleen wat jij vraagt, één verzoek tegelijk met minstens 1 seconde ertussen, respecteert de wachttijd van elke download en stopt als de site weigert of verandert. Om alles uit te zetten, zet je `"usdb": {"enabled": false}` in `config.json` in de gegevensmap.

De eerste keer vraagt het om **yt-dlp** en **Deno** (68 MB, om YouTube te lezen) en het scheidingsmodel (913 MB) te downloaden, altijd van de officiële sites en met controle van elk bestand. Download alleen nummers die je mag gebruiken; de audio blijft op je computer.

**Video met leeftijdsgrens?** Kies in **Instellingen > Nummers en scheiding > YouTube-account** de browser waarin je bij YouTube bent ingelogd (**Firefox** is het betrouwbaarst; op Windows blokkeren Chrome en Edge het lezen meestal) of een `cookies.txt` die met een extensie is geëxporteerd. De login wordt alleen tijdens het downloaden gebruikt; het programma bewaart of verstuurt niets.

In **Instellingen > Nummers en scheiding > Scheidingsmodel** kun je het UVR-model wisselen. De standaard is MB-Roformer-Kim; andere modellen installeer je via UVR zelf. Met een NVIDIA-videokaart duurt een nummer van 4 minuten ongeveer anderhalve minuut; alleen met de processor veel langer.

![Instellingen > Nummers en scheiding: mappen, UVR en YouTube-account](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Zelf maken**: klik op **Een nummer maken** en vul in:

1. Plak de **YouTube-link** en klik op **Video lezen**: het programma vult de titel en de artiest in en zoekt meteen de tekst in de vrije database [LRCLIB](https://lrclib.net/). Staat die er niet in, plak dan de tekst, één zin per regel. Een geluidsbestand van je computer kan ook.
2. Klik op **Maken**. Het programma scheidt de stem met UVR, luistert naar wat er wordt gezongen en toont de volledige tekst, met de herhaalde refreinen. Controleer die en klik op **Noten maken**.
3. Het nummer verschijnt bij **Zingen**. Klik op **Noten bewerken** op de regel van het nummer om het te verbeteren: sleep een noot om de toonhoogte of plaats te wijzigen, sleep de uiteinden om de lengte te wijzigen en klik met rechts om te verwijderen. Elke verbetering wordt meteen opgeslagen, en **Terug naar de noten van het programma** maakt alles ongedaan. Dezelfde knop staat bij nummers uit de USDB en nummers die je zelf hebt toegevoegd: het originele bestand verandert niet, en je correcties worden een versie “bewerkt” met een eigen scorebord.

De eerste keer downloadt het programma de analysemodellen van [Hugging Face](https://huggingface.co/): 1,62 GB om de tekst te horen en 1,26 GB per taal. Ze blijven op je computer, en de hele analyse gebeurt daar. Met een videokaart duurt het een paar minuten per nummer. De noten zijn goed, maar niet perfect: luister ernaar en verbeter ze. **Criteria van de analyse** is voor wie de getallen achter de analyse wil wijzigen.

![Een nummer maken: de link, de tekst en de taal](docs/img/tutorial-en/14-criar-musica.png)

![Noteneditor: de vakken, de stemcurve en de tekst](docs/img/tutorial-en/15-editor-de-notas.png)

**Oefentoonladders**: klik bij **Zingen** op **Toonladder maken** en kies de toonladder (majeur, natuurlijk, harmonisch of melodisch mineur, majeur- of mineur-pentatonisch, chromatisch, of de modi Dorisch, Frygisch, Lydisch, Mixolydisch en Locrisch), de grondtoon, het octaaf, de omvang (1 of 2 octaven), de richting (omhoog, omlaag, of omhoog en omlaag), de duur van elke noot, de ruimte tussen noten, de herhalingen, de **adempauze** ertussen (0,5 tot 5 seconden) en de klank: **Piano** (de [Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) van Alexander Holm, CC-BY 3.0, door het programma gelijkzwevend gestemd) of **Synthetisch**. Het scherm toont de noten en de totale duur. **Maken en openen** doet de rest: het programma schrijft de UltraStar-`.txt` en de audio naar `Oefentoonladders` in je nummermap en opent de toonladder om te zingen. Een toonladder met dezelfde noten en tijden wordt niet opnieuw gemaakt: de bestaande gaat open. Toonladders die alleen in de pauze verschillen, delen hetzelfde scorebord. Scores op toonladders tellen mee in het lokale scorebord en kunnen naar de wereldranglijst, zoals bij elk nummer.

### 11. De instellingen, een voor een

| Categorie | Wat erin zit |
| --- | --- |
| **Geluid** | Microfoon, geluidsuitgang, geluid kalibreren, hetzelfde volume voor alle nummers. |
| **Microfoon en detectie** | Gevoeligheid, elk octaaf accepteren. |
| **Stem en effecten** | Meeluisteren van de stem in de luidspreker en het volume daarvan; galm (kleine kamer, podium of kerk), equalizer (lage, midden- en hoge tonen), compressie, laag gerommel wegsnijden en het volume van de opgenomen stem. Gelden voor live meeluisteren en voor het beluisteren en exporteren van opnames. |
| **Startvolumes** | De volumes van muziek, originele stem en je stem bij het begin van het zingen en bij het beluisteren van opnames; de originele curve tonen; meters voor vaart en dekking, met moeilijkheid en grootte; trefferkleuren; korte gaten in de curve overbruggen. |
| **Opnames** | Beginnen met opnemen aan, maximale ruimte, map voor opnames en exportmap. |
| **Nummers en scheiding** | Mappen met nummers, UVR en scheidingsmodel, YouTube-account. |
| **Uiterlijk en taal** | Taal (10 keuzes of die van Windows), volledig scherm, versie. |
| **Wereldranglijst** | Alle scores automatisch versturen, één schakelaar voor alle accounts (standaard uit), en de wachtrij. |
| **Gebruikers** | De lijst met gebruikers, om weg te halen wie je niet meer gebruikt. |

### 12. Waar je gegevens staan

- Scores, gebruikers en instellingen: `%APPDATA%\Kara-o-que`. De-installeren wist ze niet.
- Opnames en exports: in de mappen gekozen in **Instellingen > Opnames**.
- Login van de wereldranglijst: in **Windows Referentiebeheer**, één item per account. Het wachtwoord wordt nooit bewaard, alleen het token dat de login vernieuwt. **Uitloggen** wist het item.
- De wereldranglijst krijgt alleen de gebruikersnaam, het land (als je er een kiest), het nummer (artiest, titel, de noten die punten geven en het USDB-nummer, als dat er is), de samenvatting van de score en je stem met de curve van wat je zong, alleen met jouw toestemming. Het geluid wordt nooit verstuurd. De tekst alleen als je de noten deelt van een nummer dat je in het programma hebt gemaakt. Details in [Privacy](PRIVACY.md#english).

### 13. Als iets niet goed gaat

- **De curve verschijnt niet of valt vaak weg**: controleer de microfoon in **Instellingen > Geluid** (er is een niveaumeter) en verlaag de **Gevoeligheid van de microfoon**. Tijdens het zingen wordt het bolletje naast je naam groen als het programma je stem hoort.
- **De curve loopt voor of achter op de noten**: doe **Geluid kalibreren** opnieuw.
- **De curve springt een octaaf**: laat **Elk octaaf accepteren** aan.
- **Het nummer verandert niet van toonsoort, scheidt de stem niet of exporteert geen video**: UVR ontbreekt. Klik op **UVR installeren** in de melding zelf of in **Instellingen > Nummers en scheiding**: het programma kiest de juiste versie voor je videokaart, downloadt die en opent het installatieprogramma. Je kunt UVR ook downloaden via de [UVR-pagina](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **Microfoon of koptelefoon losgekoppeld**: het programma pauzeert en meldt het. Steek ze weer in en klik linksboven op de knop om verder te gaan: het nummer gaat verder vanaf het begin van de regel.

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
| `crates/koq-core` | UltraStar, toonhoogtedetectie (SwiftF0), score, stemeffecten. Geen I/O. |
| `crates/koq-audio` | Audio-engine (WASAPI), opnemen, live meeluisteren, latentie. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Decoderen en luidheid, SQLite-database en opnames, nieuwe nummers. |
| `crates/koq-studio`, `koq-hear`, `koq-create` | Nummers maken: de analyse die de noten maakt, de netwerken die de stem horen en de wachtrij. |
| `crates/koq-api` | Het enige deel dat Flutter ziet ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | De Flutter-interface. |
| `supabase/` | De wereldranglijst: database, toegangsregels en de functie die elke score controleert. |

Kara-o-que? is de nieuwe versie van de [karaoke in Python](https://github.com/ContinenteCNC/Kara-oque).

## Steunen

Kara-o-que? is gratis en open source, en dat blijft zo. Heb je er iets aan gehad en wil je de ontwikkeling steunen, dan kan dat via [Ko-fi](https://ko-fi.com/continentecnc). Het is vrijwillig: niets in het programma hangt ervan af.

## Licentie

[MIT](LICENSE). Er zitten geen nummers bij het project. Vermeldingen van derden in [THIRD_PARTY.md](THIRD_PARTY.md).
