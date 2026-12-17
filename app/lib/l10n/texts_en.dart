// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TextsEn extends Texts {
  TextsEn([String locale = 'en']) : super(locale);

  @override
  String get sectionSing => 'Sing';

  @override
  String get sectionLibrary => 'Library';

  @override
  String get sectionRecordings => 'Recordings';

  @override
  String get sectionScores => 'Scores';

  @override
  String get sectionSettings => 'Settings';

  @override
  String get currentSinger => 'Current singer';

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
  String get keySinger => 'singer';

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
  String get keySing => 'sing';

  @override
  String get keyTone => 'key';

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
  String get keyToLibrary => 'back to the Library';

  @override
  String get keySaveAndBack => 'save and go back';

  @override
  String get keyLouder => 'volume up';

  @override
  String get keyStop => 'stop';

  @override
  String get keyChooseSinger => 'choose singer';

  @override
  String get keyContinue => 'continue';

  @override
  String get keyNewSinger => 'new singer';

  @override
  String get keySections => 'sections';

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
  String get noSinger => 'No singer';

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
  String get errNameDo => 'Type a name for the singer.';

  @override
  String get errNewer => 'Your data comes from a newer version';

  @override
  String get errNewerDo => 'Update Kara-o-que? to open it.';

  @override
  String get errNoOld => 'Could not find data from Karaokê 1.x';

  @override
  String get errNoOldDo => 'The old program left no data on this computer.';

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
  String get singer => 'Singer';

  @override
  String get yourRecord => 'Your record';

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
  String get toneHint => 'Lower or higher; the score counts the same';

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
  String get toLibrary => 'Back to the Library';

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
  String imported(String singers, String sessions) {
    return 'Done: $singers singers and $sessions sessions.';
  }

  @override
  String get whoSings => 'Who is singing?';

  @override
  String get whoSingsHint =>
      'Choose a singer. Scores and recordings are kept per singer.';

  @override
  String toSing(String title, String artist) {
    return 'To sing $title, by $artist.';
  }

  @override
  String get chooseSong => 'Choose a song';

  @override
  String get haveOld => 'You already use Karaokê on this computer';

  @override
  String get haveOldDetail =>
      'I can bring a copy of the singers, scores and settings. The current program stays as it is.';

  @override
  String get importing => 'Importing…';

  @override
  String get importMine => 'Import my data';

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
  String get newSinger => 'New singer';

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
  String get songGainHint => 'Added to the general volume, for this singer';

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
  String get catSingers => 'Singers';

  @override
  String get noSingers => 'No singers yet';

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
  String get strictness => 'Detection strictness';

  @override
  String get strictnessHint =>
      'Advanced. Higher follows the voice more, with more mistakes. The default is 0.15.';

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
    return 'Remove $name from the list?';
  }

  @override
  String get removeSingerDetail =>
      'Scores and recordings are kept. Adding the same name brings everything back.';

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
}
