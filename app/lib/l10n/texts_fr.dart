// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class TextsFr extends Texts {
  TextsFr([String locale = 'fr']) : super(locale);

  @override
  String get sectionLibrary => 'Chansons';

  @override
  String get sectionRecordings => 'Enregistrements';

  @override
  String get sectionScores => 'Scores';

  @override
  String get sectionSettings => 'Réglages';

  @override
  String get currentSinger => 'Utilisateur actuel';

  @override
  String removedOld(String count) {
    return 'Pour rester dans la limite, j’ai supprimé les enregistrements les plus anciens : $count.';
  }

  @override
  String get sessionSaved => 'Session enregistrée.';

  @override
  String get space => 'Espace';

  @override
  String get keyChoose => 'choisir';

  @override
  String get keySinger => 'utilisateur';

  @override
  String get keyListen => 'écouter';

  @override
  String get keyListenRecording => 'écouter l’enregistrement';

  @override
  String get keyDelete => 'supprimer';

  @override
  String get keyRemove => 'retirer';

  @override
  String get keyBack => 'retour';

  @override
  String get keyRecords => 'records';

  @override
  String get keyHistory => 'historique';

  @override
  String get keyPause => 'pause';

  @override
  String get keyLine => 'ligne';

  @override
  String get keyYourVoice => 'votre voix';

  @override
  String get keyMusic => 'musique';

  @override
  String get keyOriginal => 'voix originale';

  @override
  String get keyEffects => 'effets';

  @override
  String get keyAdjust => 'régler';

  @override
  String get keyExport => 'exporter';

  @override
  String get keyCategory => 'catégorie';

  @override
  String get keyCategories => 'catégories';

  @override
  String get keySetting => 'réglage';

  @override
  String get keySettings => 'réglages';

  @override
  String get keyCalibrate => 'calibrer';

  @override
  String get keyNextField => 'champ suivant';

  @override
  String get keyRecord => 'enregistrer';

  @override
  String get keyContinue => 'continuer';

  @override
  String get keySing => 'chanter';

  @override
  String get keyTone => 'tonalité';

  @override
  String get keySpeed => 'tempo';

  @override
  String get keyChangeSong => 'changer de chanson';

  @override
  String get keyOpen => 'ouvrir';

  @override
  String get keySearch => 'chercher';

  @override
  String get keySave => 'enregistrer';

  @override
  String get keySaveOff => 'enregistrer hors classement';

  @override
  String get keyDiscard => 'abandonner';

  @override
  String get keySingAgain => 'rechanter';

  @override
  String get keyToLibrary => 'retour aux chansons';

  @override
  String get keySaveAndBack => 'enregistrer et revenir';

  @override
  String get keyLouder => 'plus fort';

  @override
  String get keyStop => 'arrêter';

  @override
  String get keyChooseSinger => 'choisir l’utilisateur';

  @override
  String get keyNewSinger => 'nouvel utilisateur';

  @override
  String get music => 'Musique';

  @override
  String get originalVoice => 'Voix originale';

  @override
  String get yourVoice => 'Votre voix';

  @override
  String get muted => 'muet';

  @override
  String get pause => 'Pause';

  @override
  String get goOn => 'Continuer';

  @override
  String get cancel => 'Annuler';

  @override
  String get back => 'Retour';

  @override
  String get close => 'Fermer';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get delete => 'Supprimer';

  @override
  String get remove => 'Retirer';

  @override
  String get change => 'Changer';

  @override
  String get choose => 'Choisir';

  @override
  String get start => 'Commencer';

  @override
  String get repeat => 'Recommencer';

  @override
  String get everyone => 'Tous';

  @override
  String singerPicked(String name, String count) {
    return 'Utilisateur : $name ($count)';
  }

  @override
  String get singerSearch => 'Chercher un utilisateur';

  @override
  String get singerNotFound => 'Aucun utilisateur avec ce nom';

  @override
  String get singersAway => 'Ne sont plus dans Utilisateurs';

  @override
  String get keySingerList => 'liste des utilisateurs';

  @override
  String get noSinger => 'Sans utilisateur';

  @override
  String toneShort(String tone) {
    return 'tonalité $tone';
  }

  @override
  String get audioIsBack =>
      'Le son est revenu. Appuyez sur Espace pour continuer.';

  @override
  String get micLevel => 'Niveau du micro';

  @override
  String get step1 => 'Qui chante';

  @override
  String get step2 => 'Chanson';

  @override
  String get step3 => 'Avant de chanter';

  @override
  String get errUnknown => 'Un problème est survenu';

  @override
  String get errNoMic => 'Aucun micro trouvé';

  @override
  String get errNoMicDo => 'Branchez un micro et réessayez.';

  @override
  String get errNoOutput => 'Aucune sortie audio trouvée';

  @override
  String get errNoOutputDo =>
      'Branchez un casque ou des enceintes et réessayez.';

  @override
  String get errAudio => 'Le micro ou la sortie audio ne s’est pas ouvert';

  @override
  String errAudioDo(String detail) {
    return 'Fermez les autres programmes qui utilisent peut-être le son et réessayez. ($detail)';
  }

  @override
  String get errSong => 'Impossible de lire le fichier de cette chanson';

  @override
  String get errSongDo =>
      'Son .txt ne s’ouvre pas ou n’est pas au format UltraStar.';

  @override
  String errSongLine(String line) {
    return 'Il y a une erreur à la ligne $line de son .txt.';
  }

  @override
  String get errMusicMissing =>
      'L’audio de cette chanson n’est pas dans le dossier';

  @override
  String get errMusicMissingDo =>
      'Le .txt indique un fichier qui n’est pas à côté de lui.';

  @override
  String get errMusic => 'Impossible d’ouvrir l’audio de cette chanson';

  @override
  String errMusicDo(String detail) {
    return 'Le fichier est peut-être abîmé ou dans un format inconnu. ($detail)';
  }

  @override
  String get errName => 'Le nom manque';

  @override
  String get errNameDo => 'Tapez un nom pour l’utilisateur.';

  @override
  String get errNewer => 'Vos données viennent d’une version plus récente';

  @override
  String get errNewerDo => 'Mettez Kara-o-que? à jour pour les ouvrir.';

  @override
  String get errStorage => 'Impossible d’enregistrer ou de lire les données';

  @override
  String errStorageDo(String detail) {
    return 'Vérifiez l’espace libre sur le disque. ($detail)';
  }

  @override
  String get errTool => 'Changer la tonalité demande UVR';

  @override
  String get errToolDo =>
      'Installez Ultimate Vocal Remover sur cet ordinateur, ou chantez dans la tonalité d’origine.';

  @override
  String get errTone => 'Impossible de changer la tonalité';

  @override
  String errToneDo(String detail) {
    return 'Chantez dans la tonalité d’origine ou réessayez. ($detail)';
  }

  @override
  String get errCancelled => 'Annulé';

  @override
  String get errCancelledDo => 'Rien n’a été modifié.';

  @override
  String get errVoice => 'Le fichier de l’enregistrement manque';

  @override
  String get errVoiceDo =>
      'La voix enregistrée n’est plus dans le dossier. Le score reste dans l’historique.';

  @override
  String get errExport => 'Impossible d’exporter';

  @override
  String errExportDo(String detail) {
    return 'Vérifiez l’espace libre et le dossier d’export. ($detail)';
  }

  @override
  String get errNotHeard => 'Le micro n’a pas entendu les sons';

  @override
  String get errNotHeardDo =>
      'Collez l’écouteur contre le micro, montez le volume et réessayez.';

  @override
  String get songRecord => 'Record de la chanson';

  @override
  String get goldenNotes => 'Notes dorées';

  @override
  String get openingSong => 'Ouverture de la chanson…';

  @override
  String get recordMyVoice => 'Enregistrer ma voix';

  @override
  String recordLimit(String mb, String count) {
    return 'La limite est de $mb Mo : à l’enregistrement, je supprime les plus anciens ($count).';
  }

  @override
  String get recordHint =>
      'Garde votre voix, sans la musique, pour l’écouter plus tard.';

  @override
  String get volumes => 'VOLUMES';

  @override
  String get guideHint => 'Un guide discret en fond';

  @override
  String get noVocal => 'Cette chanson n’a pas la voix séparée';

  @override
  String get deviceFallback =>
      'L’appareil choisi dans les réglages n’est pas branché ; j’utilise celui de Windows par défaut.';

  @override
  String get changeSong => 'Changer de chanson';

  @override
  String get sing => 'Chanter';

  @override
  String get tone => 'Tonalité';

  @override
  String get toneOriginal => 'Originale';

  @override
  String toneValue(String tone) {
    return '$tone demi-tons';
  }

  @override
  String toneValueOne(String tone) {
    return '$tone demi-ton';
  }

  @override
  String get toneHint =>
      'Plus grave ou plus aigu ; hors de l\'original, le score reste seulement dans l\'historique';

  @override
  String get toneSlow =>
      'La première fois dans cette tonalité, la préparation prend environ une minute';

  @override
  String get toneNoTool => 'Demande Ultimate Vocal Remover installé';

  @override
  String preparingTone(String tone) {
    return 'Préparation de la chanson en tonalité $tone…';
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
      'Plus lent ou plus rapide ; hors de l\'original, le score reste seulement dans l\'historique';

  @override
  String get speedSlow =>
      'La première fois à ce tempo, la préparation prend environ une minute';

  @override
  String speedShort(String percent) {
    return 'tempo $percent %';
  }

  @override
  String preparingSpeed(String percent) {
    return 'Préparation de la chanson à $percent % du tempo…';
  }

  @override
  String preparingBoth(String tone, String percent) {
    return 'Préparation de la chanson en tonalité $tone à $percent % du tempo…';
  }

  @override
  String get changedOffBoard =>
      'Tonalité ou tempo changé : seulement dans l\'historique, hors classement';

  @override
  String get filterAll => 'Toutes';

  @override
  String get filterReady => 'Prêtes';

  @override
  String get filterDuets => 'Duos';

  @override
  String get filterNever => 'Jamais chantées';

  @override
  String get filterRecord => 'Avec record';

  @override
  String get songBroken =>
      'Le .txt de cette chanson a une erreur et ne s’ouvre pas.';

  @override
  String get songNoAudio =>
      'L’audio de cette chanson n’est pas dans son dossier.';

  @override
  String get searchingSongs => 'Recherche des chansons…';

  @override
  String get searchHint => 'Chercher par titre, artiste ou paroles (Ctrl+F)';

  @override
  String get noSongs => 'Pas encore de chansons';

  @override
  String noSongsDetail(String folders) {
    return 'Mettez des chansons UltraStar (.txt et audio) dans :\n$folders';
  }

  @override
  String get searchAgain => 'Chercher à nouveau';

  @override
  String get nothingFound => 'Aucune chanson trouvée';

  @override
  String get colSong => 'CHANSON';

  @override
  String get colLength => 'DURÉE';

  @override
  String get colRecord => 'RECORD';

  @override
  String get colState => 'ÉTAT';

  @override
  String get stateReady => 'Prête';

  @override
  String get stateNoSplit => 'Sans voix séparée';

  @override
  String get stateNoAudio => 'Sans audio';

  @override
  String get stateBroken => 'Erreur dans le .txt';

  @override
  String duetBy(String artist) {
    return '$artist · duo';
  }

  @override
  String get incompleteSong => 'Chanson incomplète';

  @override
  String jumped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Vous avez sauté $n fois',
      one: 'Vous avez sauté un passage',
    );
    return '$_temp0';
  }

  @override
  String get practice => 'Entraînement';

  @override
  String newRecord(String name) {
    return 'Nouveau record : $name';
  }

  @override
  String get completeSong => 'Chanson entière';

  @override
  String aboveRecord(String difference, String best) {
    return '+$difference au-dessus du record précédent ($best)';
  }

  @override
  String belowRecord(String difference, String best) {
    return 'À $difference de votre record ($best)';
  }

  @override
  String get notesInTune => 'Notes justes';

  @override
  String get golden => 'Dorées';

  @override
  String get partSung => 'Partie chantée';

  @override
  String get toLibrary => 'Retour aux chansons';

  @override
  String get saveOn => 'Enregistrer au classement';

  @override
  String get save => 'Enregistrer';

  @override
  String get saveOff => 'Enregistrer hors classement';

  @override
  String get discard => 'Abandonner';

  @override
  String get singAgain => 'Rechanter';

  @override
  String get saving => 'Enregistrement…';

  @override
  String get savedBoth => 'Score et enregistrement sauvegardés.';

  @override
  String get savedScore => 'Score sauvegardé.';

  @override
  String get saveBothHint =>
      'Sauvegarder garde le score et l’enregistrement de votre voix.';

  @override
  String get saveScoreHint =>
      'Cette fois n’a pas été enregistrée ; sauvegarder garde le score.';

  @override
  String get none => 'Aucune';

  @override
  String ofTotal(String part, String total) {
    return '$part sur $total';
  }

  @override
  String get noGolden => 'Cette chanson n’en a pas';

  @override
  String ofYourPoints(String points) {
    return '$points de vos points';
  }

  @override
  String get averageTuning => 'Justesse moyenne';

  @override
  String get noNoteInTune => 'Aucune note juste';

  @override
  String get wellCentered => 'Bien centrée';

  @override
  String get nearCenter => 'Près du centre';

  @override
  String get onTheEdge => 'Au bord des notes';

  @override
  String get bestLine => 'Meilleure ligne';

  @override
  String get noneYet => 'Aucune pour l’instant';

  @override
  String get length => 'Durée';

  @override
  String get wholeSong => 'Chanson entière';

  @override
  String get stoppedEarly => 'Arrêtée avant la fin';

  @override
  String get songScores => 'SCORES DE CETTE CHANSON';

  @override
  String get nobodyYet => 'Personne n’a encore chanté cette chanson en entier.';

  @override
  String get pointsCaps => 'POINTS';

  @override
  String get recordingNow => 'enregistrement';

  @override
  String get recordingFailed => 'l’enregistrement a échoué';

  @override
  String goldenCount(String hit, String total) {
    return 'Dorées $hit / $total';
  }

  @override
  String get perfect => 'Parfait !';

  @override
  String get great => 'Très bien !';

  @override
  String get good => 'Bien !';

  @override
  String get almost => 'Presque !';

  @override
  String get enterShowsResult => 'Entrée affiche le résultat';

  @override
  String get audioOff => 'Le son a été déconnecté';

  @override
  String get paused => 'En pause';

  @override
  String get audioOffDetail =>
      'Le micro ou la sortie audio a été débranché. Rebranchez-le : la chanson reprend au début de la ligne.';

  @override
  String get stopDetail =>
      'Une chanson arrêtée en route reste dans l’historique mais ne compte pas comme record.';

  @override
  String get nothingSung => 'Vous n’avez encore rien chanté.';

  @override
  String get discardAndLeave => 'Abandonner et quitter';

  @override
  String get leave => 'Quitter';

  @override
  String get saveAndLeave => 'Enregistrer et quitter';

  @override
  String get restart => 'Recommencer';

  @override
  String get whoSings => 'Qui chante ?';

  @override
  String toSing(String title, String artist) {
    return 'Pour chanter $title, de $artist.';
  }

  @override
  String sessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions',
      one: '1 session',
      zero: 'N’a jamais chanté',
    );
    return '$_temp0';
  }

  @override
  String sessionsAndRecord(String sessions, String record) {
    return '$sessions · record $record';
  }

  @override
  String get newSinger => 'Nouvel utilisateur';

  @override
  String get newUserAccount =>
      'Chaque personne chante avec son propre compte : les scores y sont gardés et peuvent aller au classement mondial. Seul le nom d’utilisateur y apparaît, jamais l’email.';

  @override
  String get newUserMany =>
      'Contrairement à la plupart des programmes, ici plusieurs personnes peuvent rester connectées en même temps, chacune dans son compte. Chacune se connecte une fois ; ensuite il suffit de choisir sa carte avant de chanter, sans déconnecter personne.';

  @override
  String get guest => 'Invité';

  @override
  String get guestHint => 'Sans compte · historique seulement';

  @override
  String get guestOffBoard =>
      'Invité : le score reste seulement dans l’historique, hors de tout classement';

  @override
  String get country => 'Pays';

  @override
  String get countryHint =>
      'Le drapeau apparaît à côté de votre nom dans le classement mondial';

  @override
  String get countrySearch => 'Chercher un pays';

  @override
  String get countryNone => 'Aucun pays';

  @override
  String accountTitle(String name) {
    return 'Compte $name';
  }

  @override
  String get accountHint =>
      'Nom d’utilisateur, email, mot de passe, pays ou supprimer le compte';

  @override
  String get accountEdit => 'Modifier le compte';

  @override
  String get accountUsername => 'Changer le nom d’utilisateur';

  @override
  String accountUsernameDone(String name) {
    return 'Vous êtes maintenant $name dans le classement mondial, aussi pour les anciens scores.';
  }

  @override
  String get accountEmail => 'Changer l’email';

  @override
  String accountEmailIntro(String email) {
    return 'Actuel : $email. Nous envoyons un lien au nouvel email (et un autre à l’actuel) ; le changement ne vaut qu’après confirmation.';
  }

  @override
  String get accountNewEmail => 'Nouvel email';

  @override
  String get accountEmailSend => 'Envoyer le lien';

  @override
  String accountEmailSent(String email) {
    return 'Lien envoyé à $email. Tant que vous n’avez pas confirmé, le compte garde l’email actuel.';
  }

  @override
  String get accountPassword => 'Changer le mot de passe';

  @override
  String get accountCurrentPassword => 'Mot de passe actuel';

  @override
  String get accountNewPassword => 'Nouveau mot de passe';

  @override
  String get accountPasswordDone => 'Mot de passe changé.';

  @override
  String get accountSamePassword =>
      'Le nouveau mot de passe est identique à l’actuel.';

  @override
  String get accountDelete => 'Supprimer le compte';

  @override
  String get accountDeleteHint =>
      'Supprime le compte et tous vos scores du classement mondial. Irréversible';

  @override
  String get accountDeleteGo => 'Supprimer';

  @override
  String accountDeleteAsk(String name) {
    return 'Supprimer le compte $name ?';
  }

  @override
  String get accountDeleteDetail =>
      'Le compte, le nom d’utilisateur et tous les scores et toutes les voix envoyés au classement mondial sont supprimés pour toujours. Sur cet ordinateur, l’utilisateur reste, avec l’historique et les enregistrements, mais sans compte.';

  @override
  String get accountDeletePassword => 'Tapez le mot de passe pour confirmer.';

  @override
  String get accountDeleted =>
      'Compte supprimé. L’utilisateur reste sur cet ordinateur, sans compte.';

  @override
  String get forgotPassword => 'Mot de passe oublié';

  @override
  String get forgotIntro =>
      'Tapez l’email du compte. Nous envoyons un code pour créer un nouveau mot de passe ici même.';

  @override
  String get forgotSend => 'Envoyer le code';

  @override
  String forgotSent(String email) {
    return 'Si $email a un compte, le code arrive dans un instant (regardez aussi les spams). Tapez le code et le nouveau mot de passe.';
  }

  @override
  String get forgotCode => 'Code de l’email';

  @override
  String get forgotResend => 'Renvoyer';

  @override
  String get forgotWrongCode =>
      'Code faux ou expiré. Vérifiez-le ou demandez-en un autre.';

  @override
  String get forgotDone =>
      'Mot de passe changé. Connectez-vous avec le nouveau mot de passe.';

  @override
  String get support => 'Soutenir le projet';

  @override
  String get supportHint =>
      'Kara-o-que? est gratuit. Si vous voulez aider, cela ouvre la page Ko-fi dans le navigateur';

  @override
  String get name => 'Nom';

  @override
  String get register => 'Ajouter';

  @override
  String get noRecordings => 'Pas encore d’enregistrements';

  @override
  String get noRecordingsDetail =>
      'Activez « Enregistrer ma voix » avant de chanter.';

  @override
  String get deleteRecording => 'Supprimer l’enregistrement ?';

  @override
  String deleteRecordingDetail(String title, String when) {
    return '$title, $when. Le fichier disparaît pour de bon ; le score reste dans l’historique.';
  }

  @override
  String sungFor(String time) {
    return '$time chantées';
  }

  @override
  String get lostSong => 'Chanson absente';

  @override
  String get lostTip =>
      'La chanson n’est plus sur cet ordinateur. Ouvrez l’enregistrement pour la récupérer ou écouter seulement la voix.';

  @override
  String get lostUnknown =>
      'Le programme ne sait pas de quelle version USDB vient cette chanson, il ne peut donc pas la télécharger. Vous pouvez écouter seulement la voix.';

  @override
  String get cantOpen => 'Impossible d’ouvrir';

  @override
  String get openingRecording => 'Ouverture de l’enregistrement…';

  @override
  String get escGoesBack => 'Échap revient à la liste';

  @override
  String get effectsOn => 'Effets activés';

  @override
  String get effectsOff => 'Effets désactivés';

  @override
  String gainNow(String db) {
    return 'Volume de la voix enregistrée : $db dB';
  }

  @override
  String songGainNow(String db) {
    return 'Cette chanson seulement : $db dB';
  }

  @override
  String get outputLost =>
      'La sortie audio a été débranchée. Rebranchez-la pour continuer.';

  @override
  String get musicChanged =>
      'L’audio de la chanson a changé après l’enregistrement : la voix peut être décalée.';

  @override
  String get voiceEffects => 'Effets de voix';

  @override
  String get voiceEffectsHint =>
      'S’appliquent à l’écoute et à l’export. Le fichier enregistré ne change pas.';

  @override
  String get voiceGain => 'Volume de la voix enregistrée';

  @override
  String get voiceGainHint => 'Pour tous les enregistrements';

  @override
  String get songGain => 'Volume pour cette chanson seulement';

  @override
  String get songGainHint => 'S’ajoute au volume général, pour cet utilisateur';

  @override
  String get reverb => 'Réverbération';

  @override
  String get reverbHint => 'L’écho d’une salle';

  @override
  String get room => 'Salle';

  @override
  String get roomSmall => 'Petite salle';

  @override
  String get roomStage => 'Scène';

  @override
  String get roomChurch => 'Église';

  @override
  String get compression => 'Compression';

  @override
  String get compressionHint => 'Rapproche les passages doux et forts';

  @override
  String get low => 'Graves';

  @override
  String get mid => 'Médiums';

  @override
  String get high => 'Aigus';

  @override
  String get lowCut => 'Couper le grondement grave';

  @override
  String get lowCutHint => 'Enlève les chocs et vibrations du micro';

  @override
  String get export => 'Exporter';

  @override
  String get exported => 'Exporté';

  @override
  String get exportWhat => 'Quoi exporter';

  @override
  String get exportFormat => 'Format';

  @override
  String get voiceAndMusic => 'Voix et musique';

  @override
  String get voiceOnly => 'Voix seule';

  @override
  String get fileVoiceAndMusic => 'voix et musique';

  @override
  String get fileVoiceOnly => 'voix seule';

  @override
  String get exportHint =>
      'Sort tel que ça joue, avec les volumes et effets actuels.';

  @override
  String get video => 'Vidéo';

  @override
  String get fileVideo => 'vidéo';

  @override
  String get videoFps => 'Images par seconde';

  @override
  String get videoFpsHint =>
      '30 : fichier plus petit, prêt plus tôt ; 60 : mouvement plus fluide';

  @override
  String get videoHint =>
      'La courbe, les paroles et le score, avec les volumes et effets actuels. Cela prend quelques minutes.';

  @override
  String get errVideoTool => 'Exporter une vidéo demande UVR';

  @override
  String get errVideoToolDo =>
      'Le programme qui crée le MP4 est fourni avec Ultimate Vocal Remover. Installez UVR 6 sur cet ordinateur.';

  @override
  String timeLeft(String time) {
    return 'encore $time';
  }

  @override
  String get showInFolder => 'Afficher dans le dossier';

  @override
  String get records => 'Records';

  @override
  String get history => 'Historique';

  @override
  String get noRecords => 'Pas encore de records';

  @override
  String get noRecordsDetail =>
      'Chantez une chanson entière pour entrer au classement.';

  @override
  String get noSessions => 'Pas encore de sessions';

  @override
  String get noSessionsDetail =>
      'Chaque fois que vous chantez et enregistrez apparaît ici.';

  @override
  String get recordingWasDeleted =>
      'L’enregistrement de cette session a été supprimé.';

  @override
  String get sessionNotRecorded => 'Cette session n’a pas été enregistrée.';

  @override
  String get incomplete => 'Incomplète';

  @override
  String get offScores => 'Hors classement';

  @override
  String get oldCount => 'Ancien calcul';

  @override
  String get hasRecording => 'A un enregistrement';

  @override
  String get catAudio => 'Audio';

  @override
  String get catMicrophone => 'Micro et détection';

  @override
  String get catVoice => 'Voix et effets';

  @override
  String get catVolumes => 'Volumes de départ';

  @override
  String get catRecordings => 'Enregistrements';

  @override
  String get catSongs => 'Chansons et séparation';

  @override
  String get catLook => 'Apparence et langue';

  @override
  String get catSingers => 'Utilisateurs';

  @override
  String get noSingers => 'Pas encore d’utilisateurs';

  @override
  String get microphone => 'Micro';

  @override
  String get output => 'Sortie audio';

  @override
  String get systemDefault => 'Par défaut de Windows';

  @override
  String get deviceOff =>
      'Pas branché maintenant ; j’utilise celui de Windows par défaut';

  @override
  String get delay => 'Compensation du retard';

  @override
  String get delayHint =>
      'Temps entre la sortie du son et le retour de votre voix. Mesurez-le avec « Calibrer le son ».';

  @override
  String delayMeasured(String when) {
    return 'Mesuré le $when';
  }

  @override
  String get calibrate => 'Calibrer le son';

  @override
  String get calibrateHint => 'Mesure le retard avec l’écouteur collé au micro';

  @override
  String get calibrateSteps =>
      'Collez un côté du casque contre le micro et laissez le volume de Windows à un niveau normal. Je joue de courts sons pendant 14 secondes. Restez silencieux.';

  @override
  String get calibrating =>
      'Mesure en cours. Restez silencieux et ne bougez pas le casque.';

  @override
  String calibrated(String heard, String played) {
    return 'Le micro a entendu $heard sons sur $played, et le retard était stable.';
  }

  @override
  String calibrationShaky(String heard, String played) {
    return 'Le micro a entendu $heard sons sur $played, mais le retard a varié. Rapprochez le casque et recommencez.';
  }

  @override
  String get useThis => 'Utiliser cette valeur';

  @override
  String get sameVolume => 'Même volume pour toutes les chansons';

  @override
  String get sameVolumeHint =>
      'Égalise les chansons enregistrées plus fort ou plus doucement';

  @override
  String get micHeard => 'J’entends votre voix';

  @override
  String get micQuiet => 'Sous le volume minimum : compte comme silence';

  @override
  String get sensitivity => 'Sensibilité du micro';

  @override
  String get sensitivityHint =>
      'Volume minimum pour compter comme voix. Plus bas entend des sons plus faibles.';

  @override
  String get anyOctave => 'Accepter n’importe quelle octave';

  @override
  String get anyOctaveHint =>
      'Chanter la même note plus grave ou plus aiguë compte aussi';

  @override
  String get whenSinging => 'EN CHANTANT';

  @override
  String get whenListening => 'EN ÉCOUTANT LES ENREGISTREMENTS';

  @override
  String get recordByDefault => 'Commencer avec l’enregistrement activé';

  @override
  String get recordByDefaultHint =>
      'Vous pouvez le changer avant chaque chanson';

  @override
  String get spaceLimit => 'Espace pour les enregistrements';

  @override
  String spaceLimitHint(String mb) {
    return '$mb Mo utilisés. Au-delà de la limite, les plus anciens sont supprimés.';
  }

  @override
  String get recordingsFolder => 'Dossier des enregistrements';

  @override
  String get exportFolder => 'Dossier d’export';

  @override
  String get songFolders => 'Dossier des chansons';

  @override
  String get songFolder => 'Dossier des chansons';

  @override
  String get addFolder => 'Ajouter un dossier';

  @override
  String get addFolderHint =>
      'Un dossier de chansons UltraStar ; les sous-dossiers sont inclus';

  @override
  String get lastFolder => 'Il faut au moins un dossier de chansons.';

  @override
  String get removeFolder => 'Retirer ce dossier de la liste ?';

  @override
  String removeFolderDetail(String path) {
    return '$path\nRien n’est supprimé du disque.';
  }

  @override
  String get uvrMissing => 'Sépare la voix de la musique et change la tonalité';

  @override
  String get installed => 'Installé';

  @override
  String get notInstalled => 'Non installé';

  @override
  String get language => 'Langue';

  @override
  String get systemLanguage => 'Comme Windows';

  @override
  String get fullScreen => 'Plein écran';

  @override
  String get fullScreenHint => 'F11 bascule sur n’importe quel écran';

  @override
  String get version => 'Version';

  @override
  String removeSinger(String name) {
    return 'Déconnecter et retirer $name de la liste ?';
  }

  @override
  String get removeSingerDetail =>
      'Les scores et les enregistrements sont gardés. Ajouter le même nom ramène tout.';

  @override
  String get removeAccountDetail =>
      'Déconnecte le compte sur ce PC et retire l’utilisateur de la liste. Les scores et les enregistrements sont gardés et reviennent quand vous vous reconnectez à ce compte.';

  @override
  String deviceOn(String name) {
    return 'Branché : $name';
  }

  @override
  String deviceGone(String name) {
    return 'Débranché : $name';
  }

  @override
  String get keyOriginalCurve => 'courbe originale';

  @override
  String get keyDiagnostics => 'diagnostic';

  @override
  String get originalShown => 'Courbe de la voix originale affichée';

  @override
  String get originalHidden => 'Courbe de la voix originale masquée';

  @override
  String get showOriginal => 'Afficher la courbe de la voix originale';

  @override
  String get showOriginalHint =>
      'C bascule pendant la chanson ; vaut aussi pour les enregistrements';

  @override
  String get cover => 'Couverture';

  @override
  String get showMomentum => 'Afficher les cadrans d’élan et de couverture';

  @override
  String get showMomentumHint =>
      'L’élan monte à chaque case réussie et baisse à chaque erreur. La couverture indique quelle part des dernières cases vous avez chantée juste. Ils ne changent pas le score';

  @override
  String get difficulty => 'Difficulté des cadrans';

  @override
  String get difficultyEasy => 'Facile';

  @override
  String get difficultyMedium => 'Moyen';

  @override
  String get difficultyHard => 'Difficile';

  @override
  String get difficultyHint =>
      'Vaut dès la prochaine chanson et reste enregistrée avec la session. Plus c’est difficile, plus il faut chanter juste pour monter et plus une erreur coûte. Ne change pas le score';

  @override
  String get gaugeSize => 'Taille des cadrans';

  @override
  String get gaugeSizeHint =>
      'Vaut pour le chant et l’écoute des enregistrements';

  @override
  String get gaugeSmall => 'Petit';

  @override
  String get gaugeMedium => 'Moyen';

  @override
  String get gaugeLarge => 'Grand';

  @override
  String get momentumCold => 'Froid';

  @override
  String get momentumWarm => 'Ça chauffe';

  @override
  String get momentumHot => 'Lancé';

  @override
  String get momentumFire => 'En feu !';

  @override
  String bestMomentum(String count, String level) {
    return 'Meilleur élan : $count ($level)';
  }

  @override
  String get momentumRecord => 'Record personnel !';

  @override
  String get perfectRun => 'Aucune case ratée !';

  @override
  String get diagQuiet => 'Trop faible';

  @override
  String get diagNoise => 'Pas périodique';

  @override
  String get diagVoice => 'A une hauteur';

  @override
  String get diagTooShort => 'Trop court';

  @override
  String get diagLevel => 'Volume';

  @override
  String get diagPeriod => 'Périodicité';

  @override
  String diagLimit(String value, String limit) {
    return '$value (limite $limit)';
  }

  @override
  String get diagAnalyzing => 'Voix originale : analyse…';

  @override
  String get diagNoOriginal =>
      'Voix originale : cette chanson n’a pas la voix séparée';

  @override
  String diagCoverage(String part) {
    return '$part de la voix a une hauteur avec ces limites';
  }

  @override
  String diagLatency(String input, String output, String delay) {
    return 'Windows : entrée $input ms, sortie $output ms · retard $delay ms';
  }

  @override
  String diagFaults(String output, String mic) {
    return 'Coupures : $output en sortie, $mic au micro';
  }

  @override
  String get diagNoFaults => 'Aucune coupure de son';

  @override
  String diagStalls(String count) {
    return 'Écran figé (plus de 0,1 s) : $count';
  }

  @override
  String get diagNoStalls => 'L’écran ne s’est pas figé';

  @override
  String diagPeak(String db) {
    return 'Crête dans cette chanson : $db dB (0 = sature)';
  }

  @override
  String get diagClipped => 'Saturé : baissez le gain du micro';

  @override
  String get addSongs => 'Ajouter des chansons';

  @override
  String get keyAddSongs => 'ajouter des chansons';

  @override
  String get addStep1 => 'Trouvez la chanson sur USDB';

  @override
  String get addStep1Do =>
      'Le site UltraStar a les notes et les paroles. Téléchargez le .txt (un compte gratuit est nécessaire).';

  @override
  String get addStep2 => 'Mettez le .txt dans le dossier d’entrée';

  @override
  String get addStep3 => 'Préparer';

  @override
  String get addStep3Do =>
      'Le programme télécharge l’audio de la vidéo YouTube indiquée dans le .txt et sépare la voix de l’instrumental.';

  @override
  String get openUsdb => 'Ouvrir USDB';

  @override
  String get openInbox => 'Ouvrir le dossier';

  @override
  String prepareN(String count) {
    return 'Préparer $count';
  }

  @override
  String get prepareNone => 'Rien à préparer';

  @override
  String get stopPreparing => 'Arrêter';

  @override
  String get haveFolder =>
      'Vous avez déjà des chansons UltraStar sur cet ordinateur ?';

  @override
  String get addSongFolder => 'Ajouter le dossier';

  @override
  String get inboxEmpty => 'Le dossier d’entrée est vide';

  @override
  String get inboxEmptyDo => 'Les .txt que vous y mettez apparaissent ici.';

  @override
  String get issueNotASong => 'Pas une chanson UltraStar';

  @override
  String get issueNoVideo => 'Pas de lien YouTube dans la balise #VIDEO';

  @override
  String get issueFolderExists => 'Un dossier de ce nom existe déjà';

  @override
  String get prepWaiting => 'En attente';

  @override
  String get prepReady => 'Prête à préparer';

  @override
  String get prepDone => 'Prête à chanter';

  @override
  String get stepStarting => 'Démarrage';

  @override
  String get stepDownloader => 'Téléchargement de yt-dlp (24 Mo)';

  @override
  String get stepJsEngine => 'Téléchargement de Deno (44 Mo)';

  @override
  String get stepModel => 'Téléchargement du modèle de séparation (913 Mo)';

  @override
  String get stepDownloading => 'Téléchargement depuis YouTube';

  @override
  String get stepConverting => 'Conversion de l’audio';

  @override
  String get stepUpdating => 'Mise à jour de yt-dlp';

  @override
  String get stepLoadingModel => 'Chargement du modèle de séparation';

  @override
  String get stepSeparating => 'Séparation de la voix';

  @override
  String get stepSaving => 'Enregistrement de la voix et de l’instrumental';

  @override
  String leftMinutes(String n) {
    return 'environ $n min restantes';
  }

  @override
  String leftSeconds(String n) {
    return 'environ $n s restantes';
  }

  @override
  String get uvrNeeded => 'Ultimate Vocal Remover manque';

  @override
  String get uvrNeededDo =>
      'C’est lui qui sépare la voix de la musique. Installez la version 6 et revenez.';

  @override
  String get uvrDownload => 'Page d’UVR';

  @override
  String get searchAgainShort => 'Chercher encore';

  @override
  String get noticeTitle => 'Avant de télécharger';

  @override
  String get noticeText =>
      'Ne téléchargez que des chansons que vous avez le droit d’utiliser. L’audio vient de YouTube et reste sur cet ordinateur.';

  @override
  String get firstTimeTitle => 'La première fois';

  @override
  String firstTimeText(String list) {
    return 'Le programme va télécharger depuis les sites officiels, en vérifiant chaque fichier :\n$list';
  }

  @override
  String get firstTimeTools => '• yt-dlp et Deno, pour lire YouTube (68 Mo)';

  @override
  String get firstTimeModel =>
      '• le modèle qui sépare la voix (913 Mo, gardé dans le dossier d’UVR)';

  @override
  String get continueAction => 'Continuer';

  @override
  String prepFinished(String done, String failed) {
    return 'Préparation terminée : $done prêtes, $failed avec des problèmes.';
  }

  @override
  String get prepRunningExit => 'Des chansons sont en préparation';

  @override
  String get prepRunningExitDo =>
      'Fermer maintenant l’arrête. La chanson en cours retourne dans la file.';

  @override
  String get closeAnyway => 'Fermer';

  @override
  String get closeProgram => 'Fermer le programme';

  @override
  String get separationModel => 'Modèle de séparation';

  @override
  String get separationModelHint =>
      'Par défaut, MB-Roformer-Kim. Les autres modèles s’installent par UVR lui-même.';

  @override
  String get loadingModels => 'Lecture des modèles d’UVR…';

  @override
  String defaultModel(String name) {
    return '$name (par défaut)';
  }

  @override
  String get errNoUvr => 'Ultimate Vocal Remover manque';

  @override
  String get errNoUvrDo => 'Installez UVR 6 pour séparer la voix des chansons.';

  @override
  String get errFolderExists => 'Un dossier de ce nom existe déjà';

  @override
  String get errFolderExistsDo => 'Renommez le .txt ou le dossier existant.';

  @override
  String get errDownload => 'Impossible de télécharger depuis YouTube';

  @override
  String errDownloadDo(String detail) {
    return 'Vérifiez le lien de la balise #VIDEO. ($detail)';
  }

  @override
  String get errSeparation => 'UVR n’a pas séparé la voix';

  @override
  String errSeparationDo(String detail) {
    return 'Réessayez ou choisissez un autre modèle. ($detail)';
  }

  @override
  String get errNoStems => 'Ce modèle ne sépare pas la voix';

  @override
  String errNoStemsDo(String detail) {
    return 'Choisissez un autre modèle dans Réglages > Chansons. ($detail)';
  }

  @override
  String get errNetwork => 'Impossible de télécharger';

  @override
  String errNetworkDo(String detail) {
    return 'Vérifiez internet et réessayez ; ce qui est déjà arrivé est gardé. ($detail)';
  }

  @override
  String get errCorrupted =>
      'Le fichier téléchargé ne correspond pas à l’officiel';

  @override
  String errCorruptedDo(String detail) {
    return 'Réessayez. ($detail)';
  }

  @override
  String get errDiskFull => 'Pas assez d’espace disque';

  @override
  String errDiskFullDo(String detail) {
    return 'Libérez 1,1 Go sur $detail.';
  }

  @override
  String get voiceHeard =>
      'Vert : le détecteur entend votre voix (volume et rigueur). Rouge : l’un des deux l’a bloquée.';

  @override
  String get liveMonitor => 'Entendre ma voix dans l’enceinte';

  @override
  String get liveMonitorHint =>
      'Retour en direct par la sortie du programme, avec les réglages de Voix et effets. Désactivez-le si votre micro a déjà son propre retour';

  @override
  String get liveMonitorVolume => 'Volume du retour';

  @override
  String get listenMic => 'Entendre le micro dans le casque';

  @override
  String get listenMicHint =>
      'Voix propre, sans effets, seulement tant que cet écran est ouvert. Utilisez un casque : sur les enceintes, la voix revient dans le micro et siffle';

  @override
  String get listenWithFx => 'Entendre ma voix avec les effets';

  @override
  String get listenWithFxHint =>
      'Chantez et réglez les effets ci-dessous en écoutant le résultat, seulement tant que cet écran est ouvert. Utilisez un casque. Le volume de la voix enregistrée ne change pas ce que vous entendez ici';

  @override
  String get uvrReminderTitle =>
      'Ultimate Vocal Remover 6 n’a pas été installé';

  @override
  String get dontRemind => 'Ne plus me le rappeler';

  @override
  String get keyMonitor => 'voix sur l’enceinte';

  @override
  String get monitorName => 'Votre voix sur l’enceinte';

  @override
  String get voiceFile => 'Voix d’un fichier à la place du micro (test)';

  @override
  String get voiceFileHint =>
      'Pour comparer des versions : la chanson joue et la voix du fichier est mesurée comme si elle venait du micro. Utilisez une voix exportée sans effets, qui commence avec la chanson. Rien n’est enregistré.';

  @override
  String get voiceFilePick => 'Choisir un fichier';

  @override
  String voiceFileBadge(String name) {
    return 'Test : voix de $name (non enregistré)';
  }

  @override
  String get voiceFileLoading => 'Ouverture du fichier...';

  @override
  String get voiceFileVolume => 'Voix du fichier';

  @override
  String get keyGreenHits => 'couleurs de réussite';

  @override
  String get greenHitsOn => 'Couleurs de réussite : oui';

  @override
  String get greenHitsOff => 'Couleurs de réussite : non';

  @override
  String get greenHits => 'Couleurs de réussite';

  @override
  String get greenHitsHint =>
      'Là où vous êtes juste, la case et la courbe vont de l’orange (à un quart de ton de la note) au vert (à 0,1 demi-ton ou moins). Désactivé, la case devient verte et la courbe reste blanche. Le score ne change pas. L bascule pendant la chanson';

  @override
  String get curveGap => 'Relier les courts trous de la courbe';

  @override
  String get curveGapHint =>
      'Les trous de détection jusqu\'à cette durée sont reliés ; 0 = la courbe se coupe à chaque trou. Ne change pas le score';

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
    return 'SwiftF0 $yin · volume minimal $gate dB · fenêtre $window · $low–$high Hz · $rate/s · réussite ±$tol · délai $delay ms · octave $fold';
  }

  @override
  String get foldOn => 'oui';

  @override
  String get foldOff => 'non';

  @override
  String get catOnline => 'Classement mondial';

  @override
  String get onlineIntro =>
      'Chaque utilisateur se connecte à son compte sur l’écran « Qui chante ? » (E se connecte, C crée un compte), et plusieurs personnes peuvent être chacune dans son compte sur cet ordinateur. Les scores valables vont au classement mondial, toujours avec la voix enregistrée, quand vous choisissez (sur l’écran de résultat ou dans l’Historique) ou tous automatiquement. Seul le nom d’utilisateur y apparaît, jamais l’email, et toute personne ayant un compte peut écouter. Pour modifier un compte ou s’en déconnecter, utilisez Réglages > Utilisateurs.';

  @override
  String get onlineSignIn => 'Se connecter';

  @override
  String get onlineSignInHint => 'J\'ai déjà un compte';

  @override
  String get onlineSignUp => 'Créer un compte';

  @override
  String get onlineSignUpHint =>
      'E-mail, mot de passe et un nom d\'utilisateur public';

  @override
  String onlineAccount(String name) {
    return 'Compte : $name';
  }

  @override
  String get onlineSignOut => 'Se déconnecter';

  @override
  String get onlineSinger => 'Chanteur de ce compte';

  @override
  String get onlineSingerHint =>
      'Ses scores qui comptent pour le record peuvent aller au classement mondial';

  @override
  String get onlineNobody => 'Aucun';

  @override
  String get onlineQueue => 'File d\'envoi';

  @override
  String onlineQueueHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n scores en attente',
      one: '1 score en attente',
      zero: 'Rien en attente',
    );
    return '$_temp0';
  }

  @override
  String get onlineSend => 'Envoyer';

  @override
  String get onlineEmail => 'E-mail';

  @override
  String get onlineEmailHint =>
      'Seulement pour se connecter et retrouver le mot de passe ; jamais affiché';

  @override
  String get onlinePassword => 'Mot de passe';

  @override
  String get onlinePasswordHint => 'Au moins 8 caractères';

  @override
  String get onlineUsername => 'Nom d\'utilisateur';

  @override
  String get onlineUsernameRule =>
      '3 à 20 lettres sans accent, chiffres, _ . ou - ; affiché dans le classement';

  @override
  String get onlineCheckEmail =>
      'Compte créé. Ouvrez l\'e-mail de confirmation, puis connectez-vous ici.';

  @override
  String onlineSignedIn(String name) {
    return 'Connecté en tant que $name.';
  }

  @override
  String get onlineOffline => 'Classement injoignable. Réessayez plus tard.';

  @override
  String get onlineWrongLogin => 'E-mail ou mot de passe incorrect.';

  @override
  String get onlineEmailNotConfirmed =>
      'E-mail pas encore confirmé : ouvrez le message reçu.';

  @override
  String get onlineUsernameTaken => 'Ce nom d\'utilisateur existe déjà.';

  @override
  String get onlineWeakPassword =>
      'Mot de passe faible : au moins 8 caractères.';

  @override
  String get onlineEmailTaken => 'Un compte existe déjà avec cet e-mail.';

  @override
  String get onlineBadEmail => 'Cet e-mail ne semble pas valide.';

  @override
  String get onlineTooMany => 'Trop de tentatives. Attendez quelques minutes.';

  @override
  String get onlineOther =>
      'Le classement n\'a pas accepté pour l\'instant. Réessayez plus tard.';

  @override
  String get onlineAutoSend => 'Envoyer tous les scores automatiquement';

  @override
  String get onlineAutoSendHint =>
      'Désactivé : seules les sessions que vous choisissez partent, sur l\'écran de résultat ou dans l\'Historique. Activé : chaque nouveau score qui compte part tout seul, avec la voix.';

  @override
  String get onlineSendThis => 'Envoyer au classement mondial';

  @override
  String get keySendOnline => 'envoyer au classement';

  @override
  String get uploadPending =>
      'En attente pour le classement mondial : part dès qu\'il y a internet';

  @override
  String get uploadSent => 'Envoyé au classement mondial';

  @override
  String get uploadRefused => 'Le classement mondial n\'a pas accepté ce score';

  @override
  String get uploadNoAccount =>
      'Pour l’envoyer au classement mondial, cet utilisateur doit se connecter à un compte (écran « Qui chante ? », touche E)';

  @override
  String get jumpedShort => 'Avec des sauts';

  @override
  String get whyIncomplete =>
      'Hors classement : la chanson n\'est pas allée jusqu\'au bout';

  @override
  String get whyOff =>
      'Hors classement : enregistrée hors classement ou chantée par l\'invité';

  @override
  String get whyOld => 'Hors classement : le score vient d\'un ancien calcul';

  @override
  String get whyPractice =>
      'Hors classement mondial : moins de 80 % de la chanson a été chantée';

  @override
  String get whyJumped =>
      'Hors classement mondial : un saut est passé par-dessus des notes, en avant ou en arrière';

  @override
  String get uploadNotEligible =>
      'Seuls les scores complets, sans saut et hors entraînement, vont au classement mondial';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get uploadNoSummary =>
      'Cette session date d\'avant la version 0.11 et n\'a pas le résumé note par note que le classement mondial vérifie : impossible de l\'envoyer';

  @override
  String get tabOnline => 'Mondial';

  @override
  String get tabLocal => 'Local';

  @override
  String get keyLocal => 'local';

  @override
  String get keyOnline => 'mondial';

  @override
  String get keyFilter => 'filtre';

  @override
  String get boardAll => 'Toutes';

  @override
  String get boardMine => 'Seulement les miennes';

  @override
  String get boardEmpty => 'Pas encore de scores dans le classement mondial';

  @override
  String get boardEmptyDetail =>
      'Chantez une chanson entière et envoyez le score pour le voir ici.';

  @override
  String get boardMineEmpty =>
      'Aucune de vos chansons n’est dans le classement mondial';

  @override
  String boardSingers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String get keyOnlineSong => 'voir dans le classement mondial';

  @override
  String get boardNoSong =>
      'Personne n’a encore envoyé de score pour cette chanson au classement mondial';

  @override
  String get boardLoading => 'Chargement du classement mondial…';

  @override
  String get errNameTaken => 'Ce nom est déjà pris';

  @override
  String get errNameTakenDo =>
      'Un autre utilisateur de cet ordinateur porte déjà ce nom. Renommez-le d’abord (clic droit > Renommer).';

  @override
  String linkAsk(String user, String account) {
    return 'Lier $user au compte $account ?';
  }

  @override
  String linkAskDetail(String user, String account) {
    return 'Les scores de $user sur cet ordinateur passent au compte $account, et le nom devient $account. Rien de l’historique n’est perdu.';
  }

  @override
  String get link => 'Lier';

  @override
  String get userSignIn => 'Se connecter à un compte';

  @override
  String get userSignInAgain => 'Se reconnecter au compte';

  @override
  String get rename => 'Renommer';

  @override
  String get keySignIn => 'se connecter';

  @override
  String get keySignUp => 'créer un compte';

  @override
  String get keyUserMenu => 'options de l’utilisateur';

  @override
  String get signInWithAccount => 'Se connecter avec un compte';

  @override
  String get userOnline => 'Connecté au classement mondial';

  @override
  String get onlineNoLogin =>
      'Pas connecté sur cet ordinateur : les scores attendent dans la file';

  @override
  String get youtubeAccount => 'Compte YouTube';

  @override
  String get youtubeAccountHint =>
      'Pour les vidéos soumises à une limite d\'âge. yt-dlp utilise la session du navigateur uniquement pendant le téléchargement ; le programme ne garde ni n\'envoie rien.';

  @override
  String get youtubeChromiumHint =>
      'Sous Windows, Chrome, Edge et similaires bloquent souvent la lecture. En cas d\'échec, utilisez Firefox ou un fichier de cookies.';

  @override
  String get youtubeAccountOff => 'Désactivé';

  @override
  String get youtubeAccountFile => 'Fichier de cookies';

  @override
  String get cookiesFile => 'Fichier de cookies';

  @override
  String get cookiesFileHint =>
      'cookies.txt exporté du navigateur par une extension (format Netscape). Aucun fichier choisi.';

  @override
  String get youtubeWarnTitle => 'Utiliser votre compte YouTube ?';

  @override
  String get youtubeWarnText =>
      'Pour télécharger des vidéos soumises à une limite d\'âge, yt-dlp lira les cookies YouTube du navigateur choisi (ou du fichier) à chaque chanson téléchargée, et se connectera en votre nom. Vous devez être connecté à YouTube dans ce navigateur, avec un compte majeur.\n\nKara-o-que ne garde, n\'affiche ni n\'envoie ces cookies : ils sont seulement transmis à yt-dlp, sur votre ordinateur. Ils donnent toutefois accès à votre compte : ne partagez pas le fichier de cookies.\n\nGoogle n\'aime pas les téléchargements automatiques et peut, dans de rares cas, demander une vérification ou limiter le compte. Si vous préférez, utilisez un compte secondaire.';

  @override
  String get useAccount => 'Utiliser mon compte';

  @override
  String get errAgeRestricted => 'Vidéo soumise à une limite d\'âge';

  @override
  String errAgeRestrictedDo(String where) {
    return 'YouTube réserve cette vidéo aux comptes majeurs. Activez « Compte YouTube » dans $where et réessayez.';
  }

  @override
  String get errAgeAccount => 'YouTube a refusé même avec votre compte';

  @override
  String errAgeAccountDo(String detail) {
    return 'Vérifiez que vous êtes connecté à YouTube dans ce navigateur, avec un compte majeur, et réessayez. ($detail)';
  }

  @override
  String get errCookies => 'Impossible de lire votre compte YouTube';

  @override
  String errCookiesDo(String where, String detail) {
    return 'Fermez le navigateur et réessayez. Chrome et Edge sous Windows bloquent souvent la lecture : utilisez Firefox ou un fichier de cookies dans $where. ($detail)';
  }

  @override
  String get createScale => 'Créer une gamme';

  @override
  String get keyCreateScale => 'créer une gamme';

  @override
  String get scaleScreen => 'Gamme d’entraînement';

  @override
  String get scaleIntro =>
      'Le programme joue la gamme au piano et l’ajoute à vos chansons. Les scores comptent dans les classements, comme pour toute chanson.';

  @override
  String get scaleKind => 'Gamme';

  @override
  String get scaleMajor => 'Majeure';

  @override
  String get scaleNaturalMinor => 'Mineure naturelle';

  @override
  String get scaleHarmonicMinor => 'Mineure harmonique';

  @override
  String get scaleMelodicMinor => 'Mineure mélodique';

  @override
  String get scaleMelodicHint =>
      'Monte avec la 6te et la 7e majeures et descend comme la mineure naturelle';

  @override
  String get scaleMajorPentatonic => 'Pentatonique majeure';

  @override
  String get scaleMinorPentatonic => 'Pentatonique mineure';

  @override
  String get scaleChromatic => 'Chromatique';

  @override
  String get scaleDorian => 'Mode dorien';

  @override
  String get scalePhrygian => 'Mode phrygien';

  @override
  String get scaleLydian => 'Mode lydien';

  @override
  String get scaleMixolydian => 'Mode mixolydien';

  @override
  String get scaleLocrian => 'Mode locrien';

  @override
  String get scaleTonic => 'Tonique';

  @override
  String get scaleTonicHint => 'La note où la gamme commence et finit';

  @override
  String get scaleOctave => 'Octave';

  @override
  String get scaleOctaveHint =>
      '4 est l’octave du do central. Les voix graves sont souvent à l’aise en 2 et 3 ; les aiguës en 3 et 4';

  @override
  String get scaleSpan => 'Étendue';

  @override
  String get scaleSpanOne => '1 octave';

  @override
  String get scaleSpanTwo => '2 octaves';

  @override
  String get scaleDirection => 'Sens';

  @override
  String get scaleUp => 'Montante';

  @override
  String get scaleDown => 'Descendante';

  @override
  String get scaleUpDown => 'Monte et descend';

  @override
  String get scaleNoteLength => 'Durée de chaque note';

  @override
  String get scaleGap => 'Espace entre les notes';

  @override
  String get scaleGapHint =>
      'Silence pour respirer ou se préparer à la note suivante';

  @override
  String get scaleRepeats => 'Répétitions';

  @override
  String scaleSeconds(String s) {
    return '$s s';
  }

  @override
  String get scaleNotes => 'Notes';

  @override
  String scaleTotal(String time) {
    return 'Durée totale : $time';
  }

  @override
  String get scaleCreate => 'Créer et ouvrir';

  @override
  String get scaleCreating => 'Création de la gamme...';

  @override
  String get scaleCreated => 'Gamme créée, elle est dans Chansons';

  @override
  String get scaleExisted => 'Cette gamme existait déjà : ouverture';

  @override
  String get scaleFolder => 'Gammes d’entraînement';

  @override
  String get scaleNoteNames => 'Do,Do#,Ré,Ré#,Mi,Fa,Fa#,Sol,Sol#,La,La#,Si';

  @override
  String get stateExercise => 'Gamme d’entraînement';

  @override
  String get filterExercises => 'Gammes';

  @override
  String scaleTitle(String note, String scale) {
    return 'Gamme $note $scale';
  }

  @override
  String get scaleSound => 'Son';

  @override
  String get scaleSoundPiano => 'Piano';

  @override
  String get scaleSoundSynth => 'Synthétique';

  @override
  String get scaleSoundPianoHint =>
      'Piano à queue enregistré (Salamander Grand Piano, d’Alexander Holm, licence CC-BY 3.0)';

  @override
  String get usdbSearch => 'Chercher sur USDB';

  @override
  String get usdbIntro =>
      'Connectez-vous avec votre compte USDB pour chercher des chansons et télécharger le .txt directement dans le dossier d\'entrée.';

  @override
  String get usdbUser => 'Utilisateur USDB';

  @override
  String get usdbPassword => 'Mot de passe';

  @override
  String get usdbRemember => 'Se souvenir sur ce PC';

  @override
  String get usdbRememberHint =>
      'Le mot de passe est gardé dans le Gestionnaire d\'identification de Windows.';

  @override
  String get usdbSignIn => 'Se connecter';

  @override
  String get usdbSignOut => 'Se déconnecter';

  @override
  String get usdbForget => 'Se déconnecter et oublier le mot de passe';

  @override
  String usdbSignedIn(String name) {
    return 'Connecté en tant que $name';
  }

  @override
  String get usdbCreate => 'Créer un compte USDB';

  @override
  String get usdbOpenRegister => 'S\'inscrire sur le site';

  @override
  String get usdbArtist => 'Artiste';

  @override
  String get usdbTitle => 'Titre';

  @override
  String get usdbFind => 'Chercher';

  @override
  String get usdbSearching => 'Recherche sur USDB...';

  @override
  String get usdbNoResults => 'Aucune chanson trouvée.';

  @override
  String usdbResults(String count) {
    return '$count chansons trouvées';
  }

  @override
  String get usdbDownload => 'Télécharger';

  @override
  String usdbDownloaded(String file) {
    return 'Enregistré dans le dossier d\'entrée : $file';
  }

  @override
  String get usdbDownloadedMark => 'téléchargée';

  @override
  String get usdbHave => 'déjà téléchargée';

  @override
  String get usdbSameName => 'Même nom dans vos chansons';

  @override
  String get usdbSameNameTip =>
      'Vous avez déjà une chanson avec cet artiste et ce titre, mais impossible de savoir si c’est cette même version de l’USDB. Si c’en est une autre, le téléchargement indiquera que le dossier existe déjà.';

  @override
  String get usdbDemo =>
      'Mode démonstration : un faux USDB, rien ne sort de ce PC.';

  @override
  String get usdbLicenseTitle => 'Contrat de licence USDB';

  @override
  String get usdbLicenseText =>
      'En créant le compte, vous acceptez le contrat de licence USDB : le site conserve et vérifie vos données, et ne propose que les fichiers .txt (jamais d\'audio ni de vidéo). Lisez le contrat complet sur le site avant d\'accepter.';

  @override
  String get usdbLicenseRead => 'Lire le contrat sur le site';

  @override
  String get usdbAccept => 'J\'accepte';

  @override
  String usdbAcceptWait(String seconds) {
    return 'J\'accepte ($seconds)';
  }

  @override
  String get usdbEmail => 'E-mail';

  @override
  String get usdbRepeat => 'Répéter le mot de passe';

  @override
  String get usdbPasswordsDiffer => 'Les mots de passe ne correspondent pas.';

  @override
  String get usdbCheckMail =>
      'Compte créé. Si USDB vous envoie un e-mail, confirmez-le puis connectez-vous ici.';

  @override
  String get usdbAccountCreated => 'Compte créé et connecté.';

  @override
  String get usdbSigningIn => 'Connexion à USDB...';

  @override
  String get usdbFillSearch => 'Remplissez au moins un champ de recherche.';

  @override
  String get errUsdbOff => 'La recherche USDB est désactivée';

  @override
  String get errUsdbOffDo =>
      'Elle a été désactivée dans config.json (\"usdb\": \"enabled\").';

  @override
  String get errUsdbLogin => 'Utilisateur ou mot de passe USDB incorrect';

  @override
  String get errUsdbLoginDo =>
      'Vérifiez ce que vous avez tapé. C\'est le compte du site USDB, pas celui du classement mondial.';

  @override
  String get errUsdbRegister => 'USDB n\'a pas accepté l\'inscription';

  @override
  String get errUsdbRegisterDo =>
      'Le nom est peut-être déjà pris ou l\'e-mail invalide. Essayez un autre nom, ou inscrivez-vous sur le site.';

  @override
  String get errUsdbSession => 'La session USDB a expiré';

  @override
  String get errUsdbSessionDo => 'Reconnectez-vous à votre compte USDB.';

  @override
  String get errUsdbSite => 'Le site USDB a changé';

  @override
  String get errUsdbSiteDo =>
      'Le programme n\'a pas compris la page du site et doit être mis à jour. La page a été gardée dans le dossier de données (usdb-paginas).';

  @override
  String get errUsdbBusy => 'USDB demande d\'attendre';

  @override
  String get errUsdbBusyDo =>
      'Trop de demandes. Attendez quelques minutes et réessayez.';

  @override
  String get errUsdbOffline => 'Pas de réponse d\'USDB';

  @override
  String errUsdbOfflineDo(String detail) {
    return 'Vérifiez Internet ou réessayez plus tard. ($detail)';
  }

  @override
  String get usdbPrepareNow => 'Préparer maintenant';

  @override
  String get usdbAutoPrepare =>
      'Préparer automatiquement les nouvelles chansons';

  @override
  String get usdbAutoPrepareHint =>
      'Vaut pour les chansons téléchargées depuis l\'USDB et les .txt mis dans le dossier d\'entrée : le programme télécharge l\'audio YouTube, sépare la voix et l\'ajoute à vos chansons, une à la fois. Une chanson en échec n\'est pas réessayée seule.';

  @override
  String get usdbSingReady => 'Prête à chanter';

  @override
  String usdbSingReadyTell(String title) {
    return '$title est prête à chanter, dans Chansons.';
  }

  @override
  String get usdbQueueTitle => 'File des nouvelles chansons';

  @override
  String get usdbQueueContinue => 'Continuer';

  @override
  String get usdbQueueShow => 'Afficher la file';

  @override
  String get usdbQueueHide => 'Réduire la file';

  @override
  String usdbQueueReady(String ready, String total) {
    return '$ready sur $total prêtes';
  }

  @override
  String usdbQueueFailed(String count) {
    return '$count avec des problèmes';
  }

  @override
  String get usdbQueueClear => 'Vider la liste';

  @override
  String get usdbQueuePaused => 'File arrêtée.';

  @override
  String get usdbQueued => 'En file';

  @override
  String get usdbTxtDownloading => 'Téléchargement du .txt';

  @override
  String get usdbDownloadedOnly => 'Téléchargée (à préparer)';

  @override
  String usdbQueueMore(String count) {
    return '+$count en file';
  }

  @override
  String usdbSiteWait(String seconds) {
    return 'En attente du site ($seconds s)';
  }

  @override
  String autoManyTitle(String count) {
    return '$count chansons en attente dans le dossier d\'entrée';
  }

  @override
  String get autoManyText =>
      'Tout préparer maintenant prend un bon moment (audio YouTube et séparation de la voix pour chacune). Si vous préférez, laissez pour plus tard et utilisez le bouton Préparer quand vous voulez.';

  @override
  String get autoManyYes => 'Tout préparer';

  @override
  String get usdbWaitHint =>
      'L\'USDB demande cette attente avant chaque téléchargement. Elle peut être réduite en envoyant quelques chansons à vous dans la base du site :';

  @override
  String get prepDownloaded => 'Audio téléchargé, en attente de la séparation';

  @override
  String get youtubeParallel => 'Téléchargements YouTube simultanés';

  @override
  String get youtubeParallelHint =>
      'Pendant que la voix d\'une chanson est séparée (toujours une à la fois), l\'audio des suivantes se télécharge déjà.';

  @override
  String get addStep2Usdb =>
      'Les chansons téléchargées avec « Chercher sur USDB » arrivent seules dans ce dossier.';

  @override
  String get addStep3AutoOn =>
      'Les nouvelles chansons sont préparées toutes seules. Pour désactiver, allez dans Réglages > Chansons et séparation.';

  @override
  String get addStep3AutoOff =>
      'La préparation automatique est désactivée. Pour l\'activer, allez dans Réglages > Chansons et séparation.';

  @override
  String get usdbMoreOptions => 'Plus d\'options de recherche';

  @override
  String get usdbFewerOptions => 'Moins d\'options';

  @override
  String get usdbEdition => 'Édition';

  @override
  String get usdbLanguage => 'Langue';

  @override
  String get usdbGenre => 'Genre';

  @override
  String get usdbYear => 'Année';

  @override
  String get usdbCreator => 'Créateur';

  @override
  String get usdbSortBy => 'Trier par';

  @override
  String get usdbOrderDefault => 'Ordre du site';

  @override
  String get usdbOrderDate => 'Date';

  @override
  String get usdbOrderGolden => 'Notes dorées';

  @override
  String get usdbOrderRating => 'Note';

  @override
  String get usdbOrderViews => 'Vues';

  @override
  String get usdbOrderLastChange => 'Dernière modification';

  @override
  String get usdbAscending => 'Croissant';

  @override
  String get usdbDescending => 'Décroissant';

  @override
  String get usdbPerPage => 'Par page';

  @override
  String get usdbOnlyGolden => 'Seulement avec notes dorées';

  @override
  String get usdbOnlyChecked => 'Seulement les chansons vérifiées [SC]';

  @override
  String get usdbPrevPage => 'Précédente';

  @override
  String get usdbNextPage => 'Suivante';

  @override
  String usdbPage(String n) {
    return 'Page $n';
  }

  @override
  String get usdbSavedPassword =>
      'Mot de passe enregistré dans le Gestionnaire d\'identification de Windows.';

  @override
  String get usdbForgetSaved => 'Oublier le mot de passe enregistré';

  @override
  String get usdbSavedNoReveal =>
      'Le mot de passe enregistré n\'est pas affiché. Effacez-le et tapez-en un autre pour le changer.';

  @override
  String get keyHear => 'écouter la session';

  @override
  String get shareAsk => 'Envoyer cette session au classement mondial ?';

  @override
  String get shareDetail =>
      'Le score part avec votre voix enregistrée et la courbe de ce que vous avez chanté. Toute personne ayant un compte pourra l’écouter. La chanson n’est pas envoyée. Sans la voix, le score ne part pas. Seule votre meilleure session de chaque chanson reste au classement, et vous pouvez la retirer à tout moment dans Scores > Mondial ; ceux qui l’ont déjà écoutée peuvent en avoir gardé une copie.';

  @override
  String get shareYes => 'Envoyer le score et la voix';

  @override
  String get shareWorking => 'Envoi du score et de la voix…';

  @override
  String get shareNotBest =>
      'Vous avez déjà un score égal ou meilleur pour cette chanson au classement mondial';

  @override
  String shareBetter(Object points) {
    return 'Vous avez déjà $points points pour cette chanson au classement mondial. Seul un score plus élevé y entre.';
  }

  @override
  String get shareFull =>
      'Le classement mondial n’a plus de place. La session reste en attente et sera renvoyée plus tard.';

  @override
  String get hearThis => 'Écouter cette session';

  @override
  String get hearNoLogin =>
      'Connectez-vous à un compte pour utiliser ceci (Réglages > Utilisateurs)';

  @override
  String get hearGone => 'Cette session n’est plus partagée';

  @override
  String get hearNone =>
      'Personne n’a encore partagé de session de cette chanson';

  @override
  String get hearWho => 'Écouter qui ?';

  @override
  String get hearLoading => 'Téléchargement de la session…';

  @override
  String get hearScale => 'Création de cette gamme dans vos chansons…';

  @override
  String get hearMissing => 'Vous n’avez pas cette chanson';

  @override
  String get hearMissingDownload =>
      'Le programme peut la télécharger depuis USDB et YouTube et séparer la voix maintenant. La session s’ouvre toute seule à la fin. Ou écoutez dès maintenant la voix seule, avec la courbe.';

  @override
  String get hearMissingUnknown =>
      'Cette session n’indique pas quelle version USDB a été chantée, le programme ne peut donc pas la télécharger. Vous pouvez écouter la voix seule, avec la courbe.';

  @override
  String get hearDownload => 'Télécharger la chanson';

  @override
  String get hearOnlyVoice => 'Écouter la voix seule';

  @override
  String get fetchTitle => 'Préparation de la chanson';

  @override
  String get fetchHint =>
      'La session s’ouvre toute seule quand la chanson est prête. Si vous fermez, la préparation continue et la chanson va dans Chansons.';

  @override
  String get fetchOther =>
      'La chanson présente sur cet ordinateur n’est pas la version chantée, ou il lui manque l’audio. Vous pouvez écouter la voix seule.';

  @override
  String get fetchLogin => 'Connectez-vous à USDB pour télécharger la chanson';

  @override
  String get fetchLoginHint =>
      'La chanson est téléchargée avec votre compte USDB. Le mot de passe est gardé dans le coffre de Windows.';

  @override
  String get hearVoiceOnly =>
      'Voix seule : la chanson n’est pas sur cet ordinateur';

  @override
  String get keyWithdraw => 'retirer du classement mondial';

  @override
  String get withdrawThis => 'Retirer du classement mondial';

  @override
  String get withdrawAsk => 'Retirer cette session du classement mondial ?';

  @override
  String get withdrawDetail =>
      'Le score, la voix et la courbe quittent le classement mondial. Sur l’ordinateur où elle a été chantée, la session reste et peut être renvoyée.';

  @override
  String get withdrawYes => 'Retirer';

  @override
  String get withdrawWorking => 'Retrait…';

  @override
  String get withdrawDone => 'La session a quitté le classement mondial';

  @override
  String get uploadNoRecording =>
      'Pas d’enregistrement : un score ne va au classement mondial qu’avec la voix. Activez « Enregistrer ma voix » avant de chanter';

  @override
  String get uploadNoCurve =>
      'Enregistrée avant la version 0.20, sans la courbe qui accompagne la voix : impossible de l’envoyer';

  @override
  String get recordNeeded =>
      'Sans enregistrement, le score ne peut pas aller au classement mondial';

  @override
  String get autoVoiceAskAll =>
      'Envoyer automatiquement les sessions de tous les comptes, avec la voix ?';

  @override
  String get autoVoiceDetailAll =>
      'Valable pour tous les comptes de cet ordinateur, y compris ceux qui se connecteront plus tard. Chaque nouveau score qui compte va au classement mondial avec la voix enregistrée, sans redemander. Toute personne ayant un compte pourra l’écouter. Activez-le seulement si tous ceux qui chantent ici sont d’accord. Vous pouvez le désactiver dans Réglages > Classement mondial et retirer une session dans Scores > Mondial.';

  @override
  String get autoVoiceYes => 'Autoriser';

  @override
  String get autoVoiceSettings => 'Régler l’envoi automatique';

  @override
  String get withdrawWho => 'Retirer quelle session ?';

  @override
  String get withdrawNone =>
      'Vous n’avez pas de session de cette chanson au classement mondial';

  @override
  String get uvrInstall => 'Installer UVR';

  @override
  String get uvrInstallTitle => 'Installer Ultimate Vocal Remover 6';

  @override
  String get uvrInstallWhy =>
      'C’est un programme gratuit, distinct de Kara-o-que, qui sépare la voix de la musique et change la tonalité.';

  @override
  String uvrCards(String cards) {
    return 'Carte de cet ordinateur : $cards. La version conseillée est déjà cochée.';
  }

  @override
  String get uvrNoCard => 'non identifiée';

  @override
  String get uvrPackStandard =>
      'NVIDIA GTX 900 à RTX 40, ou sans carte compatible (1,7 Go)';

  @override
  String get uvrPackRtx50 => 'NVIDIA RTX 50 (1,9 Go)';

  @override
  String get uvrPackAmd => 'AMD Radeon RX 7000 ou RX 9000 (3 Go)';

  @override
  String get uvrPackDirectMl =>
      'AMD Radeon RX 400 à RX 6000, ou Intel Arc (0,3 Go)';

  @override
  String get uvrDoubt =>
      'En cas de doute, prenez la première : sans carte compatible, elle utilise le processeur, bien plus lentement. Une fois installé, UVR occupe plusieurs Go.';

  @override
  String get uvrStart => 'Télécharger et installer';

  @override
  String get uvrStop => 'Arrêter le téléchargement';

  @override
  String get uvrHide => 'Masquer';

  @override
  String get uvrDownloadingHint =>
      'Vous pouvez masquer cette fenêtre et continuer à utiliser le programme. À la fin, l’installateur d’UVR s’ouvre tout seul, mais jamais pendant que quelqu’un chante.';

  @override
  String get uvrReady => 'Téléchargé. L’installateur d’UVR va s’ouvrir.';

  @override
  String get uvrOpening =>
      'Ouverture de l’installateur d’UVR. Sa fenêtre peut mettre jusqu’à une minute à apparaître.';

  @override
  String get uvrInstalling => 'Suivez la fenêtre de l’installateur d’UVR.';

  @override
  String get uvrInstallingShow => 'Cliquez ici si vous ne la voyez pas.';

  @override
  String get uvrShow => 'Afficher l’installateur';

  @override
  String get uvrDone => 'Ultimate Vocal Remover 6 a été installé.';

  @override
  String get uvrLine => 'Installation d’UVR';

  @override
  String get errUvrUnfinished => 'UVR n’a pas été installé';

  @override
  String get errUvrUnfinishedDo =>
      'Son installateur s’est fermé avant la fin. Le téléchargement est conservé : réessayez.';

  @override
  String get uvrReminderWhat =>
      'Il ne sert qu’à ajouter des chansons et à changer la tonalité. Le programme choisit la bonne version pour votre carte graphique, la télécharge et ouvre l’installateur.';

  @override
  String updateTitle(String version) {
    return 'Une nouvelle version est disponible : $version';
  }

  @override
  String updateWhat(String current, String size) {
    return 'Vous avez la $current. La nouvelle fait $size Mo et la remplace : vos chansons, scores, enregistrements et réglages restent tels quels. Kara-o-que? se ferme quand l’installateur s’ouvre.';
  }

  @override
  String get updateNews => 'Nouveautés';

  @override
  String get updateLater => 'Pas maintenant';

  @override
  String updateDownloadingHint(String version) {
    return 'À la fin, l’installateur s’ouvre et Kara-o-que? se ferme. Si vous masquez cette fenêtre, il attend que vous cliquiez sur « Version $version » dans la barre latérale.';
  }

  @override
  String updateWait(String what) {
    return 'Téléchargée. L’installateur attend la fin de : $what.';
  }

  @override
  String get updateWaitSongs => 'la préparation des chansons';

  @override
  String get updateWaitUvr => 'l’installation d’UVR';

  @override
  String get updateOpening =>
      'Ouverture de l’installateur. Kara-o-que? se ferme dès qu’il apparaît.';

  @override
  String updateLine(String version) {
    return 'Version $version';
  }

  @override
  String get updateAvailable => 'Disponible. Cliquez pour l’installer.';

  @override
  String get updateReady => 'Téléchargée. Cliquez pour l’installer.';

  @override
  String get updateFailed => 'Non installée. Cliquez pour réessayer.';

  @override
  String get errUpdateUnfinished => 'La nouvelle version n’a pas été installée';

  @override
  String get errUpdateUnfinishedDo =>
      'L’installateur s’est fermé avant la fin. Le téléchargement est conservé : réessayez.';

  @override
  String get sectionSing => 'Chanter';

  @override
  String get evolution => 'Progression';

  @override
  String get keyEvolution => 'progression';

  @override
  String get keyMeasure => 'mesure';

  @override
  String get measurePoints => 'Score';

  @override
  String get measureTuning => 'Justesse';

  @override
  String get measureSung => 'Notes chantées';

  @override
  String get measurePointsHint =>
      'Le score de chaque fois que vous avez chanté, de 0 à 10 000. La ligne montre la tendance.';

  @override
  String get measureTuningHint =>
      'Distance typique entre votre voix et la note, en cents (100 = 1 demi-ton). Plus c’est haut sur le graphique, plus vous êtes près de la note.';

  @override
  String get measureSungHint =>
      'Sur combien de notes de la chanson votre voix a été entendue, juste ou non.';

  @override
  String get evolutionNow => 'Maintenant, pas encore enregistrée';

  @override
  String get evolutionUnsaved =>
      'Enregistrez la session pour garder l’enregistrement.';

  @override
  String get evolutionCounts => 'Compte pour la ligne de tendance';

  @override
  String get evolutionHear => 'Écouter l’enregistrement';

  @override
  String get evolutionEmpty => 'Rien à montrer pour l’instant';

  @override
  String get evolutionEmptyDo =>
      'Chantez cette chanson et enregistrez la session pour commencer le graphique.';

  @override
  String get evolutionNoData =>
      'Les sessions de cette personne sont anciennes et n’ont pas gardé cette mesure.';

  @override
  String get apartIncomplete =>
      'Hors de la ligne : la chanson n’est pas allée jusqu’au bout';

  @override
  String get apartChanged => 'Hors de la ligne : autre tonalité ou tempo';

  @override
  String get apartOffBoard =>
      'Hors de la ligne : des passages ont été sautés, donc hors classement';

  @override
  String get apartOldCount =>
      'Hors de la ligne : le score était calculé autrement';

  @override
  String get oddNoVoice => 'Hors de la ligne : presque aucune voix entendue';

  @override
  String get oddFarBelow =>
      'Hors de la ligne : bien en dessous des sessions voisines';

  @override
  String get scaleRest => 'Pause pour respirer';

  @override
  String get scaleRestHint =>
      'Entre deux répétitions. Les gammes qui ne diffèrent que par cela partagent le même classement';

  @override
  String scaleRestTitle(String s) {
    return 'pause $s';
  }

  @override
  String get soundMode => 'Mode audio';

  @override
  String get soundShared => 'Windows standard';

  @override
  String get soundExclusive => 'Windows exclusif';

  @override
  String get soundSharedHint =>
      'Le son passe par Windows avec les autres programmes. C’est le mode où votre voix arrive le plus en retard dans le casque';

  @override
  String get soundExclusiveHint =>
      'Recommandé pour entendre votre voix dans le casque avec peu de retard. Tant qu’il est utilisé, les autres programmes n’ont plus de son';

  @override
  String get soundAsioHint =>
      'Pour les cartes son avec leur propre pilote ASIO. Si le micro et le casque sont sur des cartes différentes, un souffle peut apparaître au bout d’un moment : utilisez alors le mode exclusif';

  @override
  String get soundRetry => 'Réessayer';

  @override
  String get soundFallback =>
      'Le mode audio choisi dans les réglages ne s’est pas ouvert ; j’utilise Windows standard.';

  @override
  String get soundBlock => 'Taille du bloc';

  @override
  String get soundBlockHint =>
      'Plus elle est petite, moins il y a de retard. Si vous entendez un souffle ou des craquements, augmentez-la. Après un changement, calibrez le son';

  @override
  String soundSamples(String n) {
    return '$n échantillons';
  }

  @override
  String get asioDriver => 'Pilote ASIO';

  @override
  String get asioPanel => 'Panneau du pilote';

  @override
  String get asioPanelHint =>
      'C’est là que se choisissent le micro et la sortie utilisés pour chanter. N’en activez qu’un de chaque';

  @override
  String get asioPanelOpen => 'Ouvrir';

  @override
  String get asioPanelFailed =>
      'Le pilote n’est pas chargé. Choisissez de nouveau le mode ASIO et réessayez.';

  @override
  String get asioMissing => 'Aucun pilote ASIO installé';

  @override
  String get asioMissingHint =>
      'ASIO4ALL est gratuit et fonctionne avec presque toutes les cartes son. Une fois installé, cet écran le reconnaît tout seul';

  @override
  String get asioDownload => 'Télécharger ASIO4ALL';

  @override
  String get outputPlaybackOnly =>
      'Uniquement pour écouter les enregistrements. Pour chanter, c’est la sortie choisie dans le panneau du pilote qui compte';

  @override
  String get soundAsio => 'ASIO (avancé)';

  @override
  String get errSoundMode => 'Le mode audio ne s’est pas ouvert';

  @override
  String errSoundModeDo(String detail) {
    return 'Fermez les autres programmes qui utilisent le micro ou la sortie. Tant que cet écran est ouvert, je réessaie ; pour chanter, j’utilise Windows standard. ($detail)';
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
