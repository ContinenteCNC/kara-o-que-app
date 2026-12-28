// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class TextsNl extends Texts {
  TextsNl([String locale = 'nl']) : super(locale);

  @override
  String get sectionLibrary => 'Nummers';

  @override
  String get sectionRecordings => 'Opnames';

  @override
  String get sectionScores => 'Scores';

  @override
  String get sectionSettings => 'Instellingen';

  @override
  String get currentSinger => 'Huidige gebruiker';

  @override
  String removedOld(String count) {
    return 'Om binnen de limiet te blijven, heb ik de oudste opnames verwijderd: $count.';
  }

  @override
  String get sessionSaved => 'Sessie opgeslagen.';

  @override
  String get space => 'Spatie';

  @override
  String get keyChoose => 'kiezen';

  @override
  String get keySinger => 'gebruiker';

  @override
  String get keyListen => 'luisteren';

  @override
  String get keyListenRecording => 'opname beluisteren';

  @override
  String get keyDelete => 'verwijderen';

  @override
  String get keyRemove => 'weghalen';

  @override
  String get keyBack => 'terug';

  @override
  String get keyRecords => 'records';

  @override
  String get keyHistory => 'geschiedenis';

  @override
  String get keyPause => 'pauze';

  @override
  String get keyLine => 'regel';

  @override
  String get keyYourVoice => 'jouw stem';

  @override
  String get keyMusic => 'muziek';

  @override
  String get keyOriginal => 'originele stem';

  @override
  String get keyEffects => 'effecten';

  @override
  String get keyAdjust => 'instellen';

  @override
  String get keyExport => 'exporteren';

  @override
  String get keyCategory => 'categorie';

  @override
  String get keyCategories => 'categorieën';

  @override
  String get keySetting => 'instelling';

  @override
  String get keySettings => 'instellingen';

  @override
  String get keyCalibrate => 'kalibreren';

  @override
  String get keyNextField => 'volgend veld';

  @override
  String get keyRecord => 'opnemen';

  @override
  String get keyContinue => 'doorgaan';

  @override
  String get keySing => 'zingen';

  @override
  String get keyTone => 'toonsoort';

  @override
  String get keySpeed => 'tempo';

  @override
  String get keyChangeSong => 'ander nummer';

  @override
  String get keyOpen => 'openen';

  @override
  String get keySearch => 'zoeken';

  @override
  String get keySave => 'opslaan';

  @override
  String get keySaveOff => 'buiten het scorebord opslaan';

  @override
  String get keyDiscard => 'weggooien';

  @override
  String get keySingAgain => 'opnieuw zingen';

  @override
  String get keyToLibrary => 'terug naar de nummers';

  @override
  String get keySaveAndBack => 'opslaan en terug';

  @override
  String get keyLouder => 'harder';

  @override
  String get keyStop => 'stoppen';

  @override
  String get keyChooseSinger => 'gebruiker kiezen';

  @override
  String get keyNewSinger => 'nieuwe gebruiker';

  @override
  String get music => 'Muziek';

  @override
  String get originalVoice => 'Originele stem';

  @override
  String get yourVoice => 'Jouw stem';

  @override
  String get muted => 'gedempt';

  @override
  String get pause => 'Pauze';

  @override
  String get goOn => 'Doorgaan';

  @override
  String get cancel => 'Annuleren';

  @override
  String get back => 'Terug';

  @override
  String get close => 'Sluiten';

  @override
  String get tryAgain => 'Opnieuw proberen';

  @override
  String get delete => 'Verwijderen';

  @override
  String get remove => 'Weghalen';

  @override
  String get change => 'Wijzigen';

  @override
  String get choose => 'Kiezen';

  @override
  String get start => 'Beginnen';

  @override
  String get repeat => 'Herhalen';

  @override
  String get everyone => 'Iedereen';

  @override
  String singerPicked(String name, String count) {
    return 'Gebruiker: $name ($count)';
  }

  @override
  String get singerSearch => 'Gebruiker zoeken';

  @override
  String get singerNotFound => 'Geen gebruiker met die naam';

  @override
  String get singersAway => 'Niet meer in Gebruikers';

  @override
  String get keySingerList => 'gebruikerslijst';

  @override
  String get noSinger => 'Zonder gebruiker';

  @override
  String toneShort(String tone) {
    return 'toonsoort $tone';
  }

  @override
  String get audioIsBack =>
      'Het geluid is terug. Druk op Spatie om door te gaan.';

  @override
  String get micLevel => 'Microfoonniveau';

  @override
  String get step1 => 'Wie zingt';

  @override
  String get step2 => 'Nummer';

  @override
  String get step3 => 'Voor het zingen';

  @override
  String get errUnknown => 'Er ging iets mis';

  @override
  String get errNoMic => 'Geen microfoon gevonden';

  @override
  String get errNoMicDo => 'Sluit een microfoon aan en probeer het opnieuw.';

  @override
  String get errNoOutput => 'Geen geluidsuitgang gevonden';

  @override
  String get errNoOutputDo =>
      'Sluit een koptelefoon of luidsprekers aan en probeer het opnieuw.';

  @override
  String get errAudio => 'De microfoon of de geluidsuitgang ging niet open';

  @override
  String errAudioDo(String detail) {
    return 'Sluit andere programma\'s die het geluid misschien gebruiken en probeer het opnieuw. ($detail)';
  }

  @override
  String get errSong => 'Het bestand van dit nummer kon niet gelezen worden';

  @override
  String get errSongDo =>
      'De .txt gaat niet open of is niet in UltraStar-formaat.';

  @override
  String errSongLine(String line) {
    return 'Er zit een fout op regel $line van de .txt.';
  }

  @override
  String get errMusicMissing =>
      'Het geluid van dit nummer staat niet in de map';

  @override
  String get errMusicMissingDo =>
      'De .txt wijst naar een bestand dat er niet naast staat.';

  @override
  String get errMusic => 'Het geluid van dit nummer kon niet geopend worden';

  @override
  String errMusicDo(String detail) {
    return 'Het bestand is misschien beschadigd of in een onbekend formaat. ($detail)';
  }

  @override
  String get errName => 'De naam ontbreekt';

  @override
  String get errNameDo => 'Typ een naam voor de gebruiker.';

  @override
  String get errNewer => 'Je gegevens komen uit een nieuwere versie';

  @override
  String get errNewerDo => 'Werk Kara-o-que? bij om ze te openen.';

  @override
  String get errStorage =>
      'De gegevens konden niet opgeslagen of gelezen worden';

  @override
  String errStorageDo(String detail) {
    return 'Controleer de vrije schijfruimte. ($detail)';
  }

  @override
  String get errTool => 'Voor een andere toonsoort is UVR nodig';

  @override
  String get errToolDo =>
      'Installeer Ultimate Vocal Remover op deze computer, of zing in de originele toonsoort.';

  @override
  String get errTone => 'De toonsoort kon niet veranderd worden';

  @override
  String errToneDo(String detail) {
    return 'Zing in de originele toonsoort of probeer het opnieuw. ($detail)';
  }

  @override
  String get errCancelled => 'Geannuleerd';

  @override
  String get errCancelledDo => 'Er is niets veranderd.';

  @override
  String get errVoice => 'Het bestand van de opname ontbreekt';

  @override
  String get errVoiceDo =>
      'De opgenomen stem staat niet meer in de map. De score blijft in de geschiedenis.';

  @override
  String get errExport => 'Exporteren mislukt';

  @override
  String errExportDo(String detail) {
    return 'Controleer de vrije ruimte en de exportmap. ($detail)';
  }

  @override
  String get errNotHeard => 'De microfoon hoorde de geluiden niet';

  @override
  String get errNotHeardDo =>
      'Houd de koptelefoon tegen de microfoon, zet het volume hoger en probeer het opnieuw.';

  @override
  String get songRecord => 'Record van het nummer';

  @override
  String get goldenNotes => 'Gouden noten';

  @override
  String get openingSong => 'Nummer wordt geopend…';

  @override
  String get recordMyVoice => 'Mijn stem opnemen';

  @override
  String recordLimit(String mb, String count) {
    return 'De limiet is $mb MB: bij het opslaan verwijder ik de oudste opnames ($count).';
  }

  @override
  String get recordHint =>
      'Bewaart je stem, zonder de muziek, om later te beluisteren.';

  @override
  String get volumes => 'VOLUMES';

  @override
  String get guideHint => 'Een zachte gids op de achtergrond';

  @override
  String get noVocal => 'Dit nummer heeft geen losse stem';

  @override
  String get deviceFallback =>
      'Het apparaat uit de instellingen is niet aangesloten; ik gebruik de Windows-standaard.';

  @override
  String get changeSong => 'Ander nummer';

  @override
  String get sing => 'Zingen';

  @override
  String get tone => 'Toonsoort';

  @override
  String get toneOriginal => 'Origineel';

  @override
  String toneValue(String tone) {
    return '$tone halve tonen';
  }

  @override
  String toneValueOne(String tone) {
    return '$tone halve toon';
  }

  @override
  String get toneHint =>
      'Lager of hoger; anders dan het origineel blijft de score alleen in de geschiedenis';

  @override
  String get toneSlow =>
      'De eerste keer in deze toonsoort duurt het voorbereiden ongeveer een minuut';

  @override
  String get toneNoTool => 'Vereist geïnstalleerde Ultimate Vocal Remover';

  @override
  String preparingTone(String tone) {
    return 'Nummer wordt voorbereid in toonsoort $tone…';
  }

  @override
  String get speed => 'Tempo';

  @override
  String get speedOriginal => 'Origineel';

  @override
  String speedValue(String percent) {
    return '$percent%';
  }

  @override
  String get speedHint =>
      'Langzamer of sneller; anders dan het origineel blijft de score alleen in de geschiedenis';

  @override
  String get speedSlow =>
      'De eerste keer in dit tempo duurt het voorbereiden ongeveer een minuut';

  @override
  String speedShort(String percent) {
    return 'tempo $percent%';
  }

  @override
  String preparingSpeed(String percent) {
    return 'Nummer wordt voorbereid op $percent% tempo…';
  }

  @override
  String preparingBoth(String tone, String percent) {
    return 'Nummer wordt voorbereid in toonsoort $tone op $percent% tempo…';
  }

  @override
  String get changedOffBoard =>
      'Toonsoort of tempo gewijzigd: alleen in de geschiedenis, buiten het scorebord';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterReady => 'Klaar';

  @override
  String get filterDuets => 'Duetten';

  @override
  String get filterNever => 'Nooit gezongen';

  @override
  String get filterRecord => 'Met record';

  @override
  String get songBroken =>
      'De .txt van dit nummer heeft een fout en gaat niet open.';

  @override
  String get songNoAudio => 'Het geluid van dit nummer staat niet in zijn map.';

  @override
  String get searchingSongs => 'Nummers zoeken…';

  @override
  String get searchHint => 'Zoek op titel, artiest of tekst (Ctrl+F)';

  @override
  String get noSongs => 'Nog geen nummers';

  @override
  String noSongsDetail(String folders) {
    return 'Zet UltraStar-nummers (.txt en geluid) in:\n$folders';
  }

  @override
  String get searchAgain => 'Opnieuw zoeken';

  @override
  String get nothingFound => 'Geen nummers gevonden';

  @override
  String get colSong => 'NUMMER';

  @override
  String get colLength => 'DUUR';

  @override
  String get colRecord => 'RECORD';

  @override
  String get colState => 'STATUS';

  @override
  String get stateReady => 'Klaar';

  @override
  String get stateNoSplit => 'Zonder losse stem';

  @override
  String get stateNoAudio => 'Zonder geluid';

  @override
  String get stateBroken => 'Fout in de .txt';

  @override
  String duetBy(String artist) {
    return '$artist · duet';
  }

  @override
  String get incompleteSong => 'Onvolledig nummer';

  @override
  String jumped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Je hebt $n keer overgeslagen',
      one: 'Je hebt een stuk overgeslagen',
    );
    return '$_temp0';
  }

  @override
  String get practice => 'Oefening';

  @override
  String newRecord(String name) {
    return 'Nieuw record: $name';
  }

  @override
  String get completeSong => 'Hele nummer';

  @override
  String aboveRecord(String difference, String best) {
    return '+$difference boven het vorige record ($best)';
  }

  @override
  String belowRecord(String difference, String best) {
    return '$difference onder je record ($best)';
  }

  @override
  String get notesInTune => 'Zuivere noten';

  @override
  String get golden => 'Gouden';

  @override
  String get partSung => 'Gezongen deel';

  @override
  String get toLibrary => 'Terug naar de nummers';

  @override
  String get saveOn => 'Op het scorebord opslaan';

  @override
  String get save => 'Opslaan';

  @override
  String get saveOff => 'Buiten het scorebord opslaan';

  @override
  String get discard => 'Weggooien';

  @override
  String get singAgain => 'Opnieuw zingen';

  @override
  String get saving => 'Opslaan…';

  @override
  String get savedBoth => 'Score en opname opgeslagen.';

  @override
  String get savedScore => 'Score opgeslagen.';

  @override
  String get saveBothHint =>
      'Opslaan bewaart de score en de opname van je stem.';

  @override
  String get saveScoreHint =>
      'Deze keer is niet opgenomen; opslaan bewaart de score.';

  @override
  String get none => 'Geen';

  @override
  String ofTotal(String part, String total) {
    return '$part van $total';
  }

  @override
  String get noGolden => 'Dit nummer heeft er geen';

  @override
  String ofYourPoints(String points) {
    return '$points van je punten';
  }

  @override
  String get averageTuning => 'Gemiddelde zuiverheid';

  @override
  String get noNoteInTune => 'Geen zuivere noot';

  @override
  String get wellCentered => 'Mooi in het midden';

  @override
  String get nearCenter => 'Dicht bij het midden';

  @override
  String get onTheEdge => 'Aan de rand van de noten';

  @override
  String get bestLine => 'Beste regel';

  @override
  String get noneYet => 'Nog geen';

  @override
  String get length => 'Duur';

  @override
  String get wholeSong => 'Hele nummer';

  @override
  String get stoppedEarly => 'Gestopt voor het einde';

  @override
  String get songScores => 'SCORES VAN DIT NUMMER';

  @override
  String get nobodyYet => 'Niemand heeft dit nummer nog helemaal gezongen.';

  @override
  String get pointsCaps => 'PUNTEN';

  @override
  String get recordingNow => 'opname loopt';

  @override
  String get recordingFailed => 'opname mislukt';

  @override
  String goldenCount(String hit, String total) {
    return 'Gouden $hit / $total';
  }

  @override
  String get perfect => 'Perfect!';

  @override
  String get great => 'Heel goed!';

  @override
  String get good => 'Goed!';

  @override
  String get almost => 'Bijna!';

  @override
  String get enterShowsResult => 'Enter toont het resultaat';

  @override
  String get audioOff => 'Het geluid is losgekoppeld';

  @override
  String get paused => 'Gepauzeerd';

  @override
  String get audioOffDetail =>
      'De microfoon of de geluidsuitgang is losgekoppeld. Sluit hem opnieuw aan: het nummer gaat verder vanaf het begin van de regel.';

  @override
  String get stopDetail =>
      'Een halverwege gestopt nummer blijft in de geschiedenis, maar telt niet als record.';

  @override
  String get nothingSung => 'Je hebt nog niets gezongen.';

  @override
  String get discardAndLeave => 'Weggooien en verlaten';

  @override
  String get leave => 'Verlaten';

  @override
  String get saveAndLeave => 'Opslaan en verlaten';

  @override
  String get restart => 'Opnieuw beginnen';

  @override
  String get whoSings => 'Wie zingt er?';

  @override
  String toSing(String title, String artist) {
    return 'Om $title van $artist te zingen.';
  }

  @override
  String sessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessies',
      one: '1 sessie',
      zero: 'Nooit gezongen',
    );
    return '$_temp0';
  }

  @override
  String sessionsAndRecord(String sessions, String record) {
    return '$sessions · record $record';
  }

  @override
  String get newSinger => 'Nieuwe gebruiker';

  @override
  String get newUserAccount =>
      'Iedereen zingt met een eigen account: de scores worden daarbij bewaard en kunnen naar de wereldranglijst. Daar staat alleen de gebruikersnaam, nooit het e-mailadres.';

  @override
  String get newUserMany =>
      'Anders dan in de meeste programma’s kunnen hier meerdere mensen tegelijk ingelogd blijven, ieder in een eigen account. Iedereen logt één keer in; daarna kies je voor het zingen gewoon je kaart, zonder iemand uit te loggen.';

  @override
  String get guest => 'Gast';

  @override
  String get guestHint => 'Zonder account · alleen in de geschiedenis';

  @override
  String get guestOffBoard =>
      'Gast: de score blijft alleen in de geschiedenis, buiten elke ranglijst';

  @override
  String get country => 'Land';

  @override
  String get countryHint => 'De vlag staat naast je naam in de wereldranglijst';

  @override
  String get countrySearch => 'Land zoeken';

  @override
  String get countryNone => 'Geen land';

  @override
  String accountTitle(String name) {
    return 'Account $name';
  }

  @override
  String get accountHint =>
      'Gebruikersnaam, e-mail, wachtwoord, land of het account verwijderen';

  @override
  String get accountEdit => 'Account bewerken';

  @override
  String get accountUsername => 'Gebruikersnaam wijzigen';

  @override
  String accountUsernameDone(String name) {
    return 'Je bent nu $name in de wereldranglijst, ook bij oude scores.';
  }

  @override
  String get accountEmail => 'E-mail wijzigen';

  @override
  String accountEmailIntro(String email) {
    return 'Nu: $email. We sturen een link naar het nieuwe e-mailadres (en een naar het huidige); de wijziging geldt pas na bevestiging.';
  }

  @override
  String get accountNewEmail => 'Nieuw e-mailadres';

  @override
  String get accountEmailSend => 'Link sturen';

  @override
  String accountEmailSent(String email) {
    return 'Link gestuurd naar $email. Tot je bevestigt, blijft het account op het huidige e-mailadres.';
  }

  @override
  String get accountPassword => 'Wachtwoord wijzigen';

  @override
  String get accountCurrentPassword => 'Huidig wachtwoord';

  @override
  String get accountNewPassword => 'Nieuw wachtwoord';

  @override
  String get accountPasswordDone => 'Wachtwoord gewijzigd.';

  @override
  String get accountSamePassword =>
      'Het nieuwe wachtwoord is hetzelfde als het huidige.';

  @override
  String get accountDelete => 'Account verwijderen';

  @override
  String get accountDeleteHint =>
      'Verwijdert het account en al je scores uit de wereldranglijst. Kan niet ongedaan worden';

  @override
  String get accountDeleteGo => 'Verwijderen';

  @override
  String accountDeleteAsk(String name) {
    return 'Account $name verwijderen?';
  }

  @override
  String get accountDeleteDetail =>
      'Het account, de gebruikersnaam en alle scores en stemmen die naar de wereldranglijst zijn gestuurd, worden voorgoed verwijderd. Op deze computer blijft de gebruiker, met geschiedenis en opnames, maar zonder account.';

  @override
  String get accountDeletePassword => 'Typ het wachtwoord om te bevestigen.';

  @override
  String get accountDeleted =>
      'Account verwijderd. De gebruiker blijft op deze computer, zonder account.';

  @override
  String get forgotPassword => 'Wachtwoord vergeten';

  @override
  String get forgotIntro =>
      'Typ het e-mailadres van het account. We sturen een code zodat je hier meteen een nieuw wachtwoord kunt maken.';

  @override
  String get forgotSend => 'Code sturen';

  @override
  String forgotSent(String email) {
    return 'Als $email een account heeft, komt de code zo binnen (kijk ook bij spam). Typ de code en het nieuwe wachtwoord.';
  }

  @override
  String get forgotCode => 'Code uit de e-mail';

  @override
  String get forgotResend => 'Opnieuw sturen';

  @override
  String get forgotWrongCode =>
      'Verkeerde of verlopen code. Controleer hem of vraag een nieuwe.';

  @override
  String get forgotDone =>
      'Wachtwoord gewijzigd. Log in met het nieuwe wachtwoord.';

  @override
  String get support => 'Het project steunen';

  @override
  String get supportHint =>
      'Kara-o-que? is gratis. Wil je helpen, dan opent dit de Ko-fi-pagina in de browser';

  @override
  String get name => 'Naam';

  @override
  String get register => 'Toevoegen';

  @override
  String get noRecordings => 'Nog geen opnames';

  @override
  String get noRecordingsDetail =>
      'Zet “Mijn stem opnemen” aan voordat je zingt.';

  @override
  String get deleteRecording => 'De opname verwijderen?';

  @override
  String deleteRecordingDetail(String title, String when) {
    return '$title, $when. Het bestand is voorgoed weg; de score blijft in de geschiedenis.';
  }

  @override
  String sungFor(String time) {
    return '$time gezongen';
  }

  @override
  String get lostSong => 'Nummer ontbreekt';

  @override
  String get lostTip =>
      'Het nummer staat niet meer op deze computer. Open de opname om het terug te halen of alleen de stem te horen.';

  @override
  String get lostUnknown =>
      'Het programma weet niet uit welke USDB-versie dit nummer komt en kan het dus niet downloaden. Je kunt alleen de stem beluisteren.';

  @override
  String get cantOpen => 'Kan niet openen';

  @override
  String get openingRecording => 'Opname wordt geopend…';

  @override
  String get escGoesBack => 'Esc gaat terug naar de lijst';

  @override
  String get effectsOn => 'Effecten aan';

  @override
  String get effectsOff => 'Effecten uit';

  @override
  String gainNow(String db) {
    return 'Volume van de opgenomen stem: $db dB';
  }

  @override
  String songGainNow(String db) {
    return 'Alleen dit nummer: $db dB';
  }

  @override
  String get outputLost =>
      'De geluidsuitgang is losgekoppeld. Sluit hem opnieuw aan om door te gaan.';

  @override
  String get musicChanged =>
      'Het geluid van het nummer is na de opname veranderd: de stem kan verschoven zijn.';

  @override
  String get voiceEffects => 'Stemeffecten';

  @override
  String get voiceEffectsHint =>
      'Gelden bij luisteren en exporteren. Het opgenomen bestand verandert niet.';

  @override
  String get voiceGain => 'Volume van de opgenomen stem';

  @override
  String get voiceGainHint => 'Voor alle opnames';

  @override
  String get songGain => 'Volume alleen voor dit nummer';

  @override
  String get songGainHint =>
      'Komt bij het algemene volume, voor deze gebruiker';

  @override
  String get reverb => 'Galm';

  @override
  String get reverbHint => 'De echo van een ruimte';

  @override
  String get room => 'Ruimte';

  @override
  String get roomSmall => 'Kleine kamer';

  @override
  String get roomStage => 'Podium';

  @override
  String get roomChurch => 'Kerk';

  @override
  String get compression => 'Compressie';

  @override
  String get compressionHint =>
      'Brengt zachte en harde stukken dichter bij elkaar';

  @override
  String get low => 'Lage tonen';

  @override
  String get mid => 'Middentonen';

  @override
  String get high => 'Hoge tonen';

  @override
  String get lowCut => 'Laag gerommel wegsnijden';

  @override
  String get lowCutHint => 'Haalt stoten en trillingen van de microfoon weg';

  @override
  String get export => 'Exporteren';

  @override
  String get exported => 'Geëxporteerd';

  @override
  String get exportWhat => 'Wat exporteren';

  @override
  String get exportFormat => 'Formaat';

  @override
  String get voiceAndMusic => 'Stem en muziek';

  @override
  String get voiceOnly => 'Alleen stem';

  @override
  String get fileVoiceAndMusic => 'stem en muziek';

  @override
  String get fileVoiceOnly => 'alleen stem';

  @override
  String get exportHint =>
      'Komt eruit zoals het nu klinkt, met de huidige volumes en effecten.';

  @override
  String get video => 'Video';

  @override
  String get fileVideo => 'video';

  @override
  String get videoFps => 'Beelden per seconde';

  @override
  String get videoFpsHint =>
      '30: kleiner bestand, eerder klaar; 60: vloeiendere beweging';

  @override
  String get videoHint =>
      'De curve, de tekst en de score, met de huidige volumes en effecten. Duurt een paar minuten.';

  @override
  String get errVideoTool => 'Voor het exporteren van video is UVR nodig';

  @override
  String get errVideoToolDo =>
      'Het programma dat de MP4 maakt, hoort bij Ultimate Vocal Remover. Installeer UVR 6 op deze computer.';

  @override
  String timeLeft(String time) {
    return 'nog $time';
  }

  @override
  String get showInFolder => 'In de map tonen';

  @override
  String get records => 'Records';

  @override
  String get history => 'Geschiedenis';

  @override
  String get noRecords => 'Nog geen records';

  @override
  String get noRecordsDetail =>
      'Zing een heel nummer om op het scorebord te komen.';

  @override
  String get noSessions => 'Nog geen sessies';

  @override
  String get noSessionsDetail =>
      'Elke keer dat je zingt en opslaat, verschijnt hier.';

  @override
  String get recordingWasDeleted => 'De opname van deze sessie is verwijderd.';

  @override
  String get sessionNotRecorded => 'Deze sessie is niet opgenomen.';

  @override
  String get incomplete => 'Onvolledig';

  @override
  String get offScores => 'Buiten het scorebord';

  @override
  String get oldCount => 'Oude berekening';

  @override
  String get hasRecording => 'Met opname';

  @override
  String get catAudio => 'Geluid';

  @override
  String get catMicrophone => 'Microfoon en detectie';

  @override
  String get catVoice => 'Stem en effecten';

  @override
  String get catVolumes => 'Startvolumes';

  @override
  String get catRecordings => 'Opnames';

  @override
  String get catSongs => 'Nummers en scheiding';

  @override
  String get catLook => 'Uiterlijk en taal';

  @override
  String get catSingers => 'Gebruikers';

  @override
  String get noSingers => 'Nog geen gebruikers';

  @override
  String get microphone => 'Microfoon';

  @override
  String get output => 'Geluidsuitgang';

  @override
  String get systemDefault => 'Windows-standaard';

  @override
  String get deviceOff =>
      'Nu niet aangesloten; ik gebruik de Windows-standaard';

  @override
  String get delay => 'Vertragingscompensatie';

  @override
  String get delayHint =>
      'Tijd van het uitgaande geluid tot je stem terugkomt. Meet het met “Geluid kalibreren”.';

  @override
  String delayMeasured(String when) {
    return 'Gemeten op $when';
  }

  @override
  String get calibrate => 'Geluid kalibreren';

  @override
  String get calibrateHint =>
      'Meet de vertraging met de koptelefoon tegen de microfoon';

  @override
  String get calibrateSteps =>
      'Houd één kant van de koptelefoon tegen de microfoon en laat het Windows-volume op een normaal niveau. Ik speel 14 seconden korte geluiden. Blijf stil.';

  @override
  String get calibrating => 'Meten. Blijf stil en beweeg de koptelefoon niet.';

  @override
  String calibrated(String heard, String played) {
    return 'De microfoon hoorde $heard van de $played geluiden, en de vertraging was stabiel.';
  }

  @override
  String calibrationShaky(String heard, String played) {
    return 'De microfoon hoorde $heard van de $played geluiden, maar de vertraging varieerde. Houd de koptelefoon dichterbij en herhaal.';
  }

  @override
  String get useThis => 'Deze waarde gebruiken';

  @override
  String get sameVolume => 'Hetzelfde volume voor alle nummers';

  @override
  String get sameVolumeHint =>
      'Maakt harder of zachter opgenomen nummers gelijk';

  @override
  String get micHeard => 'Ik hoor je stem';

  @override
  String get micQuiet => 'Onder het minimale volume: telt als stilte';

  @override
  String get sensitivity => 'Gevoeligheid van de microfoon';

  @override
  String get sensitivityHint =>
      'Minimaal volume om als stem te tellen. Lager hoort zachtere geluiden.';

  @override
  String get anyOctave => 'Elk octaaf accepteren';

  @override
  String get anyOctaveHint => 'Dezelfde noot lager of hoger zingen telt ook';

  @override
  String get whenSinging => 'BIJ HET ZINGEN';

  @override
  String get whenListening => 'BIJ HET BELUISTEREN VAN OPNAMES';

  @override
  String get recordByDefault => 'Beginnen met opnemen aan';

  @override
  String get recordByDefaultHint => 'Je kunt het voor elk nummer veranderen';

  @override
  String get spaceLimit => 'Ruimte voor opnames';

  @override
  String spaceLimitHint(String mb) {
    return '$mb MB in gebruik. Boven de limiet worden de oudste verwijderd.';
  }

  @override
  String get recordingsFolder => 'Map voor opnames';

  @override
  String get exportFolder => 'Exportmap';

  @override
  String get songFolders => 'Map met nummers';

  @override
  String get songFolder => 'Map met nummers';

  @override
  String get addFolder => 'Een map toevoegen';

  @override
  String get addFolderHint =>
      'Een map met UltraStar-nummers; submappen tellen mee';

  @override
  String get lastFolder => 'Er is minstens één map met nummers nodig.';

  @override
  String get removeFolder => 'Deze map uit de lijst halen?';

  @override
  String removeFolderDetail(String path) {
    return '$path\nEr wordt niets van de schijf verwijderd.';
  }

  @override
  String get uvrMissing =>
      'Scheidt de stem van de muziek en verandert de toonsoort';

  @override
  String get installed => 'Geïnstalleerd';

  @override
  String get notInstalled => 'Niet geïnstalleerd';

  @override
  String get language => 'Taal';

  @override
  String get systemLanguage => 'Zoals Windows';

  @override
  String get fullScreen => 'Volledig scherm';

  @override
  String get fullScreenHint => 'F11 wisselt op elk scherm';

  @override
  String get version => 'Versie';

  @override
  String removeSinger(String name) {
    return '$name uitloggen en uit de lijst halen?';
  }

  @override
  String get removeSingerDetail =>
      'Scores en opnames blijven bewaard. Dezelfde naam toevoegen brengt alles terug.';

  @override
  String get removeAccountDetail =>
      'Logt het account op deze pc uit en haalt de gebruiker uit de lijst. Scores en opnames blijven bewaard en komen terug als je weer op dat account inlogt.';

  @override
  String deviceOn(String name) {
    return 'Aangesloten: $name';
  }

  @override
  String deviceGone(String name) {
    return 'Losgekoppeld: $name';
  }

  @override
  String get keyOriginalCurve => 'originele curve';

  @override
  String get keyDiagnostics => 'diagnose';

  @override
  String get originalShown => 'Curve van de originele stem zichtbaar';

  @override
  String get originalHidden => 'Curve van de originele stem verborgen';

  @override
  String get showOriginal => 'De curve van de originele stem tonen';

  @override
  String get showOriginalHint =>
      'C wisselt tijdens het nummer; geldt ook voor opnames';

  @override
  String get cover => 'Dekking';

  @override
  String get showMomentum => 'De meters voor vaart en dekking tonen';

  @override
  String get showMomentumHint =>
      'Vaart stijgt met elk geraakt vak en daalt met elke misser. Dekking is hoeveel van de laatste vakken je zuiver zong. Ze veranderen de score niet';

  @override
  String get difficulty => 'Moeilijkheid van de meters';

  @override
  String get difficultyEasy => 'Makkelijk';

  @override
  String get difficultyMedium => 'Gemiddeld';

  @override
  String get difficultyHard => 'Moeilijk';

  @override
  String get difficultyHint =>
      'Geldt vanaf het volgende nummer en wordt bij de sessie bewaard. Hoe moeilijker, hoe zuiverder je moet zingen om te stijgen en hoe meer een misser kost. Verandert de score niet';

  @override
  String get gaugeSize => 'Grootte van de meters';

  @override
  String get gaugeSizeHint =>
      'Geldt bij het zingen en bij het beluisteren van opnames';

  @override
  String get gaugeSmall => 'Klein';

  @override
  String get gaugeMedium => 'Gemiddeld';

  @override
  String get gaugeLarge => 'Groot';

  @override
  String get momentumCold => 'Koud';

  @override
  String get momentumWarm => 'Warmt op';

  @override
  String get momentumHot => 'Op dreef';

  @override
  String get momentumFire => 'In vuur en vlam!';

  @override
  String bestMomentum(String count, String level) {
    return 'Meeste vaart: $count ($level)';
  }

  @override
  String get momentumRecord => 'Persoonlijk record!';

  @override
  String get perfectRun => 'Geen enkel vak gemist!';

  @override
  String get diagQuiet => 'Te zacht';

  @override
  String get diagNoise => 'Niet periodiek';

  @override
  String get diagVoice => 'Heeft een toonhoogte';

  @override
  String get diagTooShort => 'Te kort';

  @override
  String get diagLevel => 'Volume';

  @override
  String get diagPeriod => 'Periodiciteit';

  @override
  String diagLimit(String value, String limit) {
    return '$value (grens $limit)';
  }

  @override
  String get diagAnalyzing => 'Originele stem: wordt geanalyseerd…';

  @override
  String get diagNoOriginal =>
      'Originele stem: dit nummer heeft geen losse stem';

  @override
  String diagCoverage(String part) {
    return '$part van de stem heeft een toonhoogte met deze grenzen';
  }

  @override
  String diagLatency(String input, String output, String delay) {
    return 'Windows: ingang $input ms, uitgang $output ms · vertraging $delay ms';
  }

  @override
  String diagFaults(String output, String mic) {
    return 'Haperingen: $output in de uitgang, $mic in de microfoon';
  }

  @override
  String get diagNoFaults => 'Geen geluidshaperingen';

  @override
  String diagStalls(String count) {
    return 'Scherm bleef hangen (meer dan 0,1 s): $count';
  }

  @override
  String get diagNoStalls => 'Het scherm bleef niet hangen';

  @override
  String diagPeak(String db) {
    return 'Piek in dit nummer: $db dB (0 = vervormt)';
  }

  @override
  String get diagClipped => 'Vervormd: zet de microfoonversterking lager';

  @override
  String get addSongs => 'Nummers toevoegen';

  @override
  String get keyAddSongs => 'nummers toevoegen';

  @override
  String get addStep1 => 'Zoek het nummer op USDB';

  @override
  String get addStep1Do =>
      'De UltraStar-site heeft de noten en de tekst. Download de .txt (een gratis account is nodig).';

  @override
  String get addStep2 => 'Zet de .txt in de invoermap';

  @override
  String get addStep3 => 'Voorbereiden';

  @override
  String get addStep3Do =>
      'Het programma downloadt het geluid van de YouTube-video uit de .txt en scheidt de stem van de begeleiding.';

  @override
  String get openUsdb => 'USDB openen';

  @override
  String get openInbox => 'De map openen';

  @override
  String prepareN(String count) {
    return '$count voorbereiden';
  }

  @override
  String get prepareNone => 'Niets voor te bereiden';

  @override
  String get stopPreparing => 'Stoppen';

  @override
  String get haveFolder => 'Heb je al UltraStar-nummers op deze computer?';

  @override
  String get addSongFolder => 'De map toevoegen';

  @override
  String get inboxEmpty => 'De invoermap is leeg';

  @override
  String get inboxEmptyDo =>
      'De .txt-bestanden die je daar zet, verschijnen hier.';

  @override
  String get issueNotASong => 'Geen UltraStar-nummer';

  @override
  String get issueNoVideo => 'Geen YouTube-link in de tag #VIDEO';

  @override
  String get issueFolderExists => 'Er bestaat al een map met deze naam';

  @override
  String get prepWaiting => 'In de wachtrij';

  @override
  String get prepReady => 'Klaar om voor te bereiden';

  @override
  String get prepDone => 'Klaar om te zingen';

  @override
  String get stepStarting => 'Starten';

  @override
  String get stepDownloader => 'yt-dlp downloaden (24 MB)';

  @override
  String get stepJsEngine => 'Deno downloaden (44 MB)';

  @override
  String get stepModel => 'Scheidingsmodel downloaden (913 MB)';

  @override
  String get stepDownloading => 'Downloaden van YouTube';

  @override
  String get stepConverting => 'Geluid omzetten';

  @override
  String get stepUpdating => 'yt-dlp bijwerken';

  @override
  String get stepLoadingModel => 'Scheidingsmodel laden';

  @override
  String get stepSeparating => 'Stem scheiden';

  @override
  String get stepSaving => 'Stem en begeleiding opslaan';

  @override
  String leftMinutes(String n) {
    return 'nog ongeveer $n min';
  }

  @override
  String leftSeconds(String n) {
    return 'nog ongeveer $n s';
  }

  @override
  String get uvrNeeded => 'Ultimate Vocal Remover ontbreekt';

  @override
  String get uvrNeededDo =>
      'Dat scheidt de stem van de muziek. Installeer versie 6 en kom terug.';

  @override
  String get uvrDownload => 'UVR-pagina';

  @override
  String get searchAgainShort => 'Opnieuw kijken';

  @override
  String get noticeTitle => 'Voor het downloaden';

  @override
  String get noticeText =>
      'Download alleen nummers die je mag gebruiken. Het geluid komt van YouTube en blijft op deze computer.';

  @override
  String get firstTimeTitle => 'De eerste keer';

  @override
  String firstTimeText(String list) {
    return 'Het programma downloadt van de officiële sites en controleert elk bestand:\n$list';
  }

  @override
  String get firstTimeTools => '• yt-dlp en Deno, om YouTube te lezen (68 MB)';

  @override
  String get firstTimeModel =>
      '• het model dat de stem scheidt (913 MB, bewaard in de UVR-map)';

  @override
  String get continueAction => 'Doorgaan';

  @override
  String prepFinished(String done, String failed) {
    return 'Voorbereiding klaar: $done klaar, $failed met problemen.';
  }

  @override
  String get prepRunningExit => 'Er worden nummers voorbereid';

  @override
  String get prepRunningExitDo =>
      'Nu sluiten stopt het. Het nummer dat bezig is, gaat terug in de wachtrij.';

  @override
  String get closeAnyway => 'Sluiten';

  @override
  String get closeProgram => 'Programma sluiten';

  @override
  String get separationModel => 'Scheidingsmodel';

  @override
  String get separationModelHint =>
      'Standaard is MB-Roformer-Kim. Andere modellen installeer je via UVR zelf.';

  @override
  String get loadingModels => 'UVR-modellen lezen…';

  @override
  String defaultModel(String name) {
    return '$name (standaard)';
  }

  @override
  String get errNoUvr => 'Ultimate Vocal Remover ontbreekt';

  @override
  String get errNoUvrDo =>
      'Installeer UVR 6 om de stem van nummers te scheiden.';

  @override
  String get errFolderExists => 'Er bestaat al een map met deze naam';

  @override
  String get errFolderExistsDo =>
      'Geef de .txt of de bestaande map een andere naam.';

  @override
  String get errDownload => 'Downloaden van YouTube mislukt';

  @override
  String errDownloadDo(String detail) {
    return 'Controleer de link in de tag #VIDEO. ($detail)';
  }

  @override
  String get errSeparation => 'UVR heeft de stem niet gescheiden';

  @override
  String errSeparationDo(String detail) {
    return 'Probeer het opnieuw of kies een ander model. ($detail)';
  }

  @override
  String get errNoStems => 'Dit model scheidt de stem niet';

  @override
  String errNoStemsDo(String detail) {
    return 'Kies een ander model in Instellingen > Nummers. ($detail)';
  }

  @override
  String get errNetwork => 'Downloaden mislukt';

  @override
  String errNetworkDo(String detail) {
    return 'Controleer het internet en probeer het opnieuw; wat al binnen is, blijft bewaard. ($detail)';
  }

  @override
  String get errCorrupted =>
      'Het gedownloade bestand komt niet overeen met het officiële';

  @override
  String errCorruptedDo(String detail) {
    return 'Probeer het opnieuw. ($detail)';
  }

  @override
  String get errDiskFull => 'Niet genoeg schijfruimte';

  @override
  String errDiskFullDo(String detail) {
    return 'Maak 1,1 GB vrij op $detail.';
  }

  @override
  String get voiceHeard =>
      'Groen: de detector hoort je stem (volume en strengheid). Rood: een van beide blokkeerde hem.';

  @override
  String get liveMonitor => 'Mijn stem in de luidspreker horen';

  @override
  String get liveMonitorHint =>
      'Live meeluisteren via de uitgang van het programma, met de instellingen van Stem en effecten. Zet het uit als je microfoon al eigen meeluisteren heeft';

  @override
  String get liveMonitorVolume => 'Volume van het meeluisteren';

  @override
  String get listenMic => 'Microfoon horen in de koptelefoon';

  @override
  String get listenMicHint =>
      'Schone stem, zonder effecten, alleen zolang dit scherm open is. Gebruik een koptelefoon: via luidsprekers gaat de stem terug de microfoon in en gaat het fluiten';

  @override
  String get listenWithFx => 'Mijn stem met de effecten horen';

  @override
  String get listenWithFxHint =>
      'Zing en stel de effecten hieronder in terwijl je het resultaat hoort, alleen zolang dit scherm open is. Gebruik een koptelefoon. Het volume van de opgenomen stem verandert niet wat je hier hoort';

  @override
  String get uvrReminderTitle =>
      'Ultimate Vocal Remover 6 is niet geïnstalleerd';

  @override
  String get dontRemind => 'Niet meer herinneren';

  @override
  String get keyMonitor => 'stem via speaker';

  @override
  String get monitorName => 'Je stem via de speaker';

  @override
  String get voiceFile =>
      'Stem uit een bestand in plaats van de microfoon (test)';

  @override
  String get voiceFileHint =>
      'Om versies te vergelijken: het nummer speelt en de stem uit het bestand wordt gemeten alsof die van de microfoon komt. Gebruik een zonder effecten geëxporteerde stem die met het nummer begint. Er wordt niets opgenomen of bewaard.';

  @override
  String get voiceFilePick => 'Bestand kiezen';

  @override
  String voiceFileBadge(String name) {
    return 'Test: stem uit $name (niet bewaard)';
  }

  @override
  String get voiceFileLoading => 'Bestand openen...';

  @override
  String get voiceFileVolume => 'Stem uit het bestand';

  @override
  String get keyGreenHits => 'trefferkleuren';

  @override
  String get greenHitsOn => 'Trefferkleuren: aan';

  @override
  String get greenHitsOff => 'Trefferkleuren: uit';

  @override
  String get greenHits => 'Trefferkleuren';

  @override
  String get greenHitsHint =>
      'Waar je de noot raakt, gaan vak en curve van oranje (een kwarttoon ernaast) naar groen (0,1 halve toon of minder). Uit: het vak wordt groen en de curve blijft wit. De score verandert niet. L schakelt tijdens het nummer';

  @override
  String get curveGap => 'Korte gaten in de curve overbruggen';

  @override
  String get curveGapHint =>
      'Detectiegaten tot deze lengte worden overbrugd; 0 = de curve breekt bij elk gat. Verandert de score niet';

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
    return 'SwiftF0 $yin · minimaal volume $gate dB · venster $window · $low–$high Hz · $rate/s · raak ±$tol · vertraging $delay ms · octaaf $fold';
  }

  @override
  String get foldOn => 'aan';

  @override
  String get foldOff => 'uit';

  @override
  String get catOnline => 'Wereldranglijst';

  @override
  String get onlineIntro =>
      'Elke gebruiker logt in op zijn eigen account in het scherm \"Wie zingt er?\" (E logt in, C maakt een account), en meerdere mensen kunnen elk in hun eigen account op deze computer zitten. Geldige scores gaan naar de wereldranglijst, altijd met de opgenomen stem, wanneer je kiest (bij het resultaat of in Geschiedenis) of allemaal automatisch. Daar staat alleen de gebruikersnaam, nooit het e-mailadres, en iedereen met een account kan luisteren. Om een account te bewerken of uit te loggen, gebruik Instellingen > Gebruikers.';

  @override
  String get onlineSignIn => 'Inloggen';

  @override
  String get onlineSignInHint => 'Ik heb al een account';

  @override
  String get onlineSignUp => 'Account maken';

  @override
  String get onlineSignUpHint =>
      'E-mail, wachtwoord en een openbare gebruikersnaam';

  @override
  String onlineAccount(String name) {
    return 'Account: $name';
  }

  @override
  String get onlineSignOut => 'Uitloggen';

  @override
  String get onlineSinger => 'Zanger van dit account';

  @override
  String get onlineSingerHint =>
      'Scores die voor het record tellen kunnen naar de wereldranglijst';

  @override
  String get onlineNobody => 'Geen';

  @override
  String get onlineQueue => 'Verzendrij';

  @override
  String onlineQueueHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n scores wachten',
      one: '1 score wacht',
      zero: 'Niets in de wacht',
    );
    return '$_temp0';
  }

  @override
  String get onlineSend => 'Nu versturen';

  @override
  String get onlineEmail => 'E-mail';

  @override
  String get onlineEmailHint =>
      'Alleen om in te loggen en het wachtwoord te herstellen; nooit zichtbaar';

  @override
  String get onlinePassword => 'Wachtwoord';

  @override
  String get onlinePasswordHint => 'Minstens 8 tekens';

  @override
  String get onlineUsername => 'Gebruikersnaam';

  @override
  String get onlineUsernameRule =>
      '3 tot 20 letters zonder accenten, cijfers, _ . of -; zichtbaar in de ranglijst';

  @override
  String get onlineCheckEmail =>
      'Account gemaakt. Open de bevestigingsmail en log daarna hier in.';

  @override
  String onlineSignedIn(String name) {
    return 'Ingelogd als $name.';
  }

  @override
  String get onlineOffline => 'Ranglijst niet bereikbaar. Probeer het later.';

  @override
  String get onlineWrongLogin => 'Verkeerd e-mailadres of wachtwoord.';

  @override
  String get onlineEmailNotConfirmed =>
      'E-mail nog niet bevestigd: open het ontvangen bericht.';

  @override
  String get onlineUsernameTaken => 'Die gebruikersnaam bestaat al.';

  @override
  String get onlineWeakPassword => 'Zwak wachtwoord: minstens 8 tekens.';

  @override
  String get onlineEmailTaken =>
      'Er bestaat al een account met dit e-mailadres.';

  @override
  String get onlineBadEmail => 'Dit e-mailadres lijkt ongeldig.';

  @override
  String get onlineTooMany => 'Te veel pogingen. Wacht een paar minuten.';

  @override
  String get onlineOther =>
      'De ranglijst nam het nu niet aan. Probeer het later.';

  @override
  String get onlineAutoSend => 'Alle scores automatisch versturen';

  @override
  String get onlineAutoSendHint =>
      'Uit: alleen de sessies die je kiest, bij het resultaat of in Geschiedenis. Aan: elke nieuwe score die meetelt gaat vanzelf, met de stem.';

  @override
  String get onlineSendThis => 'Naar de wereldranglijst sturen';

  @override
  String get keySendOnline => 'naar wereldranglijst';

  @override
  String get uploadPending =>
      'In de wachtrij voor de wereldranglijst: gaat zodra er internet is';

  @override
  String get uploadSent => 'Naar de wereldranglijst gestuurd';

  @override
  String get uploadRefused =>
      'De wereldranglijst heeft deze score niet aangenomen';

  @override
  String get uploadNoAccount =>
      'Om hem naar de wereldranglijst te sturen, moet deze gebruiker inloggen op een account (scherm \"Wie zingt er?\", toets E)';

  @override
  String get jumpedShort => 'Met sprongen';

  @override
  String get whyIncomplete =>
      'Niet op het scorebord: het nummer is niet tot het einde gegaan';

  @override
  String get whyOff =>
      'Niet op het scorebord: erbuiten opgeslagen of door de gast gezongen';

  @override
  String get whyOld =>
      'Niet op het scorebord: de score komt uit een oude berekening';

  @override
  String get whyPractice =>
      'Niet op de wereldranglijst: minder dan 80% van het nummer is gezongen';

  @override
  String get whyJumped =>
      'Niet op de wereldranglijst: een sprong ging over noten heen, vooruit of terug';

  @override
  String get uploadNotEligible =>
      'Alleen volledige scores, zonder sprongen en geen oefening, gaan naar de wereldranglijst';

  @override
  String get showPassword => 'Wachtwoord tonen';

  @override
  String get hidePassword => 'Wachtwoord verbergen';

  @override
  String get uploadNoSummary =>
      'Deze sessie is van vóór versie 0.11 en mist het overzicht per noot dat de wereldranglijst controleert: ze kan niet worden verstuurd';

  @override
  String get tabOnline => 'Wereld';

  @override
  String get tabLocal => 'Lokaal';

  @override
  String get keyLocal => 'lokaal';

  @override
  String get keyOnline => 'wereld';

  @override
  String get keyFilter => 'filter';

  @override
  String get boardAll => 'Alle';

  @override
  String get boardMine => 'Alleen de mijne';

  @override
  String get boardEmpty => 'Nog geen scores in de wereldranglijst';

  @override
  String get boardEmptyDetail =>
      'Zing een heel nummer en stuur de score om hem hier te zien.';

  @override
  String get boardMineEmpty =>
      'Geen van je nummers staat in de wereldranglijst';

  @override
  String boardSingers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n personen',
      one: '1 persoon',
    );
    return '$_temp0';
  }

  @override
  String get keyOnlineSong => 'bekijk in de wereldranglijst';

  @override
  String get boardNoSong =>
      'Niemand heeft nog een score voor dit nummer naar de wereldranglijst gestuurd';

  @override
  String get boardLoading => 'Wereldranglijst laden…';

  @override
  String get errNameTaken => 'Die naam is al in gebruik';

  @override
  String get errNameTakenDo =>
      'Een andere gebruiker op deze computer heet al zo. Geef die eerst een andere naam (rechtsklik > Hernoemen).';

  @override
  String linkAsk(String user, String account) {
    return '$user koppelen aan het account $account?';
  }

  @override
  String linkAskDetail(String user, String account) {
    return 'De scores van $user op deze computer horen dan bij het account $account, en de naam wordt $account. Er gaat niets van de geschiedenis verloren.';
  }

  @override
  String get link => 'Koppelen';

  @override
  String get userSignIn => 'Inloggen op een account';

  @override
  String get userSignInAgain => 'Opnieuw inloggen op het account';

  @override
  String get rename => 'Hernoemen';

  @override
  String get keySignIn => 'inloggen';

  @override
  String get keySignUp => 'account maken';

  @override
  String get keyUserMenu => 'gebruikersopties';

  @override
  String get signInWithAccount => 'Inloggen met een account';

  @override
  String get userOnline => 'Verbonden met de wereldranglijst';

  @override
  String get onlineNoLogin =>
      'Niet ingelogd op deze computer: scores wachten in de wachtrij';

  @override
  String get youtubeAccount => 'YouTube-account';

  @override
  String get youtubeAccountHint =>
      'Voor video\'s met leeftijdsbeperking. yt-dlp gebruikt de aanmelding van de browser alleen tijdens het downloaden; het programma bewaart en verstuurt niets.';

  @override
  String get youtubeChromiumHint =>
      'Op Windows blokkeren Chrome, Edge en vergelijkbare browsers het lezen meestal. Lukt het niet, gebruik dan Firefox of een cookiebestand.';

  @override
  String get youtubeAccountOff => 'Uit';

  @override
  String get youtubeAccountFile => 'Cookiebestand';

  @override
  String get cookiesFile => 'Cookiebestand';

  @override
  String get cookiesFileHint =>
      'cookies.txt, met een extensie uit de browser geëxporteerd (Netscape-formaat). Geen bestand gekozen.';

  @override
  String get youtubeWarnTitle => 'Je YouTube-account gebruiken?';

  @override
  String get youtubeWarnText =>
      'Om video\'s met leeftijdsbeperking te downloaden, leest yt-dlp bij elk gedownload nummer de YouTube-cookies uit de gekozen browser (of het bestand) en meldt zich aan als jou. Je moet in die browser bij YouTube zijn aangemeld, met een meerderjarig account.\n\nKara-o-que bewaart, toont en verstuurt deze cookies niet: ze gaan alleen naar yt-dlp, op je computer. Toch geven ze toegang tot je account: deel het cookiebestand niet.\n\nGoogle houdt niet van automatische downloads en kan in zeldzame gevallen om verificatie vragen of het account beperken. Gebruik desgewenst een tweede account.';

  @override
  String get useAccount => 'Mijn account gebruiken';

  @override
  String get errAgeRestricted => 'Video met leeftijdsbeperking';

  @override
  String errAgeRestrictedDo(String where) {
    return 'YouTube staat deze video alleen toe voor meerderjarige accounts. Zet „YouTube-account” aan in $where en probeer het opnieuw.';
  }

  @override
  String get errAgeAccount => 'YouTube weigerde zelfs met je account';

  @override
  String errAgeAccountDo(String detail) {
    return 'Controleer of je in die browser bij YouTube bent aangemeld, met een meerderjarig account, en probeer het opnieuw. ($detail)';
  }

  @override
  String get errCookies => 'Kon je YouTube-account niet lezen';

  @override
  String errCookiesDo(String where, String detail) {
    return 'Sluit de browser en probeer het opnieuw. Chrome en Edge blokkeren dit op Windows meestal: gebruik Firefox of een cookiebestand in $where. ($detail)';
  }

  @override
  String get createScale => 'Toonladder maken';

  @override
  String get keyCreateScale => 'toonladder maken';

  @override
  String get scaleScreen => 'Oefentoonladder';

  @override
  String get scaleIntro =>
      'Het programma speelt de toonladder op een piano en zet hem bij je nummers. De scores tellen mee in de ranglijsten, zoals bij elk nummer.';

  @override
  String get scaleKind => 'Toonladder';

  @override
  String get scaleMajor => 'Majeur';

  @override
  String get scaleNaturalMinor => 'Natuurlijk mineur';

  @override
  String get scaleHarmonicMinor => 'Harmonisch mineur';

  @override
  String get scaleMelodicMinor => 'Melodisch mineur';

  @override
  String get scaleMelodicHint =>
      'Gaat omhoog met grote sext en septiem en omlaag als natuurlijk mineur';

  @override
  String get scaleMajorPentatonic => 'Majeur-pentatonisch';

  @override
  String get scaleMinorPentatonic => 'Mineur-pentatonisch';

  @override
  String get scaleChromatic => 'Chromatisch';

  @override
  String get scaleDorian => 'Dorisch';

  @override
  String get scalePhrygian => 'Frygisch';

  @override
  String get scaleLydian => 'Lydisch';

  @override
  String get scaleMixolydian => 'Mixolydisch';

  @override
  String get scaleLocrian => 'Locrisch';

  @override
  String get scaleTonic => 'Grondtoon';

  @override
  String get scaleTonicHint =>
      'De noot waarmee de toonladder begint en eindigt';

  @override
  String get scaleOctave => 'Octaaf';

  @override
  String get scaleOctaveHint =>
      '4 is het octaaf van de middelste C. Lage stemmen zitten meestal goed in 2 en 3; hoge in 3 en 4';

  @override
  String get scaleSpan => 'Omvang';

  @override
  String get scaleSpanOne => '1 octaaf';

  @override
  String get scaleSpanTwo => '2 octaven';

  @override
  String get scaleDirection => 'Richting';

  @override
  String get scaleUp => 'Omhoog';

  @override
  String get scaleDown => 'Omlaag';

  @override
  String get scaleUpDown => 'Omhoog en omlaag';

  @override
  String get scaleNoteLength => 'Duur van elke noot';

  @override
  String get scaleGap => 'Ruimte tussen noten';

  @override
  String get scaleGapHint =>
      'Stilte om te ademen of je voor te bereiden op de volgende noot';

  @override
  String get scaleRepeats => 'Herhalingen';

  @override
  String scaleSeconds(String s) {
    return '$s s';
  }

  @override
  String get scaleNotes => 'Noten';

  @override
  String scaleTotal(String time) {
    return 'Totale duur: $time';
  }

  @override
  String get scaleCreate => 'Maken en openen';

  @override
  String get scaleCreating => 'Toonladder maken...';

  @override
  String get scaleCreated => 'Toonladder gemaakt, hij staat bij Nummers';

  @override
  String get scaleExisted => 'Deze toonladder bestond al: wordt geopend';

  @override
  String get scaleFolder => 'Oefentoonladders';

  @override
  String get scaleNoteNames => 'C,C#,D,D#,E,F,F#,G,G#,A,A#,B';

  @override
  String get stateExercise => 'Oefentoonladder';

  @override
  String get filterExercises => 'Toonladders';

  @override
  String scaleTitle(String note, String scale) {
    return 'Toonladder $note $scale';
  }

  @override
  String get scaleSound => 'Klank';

  @override
  String get scaleSoundPiano => 'Piano';

  @override
  String get scaleSoundSynth => 'Synthetisch';

  @override
  String get scaleSoundPianoHint =>
      'Opgenomen vleugel (Salamander Grand Piano van Alexander Holm, licentie CC-BY 3.0)';

  @override
  String get usdbSearch => 'Zoeken in USDB';

  @override
  String get usdbIntro =>
      'Log in met je USDB-account om nummers te zoeken en de .txt direct in de invoermap te downloaden.';

  @override
  String get usdbUser => 'USDB-gebruikersnaam';

  @override
  String get usdbPassword => 'Wachtwoord';

  @override
  String get usdbRemember => 'Onthouden op deze pc';

  @override
  String get usdbRememberHint =>
      'Het wachtwoord staat in Windows Referentiebeheer.';

  @override
  String get usdbSignIn => 'Inloggen';

  @override
  String get usdbSignOut => 'Uitloggen';

  @override
  String get usdbForget => 'Uitloggen en wachtwoord vergeten';

  @override
  String usdbSignedIn(String name) {
    return 'Ingelogd als $name';
  }

  @override
  String get usdbCreate => 'USDB-account maken';

  @override
  String get usdbOpenRegister => 'Registreren op de website';

  @override
  String get usdbArtist => 'Artiest';

  @override
  String get usdbTitle => 'Titel';

  @override
  String get usdbFind => 'Zoeken';

  @override
  String get usdbSearching => 'Zoeken in USDB...';

  @override
  String get usdbNoResults => 'Geen nummers gevonden.';

  @override
  String usdbResults(String count) {
    return '$count nummers gevonden';
  }

  @override
  String get usdbDownload => 'Downloaden';

  @override
  String usdbDownloaded(String file) {
    return 'Opgeslagen in de invoermap: $file';
  }

  @override
  String get usdbDownloadedMark => 'gedownload';

  @override
  String get usdbHave => 'al gedownload';

  @override
  String get usdbSameName => 'Zelfde naam bij je nummers';

  @override
  String get usdbSameNameTip =>
      'Je hebt al een nummer met deze artiest en titel, maar het is niet te zien of het deze zelfde USDB-versie is. Als het een andere is, meldt de download dat de map al bestaat.';

  @override
  String get usdbDemo =>
      'Demomodus: een nagemaakte USDB, er gaat niets van deze pc af.';

  @override
  String get usdbLicenseTitle => 'USDB-licentieovereenkomst';

  @override
  String get usdbLicenseText =>
      'Door het account te maken accepteer je de USDB-licentieovereenkomst: de site bewaart en controleert je gegevens en biedt alleen de .txt-bestanden aan (nooit audio of video). Lees de volledige overeenkomst op de website voordat je accepteert.';

  @override
  String get usdbLicenseRead => 'Overeenkomst op de website lezen';

  @override
  String get usdbAccept => 'Ik accepteer';

  @override
  String usdbAcceptWait(String seconds) {
    return 'Ik accepteer ($seconds)';
  }

  @override
  String get usdbEmail => 'E-mail';

  @override
  String get usdbRepeat => 'Wachtwoord herhalen';

  @override
  String get usdbPasswordsDiffer => 'De wachtwoorden zijn niet gelijk.';

  @override
  String get usdbCheckMail =>
      'Account gemaakt. Als USDB een e-mail stuurt, bevestig die en log dan hier in.';

  @override
  String get usdbAccountCreated => 'Account gemaakt en ingelogd.';

  @override
  String get usdbSigningIn => 'Inloggen bij USDB...';

  @override
  String get usdbFillSearch => 'Vul minstens één zoekveld in.';

  @override
  String get errUsdbOff => 'Zoeken in USDB staat uit';

  @override
  String get errUsdbOffDo =>
      'Het is uitgezet in config.json (\"usdb\": \"enabled\").';

  @override
  String get errUsdbLogin => 'Verkeerde USDB-gebruikersnaam of wachtwoord';

  @override
  String get errUsdbLoginDo =>
      'Controleer wat je typte. Het is het account van de USDB-website, niet dat van het wereldranglijst.';

  @override
  String get errUsdbRegister => 'USDB heeft de registratie niet geaccepteerd';

  @override
  String get errUsdbRegisterDo =>
      'De naam is misschien bezet of het e-mailadres ongeldig. Probeer een andere naam of registreer op de website.';

  @override
  String get errUsdbSession => 'De USDB-sessie is verlopen';

  @override
  String get errUsdbSessionDo => 'Log opnieuw in op je USDB-account.';

  @override
  String get errUsdbSite => 'De USDB-website is veranderd';

  @override
  String get errUsdbSiteDo =>
      'Het programma begreep de pagina niet en heeft een update nodig. De pagina is bewaard in de gegevensmap (usdb-paginas).';

  @override
  String get errUsdbBusy => 'USDB vraagt om te wachten';

  @override
  String get errUsdbBusyDo =>
      'Te veel verzoeken. Wacht een paar minuten en probeer het opnieuw.';

  @override
  String get errUsdbOffline => 'Geen antwoord van USDB';

  @override
  String errUsdbOfflineDo(String detail) {
    return 'Controleer het internet of probeer het later. ($detail)';
  }

  @override
  String get usdbPrepareNow => 'Nu voorbereiden';

  @override
  String get usdbAutoPrepare => 'Nieuwe nummers automatisch voorbereiden';

  @override
  String get usdbAutoPrepareHint =>
      'Geldt voor nummers uit de USDB en voor .txt in de invoermap: het programma downloadt de YouTube-audio, scheidt de stem en zet het bij je nummers, één tegelijk. Een mislukt nummer wordt niet vanzelf opnieuw geprobeerd.';

  @override
  String get usdbSingReady => 'Klaar om te zingen';

  @override
  String usdbSingReadyTell(String title) {
    return '$title is klaar om te zingen, bij Nummers.';
  }

  @override
  String get usdbQueueTitle => 'Wachtrij nieuwe nummers';

  @override
  String get usdbQueueContinue => 'Doorgaan';

  @override
  String get usdbQueueShow => 'Wachtrij tonen';

  @override
  String get usdbQueueHide => 'Wachtrij inklappen';

  @override
  String usdbQueueReady(String ready, String total) {
    return '$ready van $total klaar';
  }

  @override
  String usdbQueueFailed(String count) {
    return '$count met problemen';
  }

  @override
  String get usdbQueueClear => 'Lijst wissen';

  @override
  String get usdbQueuePaused => 'Wachtrij gestopt.';

  @override
  String get usdbQueued => 'In de wachtrij';

  @override
  String get usdbTxtDownloading => 'De .txt wordt gedownload';

  @override
  String get usdbDownloadedOnly => 'Gedownload (nog voor te bereiden)';

  @override
  String usdbQueueMore(String count) {
    return '+$count in de wachtrij';
  }

  @override
  String usdbSiteWait(String seconds) {
    return 'Wachten op de site ($seconds s)';
  }

  @override
  String autoManyTitle(String count) {
    return '$count nummers wachten in de invoermap';
  }

  @override
  String get autoManyText =>
      'Ze nu allemaal voorbereiden duurt een tijd (YouTube-audio en stemscheiding per nummer). Laat het desgewenst voor later en gebruik de knop Voorbereiden.';

  @override
  String get autoManyYes => 'Alles voorbereiden';

  @override
  String get usdbWaitHint =>
      'USDB vraagt deze wachttijd vóór elke download. Die wordt korter als je wat eigen nummers uploadt naar de database van de site:';

  @override
  String get prepDownloaded => 'Audio gedownload, wacht op scheiding';

  @override
  String get youtubeParallel => 'YouTube-downloads tegelijk';

  @override
  String get youtubeParallelHint =>
      'Terwijl de stem van één nummer wordt gescheiden (altijd één tegelijk), wordt de audio van de volgende al gedownload.';

  @override
  String get addStep2Usdb =>
      'Nummers die je met \"Zoeken in USDB\" downloadt, komen vanzelf in deze map.';

  @override
  String get addStep3AutoOn =>
      'Nieuwe nummers worden vanzelf voorbereid. Uitzetten kan in Instellingen > Nummers en scheiding.';

  @override
  String get addStep3AutoOff =>
      'Automatisch voorbereiden staat uit. Aanzetten kan in Instellingen > Nummers en scheiding.';

  @override
  String get usdbMoreOptions => 'Meer zoekopties';

  @override
  String get usdbFewerOptions => 'Minder opties';

  @override
  String get usdbEdition => 'Editie';

  @override
  String get usdbLanguage => 'Taal';

  @override
  String get usdbGenre => 'Genre';

  @override
  String get usdbYear => 'Jaar';

  @override
  String get usdbCreator => 'Maker';

  @override
  String get usdbSortBy => 'Sorteren op';

  @override
  String get usdbOrderDefault => 'Standaard van de site';

  @override
  String get usdbOrderDate => 'Datum';

  @override
  String get usdbOrderGolden => 'Gouden noten';

  @override
  String get usdbOrderRating => 'Beoordeling';

  @override
  String get usdbOrderViews => 'Weergaven';

  @override
  String get usdbOrderLastChange => 'Laatst gewijzigd';

  @override
  String get usdbAscending => 'Oplopend';

  @override
  String get usdbDescending => 'Aflopend';

  @override
  String get usdbPerPage => 'Per pagina';

  @override
  String get usdbOnlyGolden => 'Alleen met gouden noten';

  @override
  String get usdbOnlyChecked => 'Alleen gecontroleerde nummers [SC]';

  @override
  String get usdbPrevPage => 'Vorige';

  @override
  String get usdbNextPage => 'Volgende';

  @override
  String usdbPage(String n) {
    return 'Pagina $n';
  }

  @override
  String get usdbSavedPassword =>
      'Wachtwoord opgeslagen in Windows Referentiebeheer.';

  @override
  String get usdbForgetSaved => 'Opgeslagen wachtwoord vergeten';

  @override
  String get usdbSavedNoReveal =>
      'Het opgeslagen wachtwoord wordt niet getoond. Wis het en typ een nieuw om het te wijzigen.';

  @override
  String get keyHear => 'de sessie beluisteren';

  @override
  String get shareAsk => 'Deze sessie naar de wereldranglijst sturen?';

  @override
  String get shareDetail =>
      'De score gaat samen met je opgenomen stem en de curve van wat je zong. Iedereen met een account kan ernaar luisteren. Het nummer wordt niet verstuurd. Zonder de stem gaat de score niet. Op de ranglijst blijft alleen je beste sessie per nummer staan, en je kunt die altijd weghalen in Scores > Wereld; wie al geluisterd heeft, kan een kopie hebben bewaard.';

  @override
  String get shareYes => 'Score en stem versturen';

  @override
  String get shareWorking => 'Score en stem versturen…';

  @override
  String get shareNotBest =>
      'Je hebt voor dit nummer al een gelijke of betere score op de wereldranglijst';

  @override
  String shareBetter(Object points) {
    return 'Je hebt voor dit nummer al $points punten op de wereldranglijst. Alleen een hogere score komt erop.';
  }

  @override
  String get shareFull =>
      'De wereldranglijst heeft geen ruimte meer. De sessie blijft in de wachtrij en wordt later opnieuw geprobeerd.';

  @override
  String get hearThis => 'Deze sessie beluisteren';

  @override
  String get hearNoLogin =>
      'Log in op een account om dit te gebruiken (Instellingen > Gebruikers)';

  @override
  String get hearGone => 'Deze sessie wordt niet meer gedeeld';

  @override
  String get hearNone => 'Nog niemand heeft een sessie van dit nummer gedeeld';

  @override
  String get hearWho => 'Naar wie luisteren?';

  @override
  String get hearLoading => 'Sessie downloaden…';

  @override
  String get hearScale => 'Deze toonladder wordt bij je nummers gemaakt…';

  @override
  String get hearMissing => 'Je hebt dit nummer niet';

  @override
  String get hearMissingDownload =>
      'Het programma kan het nu van USDB en YouTube downloaden en de stem scheiden. Aan het eind gaat de sessie vanzelf open. Of luister nu al naar alleen de stem, met de curve.';

  @override
  String get hearMissingUnknown =>
      'Deze sessie zegt niet welke USDB-versie is gezongen, dus het programma kan het nummer niet downloaden. Je kunt alleen de stem beluisteren, met de curve.';

  @override
  String get hearDownload => 'Nummer downloaden';

  @override
  String get hearOnlyVoice => 'Alleen de stem';

  @override
  String get fetchTitle => 'Nummer voorbereiden';

  @override
  String get fetchHint =>
      'De sessie gaat vanzelf open als het nummer klaar is. Als je sluit, gaat het voorbereiden door en komt het nummer bij Nummers.';

  @override
  String get fetchOther =>
      'Het nummer op deze computer is niet de versie die is gezongen, of de audio ontbreekt. Je kunt alleen de stem beluisteren.';

  @override
  String get fetchLogin => 'Log in op USDB om het nummer te downloaden';

  @override
  String get fetchLoginHint =>
      'Het nummer wordt gedownload met je USDB-account. Het wachtwoord wordt bewaard in de kluis van Windows.';

  @override
  String get hearVoiceOnly =>
      'Alleen de stem: het nummer staat niet op deze computer';

  @override
  String get keyWithdraw => 'van de wereldranglijst halen';

  @override
  String get withdrawThis => 'Van de wereldranglijst halen';

  @override
  String get withdrawAsk => 'Deze sessie van de wereldranglijst halen?';

  @override
  String get withdrawDetail =>
      'De score, de stem en de curve verdwijnen van de wereldranglijst. Op de computer waar is gezongen blijft de sessie staan, en ze kan opnieuw worden verstuurd.';

  @override
  String get withdrawYes => 'Weghalen';

  @override
  String get withdrawWorking => 'Weghalen…';

  @override
  String get withdrawDone => 'De sessie is van de wereldranglijst gehaald';

  @override
  String get uploadNoRecording =>
      'Geen opname: een score gaat alleen samen met de stem naar de wereldranglijst. Zet \"Mijn stem opnemen\" aan voor je zingt';

  @override
  String get uploadNoCurve =>
      'Opgenomen vóór versie 0.20, zonder de curve die bij de stem hoort: ze kan niet worden verstuurd';

  @override
  String get recordNeeded =>
      'Zonder opname kan de score niet naar de wereldranglijst';

  @override
  String get autoVoiceAskAll =>
      'Sessies van alle accounts automatisch versturen, met de stem?';

  @override
  String get autoVoiceDetailAll =>
      'Geldt voor alle accounts op deze computer, ook die later inloggen. Elke nieuwe score die meetelt gaat samen met de opgenomen stem naar de wereldranglijst, zonder opnieuw te vragen. Iedereen met een account kan ernaar luisteren. Zet dit alleen aan als iedereen die hier zingt het goedvindt. Je kunt het uitzetten in Instellingen > Wereldranglijst en een sessie weghalen in Scores > Wereld.';

  @override
  String get autoVoiceYes => 'Toestaan';

  @override
  String get autoVoiceSettings => 'Automatisch versturen instellen';

  @override
  String get withdrawWho => 'Welke sessie weghalen?';

  @override
  String get withdrawNone =>
      'Je hebt geen sessie van dit nummer op de wereldranglijst';

  @override
  String get uvrInstall => 'UVR installeren';

  @override
  String get uvrInstallTitle => 'Ultimate Vocal Remover 6 installeren';

  @override
  String get uvrInstallWhy =>
      'Een gratis programma, los van Kara-o-que, dat de stem van de muziek scheidt en de toonsoort verandert.';

  @override
  String uvrCards(String cards) {
    return 'Kaart van deze computer: $cards. De aanbevolen versie is al geselecteerd.';
  }

  @override
  String get uvrNoCard => 'niet herkend';

  @override
  String get uvrPackStandard =>
      'NVIDIA GTX 900 tot RTX 40, of geen geschikte kaart (1,7 GB)';

  @override
  String get uvrPackRtx50 => 'NVIDIA RTX 50 (1,9 GB)';

  @override
  String get uvrPackAmd => 'AMD Radeon RX 7000 of RX 9000 (3 GB)';

  @override
  String get uvrPackDirectMl =>
      'AMD Radeon RX 400 tot RX 6000, of Intel Arc (0,3 GB)';

  @override
  String get uvrDoubt =>
      'Kies bij twijfel de eerste: zonder geschikte kaart gebruikt die de processor, veel langzamer. Eenmaal geïnstalleerd neemt UVR meerdere GB in.';

  @override
  String get uvrStart => 'Downloaden en installeren';

  @override
  String get uvrStop => 'Download stoppen';

  @override
  String get uvrHide => 'Verbergen';

  @override
  String get uvrDownloadingHint =>
      'Je kunt dit venster verbergen en het programma blijven gebruiken. Aan het eind opent het installatieprogramma van UVR vanzelf, maar nooit terwijl iemand zingt.';

  @override
  String get uvrReady =>
      'Gedownload. Het installatieprogramma van UVR gaat zo open.';

  @override
  String get uvrOpening =>
      'Het installatieprogramma van UVR wordt geopend. Het kan tot een minuut duren voordat het venster verschijnt.';

  @override
  String get uvrInstalling =>
      'Volg het venster van het installatieprogramma van UVR.';

  @override
  String get uvrInstallingShow => 'Klik hier als je het niet ziet.';

  @override
  String get uvrShow => 'Installatieprogramma tonen';

  @override
  String get uvrDone => 'Ultimate Vocal Remover 6 is geïnstalleerd.';

  @override
  String get uvrLine => 'UVR-installatie';

  @override
  String get errUvrUnfinished => 'UVR is niet geïnstalleerd';

  @override
  String get errUvrUnfinishedDo =>
      'Het installatieprogramma is voor het einde gesloten. De download is bewaard: probeer het opnieuw.';

  @override
  String get uvrReminderWhat =>
      'Het is alleen nodig om nummers toe te voegen en de toonsoort te veranderen. Het programma kiest de juiste versie voor je videokaart, downloadt die en opent het installatieprogramma.';

  @override
  String updateTitle(String version) {
    return 'Er is een nieuwe versie: $version';
  }

  @override
  String updateWhat(String current, String size) {
    return 'Je hebt $current. De nieuwe is $size MB en vervangt die: je nummers, scores, opnamen en instellingen blijven zoals ze zijn. Kara-o-que? sluit wanneer het installatieprogramma opent.';
  }

  @override
  String get updateNews => 'Wat is er nieuw';

  @override
  String get updateLater => 'Niet nu';

  @override
  String updateDownloadingHint(String version) {
    return 'Aan het eind opent het installatieprogramma en sluit Kara-o-que?. Als je dit venster verbergt, wacht het tot je op ‘Versie $version’ in de zijbalk klikt.';
  }

  @override
  String updateWait(String what) {
    return 'Gedownload. Het installatieprogramma wacht nog op: $what.';
  }

  @override
  String get updateWaitSongs => 'voorbereiding van de nummers';

  @override
  String get updateWaitUvr => 'installatie van UVR';

  @override
  String get updateOpening =>
      'Het installatieprogramma wordt geopend. Kara-o-que? sluit zodra het verschijnt.';

  @override
  String updateLine(String version) {
    return 'Versie $version';
  }

  @override
  String get updateAvailable => 'Beschikbaar. Klik om te installeren.';

  @override
  String get updateReady => 'Gedownload. Klik om te installeren.';

  @override
  String get updateFailed =>
      'Niet geïnstalleerd. Klik om het opnieuw te proberen.';

  @override
  String get errUpdateUnfinished => 'De nieuwe versie is niet geïnstalleerd';

  @override
  String get errUpdateUnfinishedDo =>
      'Het installatieprogramma is voor het einde gesloten. De download is bewaard: probeer het opnieuw.';

  @override
  String get sectionSing => 'Zingen';

  @override
  String get evolution => 'Verloop';

  @override
  String get keyEvolution => 'verloop';

  @override
  String get keyMeasure => 'maat';

  @override
  String get measurePoints => 'Score';

  @override
  String get measureTuning => 'Zuiverheid';

  @override
  String get measureSung => 'Gezongen noten';

  @override
  String get measurePointsHint =>
      'De score van elke keer dat je zong, van 0 tot 10.000. De lijn toont de trend.';

  @override
  String get measureTuningHint =>
      'Typische afstand tussen je stem en de noot, in cent (100 = 1 halve toon). Hoger in de grafiek is dichter bij de noot.';

  @override
  String get measureSungHint =>
      'Bij hoeveel noten van het nummer je stem te horen was, zuiver of niet.';

  @override
  String get evolutionNow => 'Nu, nog niet opgeslagen';

  @override
  String get evolutionUnsaved => 'Sla de sessie op om de opname te bewaren.';

  @override
  String get evolutionCounts => 'Telt mee voor de trendlijn';

  @override
  String get evolutionHear => 'Opname beluisteren';

  @override
  String get evolutionEmpty => 'Nog niets te tonen';

  @override
  String get evolutionEmptyDo =>
      'Zing dit nummer en sla de sessie op om de grafiek te beginnen.';

  @override
  String get evolutionNoData =>
      'De sessies van deze persoon zijn oud en hebben deze maat niet bewaard.';

  @override
  String get apartIncomplete =>
      'Buiten de lijn: het nummer is niet uitgezongen';

  @override
  String get apartChanged => 'Buiten de lijn: andere toonsoort of ander tempo';

  @override
  String get apartOffBoard =>
      'Buiten de lijn: er zijn stukken overgeslagen, dus buiten het scorebord';

  @override
  String get apartOldCount => 'Buiten de lijn: de score werd anders berekend';

  @override
  String get oddNoVoice => 'Buiten de lijn: er was nauwelijks stem te horen';

  @override
  String get oddFarBelow => 'Buiten de lijn: ver onder de sessies ernaast';

  @override
  String get scaleRest => 'Adempauze';

  @override
  String get scaleRestHint =>
      'Tussen de herhalingen. Toonladders die alleen hierin verschillen, delen hetzelfde scorebord';

  @override
  String scaleRestTitle(String s) {
    return 'pauze $s';
  }

  @override
  String get soundMode => 'Geluidsmodus';

  @override
  String get soundShared => 'Windows standaard';

  @override
  String get soundExclusive => 'Windows exclusief';

  @override
  String get soundSharedHint =>
      'Het geluid loopt samen met andere programma’s via Windows. Je stem komt zo het laatst in de koptelefoon aan';

  @override
  String get soundExclusiveHint =>
      'Aanbevolen om je stem met weinig vertraging in de koptelefoon te horen. Zolang deze in gebruik is, hebben andere programma’s geen geluid';

  @override
  String get soundAsioHint =>
      'Voor geluidskaarten met een eigen ASIO-stuurprogramma. Met microfoon en koptelefoon op verschillende kaarten kan het na een tijdje ruisen: gebruik dan exclusief';

  @override
  String get soundRetry => 'Opnieuw proberen';

  @override
  String get soundFallback =>
      'De geluidsmodus uit de instellingen ging niet open; ik gebruik Windows standaard.';

  @override
  String get soundBlock => 'Blokgrootte';

  @override
  String get soundBlockHint =>
      'Kleiner geeft minder vertraging. Hoor je ruis of gekraak, maak hem dan groter. Kalibreer het geluid na een wijziging';

  @override
  String soundSamples(String n) {
    return '$n samples';
  }

  @override
  String get asioDriver => 'ASIO-stuurprogramma';

  @override
  String get asioPanel => 'Venster van het stuurprogramma';

  @override
  String get asioPanelHint =>
      'Hier kies je de microfoon en de uitgang voor het zingen. Zet er van elk maar één aan';

  @override
  String get asioPanelOpen => 'Openen';

  @override
  String get asioPanelFailed =>
      'Het stuurprogramma is niet geladen. Kies de ASIO-modus nog eens en probeer het opnieuw.';

  @override
  String get asioMissing => 'Geen ASIO-stuurprogramma geïnstalleerd';

  @override
  String get asioMissingHint =>
      'ASIO4ALL is gratis en werkt met bijna elke geluidskaart. Na de installatie herkent dit scherm het vanzelf';

  @override
  String get asioDownload => 'ASIO4ALL downloaden';

  @override
  String get outputPlaybackOnly =>
      'Alleen voor het beluisteren van opnames. Bij het zingen geldt de uitgang uit het venster van het stuurprogramma';

  @override
  String get soundAsio => 'ASIO (gevorderd)';

  @override
  String get errSoundMode => 'De geluidsmodus ging niet open';

  @override
  String errSoundModeDo(String detail) {
    return 'Sluit andere programma’s die de microfoon of de uitgang gebruiken. Zolang dit scherm open is, blijf ik het proberen; bij het zingen gebruik ik Windows standaard. ($detail)';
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
