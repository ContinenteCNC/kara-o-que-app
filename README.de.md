<div align="center">

# 🎤 Kara-o-que?

<a href="https://github.com/ContinenteCNC/kara-o-que-app/releases/latest/download/Kara-o-que-Setup.exe"><img src="docs/img/baixar-de.png" width="560" alt="Kara-o-que? für Windows hier herunterladen"></a>

**Das Karaoke, das deine Stimme zeigt, wie sie wirklich ist: als durchgehende Kurve, nicht nur "in der Box oder daneben".**

Spielt UltraStar-Deluxe-Songs · Rust + Flutter · Windows · Kostenlos und quelloffen

[Português](README.md) · [English](README.en.md) · **Deutsch** · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Русский](README.ru.md) · [Українська](README.uk.md)

![Beim Singen: die weiße Kurve ist die Stimme, die Kästen sind die Noten](docs/img/cantar-en.png)

</div>

## Warum noch ein Karaoke?

In üblichen Karaoke-Spielen wird jede Note zu Ja oder Nein: Box getroffen oder nicht. **Kara-o-que?** zeichnet deine Tonhöhe **die ganze Zeit**, wie ein Oszilloskop für die Stimme. Du siehst das Vibrato, den verspäteten Einsatz, das Gleiten von einer Note zur nächsten und wie weit du darüber oder darunter lagst. Wer besser werden will, sieht genau, wo.

## Was es kann

