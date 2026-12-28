// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class TextsDe extends Texts {
  TextsDe([String locale = 'de']) : super(locale);

  @override
  String get sectionLibrary => 'Lieder';

  @override
  String get sectionRecordings => 'Aufnahmen';

  @override
  String get sectionScores => 'Punkte';

  @override
  String get sectionSettings => 'Einstellungen';

  @override
  String get currentSinger => 'Aktueller Benutzer';

  @override
  String removedOld(String count) {
    return 'Um im Limit zu bleiben, habe ich die ältesten Aufnahmen gelöscht: $count.';
  }

  @override
  String get sessionSaved => 'Sitzung gespeichert.';

  @override
  String get space => 'Leertaste';

  @override
  String get keyChoose => 'wählen';

  @override
  String get keySinger => 'Benutzer';

  @override
  String get keyListen => 'anhören';

  @override
  String get keyListenRecording => 'Aufnahme anhören';

  @override
  String get keyDelete => 'löschen';

  @override
  String get keyRemove => 'entfernen';

  @override
  String get keyBack => 'zurück';

  @override
  String get keyRecords => 'Rekorde';

  @override
  String get keyHistory => 'Verlauf';

  @override
  String get keyPause => 'Pause';

  @override
  String get keyLine => 'Zeile';

  @override
  String get keyYourVoice => 'deine Stimme';

  @override
  String get keyMusic => 'Musik';

  @override
  String get keyOriginal => 'Originalstimme';

  @override
  String get keyEffects => 'Effekte';

  @override
  String get keyAdjust => 'einstellen';

  @override
  String get keyExport => 'exportieren';

  @override
  String get keyCategory => 'Kategorie';

  @override
  String get keyCategories => 'Kategorien';

  @override
  String get keySetting => 'Einstellung';

  @override
  String get keySettings => 'Einstellungen';

  @override
  String get keyCalibrate => 'kalibrieren';

  @override
  String get keyNextField => 'nächstes Feld';

  @override
  String get keyRecord => 'aufnehmen';

  @override
  String get keyContinue => 'weiter';

  @override
  String get keySing => 'singen';

  @override
  String get keyTone => 'Tonart';

  @override
  String get keySpeed => 'Tempo';

  @override
  String get keyChangeSong => 'Lied wechseln';

  @override
  String get keyOpen => 'öffnen';

  @override
  String get keySearch => 'suchen';

  @override
  String get keySave => 'speichern';

  @override
  String get keySaveOff => 'außerhalb der Wertung speichern';

  @override
  String get keyDiscard => 'verwerfen';

  @override
  String get keySingAgain => 'nochmal singen';

  @override
  String get keyToLibrary => 'zurück zu den Liedern';

  @override
  String get keySaveAndBack => 'speichern und zurück';

  @override
  String get keyLouder => 'lauter';

  @override
  String get keyStop => 'stoppen';

  @override
  String get keyChooseSinger => 'Benutzer wählen';

  @override
  String get keyNewSinger => 'neuer Benutzer';

  @override
  String get music => 'Musik';

  @override
  String get originalVoice => 'Originalstimme';

  @override
  String get yourVoice => 'Deine Stimme';

  @override
  String get muted => 'stumm';

  @override
  String get pause => 'Pause';

  @override
  String get goOn => 'Weiter';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get back => 'Zurück';

  @override
  String get close => 'Schließen';

  @override
  String get tryAgain => 'Nochmal versuchen';

  @override
  String get delete => 'Löschen';

  @override
  String get remove => 'Entfernen';

  @override
  String get change => 'Ändern';

  @override
  String get choose => 'Wählen';

  @override
  String get start => 'Starten';

  @override
  String get repeat => 'Wiederholen';

  @override
  String get everyone => 'Alle';

  @override
  String singerPicked(String name, String count) {
    return 'Benutzer: $name ($count)';
  }

  @override
  String get singerSearch => 'Benutzer suchen';

  @override
  String get singerNotFound => 'Kein Benutzer mit diesem Namen';

  @override
  String get singersAway => 'Nicht mehr unter Benutzer';

  @override
  String get keySingerList => 'Benutzerliste';

  @override
  String get noSinger => 'Ohne Benutzer';

  @override
  String toneShort(String tone) {
    return 'Tonart $tone';
  }

  @override
  String get audioIsBack =>
      'Der Ton ist zurück. Drücke die Leertaste, um weiterzumachen.';

  @override
  String get micLevel => 'Mikrofonpegel';

  @override
  String get step1 => 'Wer singt';

  @override
  String get step2 => 'Lied';

  @override
  String get step3 => 'Vor dem Singen';

  @override
  String get errUnknown => 'Etwas ist schiefgelaufen';

  @override
  String get errNoMic => 'Kein Mikrofon gefunden';

  @override
  String get errNoMicDo => 'Schließe ein Mikrofon an und versuche es erneut.';

  @override
  String get errNoOutput => 'Keine Audioausgabe gefunden';

  @override
  String get errNoOutputDo =>
      'Schließe Kopfhörer oder Lautsprecher an und versuche es erneut.';

  @override
  String get errAudio => 'Mikrofon oder Audioausgabe ließ sich nicht öffnen';

  @override
  String errAudioDo(String detail) {
    return 'Schließe andere Programme, die den Ton benutzen könnten, und versuche es erneut. ($detail)';
  }

  @override
  String get errSong => 'Die Datei dieses Lieds ließ sich nicht lesen';

  @override
  String get errSongDo =>
      'Seine .txt öffnet sich nicht oder ist nicht im UltraStar-Format.';

  @override
  String errSongLine(String line) {
    return 'In Zeile $line seiner .txt ist ein Fehler.';
  }

  @override
  String get errMusicMissing => 'Der Ton dieses Lieds ist nicht im Ordner';

  @override
  String get errMusicMissingDo =>
      'Die .txt nennt eine Datei, die nicht daneben liegt.';

  @override
  String get errMusic => 'Der Ton dieses Lieds ließ sich nicht öffnen';

  @override
  String errMusicDo(String detail) {
    return 'Die Datei ist vielleicht beschädigt oder in einem unbekannten Format. ($detail)';
  }

  @override
  String get errName => 'Der Name fehlt';

  @override
  String get errNameDo => 'Gib einen Namen für den Benutzer ein.';

  @override
  String get errNewer => 'Deine Daten stammen aus einer neueren Version';

  @override
  String get errNewerDo => 'Aktualisiere Kara-o-que?, um sie zu öffnen.';

  @override
  String get errStorage => 'Die Daten ließen sich nicht speichern oder lesen';

  @override
  String errStorageDo(String detail) {
    return 'Prüfe den freien Speicherplatz. ($detail)';
  }

  @override
  String get errTool => 'Zum Ändern der Tonart wird UVR gebraucht';

  @override
  String get errToolDo =>
      'Installiere Ultimate Vocal Remover auf diesem Computer oder singe in der Originaltonart.';

  @override
  String get errTone => 'Die Tonart ließ sich nicht ändern';

  @override
  String errToneDo(String detail) {
    return 'Singe in der Originaltonart oder versuche es erneut. ($detail)';
  }

  @override
  String get errCancelled => 'Abgebrochen';

  @override
  String get errCancelledDo => 'Nichts wurde geändert.';

  @override
  String get errVoice => 'Die Datei der Aufnahme fehlt';

  @override
  String get errVoiceDo =>
      'Die aufgenommene Stimme ist nicht mehr im Ordner. Die Punkte bleiben im Verlauf.';

  @override
  String get errExport => 'Export fehlgeschlagen';

  @override
  String errExportDo(String detail) {
    return 'Prüfe den freien Speicherplatz und den Exportordner. ($detail)';
  }

  @override
  String get errNotHeard => 'Das Mikrofon hat die Töne nicht gehört';

  @override
  String get errNotHeardDo =>
      'Halte den Kopfhörer ans Mikrofon, dreh lauter und versuche es erneut.';

  @override
  String get songRecord => 'Liedrekord';

  @override
  String get goldenNotes => 'Goldene Noten';

  @override
  String get openingSong => 'Lied wird geöffnet…';

  @override
  String get recordMyVoice => 'Meine Stimme aufnehmen';

  @override
  String recordLimit(String mb, String count) {
    return 'Das Limit ist $mb MB: beim Speichern lösche ich die ältesten Aufnahmen ($count).';
  }

  @override
  String get recordHint =>
      'Speichert deine Stimme ohne die Musik, um sie später anzuhören.';

  @override
  String get volumes => 'LAUTSTÄRKEN';

  @override
  String get guideHint => 'Eine leise Orientierung im Hintergrund';

  @override
  String get noVocal => 'Dieses Lied hat keine getrennte Stimme';

  @override
  String get deviceFallback =>
      'Das in den Einstellungen gewählte Gerät ist nicht angeschlossen; ich benutze den Windows-Standard.';

  @override
  String get changeSong => 'Lied wechseln';

  @override
  String get sing => 'Singen';

  @override
  String get tone => 'Tonart';

  @override
  String get toneOriginal => 'Original';

  @override
  String toneValue(String tone) {
    return '$tone Halbtöne';
  }

  @override
  String toneValueOne(String tone) {
    return '$tone Halbton';
  }

  @override
  String get toneHint =>
      'Tiefer oder höher; abweichend vom Original nur im Verlauf';

  @override
  String get toneSlow =>
      'Beim ersten Mal in dieser Tonart dauert die Vorbereitung etwa eine Minute';

  @override
  String get toneNoTool => 'Braucht installierten Ultimate Vocal Remover';

  @override
  String preparingTone(String tone) {
    return 'Lied wird in Tonart $tone vorbereitet…';
  }

  @override
  String get speed => 'Tempo';

  @override
  String get speedOriginal => 'Original';

  @override
  String speedValue(String percent) {
    return '$percent %';
  }

  @override
  String get speedHint =>
      'Langsamer oder schneller; abweichend vom Original nur im Verlauf';

  @override
  String get speedSlow =>
      'Beim ersten Mal in diesem Tempo dauert die Vorbereitung etwa eine Minute';

  @override
  String speedShort(String percent) {
    return 'Tempo $percent %';
  }

  @override
  String preparingSpeed(String percent) {
    return 'Lied wird mit $percent % Tempo vorbereitet…';
  }

  @override
  String preparingBoth(String tone, String percent) {
    return 'Lied wird in Tonart $tone mit $percent % Tempo vorbereitet…';
  }

  @override
  String get changedOffBoard =>
      'Tonart oder Tempo geändert: nur im Verlauf, außerhalb der Wertung';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterReady => 'Bereit';

  @override
  String get filterDuets => 'Duette';

  @override
  String get filterNever => 'Nie gesungen';

  @override
  String get filterRecord => 'Mit Rekord';

  @override
  String get songBroken =>
      'Die .txt dieses Lieds hat einen Fehler und öffnet sich nicht.';

  @override
  String get songNoAudio => 'Der Ton dieses Lieds ist nicht in seinem Ordner.';

  @override
  String get searchingSongs => 'Lieder werden gesucht…';

  @override
  String get searchHint => 'Nach Titel, Künstler oder Text suchen (Strg+F)';

  @override
  String get noSongs => 'Noch keine Lieder';

  @override
  String noSongsDetail(String folders) {
    return 'Lege UltraStar-Lieder (.txt und Ton) in:\n$folders';
  }

  @override
  String get searchAgain => 'Nochmal suchen';

  @override
  String get nothingFound => 'Keine Lieder gefunden';

  @override
  String get colSong => 'LIED';

  @override
  String get colLength => 'DAUER';

  @override
  String get colRecord => 'REKORD';

  @override
  String get colState => 'STATUS';

  @override
  String get stateReady => 'Bereit';

  @override
  String get stateNoSplit => 'Ohne getrennte Stimme';

  @override
  String get stateNoAudio => 'Ohne Ton';

  @override
  String get stateBroken => 'Fehler in der .txt';

  @override
  String duetBy(String artist) {
    return '$artist · Duett';
  }

  @override
  String get incompleteSong => 'Lied unvollständig';

  @override
  String jumped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Du hast $n-mal übersprungen',
      one: 'Du hast eine Stelle übersprungen',
    );
    return '$_temp0';
  }

  @override
  String get practice => 'Übung';

  @override
  String newRecord(String name) {
    return 'Neuer Rekord: $name';
  }

  @override
  String get completeSong => 'Ganzes Lied';

  @override
  String aboveRecord(String difference, String best) {
    return '+$difference über dem bisherigen Rekord ($best)';
  }

  @override
  String belowRecord(String difference, String best) {
    return '$difference unter deinem Rekord ($best)';
  }

  @override
  String get notesInTune => 'Getroffene Noten';

  @override
  String get golden => 'Goldene';

  @override
  String get partSung => 'Gesungener Teil';

  @override
  String get toLibrary => 'Zurück zu den Liedern';

  @override
  String get saveOn => 'In der Wertung speichern';

  @override
  String get save => 'Speichern';

  @override
  String get saveOff => 'Außerhalb der Wertung speichern';

  @override
  String get discard => 'Verwerfen';

  @override
  String get singAgain => 'Nochmal singen';

  @override
  String get saving => 'Wird gespeichert…';

  @override
  String get savedBoth => 'Punkte und Aufnahme gespeichert.';

  @override
  String get savedScore => 'Punkte gespeichert.';

  @override
  String get saveBothHint =>
      'Speichern behält die Punkte und die Aufnahme deiner Stimme.';

  @override
  String get saveScoreHint =>
      'Diesmal wurde nicht aufgenommen; Speichern behält die Punkte.';

  @override
  String get none => 'Keine';

  @override
  String ofTotal(String part, String total) {
    return '$part von $total';
  }

  @override
  String get noGolden => 'Dieses Lied hat keine';

  @override
  String ofYourPoints(String points) {
    return '$points deiner Punkte';
  }

  @override
  String get averageTuning => 'Durchschnittliche Intonation';

  @override
  String get noNoteInTune => 'Keine Note getroffen';

  @override
  String get wellCentered => 'Gut in der Mitte';

  @override
  String get nearCenter => 'Nahe der Mitte';

  @override
  String get onTheEdge => 'Am Rand der Noten';

  @override
  String get bestLine => 'Beste Zeile';

  @override
  String get noneYet => 'Noch keine';

  @override
  String get length => 'Dauer';

  @override
  String get wholeSong => 'Ganzes Lied';

  @override
  String get stoppedEarly => 'Vor dem Ende gestoppt';

  @override
  String get songScores => 'PUNKTE FÜR DIESES LIED';

  @override
  String get nobodyYet => 'Noch niemand hat dieses Lied ganz gesungen.';

  @override
  String get pointsCaps => 'PUNKTE';

  @override
  String get recordingNow => 'Aufnahme läuft';

  @override
  String get recordingFailed => 'Aufnahme fehlgeschlagen';

  @override
  String goldenCount(String hit, String total) {
    return 'Goldene $hit / $total';
  }

  @override
  String get perfect => 'Perfekt!';

  @override
  String get great => 'Sehr gut!';

  @override
  String get good => 'Gut!';

  @override
  String get almost => 'Fast!';

  @override
  String get enterShowsResult => 'Enter zeigt das Ergebnis';

  @override
  String get audioOff => 'Der Ton wurde getrennt';

  @override
  String get paused => 'Pausiert';

  @override
  String get audioOffDetail =>
      'Mikrofon oder Audioausgabe wurde getrennt. Schließe es wieder an: das Lied geht am Anfang der Zeile weiter.';

  @override
  String get stopDetail =>
      'Ein mittendrin gestopptes Lied bleibt im Verlauf, zählt aber nicht als Rekord.';

  @override
  String get nothingSung => 'Du hast noch nichts gesungen.';

  @override
  String get discardAndLeave => 'Verwerfen und verlassen';

  @override
  String get leave => 'Verlassen';

  @override
  String get saveAndLeave => 'Speichern und verlassen';

  @override
  String get restart => 'Neu anfangen';

  @override
  String get whoSings => 'Wer singt?';

  @override
  String toSing(String title, String artist) {
    return 'Um $title von $artist zu singen.';
  }

  @override
  String sessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Sitzungen',
      one: '1 Sitzung',
      zero: 'Noch nie gesungen',
    );
    return '$_temp0';
  }

  @override
  String sessionsAndRecord(String sessions, String record) {
    return '$sessions · Rekord $record';
  }

  @override
  String get newSinger => 'Neuer Benutzer';

  @override
  String get newUserAccount =>
      'Jede Person singt mit ihrem eigenen Konto: Die Punkte werden dort gespeichert und können in die Weltrangliste gehen. Dort erscheint nur der Benutzername, nie die E-Mail.';

  @override
  String get newUserMany =>
      'Anders als in den meisten Programmen können hier mehrere Personen gleichzeitig angemeldet bleiben, jede in ihrem eigenen Konto. Jede meldet sich einmal an; danach wählst du vor dem Singen einfach deine Karte, ohne jemanden abzumelden.';

  @override
  String get guest => 'Gast';

  @override
  String get guestHint => 'Ohne Konto · nur im Verlauf';

  @override
  String get guestOffBoard =>
      'Gast: Die Punkte bleiben nur im Verlauf, außerhalb jeder Rangliste';

  @override
  String get country => 'Land';

  @override
  String get countryHint =>
      'Die Flagge erscheint neben deinem Namen in der Weltrangliste';

  @override
  String get countrySearch => 'Land suchen';

  @override
  String get countryNone => 'Kein Land';

  @override
  String accountTitle(String name) {
    return 'Konto $name';
  }

  @override
  String get accountHint =>
      'Benutzername, E-Mail, Passwort, Land oder Konto löschen';

  @override
  String get accountEdit => 'Konto bearbeiten';

  @override
  String get accountUsername => 'Benutzernamen ändern';

  @override
  String accountUsernameDone(String name) {
    return 'Du bist jetzt $name in der Weltrangliste, auch bei alten Punkten.';
  }

  @override
  String get accountEmail => 'E-Mail ändern';

  @override
  String accountEmailIntro(String email) {
    return 'Jetzt: $email. Wir schicken einen Link an die neue E-Mail (und einen an die aktuelle); die Änderung gilt erst nach der Bestätigung.';
  }

  @override
  String get accountNewEmail => 'Neue E-Mail';

  @override
  String get accountEmailSend => 'Link senden';

  @override
  String accountEmailSent(String email) {
    return 'Link an $email gesendet. Bis zur Bestätigung bleibt das Konto bei der aktuellen E-Mail.';
  }

  @override
  String get accountPassword => 'Passwort ändern';

  @override
  String get accountCurrentPassword => 'Aktuelles Passwort';

  @override
  String get accountNewPassword => 'Neues Passwort';

  @override
  String get accountPasswordDone => 'Passwort geändert.';

  @override
  String get accountSamePassword =>
      'Das neue Passwort ist gleich dem aktuellen.';

  @override
  String get accountDelete => 'Konto löschen';

  @override
  String get accountDeleteHint =>
      'Löscht das Konto und alle deine Punkte in der Weltrangliste. Nicht rückgängig zu machen';

  @override
  String get accountDeleteGo => 'Löschen';

  @override
  String accountDeleteAsk(String name) {
    return 'Konto $name löschen?';
  }

  @override
  String get accountDeleteDetail =>
      'Das Konto, der Benutzername und alle an die Weltrangliste gesendeten Punkte und Stimmen werden für immer gelöscht. Auf diesem Computer bleibt der Benutzer mit Verlauf und Aufnahmen, aber ohne Konto.';

  @override
  String get accountDeletePassword => 'Gib zur Bestätigung das Passwort ein.';

  @override
  String get accountDeleted =>
      'Konto gelöscht. Der Benutzer bleibt auf diesem Computer, ohne Konto.';

  @override
  String get forgotPassword => 'Passwort vergessen';

  @override
  String get forgotIntro =>
      'Gib die E-Mail des Kontos ein. Wir schicken einen Code, damit du hier direkt ein neues Passwort festlegen kannst.';

  @override
  String get forgotSend => 'Code senden';

  @override
  String forgotSent(String email) {
    return 'Wenn $email ein Konto hat, kommt der Code gleich an (sieh auch im Spam nach). Gib den Code und das neue Passwort ein.';
  }

  @override
  String get forgotCode => 'Code aus der E-Mail';

  @override
  String get forgotResend => 'Erneut senden';

  @override
  String get forgotWrongCode =>
      'Falscher oder abgelaufener Code. Prüfe ihn oder fordere einen neuen an.';

  @override
  String get forgotDone =>
      'Passwort geändert. Melde dich mit dem neuen Passwort an.';

  @override
  String get support => 'Das Projekt unterstützen';

  @override
  String get supportHint =>
      'Kara-o-que? ist kostenlos. Wenn du helfen möchtest, öffnet das die Ko-fi-Seite im Browser';

  @override
  String get name => 'Name';

  @override
  String get register => 'Hinzufügen';

  @override
  String get noRecordings => 'Noch keine Aufnahmen';

  @override
  String get noRecordingsDetail =>
      'Schalte „Meine Stimme aufnehmen“ vor dem Singen ein.';

  @override
  String get deleteRecording => 'Aufnahme löschen?';

  @override
  String deleteRecordingDetail(String title, String when) {
    return '$title, $when. Die Datei ist endgültig weg; die Punkte bleiben im Verlauf.';
  }

  @override
  String sungFor(String time) {
    return '$time gesungen';
  }

  @override
  String get lostSong => 'Lied fehlt';

  @override
  String get lostTip =>
      'Das Lied ist nicht mehr auf diesem Computer. Öffne die Aufnahme, um es zurückzuholen oder nur die Stimme zu hören.';

  @override
  String get lostUnknown =>
      'Das Programm weiß nicht, aus welcher USDB-Version dieses Lied stammt, und kann es deshalb nicht herunterladen. Du kannst nur die Stimme hören.';

  @override
  String get cantOpen => 'Lässt sich nicht öffnen';

  @override
  String get openingRecording => 'Aufnahme wird geöffnet…';

  @override
  String get escGoesBack => 'Esc führt zurück zur Liste';

  @override
  String get effectsOn => 'Effekte an';

  @override
  String get effectsOff => 'Effekte aus';

  @override
  String gainNow(String db) {
    return 'Lautstärke der aufgenommenen Stimme: $db dB';
  }

  @override
  String songGainNow(String db) {
    return 'Nur dieses Lied: $db dB';
  }

  @override
  String get outputLost =>
      'Die Audioausgabe wurde getrennt. Schließe sie wieder an, um weiterzumachen.';

  @override
  String get musicChanged =>
      'Der Ton des Lieds hat sich nach der Aufnahme geändert: die Stimme kann verschoben sein.';

  @override
  String get voiceEffects => 'Stimmeffekte';

  @override
  String get voiceEffectsHint =>
      'Gelten beim Anhören und Exportieren. Die aufgenommene Datei ändert sich nicht.';

  @override
  String get voiceGain => 'Lautstärke der aufgenommenen Stimme';

  @override
  String get voiceGainHint => 'Für alle Aufnahmen';

  @override
  String get songGain => 'Lautstärke nur für dieses Lied';

  @override
  String get songGainHint =>
      'Kommt zur allgemeinen Lautstärke hinzu, für diesen Benutzer';

  @override
  String get reverb => 'Hall';

  @override
  String get reverbHint => 'Das Echo eines Raums';

  @override
  String get room => 'Raum';

  @override
  String get roomSmall => 'Kleiner Raum';

  @override
  String get roomStage => 'Bühne';

  @override
  String get roomChurch => 'Kirche';

  @override
  String get compression => 'Kompression';

  @override
  String get compressionHint => 'Bringt leise und laute Stellen näher zusammen';

  @override
  String get low => 'Bässe';

  @override
  String get mid => 'Mitten';

  @override
  String get high => 'Höhen';

  @override
  String get lowCut => 'Tiefes Brummen abschneiden';

  @override
  String get lowCutHint => 'Entfernt Stöße und Vibrationen am Mikrofon';

  @override
  String get export => 'Exportieren';

  @override
  String get exported => 'Exportiert';

  @override
  String get exportWhat => 'Was exportieren';

  @override
  String get exportFormat => 'Format';

  @override
  String get voiceAndMusic => 'Stimme und Musik';

  @override
  String get voiceOnly => 'Nur Stimme';

  @override
  String get fileVoiceAndMusic => 'Stimme und Musik';

  @override
  String get fileVoiceOnly => 'nur Stimme';

  @override
  String get exportHint =>
      'Kommt heraus, wie es gerade klingt, mit den aktuellen Lautstärken und Effekten.';

  @override
  String get video => 'Video';

  @override
  String get fileVideo => 'Video';

  @override
  String get videoFps => 'Bilder pro Sekunde';

  @override
  String get videoFpsHint =>
      '30: kleinere Datei, schneller fertig; 60: flüssigere Bewegung';

  @override
  String get videoHint =>
      'Die Kurve, der Text und die Punkte, mit den aktuellen Lautstärken und Effekten. Dauert ein paar Minuten.';

  @override
  String get errVideoTool => 'Für den Videoexport wird UVR gebraucht';

  @override
  String get errVideoToolDo =>
      'Das Programm, das die MP4 erstellt, kommt mit Ultimate Vocal Remover. Installiere UVR 6 auf diesem Computer.';

  @override
  String timeLeft(String time) {
    return 'noch $time';
  }

  @override
  String get showInFolder => 'Im Ordner zeigen';

  @override
  String get records => 'Rekorde';

  @override
  String get history => 'Verlauf';

  @override
  String get noRecords => 'Noch keine Rekorde';

  @override
  String get noRecordsDetail =>
      'Singe ein ganzes Lied, um in die Wertung zu kommen.';

  @override
  String get noSessions => 'Noch keine Sitzungen';

  @override
  String get noSessionsDetail =>
      'Jedes Mal, wenn du singst und speicherst, erscheint es hier.';

  @override
  String get recordingWasDeleted =>
      'Die Aufnahme dieser Sitzung wurde gelöscht.';

  @override
  String get sessionNotRecorded => 'Diese Sitzung wurde nicht aufgenommen.';

  @override
  String get incomplete => 'Unvollständig';

  @override
  String get offScores => 'Außerhalb der Wertung';

  @override
  String get oldCount => 'Alte Berechnung';

  @override
  String get hasRecording => 'Mit Aufnahme';

  @override
  String get catAudio => 'Audio';

  @override
  String get catMicrophone => 'Mikrofon und Erkennung';

  @override
  String get catVoice => 'Stimme und Effekte';

  @override
  String get catVolumes => 'Start-Lautstärken';

  @override
  String get catRecordings => 'Aufnahmen';

  @override
  String get catSongs => 'Lieder und Trennung';

  @override
  String get catLook => 'Aussehen und Sprache';

  @override
  String get catSingers => 'Benutzer';

  @override
  String get noSingers => 'Noch keine Benutzer';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get output => 'Audioausgabe';

  @override
  String get systemDefault => 'Windows-Standard';

  @override
  String get deviceOff =>
      'Gerade nicht angeschlossen; ich benutze den Windows-Standard';

  @override
  String get delay => 'Verzögerungsausgleich';

  @override
  String get delayHint =>
      'Zeit vom Ausgang des Tons bis zur Rückkehr deiner Stimme. Miss sie mit „Audio kalibrieren“.';

  @override
  String delayMeasured(String when) {
    return 'Gemessen am $when';
  }

  @override
  String get calibrate => 'Audio kalibrieren';

  @override
  String get calibrateHint =>
      'Misst die Verzögerung mit dem Kopfhörer am Mikrofon';

  @override
  String get calibrateSteps =>
      'Halte eine Seite des Kopfhörers ans Mikrofon und lass die Windows-Lautstärke auf normalem Niveau. Ich spiele 14 Sekunden lang kurze Töne. Bleib still.';

  @override
  String get calibrating =>
      'Messung läuft. Bleib still und bewege den Kopfhörer nicht.';

  @override
  String calibrated(String heard, String played) {
    return 'Das Mikrofon hat $heard von $played Tönen gehört, und die Verzögerung war stabil.';
  }

  @override
  String calibrationShaky(String heard, String played) {
    return 'Das Mikrofon hat $heard von $played Tönen gehört, aber die Verzögerung schwankte. Halte den Kopfhörer näher und wiederhole.';
  }

  @override
  String get useThis => 'Diesen Wert nehmen';

  @override
  String get sameVolume => 'Gleiche Lautstärke für alle Lieder';

  @override
  String get sameVolumeHint =>
      'Gleicht lauter oder leiser aufgenommene Lieder an';

  @override
  String get micHeard => 'Ich höre deine Stimme';

  @override
  String get micQuiet => 'Unter der Mindestlautstärke: zählt als Stille';

  @override
  String get sensitivity => 'Mikrofonempfindlichkeit';

  @override
  String get sensitivityHint =>
      'Mindestlautstärke, um als Stimme zu zählen. Niedriger hört leisere Töne.';

  @override
  String get anyOctave => 'Jede Oktave akzeptieren';

  @override
  String get anyOctaveHint =>
      'Dieselbe Note tiefer oder höher zu singen zählt auch';

  @override
  String get whenSinging => 'BEIM SINGEN';

  @override
  String get whenListening => 'BEIM ANHÖREN VON AUFNAHMEN';

  @override
  String get recordByDefault => 'Mit eingeschalteter Aufnahme beginnen';

  @override
  String get recordByDefaultHint => 'Du kannst es vor jedem Lied ändern';

  @override
  String get spaceLimit => 'Platz für Aufnahmen';

  @override
  String spaceLimitHint(String mb) {
    return '$mb MB belegt. Über dem Limit werden die ältesten gelöscht.';
  }

  @override
  String get recordingsFolder => 'Aufnahmeordner';

  @override
  String get exportFolder => 'Exportordner';

  @override
  String get songFolders => 'Liederordner';

  @override
  String get songFolder => 'Liederordner';

  @override
  String get addFolder => 'Ordner hinzufügen';

  @override
  String get addFolderHint =>
      'Ein Ordner mit UltraStar-Liedern; Unterordner zählen mit';

  @override
  String get lastFolder => 'Mindestens ein Liederordner wird gebraucht.';

  @override
  String get removeFolder => 'Diesen Ordner aus der Liste entfernen?';

  @override
  String removeFolderDetail(String path) {
    return '$path\nVon der Festplatte wird nichts gelöscht.';
  }

  @override
  String get uvrMissing =>
      'Trennt die Stimme von der Musik und ändert die Tonart';

  @override
  String get installed => 'Installiert';

  @override
  String get notInstalled => 'Nicht installiert';

  @override
  String get language => 'Sprache';

  @override
  String get systemLanguage => 'Wie Windows';

  @override
  String get fullScreen => 'Vollbild';

  @override
  String get fullScreenHint => 'F11 schaltet auf jedem Bildschirm um';

  @override
  String get version => 'Version';

  @override
  String removeSinger(String name) {
    return '$name abmelden und aus der Liste nehmen?';
  }

  @override
  String get removeSingerDetail =>
      'Punkte und Aufnahmen bleiben erhalten. Wer denselben Namen hinzufügt, holt alles zurück.';

  @override
  String get removeAccountDetail =>
      'Meldet das Konto auf diesem PC ab und nimmt den Benutzer aus der Liste. Punkte und Aufnahmen bleiben erhalten und kommen zurück, wenn du dich wieder in diesem Konto anmeldest.';

  @override
  String deviceOn(String name) {
    return 'Angeschlossen: $name';
  }

  @override
  String deviceGone(String name) {
    return 'Getrennt: $name';
  }

  @override
  String get keyOriginalCurve => 'Originalkurve';

  @override
  String get keyDiagnostics => 'Diagnose';

  @override
  String get originalShown => 'Kurve der Originalstimme sichtbar';

  @override
  String get originalHidden => 'Kurve der Originalstimme ausgeblendet';

  @override
  String get showOriginal => 'Kurve der Originalstimme zeigen';

  @override
  String get showOriginalHint =>
      'C schaltet während des Lieds um; gilt auch für Aufnahmen';

  @override
  String get cover => 'Abdeckung';

  @override
  String get showMomentum => 'Anzeigen für Schwung und Abdeckung zeigen';

  @override
  String get showMomentumHint =>
      'Schwung steigt mit jedem getroffenen Kasten und fällt mit jedem Fehler. Abdeckung zeigt, wie viel der letzten Kästen du richtig gesungen hast. Beides ändert die Punkte nicht';

  @override
  String get difficulty => 'Schwierigkeit der Anzeigen';

  @override
  String get difficultyEasy => 'Leicht';

  @override
  String get difficultyMedium => 'Mittel';

  @override
  String get difficultyHard => 'Schwer';

  @override
  String get difficultyHint =>
      'Gilt ab dem nächsten Lied und bleibt bei der Sitzung gespeichert. Je schwerer, desto genauer musst du singen und desto mehr kostet ein Fehler. Ändert die Punkte nicht';

  @override
  String get gaugeSize => 'Größe der Anzeigen';

  @override
  String get gaugeSizeHint => 'Gilt beim Singen und beim Anhören von Aufnahmen';

  @override
  String get gaugeSmall => 'Klein';

  @override
  String get gaugeMedium => 'Mittel';

  @override
  String get gaugeLarge => 'Groß';

  @override
  String get momentumCold => 'Kalt';

  @override
  String get momentumWarm => 'Wird warm';

  @override
  String get momentumHot => 'In Fahrt';

  @override
  String get momentumFire => 'Du brennst!';

  @override
  String bestMomentum(String count, String level) {
    return 'Größter Schwung: $count ($level)';
  }

  @override
  String get momentumRecord => 'Persönlicher Rekord!';

  @override
  String get perfectRun => 'Keinen Kasten verfehlt!';

  @override
  String get diagQuiet => 'Zu leise';

  @override
  String get diagNoise => 'Nicht periodisch';

  @override
  String get diagVoice => 'Hat eine Tonhöhe';

  @override
  String get diagTooShort => 'Zu kurz';

  @override
  String get diagLevel => 'Lautstärke';

  @override
  String get diagPeriod => 'Periodizität';

  @override
  String diagLimit(String value, String limit) {
    return '$value (Grenze $limit)';
  }

  @override
  String get diagAnalyzing => 'Originalstimme: wird analysiert…';

  @override
  String get diagNoOriginal =>
      'Originalstimme: dieses Lied hat keine getrennte Stimme';

  @override
  String diagCoverage(String part) {
    return '$part der Stimme hat mit diesen Grenzen eine Tonhöhe';
  }

  @override
  String diagLatency(String input, String output, String delay) {
    return 'Windows: Eingang $input ms, Ausgang $output ms · Verzögerung $delay ms';
  }

  @override
  String diagFaults(String output, String mic) {
    return 'Aussetzer: $output am Ausgang, $mic am Mikrofon';
  }

  @override
  String get diagNoFaults => 'Keine Tonaussetzer';

  @override
  String diagStalls(String count) {
    return 'Bildschirm hängt (über 0,1 s): $count';
  }

  @override
  String get diagNoStalls => 'Der Bildschirm hing nicht';

  @override
  String diagPeak(String db) {
    return 'Spitze in diesem Lied: $db dB (0 = übersteuert)';
  }

  @override
  String get diagClipped => 'Übersteuert: senke die Mikrofonverstärkung';

  @override
  String get addSongs => 'Lieder hinzufügen';

  @override
  String get keyAddSongs => 'Lieder hinzufügen';

  @override
  String get addStep1 => 'Finde das Lied auf USDB';

  @override
  String get addStep1Do =>
      'Die UltraStar-Seite hat Noten und Text. Lade die .txt herunter (ein kostenloses Konto ist nötig).';

  @override
  String get addStep2 => 'Lege die .txt in den Eingangsordner';

  @override
  String get addStep3 => 'Vorbereiten';

  @override
  String get addStep3Do =>
      'Das Programm lädt den Ton des in der .txt genannten YouTube-Videos herunter und trennt die Stimme vom Instrumental.';

  @override
  String get openUsdb => 'USDB öffnen';

  @override
  String get openInbox => 'Ordner öffnen';

  @override
  String prepareN(String count) {
    return '$count vorbereiten';
  }

  @override
  String get prepareNone => 'Nichts vorzubereiten';

  @override
  String get stopPreparing => 'Stoppen';

  @override
  String get haveFolder =>
      'Hast du schon UltraStar-Lieder auf diesem Computer?';

  @override
  String get addSongFolder => 'Ordner hinzufügen';

  @override
  String get inboxEmpty => 'Der Eingangsordner ist leer';

  @override
  String get inboxEmptyDo =>
      'Die .txt, die du dort hineinlegst, erscheinen hier.';

  @override
  String get issueNotASong => 'Kein UltraStar-Lied';

  @override
  String get issueNoVideo => 'Kein YouTube-Link im #VIDEO-Tag';

  @override
  String get issueFolderExists => 'Ein Ordner mit diesem Namen existiert schon';

  @override
  String get prepWaiting => 'In der Warteschlange';

  @override
  String get prepReady => 'Bereit zum Vorbereiten';

  @override
  String get prepDone => 'Bereit zum Singen';

  @override
  String get stepStarting => 'Startet';

  @override
  String get stepDownloader => 'yt-dlp wird heruntergeladen (24 MB)';

  @override
  String get stepJsEngine => 'Deno wird heruntergeladen (44 MB)';

  @override
  String get stepModel => 'Trennungsmodell wird heruntergeladen (913 MB)';

  @override
  String get stepDownloading => 'Download von YouTube';

  @override
  String get stepConverting => 'Ton wird umgewandelt';

  @override
  String get stepUpdating => 'yt-dlp wird aktualisiert';

  @override
  String get stepLoadingModel => 'Trennungsmodell wird geladen';

  @override
  String get stepSeparating => 'Stimme wird getrennt';

  @override
  String get stepSaving => 'Stimme und Instrumental werden gespeichert';

  @override
  String leftMinutes(String n) {
    return 'noch etwa $n Min.';
  }

  @override
  String leftSeconds(String n) {
    return 'noch etwa $n s';
  }

  @override
  String get uvrNeeded => 'Ultimate Vocal Remover fehlt';

  @override
  String get uvrNeededDo =>
      'Er trennt die Stimme von der Musik. Installiere Version 6 und komm zurück.';

  @override
  String get uvrDownload => 'UVR-Seite';

  @override
  String get searchAgainShort => 'Nochmal schauen';

  @override
  String get noticeTitle => 'Vor dem Herunterladen';

  @override
  String get noticeText =>
      'Lade nur Lieder herunter, die du benutzen darfst. Der Ton kommt von YouTube und bleibt auf diesem Computer.';

  @override
  String get firstTimeTitle => 'Beim ersten Mal';

  @override
  String firstTimeText(String list) {
    return 'Das Programm lädt von den offiziellen Seiten herunter und prüft jede Datei:\n$list';
  }

  @override
  String get firstTimeTools => '• yt-dlp und Deno, um YouTube zu lesen (68 MB)';

  @override
  String get firstTimeModel =>
      '• das Modell, das die Stimme trennt (913 MB, im UVR-Ordner gespeichert)';

  @override
  String get continueAction => 'Weiter';

  @override
  String prepFinished(String done, String failed) {
    return 'Vorbereitung fertig: $done bereit, $failed mit Problemen.';
  }

  @override
  String get prepRunningExit => 'Lieder werden vorbereitet';

  @override
  String get prepRunningExitDo =>
      'Jetzt schließen stoppt sie. Das laufende Lied kommt zurück in die Warteschlange.';

  @override
  String get closeAnyway => 'Schließen';

  @override
  String get closeProgram => 'Programm schließen';

  @override
  String get separationModel => 'Trennungsmodell';

  @override
  String get separationModelHint =>
      'Standard ist MB-Roformer-Kim. Andere Modelle werden über UVR selbst installiert.';

  @override
  String get loadingModels => 'UVR-Modelle werden gelesen…';

  @override
  String defaultModel(String name) {
    return '$name (Standard)';
  }

  @override
  String get errNoUvr => 'Ultimate Vocal Remover fehlt';

  @override
  String get errNoUvrDo =>
      'Installiere UVR 6, um die Stimme von Liedern zu trennen.';

  @override
  String get errFolderExists => 'Ein Ordner mit diesem Namen existiert schon';

  @override
  String get errFolderExistsDo =>
      'Benenne die .txt oder den vorhandenen Ordner um.';

  @override
  String get errDownload => 'Download von YouTube fehlgeschlagen';

  @override
  String errDownloadDo(String detail) {
    return 'Prüfe den Link im #VIDEO-Tag. ($detail)';
  }

  @override
  String get errSeparation => 'UVR hat die Stimme nicht getrennt';

  @override
  String errSeparationDo(String detail) {
    return 'Versuche es erneut oder wähle ein anderes Modell. ($detail)';
  }

  @override
  String get errNoStems => 'Dieses Modell trennt die Stimme nicht';

  @override
  String errNoStemsDo(String detail) {
    return 'Wähle ein anderes Modell unter Einstellungen > Lieder. ($detail)';
  }

  @override
  String get errNetwork => 'Download fehlgeschlagen';

  @override
  String errNetworkDo(String detail) {
    return 'Prüfe das Internet und versuche es erneut; was schon da ist, bleibt erhalten. ($detail)';
  }

  @override
  String get errCorrupted =>
      'Die heruntergeladene Datei stimmt nicht mit der offiziellen überein';

  @override
  String errCorruptedDo(String detail) {
    return 'Versuche es erneut. ($detail)';
  }

  @override
  String get errDiskFull => 'Nicht genug Speicherplatz';

  @override
  String errDiskFullDo(String detail) {
    return 'Mach 1,1 GB auf $detail frei.';
  }

  @override
  String get voiceHeard =>
      'Grün: der Detektor hört deine Stimme (Lautstärke und Strenge). Rot: eines von beiden hat sie blockiert.';

  @override
  String get liveMonitor => 'Meine Stimme im Lautsprecher hören';

  @override
  String get liveMonitorHint =>
      'Live-Mithören über den Ausgang des Programms, mit den Einstellungen von Stimme und Effekte. Schalte es aus, wenn dein Mikrofon schon eigenes Mithören hat';

  @override
  String get liveMonitorVolume => 'Lautstärke des Mithörens';

  @override
  String get listenMic => 'Mikrofon im Kopfhörer hören';

  @override
  String get listenMicHint =>
      'Saubere Stimme ohne Effekte, nur solange dieser Bildschirm offen ist. Nutze Kopfhörer: über Lautsprecher geht die Stimme zurück ins Mikrofon und pfeift';

  @override
  String get listenWithFx => 'Meine Stimme mit den Effekten hören';

  @override
  String get listenWithFxHint =>
      'Sing und stelle die Effekte unten ein, während du das Ergebnis hörst, nur solange dieser Bildschirm offen ist. Nutze Kopfhörer. Die Lautstärke der aufgenommenen Stimme ändert nicht, was du hier hörst';

  @override
  String get uvrReminderTitle =>
      'Ultimate Vocal Remover 6 wurde nicht installiert';

  @override
  String get dontRemind => 'Nicht mehr erinnern';

  @override
  String get keyMonitor => 'Stimme im Lautsprecher';

  @override
  String get monitorName => 'Deine Stimme im Lautsprecher';

  @override
  String get voiceFile => 'Stimme aus einer Datei statt Mikrofon (Test)';

  @override
  String get voiceFileHint =>
      'Zum Vergleichen von Versionen: Das Lied läuft und die Stimme der Datei wird gemessen, als käme sie vom Mikrofon. Nimm eine ohne Effekte exportierte Stimme, die mit dem Lied beginnt. Nichts wird aufgenommen oder gespeichert.';

  @override
  String get voiceFilePick => 'Datei wählen';

  @override
  String voiceFileBadge(String name) {
    return 'Test: Stimme aus $name (nicht gespeichert)';
  }

  @override
  String get voiceFileLoading => 'Datei wird geöffnet...';

  @override
  String get voiceFileVolume => 'Stimme aus der Datei';

  @override
  String get keyGreenHits => 'Trefferfarben';

  @override
  String get greenHitsOn => 'Trefferfarben: an';

  @override
  String get greenHitsOff => 'Trefferfarben: aus';

  @override
  String get greenHits => 'Trefferfarben';

  @override
  String get greenHitsHint =>
      'Wo du triffst, gehen Kasten und Kurve von Orange (einen Viertelton daneben) zu Grün (0,1 Halbton oder weniger). Aus: Der Kasten wird grün, die Kurve bleibt weiß. Die Punktzahl ändert sich nicht. L schaltet während des Lieds um';

  @override
  String get curveGap => 'Kurze Lücken der Kurve überbrücken';

  @override
  String get curveGapHint =>
      'Erkennungslücken bis zu dieser Länge werden überbrückt; 0 = die Kurve bricht bei jeder Lücke ab. Ändert die Punktzahl nicht';

  @override
  String detectionParams(
    String yin,
    String gate,
    String window,
    String low,
    String high,
    String rate,
    String tol,
    String delay,
    String fold,
  ) {
    return 'SwiftF0 $yin · Mindestlautstärke $gate dB · Fenster $window · $low–$high Hz · $rate/s · Treffer ±$tol · Verzögerung $delay ms · Oktave $fold';
  }

  @override
  String get foldOn => 'an';

  @override
  String get foldOff => 'aus';

  @override
  String get catOnline => 'Weltrangliste';

  @override
  String get onlineIntro =>
      'Jeder Benutzer meldet sich auf dem Bildschirm „Wer singt?“ in seinem Konto an (E meldet an, C erstellt ein Konto), und mehrere Personen können auf diesem PC jeweils in ihrem Konto sein. Gültige Punkte gehen in die Weltrangliste, immer mit der aufgenommenen Stimme, wenn du es wählst (im Ergebnis oder im Verlauf), oder alle automatisch. Dort erscheint nur der Benutzername, nie die E-Mail, und wer ein Konto hat, kann zuhören. Um ein Konto zu bearbeiten oder dich abzumelden, nutze Einstellungen > Benutzer.';

  @override
  String get onlineSignIn => 'Anmelden';

  @override
  String get onlineSignInHint => 'Ich habe schon ein Konto';

  @override
  String get onlineSignUp => 'Konto erstellen';

  @override
  String get onlineSignUpHint =>
      'E-Mail, Passwort und ein öffentlicher Benutzername';

  @override
  String onlineAccount(String name) {
    return 'Konto: $name';
  }

  @override
  String get onlineSignOut => 'Abmelden';

  @override
  String get onlineSinger => 'Sänger dieses Kontos';

  @override
  String get onlineSingerHint =>
      'Die rekordfähigen Punkte können in die Weltrangliste';

  @override
  String get onlineNobody => 'Keiner';

  @override
  String get onlineQueue => 'Warteschlange';

  @override
  String onlineQueueHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Ergebnisse warten',
      one: '1 Ergebnis wartet',
      zero: 'Nichts wartet',
    );
    return '$_temp0';
  }

  @override
  String get onlineSend => 'Jetzt senden';

  @override
  String get onlineEmail => 'E-Mail';

  @override
  String get onlineEmailHint =>
      'Nur zum Anmelden und Zurücksetzen des Passworts; nie in der Rangliste';

  @override
  String get onlinePassword => 'Passwort';

  @override
  String get onlinePasswordHint => 'Mindestens 8 Zeichen';

  @override
  String get onlineUsername => 'Benutzername';

  @override
  String get onlineUsernameRule =>
      '3 bis 20 Buchstaben ohne Akzente, Ziffern, _ . oder -; in der Rangliste sichtbar';

  @override
  String get onlineCheckEmail =>
      'Konto erstellt. Öffne die Bestätigungs-E-Mail und melde dich dann hier an.';

  @override
  String onlineSignedIn(String name) {
    return 'Angemeldet als $name.';
  }

  @override
  String get onlineOffline =>
      'Rangliste nicht erreichbar. Später erneut versuchen.';

  @override
  String get onlineWrongLogin => 'E-Mail oder Passwort falsch.';

  @override
  String get onlineEmailNotConfirmed =>
      'E-Mail noch nicht bestätigt: öffne die erhaltene Nachricht.';

  @override
  String get onlineUsernameTaken => 'Dieser Benutzername ist vergeben.';

  @override
  String get onlineWeakPassword => 'Schwaches Passwort: mindestens 8 Zeichen.';

  @override
  String get onlineEmailTaken => 'Mit dieser E-Mail gibt es schon ein Konto.';

  @override
  String get onlineBadEmail => 'Diese E-Mail scheint ungültig.';

  @override
  String get onlineTooMany => 'Zu viele Versuche. Warte ein paar Minuten.';

  @override
  String get onlineOther =>
      'Die Rangliste hat es gerade nicht angenommen. Später erneut versuchen.';

  @override
  String get onlineAutoSend => 'Alle Punkte automatisch senden';

  @override
  String get onlineAutoSendHint =>
      'Aus: Nur die Sitzungen, die du auswählst, im Ergebnis oder im Verlauf. An: Jedes neue rekordfähige Ergebnis geht von selbst, mit der Stimme.';

  @override
  String get onlineSendThis => 'An die Weltrangliste senden';

  @override
  String get keySendOnline => 'an Weltrangliste';

  @override
  String get uploadPending =>
      'Wartet auf die Weltrangliste: wird gesendet, sobald Internet da ist';

  @override
  String get uploadSent => 'An die Weltrangliste gesendet';

  @override
  String get uploadRefused =>
      'Die Weltrangliste hat dieses Ergebnis nicht angenommen';

  @override
  String get uploadNoAccount =>
      'Zum Senden an die Weltrangliste muss sich dieser Benutzer in einem Konto anmelden (Bildschirm „Wer singt?“, Taste E)';

  @override
  String get jumpedShort => 'Mit Sprüngen';

  @override
  String get whyIncomplete =>
      'Außerhalb der Wertung: Der Song lief nicht bis zum Ende';

  @override
  String get whyOff =>
      'Außerhalb der Wertung: ohne Wertung gespeichert oder vom Gast gesungen';

  @override
  String get whyOld =>
      'Außerhalb der Wertung: Die Punktzahl stammt aus einer alten Berechnung';

  @override
  String get whyPractice =>
      'Nicht in der Weltrangliste: Weniger als 80 % des Songs wurden gesungen';

  @override
  String get whyJumped =>
      'Nicht in der Weltrangliste: Ein Sprung ging über Noten, vorwärts oder zurück';

  @override
  String get uploadNotEligible =>
      'In die Weltrangliste kommen nur vollständige Ergebnisse ohne Sprünge und ohne Übung';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String get uploadNoSummary =>
      'Diese Sitzung stammt aus der Zeit vor Version 0.11 und hat nicht die Notenübersicht, die die Weltrangliste prüft: Sie kann nicht gesendet werden';

  @override
  String get tabOnline => 'Welt';

  @override
  String get tabLocal => 'Lokal';

  @override
  String get keyLocal => 'lokal';

  @override
  String get keyOnline => 'Welt';

  @override
  String get keyFilter => 'Filter';

  @override
  String get boardAll => 'Alle';

  @override
  String get boardMine => 'Nur meine';

  @override
  String get boardEmpty => 'Noch keine Punkte in der Weltrangliste';

  @override
  String get boardEmptyDetail =>
      'Sing ein ganzes Lied und sende die Punkte, damit sie hier erscheinen.';

  @override
  String get boardMineEmpty => 'Keines deiner Lieder ist in der Weltrangliste';

  @override
  String boardSingers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Personen',
      one: '1 Person',
    );
    return '$_temp0';
  }

  @override
  String get keyOnlineSong => 'in der Weltrangliste ansehen';

  @override
  String get boardNoSong =>
      'Für dieses Lied hat noch niemand Punkte an die Weltrangliste gesendet';

  @override
  String get boardLoading => 'Weltrangliste wird geladen…';

  @override
  String get errNameTaken => 'Dieser Name ist schon vergeben';

  @override
  String get errNameTakenDo =>
      'Ein anderer Benutzer auf diesem PC heißt schon so. Benenne ihn zuerst um (Rechtsklick > Umbenennen).';

  @override
  String linkAsk(String user, String account) {
    return '$user mit dem Konto $account verknüpfen?';
  }

  @override
  String linkAskDetail(String user, String account) {
    return 'Die Punkte von $user auf diesem PC gehören dann zum Konto $account, und der Name wird zu $account. Vom Verlauf geht nichts verloren.';
  }

  @override
  String get link => 'Verknüpfen';

  @override
  String get userSignIn => 'In einem Konto anmelden';

  @override
  String get userSignInAgain => 'Wieder im Konto anmelden';

  @override
  String get rename => 'Umbenennen';

  @override
  String get keySignIn => 'anmelden';

  @override
  String get keySignUp => 'Konto erstellen';

  @override
  String get keyUserMenu => 'Benutzeroptionen';

  @override
  String get signInWithAccount => 'Mit einem Konto anmelden';

  @override
  String get userOnline => 'Mit der Weltrangliste verbunden';

  @override
  String get onlineNoLogin =>
      'Auf diesem PC nicht angemeldet: Punkte warten in der Warteschlange';

  @override
  String get youtubeAccount => 'YouTube-Konto';

  @override
  String get youtubeAccountHint =>
      'Für Videos mit Altersbeschränkung. yt-dlp nutzt die Anmeldung des Browsers nur beim Herunterladen; das Programm speichert und sendet nichts.';

  @override
  String get youtubeChromiumHint =>
      'Unter Windows blockieren Chrome, Edge und ähnliche Browser das Auslesen meist. Wenn es fehlschlägt, Firefox oder eine Cookie-Datei verwenden.';

  @override
  String get youtubeAccountOff => 'Aus';

  @override
  String get youtubeAccountFile => 'Cookie-Datei';

  @override
  String get cookiesFile => 'Cookie-Datei';

  @override
  String get cookiesFileHint =>
      'cookies.txt, mit einer Erweiterung aus dem Browser exportiert (Netscape-Format). Keine Datei gewählt.';

  @override
  String get youtubeWarnTitle => 'Dein YouTube-Konto verwenden?';

  @override
  String get youtubeWarnText =>
      'Um Videos mit Altersbeschränkung herunterzuladen, liest yt-dlp bei jedem heruntergeladenen Lied die YouTube-Cookies aus dem gewählten Browser (oder der Datei) und meldet sich als du an. Du musst in diesem Browser bei YouTube angemeldet sein, mit einem volljährigen Konto.\n\nKara-o-que speichert, zeigt und sendet diese Cookies nicht: Sie gehen nur an yt-dlp, auf deinem Computer. Trotzdem geben sie Zugriff auf dein Konto: Gib die Cookie-Datei nicht weiter.\n\nGoogle mag keine automatischen Downloads und kann in seltenen Fällen eine Bestätigung verlangen oder das Konto einschränken. Wenn du willst, nimm ein Zweitkonto.';

  @override
  String get useAccount => 'Mein Konto verwenden';

  @override
  String get errAgeRestricted => 'Video mit Altersbeschränkung';

  @override
  String errAgeRestrictedDo(String where) {
    return 'YouTube gibt dieses Video nur für volljährige Konten frei. Schalte „YouTube-Konto“ unter $where ein und versuche es erneut.';
  }

  @override
  String get errAgeAccount => 'YouTube hat es auch mit deinem Konto abgelehnt';

  @override
  String errAgeAccountDo(String detail) {
    return 'Prüfe, ob du in diesem Browser bei YouTube angemeldet bist, mit einem volljährigen Konto, und versuche es erneut. ($detail)';
  }

  @override
  String get errCookies => 'Dein YouTube-Konto ließ sich nicht lesen';

  @override
  String errCookiesDo(String where, String detail) {
    return 'Schließe den Browser und versuche es erneut. Chrome und Edge blockieren das unter Windows meist: Verwende Firefox oder eine Cookie-Datei unter $where. ($detail)';
  }

  @override
  String get createScale => 'Tonleiter erstellen';

  @override
  String get keyCreateScale => 'Tonleiter erstellen';

  @override
  String get scaleScreen => 'Übungstonleiter';

  @override
  String get scaleIntro =>
      'Das Programm spielt die Tonleiter auf einem Klavier und fügt sie deinen Liedern hinzu. Die Punkte zählen in den Ranglisten wie bei jedem Lied.';

  @override
  String get scaleKind => 'Tonleiter';

  @override
  String get scaleMajor => 'Dur';

  @override
  String get scaleNaturalMinor => 'Natürliches Moll';

  @override
  String get scaleHarmonicMinor => 'Harmonisches Moll';

  @override
  String get scaleMelodicMinor => 'Melodisches Moll';

  @override
  String get scaleMelodicHint =>
      'Aufwärts mit großer Sexte und Septime, abwärts wie natürliches Moll';

  @override
  String get scaleMajorPentatonic => 'Dur-Pentatonik';

  @override
  String get scaleMinorPentatonic => 'Moll-Pentatonik';

  @override
  String get scaleChromatic => 'Chromatisch';

  @override
  String get scaleDorian => 'Dorisch';

  @override
  String get scalePhrygian => 'Phrygisch';

  @override
  String get scaleLydian => 'Lydisch';

  @override
  String get scaleMixolydian => 'Mixolydisch';

  @override
  String get scaleLocrian => 'Lokrisch';

  @override
  String get scaleTonic => 'Grundton';

  @override
  String get scaleTonicHint =>
      'Der Ton, mit dem die Tonleiter beginnt und endet';

  @override
  String get scaleOctave => 'Oktave';

  @override
  String get scaleOctaveHint =>
      '4 ist die Oktave des mittleren C. Tiefe Stimmen kommen meist gut mit 2 und 3 zurecht, hohe mit 3 und 4';

  @override
  String get scaleSpan => 'Umfang';

  @override
  String get scaleSpanOne => '1 Oktave';

  @override
  String get scaleSpanTwo => '2 Oktaven';

  @override
  String get scaleDirection => 'Richtung';

  @override
  String get scaleUp => 'Aufwärts';

  @override
  String get scaleDown => 'Abwärts';

  @override
  String get scaleUpDown => 'Auf und ab';

  @override
  String get scaleNoteLength => 'Dauer jedes Tons';

  @override
  String get scaleGap => 'Abstand zwischen den Tönen';

  @override
  String get scaleGapHint =>
      'Stille zum Atmen oder um sich auf den nächsten Ton vorzubereiten';

  @override
  String get scaleRepeats => 'Wiederholungen';

  @override
  String scaleSeconds(String s) {
    return '$s s';
  }

  @override
  String get scaleNotes => 'Töne';

  @override
  String scaleTotal(String time) {
    return 'Gesamtdauer: $time';
  }

  @override
  String get scaleCreate => 'Erstellen und öffnen';

  @override
  String get scaleCreating => 'Tonleiter wird erstellt...';

  @override
  String get scaleCreated => 'Tonleiter erstellt, sie steht unter Lieder';

  @override
  String get scaleExisted => 'Diese Tonleiter gab es schon: sie wird geöffnet';

  @override
  String get scaleFolder => 'Übungstonleitern';

  @override
  String get scaleNoteNames => 'C,C#,D,D#,E,F,F#,G,G#,A,A#,H';

  @override
  String get stateExercise => 'Übungstonleiter';

  @override
  String get filterExercises => 'Tonleitern';

  @override
  String scaleTitle(String note, String scale) {
    return 'Tonleiter $note $scale';
  }

  @override
  String get scaleSound => 'Klang';

  @override
  String get scaleSoundPiano => 'Klavier';

  @override
  String get scaleSoundSynth => 'Synthetisch';

  @override
  String get scaleSoundPianoHint =>
      'Aufgenommener Flügel (Salamander Grand Piano von Alexander Holm, Lizenz CC-BY 3.0)';

  @override
  String get usdbSearch => 'Im USDB suchen';

  @override
  String get usdbIntro =>
      'Melde dich mit deinem USDB-Konto an, um Lieder zu suchen und die .txt direkt in den Eingangsordner zu laden.';

  @override
  String get usdbUser => 'USDB-Benutzername';

  @override
  String get usdbPassword => 'Passwort';

  @override
  String get usdbRemember => 'Auf diesem PC merken';

  @override
  String get usdbRememberHint =>
      'Das Passwort wird in der Windows-Anmeldeinformationsverwaltung gespeichert.';

  @override
  String get usdbSignIn => 'Anmelden';

  @override
  String get usdbSignOut => 'Abmelden';

  @override
  String get usdbForget => 'Abmelden und Passwort vergessen';

  @override
  String usdbSignedIn(String name) {
    return 'Angemeldet als $name';
  }

  @override
  String get usdbCreate => 'USDB-Konto erstellen';

  @override
  String get usdbOpenRegister => 'Auf der Website registrieren';

  @override
  String get usdbArtist => 'Interpret';

  @override
  String get usdbTitle => 'Titel';

  @override
  String get usdbFind => 'Suchen';

  @override
  String get usdbSearching => 'Suche im USDB...';

  @override
  String get usdbNoResults => 'Keine Lieder gefunden.';

  @override
  String usdbResults(String count) {
    return '$count Lieder gefunden';
  }

  @override
  String get usdbDownload => 'Herunterladen';

  @override
  String usdbDownloaded(String file) {
    return 'Im Eingangsordner gespeichert: $file';
  }

  @override
  String get usdbDownloadedMark => 'heruntergeladen';

  @override
  String get usdbHave => 'bereits heruntergeladen';

  @override
  String get usdbSameName => 'Gleicher Name bei deinen Liedern';

  @override
  String get usdbSameNameTip =>
      'Du hast schon ein Lied mit diesem Interpreten und Titel, aber es lässt sich nicht erkennen, ob es dieselbe USDB-Version ist. Wenn es eine andere ist, meldet der Download, dass der Ordner schon existiert.';

  @override
  String get usdbDemo =>
      'Demo-Modus: ein nachgebautes USDB, nichts verlässt diesen PC.';

  @override
  String get usdbLicenseTitle => 'USDB-Lizenzvereinbarung';

  @override
  String get usdbLicenseText =>
      'Mit dem Konto akzeptierst du die USDB-Lizenzvereinbarung: Die Website speichert und prüft deine Daten und bietet nur die .txt-Dateien an (nie Audio oder Video). Lies die vollständige Vereinbarung auf der Website, bevor du zustimmst.';

  @override
  String get usdbLicenseRead => 'Vereinbarung auf der Website lesen';

  @override
  String get usdbAccept => 'Ich akzeptiere';

  @override
  String usdbAcceptWait(String seconds) {
    return 'Ich akzeptiere ($seconds)';
  }

  @override
  String get usdbEmail => 'E-Mail';

  @override
  String get usdbRepeat => 'Passwort wiederholen';

  @override
  String get usdbPasswordsDiffer => 'Die Passwörter stimmen nicht überein.';

  @override
  String get usdbCheckMail =>
      'Konto erstellt. Wenn das USDB eine E-Mail schickt, bestätige sie und melde dich dann hier an.';

  @override
  String get usdbAccountCreated => 'Konto erstellt und angemeldet.';

  @override
  String get usdbSigningIn => 'Anmeldung beim USDB...';

  @override
  String get usdbFillSearch => 'Fülle mindestens ein Suchfeld aus.';

  @override
  String get errUsdbOff => 'Die USDB-Suche ist ausgeschaltet';

  @override
  String get errUsdbOffDo =>
      'Sie wurde in config.json ausgeschaltet (\"usdb\": \"enabled\").';

  @override
  String get errUsdbLogin => 'USDB-Benutzername oder Passwort falsch';

  @override
  String get errUsdbLoginDo =>
      'Prüfe die Eingabe. Es ist das Konto der USDB-Website, nicht das der Weltrangliste.';

  @override
  String get errUsdbRegister =>
      'Das USDB hat die Registrierung nicht angenommen';

  @override
  String get errUsdbRegisterDo =>
      'Der Name ist vielleicht vergeben oder die E-Mail ungültig. Versuche einen anderen Namen oder registriere dich auf der Website.';

  @override
  String get errUsdbSession => 'Die USDB-Sitzung ist abgelaufen';

  @override
  String get errUsdbSessionDo => 'Melde dich erneut bei deinem USDB-Konto an.';

  @override
  String get errUsdbSite => 'Die USDB-Website hat sich geändert';

  @override
  String get errUsdbSiteDo =>
      'Das Programm hat die Seite nicht verstanden und braucht ein Update. Die Seite wurde im Datenordner gespeichert (usdb-paginas).';

  @override
  String get errUsdbBusy => 'Das USDB bittet zu warten';

  @override
  String get errUsdbBusyDo =>
      'Zu viele Anfragen. Warte ein paar Minuten und versuche es erneut.';

  @override
  String get errUsdbOffline => 'Keine Antwort vom USDB';

  @override
  String errUsdbOfflineDo(String detail) {
    return 'Prüfe die Internetverbindung oder versuche es später. ($detail)';
  }

  @override
  String get usdbPrepareNow => 'Jetzt vorbereiten';

  @override
  String get usdbAutoPrepare => 'Neue Lieder automatisch vorbereiten';

  @override
  String get usdbAutoPrepareHint =>
      'Gilt für Lieder aus der USDB und für .txt im Eingangsordner: Das Programm lädt den YouTube-Ton, trennt die Stimme und fügt es deinen Liedern hinzu, eins nach dem anderen. Ein fehlgeschlagenes Lied wird nicht von selbst wiederholt.';

  @override
  String get usdbSingReady => 'Bereit zum Singen';

  @override
  String usdbSingReadyTell(String title) {
    return '$title ist bereit zum Singen, unter Lieder.';
  }

  @override
  String get usdbQueueTitle => 'Warteschlange neuer Lieder';

  @override
  String get usdbQueueContinue => 'Fortsetzen';

  @override
  String get usdbQueueShow => 'Warteschlange anzeigen';

  @override
  String get usdbQueueHide => 'Warteschlange einklappen';

  @override
  String usdbQueueReady(String ready, String total) {
    return '$ready von $total bereit';
  }

  @override
  String usdbQueueFailed(String count) {
    return '$count mit Problemen';
  }

  @override
  String get usdbQueueClear => 'Liste leeren';

  @override
  String get usdbQueuePaused => 'Warteschlange angehalten.';

  @override
  String get usdbQueued => 'In der Warteschlange';

  @override
  String get usdbTxtDownloading => 'Die .txt wird geladen';

  @override
  String get usdbDownloadedOnly => 'Geladen (noch nicht vorbereitet)';

  @override
  String usdbQueueMore(String count) {
    return '+$count in der Warteschlange';
  }

  @override
  String usdbSiteWait(String seconds) {
    return 'Warten auf die Seite ($seconds s)';
  }

  @override
  String autoManyTitle(String count) {
    return '$count Lieder warten im Eingangsordner';
  }

  @override
  String get autoManyText =>
      'Alle jetzt vorzubereiten dauert eine Weile (YouTube-Ton und Stimmtrennung für jedes). Wenn du willst, lass es für später und nutze den Vorbereiten-Knopf.';

  @override
  String get autoManyYes => 'Alle vorbereiten';

  @override
  String get usdbWaitHint =>
      'Die USDB verlangt diese Wartezeit vor jedem Download. Sie wird kürzer, wenn du einige eigene Lieder in die Datenbank der Seite hochlädst:';

  @override
  String get prepDownloaded => 'Ton geladen, wartet auf die Trennung';

  @override
  String get youtubeParallel => 'Gleichzeitige YouTube-Downloads';

  @override
  String get youtubeParallelHint =>
      'Während die Stimme eines Lieds getrennt wird (immer eins nach dem anderen), lädt schon der Ton der nächsten.';

  @override
  String get addStep2Usdb =>
      'Mit „Im USDB suchen“ geladene Lieder landen von selbst in diesem Ordner.';

  @override
  String get addStep3AutoOn =>
      'Neue Lieder werden von selbst vorbereitet. Ausschalten unter Einstellungen > Lieder und Trennung.';

  @override
  String get addStep3AutoOff =>
      'Die automatische Vorbereitung ist aus. Einschalten unter Einstellungen > Lieder und Trennung.';

  @override
  String get usdbMoreOptions => 'Mehr Suchoptionen';

  @override
  String get usdbFewerOptions => 'Weniger Optionen';

  @override
  String get usdbEdition => 'Edition';

  @override
  String get usdbLanguage => 'Sprache';

  @override
  String get usdbGenre => 'Genre';

  @override
  String get usdbYear => 'Jahr';

  @override
  String get usdbCreator => 'Ersteller';

  @override
  String get usdbSortBy => 'Sortieren nach';

  @override
  String get usdbOrderDefault => 'Standard der Seite';

  @override
  String get usdbOrderDate => 'Datum';

  @override
  String get usdbOrderGolden => 'Goldene Noten';

  @override
  String get usdbOrderRating => 'Bewertung';

  @override
  String get usdbOrderViews => 'Aufrufe';

  @override
  String get usdbOrderLastChange => 'Letzte Änderung';

  @override
  String get usdbAscending => 'Aufsteigend';

  @override
  String get usdbDescending => 'Absteigend';

  @override
  String get usdbPerPage => 'Pro Seite';

  @override
  String get usdbOnlyGolden => 'Nur mit goldenen Noten';

  @override
  String get usdbOnlyChecked => 'Nur geprüfte Lieder [SC]';

  @override
  String get usdbPrevPage => 'Zurück';

  @override
  String get usdbNextPage => 'Weiter';

  @override
  String usdbPage(String n) {
    return 'Seite $n';
  }

  @override
  String get usdbSavedPassword =>
      'Passwort in der Windows-Anmeldeinformationsverwaltung gespeichert.';

  @override
  String get usdbForgetSaved => 'Gespeichertes Passwort vergessen';

  @override
  String get usdbSavedNoReveal =>
      'Das gespeicherte Passwort wird nicht angezeigt. Lösche es und tippe ein neues, um es zu ändern.';

  @override
  String get keyHear => 'Sitzung anhören';

  @override
  String get shareAsk => 'Diese Sitzung an die Weltrangliste senden?';

  @override
  String get shareDetail =>
      'Die Punkte gehen zusammen mit deiner aufgenommenen Stimme und der Kurve deines Gesangs. Wer ein Konto hat, kann sie anhören. Das Lied wird nicht gesendet. Ohne die Stimme gehen auch die Punkte nicht. In der Rangliste bleibt nur deine beste Sitzung pro Lied, und du kannst sie jederzeit unter Punkte > Welt entfernen; wer sie schon gehört hat, hat vielleicht noch eine Kopie.';

  @override
  String get shareYes => 'Punkte und Stimme senden';

  @override
  String get shareWorking => 'Punkte und Stimme werden gesendet…';

  @override
  String get shareNotBest =>
      'Du hast für dieses Lied schon gleich viele oder mehr Punkte in der Weltrangliste';

  @override
  String shareBetter(Object points) {
    return 'Du hast für dieses Lied schon $points Punkte in der Weltrangliste. Nur ein höheres Ergebnis kommt hinein.';
  }

  @override
  String get shareFull =>
      'Die Weltrangliste hat keinen Platz mehr. Die Sitzung bleibt in der Warteschlange und wird später erneut gesendet.';

  @override
  String get hearThis => 'Diese Sitzung anhören';

  @override
  String get hearNoLogin =>
      'Melde dich dafür in einem Konto an (Einstellungen > Benutzer)';

  @override
  String get hearGone => 'Diese Sitzung ist nicht mehr zum Anhören freigegeben';

  @override
  String get hearNone =>
      'Für dieses Lied hat noch niemand eine Sitzung freigegeben';

  @override
  String get hearWho => 'Wen anhören?';

  @override
  String get hearLoading => 'Sitzung wird heruntergeladen…';

  @override
  String get hearScale => 'Diese Tonleiter wird bei deinen Liedern erstellt…';

  @override
  String get hearMissing => 'Du hast dieses Lied nicht';

  @override
  String get hearMissingDownload =>
      'Das Programm kann es jetzt von USDB und YouTube herunterladen und die Stimme trennen. Am Ende öffnet sich die Sitzung von selbst. Oder hör jetzt schon nur die Stimme, mit der Kurve.';

  @override
  String get hearMissingUnknown =>
      'Diese Sitzung nennt nicht die USDB-Version, die gesungen wurde, deshalb kann das Programm das Lied nicht herunterladen. Du kannst nur die Stimme hören, mit der Kurve.';

  @override
  String get hearDownload => 'Lied herunterladen';

  @override
  String get hearOnlyVoice => 'Nur die Stimme';

  @override
  String get fetchTitle => 'Lied wird vorbereitet';

  @override
  String get fetchHint =>
      'Die Sitzung öffnet sich von selbst, sobald das Lied fertig ist. Wenn du schließt, wird es weiter vorbereitet und erscheint unter Lieder.';

  @override
  String get fetchOther =>
      'Das Lied auf diesem Computer ist nicht die gesungene Version, oder ihm fehlt der Ton. Du kannst nur die Stimme hören.';

  @override
  String get fetchLogin => 'Bei USDB anmelden, um das Lied herunterzuladen';

  @override
  String get fetchLoginHint =>
      'Das Lied wird mit deinem USDB-Konto heruntergeladen. Das Passwort wird im Windows-Tresor gespeichert.';

  @override
  String get hearVoiceOnly =>
      'Nur die Stimme: Das Lied ist nicht auf diesem Computer';

  @override
  String get keyWithdraw => 'aus der Weltrangliste entfernen';

  @override
  String get withdrawThis => 'Aus der Weltrangliste entfernen';

  @override
  String get withdrawAsk => 'Diese Sitzung aus der Weltrangliste entfernen?';

  @override
  String get withdrawDetail =>
      'Punkte, Stimme und Kurve verlassen die Weltrangliste. Auf dem Computer, auf dem gesungen wurde, bleibt die Sitzung und kann erneut gesendet werden.';

  @override
  String get withdrawYes => 'Entfernen';

  @override
  String get withdrawWorking => 'Wird entfernt…';

  @override
  String get withdrawDone => 'Die Sitzung wurde aus der Weltrangliste entfernt';

  @override
  String get uploadNoRecording =>
      'Keine Aufnahme: Punkte gehen nur zusammen mit der Stimme in die Weltrangliste. Schalte vor dem Singen „Meine Stimme aufnehmen“ ein';

  @override
  String get uploadNoCurve =>
      'Vor Version 0.20 aufgenommen, ohne die Kurve, die zur Stimme gehört: Sie kann nicht gesendet werden';

  @override
  String get recordNeeded =>
      'Ohne Aufnahme können die Punkte nicht in die Weltrangliste';

  @override
  String get autoVoiceAskAll =>
      'Sitzungen aller Konten automatisch senden, mit der Stimme?';

  @override
  String get autoVoiceDetailAll =>
      'Gilt für alle Konten auf diesem Computer, auch für später angemeldete. Jedes neue rekordfähige Ergebnis geht zusammen mit der aufgenommenen Stimme in die Weltrangliste, ohne erneut zu fragen. Wer ein Konto hat, kann sie anhören. Schalte es nur ein, wenn alle, die hier singen, einverstanden sind. Du kannst es unter Einstellungen > Weltrangliste ausschalten und eine Sitzung unter Punkte > Welt entfernen.';

  @override
  String get autoVoiceYes => 'Erlauben';

  @override
  String get autoVoiceSettings => 'Automatisches Senden einstellen';

  @override
  String get withdrawWho => 'Welche Sitzung entfernen?';

  @override
  String get withdrawNone =>
      'Du hast keine Sitzung dieses Lieds in der Weltrangliste';

  @override
  String get uvrInstall => 'UVR installieren';

  @override
  String get uvrInstallTitle => 'Ultimate Vocal Remover 6 installieren';

  @override
  String get uvrInstallWhy =>
      'Ein kostenloses Programm, unabhängig von Kara-o-que, das die Stimme von der Musik trennt und die Tonart ändert.';

  @override
  String uvrCards(String cards) {
    return 'Karte dieses Computers: $cards. Die empfohlene Version ist schon markiert.';
  }

  @override
  String get uvrNoCard => 'nicht erkannt';

  @override
  String get uvrPackStandard =>
      'NVIDIA GTX 900 bis RTX 40, oder keine passende Karte (1,7 GB)';

  @override
  String get uvrPackRtx50 => 'NVIDIA RTX 50 (1,9 GB)';

  @override
  String get uvrPackAmd => 'AMD Radeon RX 7000 oder RX 9000 (3 GB)';

  @override
  String get uvrPackDirectMl =>
      'AMD Radeon RX 400 bis RX 6000, oder Intel Arc (0,3 GB)';

  @override
  String get uvrDoubt =>
      'Im Zweifel die erste nehmen: ohne passende Karte nutzt sie den Prozessor, deutlich langsamer. Installiert belegt UVR mehrere GB.';

  @override
  String get uvrStart => 'Herunterladen und installieren';

  @override
  String get uvrStop => 'Download stoppen';

  @override
  String get uvrHide => 'Ausblenden';

  @override
  String get uvrDownloadingHint =>
      'Du kannst dieses Fenster ausblenden und das Programm weiter benutzen. Am Ende öffnet sich der UVR-Installer von selbst, aber nie, während jemand singt.';

  @override
  String get uvrReady =>
      'Heruntergeladen. Der UVR-Installer öffnet sich gleich.';

  @override
  String get uvrOpening =>
      'Der UVR-Installer wird geöffnet. Bis sein Fenster erscheint, kann es bis zu einer Minute dauern.';

  @override
  String get uvrInstalling => 'Folge dem Fenster des UVR-Installers.';

  @override
  String get uvrInstallingShow => 'Klicke hier, wenn du es nicht siehst.';

  @override
  String get uvrShow => 'Installer anzeigen';

  @override
  String get uvrDone => 'Ultimate Vocal Remover 6 wurde installiert.';

  @override
  String get uvrLine => 'UVR-Installation';

  @override
  String get errUvrUnfinished => 'UVR wurde nicht installiert';

  @override
  String get errUvrUnfinishedDo =>
      'Der Installer wurde vor dem Ende geschlossen. Der Download ist noch da: Versuch es noch einmal.';

  @override
  String get uvrReminderWhat =>
      'Er wird nur zum Hinzufügen von Liedern und zum Ändern der Tonart gebraucht. Das Programm wählt die richtige Version für deine Grafikkarte, lädt sie herunter und öffnet den Installer.';

  @override
  String updateTitle(String version) {
    return 'Es gibt eine neue Version: $version';
  }

  @override
  String updateWhat(String current, String size) {
    return 'Du hast die $current. Die neue ist $size MB groß und ersetzt sie: Deine Lieder, Punkte, Aufnahmen und Einstellungen bleiben, wie sie sind. Kara-o-que? schließt sich, wenn der Installer aufgeht.';
  }

  @override
  String get updateNews => 'Was ist neu';

  @override
  String get updateLater => 'Jetzt nicht';

  @override
  String updateDownloadingHint(String version) {
    return 'Am Ende öffnet sich der Installer und Kara-o-que? schließt sich. Wenn du dieses Fenster ausblendest, wartet er, bis du in der Seitenleiste auf „Version $version“ klickst.';
  }

  @override
  String updateWait(String what) {
    return 'Heruntergeladen. Der Installer wartet noch auf: $what.';
  }

  @override
  String get updateWaitSongs => 'Vorbereitung der Lieder';

  @override
  String get updateWaitUvr => 'UVR-Installation';

  @override
  String get updateOpening =>
      'Der Installer wird geöffnet. Kara-o-que? schließt sich, sobald er erscheint.';

  @override
  String updateLine(String version) {
    return 'Version $version';
  }

  @override
  String get updateAvailable => 'Verfügbar. Zum Installieren klicken.';

  @override
  String get updateReady => 'Heruntergeladen. Zum Installieren klicken.';

  @override
  String get updateFailed =>
      'Nicht installiert. Klicken, um es noch einmal zu versuchen.';

  @override
  String get errUpdateUnfinished => 'Die neue Version wurde nicht installiert';

  @override
  String get errUpdateUnfinishedDo =>
      'Der Installer wurde vor dem Ende geschlossen. Der Download ist noch da: Versuch es noch einmal.';

  @override
  String get sectionSing => 'Singen';

  @override
  String get evolution => 'Entwicklung';

  @override
  String get keyEvolution => 'Entwicklung';

  @override
  String get keyMeasure => 'Messwert';

  @override
  String get measurePoints => 'Punktzahl';

  @override
  String get measureTuning => 'Intonation';

  @override
  String get measureSung => 'Gesungene Töne';

  @override
  String get measurePointsHint =>
      'Die Punktzahl jedes Mals, von 0 bis 10.000. Die Linie zeigt den Trend.';

  @override
  String get measureTuningHint =>
      'Typischer Abstand zwischen deiner Stimme und dem Ton, in Cent (100 = 1 Halbton). Je höher im Diagramm, desto näher am Ton.';

  @override
  String get measureSungHint =>
      'Bei wie vielen Tönen des Lieds deine Stimme zu hören war, ob richtig oder nicht.';

  @override
  String get evolutionNow => 'Jetzt, noch nicht gespeichert';

  @override
  String get evolutionUnsaved =>
      'Speichere die Sitzung, um die Aufnahme zu behalten.';

  @override
  String get evolutionCounts => 'Zählt für die Trendlinie';

  @override
  String get evolutionHear => 'Aufnahme anhören';

  @override
  String get evolutionEmpty => 'Noch nichts zu zeigen';

  @override
  String get evolutionEmptyDo =>
      'Sing dieses Lied und speichere die Sitzung, um das Diagramm zu beginnen.';

  @override
  String get evolutionNoData =>
      'Die Sitzungen dieser Person sind alt und enthalten diesen Messwert nicht.';

  @override
  String get apartIncomplete =>
      'Nicht in der Linie: Das Lied wurde nicht zu Ende gesungen';

  @override
  String get apartChanged =>
      'Nicht in der Linie: andere Tonart oder anderes Tempo';

  @override
  String get apartOffBoard =>
      'Nicht in der Linie: Teile übersprungen, daher nicht in der Rangliste';

  @override
  String get apartOldCount =>
      'Nicht in der Linie: Die Punktzahl wurde anders berechnet';

  @override
  String get oddNoVoice =>
      'Nicht in der Linie: Es war kaum eine Stimme zu hören';

  @override
  String get oddFarBelow =>
      'Nicht in der Linie: weit unter den Sitzungen daneben';

  @override
  String get scaleRest => 'Atempause';

  @override
  String get scaleRestHint =>
      'Zwischen den Wiederholungen. Tonleitern, die sich nur darin unterscheiden, teilen sich dieselbe Rangliste';

  @override
  String scaleRestTitle(String s) {
    return 'Pause $s';
  }

  @override
  String get soundMode => 'Tonmodus';

  @override
  String get soundShared => 'Windows normal';

  @override
  String get soundExclusive => 'Windows exklusiv';

  @override
  String get soundSharedHint =>
      'Der Ton läuft zusammen mit den anderen Programmen über Windows. So kommt deine Stimme am spätesten im Kopfhörer an';

  @override
  String get soundExclusiveHint =>
      'Empfohlen, um deine Stimme mit wenig Verzögerung im Kopfhörer zu hören. Solange er aktiv ist, haben andere Programme keinen Ton';

  @override
  String get soundAsioHint =>
      'Für Soundkarten mit eigenem ASIO-Treiber. Sind Mikrofon und Kopfhörer an verschiedenen Karten, kann es nach einer Weile rauschen: Nimm dann exklusiv';

  @override
  String get soundRetry => 'Erneut versuchen';

  @override
  String get soundFallback =>
      'Der in den Einstellungen gewählte Tonmodus ließ sich nicht öffnen; ich verwende Windows normal.';

  @override
  String get soundBlock => 'Blockgröße';

  @override
  String get soundBlockHint =>
      'Kleiner verzögert weniger. Wenn es rauscht oder knackt, erhöhe sie. Kalibriere nach dem Ändern das Audio';

  @override
  String soundSamples(String n) {
    return '$n Samples';
  }

  @override
  String get asioDriver => 'ASIO-Treiber';

  @override
  String get asioPanel => 'Treiberfenster';

  @override
  String get asioPanelHint =>
      'Hier wählst du Mikrofon und Ausgang fürs Singen. Schalte jeweils nur eines ein';

  @override
  String get asioPanelOpen => 'Öffnen';

  @override
  String get asioPanelFailed =>
      'Der Treiber ist nicht geladen. Wähle den ASIO-Modus noch einmal und versuche es erneut.';

  @override
  String get asioMissing => 'Kein ASIO-Treiber installiert';

  @override
  String get asioMissingHint =>
      'ASIO4ALL ist kostenlos und funktioniert mit fast jeder Soundkarte. Nach der Installation erkennt diese Seite es von selbst';

  @override
  String get asioDownload => 'ASIO4ALL herunterladen';

  @override
  String get outputPlaybackOnly =>
      'Nur zum Anhören von Aufnahmen. Beim Singen gilt der im Treiberfenster gewählte Ausgang';

  @override
  String get soundAsio => 'ASIO (fortgeschritten)';

  @override
  String get errSoundMode => 'Der Tonmodus ließ sich nicht öffnen';

  @override
  String errSoundModeDo(String detail) {
    return 'Schließe andere Programme, die das Mikrofon oder den Ausgang verwenden. Solange diese Seite offen ist, versuche ich es weiter; beim Singen verwende ich Windows normal. ($detail)';
  }

  @override
  String get sectionCreate => 'Criar músicas';

  @override
  String get addReady => 'Já tenho ou quero baixar pronta';

  @override
  String get addReadyWhat =>
      'Músicas do UltraStar já feitas: buscar no USDB, preparar os arquivos baixados ou juntar uma pasta sua.';

  @override
  String get addCreate => 'Criar do zero';

  @override
  String get addCreateWhat =>
      'Do link do YouTube ou de um arquivo, mais a letra. O programa separa a voz e faz as notas.';

  @override
  String get addGoOn => 'Continuar de onde parou';

  @override
  String get addDraft => 'Música nova, ainda não criada';

  @override
  String get crEditNotes => 'Editar notas';

  @override
  String get crModelOnceLang =>
      'Este download só acontece na primeira música de cada idioma. O modelo fica guardado no PC para as próximas.';

  @override
  String get crIntro =>
      'Transforma uma gravação e a letra numa música para cantar. O programa separa a voz, encaixa cada sílaba e ouve a altura; depois você pode corrigir as notas.';

  @override
  String get crNew => 'Criar uma música';

  @override
  String get crEmpty => 'Nenhuma música criada ainda';

  @override
  String get crEmptyDo => 'Clique em Criar uma música para começar.';

  @override
  String get crOpen => 'Abrir';

  @override
  String get criteria => 'Critérios da análise';

  @override
  String crCriteriaChanged(String n) {
    return 'Critérios da análise ($n fora do padrão)';
  }

  @override
  String get crStageNew => 'Ainda sem letra conferida';

  @override
  String get crStageLyrics => 'Conferir a letra';

  @override
  String get crStageReady => 'Pronta para cantar';

  @override
  String get crCorrected => 'Corrigida à mão';

  @override
  String get crOutdated => 'Desatualizada';

  @override
  String crRedoAll(String n) {
    return 'Refazer as desatualizadas ($n)';
  }

  @override
  String crRedoing(String n) {
    return 'Músicas na fila para refazer: $n';
  }

  @override
  String get crQueued => 'Na fila';

  @override
  String get crModelFit => 'Baixando o modelo que encaixa a letra';

  @override
  String get crModelListen => 'Baixando o modelo que ouve a voz';

  @override
  String get crModelOnce =>
      'Este download só acontece na primeira vez. O modelo fica guardado no PC para as próximas músicas.';

  @override
  String get crClear => 'Limpar tudo';

  @override
  String get crOpening => 'Abrindo o modelo';

  @override
  String get crLanguage => 'Reconhecendo o idioma';

  @override
  String get crListening => 'Ouvindo a letra';

  @override
  String get crAligning => 'Encaixando as sílabas';

  @override
  String get crPitch => 'Medindo a altura da voz';

  @override
  String get crNotes => 'Fazendo as notas';

  @override
  String crEnded(String n) {
    return 'Análises terminadas: $n. Estão em Adicionar músicas, Criar do zero';
  }

  @override
  String get crExitDo =>
      'Fechando agora, a análise da música que está sendo criada para. Ao abrir de novo, ela pode ser refeita em Adicionar músicas, Criar do zero.';

  @override
  String get updateWaitCreate =>
      'Termine a análise da música que está sendo criada antes de atualizar.';

  @override
  String crOld(String n) {
    return 'Trazer do Kara-o-que Studio ($n)';
  }

  @override
  String get crOldTitle => 'Trazer do Kara-o-que Studio';

  @override
  String get crOldWhat =>
      'Copia para cá as músicas feitas no programa antigo, com a letra, as notas e as correções à mão. As originais ficam onde estão, sem nenhuma mudança.';

  @override
  String crOldAll(String n) {
    return 'Trazer todas ($n)';
  }

  @override
  String get crOldOne => 'Trazer';

  @override
  String crOldProgress(String n, String total) {
    return 'Trazendo $n de $total';
  }

  @override
  String get crStop => 'Parar';

  @override
  String get crReading => 'Lendo os dados do vídeo…';

  @override
  String crRead(String title, String length) {
    return 'Vídeo: $title ($length). Confira o título e o artista.';
  }

  @override
  String get crReadVideo => 'Ler o vídeo';

  @override
  String get crSearching => 'Procurando a letra…';

  @override
  String get crNoLyrics =>
      'Não encontrei a letra na base de dados (LRCLIB). Cole a letra aqui, uma frase por linha. Se o título ou o artista estiver errado, corrija e clique em Buscar a letra.';

  @override
  String crFoundLyrics(String song, String album) {
    return 'Letra achada no LRCLIB: $song ($album).';
  }

  @override
  String crOtherLength(String theirs, String yours) {
    return 'Atenção: a gravação de lá tem $theirs e a sua tem $yours; pode ser outra versão.';
  }

  @override
  String get crCreating => 'Copiando os arquivos…';

  @override
  String get crCreate => 'Criar';

  @override
  String get crTitle => 'Título';

  @override
  String get crArtist => 'Artista';

  @override
  String get crLink => 'Link do YouTube';

  @override
  String get crOrFiles => 'Ou escolha arquivos deste computador:';

  @override
  String get crMusicFile => 'Música completa';

  @override
  String get crVoiceFile => 'Só a voz, se já tiver separada';

  @override
  String get crBandFile => 'Só os instrumentos';

  @override
  String get crTakeOff => 'Tirar o arquivo';

  @override
  String get crNextField => 'próximo campo';

  @override
  String get crSongLanguage => 'Idioma da música';

  @override
  String get crLangAuto => 'Descobrir';

  @override
  String get crLangPt => 'Português';

  @override
  String get crLangEn => 'Inglês';

  @override
  String get crOrder => 'Conferir a ordem da letra pela voz';

  @override
  String get crOrderHint =>
      'O programa ouve a voz e propõe a letra completa, com os refrões repetidos, para você conferir antes das notas';

  @override
  String get crLyrics => 'Letra';

  @override
  String get crFindLyrics => 'Buscar a letra';

  @override
  String get crLyricsHint =>
      'Ao ler o vídeo, o programa já busca a letra. Também dá para colar aqui, uma frase por linha, ou clicar em Buscar a letra. A busca manda só o artista e o título ao LRCLIB.';

  @override
  String get crNeedsUvr =>
      'Para separar a voz da música é preciso o UVR. Com a voz já separada, escolha o arquivo dela.';

  @override
  String crDownload(String size) {
    return 'Só na primeira vez o programa baixa os modelos de análise: $size. Eles ficam guardados no PC.';
  }

  @override
  String get crStart => 'Analisar';

  @override
  String get crChange => 'Mudar a letra ou o idioma';

  @override
  String get crListen => 'Propor a letra pela voz';

  @override
  String get crListenWhat =>
      'O programa ouve a voz de novo e propõe a letra completa. Você confere antes de refazer as notas.';

  @override
  String get crListenCorrected =>
      'O programa ouve a voz de novo e propõe a letra completa. Você confere antes de refazer as notas, e as suas correções à mão são mantidas onde ainda couberem.';

  @override
  String get crDiscard => 'Descartar';

  @override
  String get crDiscardWhat =>
      'Apaga esta música ainda sem notas, com os arquivos que o programa baixou ou copiou para ela.';

  @override
  String get crGoOn =>
      'Pode continuar usando o programa: a análise segue sozinha.';

  @override
  String get crCheckWhat =>
      'Confira a letra completa que o programa ouviu: cada frase numa linha, na ordem em que é cantada. Corrija o que precisar e faça as notas.';

  @override
  String get crChangeWhat =>
      'Mude a letra ou o idioma e faça as notas de novo. As correções à mão são mantidas onde ainda couberem.';

  @override
  String get crFull => 'Letra completa, como é cantada';

  @override
  String get crWritten => 'Letra colada por você';

  @override
  String get crMakeNotes => 'Fazer as notas';

  @override
  String crOtherLanguage(String language) {
    return 'A voz parece estar em outro idioma: $language. Confira o idioma da música.';
  }

  @override
  String get crEdit => 'Editar as notas';

  @override
  String get crFolder => 'Abrir a pasta';

  @override
  String crKept(String kept, String dropped) {
    return 'Análise refeita mantendo as notas corrigidas à mão: $kept. Notas novas que saíram porque encostavam nelas: $dropped.';
  }

  @override
  String crLyricsFrom(String song) {
    return 'Letra do LRCLIB: $song';
  }

  @override
  String get crUpToDate => 'Feita com os critérios de hoje';

  @override
  String get crOutdatedWhat => 'Feita com outros critérios. O que mudou:';

  @override
  String crWas(String name, String was, String now) {
    return '$name: era $was, agora $now';
  }

  @override
  String get crModelName => 'Modelo que separa a voz';

  @override
  String get crRules => 'Regras do programa: versão nova';

  @override
  String get crAgain => 'Refazer as notas';

  @override
  String get crSeparate => 'Separar a voz de novo';

  @override
  String get crAgainWhat =>
      'Refazer usa os critérios de hoje e mantém as notas corrigidas à mão.';

  @override
  String get critIntro =>
      'Os números que o programa usa para fazer as notas. Mudar aqui não mexe nas músicas prontas: elas aparecem como desatualizadas e só mudam se você refizer.';

  @override
  String get critReset => 'Voltar tudo ao padrão';

  @override
  String critUsual(String value) {
    return 'Padrão: $value';
  }

  @override
  String get critOn => 'ligado';

  @override
  String get critOff => 'desligado';

  @override
  String get edOpening => 'Abrindo o editor…';

  @override
  String get edSaved => 'Correções salvas';

  @override
  String get edUndo => 'Desfazer';

  @override
  String get edRedo => 'Refazer';

  @override
  String get edReset => 'Voltar às notas do programa';

  @override
  String get edResetWhat =>
      'Descarta todas as correções à mão desta música. A versão corrigida fica guardada na pasta .studio da música.';

  @override
  String get edHelp => 'Como usar o editor';

  @override
  String get edIntro =>
      'Clique numa nota para corrigir. Arraste-a para mudar a altura ou o lugar, e as pontas para mudar o começo e o fim. Dois cliques num espaço vazio criam uma nota.';

  @override
  String get edHelpText =>
      'Clique numa nota para escolher. Arraste a nota para mudar a altura ou o lugar; arraste as pontas para mudar o começo e o fim. Dois cliques num espaço vazio criam uma nota; um clique leva a agulha até ali.\n\nPara andar na música, segure Shift e arraste, ou use Shift com a roda do mouse. A barra de cima mostra a música inteira.\n\nBotão direito numa nota: apagar. No contorno pontilhado, que mostra onde estava a nota do programa: restaurar a original.\n\nMáscara, para repetir um trecho igual: arraste num espaço vazio em volta das notas, clique com o botão direito numa delas e copie. Depois clique com o botão direito na nota de destino e cole. A máscara é só um desenho até você clicar nela com o botão direito e aplicar.\n\n“~” no lugar da sílaba continua a sílaba anterior. As faixas amarelas são trechos para conferir; quando há opções de altura, elas aparecem embaixo ao escolher a nota. A área verde embaixo da letra é o volume da voz.';

  @override
  String get edLegendSure => 'curva: altura confiável';

  @override
  String get edLegendUnsure => 'curva: altura incerta';

  @override
  String get edLegendHand => 'nota corrigida à mão';

  @override
  String get edLegendGolden => 'nota dourada';

  @override
  String get edVibrato => 'vibrato';

  @override
  String get edSlideIn => 'entrada deslizando';

  @override
  String get edSlideOut => 'saída deslizando';

  @override
  String get edSlide => 'deslize entre notas';

  @override
  String get edMelisma => 'melisma';

  @override
  String get edSteady => 'patamar';

  @override
  String get edRamp => 'rampa';

  @override
  String get edOutside => 'consoante, ataque ou cauda';

  @override
  String get edNoPitch => 'sem afinação';

  @override
  String get edGap => 'falha na vogal';

  @override
  String get edBorrowed => 'altura emprestada';

  @override
  String edMelody(String name) {
    return 'melodia $name';
  }

  @override
  String edVoted(String n) {
    return 'notas pela votação: $n';
  }

  @override
  String get edPlay => 'Tocar';

  @override
  String edSpeed(String value) {
    return 'Velocidade $value';
  }

  @override
  String get edNextDoubt => 'Próximo ponto a conferir';

  @override
  String get edNoDoubts => 'Nenhum ponto a conferir nesta música.';

  @override
  String get edVoice => 'Voz';

  @override
  String get edNotes => 'Notas';

  @override
  String get edMusic => 'Instrumentos';

  @override
  String get edDoubts => 'A conferir';

  @override
  String get edRecognised => 'Reconhecido';

  @override
  String get edVolume => 'Volume da voz';

  @override
  String get edScale => 'Notas da escala';

  @override
  String edScaleOf(String key) {
    return 'Escala de $key';
  }

  @override
  String get edMajor => 'maior';

  @override
  String get edMinor => 'menor';

  @override
  String get edSyllable => 'Sílaba';

  @override
  String get edWordEnd => 'fim de palavra';

  @override
  String get edLineStart => 'começa frase';

  @override
  String get edNormal => 'Normal';

  @override
  String get edGolden => 'Dourada';

  @override
  String get edFreestyle => 'Livre';

  @override
  String get edRap => 'Rap';

  @override
  String get edHear => 'Ouvir a nota';

  @override
  String get edSemitoneDown => '− semitom';

  @override
  String get edSemitoneUp => '+ semitom';

  @override
  String get edOctaveDown => '− oitava';

  @override
  String get edOctaveUp => '+ oitava';

  @override
  String get edOptions => 'Altura em dúvida. Opções:';

  @override
  String get edOwn => 'A do programa';

  @override
  String edCheck(String why) {
    return 'Para conferir: $why.';
  }

  @override
  String get edGuessed => 'altura emprestada de outra nota';

  @override
  String get edPlacement => 'encaixe incerto da sílaba';

  @override
  String get edOctave => 'a oitava pode estar errada';

  @override
  String get edUnsure => 'pouca afinação neste trecho';

  @override
  String edGroup(String n) {
    return 'Notas na seleção: $n. Clique com o botão direito numa delas para copiar como máscara.';
  }

  @override
  String edMaskCopy(String n) {
    return 'Copiar como máscara ($n)';
  }

  @override
  String edMaskCopied(String n) {
    return 'Notas na máscara: $n. Clique com o botão direito na nota de destino para colar.';
  }

  @override
  String get edMaskPaste => 'Colar máscara aqui';

  @override
  String get edMaskPitches => 'Aplicar alturas';

  @override
  String get edMaskAll => 'Aplicar alturas e durações';

  @override
  String get edMaskKeep => 'Manter as alturas originais';

  @override
  String get edMaskFollow => 'Acompanhar a altura do destino';

  @override
  String get edMaskRemove => 'Tirar a máscara';

  @override
  String edMaskApplied(String n) {
    return 'Máscara aplicada. Notas: $n.';
  }

  @override
  String get edRestore => 'Restaurar a original do programa';

  @override
  String get edTooShort => 'Nota curta demais para dividir.';

  @override
  String get edIsLast => 'Esta é a última nota.';

  @override
  String get edIsFirst => 'Esta é a primeira nota.';

  @override
  String get edNextPhrase =>
      'A próxima nota começa outra frase. Desmarque “começa frase” nela antes.';

  @override
  String get edThisPhrase =>
      'Esta nota começa outra frase. Desmarque “começa frase” nela antes.';

  @override
  String get edNeedsOne => 'A música precisa de pelo menos uma nota.';

  @override
  String get edNoRoom => 'Não há espaço livre aqui para uma nota.';

  @override
  String get edSplit => 'dividir';

  @override
  String get edKeyPlay => 'tocar';

  @override
  String get edKeyPhrase => 'frase';

  @override
  String get edKeyNote => 'nota';

  @override
  String get edKeyPitch => 'altura';

  @override
  String get edKeyPrevious => 'juntar antes';

  @override
  String get edKeyNext => 'juntar depois';

  @override
  String get edKeyDoubt => 'conferir';

  @override
  String get edKeyHear => 'ouvir';

  @override
  String get errCreateText => 'Faltam dados da música';

  @override
  String get errCreateTextDo => 'Preencha o título, o artista e a letra.';

  @override
  String get errCreateAudio => 'Falta o áudio';

  @override
  String get errCreateAudioDo =>
      'Cole o link do YouTube ou escolha um arquivo de áudio.';

  @override
  String get errNotAVideo => 'Link não reconhecido';

  @override
  String get errNotAVideoDo => 'Use o link de um vídeo do YouTube.';

  @override
  String get errLanguage => 'Não reconheci o idioma';

  @override
  String get errLanguageDo => 'Escolha português ou inglês e tente de novo.';

  @override
  String get errNoNotes => 'Nenhuma nota encontrada';

  @override
  String get errNoNotesDo =>
      'Confira se a letra é a desta gravação e se há voz cantada no áudio.';

  @override
  String get errBadNotes => 'As notas não podem ser salvas assim';

  @override
  String errBadNotesDo(String detail) {
    return 'Desfaça a última mudança e tente de novo. ($detail)';
  }

  @override
  String get errSongBusy => 'O programa já está trabalhando numa música';

  @override
  String get errSongBusyDo => 'Espere terminar, ou pare, e tente de novo.';

  @override
  String get errAnalysis => 'A análise falhou';

  @override
  String errAnalysisDo(String detail) {
    return 'Tente de novo. ($detail)';
  }

  @override
  String get critOrder =>
      'Ordem da letra\nhear_level|Volume mínimo da voz|x típico|Abaixo disto é silêncio, para cortar a gravação em trechos\nhear_pause|Pausa que separa trechos|s|\nhear_min|Trecho mínimo|s|Trechos de voz mais curtos são ignorados\nhear_join|Juntar trechos próximos|s|Separados por menos que isto viram um só\nhear_max|Trecho máximo|s|A transcrição ouve até 30 s por vez\nhear_cut|Onde cortar um trecho longo||No ponto mais baixo depois desta fração do máximo\nhear_pad|Folga em cada trecho|s|\norder_jump|Preço de sair da ordem|palavras|De pular para outra linha em vez de seguir a escrita\norder_extra|Preço de palavra ouvida fora da letra|palavras|\norder_miss|Preço de palavra da letra não ouvida|palavras|\norder_unlike|Rigor na comparação de palavras||Maior = mais rígido';

  @override
  String get critSyllables =>
      'Sílabas\nsyl_moby|Inglês: dicionário Moby||Divide como dicionário de pronúncia (a-lone)\nsyl_plural|Inglês: plural pelo Moby||Palavra que só existe sem o s final divide como a base (a-toms)\nsyl_cmu|Inglês: contagem do CMUdict||Corrige a hifenização pela pronúncia (wan-ted)\nsyl_suffix|Inglês: es, ed, e no fim juntam||O pedaço final sem som de vogal gruda na sílaba anterior\nsyl_left|Mínimo no começo da palavra|letras|Na hifenização\nsyl_right|Mínimo no fim da palavra|letras|Na hifenização';

  @override
  String get critAlign =>
      'Encaixe\nalign_filler|Preço da voz fora da letra||Maior = resiste mais a deixar voz sem letra (gritos, coro)\nalign_loud|Volume para normalizar|x pico|\nalign_chunk|Pedaço de áudio por vez|s|Maior usa mais memória da placa de vídeo\nalign_pad|Sobra em cada pedaço|s|';

  @override
  String get critPitch =>
      'Volume e detectores\nvoice_level|Volume mínimo da voz|x típico|Abaixo disto é silêncio\nlevel_window|Janela do volume|amostras|A 16 kHz\nlevel_typical|Volume típico (percentil)|%|\nyin_threshold|Limiar do YIN||Segundo detector. Maior = mais cobertura e mais erro de oitava\nyin_window|Janela do YIN|amostras|A 16 kHz';

  @override
  String get critEdges =>
      'Começo e fim\nonset|Adiantar a nota|s|Negativo adianta: a rede marca a letra um pouco depois de a voz começar\ncoda_keep|Consoante final afinada conta||m, n, l cantados entram na altura\ncoda_tone|Tom depois da consoante final||Fração mínima com tom confiável\ncoda_min|Vogal mínima antes da consoante final|s|\nquiet_len|Silêncio que fecha a nota|s|\nquiet_rel|Silêncio relativo|x pico|Volume abaixo desta fração do pico da sílaba também é silêncio\nquiet_after|Vogal mínima antes do silêncio|s|\ndip_db|Volta mais baixa depois de um vale|dB|Voz que volta este tanto mais baixa é voz de fundo. 0 = desligado\ndip_rel|Fundo do vale|x pico|\ndip_window|Janela depois do vale|s|';

  @override
  String get critHeight =>
      'Altura\nconf|Certeza mínima do detector||Só pontos com esta certeza entram na altura\nsmooth|Suavização da curva|quadros|Mediana, em quadros de 10 ms\nattack|Ataque ignorado|s|Começo da vogal que não entra na altura\nattack_min|Vogal mínima para ignorar o ataque|s|\nmin_voiced|Afinação mínima na sílaba|s|Com menos tom que isto ela fica sem afinação\nquantile|Quantil da altura||A altura da nota é este quantil dos pontos (0,5 = mediana)\nsnap|Preferência pela escala da música|semitom|Preço de uma nota fora da escala. 0 = sem preferência\nfuse|Fusão dos detectores||A nossa nota, a do SwiftF0 e a do YIN disputam em cada pedaço';

  @override
  String get critSplit =>
      'Dividir e juntar\nsplit_cost|Preço por nota extra||Maior = menos divisões\nmin_piece|Duração mínima de cada pedaço|s|\nmin_diff|Diferença mínima entre pedaços|semitom|Vizinhos mais próximos que isto viram um só\nflat|Balanço máximo de um patamar|semitom|O que balança mais é rampa e junta com um vizinho\nmax_join|Salto que nunca junta|semitom|';

  @override
  String get critVibrato =>
      'Vibrato\nvibrato|Reconhecer vibrato||Oscilação rápida em volta de uma média vira a média\nvib_min_hz|Frequência mínima|Hz|\nvib_max_hz|Frequência máxima|Hz|\nvib_window|Janela de análise|s|\nvib_cycles|Oscilações mínimas|ciclos|\nvib_share|Parte da oscilação na faixa||Fração da energia entre as duas frequências\nvib_min|Amplitude mínima|semitom|Abaixo disto é ruído do detector\nvib_max|Amplitude máxima|semitom|Acima disto é trinado ou troca de nota';

  @override
  String get critRepeats =>
      'Linhas repetidas\nrep_vote|Votação entre linhas com a mesma melodia||A maioria corrige a nota que destoa\nrep_match|Contorno igual||Fração na mesma nota para duas linhas serem gêmeas\nrep_cover|Contorno com nota nas duas||Fração mínima do tempo\nrep_len|Durações parecidas||Razão mínima entre as durações das duas linhas\nrep_votes|Votos mínimos||Contando a própria linha';

  @override
  String get critSlides =>
      'Deslizes e melisma\nslide_end|Ignorar a saída||A voz que cai ou sobe no fim da nota não entra na altura\nslide_rate|Velocidade mínima do deslize|semitons/s|\nslide_min|Tamanho mínimo do deslize|semitom|\nslide_max|Duração máxima do deslize|s|\nslide_edge|Borda da nota|s|Deslize a menos disto da ponta é entrada ou saída\nmel_len|Melisma: duração mínima|s|Só aparece no editor; não muda as notas\nmel_range|Melisma: faixa mínima de altura|semitons|';

  @override
  String get critFill =>
      'Sem afinação\nfill_second|Usar o segundo detector (YIN)||\nfill_conf|Certeza mínima do YIN||\nfill_level|Volume mínimo para o YIN|x mínimo|Fração do volume mínimo da voz\nfill_min|Tom mínimo do YIN na sílaba|s|\nfill_spread|Espalhamento máximo do YIN|semitom|Entre os quartis da altura\nfill_repeat|Copiar de outra repetição da linha||Antes de copiar das vizinhas';

  @override
  String get critOctave =>
      'Oitava\noct_pair|Vizinhas parecidas|semitom|As duas precisam estar a menos disto uma da outra\noct_tol|Tolerância depois de mudar a oitava|semitom|\noct_far|Distância para suspeitar de oitava|semitom|';

  @override
  String get critFile =>
      'Arquivo\nbpm|BPM do arquivo||Resolução do tempo: cada batida vale 15/BPM s (400 = 37,5 ms)';

  @override
  String get critReview =>
      'Pontos a conferir\nrev_conf|Pouca afinação na sílaba||Certeza abaixo disto vira ponto a conferir\nrev_align|Encaixe incerto||Confiança do encaixe abaixo disto vira ponto a conferir\nrev_bonus|Folga na confiança do encaixe||Somada a ela no cálculo da certeza\nrev_apart|Diferença da outra repetição|semitom|Só oferece opções se a nota diferir mais que isto\nrev_min|Sílaba mínima para ter opções|s|\nrev_low|Opção baixa (percentil)|%|\nrev_high|Opção alta (percentil)|%|\nrev_points|Pontos mínimos para uma opção|quadros|';

  @override
  String get edKeyDelete => 'apagar';

  @override
  String get edKeyUndo => 'desfazer';

  @override
  String get edKeyRedo => 'refazer';
}
