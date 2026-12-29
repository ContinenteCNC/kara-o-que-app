// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class TextsIt extends Texts {
  TextsIt([String locale = 'it']) : super(locale);

  @override
  String get sectionLibrary => 'Canzoni';

  @override
  String get sectionRecordings => 'Registrazioni';

  @override
  String get sectionScores => 'Punteggi';

  @override
  String get sectionSettings => 'Impostazioni';

  @override
  String get currentSinger => 'Utente attuale';

  @override
  String removedOld(String count) {
    return 'Per restare nel limite, ho cancellato le registrazioni più vecchie: $count.';
  }

  @override
  String get sessionSaved => 'Sessione salvata.';

  @override
  String get space => 'Spazio';

  @override
  String get keyChoose => 'scegli';

  @override
  String get keySinger => 'utente';

  @override
  String get keyListen => 'ascolta';

  @override
  String get keyListenRecording => 'ascolta la registrazione';

  @override
  String get keyDelete => 'cancella';

  @override
  String get keyRemove => 'togli';

  @override
  String get keyBack => 'indietro';

  @override
  String get keyRecords => 'record';

  @override
  String get keyHistory => 'cronologia';

  @override
  String get keyPause => 'pausa';

  @override
  String get keyLine => 'riga';

  @override
  String get keyYourVoice => 'la tua voce';

  @override
  String get keyMusic => 'musica';

  @override
  String get keyOriginal => 'voce originale';

  @override
  String get keyEffects => 'effetti';

  @override
  String get keyAdjust => 'regola';

  @override
  String get keyExport => 'esporta';

  @override
  String get keyCategory => 'categoria';

  @override
  String get keyCategories => 'categorie';

  @override
  String get keySetting => 'impostazione';

  @override
  String get keySettings => 'impostazioni';

  @override
  String get keyCalibrate => 'calibra';

  @override
  String get keyNextField => 'campo successivo';

  @override
  String get keyRecord => 'registra';

  @override
  String get keyContinue => 'continua';

  @override
  String get keySing => 'canta';

  @override
  String get keyTone => 'tonalità';

  @override
  String get keySpeed => 'tempo';

  @override
  String get keyChangeSong => 'cambia canzone';

  @override
  String get keyOpen => 'apri';

  @override
  String get keySearch => 'cerca';

  @override
  String get keySave => 'salva';

  @override
  String get keySaveOff => 'salva fuori classifica';

  @override
  String get keyDiscard => 'scarta';

  @override
  String get keySingAgain => 'canta di nuovo';

  @override
  String get keyToLibrary => 'torna alle canzoni';

  @override
  String get keySaveAndBack => 'salva e torna';

  @override
  String get keyLouder => 'alza il volume';

  @override
  String get keyStop => 'ferma';

  @override
  String get keyChooseSinger => 'scegli l’utente';

  @override
  String get keyNewSinger => 'nuovo utente';

  @override
  String get music => 'Musica';

  @override
  String get originalVoice => 'Voce originale';

  @override
  String get yourVoice => 'La tua voce';

  @override
  String get muted => 'muto';

  @override
  String get pause => 'Pausa';

  @override
  String get goOn => 'Continua';

  @override
  String get cancel => 'Annulla';

  @override
  String get back => 'Indietro';

  @override
  String get close => 'Chiudi';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get delete => 'Cancella';

  @override
  String get remove => 'Togli';

  @override
  String get change => 'Cambia';

  @override
  String get choose => 'Scegli';

  @override
  String get start => 'Inizia';

  @override
  String get repeat => 'Ripeti';

  @override
  String get everyone => 'Tutti';

  @override
  String singerPicked(String name, String count) {
    return 'Utente: $name ($count)';
  }

  @override
  String get singerSearch => 'Cerca utente';

  @override
  String get singerNotFound => 'Nessun utente con questo nome';

  @override
  String get singersAway => 'Non più in Utenti';

  @override
  String get keySingerList => 'elenco utenti';

  @override
  String get noSinger => 'Senza utente';

  @override
  String toneShort(String tone) {
    return 'tonalità $tone';
  }

  @override
  String get audioIsBack => 'L’audio è tornato. Premi Spazio per continuare.';

  @override
  String get micLevel => 'Livello del microfono';

  @override
  String get step1 => 'Chi canta';

  @override
  String get step2 => 'Canzone';

  @override
  String get step3 => 'Prima di cantare';

  @override
  String get errUnknown => 'Qualcosa è andato storto';

  @override
  String get errNoMic => 'Nessun microfono trovato';

  @override
  String get errNoMicDo => 'Collega un microfono e riprova.';

  @override
  String get errNoOutput => 'Nessuna uscita audio trovata';

  @override
  String get errNoOutputDo => 'Collega cuffie o altoparlanti e riprova.';

  @override
  String get errAudio => 'Il microfono o l’uscita audio non si è aperto';

  @override
  String errAudioDo(String detail) {
    return 'Chiudi altri programmi che potrebbero usare l’audio e riprova. ($detail)';
  }

  @override
  String get errSong => 'Non riesco a leggere il file di questa canzone';

  @override
  String get errSongDo =>
      'Il suo .txt non si apre o non è in formato UltraStar.';

  @override
  String errSongLine(String line) {
    return 'C’è un errore alla riga $line del suo .txt.';
  }

  @override
  String get errMusicMissing =>
      'L’audio di questa canzone non è nella cartella';

  @override
  String get errMusicMissingDo =>
      'Il .txt indica un file che non è accanto a lui.';

  @override
  String get errMusic => 'Non riesco ad aprire l’audio di questa canzone';

  @override
  String errMusicDo(String detail) {
    return 'Il file potrebbe essere danneggiato o in un formato sconosciuto. ($detail)';
  }

  @override
  String get errName => 'Manca il nome';

  @override
  String get errNameDo => 'Scrivi un nome per l’utente.';

  @override
  String get errNewer => 'I tuoi dati vengono da una versione più recente';

  @override
  String get errNewerDo => 'Aggiorna Kara-o-que? per aprirli.';

  @override
  String get errStorage => 'Non riesco a salvare o leggere i dati';

  @override
  String errStorageDo(String detail) {
    return 'Controlla lo spazio libero sul disco. ($detail)';
  }

  @override
  String get errTool => 'Cambiare tonalità richiede UVR';

  @override
  String get errToolDo =>
      'Installa Ultimate Vocal Remover su questo computer, o canta nella tonalità originale.';

  @override
  String get errTone => 'Non riesco a cambiare tonalità';

  @override
  String errToneDo(String detail) {
    return 'Canta nella tonalità originale o riprova. ($detail)';
  }

  @override
  String get errCancelled => 'Annullato';

  @override
  String get errCancelledDo => 'Non è cambiato niente.';

  @override
  String get errVoice => 'Manca il file della registrazione';

  @override
  String get errVoiceDo =>
      'La voce registrata non è più nella cartella. Il punteggio resta nella cronologia.';

  @override
  String get errExport => 'Non riesco a esportare';

  @override
  String errExportDo(String detail) {
    return 'Controlla lo spazio libero e la cartella di esportazione. ($detail)';
  }

  @override
  String get errNotHeard => 'Il microfono non ha sentito i suoni';

  @override
  String get errNotHeardDo =>
      'Appoggia la cuffia al microfono, alza il volume e riprova.';

  @override
  String get songRecord => 'Record della canzone';

  @override
  String get goldenNotes => 'Note dorate';

  @override
  String get openingSong => 'Apertura della canzone…';

  @override
  String get recordMyVoice => 'Registra la mia voce';

  @override
  String recordLimit(String mb, String count) {
    return 'Il limite è $mb MB: al salvataggio cancello le registrazioni più vecchie ($count).';
  }

  @override
  String get recordHint =>
      'Conserva la tua voce, senza la musica, da ascoltare dopo.';

  @override
  String get volumes => 'VOLUMI';

  @override
  String get guideHint => 'Una guida leggera in sottofondo';

  @override
  String get noVocal => 'Questa canzone non ha la voce separata';

  @override
  String get deviceFallback =>
      'Il dispositivo scelto nelle impostazioni non è collegato; uso quello predefinito di Windows.';

  @override
  String get changeSong => 'Cambia canzone';

  @override
  String get sing => 'Canta';

  @override
  String get tone => 'Tonalità';

  @override
  String get toneOriginal => 'Originale';

  @override
  String toneValue(String tone) {
    return '$tone semitoni';
  }

  @override
  String toneValueOne(String tone) {
    return '$tone semitono';
  }

  @override
  String get toneHint =>
      'Più grave o più acuta; fuori dall\'originale il punteggio resta solo nella cronologia';

  @override
  String get toneSlow =>
      'La prima volta in questa tonalità la preparazione richiede circa un minuto';

  @override
  String get toneNoTool => 'Richiede Ultimate Vocal Remover installato';

  @override
  String preparingTone(String tone) {
    return 'Preparazione della canzone in tonalità $tone…';
  }

  @override
  String get speed => 'Tempo';

  @override
  String get speedOriginal => 'Originale';

  @override
  String speedValue(String percent) {
    return '$percent%';
  }

  @override
  String get speedHint =>
      'Più lento o più veloce; fuori dall\'originale il punteggio resta solo nella cronologia';

  @override
  String get speedSlow =>
      'La prima volta a questo tempo la preparazione richiede circa un minuto';

  @override
  String speedShort(String percent) {
    return 'tempo $percent%';
  }

  @override
  String preparingSpeed(String percent) {
    return 'Preparazione della canzone al $percent% del tempo…';
  }

  @override
  String preparingBoth(String tone, String percent) {
    return 'Preparazione della canzone in tonalità $tone al $percent% del tempo…';
  }

  @override
  String get changedOffBoard =>
      'Tonalità o tempo cambiati: resta solo nella cronologia, fuori classifica';

  @override
  String get filterAll => 'Tutte';

  @override
  String get filterReady => 'Pronte';

  @override
  String get filterDuets => 'Duetti';

  @override
  String get filterNever => 'Mai cantate';

  @override
  String get filterRecord => 'Con record';

  @override
  String get songBroken =>
      'Il .txt di questa canzone ha un errore e non si apre.';

  @override
  String get songNoAudio =>
      'L’audio di questa canzone non è nella sua cartella.';

  @override
  String get searchingSongs => 'Ricerca delle canzoni…';

  @override
  String get searchHint => 'Cerca per titolo, artista o testo (Ctrl+F)';

  @override
  String get noSongs => 'Ancora nessuna canzone';

  @override
  String noSongsDetail(String folders) {
    return 'Metti canzoni UltraStar (.txt e audio) in:\n$folders';
  }

  @override
  String get searchAgain => 'Cerca di nuovo';

  @override
  String get nothingFound => 'Nessuna canzone trovata';

  @override
  String get colSong => 'CANZONE';

  @override
  String get colLength => 'DURATA';

  @override
  String get colRecord => 'RECORD';

  @override
  String get colState => 'STATO';

  @override
  String get stateReady => 'Pronta';

  @override
  String get stateNoSplit => 'Senza voce separata';

  @override
  String get stateNoAudio => 'Senza audio';

  @override
  String get stateBroken => 'Errore nel .txt';

  @override
  String duetBy(String artist) {
    return '$artist · duetto';
  }

  @override
  String get incompleteSong => 'Canzone incompleta';

  @override
  String jumped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Hai saltato $n volte',
      one: 'Hai saltato una parte',
    );
    return '$_temp0';
  }

  @override
  String get practice => 'Allenamento';

  @override
  String newRecord(String name) {
    return 'Nuovo record: $name';
  }

  @override
  String get completeSong => 'Canzone intera';

  @override
  String aboveRecord(String difference, String best) {
    return '+$difference sopra il record precedente ($best)';
  }

  @override
  String belowRecord(String difference, String best) {
    return 'A $difference dal tuo record ($best)';
  }

  @override
  String get notesInTune => 'Note intonate';

  @override
  String get golden => 'Dorate';

  @override
  String get partSung => 'Parte cantata';

  @override
  String get toLibrary => 'Torna alle canzoni';

  @override
  String get saveOn => 'Salva in classifica';

  @override
  String get save => 'Salva';

  @override
  String get saveOff => 'Salva fuori classifica';

  @override
  String get discard => 'Scarta';

  @override
  String get singAgain => 'Canta di nuovo';

  @override
  String get saving => 'Salvataggio…';

  @override
  String get savedBoth => 'Punteggio e registrazione salvati.';

  @override
  String get savedScore => 'Punteggio salvato.';

  @override
  String get saveBothHint =>
      'Salvare conserva il punteggio e la registrazione della tua voce.';

  @override
  String get saveScoreHint =>
      'Questa volta non è stata registrata; salvare conserva il punteggio.';

  @override
  String get none => 'Nessuna';

  @override
  String ofTotal(String part, String total) {
    return '$part su $total';
  }

  @override
  String get noGolden => 'Questa canzone non ne ha';

  @override
  String ofYourPoints(String points) {
    return '$points dei tuoi punti';
  }

  @override
  String get averageTuning => 'Intonazione media';

  @override
  String get noNoteInTune => 'Nessuna nota intonata';

  @override
  String get wellCentered => 'Ben centrata';

  @override
  String get nearCenter => 'Vicino al centro';

  @override
  String get onTheEdge => 'Al bordo delle note';

  @override
  String get bestLine => 'Riga migliore';

  @override
  String get noneYet => 'Ancora nessuna';

  @override
  String get length => 'Durata';

  @override
  String get wholeSong => 'Canzone intera';

  @override
  String get stoppedEarly => 'Fermata prima della fine';

  @override
  String get songScores => 'PUNTEGGI DI QUESTA CANZONE';

  @override
  String get nobodyYet => 'Nessuno ha ancora cantato questa canzone intera.';

  @override
  String get pointsCaps => 'PUNTI';

  @override
  String get recordingNow => 'in registrazione';

  @override
  String get recordingFailed => 'registrazione fallita';

  @override
  String goldenCount(String hit, String total) {
    return 'Dorate $hit / $total';
  }

  @override
  String get perfect => 'Perfetto!';

  @override
  String get great => 'Ottimo!';

  @override
  String get good => 'Bene!';

  @override
  String get almost => 'Quasi!';

  @override
  String get enterShowsResult => 'Invio mostra il risultato';

  @override
  String get audioOff => 'L’audio si è scollegato';

  @override
  String get paused => 'In pausa';

  @override
  String get audioOffDetail =>
      'Il microfono o l’uscita audio si è scollegato. Ricollegalo: la canzone riprende dall’inizio della riga.';

  @override
  String get stopDetail =>
      'Una canzone fermata a metà resta nella cronologia ma non vale come record.';

  @override
  String get nothingSung => 'Non hai ancora cantato niente.';

  @override
  String get discardAndLeave => 'Scarta ed esci';

  @override
  String get leave => 'Esci';

  @override
  String get saveAndLeave => 'Salva ed esci';

  @override
  String get restart => 'Ricomincia';

  @override
  String get whoSings => 'Chi canta?';

  @override
  String toSing(String title, String artist) {
    return 'Per cantare $title, di $artist.';
  }

  @override
  String sessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessioni',
      one: '1 sessione',
      zero: 'Non ha mai cantato',
    );
    return '$_temp0';
  }

  @override
  String sessionsAndRecord(String sessions, String record) {
    return '$sessions · record $record';
  }

  @override
  String get newSinger => 'Nuovo utente';

  @override
  String get newUserAccount =>
      'Ogni persona canta con il proprio account: i punteggi restano lì e possono andare nella classifica mondiale. Lì appare solo il nome utente, mai l’email.';

  @override
  String get newUserMany =>
      'A differenza della maggior parte dei programmi, qui più persone possono restare collegate contemporaneamente, ognuna nel proprio account. Ognuna accede una volta; poi basta scegliere la propria scheda prima di cantare, senza far uscire nessuno.';

  @override
  String get guest => 'Ospite';

  @override
  String get guestHint => 'Senza account · solo nella cronologia';

  @override
  String get guestOffBoard =>
      'Ospite: il punteggio resta solo nella cronologia, fuori da ogni classifica';

  @override
  String get country => 'Paese';

  @override
  String get countryHint =>
      'La bandiera appare accanto al tuo nome nella classifica mondiale';

  @override
  String get countrySearch => 'Cerca paese';

  @override
  String get countryNone => 'Nessun paese';

  @override
  String accountTitle(String name) {
    return 'Account $name';
  }

  @override
  String get accountHint =>
      'Nome utente, email, password, paese o eliminare l’account';

  @override
  String get accountEdit => 'Modifica account';

  @override
  String get accountUsername => 'Cambia nome utente';

  @override
  String accountUsernameDone(String name) {
    return 'Ora sei $name nella classifica mondiale, anche nei punteggi vecchi.';
  }

  @override
  String get accountEmail => 'Cambia email';

  @override
  String accountEmailIntro(String email) {
    return 'Ora: $email. Mandiamo un link alla nuova email (e un altro a quella attuale); il cambio vale solo dopo la conferma.';
  }

  @override
  String get accountNewEmail => 'Nuova email';

  @override
  String get accountEmailSend => 'Manda il link';

  @override
  String accountEmailSent(String email) {
    return 'Link mandato a $email. Finché non confermi, l’account resta sull’email attuale.';
  }

  @override
  String get accountPassword => 'Cambia password';

  @override
  String get accountCurrentPassword => 'Password attuale';

  @override
  String get accountNewPassword => 'Nuova password';

  @override
  String get accountPasswordDone => 'Password cambiata.';

  @override
  String get accountSamePassword =>
      'La nuova password è uguale a quella attuale.';

  @override
  String get accountDelete => 'Elimina l’account';

  @override
  String get accountDeleteHint =>
      'Cancella l’account e tutti i tuoi punteggi dalla classifica mondiale. Non si può annullare';

  @override
  String get accountDeleteGo => 'Elimina';

  @override
  String accountDeleteAsk(String name) {
    return 'Eliminare l’account $name?';
  }

  @override
  String get accountDeleteDetail =>
      'L’account, il nome utente e tutti i punteggi e le voci mandati alla classifica mondiale vengono cancellati per sempre. Su questo computer l’utente resta, con la cronologia e le registrazioni, ma senza account.';

  @override
  String get accountDeletePassword => 'Scrivi la password per confermare.';

  @override
  String get accountDeleted =>
      'Account eliminato. L’utente resta su questo computer, senza account.';

  @override
  String get forgotPassword => 'Password dimenticata';

  @override
  String get forgotIntro =>
      'Scrivi l’email dell’account. Ti mandiamo un codice per creare una nuova password qui.';

  @override
  String get forgotSend => 'Manda il codice';

  @override
  String forgotSent(String email) {
    return 'Se $email ha un account, il codice arriva tra poco (guarda anche nello spam). Scrivi il codice e la nuova password.';
  }

  @override
  String get forgotCode => 'Codice dell’email';

  @override
  String get forgotResend => 'Manda di nuovo';

  @override
  String get forgotWrongCode =>
      'Codice sbagliato o scaduto. Controllalo o chiedine un altro.';

  @override
  String get forgotDone => 'Password cambiata. Accedi con la nuova password.';

  @override
  String get support => 'Sostieni il progetto';

  @override
  String get supportHint =>
      'Kara-o-que? è gratuito. Se vuoi aiutare, questo apre la pagina Ko-fi nel browser';

  @override
  String get name => 'Nome';

  @override
  String get register => 'Aggiungi';

  @override
  String get noRecordings => 'Ancora nessuna registrazione';

  @override
  String get noRecordingsDetail =>
      'Attiva “Registra la mia voce” prima di cantare.';

  @override
  String get deleteRecording => 'Cancellare la registrazione?';

  @override
  String deleteRecordingDetail(String title, String when) {
    return '$title, $when. Il file sparisce per sempre; il punteggio resta nella cronologia.';
  }

  @override
  String sungFor(String time) {
    return '$time cantati';
  }

  @override
  String get lostSong => 'Manca la canzone';

  @override
  String get lostTip =>
      'La canzone non è più su questo computer. Apri la registrazione per recuperarla o per ascoltare solo la voce.';

  @override
  String get lostUnknown =>
      'Il programma non sa da quale versione di USDB viene questa canzone, quindi non può scaricarla. Puoi ascoltare solo la voce.';

  @override
  String get cantOpen => 'Impossibile aprire';

  @override
  String get openingRecording => 'Apertura della registrazione…';

  @override
  String get escGoesBack => 'Esc torna all’elenco';

  @override
  String get effectsOn => 'Effetti attivi';

  @override
  String get effectsOff => 'Effetti spenti';

  @override
  String gainNow(String db) {
    return 'Volume della voce registrata: $db dB';
  }

  @override
  String songGainNow(String db) {
    return 'Solo questa canzone: $db dB';
  }

  @override
  String get outputLost =>
      'L’uscita audio si è scollegata. Ricollegala per continuare.';

  @override
  String get musicChanged =>
      'L’audio della canzone è cambiato dopo la registrazione: la voce potrebbe essere fuori posto.';

  @override
  String get voiceEffects => 'Effetti voce';

  @override
  String get voiceEffectsHint =>
      'Valgono all’ascolto e all’esportazione. Il file registrato non cambia.';

  @override
  String get voiceGain => 'Volume della voce registrata';

  @override
  String get voiceGainHint => 'Per tutte le registrazioni';

  @override
  String get songGain => 'Volume solo per questa canzone';

  @override
  String get songGainHint => 'Si somma al volume generale, per questo utente';

  @override
  String get reverb => 'Riverbero';

  @override
  String get reverbHint => 'L’eco di una sala';

  @override
  String get room => 'Ambiente';

  @override
  String get roomSmall => 'Stanza piccola';

  @override
  String get roomStage => 'Palco';

  @override
  String get roomChurch => 'Chiesa';

  @override
  String get compression => 'Compressione';

  @override
  String get compressionHint => 'Avvicina le parti piano e forti';

  @override
  String get low => 'Bassi';

  @override
  String get mid => 'Medi';

  @override
  String get high => 'Acuti';

  @override
  String get lowCut => 'Taglia il rimbombo grave';

  @override
  String get lowCutHint => 'Toglie colpi e vibrazioni del microfono';

  @override
  String get export => 'Esporta';

  @override
  String get exported => 'Esportato';

  @override
  String get exportWhat => 'Cosa esportare';

  @override
  String get exportFormat => 'Formato';

  @override
  String get voiceAndMusic => 'Voce e musica';

  @override
  String get voiceOnly => 'Solo voce';

  @override
  String get fileVoiceAndMusic => 'voce e musica';

  @override
  String get fileVoiceOnly => 'solo voce';

  @override
  String get exportHint =>
      'Esce come sta suonando, con i volumi e gli effetti attuali.';

  @override
  String get video => 'Video';

  @override
  String get fileVideo => 'video';

  @override
  String get videoFps => 'Fotogrammi al secondo';

  @override
  String get videoFpsHint =>
      '30: file più piccolo e pronto prima; 60: movimento più fluido';

  @override
  String get videoHint =>
      'La curva, il testo e il punteggio, con i volumi e gli effetti attuali. Richiede qualche minuto.';

  @override
  String get errVideoTool => 'Esportare un video richiede UVR';

  @override
  String get errVideoToolDo =>
      'Il programma che crea l\'MP4 è incluso in Ultimate Vocal Remover. Installa UVR 6 su questo computer.';

  @override
  String timeLeft(String time) {
    return 'mancano $time';
  }

  @override
  String get showInFolder => 'Mostra nella cartella';

  @override
  String get records => 'Record';

  @override
  String get history => 'Cronologia';

  @override
  String get noRecords => 'Ancora nessun record';

  @override
  String get noRecordsDetail =>
      'Canta una canzone intera per entrare in classifica.';

  @override
  String get noSessions => 'Ancora nessuna sessione';

  @override
  String get noSessionsDetail => 'Ogni volta che canti e salvi compare qui.';

  @override
  String get recordingWasDeleted =>
      'La registrazione di questa sessione è stata cancellata.';

  @override
  String get sessionNotRecorded => 'Questa sessione non è stata registrata.';

  @override
  String get incomplete => 'Incompleta';

  @override
  String get offScores => 'Fuori classifica';

  @override
  String get oldCount => 'Calcolo vecchio';

  @override
  String get hasRecording => 'Con registrazione';

  @override
  String get catAudio => 'Audio';

  @override
  String get catMicrophone => 'Microfono e rilevamento';

  @override
  String get catVoice => 'Voce ed effetti';

  @override
  String get catVolumes => 'Volumi iniziali';

  @override
  String get catRecordings => 'Registrazioni';

  @override
  String get catSongs => 'Canzoni e separazione';

  @override
  String get catLook => 'Aspetto e lingua';

  @override
  String get catSingers => 'Utenti';

  @override
  String get noSingers => 'Ancora nessun utente';

  @override
  String get microphone => 'Microfono';

  @override
  String get output => 'Uscita audio';

  @override
  String get systemDefault => 'Predefinito di Windows';

  @override
  String get deviceOff =>
      'Non collegato ora; uso quello predefinito di Windows';

  @override
  String get delay => 'Compensazione del ritardo';

  @override
  String get delayHint =>
      'Tempo dall’uscita del suono al ritorno della tua voce. Misuralo con “Calibra audio”.';

  @override
  String delayMeasured(String when) {
    return 'Misurato il $when';
  }

  @override
  String get calibrate => 'Calibra audio';

  @override
  String get calibrateHint =>
      'Misura il ritardo con la cuffia appoggiata al microfono';

  @override
  String get calibrateSteps =>
      'Appoggia un lato della cuffia al microfono e lascia il volume di Windows a un livello normale. Suonerò brevi suoni per 14 secondi. Resta in silenzio.';

  @override
  String get calibrating =>
      'Misurazione in corso. Resta in silenzio e non muovere la cuffia.';

  @override
  String calibrated(String heard, String played) {
    return 'Il microfono ha sentito $heard suoni su $played, e il ritardo è stato stabile.';
  }

  @override
  String calibrationShaky(String heard, String played) {
    return 'Il microfono ha sentito $heard suoni su $played, ma il ritardo è variato. Avvicina la cuffia e ripeti.';
  }

  @override
  String get useThis => 'Usa questo valore';

  @override
  String get sameVolume => 'Stesso volume per tutte le canzoni';

  @override
  String get sameVolumeHint =>
      'Pareggia canzoni registrate più forti o più piano';

  @override
  String get micHeard => 'Sento la tua voce';

  @override
  String get micQuiet => 'Sotto il volume minimo: conta come silenzio';

  @override
  String get sensitivity => 'Sensibilità del microfono';

  @override
  String get sensitivityHint =>
      'Volume minimo per contare come voce. Più basso sente suoni più deboli.';

  @override
  String get anyOctave => 'Accetta qualsiasi ottava';

  @override
  String get anyOctaveHint =>
      'Cantare la stessa nota più grave o più acuta conta lo stesso';

  @override
  String get whenSinging => 'QUANDO CANTI';

  @override
  String get whenListening => 'QUANDO ASCOLTI LE REGISTRAZIONI';

  @override
  String get recordByDefault => 'Inizia con la registrazione attiva';

  @override
  String get recordByDefaultHint => 'Puoi cambiarlo prima di ogni canzone';

  @override
  String get spaceLimit => 'Spazio per le registrazioni';

  @override
  String spaceLimitHint(String mb) {
    return 'In uso $mb MB. Oltre il limite, si cancellano le più vecchie.';
  }

  @override
  String get recordingsFolder => 'Cartella delle registrazioni';

  @override
  String get exportFolder => 'Cartella di esportazione';

  @override
  String get songFolders => 'Cartella delle canzoni';

  @override
  String get songFolder => 'Cartella delle canzoni';

  @override
  String get addFolder => 'Aggiungi una cartella';

  @override
  String get addFolderHint =>
      'Una cartella con canzoni UltraStar; incluse le sottocartelle';

  @override
  String get lastFolder => 'Serve almeno una cartella di canzoni.';

  @override
  String get removeFolder => 'Togliere questa cartella dall’elenco?';

  @override
  String removeFolderDetail(String path) {
    return '$path\nNon si cancella niente dal disco.';
  }

  @override
  String get uvrMissing => 'Separa la voce dalla musica e cambia la tonalità';

  @override
  String get installed => 'Installato';

  @override
  String get notInstalled => 'Non installato';

  @override
  String get language => 'Lingua';

  @override
  String get systemLanguage => 'Come Windows';

  @override
  String get fullScreen => 'Schermo intero';

  @override
  String get fullScreenHint => 'F11 alterna su qualsiasi schermata';

  @override
  String get version => 'Versione';

  @override
  String removeSinger(String name) {
    return 'Uscire e togliere $name dalla lista?';
  }

  @override
  String get removeSingerDetail =>
      'Punteggi e registrazioni restano. Aggiungere lo stesso nome riporta tutto.';

  @override
  String get removeAccountDetail =>
      'Esce dall’account su questo PC e toglie l’utente dalla lista. Punteggi e registrazioni restano e tornano quando accedi di nuovo a quell’account.';

  @override
  String deviceOn(String name) {
    return 'Collegato: $name';
  }

  @override
  String deviceGone(String name) {
    return 'Scollegato: $name';
  }

  @override
  String get keyOriginalCurve => 'curva originale';

  @override
  String get keyDiagnostics => 'diagnostica';

  @override
  String get originalShown => 'Curva della voce originale visibile';

  @override
  String get originalHidden => 'Curva della voce originale nascosta';

  @override
  String get showOriginal => 'Mostra la curva della voce originale';

  @override
  String get showOriginalHint =>
      'C alterna durante la canzone; vale anche per le registrazioni';

  @override
  String get cover => 'Copertura';

  @override
  String get showMomentum => 'Mostra gli indicatori di slancio e copertura';

  @override
  String get showMomentumHint =>
      'Lo slancio sale a ogni riquadro preso e scende a ogni errore. La copertura è quanto degli ultimi riquadri hai cantato intonato. Non cambiano il punteggio';

  @override
  String get difficulty => 'Difficoltà degli indicatori';

  @override
  String get difficultyEasy => 'Facile';

  @override
  String get difficultyMedium => 'Medio';

  @override
  String get difficultyHard => 'Difficile';

  @override
  String get difficultyHint =>
      'Vale dalla prossima canzone e resta salvata con la sessione. Più è difficile, più devi essere intonato per salire e più costa un errore. Non cambia il punteggio';

  @override
  String get gaugeSize => 'Dimensione degli indicatori';

  @override
  String get gaugeSizeHint =>
      'Vale quando canti e quando ascolti le registrazioni';

  @override
  String get gaugeSmall => 'Piccolo';

  @override
  String get gaugeMedium => 'Medio';

  @override
  String get gaugeLarge => 'Grande';

  @override
  String get momentumCold => 'Freddo';

  @override
  String get momentumWarm => 'Si scalda';

  @override
  String get momentumHot => 'Lanciato';

  @override
  String get momentumFire => 'In fiamme!';

  @override
  String bestMomentum(String count, String level) {
    return 'Slancio massimo: $count ($level)';
  }

  @override
  String get momentumRecord => 'Record personale!';

  @override
  String get perfectRun => 'Nessun riquadro mancato!';

  @override
  String get diagQuiet => 'Troppo basso';

  @override
  String get diagNoise => 'Non periodico';

  @override
  String get diagVoice => 'Ha un’altezza';

  @override
  String get diagTooShort => 'Troppo corto';

  @override
  String get diagLevel => 'Volume';

  @override
  String get diagPeriod => 'Periodicità';

  @override
  String diagLimit(String value, String limit) {
    return '$value (limite $limit)';
  }

  @override
  String get diagAnalyzing => 'Voce originale: analisi in corso…';

  @override
  String get diagNoOriginal =>
      'Voce originale: questa canzone non ha la voce separata';

  @override
  String diagCoverage(String part) {
    return '$part della voce ha un’altezza con questi limiti';
  }

  @override
  String diagLatency(String input, String output, String delay) {
    return 'Windows: ingresso $input ms, uscita $output ms · ritardo $delay ms';
  }

  @override
  String diagFaults(String output, String mic) {
    return 'Interruzioni: $output in uscita, $mic nel microfono';
  }

  @override
  String get diagNoFaults => 'Nessuna interruzione audio';

  @override
  String diagStalls(String count) {
    return 'Schermo bloccato (oltre 0,1 s): $count';
  }

  @override
  String get diagNoStalls => 'Lo schermo non si è bloccato';

  @override
  String diagPeak(String db) {
    return 'Picco in questa canzone: $db dB (0 = satura)';
  }

  @override
  String get diagClipped => 'Saturato: abbassa il guadagno del microfono';

  @override
  String get addSongs => 'Aggiungi canzoni';

  @override
  String get keyAddSongs => 'aggiungi canzoni';

  @override
  String get addStep1 => 'Trova la canzone su USDB';

  @override
  String get addStep1Do =>
      'Il sito di UltraStar ha le note e il testo. Scarica il .txt (serve un account gratuito).';

  @override
  String get addStep2 => 'Metti il .txt nella cartella di ingresso';

  @override
  String get addStep3 => 'Prepara';

  @override
  String get addStep3Do =>
      'Il programma scarica l’audio del video YouTube indicato nel .txt e separa la voce dalla base.';

  @override
  String get openUsdb => 'Apri USDB';

  @override
  String get openInbox => 'Apri la cartella';

  @override
  String prepareN(String count) {
    return 'Prepara $count';
  }

  @override
  String get prepareNone => 'Niente da preparare';

  @override
  String get stopPreparing => 'Ferma';

  @override
  String get haveFolder => 'Hai già canzoni UltraStar su questo computer?';

  @override
  String get addSongFolder => 'Aggiungi la cartella';

  @override
  String get inboxEmpty => 'La cartella di ingresso è vuota';

  @override
  String get inboxEmptyDo => 'I .txt che metti lì compaiono qui.';

  @override
  String get issueNotASong => 'Non è una canzone UltraStar';

  @override
  String get issueNoVideo => 'Nessun link YouTube nel tag #VIDEO';

  @override
  String get issueFolderExists => 'Esiste già una cartella con questo nome';

  @override
  String get prepWaiting => 'In coda';

  @override
  String get prepReady => 'Pronta da preparare';

  @override
  String get prepDone => 'Pronta da cantare';

  @override
  String get stepStarting => 'Avvio';

  @override
  String get stepDownloader => 'Download di yt-dlp (24 MB)';

  @override
  String get stepJsEngine => 'Download di Deno (44 MB)';

  @override
  String get stepModel => 'Download del modello di separazione (913 MB)';

  @override
  String get stepDownloading => 'Download da YouTube';

  @override
  String get stepConverting => 'Conversione dell’audio';

  @override
  String get stepUpdating => 'Aggiornamento di yt-dlp';

  @override
  String get stepLoadingModel => 'Caricamento del modello di separazione';

  @override
  String get stepSeparating => 'Separazione della voce';

  @override
  String get stepSaving => 'Salvataggio di voce e base';

  @override
  String leftMinutes(String n) {
    return 'circa $n min rimanenti';
  }

  @override
  String leftSeconds(String n) {
    return 'circa $n s rimanenti';
  }

  @override
  String get uvrNeeded => 'Manca Ultimate Vocal Remover';

  @override
  String get uvrNeededDo =>
      'È lui che separa la voce dalla musica. Installa la versione 6 e torna.';

  @override
  String get uvrDownload => 'Pagina di UVR';

  @override
  String get searchAgainShort => 'Guarda di nuovo';

  @override
  String get noticeTitle => 'Prima di scaricare';

  @override
  String get noticeText =>
      'Scarica solo canzoni che hai il diritto di usare. L’audio viene da YouTube e resta su questo computer.';

  @override
  String get firstTimeTitle => 'La prima volta';

  @override
  String firstTimeText(String list) {
    return 'Il programma scaricherà dai siti ufficiali, controllando ogni file:\n$list';
  }

  @override
  String get firstTimeTools => '• yt-dlp e Deno, per leggere YouTube (68 MB)';

  @override
  String get firstTimeModel =>
      '• il modello che separa la voce (913 MB, conservato nella cartella di UVR)';

  @override
  String get continueAction => 'Continua';

  @override
  String prepFinished(String done, String failed) {
    return 'Preparazione finita: $done pronte, $failed con problemi.';
  }

  @override
  String get prepRunningExit => 'Si stanno preparando canzoni';

  @override
  String get prepRunningExitDo =>
      'Chiudere ora la interrompe. La canzone in corso torna in coda.';

  @override
  String get closeAnyway => 'Chiudi';

  @override
  String get closeProgram => 'Chiudi il programma';

  @override
  String get separationModel => 'Modello di separazione';

  @override
  String get separationModelHint =>
      'Il predefinito è MB-Roformer-Kim. Altri modelli si installano da UVR stesso.';

  @override
  String get loadingModels => 'Lettura dei modelli di UVR…';

  @override
  String defaultModel(String name) {
    return '$name (predefinito)';
  }

  @override
  String get errNoUvr => 'Manca Ultimate Vocal Remover';

  @override
  String get errNoUvrDo => 'Installa UVR 6 per separare la voce dalle canzoni.';

  @override
  String get errFolderExists => 'Esiste già una cartella con questo nome';

  @override
  String get errFolderExistsDo => 'Rinomina il .txt o la cartella esistente.';

  @override
  String get errDownload => 'Non riesco a scaricare da YouTube';

  @override
  String errDownloadDo(String detail) {
    return 'Controlla il link nel tag #VIDEO. ($detail)';
  }

  @override
  String get errSeparation => 'UVR non ha separato la voce';

  @override
  String errSeparationDo(String detail) {
    return 'Riprova o scegli un altro modello. ($detail)';
  }

  @override
  String get errNoStems => 'Questo modello non separa la voce';

  @override
  String errNoStemsDo(String detail) {
    return 'Scegli un altro modello in Impostazioni > Canzoni. ($detail)';
  }

  @override
  String get errNetwork => 'Non riesco a scaricare';

  @override
  String errNetworkDo(String detail) {
    return 'Controlla internet e riprova; ciò che è già arrivato resta. ($detail)';
  }

  @override
  String get errCorrupted =>
      'Il file scaricato non corrisponde a quello ufficiale';

  @override
  String errCorruptedDo(String detail) {
    return 'Riprova. ($detail)';
  }

  @override
  String get errDiskFull => 'Spazio su disco insufficiente';

  @override
  String errDiskFullDo(String detail) {
    return 'Libera 1,1 GB su $detail.';
  }

  @override
  String get voiceHeard =>
      'Verde: il rilevatore sente la tua voce (volume e rigore). Rosso: uno dei due l’ha bloccata.';

  @override
  String get liveMonitor => 'Sentire la mia voce nella cassa';

  @override
  String get liveMonitorHint =>
      'Ascolto dal vivo tramite l’uscita del programma, con le impostazioni di Voce ed effetti. Spegnilo se il tuo microfono ha già un ascolto proprio';

  @override
  String get liveMonitorVolume => 'Volume dell’ascolto';

  @override
  String get listenMic => 'Sentire il microfono nelle cuffie';

  @override
  String get listenMicHint =>
      'Voce pulita, senza effetti, solo finché questa schermata è aperta. Usa le cuffie: dalle casse la voce torna nel microfono e fischia';

  @override
  String get listenWithFx => 'Sentire la mia voce con gli effetti';

  @override
  String get listenWithFxHint =>
      'Canta e regola gli effetti qui sotto ascoltando il risultato, solo finché questa schermata è aperta. Usa le cuffie. Il volume della voce registrata non cambia ciò che senti qui';

  @override
  String get uvrReminderTitle =>
      'Ultimate Vocal Remover 6 non è stato installato';

  @override
  String get dontRemind => 'Non ricordarmelo più';

  @override
  String get keyMonitor => 'voce nella cassa';

  @override
  String get monitorName => 'La tua voce nella cassa';

  @override
  String get voiceFile => 'Voce da un file al posto del microfono (test)';

  @override
  String get voiceFileHint =>
      'Per confrontare versioni: la canzone suona e la voce del file viene misurata come se arrivasse dal microfono. Usa una voce esportata senza effetti che inizia con la canzone. Non registra né salva.';

  @override
  String get voiceFilePick => 'Scegli file';

  @override
  String voiceFileBadge(String name) {
    return 'Test: voce da $name (non salvato)';
  }

  @override
  String get voiceFileLoading => 'Apertura del file...';

  @override
  String get voiceFileVolume => 'Voce del file';

  @override
  String get keyGreenHits => 'colori delle note prese';

  @override
  String get greenHitsOn => 'Colori delle note prese: sì';

  @override
  String get greenHitsOff => 'Colori delle note prese: no';

  @override
  String get greenHits => 'Colori delle note prese';

  @override
  String get greenHitsHint =>
      'Dove prendi la nota, riquadro e curva vanno dall\'arancione (a mezzo semitono dalla nota) al verde (a 0,1 o meno). Disattivo, il riquadro diventa verde e la curva resta bianca. Il punteggio non cambia. L cambia durante la canzone';

  @override
  String get curveGap => 'Unisci i buchi brevi della curva';

  @override
  String get curveGapHint =>
      'I buchi di rilevamento fino a questa durata vengono uniti; 0 = la curva si interrompe a ogni buco. Non cambia il punteggio';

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
    return 'SwiftF0 $yin · volume minimo $gate dB · finestra $window · $low–$high Hz · $rate/s · centro ±$tol · ritardo $delay ms · ottava $fold';
  }

  @override
  String get foldOn => 'sì';

  @override
  String get foldOff => 'no';

  @override
  String get catOnline => 'Classifica mondiale';

  @override
  String get onlineIntro =>
      'Ogni utente accede al suo account nella schermata «Chi canta?» (E accede, C crea un account), e più persone possono essere ognuna nel proprio account su questo computer. I punteggi validi vanno nella classifica mondiale, sempre con la voce registrata, quando scegli (nel risultato o nella Cronologia) o tutti automaticamente. Lì appare solo il nome utente, mai l’email, e chi ha un account può ascoltare. Per modificare un account o uscirne, usa Impostazioni > Utenti.';

  @override
  String get onlineSignIn => 'Accedi';

  @override
  String get onlineSignInHint => 'Ho già un account';

  @override
  String get onlineSignUp => 'Crea account';

  @override
  String get onlineSignUpHint => 'Email, password e un nome utente pubblico';

  @override
  String onlineAccount(String name) {
    return 'Account: $name';
  }

  @override
  String get onlineSignOut => 'Esci';

  @override
  String get onlineSinger => 'Cantante di questo account';

  @override
  String get onlineSingerHint =>
      'I suoi punteggi validi per il record possono andare nella classifica mondiale';

  @override
  String get onlineNobody => 'Nessuno';

  @override
  String get onlineQueue => 'Coda di invio';

  @override
  String onlineQueueHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punteggi in attesa',
      one: '1 punteggio in attesa',
      zero: 'Niente in attesa',
    );
    return '$_temp0';
  }

  @override
  String get onlineSend => 'Invia ora';

  @override
  String get onlineEmail => 'Email';

  @override
  String get onlineEmailHint =>
      'Solo per accedere e recuperare la password; mai mostrata';

  @override
  String get onlinePassword => 'Password';

  @override
  String get onlinePasswordHint => 'Almeno 8 caratteri';

  @override
  String get onlineUsername => 'Nome utente';

  @override
  String get onlineUsernameRule =>
      'Da 3 a 20 lettere senza accenti, numeri, _ . o -; compare in classifica';

  @override
  String get onlineCheckEmail =>
      'Account creato. Apri l\'email di conferma e poi accedi qui.';

  @override
  String onlineSignedIn(String name) {
    return 'Accesso come $name.';
  }

  @override
  String get onlineOffline =>
      'Classifica non raggiungibile. Riprova più tardi.';

  @override
  String get onlineWrongLogin => 'Email o password errate.';

  @override
  String get onlineEmailNotConfirmed =>
      'Email non ancora confermata: apri il messaggio ricevuto.';

  @override
  String get onlineUsernameTaken => 'Questo nome utente esiste già.';

  @override
  String get onlineWeakPassword => 'Password debole: almeno 8 caratteri.';

  @override
  String get onlineEmailTaken => 'Esiste già un account con questa email.';

  @override
  String get onlineBadEmail => 'Questa email non sembra valida.';

  @override
  String get onlineTooMany => 'Troppi tentativi. Aspetta qualche minuto.';

  @override
  String get onlineOther =>
      'La classifica non l\'ha accettato ora. Riprova più tardi.';

  @override
  String get onlineAutoSend => 'Invia tutti i punteggi automaticamente';

  @override
  String get onlineAutoSendHint =>
      'Spento: vanno solo le sessioni che scegli, nel risultato o nella Cronologia. Acceso: ogni nuovo punteggio valido parte da solo, con la voce.';

  @override
  String get onlineSendThis => 'Invia alla classifica mondiale';

  @override
  String get keySendOnline => 'invia alla classifica';

  @override
  String get uploadPending =>
      'In coda per la classifica mondiale: parte quando c\'è internet';

  @override
  String get uploadSent => 'Inviato alla classifica mondiale';

  @override
  String get uploadRefused =>
      'La classifica mondiale non ha accettato questo punteggio';

  @override
  String get uploadNoAccount =>
      'Per inviarlo alla classifica mondiale, questo utente deve accedere a un account (schermata «Chi canta?», tasto E)';

  @override
  String get jumpedShort => 'Con salti';

  @override
  String get whyIncomplete =>
      'Fuori classifica: la canzone non è arrivata alla fine';

  @override
  String get whyOff =>
      'Fuori classifica: salvata fuori classifica o cantata dall\'ospite';

  @override
  String get whyOld =>
      'Fuori classifica: il punteggio viene da un vecchio calcolo';

  @override
  String get whyPractice =>
      'Fuori dalla classifica mondiale: è stato cantato meno dell\'80% della canzone';

  @override
  String get whyJumped =>
      'Fuori dalla classifica mondiale: un salto è passato sopra delle note, in avanti o indietro';

  @override
  String get uploadNotEligible =>
      'Nella classifica mondiale vanno solo punteggi completi, senza salti e non di allenamento';

  @override
  String get showPassword => 'Mostra la password';

  @override
  String get hidePassword => 'Nascondi la password';

  @override
  String get uploadNoSummary =>
      'Questa sessione è di prima della versione 0.11 e non ha il riepilogo nota per nota che la classifica mondiale controlla: non si può inviare';

  @override
  String get tabOnline => 'Mondiale';

  @override
  String get tabLocal => 'Locale';

  @override
  String get keyLocal => 'locale';

  @override
  String get keyOnline => 'mondiale';

  @override
  String get keyFilter => 'filtro';

  @override
  String get boardAll => 'Tutte';

  @override
  String get boardMine => 'Solo le mie';

  @override
  String get boardEmpty => 'Ancora nessun punteggio nella classifica mondiale';

  @override
  String get boardEmptyDetail =>
      'Canta una canzone intera e invia il punteggio per vederlo qui.';

  @override
  String get boardMineEmpty =>
      'Nessuna delle tue canzoni è nella classifica mondiale';

  @override
  String boardSingers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n persone',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String get keyOnlineSong => 'vedi nella classifica mondiale';

  @override
  String get boardNoSong =>
      'Nessuno ha ancora inviato un punteggio di questa canzone alla classifica mondiale';

  @override
  String get boardLoading => 'Caricamento della classifica mondiale…';

  @override
  String get errNameTaken => 'Questo nome è già in uso';

  @override
  String get errNameTakenDo =>
      'Un altro utente di questo computer si chiama già così. Rinominalo prima (clic destro > Rinomina).';

  @override
  String linkAsk(String user, String account) {
    return 'Collegare $user all’account $account?';
  }

  @override
  String linkAskDetail(String user, String account) {
    return 'I punteggi di $user su questo computer passano all’account $account, e il nome diventa $account. Nulla della cronologia va perso.';
  }

  @override
  String get link => 'Collega';

  @override
  String get userSignIn => 'Accedi a un account';

  @override
  String get userSignInAgain => 'Accedi di nuovo all’account';

  @override
  String get rename => 'Rinomina';

  @override
  String get keySignIn => 'accedi';

  @override
  String get keySignUp => 'crea account';

  @override
  String get keyUserMenu => 'opzioni utente';

  @override
  String get signInWithAccount => 'Accedi con un account';

  @override
  String get userOnline => 'Collegato alla classifica mondiale';

  @override
  String get onlineNoLogin =>
      'Non connesso su questo computer: i punteggi aspettano in coda';

  @override
  String get youtubeAccount => 'Account YouTube';

  @override
  String get youtubeAccountHint =>
      'Per i video con limiti di età. yt-dlp usa l\'accesso del browser solo durante il download; il programma non salva né invia nulla.';

  @override
  String get youtubeChromiumHint =>
      'Su Windows, Chrome, Edge e simili di solito bloccano la lettura. Se non funziona, usa Firefox o un file di cookie.';

  @override
  String get youtubeAccountOff => 'Disattivato';

  @override
  String get youtubeAccountFile => 'File di cookie';

  @override
  String get cookiesFile => 'File di cookie';

  @override
  String get cookiesFileHint =>
      'cookies.txt esportato dal browser con un\'estensione (formato Netscape). Nessun file scelto.';

  @override
  String get youtubeWarnTitle => 'Usare il tuo account YouTube?';

  @override
  String get youtubeWarnText =>
      'Per scaricare video con limiti di età, yt-dlp leggerà i cookie di YouTube dal browser scelto (o dal file) per ogni canzone scaricata, ed entrerà come te. Devi aver fatto l\'accesso a YouTube in quel browser, con un account maggiorenne.\n\nKara-o-que non salva, non mostra e non invia questi cookie: passano solo a yt-dlp, sul tuo computer. Danno comunque accesso al tuo account: non condividere il file di cookie.\n\nA Google non piacciono i download automatici e, in rari casi, può chiedere una verifica o limitare l\'account. Se preferisci, usa un account secondario.';

  @override
  String get useAccount => 'Usa il mio account';

  @override
  String get errAgeRestricted => 'Video con limiti di età';

  @override
  String errAgeRestrictedDo(String where) {
    return 'YouTube consente questo video solo agli account maggiorenni. Attiva “Account YouTube” in $where e riprova.';
  }

  @override
  String get errAgeAccount =>
      'YouTube l\'ha rifiutato anche con il tuo account';

  @override
  String errAgeAccountDo(String detail) {
    return 'Controlla di aver fatto l\'accesso a YouTube in quel browser, con un account maggiorenne, e riprova. ($detail)';
  }

  @override
  String get errCookies => 'Non sono riuscito a leggere il tuo account YouTube';

  @override
  String errCookiesDo(String where, String detail) {
    return 'Chiudi il browser e riprova. Chrome ed Edge su Windows di solito lo bloccano: usa Firefox o un file di cookie in $where. ($detail)';
  }

  @override
  String get createScale => 'Crea scala';

  @override
  String get keyCreateScale => 'crea scala';

  @override
  String get scaleScreen => 'Scala di esercizio';

  @override
  String get scaleIntro =>
      'Il programma suona la scala con un pianoforte e la aggiunge alle tue canzoni. I punteggi contano nelle classifiche, come per qualsiasi canzone.';

  @override
  String get scaleKind => 'Scala';

  @override
  String get scaleMajor => 'Maggiore';

  @override
  String get scaleNaturalMinor => 'Minore naturale';

  @override
  String get scaleHarmonicMinor => 'Minore armonica';

  @override
  String get scaleMelodicMinor => 'Minore melodica';

  @override
  String get scaleMelodicHint =>
      'Sale con la 6ª e la 7ª maggiori e scende come la minore naturale';

  @override
  String get scaleMajorPentatonic => 'Pentatonica maggiore';

  @override
  String get scaleMinorPentatonic => 'Pentatonica minore';

  @override
  String get scaleChromatic => 'Cromatica';

  @override
  String get scaleDorian => 'Modo dorico';

  @override
  String get scalePhrygian => 'Modo frigio';

  @override
  String get scaleLydian => 'Modo lidio';

  @override
  String get scaleMixolydian => 'Modo misolidio';

  @override
  String get scaleLocrian => 'Modo locrio';

  @override
  String get scaleTonic => 'Tonica';

  @override
  String get scaleTonicHint => 'La nota in cui la scala inizia e finisce';

  @override
  String get scaleOctave => 'Ottava';

  @override
  String get scaleOctaveHint =>
      '4 è l’ottava del do centrale. Le voci gravi di solito stanno bene in 2 e 3; quelle acute in 3 e 4';

  @override
  String get scaleSpan => 'Estensione';

  @override
  String get scaleSpanOne => '1 ottava';

  @override
  String get scaleSpanTwo => '2 ottave';

  @override
  String get scaleDirection => 'Direzione';

  @override
  String get scaleUp => 'Sale';

  @override
  String get scaleDown => 'Scende';

  @override
  String get scaleUpDown => 'Sale e scende';

  @override
  String get scaleNoteLength => 'Durata di ogni nota';

  @override
  String get scaleGap => 'Spazio tra le note';

  @override
  String get scaleGapHint =>
      'Silenzio per respirare o prepararsi alla nota successiva';

  @override
  String get scaleRepeats => 'Ripetizioni';

  @override
  String scaleSeconds(String s) {
    return '$s s';
  }

  @override
  String get scaleNotes => 'Note';

  @override
  String scaleTotal(String time) {
    return 'Durata totale: $time';
  }

  @override
  String get scaleCreate => 'Crea e apri';

  @override
  String get scaleCreating => 'Creazione della scala...';

  @override
  String get scaleCreated => 'Scala creata, è in Canzoni';

  @override
  String get scaleExisted => 'Questa scala esisteva già: la apro';

  @override
  String get scaleFolder => 'Scale di esercizio';

  @override
  String get scaleNoteNames => 'Do,Do#,Re,Re#,Mi,Fa,Fa#,Sol,Sol#,La,La#,Si';

  @override
  String get stateExercise => 'Scala di esercizio';

  @override
  String get filterExercises => 'Scale';

  @override
  String scaleTitle(String note, String scale) {
    return 'Scala $note $scale';
  }

  @override
  String get scaleSound => 'Suono';

  @override
  String get scaleSoundPiano => 'Pianoforte';

  @override
  String get scaleSoundSynth => 'Sintetizzato';

  @override
  String get scaleSoundPianoHint =>
      'Pianoforte a coda registrato (Salamander Grand Piano, di Alexander Holm, licenza CC-BY 3.0)';

  @override
  String get usdbSearch => 'Cerca su USDB';

  @override
  String get usdbIntro =>
      'Accedi con il tuo account USDB per cercare canzoni e scaricare il .txt direttamente nella cartella di ingresso.';

  @override
  String get usdbUser => 'Utente USDB';

  @override
  String get usdbPassword => 'Password';

  @override
  String get usdbRemember => 'Ricorda su questo PC';

  @override
  String get usdbRememberHint =>
      'La password resta in Gestione credenziali di Windows.';

  @override
  String get usdbSignIn => 'Accedi';

  @override
  String get usdbSignOut => 'Esci';

  @override
  String get usdbForget => 'Esci e dimentica la password';

  @override
  String usdbSignedIn(String name) {
    return 'Connesso come $name';
  }

  @override
  String get usdbCreate => 'Crea un account USDB';

  @override
  String get usdbOpenRegister => 'Registrati sul sito';

  @override
  String get usdbArtist => 'Artista';

  @override
  String get usdbTitle => 'Titolo';

  @override
  String get usdbFind => 'Cerca';

  @override
  String get usdbSearching => 'Ricerca su USDB...';

  @override
  String get usdbNoResults => 'Nessuna canzone trovata.';

  @override
  String usdbResults(String count) {
    return '$count canzoni trovate';
  }

  @override
  String get usdbDownload => 'Scarica';

  @override
  String usdbDownloaded(String file) {
    return 'Salvato nella cartella di ingresso: $file';
  }

  @override
  String get usdbDownloadedMark => 'scaricata';

  @override
  String get usdbHave => 'già scaricata';

  @override
  String get usdbSameName => 'Stesso nome tra le tue canzoni';

  @override
  String get usdbSameNameTip =>
      'Hai già una canzone con questo artista e titolo, ma non si può sapere se è questa stessa versione dell’USDB. Se è un’altra, il download avviserà che la cartella esiste già.';

  @override
  String get usdbDemo =>
      'Modalità demo: un USDB finto, niente esce da questo PC.';

  @override
  String get usdbLicenseTitle => 'Contratto di licenza USDB';

  @override
  String get usdbLicenseText =>
      'Creando l\'account accetti il contratto di licenza USDB: il sito conserva e controlla i tuoi dati e offre solo i file .txt (mai audio né video). Leggi il contratto completo sul sito prima di accettare.';

  @override
  String get usdbLicenseRead => 'Leggi il contratto sul sito';

  @override
  String get usdbAccept => 'Accetto';

  @override
  String usdbAcceptWait(String seconds) {
    return 'Accetto ($seconds)';
  }

  @override
  String get usdbEmail => 'E-mail';

  @override
  String get usdbRepeat => 'Ripeti la password';

  @override
  String get usdbPasswordsDiffer => 'Le password non coincidono.';

  @override
  String get usdbCheckMail =>
      'Account creato. Se USDB ti manda un\'e-mail, confermala e poi accedi qui.';

  @override
  String get usdbAccountCreated => 'Account creato e connesso.';

  @override
  String get usdbSigningIn => 'Accesso a USDB...';

  @override
  String get usdbFillSearch => 'Compila almeno un campo di ricerca.';

  @override
  String get errUsdbOff => 'La ricerca su USDB è disattivata';

  @override
  String get errUsdbOffDo =>
      'È stata disattivata in config.json (\"usdb\": \"enabled\").';

  @override
  String get errUsdbLogin => 'Utente o password USDB errati';

  @override
  String get errUsdbLoginDo =>
      'Controlla cosa hai scritto. È l\'account del sito USDB, non quello della classifica mondiale.';

  @override
  String get errUsdbRegister => 'USDB non ha accettato la registrazione';

  @override
  String get errUsdbRegisterDo =>
      'Il nome potrebbe essere già usato o l\'e-mail non valida. Prova un altro nome o registrati sul sito.';

  @override
  String get errUsdbSession => 'La sessione USDB è scaduta';

  @override
  String get errUsdbSessionDo => 'Accedi di nuovo al tuo account USDB.';

  @override
  String get errUsdbSite => 'Il sito USDB è cambiato';

  @override
  String get errUsdbSiteDo =>
      'Il programma non ha capito la pagina del sito e ha bisogno di un aggiornamento. La pagina è stata salvata nella cartella dei dati (usdb-paginas).';

  @override
  String get errUsdbBusy => 'USDB chiede di aspettare';

  @override
  String get errUsdbBusyDo =>
      'Troppe richieste. Aspetta qualche minuto e riprova.';

  @override
  String get errUsdbOffline => 'Nessuna risposta da USDB';

  @override
  String errUsdbOfflineDo(String detail) {
    return 'Controlla internet o riprova più tardi. ($detail)';
  }

  @override
  String get usdbPrepareNow => 'Prepara ora';

  @override
  String get usdbAutoPrepare => 'Prepara automaticamente le nuove canzoni';

  @override
  String get usdbAutoPrepareHint =>
      'Vale per le canzoni scaricate dall\'USDB e per i .txt messi nella cartella di ingresso: il programma scarica l\'audio di YouTube, separa la voce e la aggiunge alle tue canzoni, una alla volta. Una canzone fallita non viene riprovata da sola.';

  @override
  String get usdbSingReady => 'Pronta da cantare';

  @override
  String usdbSingReadyTell(String title) {
    return '$title è pronta da cantare, in Canzoni.';
  }

  @override
  String get usdbQueueTitle => 'Coda delle nuove canzoni';

  @override
  String get usdbQueueContinue => 'Continua';

  @override
  String get usdbQueueShow => 'Mostra la coda';

  @override
  String get usdbQueueHide => 'Comprimi la coda';

  @override
  String usdbQueueReady(String ready, String total) {
    return '$ready di $total pronte';
  }

  @override
  String usdbQueueFailed(String count) {
    return '$count con problemi';
  }

  @override
  String get usdbQueueClear => 'Svuota la lista';

  @override
  String get usdbQueuePaused => 'Coda ferma.';

  @override
  String get usdbQueued => 'In coda';

  @override
  String get usdbTxtDownloading => 'Download del .txt';

  @override
  String get usdbDownloadedOnly => 'Scaricata (da preparare)';

  @override
  String usdbQueueMore(String count) {
    return '+$count in coda';
  }

  @override
  String usdbSiteWait(String seconds) {
    return 'In attesa del sito ($seconds s)';
  }

  @override
  String autoManyTitle(String count) {
    return '$count canzoni in attesa nella cartella di ingresso';
  }

  @override
  String get autoManyText =>
      'Prepararle tutte ora richiede parecchio tempo (audio di YouTube e separazione della voce per ognuna). Se preferisci, rimanda e usa il pulsante Prepara quando vuoi.';

  @override
  String get autoManyYes => 'Prepara tutte';

  @override
  String get usdbWaitHint =>
      'L\'USDB chiede questa attesa prima di ogni download. Si può ridurre caricando alcune tue canzoni nel database del sito:';

  @override
  String get prepDownloaded => 'Audio scaricato, in attesa della separazione';

  @override
  String get youtubeParallel => 'Download di YouTube contemporanei';

  @override
  String get youtubeParallelHint =>
      'Mentre si separa la voce di una canzone (sempre una alla volta), l\'audio delle successive si sta già scaricando.';

  @override
  String get addStep2Usdb =>
      'Le canzoni scaricate con \"Cerca su USDB\" finiscono da sole in questa cartella.';

  @override
  String get addStep3AutoOn =>
      'Le nuove canzoni si preparano da sole. Per disattivare, vai in Impostazioni > Canzoni e separazione.';

  @override
  String get addStep3AutoOff =>
      'La preparazione automatica è disattivata. Per attivarla, vai in Impostazioni > Canzoni e separazione.';

  @override
  String get usdbMoreOptions => 'Altre opzioni di ricerca';

  @override
  String get usdbFewerOptions => 'Meno opzioni';

  @override
  String get usdbEdition => 'Edizione';

  @override
  String get usdbLanguage => 'Lingua';

  @override
  String get usdbGenre => 'Genere';

  @override
  String get usdbYear => 'Anno';

  @override
  String get usdbCreator => 'Autore';

  @override
  String get usdbSortBy => 'Ordina per';

  @override
  String get usdbOrderDefault => 'Ordine del sito';

  @override
  String get usdbOrderDate => 'Data';

  @override
  String get usdbOrderGolden => 'Note dorate';

  @override
  String get usdbOrderRating => 'Valutazione';

  @override
  String get usdbOrderViews => 'Visualizzazioni';

  @override
  String get usdbOrderLastChange => 'Ultima modifica';

  @override
  String get usdbAscending => 'Crescente';

  @override
  String get usdbDescending => 'Decrescente';

  @override
  String get usdbPerPage => 'Per pagina';

  @override
  String get usdbOnlyGolden => 'Solo con note dorate';

  @override
  String get usdbOnlyChecked => 'Solo canzoni verificate [SC]';

  @override
  String get usdbPrevPage => 'Precedente';

  @override
  String get usdbNextPage => 'Successiva';

  @override
  String usdbPage(String n) {
    return 'Pagina $n';
  }

  @override
  String get usdbSavedPassword =>
      'Password salvata in Gestione credenziali di Windows.';

  @override
  String get usdbForgetSaved => 'Dimentica la password salvata';

  @override
  String get usdbSavedNoReveal =>
      'La password salvata non viene mostrata. Cancellala e digitane un\'altra per cambiarla.';

  @override
  String get keyHear => 'ascoltare la sessione';

  @override
  String get shareAsk => 'Inviare questa sessione alla classifica mondiale?';

  @override
  String get shareDetail =>
      'Il punteggio va insieme alla tua voce registrata e alla curva di ciò che hai cantato. Chi ha un account potrà ascoltarla. La canzone non viene inviata. Senza la voce, il punteggio non va. In classifica resta solo la tua sessione migliore per ogni canzone, e puoi toglierla quando vuoi in Punteggi > Mondiale; chi l’ha già ascoltata può averne tenuto una copia.';

  @override
  String get shareWorking => 'Invio del punteggio e della voce…';

  @override
  String get shareNotBest =>
      'Hai già nella classifica mondiale un punteggio uguale o migliore per questa canzone';

  @override
  String shareBetter(Object points) {
    return 'Hai già $points punti per questa canzone nella classifica mondiale. Entra solo un punteggio più alto.';
  }

  @override
  String get shareFull =>
      'La classifica mondiale non ha più spazio. La sessione resta in coda e verrà ritentata più tardi.';

  @override
  String get hearThis => 'Ascolta questa sessione';

  @override
  String get hearNoLogin =>
      'Accedi a un account per usare questa funzione (Impostazioni > Utenti)';

  @override
  String get hearGone => 'Questa sessione non è più condivisa';

  @override
  String get hearNone =>
      'Nessuno ha ancora condiviso una sessione di questa canzone';

  @override
  String get hearWho => 'Chi ascoltare?';

  @override
  String get hearLoading => 'Scaricamento della sessione…';

  @override
  String get hearScale => 'Creazione di questa scala tra le tue canzoni…';

  @override
  String get hearMissing => 'Non hai questa canzone';

  @override
  String get hearMissingDownload =>
      'Il programma può scaricarla ora da USDB e YouTube e separare la voce. Alla fine la sessione si apre da sola. Oppure ascolta subito solo la voce, con la curva.';

  @override
  String get hearMissingUnknown =>
      'Il programma non sa da dove scaricare questa canzone: la sessione non dice quale versione di USDB è stata cantata e nessuno ha condiviso le note e il testo. Puoi ascoltare solo la voce, con la curva.';

  @override
  String get hearDownload => 'Scarica la canzone';

  @override
  String get hearOnlyVoice => 'Ascolta solo la voce';

  @override
  String get fetchTitle => 'Preparazione della canzone';

  @override
  String get fetchHint =>
      'La sessione si apre da sola quando la canzone è pronta. Se chiudi, la preparazione continua e la canzone va in Canzoni.';

  @override
  String get fetchOther =>
      'La canzone su questo computer non è la versione che è stata cantata, oppure manca l’audio. Puoi ascoltare solo la voce.';

  @override
  String get fetchLogin => 'Accedi a USDB per scaricare la canzone';

  @override
  String get fetchLoginHint =>
      'La canzone viene scaricata con il tuo account USDB. La password resta nella cassaforte di Windows.';

  @override
  String get hearVoiceOnly =>
      'Solo la voce: la canzone non è su questo computer';

  @override
  String get keyWithdraw => 'togliere dalla classifica mondiale';

  @override
  String get txtHead => 'Note e testo';

  @override
  String get txtAsk => 'Lasciare che altri cantino questa canzone?';

  @override
  String get txtDetail =>
      'Hai creato questa canzone qui. Se condividi il suo .txt, chi ascolta una sessione di questa canzone nella classifica mondiale potrà prepararla sul proprio computer. Vengono inviati le note, il testo con i tempi, il titolo, l’artista e il link di YouTube. L’audio non viene inviato: il programma di ciascuno lo scarica da YouTube. Condividi solo se puoi pubblicare questo testo. Puoi smettere quando vuoi, in Punteggi > Mondiale; chi l’ha già scaricato conserva la sua copia.';

  @override
  String get txtYes => 'Condividi';

  @override
  String get txtNo => 'Non condividere';

  @override
  String get txtDone => 'Le note e il testo sono condivisi';

  @override
  String get txtStop => 'Smetti di condividere';

  @override
  String get txtStopAsk => 'Smetti di condividere le note e il testo?';

  @override
  String get txtStopDetail =>
      'Nessun altro potrà scaricare le note e il testo che hai condiviso. Chi li ha già scaricati conserva la sua copia. Il tuo punteggio e la tua voce restano in classifica.';

  @override
  String get txtStopped => 'Le note e il testo non sono più condivisi';

  @override
  String get hearMissingMade =>
      'Chi ha creato questa canzone ha condiviso le note e il testo. Il programma può scaricare ora l’audio da YouTube e separare la voce. Alla fine la sessione si apre da sola. Oppure ascolta subito solo la voce, con la curva.';

  @override
  String get saveSend => 'Salva e invia alla classifica mondiale';

  @override
  String get saveOnly => 'Salva soltanto';

  @override
  String get keySaveSend => 'salva e invia';

  @override
  String get keySaveOnly => 'salva soltanto';

  @override
  String get shareTxtToo => 'Condividi anche le note e il testo';

  @override
  String get shareTxtWhy =>
      'Hai creato questa canzone qui: così altri possono cantarla. Vengono inviati le note, il testo, il titolo, l’artista e il link di YouTube, non l’audio. Spunta solo se puoi pubblicare questo testo.';

  @override
  String get shareNoAsk => 'Non chiedere più';

  @override
  String shareNoAskHint(String name) {
    return 'Ricorda questa risposta per l’account $name. Per cambiarla: Impostazioni > Classifica mondiale.';
  }

  @override
  String get shareNoAskLine =>
      'Va alla classifica mondiale con la tua voce, senza chiedere.';

  @override
  String get shareSettings => 'Regola';

  @override
  String get shareKeptVoice =>
      '“Salva e invia” manda il punteggio e la voce senza chiedere.';

  @override
  String get shareKeptTxt =>
      'Le note e il testo delle canzoni create qui vanno insieme.';

  @override
  String get shareKeptNoTxt =>
      'Le note e il testo delle canzoni create qui non vengono inviati.';

  @override
  String get shareAskAgain => 'Chiedi di nuovo';

  @override
  String get sentWithTxt =>
      'Inviata alla classifica mondiale, con le note e il testo';

  @override
  String get txtLater =>
      'Le note e il testo non sono partiti: condividili dopo in Punteggi > Mondiale';

  @override
  String get withdrawThis => 'Togli dalla classifica mondiale';

  @override
  String get withdrawAsk =>
      'Togliere questa sessione dalla classifica mondiale?';

  @override
  String get withdrawDetail =>
      'Il punteggio, la voce e la curva escono dalla classifica mondiale. Sul computer dove è stata cantata la sessione resta, e può essere inviata di nuovo. Se hai condiviso le note e il testo di questa canzone, vengono tolti anche quelli.';

  @override
  String get withdrawYes => 'Togli';

  @override
  String get withdrawWorking => 'Rimozione…';

  @override
  String get withdrawDone => 'La sessione è uscita dalla classifica mondiale';

  @override
  String get uploadNoRecording =>
      'Senza registrazione: il punteggio va alla classifica mondiale solo insieme alla voce. Attiva «Registra la mia voce» prima di cantare';

  @override
  String get uploadNoCurve =>
      'Registrata prima della versione 0.20, senza la curva che accompagna la voce: non si può inviare';

  @override
  String get recordNeeded =>
      'Senza registrare, il punteggio non può andare alla classifica mondiale';

  @override
  String get autoVoiceAskAll =>
      'Inviare da sole le sessioni di tutti gli account, con la voce?';

  @override
  String get autoVoiceDetailAll =>
      'Vale per tutti gli account di questo computer, anche quelli che entreranno dopo. Ogni nuovo punteggio valido va alla classifica mondiale insieme alla voce registrata, senza chiedere di nuovo. Chi ha un account potrà ascoltarla. Attivalo solo se tutti quelli che cantano qui sono d’accordo. Puoi spegnerlo in Impostazioni > Classifica mondiale e togliere una sessione in Punteggi > Mondiale.';

  @override
  String get autoVoiceYes => 'Autorizza';

  @override
  String get withdrawWho => 'Quale sessione togliere?';

  @override
  String get withdrawNone =>
      'Non hai sessioni di questa canzone nella classifica mondiale';

  @override
  String get uvrInstall => 'Installa UVR';

  @override
  String get uvrInstallTitle => 'Installa Ultimate Vocal Remover 6';

  @override
  String get uvrInstallWhy =>
      'È un programma gratuito, separato da Kara-o-que, che separa la voce dalla musica e cambia la tonalità.';

  @override
  String uvrCards(String cards) {
    return 'Scheda di questo computer: $cards. La versione consigliata è già selezionata.';
  }

  @override
  String get uvrNoCard => 'non identificata';

  @override
  String get uvrPackStandard =>
      'NVIDIA da GTX 900 a RTX 40, o nessuna scheda compatibile (1,7 GB)';

  @override
  String get uvrPackRtx50 => 'NVIDIA RTX 50 (1,9 GB)';

  @override
  String get uvrPackAmd => 'AMD Radeon RX 7000 o RX 9000 (3 GB)';

  @override
  String get uvrPackDirectMl =>
      'AMD Radeon da RX 400 a RX 6000, o Intel Arc (0,3 GB)';

  @override
  String get uvrDoubt =>
      'Nel dubbio usa la prima: senza scheda compatibile usa il processore, molto più lentamente. Una volta installato, UVR occupa vari GB.';

  @override
  String get uvrStart => 'Scarica e installa';

  @override
  String get uvrStop => 'Interrompi il download';

  @override
  String get uvrHide => 'Nascondi';

  @override
  String get uvrDownloadingHint =>
      'Puoi nascondere questa finestra e continuare a usare il programma. Alla fine il programma di installazione di UVR si apre da solo, ma mai mentre qualcuno canta.';

  @override
  String get uvrReady =>
      'Scaricato. Il programma di installazione di UVR sta per aprirsi.';

  @override
  String get uvrOpening =>
      'Apertura del programma di installazione di UVR. La sua finestra può impiegare fino a un minuto ad apparire.';

  @override
  String get uvrInstalling =>
      'Segui la finestra del programma di installazione di UVR.';

  @override
  String get uvrInstallingShow => 'Fai clic qui se non la vedi.';

  @override
  String get uvrShow => 'Mostra l\'installazione';

  @override
  String get uvrDone => 'Ultimate Vocal Remover 6 è stato installato.';

  @override
  String get uvrLine => 'Installazione di UVR';

  @override
  String get errUvrUnfinished => 'UVR non è stato installato';

  @override
  String get errUvrUnfinishedDo =>
      'Il suo programma di installazione si è chiuso prima della fine. Il download è stato conservato: riprova.';

  @override
  String get uvrReminderWhat =>
      'Serve solo per aggiungere canzoni e cambiare tonalità. Il programma sceglie la versione giusta per la tua scheda video, la scarica e apre l\'installazione.';

  @override
  String updateTitle(String version) {
    return 'C\'è una nuova versione: $version';
  }

  @override
  String updateWhat(String current, String size) {
    return 'Hai la $current. La nuova è di $size MB e la sostituisce: canzoni, punteggi, registrazioni e impostazioni restano come sono. Kara-o-que? si chiude quando si apre il programma di installazione.';
  }

  @override
  String get updateNews => 'Novità';

  @override
  String get updateLater => 'Non ora';

  @override
  String updateDownloadingHint(String version) {
    return 'Alla fine si apre il programma di installazione e Kara-o-que? si chiude. Se nascondi questa finestra, aspetta che tu faccia clic su “Versione $version” nella barra laterale.';
  }

  @override
  String updateWait(String what) {
    return 'Scaricata. Il programma di installazione aspetta la fine di: $what.';
  }

  @override
  String get updateWaitSongs => 'preparazione delle canzoni';

  @override
  String get updateWaitUvr => 'installazione di UVR';

  @override
  String get updateOpening =>
      'Apertura del programma di installazione. Kara-o-que? si chiude appena appare.';

  @override
  String updateLine(String version) {
    return 'Versione $version';
  }

  @override
  String get updateAvailable => 'Disponibile. Fai clic per installarla.';

  @override
  String get updateReady => 'Scaricata. Fai clic per installarla.';

  @override
  String get updateFailed => 'Non installata. Fai clic per riprovare.';

  @override
  String get errUpdateUnfinished => 'La nuova versione non è stata installata';

  @override
  String get errUpdateUnfinishedDo =>
      'Il programma di installazione si è chiuso prima della fine. Il download è stato conservato: riprova.';

  @override
  String get sectionSing => 'Canta';

  @override
  String get evolution => 'Progressi';

  @override
  String get keyEvolution => 'progressi';

  @override
  String get keyMeasure => 'misura';

  @override
  String get measurePoints => 'Punteggio';

  @override
  String get measureTuning => 'Intonazione';

  @override
  String get measureSung => 'Note cantate';

  @override
  String get measurePointsHint =>
      'Il punteggio di ogni volta che hai cantato, da 0 a 10.000. La linea mostra la tendenza.';

  @override
  String get measureTuningHint =>
      'Distanza tipica tra la tua voce e la nota, in cent (100 = 1 semitono). Più in alto nel grafico, più vicino alla nota.';

  @override
  String get measureSungHint =>
      'In quante note della canzone si è sentita la tua voce, intonata o no.';

  @override
  String get evolutionNow => 'Adesso, non ancora salvata';

  @override
  String get evolutionUnsaved =>
      'Salva la sessione per conservare la registrazione.';

  @override
  String get evolutionCounts => 'Conta per la linea di tendenza';

  @override
  String get evolutionHear => 'Ascolta la registrazione';

  @override
  String get evolutionEmpty => 'Ancora niente da mostrare';

  @override
  String get evolutionEmptyDo =>
      'Canta questa canzone e salva la sessione per iniziare il grafico.';

  @override
  String get evolutionNoData =>
      'Le sessioni di questa persona sono vecchie e non hanno salvato questa misura.';

  @override
  String get apartIncomplete =>
      'Fuori dalla linea: la canzone non è arrivata alla fine';

  @override
  String get apartChanged => 'Fuori dalla linea: altra tonalità o altro tempo';

  @override
  String get apartOffBoard =>
      'Fuori dalla linea: parti saltate, quindi fuori dalla classifica';

  @override
  String get apartOldCount =>
      'Fuori dalla linea: il punteggio era calcolato in un altro modo';

  @override
  String get oddNoVoice => 'Fuori dalla linea: quasi nessuna voce sentita';

  @override
  String get oddFarBelow => 'Fuori dalla linea: molto sotto le sessioni vicine';

  @override
  String get scaleRest => 'Pausa per respirare';

  @override
  String get scaleRestHint =>
      'Tra una ripetizione e l\'altra. Le scale che cambiano solo in questo condividono la stessa classifica';

  @override
  String scaleRestTitle(String s) {
    return 'pausa $s';
  }

  @override
  String get soundMode => 'Modalità audio';

  @override
  String get soundShared => 'Windows normale';

  @override
  String get soundExclusive => 'Windows esclusivo';

  @override
  String get soundSharedHint =>
      'L’audio passa da Windows insieme agli altri programmi. È quella che ritarda di più la tua voce nelle cuffie';

  @override
  String get soundExclusiveHint =>
      'Consigliata per sentire la tua voce nelle cuffie con poco ritardo. Finché è in uso, gli altri programmi restano senza audio';

  @override
  String get soundAsioHint =>
      'Per schede con un proprio driver ASIO. Con microfono e cuffie su schede diverse, dopo un po’ può comparire un fruscio: in quel caso usa l’esclusivo';

  @override
  String get soundRetry => 'Riprova';

  @override
  String get soundFallback =>
      'La modalità audio scelta nelle impostazioni non si è aperta; uso Windows normale.';

  @override
  String get soundBlock => 'Dimensione del blocco';

  @override
  String get soundBlockHint =>
      'Più è piccola, meno ritarda. Se senti fruscii o schiocchi, aumentala. Dopo averla cambiata, calibra l’audio';

  @override
  String soundSamples(String n) {
    return '$n campioni';
  }

  @override
  String get asioDriver => 'Driver ASIO';

  @override
  String get asioPanel => 'Pannello del driver';

  @override
  String get asioPanelHint =>
      'È lì che si scelgono il microfono e l’uscita usati per cantare. Attivane solo uno per tipo';

  @override
  String get asioPanelOpen => 'Apri';

  @override
  String get asioPanelFailed =>
      'Il driver non è caricato. Scegli di nuovo la modalità ASIO e riprova.';

  @override
  String get asioMissing => 'Nessun driver ASIO installato';

  @override
  String get asioMissingHint =>
      'ASIO4ALL è gratuito e funziona con quasi tutte le schede. Dopo l’installazione, questa schermata lo riconosce da sola';

  @override
  String get asioDownload => 'Scarica ASIO4ALL';

  @override
  String get outputPlaybackOnly =>
      'Solo per ascoltare le registrazioni. Quando canti vale l’uscita scelta nel pannello del driver';

  @override
  String get soundAsio => 'ASIO (avanzato)';

  @override
  String get errSoundMode => 'La modalità audio non si è aperta';

  @override
  String errSoundModeDo(String detail) {
    return 'Chiudi gli altri programmi che usano il microfono o l’uscita. Finché questa schermata è aperta continuo a riprovare; quando canti uso Windows normale. ($detail)';
  }

  @override
  String get sectionCreate => 'Crea canzoni';

  @override
  String get addReady => 'Ce l’ho già o voglio scaricarla pronta';

  @override
  String get addReadyWhat =>
      'Canzoni UltraStar già fatte: cerca su USDB, prepara i file scaricati o aggiungi una tua cartella.';

  @override
  String get addCreate => 'Crea da zero';

  @override
  String get addCreateWhat =>
      'Da un link di YouTube o da un file, più il testo. Il programma separa la voce e fa le note.';

  @override
  String get addGoOn => 'Continua da dove eri rimasto';

  @override
  String get addDraft => 'Canzone nuova, non ancora creata';

  @override
  String get crEditNotes => 'Modifica le note';

  @override
  String get crModelOnceLang =>
      'Questo download avviene solo con la prima canzone di ogni lingua. Il modello resta sul PC per le prossime.';

  @override
  String get crIntro =>
      'Trasforma una registrazione e il testo in una canzone da cantare. Il programma separa la voce, allinea ogni sillaba e ascolta l’altezza; poi puoi correggere le note.';

  @override
  String get crNew => 'Crea una canzone';

  @override
  String get crEmpty => 'Nessuna canzone creata finora';

  @override
  String get crEmptyDo => 'Fai clic su Crea una canzone per iniziare.';

  @override
  String get crOpen => 'Apri';

  @override
  String get criteria => 'Criteri dell’analisi';

  @override
  String crCriteriaChanged(String n) {
    return 'Criteri dell’analisi ($n modificati)';
  }

  @override
  String get crStageNew => 'Testo non ancora controllato';

  @override
  String get crStageLyrics => 'Controlla il testo';

  @override
  String get crStageReady => 'Pronta da cantare';

  @override
  String get crCorrected => 'Corretta a mano';

  @override
  String get crOutdated => 'Non aggiornata';

  @override
  String crRedoAll(String n) {
    return 'Rifai quelle non aggiornate ($n)';
  }

  @override
  String crRedoing(String n) {
    return 'Canzoni in coda da rifare: $n';
  }

  @override
  String get crQueued => 'In coda';

  @override
  String get crModelFit => 'Download del modello che allinea il testo';

  @override
  String get crModelListen => 'Download del modello che ascolta la voce';

  @override
  String get crModelOnce =>
      'Questo download avviene solo la prima volta. Il modello resta sul PC per le prossime canzoni.';

  @override
  String get crClear => 'Cancella tutto';

  @override
  String get crOpening => 'Caricamento del modello';

  @override
  String get crLanguage => 'Riconoscimento della lingua';

  @override
  String get crListening => 'Ascolto del testo';

  @override
  String get crAligning => 'Allineamento delle sillabe';

  @override
  String get crPitch => 'Misura dell’altezza della voce';

  @override
  String get crNotes => 'Creazione delle note';

  @override
  String crEnded(String n) {
    return 'Analisi terminate: $n. Sono in Aggiungi canzoni, Crea da zero';
  }

  @override
  String get crExitDo =>
      'Se chiudi ora, l’analisi della canzone in creazione si ferma. Alla prossima apertura puoi rifarla in Aggiungi canzoni, Crea da zero.';

  @override
  String get updateWaitCreate =>
      'Lascia finire l’analisi della canzone in creazione prima di aggiornare.';

  @override
  String get crStop => 'Ferma';

  @override
  String get crReading => 'Lettura dei dati del video…';

  @override
  String crRead(String title, String length) {
    return 'Video: $title ($length). Controlla il titolo e l’artista.';
  }

  @override
  String get crReadVideo => 'Leggi il video';

  @override
  String get crSearching => 'Ricerca del testo…';

  @override
  String get crNoLyrics =>
      'Il testo non è nel database (LRCLIB). Incollalo qui, una frase per riga. Se il titolo o l’artista è sbagliato, correggilo e fai clic su Cerca il testo.';

  @override
  String crFoundLyrics(String song, String album) {
    return 'Testo trovato su LRCLIB: $song ($album).';
  }

  @override
  String crOtherLength(String theirs, String yours) {
    return 'Attenzione: la loro registrazione dura $theirs e la tua $yours; potrebbe essere un’altra versione.';
  }

  @override
  String get crCreating => 'Copia dei file…';

  @override
  String get crCreate => 'Crea';

  @override
  String get crTitle => 'Titolo';

  @override
  String get crArtist => 'Artista';

  @override
  String get crLink => 'Link di YouTube';

  @override
  String get crOrFiles => 'Oppure scegli dei file da questo computer:';

  @override
  String get crMusicFile => 'Canzone completa';

  @override
  String get crVoiceFile => 'Solo la voce, se è già separata';

  @override
  String get crBandFile => 'Solo gli strumenti';

  @override
  String get crTakeOff => 'Togli il file';

  @override
  String get crNextField => 'campo successivo';

  @override
  String get crSongLanguage => 'Lingua della canzone';

  @override
  String get crLangAuto => 'Rileva';

  @override
  String get crLangPt => 'Portoghese';

  @override
  String get crLangEn => 'Inglese';

  @override
  String get crOrder => 'Controlla l’ordine del testo dalla voce';

  @override
  String get crOrderHint =>
      'Il programma ascolta la voce e propone il testo completo, con i ritornelli ripetuti, da controllare prima delle note';

  @override
  String get crLyrics => 'Testo';

  @override
  String get crFindLyrics => 'Cerca il testo';

  @override
  String get crLyricsHint =>
      'Leggendo il video, il programma cerca già il testo. Puoi anche incollarlo qui, una frase per riga, o fare clic su Cerca il testo. La ricerca invia a LRCLIB solo l’artista e il titolo.';

  @override
  String get crNeedsUvr =>
      'Per separare la voce dalla canzone serve UVR. Se la voce è già separata, scegli il suo file.';

  @override
  String crDownload(String size) {
    return 'Solo la prima volta il programma scarica i modelli di analisi: $size. Restano sul PC.';
  }

  @override
  String get crStart => 'Analizza';

  @override
  String get crChange => 'Cambia il testo o la lingua';

  @override
  String get crListen => 'Proponi il testo dalla voce';

  @override
  String get crListenWhat =>
      'Il programma riascolta la voce e propone il testo completo. Lo controlli prima di rifare le note.';

  @override
  String get crListenCorrected =>
      'Il programma riascolta la voce e propone il testo completo. Lo controlli prima di rifare le note, e le tue correzioni a mano restano dove vanno ancora bene.';

  @override
  String get crDiscard => 'Scarta';

  @override
  String get crDiscardWhat =>
      'Elimina questa canzone ancora senza note, con i file che il programma ha scaricato o copiato per lei.';

  @override
  String get crGoOn =>
      'Puoi continuare a usare il programma: l’analisi va avanti da sola.';

  @override
  String get crCheckWhat =>
      'Controlla il testo completo sentito dal programma: ogni frase su una riga, nell’ordine in cui è cantata. Correggi quello che serve e poi fai le note.';

  @override
  String get crChangeWhat =>
      'Cambia il testo o la lingua e rifai le note. Le correzioni a mano restano dove vanno ancora bene.';

  @override
  String get crFull => 'Testo completo, come è cantato';

  @override
  String get crWritten => 'Testo incollato da te';

  @override
  String get crMakeNotes => 'Fai le note';

  @override
  String crOtherLanguage(String language) {
    return 'La voce sembra in un’altra lingua: $language. Controlla la lingua della canzone.';
  }

  @override
  String get crEdit => 'Modifica le note';

  @override
  String get crFolder => 'Apri la cartella';

  @override
  String crKept(String kept, String dropped) {
    return 'Analisi rifatta mantenendo le note corrette a mano: $kept. Note nuove tolte perché le toccavano: $dropped.';
  }

  @override
  String crLyricsFrom(String song) {
    return 'Testo da LRCLIB: $song';
  }

  @override
  String get crUpToDate => 'Fatta con i criteri attuali';

  @override
  String get crOutdatedWhat => 'Fatta con altri criteri. Cosa è cambiato:';

  @override
  String crWas(String name, String was, String now) {
    return '$name: era $was, ora $now';
  }

  @override
  String get crModelName => 'Modello che separa la voce';

  @override
  String get crRules => 'Regole del programma: nuova versione';

  @override
  String get crAgain => 'Rifai le note';

  @override
  String get crSeparate => 'Separa di nuovo la voce';

  @override
  String get crAgainWhat =>
      'Rifare usa i criteri attuali e mantiene le note corrette a mano.';

  @override
  String get critIntro =>
      'I numeri che il programma usa per fare le note. Cambiarli non tocca le canzoni finite: appaiono come non aggiornate e cambiano solo se le rifai.';

  @override
  String get critReset => 'Riporta tutto ai valori predefiniti';

  @override
  String critUsual(String value) {
    return 'Predefinito: $value';
  }

  @override
  String get critOn => 'sì';

  @override
  String get critOff => 'no';

  @override
  String get updateSongs => 'Aggiorna l’elenco delle canzoni';

  @override
  String get noNewSongs => 'Elenco aggiornato. Nessuna canzone nuova.';

  @override
  String newSongs(String n) {
    return 'Elenco aggiornato. Canzoni nuove: $n.';
  }

  @override
  String get edMark => '(modificata)';

  @override
  String get edOutsideWhat =>
      'Il file originale non cambia. La versione modificata appare nell’elenco come un’altra canzone, con una classifica propria.';

  @override
  String get edNoVoice =>
      'Senza la voce separata non c’è la curva della voce da confrontare.';

  @override
  String get edResetOriginal => 'Torna alle note originali';

  @override
  String get edResetOriginalWhat =>
      'Toglie la versione modificata dall’elenco delle canzoni. Resta nella cartella .editadas della canzone.';

  @override
  String get edRestoreOriginal => 'Ripristina la nota originale';

  @override
  String get edWhole => 'Canzone';

  @override
  String get edOpening => 'Apertura dell’editor…';

  @override
  String get edSaved => 'Correzioni salvate';

  @override
  String get edUndo => 'Annulla';

  @override
  String get edRedo => 'Ripeti';

  @override
  String get edReset => 'Torna alle note del programma';

  @override
  String get edResetWhat =>
      'Scarta tutte le correzioni a mano di questa canzone. La versione corretta resta nella cartella .studio della canzone.';

  @override
  String get edHelp => 'Come usare l’editor';

  @override
  String get edIntro =>
      'Fai clic su una nota per correggerla. Trascinala per cambiarne l’altezza o la posizione, e le estremità per cambiare l’inizio e la fine. Un doppio clic in uno spazio vuoto crea una nota.';

  @override
  String get edHelpText =>
      'Fai clic su una nota per sceglierla. Trascina la nota per cambiarne l’altezza o la posizione; trascina le estremità per cambiare l’inizio e la fine. Un doppio clic in uno spazio vuoto crea una nota; un clic singolo porta lì la puntina.\n\nPer muoverti nella canzone, tieni premuto Maiusc e trascina, o usa Maiusc con la rotellina del mouse. La barra in alto mostra tutta la canzone.\n\nClic destro su una nota: elimina. Sul contorno punteggiato, che mostra dov’era la nota del programma: ripristina l’originale.\n\nMaschera, per ripetere un passaggio uguale: trascina in uno spazio vuoto intorno alle note, fai clic destro su una di esse e copia. Poi fai clic destro sulla nota di destinazione e incolla. La maschera è solo un disegno finché non ci fai clic destro e la applichi.\n\n“~” al posto della sillaba continua la sillaba precedente. Le fasce gialle sono punti da controllare; quando ci sono più altezze possibili, compaiono in basso scegliendo la nota. L’area verde sotto il testo è il volume della voce.';

  @override
  String get edLegendSure => 'curva: altezza affidabile';

  @override
  String get edLegendUnsure => 'curva: altezza incerta';

  @override
  String get edLegendHand => 'nota corretta a mano';

  @override
  String get edLegendGolden => 'nota dorata';

  @override
  String get edVibrato => 'vibrato';

  @override
  String get edSlideIn => 'entrata scivolata';

  @override
  String get edSlideOut => 'uscita scivolata';

  @override
  String get edSlide => 'scivolata tra note';

  @override
  String get edMelisma => 'melisma';

  @override
  String get edSteady => 'altezza stabile';

  @override
  String get edRamp => 'rampa';

  @override
  String get edOutside => 'consonante, attacco o coda';

  @override
  String get edNoPitch => 'senza intonazione';

  @override
  String get edGap => 'buco nella vocale';

  @override
  String get edBorrowed => 'altezza presa in prestito';

  @override
  String edMelody(String name) {
    return 'melodia $name';
  }

  @override
  String edVoted(String n) {
    return 'note per votazione: $n';
  }

  @override
  String get edPlay => 'Riproduci';

  @override
  String edSpeed(String value) {
    return 'Velocità $value';
  }

  @override
  String get edNextDoubt => 'Prossimo punto da controllare';

  @override
  String get edNoDoubts => 'Niente da controllare in questa canzone.';

  @override
  String get edVoice => 'Voce';

  @override
  String get edNotes => 'Note';

  @override
  String get edMusic => 'Strumenti';

  @override
  String get edDoubts => 'Da controllare';

  @override
  String get edRecognised => 'Riconosciuto';

  @override
  String get edVolume => 'Volume della voce';

  @override
  String get edScale => 'Note della scala';

  @override
  String edScaleOf(String key) {
    return 'Scala di $key';
  }

  @override
  String get edMajor => 'maggiore';

  @override
  String get edMinor => 'minore';

  @override
  String get edSyllable => 'Sillaba';

  @override
  String get edWordEnd => 'fine parola';

  @override
  String get edLineStart => 'inizia una frase';

  @override
  String get edNormal => 'Normale';

  @override
  String get edGolden => 'Dorata';

  @override
  String get edFreestyle => 'Libera';

  @override
  String get edRap => 'Rap';

  @override
  String get edHear => 'Ascolta la nota';

  @override
  String get edSemitoneDown => '− semitono';

  @override
  String get edSemitoneUp => '+ semitono';

  @override
  String get edOctaveDown => '− ottava';

  @override
  String get edOctaveUp => '+ ottava';

  @override
  String get edOptions => 'Altezza dubbia. Opzioni:';

  @override
  String get edOwn => 'Quella del programma';

  @override
  String edCheck(String why) {
    return 'Da controllare: $why.';
  }

  @override
  String get edGuessed => 'altezza presa da un’altra nota';

  @override
  String get edPlacement => 'allineamento incerto della sillaba';

  @override
  String get edOctave => 'l’ottava potrebbe essere sbagliata';

  @override
  String get edUnsure => 'poca intonazione in questo punto';

  @override
  String edGroup(String n) {
    return 'Note nella selezione: $n. Fai clic destro su una di esse per copiarle come maschera.';
  }

  @override
  String edMaskCopy(String n) {
    return 'Copia come maschera ($n)';
  }

  @override
  String edMaskCopied(String n) {
    return 'Note nella maschera: $n. Fai clic destro sulla nota di destinazione per incollare.';
  }

  @override
  String get edMaskPaste => 'Incolla qui la maschera';

  @override
  String get edMaskPitches => 'Applica le altezze';

  @override
  String get edMaskAll => 'Applica altezze e durate';

  @override
  String get edMaskKeep => 'Mantieni le altezze originali';

  @override
  String get edMaskFollow => 'Segui l’altezza della destinazione';

  @override
  String get edMaskRemove => 'Togli la maschera';

  @override
  String edMaskApplied(String n) {
    return 'Maschera applicata. Note: $n.';
  }

  @override
  String get edRestore => 'Ripristina l’originale del programma';

  @override
  String get edTooShort => 'Questa nota è troppo corta per dividerla.';

  @override
  String get edIsLast => 'Questa è l’ultima nota.';

  @override
  String get edIsFirst => 'Questa è la prima nota.';

  @override
  String get edNextPhrase =>
      'La nota successiva inizia un’altra frase. Prima togli la spunta a “inizia una frase” su quella nota.';

  @override
  String get edThisPhrase =>
      'Questa nota inizia un’altra frase. Prima togli la spunta a “inizia una frase”.';

  @override
  String get edNeedsOne => 'La canzone ha bisogno di almeno una nota.';

  @override
  String get edNoRoom => 'Qui non c’è spazio per una nota.';

  @override
  String get edSplit => 'dividi';

  @override
  String get edKeyPlay => 'riproduci';

  @override
  String get edKeyPhrase => 'frase';

  @override
  String get edKeyNote => 'nota';

  @override
  String get edKeyPitch => 'altezza';

  @override
  String get edKeyPrevious => 'unisci alla precedente';

  @override
  String get edKeyNext => 'unisci alla successiva';

  @override
  String get edKeyDoubt => 'controlla';

  @override
  String get edKeyHear => 'ascolta';

  @override
  String get errCreateText => 'Mancano dati della canzone';

  @override
  String get errCreateTextDo => 'Compila il titolo, l’artista e il testo.';

  @override
  String get errCreateAudio => 'Manca l’audio';

  @override
  String get errCreateAudioDo =>
      'Incolla il link di YouTube o scegli un file audio.';

  @override
  String get errNotAVideo => 'Link non riconosciuto';

  @override
  String get errNotAVideoDo => 'Usa il link di un video di YouTube.';

  @override
  String get errLanguage => 'Lingua non riconosciuta';

  @override
  String get errLanguageDo => 'Scegli portoghese o inglese e riprova.';

  @override
  String get errNoNotes => 'Nessuna nota trovata';

  @override
  String get errNoNotesDo =>
      'Controlla che il testo sia quello di questa registrazione e che nell’audio ci sia una voce che canta.';

  @override
  String get errBadNotes => 'Le note non si possono salvare così';

  @override
  String errBadNotesDo(String detail) {
    return 'Annulla l’ultima modifica e riprova. ($detail)';
  }

  @override
  String get errSongBusy => 'Il programma sta già lavorando a una canzone';

  @override
  String get errSongBusyDo => 'Aspetta che finisca, o fermala, e riprova.';

  @override
  String get errAnalysis => 'L’analisi non è riuscita';

  @override
  String errAnalysisDo(String detail) {
    return 'Riprova. ($detail)';
  }

  @override
  String get critOrder =>
      'Ordine del testo\nhear_level|Volume minimo della voce|x tipico|Sotto questo valore è silenzio, per tagliare la registrazione in parti\nhear_pause|Pausa che separa le parti|s|\nhear_min|Parte minima|s|Le parti di voce più corte vengono ignorate\nhear_join|Unisci le parti vicine|s|Se tra loro c’è meno di questo, diventano una sola\nhear_max|Parte massima|s|La trascrizione ascolta fino a 30 s alla volta\nhear_cut|Dove tagliare una parte lunga||Nel punto più basso dopo questa frazione del massimo\nhear_pad|Margine intorno a ogni parte|s|\norder_jump|Costo di uscire dall’ordine|parole|Di saltare a un’altra riga invece di seguire il testo\norder_extra|Costo di una parola sentita fuori dal testo|parole|\norder_miss|Costo di una parola del testo non sentita|parole|\norder_unlike|Rigore nel confronto delle parole||Più alto = più severo';

  @override
  String get critSyllables =>
      'Sillabe\nsyl_moby|Inglese: dizionario Moby||Divide come un dizionario di pronuncia (a-lone)\nsyl_plural|Inglese: plurale con Moby||Una parola che esiste solo senza la s finale si divide come la base (a-toms)\nsyl_cmu|Inglese: conteggio di CMUdict||Corregge la sillabazione secondo la pronuncia (wan-ted)\nsyl_suffix|Inglese: es, ed, e finali uniti||L’ultimo pezzo senza suono di vocale si attacca alla sillaba precedente\nsyl_left|Minimo a inizio parola|lettere|Nella sillabazione\nsyl_right|Minimo a fine parola|lettere|Nella sillabazione';

  @override
  String get critAlign =>
      'Allineamento\nalign_filler|Costo della voce fuori dal testo||Più alto = resiste di più a lasciare voce senza testo (grida, coro)\nalign_loud|Volume per normalizzare|x picco|\nalign_chunk|Audio ascoltato alla volta|s|Più lungo usa più memoria della scheda video\nalign_pad|Margine extra su ogni lato|s|';

  @override
  String get critPitch =>
      'Volume e rilevatori\nvoice_level|Volume minimo della voce|x tipico|Sotto questo valore è silenzio\nlevel_window|Finestra del volume|campioni|A 16 kHz\nlevel_typical|Volume tipico (percentile)|%|\nyin_threshold|Soglia di YIN||Secondo rilevatore. Più alta = più copertura e più errori di ottava\nyin_window|Finestra di YIN|campioni|A 16 kHz';

  @override
  String get critEdges =>
      'Inizio e fine\nonset|Anticipa la nota|s|Negativo anticipa: la rete segna il testo poco dopo l’inizio della voce\ncoda_keep|La consonante finale intonata conta||m, n, l cantate entrano nell’altezza\ncoda_tone|Suono dopo la consonante finale||Frazione minima con altezza affidabile\ncoda_min|Vocale minima prima della consonante finale|s|\nquiet_len|Silenzio che chiude la nota|s|\nquiet_rel|Silenzio relativo|x picco|Anche un volume sotto questa frazione del picco della sillaba è silenzio\nquiet_after|Vocale minima prima del silenzio|s|\ndip_db|Ritorno più debole dopo un avvallamento|dB|Una voce che torna più debole di tanto è una voce di sottofondo. 0 = spento\ndip_rel|Fondo dell’avvallamento|x picco|\ndip_window|Finestra dopo l’avvallamento|s|';

  @override
  String get critHeight =>
      'Altezza\nconf|Certezza minima del rilevatore||Solo i punti con questa certezza entrano nell’altezza\nsmooth|Levigatura della curva|frame|Mediana, in frame di 10 ms\nattack|Attacco ignorato|s|Inizio della vocale che non entra nell’altezza\nattack_min|Vocale minima per ignorare l’attacco|s|\nmin_voiced|Intonazione minima nella sillaba|s|Con meno di questo resta senza intonazione\nquantile|Quantile dell’altezza||L’altezza della nota è questo quantile dei punti (0,5 = mediana)\nsnap|Preferenza per la scala della canzone|semitono|Costo di una nota fuori scala. 0 = nessuna preferenza\nfuse|Combina i rilevatori||La nostra nota, quella di SwiftF0 e quella di YIN competono in ogni pezzo';

  @override
  String get critSplit =>
      'Dividere e unire\nsplit_cost|Costo per nota in più||Più alto = meno divisioni\nmin_piece|Durata minima di ogni pezzo|s|\nmin_diff|Differenza minima tra pezzi|semitono|I vicini più vicini di così diventano uno\nflat|Oscillazione massima di un’altezza stabile|semitono|Ciò che oscilla di più è una rampa e si unisce a un vicino\nmax_join|Salto che non si unisce mai|semitono|';

  @override
  String get critVibrato =>
      'Vibrato\nvibrato|Riconosci il vibrato||Un’oscillazione rapida intorno a una media diventa la media\nvib_min_hz|Frequenza minima|Hz|\nvib_max_hz|Frequenza massima|Hz|\nvib_window|Finestra di analisi|s|\nvib_cycles|Oscillazioni minime|cicli|\nvib_share|Parte dell’oscillazione nella banda||Frazione dell’energia tra le due frequenze\nvib_min|Ampiezza minima|semitono|Sotto questo valore è rumore del rilevatore\nvib_max|Ampiezza massima|semitono|Sopra questo valore è un trillo o un cambio di nota';

  @override
  String get critRepeats =>
      'Righe ripetute\nrep_vote|Votazione tra righe con la stessa melodia||La maggioranza corregge la nota che stona\nrep_match|Contorno uguale||Frazione sulla stessa nota perché due righe siano gemelle\nrep_cover|Contorno con nota in entrambe||Frazione minima del tempo\nrep_len|Durate simili||Rapporto minimo tra le durate delle due righe\nrep_votes|Voti minimi||Contando la riga stessa';

  @override
  String get critSlides =>
      'Scivolate e melisma\nslide_end|Ignora l’uscita||La voce che scende o sale alla fine della nota non entra nell’altezza\nslide_rate|Velocità minima della scivolata|semitoni/s|\nslide_min|Ampiezza minima della scivolata|semitono|\nslide_max|Durata massima della scivolata|s|\nslide_edge|Bordo della nota|s|Una scivolata più vicina di così all’estremità è un’entrata o un’uscita\nmel_len|Melisma: durata minima|s|Si vede solo nell’editor; non cambia le note\nmel_range|Melisma: estensione minima|semitoni|';

  @override
  String get critFill =>
      'Senza intonazione\nfill_second|Usa il secondo rilevatore (YIN)||\nfill_conf|Certezza minima di YIN||\nfill_level|Volume minimo per YIN|x minimo|Frazione del volume minimo della voce\nfill_min|Durata minima con altezza YIN nella sillaba|s|\nfill_spread|Dispersione massima di YIN|semitono|Tra i quartili dell’altezza\nfill_repeat|Copia da un’altra ripetizione della riga||Prima di copiare dalle vicine';

  @override
  String get critOctave =>
      'Ottava\noct_pair|Vicine simili|semitono|Le due devono distare meno di questo l’una dall’altra\noct_tol|Tolleranza dopo il cambio di ottava|semitono|\noct_far|Distanza che fa sospettare dell’ottava|semitono|';

  @override
  String get critFile =>
      'File\nbpm|BPM del file||Risoluzione del tempo: ogni battito dura 15/BPM s (400 = 37,5 ms)';

  @override
  String get critReview =>
      'Punti da controllare\nrev_conf|Poca intonazione nella sillaba||Una certezza sotto questo valore diventa un punto da controllare\nrev_align|Allineamento incerto||Una fiducia nell’allineamento sotto questo valore diventa un punto da controllare\nrev_bonus|Margine sulla fiducia nell’allineamento||Le viene sommato nel calcolo della certezza\nrev_apart|Differenza dall’altra ripetizione|semitono|Offre opzioni solo se la nota differisce più di questo\nrev_min|Sillaba minima per avere opzioni|s|\nrev_low|Opzione bassa (percentile)|%|\nrev_high|Opzione alta (percentile)|%|\nrev_points|Punti minimi per un’opzione|frame|';

  @override
  String get edKeyDelete => 'elimina';

  @override
  String get edKeyUndo => 'annulla';

  @override
  String get edKeyRedo => 'ripeti';
}
