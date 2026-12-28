// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TextsEn extends Texts {
  TextsEn([String locale = 'en']) : super(locale);

  @override
  String get sectionLibrary => 'Songs';

  @override
  String get sectionRecordings => 'Recordings';

  @override
  String get sectionScores => 'Scores';

  @override
  String get sectionSettings => 'Settings';

  @override
  String get currentSinger => 'Current user';

  @override
  String removedOld(String count) {
    return 'To stay within the limit, I deleted the oldest recordings: $count.';
  }

  @override
  String get sessionSaved => 'Session saved.';

  @override
  String get space => 'Space';

  @override
  String get keyChoose => 'choose';

  @override
  String get keySinger => 'user';

  @override
  String get keyListen => 'listen';

  @override
  String get keyListenRecording => 'listen to the recording';

  @override
  String get keyDelete => 'delete';

  @override
  String get keyRemove => 'remove';

  @override
  String get keyBack => 'back';

  @override
  String get keyRecords => 'records';

  @override
  String get keyHistory => 'history';

  @override
  String get keyPause => 'pause';

  @override
  String get keyLine => 'line';

  @override
  String get keyYourVoice => 'your voice';

  @override
  String get keyMusic => 'music';

  @override
  String get keyOriginal => 'original voice';

  @override
  String get keyEffects => 'effects';

  @override
  String get keyAdjust => 'adjust';

  @override
  String get keyExport => 'export';

  @override
  String get keyCategory => 'category';

  @override
  String get keyCategories => 'categories';

  @override
  String get keySetting => 'setting';

  @override
  String get keySettings => 'settings';

  @override
  String get keyCalibrate => 'calibrate';

  @override
  String get keyNextField => 'next field';

  @override
  String get keyRecord => 'record';

  @override
  String get keyContinue => 'continue';

  @override
  String get keySing => 'sing';

  @override
  String get keyTone => 'key';

  @override
  String get keySpeed => 'tempo';

  @override
  String get keyChangeSong => 'change song';

  @override
  String get keyOpen => 'open';

  @override
  String get keySearch => 'search';

  @override
  String get keySave => 'save';

  @override
  String get keySaveOff => 'save off the scoreboard';

  @override
  String get keyDiscard => 'discard';

  @override
  String get keySingAgain => 'sing again';

  @override
  String get keyToLibrary => 'back to the songs';

  @override
  String get keySaveAndBack => 'save and go back';

  @override
  String get keyLouder => 'volume up';

  @override
  String get keyStop => 'stop';

  @override
  String get keyChooseSinger => 'choose user';

  @override
  String get keyNewSinger => 'new user';

  @override
  String get music => 'Music';

  @override
  String get originalVoice => 'Original voice';

  @override
  String get yourVoice => 'Your voice';

  @override
  String get muted => 'muted';

  @override
  String get pause => 'Pause';

  @override
  String get goOn => 'Continue';

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get tryAgain => 'Try again';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get change => 'Change';

  @override
  String get choose => 'Choose';

  @override
  String get start => 'Start';

  @override
  String get repeat => 'Repeat';

  @override
  String get everyone => 'Everyone';

  @override
  String singerPicked(String name, String count) {
    return 'User: $name ($count)';
  }

  @override
  String get singerSearch => 'Find a user';

  @override
  String get singerNotFound => 'No user with that name';

  @override
  String get singersAway => 'No longer in Users';

  @override
  String get keySingerList => 'user list';

  @override
  String get noSinger => 'No user';

  @override
  String toneShort(String tone) {
    return 'key $tone';
  }

  @override
  String get audioIsBack => 'Audio is back. Press Space to continue.';

  @override
  String get micLevel => 'Microphone level';

  @override
  String get step1 => 'Who is singing';

  @override
  String get step2 => 'Song';

  @override
  String get step3 => 'Before you sing';

  @override
  String get errUnknown => 'Something went wrong';

  @override
  String get errNoMic => 'No microphone found';

  @override
  String get errNoMicDo => 'Connect a microphone and try again.';

  @override
  String get errNoOutput => 'No audio output found';

  @override
  String get errNoOutputDo => 'Connect headphones or speakers and try again.';

  @override
  String get errAudio => 'The microphone or the audio output did not open';

  @override
  String errAudioDo(String detail) {
    return 'Close other programs that may be using the audio and try again. ($detail)';
  }

  @override
  String get errSong => 'Could not read this song\'s file';

  @override
  String get errSongDo =>
      'Its .txt did not open or is not in UltraStar format.';

  @override
  String errSongLine(String line) {
    return 'There is an error on line $line of its .txt.';
  }

  @override
  String get errMusicMissing => 'This song\'s audio is not in the folder';

  @override
  String get errMusicMissingDo =>
      'The .txt points to a file that is not next to it.';

  @override
  String get errMusic => 'Could not open this song\'s audio';

  @override
  String errMusicDo(String detail) {
    return 'The file may be damaged or in an unknown format. ($detail)';
  }

  @override
  String get errName => 'The name is missing';

  @override
  String get errNameDo => 'Type a name for the user.';

  @override
  String get errNewer => 'Your data comes from a newer version';

  @override
  String get errNewerDo => 'Update Kara-o-que? to open it.';

  @override
  String get errStorage => 'Could not save or read the data';

  @override
  String errStorageDo(String detail) {
    return 'Check the free disk space. ($detail)';
  }

  @override
  String get errTool => 'Changing the key needs UVR';

  @override
  String get errToolDo =>
      'Install Ultimate Vocal Remover on this computer, or sing in the original key.';

  @override
  String get errTone => 'Could not change the key';

  @override
  String errToneDo(String detail) {
    return 'Sing in the original key or try again. ($detail)';
  }

  @override
  String get errCancelled => 'Cancelled';

  @override
  String get errCancelledDo => 'Nothing was changed.';

  @override
  String get errVoice => 'The recording\'s file is missing';

  @override
  String get errVoiceDo =>
      'The recorded voice is no longer in the folder. The score is still in the history.';

  @override
  String get errExport => 'Could not export';

  @override
  String errExportDo(String detail) {
    return 'Check the free space and the export folder. ($detail)';
  }

  @override
  String get errNotHeard => 'The microphone did not hear the sounds';

  @override
  String get errNotHeardDo =>
      'Hold the headphone against the microphone, turn the volume up and try again.';

  @override
  String get songRecord => 'Song record';

  @override
  String get goldenNotes => 'Golden notes';

  @override
  String get openingSong => 'Opening the song…';

  @override
  String get recordMyVoice => 'Record my voice';

  @override
  String recordLimit(String mb, String count) {
    return 'The limit is $mb MB: on saving, I delete the oldest recordings ($count).';
  }

  @override
  String get recordHint =>
      'Keeps your voice, without the music, to listen to later.';

  @override
  String get volumes => 'VOLUMES';

  @override
  String get guideHint => 'A quiet guide in the background';

  @override
  String get noVocal => 'This song has no separate vocals';

  @override
  String get deviceFallback =>
      'The device chosen in the settings is not connected; using the Windows default.';

  @override
  String get changeSong => 'Change song';

  @override
  String get sing => 'Sing';

  @override
  String get tone => 'Key';

  @override
  String get toneOriginal => 'Original';

  @override
  String toneValue(String tone) {
    return '$tone semitones';
  }

  @override
  String toneValueOne(String tone) {
    return '$tone semitone';
  }

  @override
  String get toneHint =>
      'Lower or higher; away from the original the score stays in the history only';

  @override
  String get toneSlow =>
      'The first time in this key takes about a minute to prepare';

  @override
  String get toneNoTool => 'Needs Ultimate Vocal Remover installed';

  @override
  String preparingTone(String tone) {
    return 'Preparing the song in key $tone…';
  }

  @override
  String get speed => 'Tempo';

  @override
  String get speedOriginal => 'Original';

  @override
  String speedValue(String percent) {
    return '$percent%';
  }

  @override
  String get speedHint =>
      'Slower or faster; away from the original the score stays in the history only';

  @override
  String get speedSlow =>
      'The first time at this tempo takes about a minute to prepare';

  @override
  String speedShort(String percent) {
    return 'tempo $percent%';
  }

  @override
  String preparingSpeed(String percent) {
    return 'Preparing the song at $percent% tempo…';
  }

  @override
  String preparingBoth(String tone, String percent) {
    return 'Preparing the song in key $tone at $percent% tempo…';
  }

  @override
  String get changedOffBoard =>
      'Key or tempo changed: kept in the history only, off the scoreboard';

  @override
  String get filterAll => 'All';

  @override
  String get filterReady => 'Ready';

  @override
  String get filterDuets => 'Duets';

  @override
  String get filterNever => 'Never sung';

  @override
  String get filterRecord => 'With a record';

  @override
  String get songBroken => 'This song\'s .txt has an error and does not open.';

  @override
  String get songNoAudio => 'This song\'s audio is not in its folder.';

  @override
  String get searchingSongs => 'Looking for songs…';

  @override
  String get searchHint => 'Search by title, artist or lyrics (Ctrl+F)';

  @override
  String get noSongs => 'No songs yet';

  @override
  String noSongsDetail(String folders) {
    return 'Put UltraStar songs (.txt and audio) in:\n$folders';
  }

  @override
  String get searchAgain => 'Search again';

  @override
  String get nothingFound => 'No songs found';

  @override
  String get colSong => 'SONG';

  @override
  String get colLength => 'LENGTH';

  @override
  String get colRecord => 'RECORD';

  @override
  String get colState => 'STATUS';

  @override
  String get stateReady => 'Ready';

  @override
  String get stateNoSplit => 'No separate vocals';

  @override
  String get stateNoAudio => 'No audio';

  @override
  String get stateBroken => 'Error in the .txt';

  @override
  String duetBy(String artist) {
    return '$artist · duet';
  }

  @override
  String get incompleteSong => 'Incomplete song';

  @override
  String jumped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You skipped $n times',
      one: 'You skipped a part',
    );
    return '$_temp0';
  }

  @override
  String get practice => 'Practice';

  @override
  String newRecord(String name) {
    return 'New record: $name';
  }

  @override
  String get completeSong => 'Whole song';

  @override
  String aboveRecord(String difference, String best) {
    return '+$difference over the previous record ($best)';
  }

  @override
  String belowRecord(String difference, String best) {
    return '$difference short of your record ($best)';
  }

  @override
  String get notesInTune => 'Notes in tune';

  @override
  String get golden => 'Golden';

  @override
  String get partSung => 'Part sung';

  @override
  String get toLibrary => 'Back to the songs';

  @override
  String get saveOn => 'Save on the scoreboard';

  @override
  String get save => 'Save';

  @override
  String get saveOff => 'Save off the scoreboard';

  @override
  String get discard => 'Discard';

  @override
  String get singAgain => 'Sing again';

  @override
  String get saving => 'Saving…';

  @override
  String get savedBoth => 'Score and recording saved.';

  @override
  String get savedScore => 'Score saved.';

  @override
  String get saveBothHint =>
      'Saving keeps the score and the recording of your voice.';

  @override
  String get saveScoreHint =>
      'This take was not recorded; saving keeps the score.';

  @override
  String get none => 'None';

  @override
  String ofTotal(String part, String total) {
    return '$part of $total';
  }

  @override
  String get noGolden => 'This song has none';

  @override
  String ofYourPoints(String points) {
    return '$points of your points';
  }

  @override
  String get averageTuning => 'Average tuning';

  @override
  String get noNoteInTune => 'No note in tune';

  @override
  String get wellCentered => 'Well centered';

  @override
  String get nearCenter => 'Near the center';

  @override
  String get onTheEdge => 'On the edge of the notes';

  @override
  String get bestLine => 'Best line';

  @override
  String get noneYet => 'None yet';

  @override
  String get length => 'Length';

  @override
  String get wholeSong => 'Whole song';

  @override
  String get stoppedEarly => 'Stopped before the end';

  @override
  String get songScores => 'SCORES FOR THIS SONG';

  @override
  String get nobodyYet => 'Nobody has sung this whole song yet.';

  @override
  String get pointsCaps => 'POINTS';

  @override
  String get recordingNow => 'recording';

  @override
  String get recordingFailed => 'recording failed';

  @override
  String goldenCount(String hit, String total) {
    return 'Golden $hit / $total';
  }

  @override
  String get perfect => 'Perfect!';

  @override
  String get great => 'Great!';

  @override
  String get good => 'Good!';

  @override
  String get almost => 'Almost!';

  @override
  String get enterShowsResult => 'Enter shows the result';

  @override
  String get audioOff => 'The audio was disconnected';

  @override
  String get paused => 'Paused';

  @override
  String get audioOffDetail =>
      'The microphone or the audio output was disconnected. Connect it again: the song continues from the start of the line.';

  @override
  String get stopDetail =>
      'A song stopped halfway stays in the history but does not count as a record.';

  @override
  String get nothingSung => 'You have not sung anything yet.';

  @override
  String get discardAndLeave => 'Discard and leave';

  @override
  String get leave => 'Leave';

  @override
  String get saveAndLeave => 'Save and leave';

  @override
  String get restart => 'Restart';

  @override
  String get whoSings => 'Who is singing?';

  @override
  String toSing(String title, String artist) {
    return 'To sing $title, by $artist.';
  }

  @override
  String sessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions',
      one: '1 session',
      zero: 'Never sang',
    );
    return '$_temp0';
  }

  @override
  String sessionsAndRecord(String sessions, String record) {
    return '$sessions · record $record';
  }

  @override
  String get newSinger => 'New user';

  @override
  String get newUserAccount =>
      'Each person sings with their own account: scores are kept with it and can go to the world ranking. Only the username is shown there, never the email.';

  @override
  String get newUserMany =>
      'Unlike most programs, here several people can stay signed in at the same time, each in their own account. Each person signs in once; after that, just pick your card before singing, without signing anyone out.';

  @override
  String get guest => 'Guest';

  @override
  String get guestHint => 'No account · history only';

  @override
  String get guestOffBoard =>
      'Guest: the score stays in the history only, off every ranking';

  @override
  String get country => 'Country';

  @override
  String get countryHint =>
      'The flag appears next to your name on the world ranking';

  @override
  String get countrySearch => 'Search country';

  @override
  String get countryNone => 'No country';

  @override
  String accountTitle(String name) {
    return 'Account $name';
  }

  @override
  String get accountHint =>
      'Username, email, password, country or delete the account';

  @override
  String get accountEdit => 'Edit account';

  @override
  String get accountUsername => 'Change username';

  @override
  String accountUsernameDone(String name) {
    return 'You are now $name on the world ranking, also on old scores.';
  }

  @override
  String get accountEmail => 'Change email';

  @override
  String accountEmailIntro(String email) {
    return 'Now: $email. We send a link to the new email (and another to the current one); the change only takes effect after you confirm.';
  }

  @override
  String get accountNewEmail => 'New email';

  @override
  String get accountEmailSend => 'Send link';

  @override
  String accountEmailSent(String email) {
    return 'Link sent to $email. Until you confirm, the account stays on the current email.';
  }

  @override
  String get accountPassword => 'Change password';

  @override
  String get accountCurrentPassword => 'Current password';

  @override
  String get accountNewPassword => 'New password';

  @override
  String get accountPasswordDone => 'Password changed.';

  @override
  String get accountSamePassword =>
      'The new password is the same as the current one.';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteHint =>
      'Deletes the account and all your scores on the world ranking. Cannot be undone';

  @override
  String get accountDeleteGo => 'Delete';

  @override
  String accountDeleteAsk(String name) {
    return 'Delete the account $name?';
  }

  @override
  String get accountDeleteDetail =>
      'The account, the username and every score and voice sent to the world ranking are deleted forever. On this computer the user stays, with history and recordings, but without an account.';

  @override
  String get accountDeletePassword => 'Type the password to confirm.';

  @override
  String get accountDeleted =>
      'Account deleted. The user stays on this computer, without an account.';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get forgotIntro =>
      'Type the account email. We send a code so you can create a new password right here.';

  @override
  String get forgotSend => 'Send code';

  @override
  String forgotSent(String email) {
    return 'If $email has an account, the code arrives in a moment (check spam too). Type the code and the new password.';
  }

  @override
  String get forgotCode => 'Code from the email';

  @override
  String get forgotResend => 'Send again';

  @override
  String get forgotWrongCode =>
      'Wrong or expired code. Check it or ask for another.';

  @override
  String get forgotDone => 'Password changed. Sign in with the new password.';

  @override
  String get support => 'Support the project';

  @override
  String get supportHint =>
      'Kara-o-que? is free. If you want to help, this opens the Ko-fi page in the browser';

  @override
  String get name => 'Name';

  @override
  String get register => 'Add';

  @override
  String get noRecordings => 'No recordings yet';

  @override
  String get noRecordingsDetail => 'Turn on “Record my voice” before you sing.';

  @override
  String get deleteRecording => 'Delete the recording?';

  @override
  String deleteRecordingDetail(String title, String when) {
    return '$title, $when. The file is gone for good; the score stays in the history.';
  }

  @override
  String sungFor(String time) {
    return '$time sung';
  }

  @override
  String get lostSong => 'Song missing';

  @override
  String get lostTip =>
      'The song is no longer on this computer. Open it to bring the song back or to listen to the voice only.';

  @override
  String get lostUnknown =>
      'The program does not know which USDB version this song came from, so it cannot download it. You can listen to the voice only.';

  @override
  String get cantOpen => 'Can\'t open';

  @override
  String get openingRecording => 'Opening the recording…';

  @override
  String get escGoesBack => 'Esc goes back to the list';

  @override
  String get effectsOn => 'Effects on';

  @override
  String get effectsOff => 'Effects off';

  @override
  String gainNow(String db) {
    return 'Recorded voice volume: $db dB';
  }

  @override
  String songGainNow(String db) {
    return 'This song only: $db dB';
  }

  @override
  String get outputLost =>
      'The audio output was disconnected. Connect it again to continue.';

  @override
  String get musicChanged =>
      'The song\'s audio changed after the recording: the voice may be out of place.';

  @override
  String get voiceEffects => 'Voice effects';

  @override
  String get voiceEffectsHint =>
      'Applies when listening and exporting. The recorded file does not change.';

  @override
  String get voiceGain => 'Recorded voice volume';

  @override
  String get voiceGainHint => 'For every recording';

  @override
  String get songGain => 'Volume for this song only';

  @override
  String get songGainHint => 'Added to the general volume, for this user';

  @override
  String get reverb => 'Reverb';

  @override
  String get reverbHint => 'The echo of a room';

  @override
  String get room => 'Room';

  @override
  String get roomSmall => 'Small room';

  @override
  String get roomStage => 'Stage';

  @override
  String get roomChurch => 'Church';

  @override
  String get compression => 'Compression';

  @override
  String get compressionHint => 'Brings quiet and loud parts closer';

  @override
  String get low => 'Bass';

  @override
  String get mid => 'Mids';

  @override
  String get high => 'Treble';

  @override
  String get lowCut => 'Cut low rumble';

  @override
  String get lowCutHint => 'Removes microphone bumps and vibration';

  @override
  String get export => 'Export';

  @override
  String get exported => 'Exported';

  @override
  String get exportWhat => 'What to export';

  @override
  String get exportFormat => 'Format';

  @override
  String get voiceAndMusic => 'Voice and music';

  @override
  String get voiceOnly => 'Voice only';

  @override
  String get fileVoiceAndMusic => 'voice and music';

  @override
  String get fileVoiceOnly => 'voice only';

  @override
  String get exportHint =>
      'Comes out as it is playing, with the current volumes and effects.';

  @override
  String get video => 'Video';

  @override
  String get fileVideo => 'video';

  @override
  String get videoFps => 'Frames per second';

  @override
  String get videoFpsHint =>
      '30: smaller file, ready sooner; 60: smoother motion';

  @override
  String get videoHint =>
      'The curve, lyrics and score, with the current volumes and effects. Takes a few minutes.';

  @override
  String get errVideoTool => 'Exporting video needs UVR';

  @override
  String get errVideoToolDo =>
      'The program that makes the MP4 comes with Ultimate Vocal Remover. Install UVR 6 on this computer.';

  @override
  String timeLeft(String time) {
    return '$time left';
  }

  @override
  String get showInFolder => 'Show in folder';

  @override
  String get records => 'Records';

  @override
  String get history => 'History';

  @override
  String get noRecords => 'No records yet';

  @override
  String get noRecordsDetail => 'Sing a whole song to enter the scoreboard.';

  @override
  String get noSessions => 'No sessions yet';

  @override
  String get noSessionsDetail => 'Every time you sing and save shows up here.';

  @override
  String get recordingWasDeleted => 'This session\'s recording was deleted.';

  @override
  String get sessionNotRecorded => 'This session was not recorded.';

  @override
  String get incomplete => 'Incomplete';

  @override
  String get offScores => 'Off the scoreboard';

  @override
  String get oldCount => 'Old scoring';

  @override
  String get hasRecording => 'Has a recording';

  @override
  String get catAudio => 'Audio';

  @override
  String get catMicrophone => 'Microphone and detection';

  @override
  String get catVoice => 'Voice and effects';

  @override
  String get catVolumes => 'Starting volumes';

  @override
  String get catRecordings => 'Recordings';

  @override
  String get catSongs => 'Songs and separation';

  @override
  String get catLook => 'Look and language';

  @override
  String get catSingers => 'Users';

  @override
  String get noSingers => 'No users yet';

  @override
  String get microphone => 'Microphone';

  @override
  String get output => 'Audio output';

  @override
  String get systemDefault => 'Windows default';

  @override
  String get deviceOff => 'Not connected now; using the Windows default';

  @override
  String get delay => 'Delay compensation';

  @override
  String get delayHint =>
      'Time from the sound going out to your voice coming back. Measure it with “Calibrate audio”.';

  @override
  String delayMeasured(String when) {
    return 'Measured on $when';
  }

  @override
  String get calibrate => 'Calibrate audio';

  @override
  String get calibrateHint =>
      'Measures the delay with the headphone against the microphone';

  @override
  String get calibrateSteps =>
      'Hold one side of the headphone against the microphone and leave the Windows volume at a normal level. I will play short sounds for 14 seconds. Stay quiet.';

  @override
  String get calibrating =>
      'Measuring. Stay quiet and do not move the headphone.';

  @override
  String calibrated(String heard, String played) {
    return 'The microphone heard $heard of $played sounds, and the delay was steady.';
  }

  @override
  String calibrationShaky(String heard, String played) {
    return 'The microphone heard $heard of $played sounds, but the delay varied. Hold the headphone closer and repeat.';
  }

  @override
  String get useThis => 'Use this value';

  @override
  String get sameVolume => 'Same volume for every song';

  @override
  String get sameVolumeHint => 'Evens out songs recorded louder or quieter';

  @override
  String get micHeard => 'Hearing your voice';

  @override
  String get micQuiet => 'Below the minimum volume: counts as silence';

  @override
  String get sensitivity => 'Microphone sensitivity';

  @override
  String get sensitivityHint =>
      'Minimum volume to count as voice. Lower hears quieter sounds.';

  @override
  String get anyOctave => 'Accept any octave';

  @override
  String get anyOctaveHint =>
      'Singing the same note lower or higher also counts';

  @override
  String get whenSinging => 'WHEN SINGING';

  @override
  String get whenListening => 'WHEN LISTENING TO RECORDINGS';

  @override
  String get recordByDefault => 'Start with recording on';

  @override
  String get recordByDefaultHint => 'You can change it before each song';

  @override
  String get spaceLimit => 'Space for recordings';

  @override
  String spaceLimitHint(String mb) {
    return 'Using $mb MB. Over the limit, the oldest are deleted.';
  }

  @override
  String get recordingsFolder => 'Recordings folder';

  @override
  String get exportFolder => 'Export folder';

  @override
  String get songFolders => 'Songs folder';

  @override
  String get songFolder => 'Songs folder';

  @override
  String get addFolder => 'Add a folder';

  @override
  String get addFolderHint =>
      'A folder with UltraStar songs; subfolders are included';

  @override
  String get lastFolder => 'At least one songs folder is needed.';

  @override
  String get removeFolder => 'Remove this folder from the list?';

  @override
  String removeFolderDetail(String path) {
    return '$path\nNothing is deleted from the disk.';
  }

  @override
  String get uvrMissing =>
      'Splits the voice from the music and changes the key';

  @override
  String get installed => 'Installed';

  @override
  String get notInstalled => 'Not installed';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'Same as Windows';

  @override
  String get fullScreen => 'Full screen';

  @override
  String get fullScreenHint => 'F11 switches on any screen';

  @override
  String get version => 'Version';

  @override
  String removeSinger(String name) {
    return 'Sign out and remove $name from the list?';
  }

  @override
  String get removeSingerDetail =>
      'Scores and recordings are kept. Adding the same name brings everything back.';

  @override
  String get removeAccountDetail =>
      'Signs out of the account on this PC and removes the user from the list. Scores and recordings are kept and come back when you sign in to that account again.';

  @override
  String deviceOn(String name) {
    return 'Connected: $name';
  }

  @override
  String deviceGone(String name) {
    return 'Disconnected: $name';
  }

  @override
  String get keyOriginalCurve => 'original curve';

  @override
  String get keyDiagnostics => 'diagnostics';

  @override
  String get originalShown => 'Original voice curve shown';

  @override
  String get originalHidden => 'Original voice curve hidden';

  @override
  String get showOriginal => 'Show the original voice curve';

  @override
  String get showOriginalHint =>
      'C switches during the song; also applies to recordings';

  @override
  String get cover => 'Coverage';

  @override
  String get showMomentum => 'Show the momentum and coverage gauges';

  @override
  String get showMomentumHint =>
      'Momentum rises with every box you hit and falls with every miss. Coverage is how much of the latest boxes you sang in tune. They do not change the score';

  @override
  String get difficulty => 'Gauge difficulty';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyHint =>
      'Applies from the next song on and is kept with the session. The harder it is, the more in tune you must be to climb and the more a miss costs. Does not change the score';

  @override
  String get gaugeSize => 'Gauge size';

  @override
  String get gaugeSizeHint =>
      'Applies when singing and when listening to recordings';

  @override
  String get gaugeSmall => 'Small';

  @override
  String get gaugeMedium => 'Medium';

  @override
  String get gaugeLarge => 'Large';

  @override
  String get momentumCold => 'Cold';

  @override
  String get momentumWarm => 'Warming up';

  @override
  String get momentumHot => 'On a roll';

  @override
  String get momentumFire => 'On fire!';

  @override
  String bestMomentum(String count, String level) {
    return 'Best momentum: $count ($level)';
  }

  @override
  String get momentumRecord => 'Personal best!';

  @override
  String get perfectRun => 'Not a single box missed!';

  @override
  String get diagQuiet => 'Too quiet';

  @override
  String get diagNoise => 'Not periodic';

  @override
  String get diagVoice => 'Has a pitch';

  @override
  String get diagTooShort => 'Too short';

  @override
  String get diagLevel => 'Volume';

  @override
  String get diagPeriod => 'Periodicity';

  @override
  String diagLimit(String value, String limit) {
    return '$value (limit $limit)';
  }

  @override
  String get diagAnalyzing => 'Original voice: analyzing…';

  @override
  String get diagNoOriginal =>
      'Original voice: this song has no separate vocals';

  @override
  String diagCoverage(String part) {
    return '$part of the vocals has a pitch with these limits';
  }

  @override
  String diagLatency(String input, String output, String delay) {
    return 'Windows: input $input ms, output $output ms · delay $delay ms';
  }

  @override
  String diagFaults(String output, String mic) {
    return 'Dropouts: $output in the output, $mic in the microphone';
  }

  @override
  String get diagNoFaults => 'No audio dropouts';

  @override
  String diagStalls(String count) {
    return 'Screen freezes (over 0.1 s): $count';
  }

  @override
  String get diagNoStalls => 'No screen freezes';

  @override
  String diagPeak(String db) {
    return 'Peak in this song: $db dB (0 = clips)';
  }

  @override
  String get diagClipped => 'Clipped: lower the microphone gain';

  @override
  String get addSongs => 'Add songs';

  @override
  String get keyAddSongs => 'add songs';

  @override
  String get addStep1 => 'Find the song on USDB';

  @override
  String get addStep1Do =>
      'The UltraStar site has the notes and lyrics. Download the .txt (a free account is needed).';

  @override
  String get addStep2 => 'Put the .txt in the inbox folder';

  @override
  String get addStep3 => 'Prepare';

  @override
  String get addStep3Do =>
      'The program downloads the audio from the YouTube video named in the .txt and separates the voice from the instrumental.';

  @override
  String get openUsdb => 'Open USDB';

  @override
  String get openInbox => 'Open the folder';

  @override
  String prepareN(String count) {
    return 'Prepare $count';
  }

  @override
  String get prepareNone => 'Nothing to prepare';

  @override
  String get stopPreparing => 'Stop';

  @override
  String get haveFolder => 'Already have UltraStar songs on this computer?';

  @override
  String get addSongFolder => 'Add the folder';

  @override
  String get inboxEmpty => 'The inbox folder is empty';

  @override
  String get inboxEmptyDo => 'The .txt files you put there show up here.';

  @override
  String get issueNotASong => 'Not an UltraStar song';

  @override
  String get issueNoVideo => 'No YouTube link in the #VIDEO tag';

  @override
  String get issueFolderExists => 'A folder with this name already exists';

  @override
  String get prepWaiting => 'Queued';

  @override
  String get prepReady => 'Ready to prepare';

  @override
  String get prepDone => 'Ready to sing';

  @override
  String get stepStarting => 'Starting';

  @override
  String get stepDownloader => 'Downloading yt-dlp (24 MB)';

  @override
  String get stepJsEngine => 'Downloading Deno (44 MB)';

  @override
  String get stepModel => 'Downloading the separation model (913 MB)';

  @override
  String get stepDownloading => 'Downloading from YouTube';

  @override
  String get stepConverting => 'Converting the audio';

  @override
  String get stepUpdating => 'Updating yt-dlp';

  @override
  String get stepLoadingModel => 'Loading the separation model';

  @override
  String get stepSeparating => 'Separating the voice';

  @override
  String get stepSaving => 'Saving voice and instrumental';

  @override
  String leftMinutes(String n) {
    return 'about $n min left';
  }

  @override
  String leftSeconds(String n) {
    return 'about $n s left';
  }

  @override
  String get uvrNeeded => 'Ultimate Vocal Remover is missing';

  @override
  String get uvrNeededDo =>
      'It is what separates the voice from the music. Install version 6 and come back.';

  @override
  String get uvrDownload => 'UVR page';

  @override
  String get searchAgainShort => 'Look again';

  @override
  String get noticeTitle => 'Before downloading';

  @override
  String get noticeText =>
      'Only download songs you have the right to use. The audio comes from YouTube and stays on this computer.';

  @override
  String get firstTimeTitle => 'The first time';

  @override
  String firstTimeText(String list) {
    return 'The program will download from the official sites, checking each file:\n$list';
  }

  @override
  String get firstTimeTools => '• yt-dlp and Deno, to read YouTube (68 MB)';

  @override
  String get firstTimeModel =>
      '• the model that separates the voice (913 MB, kept in the UVR folder)';

  @override
  String get continueAction => 'Continue';

  @override
  String prepFinished(String done, String failed) {
    return 'Preparation finished: $done ready, $failed with problems.';
  }

  @override
  String get prepRunningExit => 'Songs are being prepared';

  @override
  String get prepRunningExitDo =>
      'Closing now stops it. The song in progress goes back to the queue.';

  @override
  String get closeAnyway => 'Close';

  @override
  String get closeProgram => 'Close the program';

  @override
  String get separationModel => 'Separation model';

  @override
  String get separationModelHint =>
      'The default is MB-Roformer-Kim. Other models are installed through UVR itself.';

  @override
  String get loadingModels => 'Reading the UVR models…';

  @override
  String defaultModel(String name) {
    return '$name (default)';
  }

  @override
  String get errNoUvr => 'Ultimate Vocal Remover is missing';

  @override
  String get errNoUvrDo => 'Install UVR 6 to separate the voice from songs.';

  @override
  String get errFolderExists => 'A folder with this name already exists';

  @override
  String get errFolderExistsDo => 'Rename the .txt or the existing folder.';

  @override
  String get errDownload => 'Could not download from YouTube';

  @override
  String errDownloadDo(String detail) {
    return 'Check the link in the #VIDEO tag. ($detail)';
  }

  @override
  String get errSeparation => 'UVR did not separate the voice';

  @override
  String errSeparationDo(String detail) {
    return 'Try again or choose another model. ($detail)';
  }

  @override
  String get errNoStems => 'This model does not separate the voice';

  @override
  String errNoStemsDo(String detail) {
    return 'Choose another model in Settings > Songs. ($detail)';
  }

  @override
  String get errNetwork => 'Could not download';

  @override
  String errNetworkDo(String detail) {
    return 'Check the internet and try again; what already arrived is kept. ($detail)';
  }

  @override
  String get errCorrupted =>
      'The downloaded file does not match the official one';

  @override
  String errCorruptedDo(String detail) {
    return 'Try again. ($detail)';
  }

  @override
  String get errDiskFull => 'Not enough disk space';

  @override
  String errDiskFullDo(String detail) {
    return 'Free 1.1 GB on $detail.';
  }

  @override
  String get voiceHeard =>
      'Green: the detector hears your voice (volume and strictness). Red: one of them blocked it.';

  @override
  String get liveMonitor => 'Hear my voice on the speaker';

  @override
  String get liveMonitorHint =>
      'Live monitoring through the program\'s output, with the Voice and effects settings. Turn it off if your microphone already has its own monitoring';

  @override
  String get liveMonitorVolume => 'Monitoring volume';

  @override
  String get listenMic => 'Hear the microphone in the headphones';

  @override
  String get listenMicHint =>
      'Clean voice, no effects, only while this screen is open. Use headphones: through speakers the voice goes back into the microphone and squeals';

  @override
  String get listenWithFx => 'Hear my voice with the effects';

  @override
  String get listenWithFxHint =>
      'Sing and adjust the effects below while hearing the result, only while this screen is open. Use headphones. The recorded voice volume does not change what you hear here';

  @override
  String get uvrReminderTitle => 'Ultimate Vocal Remover 6 was not installed';

  @override
  String get dontRemind => 'Don\'t remind me again';

  @override
  String get keyMonitor => 'voice on speaker';

  @override
  String get monitorName => 'Your voice on the speaker';

  @override
  String get voiceFile => 'Voice from a file instead of the microphone (test)';

  @override
  String get voiceFileHint =>
      'To compare versions: the song plays and the file\'s voice is measured as if it came from the microphone. Use a voice exported without effects that starts with the song. Nothing is recorded or saved.';

  @override
  String get voiceFilePick => 'Choose file';

  @override
  String voiceFileBadge(String name) {
    return 'Test: voice from $name (not saved)';
  }

  @override
  String get voiceFileLoading => 'Opening the file...';

  @override
  String get voiceFileVolume => 'Voice from the file';

  @override
  String get keyGreenHits => 'hit colors';

  @override
  String get greenHitsOn => 'Hit colors: on';

  @override
  String get greenHitsOff => 'Hit colors: off';

  @override
  String get greenHits => 'Hit colors';

  @override
  String get greenHitsHint =>
      'Where you hit the note, box and curve go from orange (half a semitone away) to green (0.1 or less). Off, the box turns green and the curve stays white. The score does not change. L switches during the song';

  @override
  String get curveGap => 'Bridge short gaps in the curve';

  @override
  String get curveGapHint =>
      'Detection gaps up to this long are bridged; 0 = the curve breaks at every gap. Does not change the score';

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
    return 'SwiftF0 $yin · minimum volume $gate dB · window $window · $low–$high Hz · $rate/s · hit ±$tol · delay $delay ms · octave folding $fold';
  }

  @override
  String get foldOn => 'on';

  @override
  String get foldOff => 'off';

  @override
  String get catOnline => 'World ranking';

  @override
  String get onlineIntro =>
      'Each user signs in to their own account on the \"Who is singing?\" screen (E signs in, C creates an account), and several people can each be in their own account on this PC. Eligible scores go to the world ranking, always with the recorded voice, when you choose (on the result screen or in History) or all automatically. Only the username is shown there, never the email, and anyone with an account can listen. To edit an account or sign out of it, use Settings > Users.';

  @override
  String get onlineSignIn => 'Sign in';

  @override
  String get onlineSignInHint => 'I already have an account';

  @override
  String get onlineSignUp => 'Create account';

  @override
  String get onlineSignUpHint => 'Email, password and a public username';

  @override
  String onlineAccount(String name) {
    return 'Account: $name';
  }

  @override
  String get onlineSignOut => 'Sign out';

  @override
  String get onlineSinger => 'Singer for this account';

  @override
  String get onlineSingerHint =>
      'Their record-eligible scores can go to the world ranking';

  @override
  String get onlineNobody => 'None';

  @override
  String get onlineQueue => 'Upload queue';

  @override
  String onlineQueueHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n scores waiting to upload',
      one: '1 score waiting to upload',
      zero: 'Nothing waiting',
    );
    return '$_temp0';
  }

  @override
  String get onlineSend => 'Send now';

  @override
  String get onlineEmail => 'Email';

  @override
  String get onlineEmailHint =>
      'Only to sign in and reset the password; never shown in the ranking';

  @override
  String get onlinePassword => 'Password';

  @override
  String get onlinePasswordHint => 'At least 8 characters';

  @override
  String get onlineUsername => 'Username';

  @override
  String get onlineUsernameRule =>
      '3 to 20 letters without accents, numbers, _ . or -; shown in the ranking';

  @override
  String get onlineCheckEmail =>
      'Account created. Open the confirmation email, then sign in here.';

  @override
  String onlineSignedIn(String name) {
    return 'Signed in as $name.';
  }

  @override
  String get onlineOffline => 'Can\'t reach the ranking. Try again later.';

  @override
  String get onlineWrongLogin => 'Wrong email or password.';

  @override
  String get onlineEmailNotConfirmed =>
      'Email not confirmed yet: open the message you received.';

  @override
  String get onlineUsernameTaken => 'That username is taken.';

  @override
  String get onlineWeakPassword => 'Weak password: use at least 8 characters.';

  @override
  String get onlineEmailTaken => 'An account with that email already exists.';

  @override
  String get onlineBadEmail => 'That email doesn\'t look valid.';

  @override
  String get onlineTooMany => 'Too many attempts. Wait a few minutes.';

  @override
  String get onlineOther =>
      'The ranking didn\'t accept it now. Try again later.';

  @override
  String get onlineAutoSend => 'Send every score automatically';

  @override
  String get onlineAutoSendHint =>
      'Off: only the sessions you pick go, on the result screen or in History. On: every new record-eligible score goes by itself, with the voice.';

  @override
  String get onlineSendThis => 'Send to the world ranking';

  @override
  String get keySendOnline => 'send to world ranking';

  @override
  String get uploadPending =>
      'Queued for the world ranking: it goes when there is internet';

  @override
  String get uploadSent => 'Sent to the world ranking';

  @override
  String get uploadRefused => 'The world ranking did not accept this score';

  @override
  String get uploadNoAccount =>
      'To send it to the world ranking, this user needs to sign in to an account (\"Who is singing?\" screen, key E)';

  @override
  String get jumpedShort => 'With skips';

  @override
  String get whyIncomplete =>
      'Not on the scoreboard: the song did not reach the end';

  @override
  String get whyOff =>
      'Not on the scoreboard: it was saved off it, or it is the guest\'s';

  @override
  String get whyOld =>
      'Not on the scoreboard: the score uses an old calculation';

  @override
  String get whyPractice =>
      'Not on the world ranking: less than 80% of the song was sung';

  @override
  String get whyJumped =>
      'Not on the world ranking: a skip went over notes, forward or back';

  @override
  String get uploadNotEligible =>
      'Only complete scores, with no skips and not practice, go to the world ranking';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get uploadNoSummary =>
      'This session is from before version 0.11 and lacks the note-by-note summary the world ranking checks: it cannot be sent';

  @override
  String get tabOnline => 'World';

  @override
  String get tabLocal => 'Local';

  @override
  String get keyLocal => 'local';

  @override
  String get keyOnline => 'world';

  @override
  String get keyFilter => 'filter';

  @override
  String get boardAll => 'All';

  @override
  String get boardMine => 'Only mine';

  @override
  String get boardEmpty => 'No scores in the world ranking yet';

  @override
  String get boardEmptyDetail =>
      'Sing a whole song and send the score to see it here.';

  @override
  String get boardMineEmpty => 'None of your songs is in the world ranking';

  @override
  String boardSingers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get keyOnlineSong => 'see in the world ranking';

  @override
  String get boardNoSong =>
      'Nobody has sent a score for this song to the world ranking yet';

  @override
  String get boardLoading => 'Loading the world ranking…';

  @override
  String get errNameTaken => 'That name is already taken';

  @override
  String get errNameTakenDo =>
      'Another user on this PC already has that name. Rename them first (right-click > Rename).';

  @override
  String linkAsk(String user, String account) {
    return 'Link $user to the account $account?';
  }

  @override
  String linkAskDetail(String user, String account) {
    return 'The scores of $user on this PC become part of the account $account, and the name becomes $account. No history is lost.';
  }

  @override
  String get link => 'Link';

  @override
  String get userSignIn => 'Sign in to an account';

  @override
  String get userSignInAgain => 'Sign in to the account again';

  @override
  String get rename => 'Rename';

  @override
  String get keySignIn => 'sign in';

  @override
  String get keySignUp => 'create account';

  @override
  String get keyUserMenu => 'user options';

  @override
  String get signInWithAccount => 'Sign in with an account';

  @override
  String get userOnline => 'Connected to the world ranking';

  @override
  String get onlineNoLogin =>
      'Not signed in on this PC: scores wait in the queue';

  @override
  String get youtubeAccount => 'YouTube account';

  @override
  String get youtubeAccountHint =>
      'For age-restricted videos. yt-dlp uses the browser\'s login only while downloading; the program stores and sends nothing.';

  @override
  String get youtubeChromiumHint =>
      'On Windows, Chrome, Edge and similar browsers usually block this. If it fails, use Firefox or a cookies file.';

  @override
  String get youtubeAccountOff => 'Off';

  @override
  String get youtubeAccountFile => 'Cookies file';

  @override
  String get cookiesFile => 'Cookies file';

  @override
  String get cookiesFileHint =>
      'cookies.txt exported from the browser by an extension (Netscape format). No file chosen.';

  @override
  String get youtubeWarnTitle => 'Use your YouTube account?';

  @override
  String get youtubeWarnText =>
      'To download age-restricted videos, yt-dlp will read YouTube\'s cookies from the chosen browser (or the file) for every song it downloads, and sign in as you. You must be signed in to YouTube in that browser, with an adult account.\n\nKara-o-que does not store, show or send these cookies: they only go to yt-dlp, on your computer. Still, they give access to your account: do not share the cookies file.\n\nGoogle dislikes automated downloads and, in rare cases, may ask for verification or limit the account. If you prefer, use a secondary account.';

  @override
  String get useAccount => 'Use my account';

  @override
  String get errAgeRestricted => 'Age-restricted video';

  @override
  String errAgeRestrictedDo(String where) {
    return 'YouTube only allows this video for adult accounts. Turn on “YouTube account” in $where and try again.';
  }

  @override
  String get errAgeAccount => 'YouTube refused even with your account';

  @override
  String errAgeAccountDo(String detail) {
    return 'Check that you are signed in to YouTube in that browser, with an adult account, and try again. ($detail)';
  }

  @override
  String get errCookies => 'Could not read your YouTube account';

  @override
  String errCookiesDo(String where, String detail) {
    return 'Close the browser and try again. Chrome and Edge on Windows usually block this: use Firefox or a cookies file in $where. ($detail)';
  }

  @override
  String get createScale => 'Create scale';

  @override
  String get keyCreateScale => 'create scale';

  @override
  String get scaleScreen => 'Practice scale';

  @override
  String get scaleIntro =>
      'The program plays the scale on a piano and adds it to your songs. Scores count on the rankings, like any song.';

  @override
  String get scaleKind => 'Scale';

  @override
  String get scaleMajor => 'Major';

  @override
  String get scaleNaturalMinor => 'Natural minor';

  @override
  String get scaleHarmonicMinor => 'Harmonic minor';

  @override
  String get scaleMelodicMinor => 'Melodic minor';

  @override
  String get scaleMelodicHint =>
      'Goes up with a major 6th and 7th and comes down as the natural minor';

  @override
  String get scaleMajorPentatonic => 'Major pentatonic';

  @override
  String get scaleMinorPentatonic => 'Minor pentatonic';

  @override
  String get scaleChromatic => 'Chromatic';

  @override
  String get scaleDorian => 'Dorian mode';

  @override
  String get scalePhrygian => 'Phrygian mode';

  @override
  String get scaleLydian => 'Lydian mode';

  @override
  String get scaleMixolydian => 'Mixolydian mode';

  @override
  String get scaleLocrian => 'Locrian mode';

  @override
  String get scaleTonic => 'Key';

  @override
  String get scaleTonicHint => 'The note where the scale starts and ends';

  @override
  String get scaleOctave => 'Octave';

  @override
  String get scaleOctaveHint =>
      '4 is the octave of middle C. Low voices usually do well in 2 and 3; high voices in 3 and 4';

  @override
  String get scaleSpan => 'Range';

  @override
  String get scaleSpanOne => '1 octave';

  @override
  String get scaleSpanTwo => '2 octaves';

  @override
  String get scaleDirection => 'Direction';

  @override
  String get scaleUp => 'Up';

  @override
  String get scaleDown => 'Down';

  @override
  String get scaleUpDown => 'Up and down';

  @override
  String get scaleNoteLength => 'Length of each note';

  @override
  String get scaleGap => 'Gap between notes';

  @override
  String get scaleGapHint =>
      'Silence to breathe or get ready for the next note';

  @override
  String get scaleRepeats => 'Repetitions';

  @override
  String scaleSeconds(String s) {
    return '$s s';
  }

  @override
  String get scaleNotes => 'Notes';

  @override
  String scaleTotal(String time) {
    return 'Total length: $time';
  }

  @override
  String get scaleCreate => 'Create and open';

  @override
  String get scaleCreating => 'Creating the scale...';

  @override
  String get scaleCreated => 'Scale added to Songs';

  @override
  String get scaleExisted => 'This scale already existed: opening it';

  @override
  String get scaleFolder => 'Practice scales';

  @override
  String get scaleNoteNames => 'C,C#,D,D#,E,F,F#,G,G#,A,A#,B';

  @override
  String get stateExercise => 'Practice scale';

  @override
  String get filterExercises => 'Scales';

  @override
  String scaleTitle(String note, String scale) {
    return 'Scale $note $scale';
  }

  @override
  String get scaleSound => 'Sound';

  @override
  String get scaleSoundPiano => 'Piano';

  @override
  String get scaleSoundSynth => 'Synthesized';

  @override
  String get scaleSoundPianoHint =>
      'Recorded grand piano (Salamander Grand Piano by Alexander Holm, CC-BY 3.0 license)';

  @override
  String get usdbSearch => 'Search USDB';

  @override
  String get usdbIntro =>
      'Sign in with your USDB account to search for songs and download the .txt straight into the inbox folder.';

  @override
  String get usdbUser => 'USDB username';

  @override
  String get usdbPassword => 'Password';

  @override
  String get usdbRemember => 'Remember on this PC';

  @override
  String get usdbRememberHint =>
      'The password is kept in the Windows Credential Manager.';

  @override
  String get usdbSignIn => 'Sign in';

  @override
  String get usdbSignOut => 'Sign out';

  @override
  String get usdbForget => 'Sign out and forget the password';

  @override
  String usdbSignedIn(String name) {
    return 'Signed in as $name';
  }

  @override
  String get usdbCreate => 'Create a USDB account';

  @override
  String get usdbOpenRegister => 'Register on the website';

  @override
  String get usdbArtist => 'Artist';

  @override
  String get usdbTitle => 'Title';

  @override
  String get usdbFind => 'Search';

  @override
  String get usdbSearching => 'Searching USDB...';

  @override
  String get usdbNoResults => 'No songs found.';

  @override
  String usdbResults(String count) {
    return '$count songs found';
  }

  @override
  String get usdbDownload => 'Download';

  @override
  String usdbDownloaded(String file) {
    return 'Saved in the inbox folder: $file';
  }

  @override
  String get usdbDownloadedMark => 'downloaded';

  @override
  String get usdbHave => 'already downloaded';

  @override
  String get usdbSameName => 'Same name in your songs';

  @override
  String get usdbSameNameTip =>
      'You already have a song with this artist and title, but there is no way to tell if it is this same USDB version. If it is a different one, the download will say the folder already exists.';

  @override
  String get usdbDemo => 'Demo mode: a pretend USDB, nothing leaves this PC.';

  @override
  String get usdbLicenseTitle => 'USDB licence agreement';

  @override
  String get usdbLicenseText =>
      'By creating the account you accept the USDB licence agreement: the site stores and checks your data, and offers only the .txt files (never audio or video). Read the full agreement on the website before accepting.';

  @override
  String get usdbLicenseRead => 'Read the agreement on the website';

  @override
  String get usdbAccept => 'I accept';

  @override
  String usdbAcceptWait(String seconds) {
    return 'I accept ($seconds)';
  }

  @override
  String get usdbEmail => 'Email';

  @override
  String get usdbRepeat => 'Repeat the password';

  @override
  String get usdbPasswordsDiffer => 'The passwords don\'t match.';

  @override
  String get usdbCheckMail =>
      'Account created. If USDB sends you an email, confirm it and then sign in here.';

  @override
  String get usdbAccountCreated => 'Account created and signed in.';

  @override
  String get usdbSigningIn => 'Signing in to USDB...';

  @override
  String get usdbFillSearch => 'Fill in at least one search field.';

  @override
  String get errUsdbOff => 'USDB search is turned off';

  @override
  String get errUsdbOffDo =>
      'It was turned off in config.json (\"usdb\": \"enabled\").';

  @override
  String get errUsdbLogin => 'Wrong USDB username or password';

  @override
  String get errUsdbLoginDo =>
      'Check what you typed. This is your USDB website account, not the world ranking one.';

  @override
  String get errUsdbRegister => 'USDB did not accept the registration';

  @override
  String get errUsdbRegisterDo =>
      'The name may be taken or the email may be invalid. Try another name, or register on the website.';

  @override
  String get errUsdbSession => 'The USDB session ended';

  @override
  String get errUsdbSessionDo => 'Sign in to your USDB account again.';

  @override
  String get errUsdbSite => 'The USDB website changed';

  @override
  String get errUsdbSiteDo =>
      'The program did not understand the website\'s page and needs an update. The page was kept in the data folder (usdb-paginas).';

  @override
  String get errUsdbBusy => 'USDB asked us to wait';

  @override
  String get errUsdbBusyDo =>
      'Too many requests. Wait a few minutes and try again.';

  @override
  String get errUsdbOffline => 'No answer from USDB';

  @override
  String errUsdbOfflineDo(String detail) {
    return 'Check the internet or try later. ($detail)';
  }

  @override
  String get usdbPrepareNow => 'Prepare now';

  @override
  String get usdbAutoPrepare => 'Prepare new songs automatically';

  @override
  String get usdbAutoPrepareHint =>
      'Covers songs downloaded from USDB and .txt files put in the \"To download\" folder: the program downloads the YouTube audio, separates the voice and adds it to your songs, one at a time. A song that failed is not retried on its own.';

  @override
  String get usdbSingReady => 'Ready to sing';

  @override
  String usdbSingReadyTell(String title) {
    return '$title is ready to sing, in Songs.';
  }

  @override
  String get usdbQueueTitle => 'New songs queue';

  @override
  String get usdbQueueContinue => 'Continue';

  @override
  String get usdbQueueShow => 'Show the queue';

  @override
  String get usdbQueueHide => 'Collapse the queue';

  @override
  String usdbQueueReady(String ready, String total) {
    return '$ready of $total ready';
  }

  @override
  String usdbQueueFailed(String count) {
    return '$count with problems';
  }

  @override
  String get usdbQueueClear => 'Clear the list';

  @override
  String get usdbQueuePaused => 'Queue stopped.';

  @override
  String get usdbQueued => 'Queued';

  @override
  String get usdbTxtDownloading => 'Downloading the .txt';

  @override
  String get usdbDownloadedOnly => 'Downloaded (not prepared yet)';

  @override
  String usdbQueueMore(String count) {
    return '+$count queued';
  }

  @override
  String usdbSiteWait(String seconds) {
    return 'Waiting for the site ($seconds s)';
  }

  @override
  String autoManyTitle(String count) {
    return '$count songs waiting in the inbox folder';
  }

  @override
  String get autoManyText =>
      'Preparing them all now takes a good while (YouTube audio and voice separation for each one). If you prefer, leave it for later and use the Prepare button when you want.';

  @override
  String get autoManyYes => 'Prepare all';

  @override
  String get usdbWaitHint =>
      'USDB asks for this wait before each download. Your waiting time can be reduced by uploading some of your own songs to the site\'s database:';

  @override
  String get prepDownloaded => 'Audio downloaded, waiting for separation';

  @override
  String get youtubeParallel => 'YouTube downloads at once';

  @override
  String get youtubeParallelHint =>
      'While one song\'s voice is being separated (always one at a time), the next songs\' audio keeps downloading.';

  @override
  String get addStep2Usdb =>
      'Songs downloaded with \"Search USDB\" go into this folder on their own.';

  @override
  String get addStep3AutoOn =>
      'New songs are prepared on their own. To turn this off, go to Settings > Songs and separation.';

  @override
  String get addStep3AutoOff =>
      'Automatic preparation is off. To turn it on, go to Settings > Songs and separation.';

  @override
  String get usdbMoreOptions => 'More search options';

  @override
  String get usdbFewerOptions => 'Fewer options';

  @override
  String get usdbEdition => 'Edition';

  @override
  String get usdbLanguage => 'Language';

  @override
  String get usdbGenre => 'Genre';

  @override
  String get usdbYear => 'Year';

  @override
  String get usdbCreator => 'Creator';

  @override
  String get usdbSortBy => 'Sort by';

  @override
  String get usdbOrderDefault => 'Site default';

  @override
  String get usdbOrderDate => 'Date';

  @override
  String get usdbOrderGolden => 'Golden notes';

  @override
  String get usdbOrderRating => 'Rating';

  @override
  String get usdbOrderViews => 'Views';

  @override
  String get usdbOrderLastChange => 'Last modified';

  @override
  String get usdbAscending => 'Ascending';

  @override
  String get usdbDescending => 'Descending';

  @override
  String get usdbPerPage => 'Per page';

  @override
  String get usdbOnlyGolden => 'Only with golden notes';

  @override
  String get usdbOnlyChecked => 'Only checked songs [SC]';

  @override
  String get usdbPrevPage => 'Previous';

  @override
  String get usdbNextPage => 'Next';

  @override
  String usdbPage(String n) {
    return 'Page $n';
  }

  @override
  String get usdbSavedPassword =>
      'Password stored in Windows Credential Manager.';

  @override
  String get usdbForgetSaved => 'Forget saved password';

  @override
  String get usdbSavedNoReveal =>
      'The saved password is not shown. Delete it and type to change.';

  @override
  String get keyHear => 'listen to the session';

  @override
  String get shareAsk => 'Send this session to the world ranking?';

  @override
  String get shareDetail =>
      'The score goes together with your recorded voice and the curve of what you sang. Anyone with an account will be able to listen. The song is not sent. Without the voice, the score does not go. Only your best session in each song stays in the ranking, and you can remove it at any time, in Scores > World; people who already listened may have kept a copy.';

  @override
  String get shareYes => 'Send score and voice';

  @override
  String get shareWorking => 'Sending the score and the voice…';

  @override
  String get shareNotBest =>
      'You already have an equal or better score for this song in the world ranking';

  @override
  String shareBetter(Object points) {
    return 'You already have $points points for this song in the world ranking. Only a higher score gets in.';
  }

  @override
  String get shareFull =>
      'The world ranking has no space left. The session stays in the queue and tries again later.';

  @override
  String get hearThis => 'Listen to this session';

  @override
  String get hearNoLogin =>
      'Sign in to an account to use this (Settings > Users)';

  @override
  String get hearGone =>
      'The singer no longer lets others listen to this session';

  @override
  String get hearNone => 'Nobody has shared a session of this song yet';

  @override
  String get hearWho => 'Listen to whom?';

  @override
  String get hearLoading => 'Downloading the session…';

  @override
  String get hearScale => 'Creating this scale in your songs…';

  @override
  String get hearMissing => 'You don\'t have this song';

  @override
  String get hearMissingDownload =>
      'The program can download it from USDB and YouTube and separate the voice now. The session opens by itself at the end. Or listen now to the voice only, with the curve.';

  @override
  String get hearMissingUnknown =>
      'This session does not say which USDB version of the song was sung, so the program cannot download it. You can listen to the voice only, with the curve.';

  @override
  String get hearDownload => 'Download the song';

  @override
  String get hearOnlyVoice => 'Voice only';

  @override
  String get fetchTitle => 'Preparing the song';

  @override
  String get fetchHint =>
      'The session opens by itself when the song is ready. If you close this, the song keeps being prepared and goes to Songs.';

  @override
  String get fetchOther =>
      'The song on this computer is not the same version the person sang, or its audio is missing. You can listen to the voice only.';

  @override
  String get fetchLogin => 'Sign in to USDB to download the song';

  @override
  String get fetchLoginHint =>
      'The song is downloaded with your USDB account. The password is kept in the Windows vault.';

  @override
  String get hearVoiceOnly => 'Voice only: the song is not on this computer';

  @override
  String get keyWithdraw => 'remove from the world ranking';

  @override
  String get withdrawThis => 'Remove from the world ranking';

  @override
  String get withdrawAsk => 'Remove this session from the world ranking?';

  @override
  String get withdrawDetail =>
      'The score, the voice and the curve leave the world ranking. The session stays on the computer where it was sung, and can be sent again.';

  @override
  String get withdrawYes => 'Remove';

  @override
  String get withdrawWorking => 'Removing…';

  @override
  String get withdrawDone => 'The session left the world ranking';

  @override
  String get uploadNoRecording =>
      'No recording: a score only goes to the world ranking together with the voice. Turn on \"Record my voice\" before singing';

  @override
  String get uploadNoCurve =>
      'Recorded before version 0.20, without the curve that goes with the voice: it can\'t be sent';

  @override
  String get recordNeeded =>
      'Without a recording, the score can\'t go to the world ranking';

  @override
  String get autoVoiceAskAll =>
      'Send every account\'s sessions automatically, with the voice?';

  @override
  String get autoVoiceDetailAll =>
      'This applies to every account on this computer, including ones that sign in later. Every new record-eligible score goes to the world ranking together with the recorded voice, without asking again. Anyone with an account will be able to listen. Only turn it on if everyone who sings here agrees. You can turn it off in Settings > World ranking and remove a session in Scores > World.';

  @override
  String get autoVoiceYes => 'Allow';

  @override
  String get autoVoiceSettings => 'Automatic sending settings';

  @override
  String get withdrawWho => 'Remove which session?';

  @override
  String get withdrawNone =>
      'You have no session of this song in the world ranking';

  @override
  String get uvrInstall => 'Install UVR';

  @override
  String get uvrInstallTitle => 'Install Ultimate Vocal Remover 6';

  @override
  String get uvrInstallWhy =>
      'It is a free program, separate from Kara-o-que, that splits the voice from the music and changes the key.';

  @override
  String uvrCards(String cards) {
    return 'This computer\'s graphics card: $cards. The suggested version is already selected.';
  }

  @override
  String get uvrNoCard => 'not identified';

  @override
  String get uvrPackStandard =>
      'NVIDIA GTX 900 to RTX 40, or no compatible card (1.7 GB)';

  @override
  String get uvrPackRtx50 => 'NVIDIA RTX 50 (1.9 GB)';

  @override
  String get uvrPackAmd => 'AMD Radeon RX 7000 or RX 9000 (3 GB)';

  @override
  String get uvrPackDirectMl =>
      'AMD Radeon RX 400 to RX 6000, or Intel Arc (0.3 GB)';

  @override
  String get uvrDoubt =>
      'If in doubt, use the first one: without a compatible card it uses the processor, much more slowly. Once installed, UVR takes up several GB.';

  @override
  String get uvrStart => 'Download and install';

  @override
  String get uvrStop => 'Stop the download';

  @override
  String get uvrHide => 'Hide';

  @override
  String get uvrDownloadingHint =>
      'You can hide this window and keep using the program. When it finishes, the UVR installer opens by itself, but never while someone is singing.';

  @override
  String get uvrReady => 'Downloaded. The UVR installer is about to open.';

  @override
  String get uvrOpening =>
      'Opening the UVR installer. Its window may take up to a minute to appear.';

  @override
  String get uvrInstalling => 'Follow the UVR installer window.';

  @override
  String get uvrInstallingShow => 'Click here if you can\'t see it.';

  @override
  String get uvrShow => 'Show the installer';

  @override
  String get uvrDone => 'Ultimate Vocal Remover 6 was installed.';

  @override
  String get uvrLine => 'UVR installation';

  @override
  String get errUvrUnfinished => 'UVR was not installed';

  @override
  String get errUvrUnfinishedDo =>
      'Its installer closed before the end. The download was kept: try again.';

  @override
  String get uvrReminderWhat =>
      'It is only needed to add songs and change the key. The program picks the right version for your graphics card, downloads it and opens the installer.';

  @override
  String updateTitle(String version) {
    return 'There is a new version: $version';
  }

  @override
  String updateWhat(String current, String size) {
    return 'You have $current. The new one is $size MB and replaces it: your songs, scores, recordings and settings stay as they are. Kara-o-que? closes when the installer opens.';
  }

  @override
  String get updateNews => 'What changed';

  @override
  String get updateLater => 'Not now';

  @override
  String updateDownloadingHint(String version) {
    return 'At the end, the installer opens and Kara-o-que? closes. If you hide this window, it waits until you click “Version $version” in the sidebar.';
  }

  @override
  String updateWait(String what) {
    return 'Downloaded. The installer opens when $what finishes.';
  }

  @override
  String get updateWaitSongs => 'song preparation';

  @override
  String get updateWaitUvr => 'the UVR installation';

  @override
  String get updateOpening =>
      'Opening the installer. Kara-o-que? closes when it appears.';

  @override
  String updateLine(String version) {
    return 'Version $version';
  }

  @override
  String get updateAvailable => 'Available. Click to install.';

  @override
  String get updateReady => 'Downloaded. Click to install.';

  @override
  String get updateFailed => 'Not installed. Click to try again.';

  @override
  String get errUpdateUnfinished => 'The new version was not installed';

  @override
  String get errUpdateUnfinishedDo =>
      'The installer closed before the end. The download was kept: try again.';

  @override
  String get sectionSing => 'Sing';

  @override
  String get evolution => 'Progress';

  @override
  String get keyEvolution => 'progress';

  @override
  String get keyMeasure => 'measure';

  @override
  String get measurePoints => 'Score';

  @override
  String get measureTuning => 'Tuning';

  @override
  String get measureSung => 'Notes sung';

  @override
  String get measurePointsHint =>
      'The score of each time you sang, from 0 to 10,000. The line shows the trend.';

  @override
  String get measureTuningHint =>
      'Typical distance between your voice and the note, in cents (100 = 1 semitone). Higher on the chart means closer to the note.';

  @override
  String get measureSungHint =>
      'In how many of the song\'s notes your voice was heard, in tune or not.';

  @override
  String get evolutionNow => 'Now, not saved yet';

  @override
  String get evolutionUnsaved => 'Save the session to keep the recording.';

  @override
  String get evolutionCounts => 'Counts for the trend line';

  @override
  String get evolutionHear => 'Listen to the recording';

  @override
  String get evolutionEmpty => 'Nothing to show yet';

  @override
  String get evolutionEmptyDo =>
      'Sing this song and save the session to start the chart.';

  @override
  String get evolutionNoData =>
      'This person\'s sessions are old and did not store this measure.';

  @override
  String get apartIncomplete => 'Off the line: the song was not finished';

  @override
  String get apartChanged => 'Off the line: different key or tempo';

  @override
  String get apartOffBoard =>
      'Off the line: parts were skipped, so it is off the scoreboard';

  @override
  String get apartOldCount =>
      'Off the line: the score was calculated differently';

  @override
  String get oddNoVoice => 'Off the line: hardly any voice was heard';

  @override
  String get oddFarBelow => 'Off the line: far below the sessions around it';

  @override
  String get scaleRest => 'Pause to breathe';

  @override
  String get scaleRestHint =>
      'Between repetitions. Scales that differ only in this share the same scoreboard';

  @override
  String scaleRestTitle(String s) {
    return 'pause $s';
  }

  @override
  String get soundMode => 'Sound mode';

  @override
  String get soundShared => 'Standard Windows';

  @override
  String get soundExclusive => 'Exclusive Windows';

  @override
  String get soundSharedHint =>
      'The sound goes through Windows along with other programs. Your voice in the headphones lags the most';

  @override
  String get soundExclusiveHint =>
      'The recommended one to hear your voice in the headphones with little lag. While in use, other programs have no sound';

  @override
  String get soundAsioHint =>
      'For sound cards with their own ASIO driver. With microphone and headphones on different cards it may hiss after a while: then use exclusive';

  @override
  String get soundRetry => 'Try again';

  @override
  String get soundFallback =>
      'The sound mode chosen in the settings did not open; using standard Windows.';

  @override
  String get soundBlock => 'Block size';

  @override
  String get soundBlockHint =>
      'Smaller lags less. If you hear hiss or crackles, increase it. After changing it, calibrate the audio';

  @override
  String soundSamples(String n) {
    return '$n samples';
  }

  @override
  String get asioDriver => 'ASIO driver';

  @override
  String get asioPanel => 'Driver panel';

  @override
  String get asioPanelHint =>
      'This is where you choose the microphone and the output used for singing. Turn on only one of each';

  @override
  String get asioPanelOpen => 'Open';

  @override
  String get asioPanelFailed =>
      'The driver is not loaded. Choose ASIO mode again and retry.';

  @override
  String get asioMissing => 'No ASIO driver installed';

  @override
  String get asioMissingHint =>
      'ASIO4ALL is free and works with almost any sound card. Once installed, this screen finds it by itself';

  @override
  String get asioDownload => 'Download ASIO4ALL';

  @override
  String get outputPlaybackOnly =>
      'Only for listening to recordings. When singing, the output chosen in the driver panel is used';

  @override
  String get soundAsio => 'ASIO (advanced)';

  @override
  String get errSoundMode => 'The sound mode did not open';

  @override
  String errSoundModeDo(String detail) {
    return 'Close other programs using the microphone or the output. While this screen is open I keep retrying; when singing, I use standard Windows. ($detail)';
  }
}