- 🎶 **Spielt deine UltraStar-Songs** (`.txt` + Audio) so, wie sie sind, auch in Unterordnern.
- 〰️ **Durchgehende Tonhöhenkurve**, die von Orange zu Grün wechselt, je näher du der Note kommst. So siehst du sofort, ob du richtig singst.
- 🔥 **Anzeigen für Schwung und Abdeckung**, wie im Auto-Cockpit: Sie sprühen Funken, rauchen und fangen Feuer, wenn du triffst. Leicht, mittel oder schwer, ohne die Punkte zu ändern.
- 🏆 **Punkte von 0 bis 10.000**, goldene Noten, Bestenliste pro Song und Verlauf jeder Person.
- 📈 **Entwicklung pro Lied**: ein Diagramm mit jedem Mal, das du es gesungen hast, um zu sehen, wie Punkte und Intonation besser werden.
- 🌍 **Optionale Weltrangliste**: Konto anlegen und die Ergebnisse, die du willst, an die Internet-Bestenliste senden. Dort steht nur dein Benutzername. Ohne Konto läuft alles offline. Jedes Ergebnis geht mit deiner aufgenommenen Stimme, mit deiner Erlaubnis, und wer ein Konto hat, kann die Sitzungen anderer anhören. [Datenschutz](PRIVACY.md#english).
- 🎙️ **Nimm deine Stimme auf** und hör sie später mit dem Instrumental, mit Hall, Equalizer und Kompressor. Export als MP3 oder WAV. Oder exportiere ein MP4-**Video** mit der Kurve, dem Text und den steigenden Punkten.
- 🎚️ **Tonart** (-6 bis +6 Halbtöne) und **Tempo** (50 % bis 150 %) des Liedes ändern, zusammen oder einzeln, zum Üben oder passend zu deiner Stimme.
- 🔊 **Gleiche Lautstärke für alle Songs** und **deine Stimme live über die Lautsprecher**.
- 🎹 **Übungstonleitern**: Das Programm erzeugt Tonleitern (Dur, Moll, Pentatonik, chromatisch und Kirchentonarten) in jeder Tonart und Oktave, gespielt auf einem aufgenommenen Flügel, und fügt sie deinen Liedern hinzu. Die Punkte zählen in der lokalen und der Weltrangliste.
- ✂️ **Neue Songs**: trennt Gesang und Instrumental mit [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- 🎼 **Eigene Lieder erstellen**: Aus einem YouTube-Video oder einer Datei und dem Text trennt das Programm die Stimme, passt jede Silbe ein, misst die Tonhöhe und macht die Noten. Danach korrigierst du in einem Noteneditor, was du willst. Für Lieder auf Portugiesisch und Englisch.
- 🌐 **In 10 Sprachen**: Portugiesisch, Englisch, Spanisch, Französisch, Deutsch, Italienisch, Niederländisch, Polnisch, Russisch und Ukrainisch.

![Ergebnis: Punkte, goldene Noten, mittlere Intonation und Bestenliste des Songs](docs/img/resultado-en.png)

## Installieren

Der Windows-Installer (`Kara-o-que-Setup.exe`, ~33 MB) braucht keine Administratorrechte und bietet an, Ultimate Vocal Remover zu installieren, der Gesang trennt und die Tonart ändert. **Es sind keine Songs dabei**: Nimm deine eigenen. Den neuesten Installer gibt es unter [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Anleitung

Ein Rundgang durch alles, was das Programm kann, in der Reihenfolge, in der du es brauchst. Die Fußzeile jedes Bildschirms zeigt, was dort möglich ist: einfach anklicken.

### 1. Installieren und öffnen

1. Starte `Kara-o-que-Setup.exe`. Es fragt nach der Sprache, installiert in deinen Benutzerordner (ohne Administratorrechte) und bietet an, **Ultimate Vocal Remover (UVR)** zu installieren. UVR ist optional, aber ohne ihn kann das Programm weder die Tonart ändern noch die Stimme neuer Lieder trennen. Das Installationsprogramm schlägt die passende Version für deine Grafikkarte vor.
2. Die Seitenleiste hat vier Bereiche: **Singen**, **Aufnahmen**, **Punkte** und **Einstellungen**. Ein Klick öffnet sie. **Programm schließen** steht unten in der Leiste. Den Vollbildmodus findest du unter **Einstellungen > Aussehen und Sprache**.
3. Benutze Kopfhörer. Mit Lautsprechern hört das Mikrofon die Musik und die Erkennung kommt durcheinander.
4. Wenn eine neue Version erscheint, sagt dir das Programm beim Öffnen Bescheid. Klicke auf **Herunterladen und installieren**: Es lädt den Installer herunter, prüft ihn und öffnet ihn. Deine Lieder, Punkte, Aufnahmen und Einstellungen bleiben, wie sie sind.

### 2. Deine Lieder hinzufügen

Das Programm liest Lieder im Format von **UltraStar Deluxe**: ein Ordner pro Lied, mit der `.txt` (Noten und Text) und dem Audio, auf das sie zeigt.

1. Wähle unter **Einstellungen > Lieder und Trennung > Liederordner** den Ordner mit deinen Liedern. Unterordner zählen mit, und du kannst mehrere Ordner haben.
2. Unter **Singen** zeigt jedes Lied seinen Zustand:
   - **Bereit**: Lied, getrennte Stimme und Instrumental sind da.
   - **Ohne getrennte Stimme**: singbar, aber ohne Kurve der Originalstimme und ohne die Stimme leiser zu stellen.
   - **Ohne Ton** oder **Fehler in der .txt**: die Audiodatei fehlt oder die `.txt` hat einen Fehler (die Meldung nennt die Zeile).
3. Das Suchfeld oben sucht nach Titel, Interpret oder einem Stück Liedtext. Die Filter oben zeigen **Alle**, **Bereit**, **Duette**, **Nie gesungen**, **Mit Rekord** und **Tonleitern**.

Noch keine Lieder? Siehe Schritt 10.

![Lieder: die Liste mit dem Zustand jedes Lieds](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Den Ton einmal einrichten

Unter **Einstellungen > Audio**:

- **Mikrofon** und **Audioausgabe**: wähle deine Geräte. Wird eines bei offenem Programm abgezogen, meldet es das und nimmt es wieder, sobald es zurück ist.
- **Audio kalibrieren**: halte eine Seite des Kopfhörers ans Mikrofon und sei 14 Sekunden still. Das Programm spielt kurze Töne und misst die Verzögerung zwischen Ausgabe und Rückkehr über das Mikrofon. So liegt deine Kurve auf den Noten. Wiederhole es, wenn du Mikrofon, Kopfhörer oder Soundkarte wechselst.
- **Verzögerungsausgleich**: die von der Kalibrierung gemessene Verzögerung; du kannst sie von Hand anpassen, wenn die Kurve noch zu früh oder zu spät wirkt.
- **Gleiche Lautstärke für alle Lieder**: gleicht lauter oder leiser aufgenommene Lieder aus (standardmäßig an).
- **Tonmodus**: wie der Ton zur Soundkarte kommt. **Windows normal** läuft neben anderen Programmen. **Windows exklusiv** (Standard bei einer Neuinstallation) verringert die Verzögerung deiner Stimme im Kopfhörer deutlich, aber andere Programme haben so lange keinen Ton. **ASIO (fortgeschritten)** ist für Soundkarten mit eigenem Treiber oder mit dem kostenlosen [ASIO4ALL](https://asio4all.org/). Kalibriere das Audio, nachdem du den Modus oder die Blockgröße geändert hast.

![Einstellungen > Audio: Mikrofon, Ausgabe, Stimmpegel, Verzögerung und Kalibrierung](docs/img/tutorial-en/11-configuracoes-audio.png)

Unter **Einstellungen > Mikrofon und Erkennung**:

- **Mikrofonempfindlichkeit**: die Mindestlautstärke, die als Stimme zählt. Verschwindet die Kurve beim leisen Singen, senke sie; erscheint sie mit Raumgeräuschen, erhöhe sie.
- **Jede Oktave akzeptieren**: dieselbe Note eine Oktave höher oder tiefer zählt auch (standardmäßig an, wie bei UltraStar). Nützlich, wenn die Stimme des Lieds in einer anderen Lage liegt als deine.

### 4. Lied wählen und vorbereiten

Klicke unter **Singen** auf das Lied, dann erscheint der Bildschirm **Vor dem Singen**:

- **Tonart**: -6 bis +6 Halbtöne, damit das Lied zu deiner Stimme passt. Die Noten wandern mit. Beim ersten Mal in einer neuen Tonart braucht UVR etwa eine Minute für das Audio; danach bleibt es gespeichert. Das Programm merkt sich die Tonart jedes Benutzers für jedes Lied.
- **Tempo**: 50 % bis 150 % des Originals, in 5er-Schritten, ohne die Tonart zu ändern. Tonart und Tempo lassen sich gleichzeitig ändern. Text, Noten und Punkte folgen dem Lied. Wie bei der Tonart dauert das erste Mal etwa eine Minute.
- In anderer Tonart oder anderem Tempo bleibt die Punktzahl **nur im Verlauf**, außerhalb der lokalen und der Weltrangliste: die Wertung vergleicht alle mit dem Originallied.
- **Meine Stimme aufnehmen**: speichert deine Stimme ohne Musik zum späteren Anhören. Es gibt ein Platzlimit (unter **Einstellungen > Aufnahmen**); darüber werden die ältesten Aufnahmen gelöscht, mit Hinweis vorher.
- **Musik** und **Originalstimme**: die Lautstärke beider zu Beginn. Die leise Originalstimme dient als Führung.
- **Meine Stimme im Lautsprecher hören**: Live-Mithören deiner Stimme über die Ausgabe des Programms, mit den Effekten aus **Stimme und Effekte**. Schalte es aus, wenn dein Mikrofon schon ein eigenes Mithören hat.

Klicke auf **Weiter**, um zu wählen, wer singt, oder auf **Lied wechseln**, um zur Liste zurückzugehen.

![Vor dem Singen: Aufnahme, Mithören, Tonart und Lautstärken](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. Wer singt?

Nach **Weiter** fragt der letzte Bildschirm vor dem Singen bei jedem Lied, wer singt. Klicke auf einen Benutzer, und das Lied beginnt. Wer zuletzt gesungen hat, ist schon ausgewählt: Dann genügt ein Klick auf **Singen**. **Zurück** führt zu **Vor dem Singen**. Jeder **Benutzer** hat eigene Punkte, Rekorde und Aufnahmen.

- **Neuer Benutzer** fragt nach einem Konto der **Weltrangliste**: Klicke auf **Mit einem Konto anmelden**, wenn du schon eins hast, oder auf **Konto erstellen**. Der Benutzer übernimmt den öffentlichen Benutzernamen des Kontos, und seine Punkte können in die Rangliste aller. Mehrere Personen können auf demselben Computer jeweils in ihrem eigenen Konto angemeldet sein.
- Zum Singen ohne Konto gibt es den **Gast**, der immer in der Liste steht: Seine Punkte bleiben nur im Verlauf.
- Rechtsklick auf einen Benutzer öffnet die Optionen: **In einem Konto anmelden** (ein lokaler Benutzer geht online und behält seinen ganzen Verlauf) und **Umbenennen**.
- Auf der Karte bedeutet die grüne Wolke: Konto verbunden. Die graue, durchgestrichene Wolke bedeutet: Der Benutzer hat ein Konto, aber niemand ist auf diesem Computer angemeldet; die Punkte warten in der Warteschlange bis zur nächsten Anmeldung.
- Einen Benutzer aus der Liste nehmen geht unter **Einstellungen > Benutzer**. Seine Punkte und Aufnahmen bleiben erhalten, und derselbe Name holt alles zurück.

![Wer singt? Lokale Benutzer und ein Benutzer mit Konto (grüne Wolke)](docs/img/tutorial-en/01-usuarios.png)

### 6. Beim Singen

- Die **Kästen** sind die Noten des Lieds: Höhe des Kastens = Tonhöhe, Länge = Dauer. **Goldene** Kästen zählen doppelt.
- Die **weiße Kurve** ist deine Stimme, die ganze Zeit gezeichnet. Wo du triffst, wechseln Kasten und Kurve die Farbe: **Grün** genau in der Mitte der Note, **Orange** nahe der Grenze des Treffers. An der Farbe erkennst du, ob du richtig singst. Streifen beim Vibrato sind normal. Zum Ausschalten nimm **Trefferfarben** unter **Einstellungen > Start-Lautstärken**.
- Die **Anzeigen** in der Ecke dienen nur dem Spaß und ändern die Punkte nicht. Der **Schwung** steigt mit jedem getroffenen Kasten und fällt mit jedem Fehler; die **Abdeckung** zeigt, wie viel der letzten Kästen du richtig gesungen hast. Anzeigen und Kurve sprühen Funken, dann kommt Rauch, dann Feuer. Auf **schwer** setzt ein Fehler den Schwung auf null. Schwierigkeit und Größe stehen unter **Einstellungen > Start-Lautstärken**; die Schwierigkeit wird mit der Sitzung gespeichert, und wer zuhört, sieht dasselbe wie du.
- Die **Kurve der Originalstimme** (wenn das Lied eine getrennte Stimme hat) zeigt, wie der Originalsänger es gemacht hat. Klicke in der Fußzeile auf **Originalkurve**, um sie zu zeigen oder auszublenden.
- Der Knopf oben links **hält an und setzt fort**.
- Der **Balken unter dem Liedtext** zeigt das ganze Lied. Klicke auf eine Stelle, um dorthin zu springen.
- In der Fußzeile ändern die Zeichen **−** und **+** neben **Musik**, **Originalstimme** und **Stimme im Lautsprecher** jede Lautstärke, ohne dass du aufhören musst.
- Zum Aufhören mittendrin klicke in der Fußzeile auf **stoppen**. Das Programm fragt vorher: Du kannst weitersingen oder zum Beispiel **Neu anfangen** oder **Speichern und verlassen** wählen.

![Beim Singen: die weiße Kurve ist die Stimme, die Kästen sind die Noten](docs/img/cantar-en.png)

**So werden die Punkte berechnet.** Viele Male pro Sekunde vergleicht das Programm deine Stimme mit der Note dieses Moments. Du triffst, wenn du weniger als einen halben Halbton von der Mitte der Note entfernt bist. Jede Note zählt nach der Zeit, die du auf ihr warst; goldene zählen doppelt; *Freestyle*- und *Rap*-Noten zählen nicht. Die Endpunktzahl geht von 0 bis 10.000 und bezieht das ganze Lied ein: Stellen überspringen oder früher aufhören senkt sie. Hast du weniger als 80 % der Noten gesungen, gilt die Sitzung als **Übung**.

### 7. Ergebnis

Am Ende siehst du Punkte, goldene Noten, die durchschnittliche Intonation (wie nah du an der Mitte der Noten warst), die beste Zeile und die Bestenliste des Lieds.

- **Speichern und an die Weltrangliste senden** ist der Hauptknopf, wenn die Punkte an die Weltrangliste gehen können (der Benutzer hat ein Konto und übertrifft seine Punkte dort). Die Punkte gehen zusammen mit deiner aufgenommenen Stimme und der Kurve deines Gesangs. Vorher erklärt ein Fenster, was gesendet wird, und bietet bei hier erstellten Liedern an, auch Noten und Text zu teilen. Ist **Nicht mehr fragen** angekreuzt, geht es beim nächsten Mal direkt; rückgängig mit **Wieder fragen** unter Einstellungen > Weltrangliste.
- **Nur speichern** (oder **Speichern**, wenn die Punkte nicht an die Weltrangliste gehen können) behält die Punkte nur auf deinem Computer. **Verwerfen** wirft die Sitzung weg. Hast du Stellen übersprungen, kannst du **In der Wertung speichern** oder **Außerhalb der Wertung speichern** (nur im Verlauf) wählen.
- **Nochmal singen** beginnt dasselbe Lied mit derselben Person von vorn.
- **Entwicklung** zeigt das Diagramm deiner Punkte bei diesem Lied (siehe Schritt 8).

Für Rekorde zählen nur ganze Lieder, ohne Sprünge und keine Übung. Eine Stelle ohne Noten zu überspringen, vorwärts oder zurück, etwa das Intro oder ein Solo, zählt nicht als Sprung.

![Ergebnis: Punkte, goldene Noten, mittlere Intonation und Bestenliste des Songs](docs/img/resultado-en.png)

### 8. Punkte

Der Bereich **Punkte** hat drei Reiter; klicke auf einen:

- **Verlauf**: alle Sitzungen, die neueste zuerst. Der Knopf oben filtert nach Benutzer. Klicke auf eine Sitzung, um ihre Aufnahme zu hören. Die Wolke jeder Zeile zeigt den Stand in der Weltrangliste: kann gesendet werden (grau), in der Warteschlange, gesendet (grün) oder abgelehnt. Klicke auf die Wolke einer Sitzung, die gehen kann, um sie zu senden; bei den anderen zeigt die Maus darüber den Grund.
- **Lokal**: die Lieder mit dem 1. Platz dieses Computers; klicke auf ein Lied, und seine Bestenliste erscheint daneben, mit dem Knopf **Entwicklung**.
- **Welt**: die Rangliste aller. Links die Gesamtliste der Lieder mit der Zahl der Sänger und dem Ersten; die Knöpfe **Alle** und **Nur meine** filtern die Liste. Rechts die Top 20 des gewählten Lieds, mit den Benutzern dieses Computers hervorgehoben und ihrer Platzierung auch außerhalb der Top. Jede Person erscheint mit ihrem besten Ergebnis. Das Dreieck neben einem Ergebnis spielt diese Sitzung mit dem Lied auf deinem Computer; dafür brauchst du ein Konto. Fehlt das Lied, erstellt das Programm die Tonleiter, lädt dieselbe USDB-Version herunter oder spielt nur die Stimme. **Entfernen** bei den Ergebnissen der Konten dieses Computers nimmt die ganze Sitzung aus der Weltrangliste: Punkte, Stimme und Kurve. **Teilen** unter **Noten und Text** erscheint bei Liedern, die du auf diesem Computer mit einem YouTube-Link erstellt hast: Wenn du zustimmst, kann jeder, der eine Sitzung davon hört, das Lied auf dem eigenen Computer einrichten. **Nicht mehr teilen** nimmt es sofort heraus.

**Entwicklung**: Klicke unter **Lokal** oder im Ergebnis auf **Entwicklung**, um einen Punkt für jedes Mal zu sehen, das du das Lied gesungen hast, mit dem Datum darunter, dem hervorgehobenen Rekord und der Trendlinie. Die Knöpfe wechseln den Messwert:

- **Punktzahl**: von 0 bis 10.000.
- **Intonation**: der typische Abstand zwischen deiner Stimme und der Note. Je höher im Diagramm, desto näher.
- **Gesungene Töne**: bei wie vielen Noten deine Stimme zu hören war.

Klicke auf einen Punkt, um die Aufnahme jenes Tages zu hören. Sitzungen, die sich nicht vergleichen lassen, sind blass und nicht in der Linie, mit dem Grund darunter: Lied mittendrin beendet, andere Tonart oder anderes Tempo, stummes Mikrofon.

![Punkte > Verlauf: die Sitzungen und die Wolke jeder einzelnen](docs/img/tutorial-en/09-placar-historico.png)

![Punkte > Lokal](docs/img/tutorial-en/08-placar-recordes.png)

![Punkte > Welt: die Gesamtliste und die Top des Lieds, mit dem Benutzer dieses Computers hervorgehoben](docs/img/tutorial-en/10-placar-online.png)

### 9. Aufnahmen anhören

Klicke im Bereich **Aufnahmen** auf eine Aufnahme (oder im Verlauf auf eine Zeile), um sie anzuhören:

- Spielt deine Stimme mit dem Instrumental, in der Tonart, in der du gesungen hast, mit deiner Stimmkurve.
- Der Knopf oben links hält an und setzt fort. Klicke auf den Balken unter dem Liedtext, um zu einer anderen Stelle zu springen.
- In der Fußzeile ändern **−** und **+** die Lautstärke deiner Stimme, der Musik und der Originalstimme, und **zurück** führt zur Liste.
- Der Knopf **Effekte** oben öffnet das Feld mit Hall, Equalizer, Kompression und Stimmlautstärke. Die Aufnahmedatei behält immer deine Originalstimme; Effekte wirken nur beim Anhören und Exportieren.
- Klicke in der Fußzeile auf **exportieren**, um die Stimme mit der Musik oder nur die Stimme zu speichern, als MP3 oder WAV, so wie es gerade klingt (mit den aktuellen Lautstärken und Effekten). Oder ein MP4-**Video** (1080p oder 720p, mit 60 oder 30 Bildern pro Sekunde) mit der Kurve, dem Text und den steigenden Punkten: Das dauert ein paar Minuten und braucht UVR.
- Zum Löschen gehe mit den Pfeilen der Fußzeile in der Liste zur Aufnahme und klicke auf **löschen**. Das Programm fragt nach, und die Punkte bleiben im Verlauf.
- **Lied fehlt**: Das Lied ist nicht mehr auf dem Computer. Beim Öffnen erstellt das Programm die Tonleiter neu oder bietet an, dieselbe USDB-Version herunterzuladen; kennt es die Version nicht, spielt es nur die Stimme.

![Aufnahmen: die Aufnahmen jedes Benutzers](docs/img/tutorial-en/06-gravacoes.png)

![Eine Aufnahme anhören, mit der Stimmkurve und dem Knopf für die Effekte](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. Neue Lieder

Klicke unter **Singen** auf **Lieder hinzufügen**. Es gibt zwei Wege: **Ich habe es schon oder will es fertig herunterladen** für UltraStar-Lieder, die es schon gibt, und **Neu erstellen** für ein Lied, das noch niemand gemacht hat (siehe unten).

![Lieder hinzufügen: die zwei Wege](docs/img/tutorial-en/13-adicionar-caminhos.png)

Unter **Ich habe es schon oder will es fertig herunterladen**:

1. **Im USDB suchen** sucht in [USDB](https://usdb.animux.de/), der Seite mit UltraStar-Noten und -Texten, direkt im Programm (kostenloses Konto der Seite nötig; es lässt sich im Programm anlegen). **USDB öffnen** öffnet die Seite im Browser, falls du die `.txt` lieber dort herunterlädst.
2. **Ordner öffnen** öffnet den Eingangsordner. Lege die `.txt` dort ab.
3. **Vorbereiten**: Das Programm lädt das in der `.txt` angegebene YouTube-Audio (Tag `#VIDEO`), trennt mit UVR die Stimme vom Instrumental und legt das fertige Lied in deinen Liederordner. Der Balken zeigt Fortschritt und Restzeit.

![Lieder hinzufügen: USDB, Eingangsordner und Vorbereiten](docs/img/tutorial-en/05-adicionar-musicas.png)

**In der USDB suchen**: melde dich mit deinem Konto der Seite an (**Auf diesem PC merken** speichert das Passwort in der Windows-Anmeldeinformationsverwaltung; danach zeigt das Feld nur Punkte und das Programm wartet, bis du auf **Anmelden** klickst). Suche nach Interpret und Titel; **Mehr Suchoptionen** bietet dieselben Felder wie die Seite (Edition, Sprache, Genre, Jahr, Ersteller, Sortierung, Lieder pro Seite, nur mit goldenen Noten, nur geprüfte [SC]). Klicke ein Lied an, um es in die **Warteschlange** zu stellen: Das Programm wartet vor jedem Download den Countdown ab, den die Seite verlangt, wie im Browser (wer eigene Lieder zur USDB hochgeladen hat, wartet weniger), und die `.txt` landet von selbst im Eingangsordner. Mit **Neue Lieder automatisch vorbereiten** (Einstellungen > Lieder und Trennung, standardmäßig an) geht jedes Lied direkt in die Vorbereitung: Die YouTube-Audios laden gleichzeitig (standardmäßig bis zu 5), und die Stimme wird ein Lied nach dem anderen getrennt. Die Warteschlange läuft weiter, auch wenn du den Bildschirm verlässt oder das Programm schließt. Sie ist auf eine Zeile eingeklappt; ein Klick auf den Titel zeigt die Liste.

![In der USDB suchen: mehr Optionen und die Warteschlange mit dem Countdown der Seite](docs/usdb/3-buscar-en.png)

> **USDB auf eigene Verantwortung.** Kara-o-que? gehört nicht zur USDB und wartet noch auf die Erlaubnis des Teams der Seite. Das Programm verhält sich wie ein Mensch, der die Seite benutzt: Es sucht und lädt nur, was du verlangst, eine Anfrage nach der anderen mit mindestens 1 Sekunde Abstand, hält die Wartezeit jedes Downloads ein und hört auf, wenn die Seite ablehnt oder sich ändert. Um alles abzuschalten, trage `"usdb": {"enabled": false}` in die `config.json` im Datenordner ein.

Beim ersten Mal fragt es, ob es **yt-dlp** und **Deno** (68 MB, um YouTube zu lesen) und das Trennungsmodell (913 MB) herunterladen darf, immer von den offiziellen Seiten und mit Prüfung jeder Datei. Lade nur Lieder, die du nutzen darfst; das Audio bleibt auf deinem Computer.

**Video mit Altersbeschränkung?** Wähle unter **Einstellungen > Lieder und Trennung > YouTube-Konto** den Browser, in dem du bei YouTube angemeldet bist (**Firefox** ist am zuverlässigsten; unter Windows blockieren Chrome und Edge das Lesen meist) oder eine von einer Erweiterung exportierte `cookies.txt`. Die Anmeldung wird nur beim Herunterladen benutzt; das Programm speichert und sendet nichts.

Unter **Einstellungen > Lieder und Trennung > Trennungsmodell** kannst du das UVR-Modell wechseln. Standard ist MB-Roformer-Kim; andere Modelle installierst du über UVR selbst. Mit einer NVIDIA-Grafikkarte braucht ein 4-Minuten-Lied etwa anderthalb Minuten; nur mit dem Prozessor viel länger.

![Einstellungen > Lieder und Trennung: Ordner, UVR und YouTube-Konto](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Neu erstellen**: Klicke auf **Ein Lied erstellen** und fülle aus:

1. Füge den **YouTube-Link** ein und klicke auf **Video lesen**: Das Programm trägt Titel und Künstler ein und sucht den Text gleich in der freien Datenbank [LRCLIB](https://lrclib.net/). Ist er nicht dort, füge ihn ein, eine Zeile pro Phrase. Eine Audiodatei von deinem Computer geht auch.
2. Klicke auf **Erstellen**. Das Programm trennt die Stimme mit UVR, hört, was gesungen wird, und zeigt den vollständigen Text mit den wiederholten Refrains. Prüfe ihn und klicke auf **Noten machen**.
3. Das fertige Lied erscheint unter **Singen**. Klicke in seiner Zeile auf **Noten bearbeiten**, um es zu korrigieren: Ziehe eine Note, um Tonhöhe oder Platz zu ändern, ziehe ihre Enden, um die Länge zu ändern, und lösche sie mit einem Rechtsklick. Jede Korrektur wird sofort gespeichert, und **Zurück zu den Noten des Programms** macht alle rückgängig. Denselben Knopf gibt es bei Songs aus der USDB und bei selbst mitgebrachten: Die Originaldatei bleibt unverändert, und deine Korrekturen werden zu einer Version „bearbeitet“ mit eigener Bestenliste.

Beim ersten Mal lädt das Programm die Analysemodelle von [Hugging Face](https://huggingface.co/) herunter: 1,62 GB, um den Text zu hören, und 1,26 GB für jede Sprache. Sie bleiben auf deinem Computer, und die ganze Analyse läuft dort. Mit einer Grafikkarte dauert es ein paar Minuten pro Lied. Die Noten werden gut, aber nicht perfekt: Hör sie dir an und korrigiere sie. **Kriterien der Analyse** ist für alle, die die Zahlen hinter der Analyse ändern wollen.

![Ein Lied erstellen: Link, Text und Sprache](docs/img/tutorial-en/14-criar-musica.png)

![Noteneditor: die Kästen, die Stimmkurve und der Text](docs/img/tutorial-en/15-editor-de-notas.png)

**Übungstonleitern**: Klicke unter **Singen** auf **Tonleiter erstellen** und wähle die Tonleiter (Dur, natürliches, harmonisches oder melodisches Moll, Dur- oder Moll-Pentatonik, chromatisch oder die Modi Dorisch, Phrygisch, Lydisch, Mixolydisch und Lokrisch), den Grundton, die Oktave, den Umfang (1 oder 2 Oktaven), die Richtung (auf, ab oder auf und ab), die Dauer jedes Tons, den Abstand zwischen den Tönen, die Wiederholungen, die **Atempause** dazwischen (0,5 bis 5 Sekunden) und den Klang: **Klavier** (das [Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) von Alexander Holm, CC-BY 3.0, vom Programm gleichstufig gestimmt) oder **Synthetisch**. Der Bildschirm zeigt die Töne und die Gesamtdauer. **Erstellen und öffnen** erledigt den Rest: Das Programm schreibt die UltraStar-`.txt` und das Audio nach `Übungstonleitern` in deinem Liederordner und öffnet die Tonleiter zum Singen. Eine Tonleiter mit denselben Tönen und Zeiten wird nicht noch einmal erstellt: Die vorhandene öffnet sich. Tonleitern, die sich nur in der Pause unterscheiden, teilen sich dieselbe Rangliste. Punkte auf Tonleitern zählen in der lokalen Rangliste und können wie bei jedem Lied in die Weltrangliste.

### 11. Die Einstellungen im Einzelnen

| Kategorie | Was sie enthält |
| --- | --- |
| **Audio** | Mikrofon, Audioausgabe, Audio kalibrieren, gleiche Lautstärke für alle Lieder. |
| **Mikrofon und Erkennung** | Empfindlichkeit, jede Oktave akzeptieren. |
| **Stimme und Effekte** | Mithören der Stimme im Lautsprecher und seine Lautstärke; Hall (kleiner Raum, Bühne oder Kirche), Equalizer (Bässe, Mitten, Höhen), Kompression, tiefes Brummen abschneiden und Lautstärke der aufgenommenen Stimme. Gilt fürs Live-Mithören und fürs Anhören und Exportieren von Aufnahmen. |
| **Start-Lautstärken** | Lautstärken von Musik, Originalstimme und deiner Stimme beim Singen und beim Anhören; Originalkurve zeigen; Anzeigen für Schwung und Abdeckung, mit Schwierigkeit und Größe; Trefferfarben; kurze Lücken der Kurve überbrücken. |
| **Aufnahmen** | Mit eingeschalteter Aufnahme beginnen, maximaler Platz, Aufnahme- und Exportordner. |
| **Lieder und Trennung** | Liederordner, UVR und Trennungsmodell, YouTube-Konto. |
| **Aussehen und Sprache** | Sprache (10 zur Wahl oder die von Windows), Vollbild, Version. |
| **Weltrangliste** | Alle Punkte automatisch senden, ein Schalter für alle Konten (standardmäßig aus), und die Warteschlange. |
| **Benutzer** | Die Liste der Benutzer, um nicht mehr genutzte zu entfernen. |

### 12. Wo deine Daten liegen

- Punkte, Benutzer und Einstellungen: `%APPDATA%\Kara-o-que`. Deinstallieren löscht sie nicht.
- Aufnahmen und Exporte: in den Ordnern aus **Einstellungen > Aufnahmen**.
- Anmeldung zur Weltrangliste: in der **Windows-Anmeldeinformationsverwaltung**, ein Eintrag pro Konto. Das Passwort wird nie gespeichert, nur das Token, das die Anmeldung erneuert. **Abmelden** löscht den Eintrag.
- Die Weltrangliste erhält nur den Benutzernamen, das Land (wenn du eines wählst), das Lied (Interpret, Titel, die Noten, die Punkte geben, und die USDB-Nummer, falls vorhanden), die Zusammenfassung der Punkte und deine Stimme mit der Kurve deines Gesangs, nur mit deiner Erlaubnis. Der Ton wird nie gesendet. Der Text nur, wenn du die Noten eines Liedes teilst, das du im Programm erstellt hast. Details unter [Datenschutz](PRIVACY.md#english).

### 13. Wenn etwas nicht klappt

- **Die Kurve erscheint nicht oder bricht oft ab**: prüfe das Mikrofon unter **Einstellungen > Audio** (es gibt eine Pegelanzeige) und senke die **Mikrofonempfindlichkeit**. Beim Singen wird der Punkt neben deinem Namen grün, wenn das Programm deine Stimme hört.
- **Die Kurve ist den Noten voraus oder hinterher**: **Audio kalibrieren** wiederholen.
- **Die Kurve springt eine Oktave**: **Jede Oktave akzeptieren** eingeschaltet lassen.
- **Das Lied ändert die Tonart nicht, trennt die Stimme nicht oder exportiert kein Video**: UVR fehlt. Klicke auf **UVR installieren** in der Meldung selbst oder unter **Einstellungen > Lieder und Trennung**: Das Programm wählt die richtige Version für deine Grafikkarte, lädt sie herunter und öffnet den Installer. Du bekommst UVR auch auf der [UVR-Seite](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **Mikrofon oder Kopfhörer wurden abgezogen**: das Programm pausiert und meldet es. Wieder anschließen und oben links auf den Knopf zum Fortsetzen klicken: das Lied geht am Anfang der Zeile weiter.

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
| `crates/koq-core` | UltraStar, Tonhöhenerkennung (SwiftF0), Bewertung, Stimmeffekte. Keine Ein-/Ausgabe. |
| `crates/koq-audio` | Audio-Engine (WASAPI), Aufnahme, Live-Monitoring, Latenz. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Dekodierung und Lautheit, SQLite-Datenbank und Aufnahmen, neue Songs. |
| `crates/koq-studio`, `koq-hear`, `koq-create` | Lieder erstellen: die Analyse, die die Noten macht, die Netze, die die Stimme hören, und die Warteschlange. |
| `crates/koq-api` | Der einzige Teil, den Flutter sieht ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | Die Flutter-Oberfläche. |
| `supabase/` | Die Weltrangliste: Datenbank, Zugriffsregeln und die Funktion, die jedes Ergebnis prüft. |

Kara-o-que? ist die neue Version des [Karaoke in Python](https://github.com/ContinenteCNC/Kara-oque).

## Unterstützen

Kara-o-que? ist kostenlos und Open Source und bleibt es auch. Wenn es dir geholfen hat und du die Entwicklung unterstützen möchtest, geht das über [Ko-fi](https://ko-fi.com/continentecnc). Das ist freiwillig: Nichts im Programm hängt davon ab.

## Lizenz

[MIT](LICENSE). Dem Projekt liegen keine Songs bei. Fremde Komponenten in [THIRD_PARTY.md](THIRD_PARTY.md).
