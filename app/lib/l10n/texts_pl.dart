// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class TextsPl extends Texts {
  TextsPl([String locale = 'pl']) : super(locale);

  @override
  String get sectionLibrary => 'Piosenki';

  @override
  String get sectionRecordings => 'Nagrania';

  @override
  String get sectionScores => 'Wyniki';

  @override
  String get sectionSettings => 'Ustawienia';

  @override
  String get currentSinger => 'Obecny użytkownik';

  @override
  String removedOld(String count) {
    return 'Aby zmieścić się w limicie, usunąłem najstarsze nagrania: $count.';
  }

  @override
  String get sessionSaved => 'Sesja zapisana.';

  @override
  String get space => 'Spacja';

  @override
  String get keyChoose => 'wybierz';

  @override
  String get keySinger => 'użytkownik';

  @override
  String get keyListen => 'słuchaj';

  @override
  String get keyListenRecording => 'posłuchaj nagrania';

  @override
  String get keyDelete => 'usuń';

  @override
  String get keyRemove => 'zdejmij';

  @override
  String get keyBack => 'wstecz';

  @override
  String get keyRecords => 'rekordy';

  @override
  String get keyHistory => 'historia';

  @override
  String get keyPause => 'pauza';

  @override
  String get keyLine => 'linia';

  @override
  String get keyYourVoice => 'twój głos';

  @override
  String get keyMusic => 'muzyka';

  @override
  String get keyOriginal => 'oryginalny głos';

  @override
  String get keyEffects => 'efekty';

  @override
  String get keyAdjust => 'ustaw';

  @override
  String get keyExport => 'eksportuj';

  @override
  String get keyCategory => 'kategoria';

  @override
  String get keyCategories => 'kategorie';

  @override
  String get keySetting => 'ustawienie';

  @override
  String get keySettings => 'ustawienia';

  @override
  String get keyCalibrate => 'kalibruj';

  @override
  String get keyNextField => 'następne pole';

  @override
  String get keyRecord => 'nagrywaj';

  @override
  String get keyContinue => 'dalej';

  @override
  String get keySing => 'śpiewaj';

  @override
  String get keyTone => 'tonacja';

  @override
  String get keySpeed => 'tempo';

  @override
  String get keyChangeSong => 'zmień piosenkę';

  @override
  String get keyOpen => 'otwórz';

  @override
  String get keySearch => 'szukaj';

  @override
  String get keySave => 'zapisz';

  @override
  String get keySaveOff => 'zapisz poza rankingiem';

  @override
  String get keyDiscard => 'odrzuć';

  @override
  String get keySingAgain => 'zaśpiewaj ponownie';

  @override
  String get keyToLibrary => 'wróć do piosenek';

  @override
  String get keySaveAndBack => 'zapisz i wróć';

  @override
  String get keyLouder => 'głośniej';

  @override
  String get keyStop => 'zatrzymaj';

  @override
  String get keyChooseSinger => 'wybierz użytkownika';

  @override
  String get keyNewSinger => 'nowy użytkownik';

  @override
  String get music => 'Muzyka';

  @override
  String get originalVoice => 'Oryginalny głos';

  @override
  String get yourVoice => 'Twój głos';

  @override
  String get muted => 'wyciszone';

  @override
  String get pause => 'Pauza';

  @override
  String get goOn => 'Dalej';

  @override
  String get cancel => 'Anuluj';

  @override
  String get back => 'Wstecz';

  @override
  String get close => 'Zamknij';

  @override
  String get tryAgain => 'Spróbuj ponownie';

  @override
  String get delete => 'Usuń';

  @override
  String get remove => 'Zdejmij';

  @override
  String get change => 'Zmień';

  @override
  String get choose => 'Wybierz';

  @override
  String get start => 'Zacznij';

  @override
  String get repeat => 'Powtórz';

  @override
  String get everyone => 'Wszyscy';

  @override
  String singerPicked(String name, String count) {
    return 'Użytkownik: $name ($count)';
  }

  @override
  String get singerSearch => 'Szukaj użytkownika';

  @override
  String get singerNotFound => 'Brak użytkownika o tej nazwie';

  @override
  String get singersAway => 'Nie ma ich już w Użytkownikach';

  @override
  String get keySingerList => 'lista użytkowników';

  @override
  String get noSinger => 'Bez użytkownika';

  @override
  String toneShort(String tone) {
    return 'tonacja $tone';
  }

  @override
  String get audioIsBack => 'Dźwięk wrócił. Naciśnij Spację, aby kontynuować.';

  @override
  String get micLevel => 'Poziom mikrofonu';

  @override
  String get step1 => 'Kto śpiewa';

  @override
  String get step2 => 'Piosenka';

  @override
  String get step3 => 'Przed śpiewaniem';

  @override
  String get errUnknown => 'Coś poszło nie tak';

  @override
  String get errNoMic => 'Nie znaleziono mikrofonu';

  @override
  String get errNoMicDo => 'Podłącz mikrofon i spróbuj ponownie.';

  @override
  String get errNoOutput => 'Nie znaleziono wyjścia audio';

  @override
  String get errNoOutputDo =>
      'Podłącz słuchawki lub głośniki i spróbuj ponownie.';

  @override
  String get errAudio => 'Mikrofon lub wyjście audio się nie otworzyło';

  @override
  String errAudioDo(String detail) {
    return 'Zamknij inne programy, które mogą używać dźwięku, i spróbuj ponownie. ($detail)';
  }

  @override
  String get errSong => 'Nie udało się odczytać pliku tej piosenki';

  @override
  String get errSongDo =>
      'Jej .txt się nie otwiera albo nie jest w formacie UltraStar.';

  @override
  String errSongLine(String line) {
    return 'W linii $line jej .txt jest błąd.';
  }

  @override
  String get errMusicMissing => 'Dźwięku tej piosenki nie ma w folderze';

  @override
  String get errMusicMissingDo =>
      '.txt wskazuje plik, którego nie ma obok niego.';

  @override
  String get errMusic => 'Nie udało się otworzyć dźwięku tej piosenki';

  @override
  String errMusicDo(String detail) {
    return 'Plik może być uszkodzony lub w nieznanym formacie. ($detail)';
  }

  @override
  String get errName => 'Brakuje nazwy';

  @override
  String get errNameDo => 'Wpisz nazwę użytkownika.';

  @override
  String get errNewer => 'Twoje dane pochodzą z nowszej wersji';

  @override
  String get errNewerDo => 'Zaktualizuj Kara-o-que?, aby je otworzyć.';

  @override
  String get errStorage => 'Nie udało się zapisać ani odczytać danych';

  @override
  String errStorageDo(String detail) {
    return 'Sprawdź wolne miejsce na dysku. ($detail)';
  }

  @override
  String get errTool => 'Zmiana tonacji wymaga UVR';

  @override
  String get errToolDo =>
      'Zainstaluj Ultimate Vocal Remover na tym komputerze albo śpiewaj w oryginalnej tonacji.';

  @override
  String get errTone => 'Nie udało się zmienić tonacji';

  @override
  String errToneDo(String detail) {
    return 'Śpiewaj w oryginalnej tonacji lub spróbuj ponownie. ($detail)';
  }

  @override
  String get errCancelled => 'Anulowano';

  @override
  String get errCancelledDo => 'Nic nie zostało zmienione.';

  @override
  String get errVoice => 'Brakuje pliku nagrania';

  @override
  String get errVoiceDo =>
      'Nagranego głosu nie ma już w folderze. Wynik zostaje w historii.';

  @override
  String get errExport => 'Nie udało się wyeksportować';

  @override
  String errExportDo(String detail) {
    return 'Sprawdź wolne miejsce i folder eksportu. ($detail)';
  }

  @override
  String get errNotHeard => 'Mikrofon nie usłyszał dźwięków';

  @override
  String get errNotHeardDo =>
      'Przyłóż słuchawkę do mikrofonu, zwiększ głośność i spróbuj ponownie.';

  @override
  String get songRecord => 'Rekord piosenki';

  @override
  String get goldenNotes => 'Złote nuty';

  @override
  String get openingSong => 'Otwieranie piosenki…';

  @override
  String get recordMyVoice => 'Nagrywaj mój głos';

  @override
  String recordLimit(String mb, String count) {
    return 'Limit to $mb MB: przy zapisie usuwam najstarsze nagrania ($count).';
  }

  @override
  String get recordHint =>
      'Zachowuje twój głos, bez muzyki, do posłuchania później.';

  @override
  String get volumes => 'GŁOŚNOŚCI';

  @override
  String get guideHint => 'Cicha podpowiedź w tle';

  @override
  String get noVocal => 'Ta piosenka nie ma oddzielonego głosu';

  @override
  String get deviceFallback =>
      'Urządzenie wybrane w ustawieniach nie jest podłączone; używam domyślnego z Windows.';

  @override
  String get changeSong => 'Zmień piosenkę';

  @override
  String get sing => 'Śpiewaj';

  @override
  String get tone => 'Tonacja';

  @override
  String get toneOriginal => 'Oryginalna';

  @override
  String toneValue(String tone) {
    return '$tone półtonów';
  }

  @override
  String toneValueOne(String tone) {
    return '$tone półton';
  }

  @override
  String get toneHint =>
      'Niżej lub wyżej; poza oryginałem wynik zostaje tylko w historii';

  @override
  String get toneSlow =>
      'Za pierwszym razem w tej tonacji przygotowanie trwa około minuty';

  @override
  String get toneNoTool => 'Wymaga zainstalowanego Ultimate Vocal Remover';

  @override
  String preparingTone(String tone) {
    return 'Przygotowanie piosenki w tonacji $tone…';
  }

  @override
  String get speed => 'Tempo';

  @override
  String get speedOriginal => 'Oryginalne';

  @override
  String speedValue(String percent) {
    return '$percent%';
  }

  @override
  String get speedHint =>
      'Wolniej lub szybciej; poza oryginałem wynik zostaje tylko w historii';

  @override
  String get speedSlow =>
      'Za pierwszym razem w tym tempie przygotowanie trwa około minuty';

  @override
  String speedShort(String percent) {
    return 'tempo $percent%';
  }

  @override
  String preparingSpeed(String percent) {
    return 'Przygotowanie piosenki w tempie $percent%…';
  }

  @override
  String preparingBoth(String tone, String percent) {
    return 'Przygotowanie piosenki w tonacji $tone i tempie $percent%…';
  }

  @override
  String get changedOffBoard =>
      'Zmieniona tonacja lub tempo: tylko w historii, poza rankingiem';

  @override
  String get filterAll => 'Wszystkie';

  @override
  String get filterReady => 'Gotowe';

  @override
  String get filterDuets => 'Duety';

  @override
  String get filterNever => 'Nigdy nie śpiewane';

  @override
  String get filterRecord => 'Z rekordem';

  @override
  String get songBroken => '.txt tej piosenki ma błąd i się nie otwiera.';

  @override
  String get songNoAudio => 'Dźwięku tej piosenki nie ma w jej folderze.';

  @override
  String get searchingSongs => 'Szukam piosenek…';

  @override
  String get searchHint => 'Szukaj po tytule, wykonawcy lub tekście (Ctrl+F)';

  @override
  String get noSongs => 'Nie ma jeszcze piosenek';

  @override
  String noSongsDetail(String folders) {
    return 'Włóż piosenki UltraStar (.txt i dźwięk) do:\n$folders';
  }

  @override
  String get searchAgain => 'Szukaj ponownie';

  @override
  String get nothingFound => 'Nie znaleziono piosenek';

  @override
  String get colSong => 'PIOSENKA';

  @override
  String get colLength => 'DŁUGOŚĆ';

  @override
  String get colRecord => 'REKORD';

  @override
  String get colState => 'STAN';

  @override
  String get stateReady => 'Gotowa';

  @override
  String get stateNoSplit => 'Bez oddzielonego głosu';

  @override
  String get stateNoAudio => 'Bez dźwięku';

  @override
  String get stateBroken => 'Błąd w .txt';

  @override
  String duetBy(String artist) {
    return '$artist · duet';
  }

  @override
  String get incompleteSong => 'Piosenka niepełna';

  @override
  String jumped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Przeskoczyłeś $n razy',
      many: 'Przeskoczyłeś $n razy',
      few: 'Przeskoczyłeś $n razy',
      one: 'Przeskoczyłeś fragment',
    );
    return '$_temp0';
  }

  @override
  String get practice => 'Ćwiczenie';

  @override
  String newRecord(String name) {
    return 'Nowy rekord: $name';
  }

  @override
  String get completeSong => 'Cała piosenka';

  @override
  String aboveRecord(String difference, String best) {
    return '+$difference ponad poprzedni rekord ($best)';
  }

  @override
  String belowRecord(String difference, String best) {
    return '$difference do twojego rekordu ($best)';
  }

  @override
  String get notesInTune => 'Czyste nuty';

  @override
  String get golden => 'Złote';

  @override
  String get partSung => 'Zaśpiewana część';

  @override
  String get toLibrary => 'Wróć do piosenek';

  @override
  String get saveOn => 'Zapisz w rankingu';

  @override
  String get save => 'Zapisz';

  @override
  String get saveOff => 'Zapisz poza rankingiem';

  @override
  String get discard => 'Odrzuć';

  @override
  String get singAgain => 'Zaśpiewaj ponownie';

  @override
  String get saving => 'Zapisywanie…';

  @override
  String get savedBoth => 'Wynik i nagranie zapisane.';

  @override
  String get savedScore => 'Wynik zapisany.';

  @override
  String get saveBothHint => 'Zapis zachowuje wynik i nagranie twojego głosu.';

  @override
  String get saveScoreHint => 'Tym razem nie nagrywano; zapis zachowuje wynik.';

  @override
  String get none => 'Brak';

  @override
  String ofTotal(String part, String total) {
    return '$part z $total';
  }

  @override
  String get noGolden => 'Ta piosenka ich nie ma';

  @override
  String ofYourPoints(String points) {
    return '$points twoich punktów';
  }

  @override
  String get averageTuning => 'Średnia czystość';

  @override
  String get noNoteInTune => 'Żadna nuta czysto';

  @override
  String get wellCentered => 'Dobrze w środku';

  @override
  String get nearCenter => 'Blisko środka';

  @override
  String get onTheEdge => 'Na krawędzi nut';

  @override
  String get bestLine => 'Najlepsza linia';

  @override
  String get noneYet => 'Jeszcze brak';

  @override
  String get length => 'Długość';

  @override
  String get wholeSong => 'Cała piosenka';

  @override
  String get stoppedEarly => 'Zatrzymana przed końcem';

  @override
  String get songScores => 'WYNIKI TEJ PIOSENKI';

  @override
  String get nobodyYet => 'Nikt jeszcze nie zaśpiewał całej tej piosenki.';

  @override
  String get pointsCaps => 'PUNKTY';

  @override
  String get recordingNow => 'nagrywanie';

  @override
  String get recordingFailed => 'nagrywanie nie powiodło się';

  @override
  String goldenCount(String hit, String total) {
    return 'Złote $hit / $total';
  }

  @override
  String get perfect => 'Idealnie!';

  @override
  String get great => 'Świetnie!';

  @override
  String get good => 'Dobrze!';

  @override
  String get almost => 'Prawie!';

  @override
  String get enterShowsResult => 'Enter pokazuje wynik';

  @override
  String get audioOff => 'Dźwięk został odłączony';

  @override
  String get paused => 'Wstrzymano';

  @override
  String get audioOffDetail =>
      'Mikrofon lub wyjście audio zostało odłączone. Podłącz je ponownie: piosenka ruszy od początku linii.';

  @override
  String get stopDetail =>
      'Piosenka przerwana w połowie zostaje w historii, ale nie liczy się jako rekord.';

  @override
  String get nothingSung => 'Jeszcze nic nie zaśpiewałeś.';

  @override
  String get discardAndLeave => 'Odrzuć i wyjdź';

  @override
  String get leave => 'Wyjdź';

  @override
  String get saveAndLeave => 'Zapisz i wyjdź';

  @override
  String get restart => 'Zacznij od nowa';

  @override
  String get whoSings => 'Kto śpiewa?';

  @override
  String toSing(String title, String artist) {
    return 'Aby zaśpiewać $title, $artist.';
  }

  @override
  String sessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sesji',
      many: '$n sesji',
      few: '$n sesje',
      one: '1 sesja',
      zero: 'Jeszcze nie śpiewał',
    );
    return '$_temp0';
  }

  @override
  String sessionsAndRecord(String sessions, String record) {
    return '$sessions · rekord $record';
  }

  @override
  String get newSinger => 'Nowy użytkownik';

  @override
  String get newUserAccount =>
      'Każda osoba śpiewa na własnym koncie: wyniki są przy nim zapisywane i mogą trafić do rankingu światowego. Widać tam tylko nazwę użytkownika, nigdy e-mail.';

  @override
  String get newUserMany =>
      'Inaczej niż w większości programów, tutaj kilka osób może być zalogowanych jednocześnie, każda na swoim koncie. Każda loguje się raz; potem wystarczy przed śpiewaniem wybrać swoją kartę, bez wylogowywania kogokolwiek.';

  @override
  String get guest => 'Gość';

  @override
  String get guestHint => 'Bez konta · tylko w historii';

  @override
  String get guestOffBoard =>
      'Gość: wynik zostaje tylko w historii, poza każdym rankingiem';

  @override
  String get country => 'Kraj';

  @override
  String get countryHint =>
      'Flaga pojawia się obok twojej nazwy w rankingu światowym';

  @override
  String get countrySearch => 'Szukaj kraju';

  @override
  String get countryNone => 'Bez kraju';

  @override
  String accountTitle(String name) {
    return 'Konto $name';
  }

  @override
  String get accountHint =>
      'Nazwa użytkownika, e-mail, hasło, kraj lub usunięcie konta';

  @override
  String get accountEdit => 'Edytuj konto';

  @override
  String get accountUsername => 'Zmień nazwę użytkownika';

  @override
  String accountUsernameDone(String name) {
    return 'Teraz jesteś $name w rankingu światowym, także przy starych wynikach.';
  }

  @override
  String get accountEmail => 'Zmień e-mail';

  @override
  String accountEmailIntro(String email) {
    return 'Teraz: $email. Wyślemy link na nowy e-mail (i drugi na obecny); zmiana obowiązuje dopiero po potwierdzeniu.';
  }

  @override
  String get accountNewEmail => 'Nowy e-mail';

  @override
  String get accountEmailSend => 'Wyślij link';

  @override
  String accountEmailSent(String email) {
    return 'Link wysłany na $email. Do potwierdzenia konto zostaje przy obecnym e-mailu.';
  }

  @override
  String get accountPassword => 'Zmień hasło';

  @override
  String get accountCurrentPassword => 'Obecne hasło';

  @override
  String get accountNewPassword => 'Nowe hasło';

  @override
  String get accountPasswordDone => 'Hasło zmienione.';

  @override
  String get accountSamePassword => 'Nowe hasło jest takie samo jak obecne.';

  @override
  String get accountDelete => 'Usuń konto';

  @override
  String get accountDeleteHint =>
      'Usuwa konto i wszystkie twoje wyniki z rankingu światowego. Nie da się cofnąć';

  @override
  String get accountDeleteGo => 'Usuń';

  @override
  String accountDeleteAsk(String name) {
    return 'Usunąć konto $name?';
  }

  @override
  String get accountDeleteDetail =>
      'Konto, nazwa użytkownika i wszystkie wyniki i nagrania głosu wysłane do rankingu światowego zostaną usunięte na zawsze. Na tym komputerze użytkownik zostaje, z historią i nagraniami, ale bez konta.';

  @override
  String get accountDeletePassword => 'Wpisz hasło, aby potwierdzić.';

  @override
  String get accountDeleted =>
      'Konto usunięte. Użytkownik zostaje na tym komputerze, bez konta.';

  @override
  String get forgotPassword => 'Nie pamiętam hasła';

  @override
  String get forgotIntro =>
      'Wpisz e-mail konta. Wyślemy kod, żebyś mógł ustawić nowe hasło od razu tutaj.';

  @override
  String get forgotSend => 'Wyślij kod';

  @override
  String forgotSent(String email) {
    return 'Jeśli $email ma konto, kod zaraz dotrze (sprawdź też spam). Wpisz kod i nowe hasło.';
  }

  @override
  String get forgotCode => 'Kod z e-maila';

  @override
  String get forgotResend => 'Wyślij ponownie';

  @override
  String get forgotWrongCode =>
      'Zły lub wygasły kod. Sprawdź go albo poproś o nowy.';

  @override
  String get forgotDone => 'Hasło zmienione. Zaloguj się nowym hasłem.';

  @override
  String get support => 'Wesprzyj projekt';

  @override
  String get supportHint =>
      'Kara-o-que? jest darmowe. Jeśli chcesz pomóc, otworzy się strona Ko-fi w przeglądarce';

  @override
  String get name => 'Nazwa';

  @override
  String get register => 'Dodaj';

  @override
  String get noRecordings => 'Nie ma jeszcze nagrań';

  @override
  String get noRecordingsDetail =>
      'Włącz „Nagrywaj mój głos” przed śpiewaniem.';

  @override
  String get deleteRecording => 'Usunąć nagranie?';

  @override
  String deleteRecordingDetail(String title, String when) {
    return '$title, $when. Plik znika na zawsze; wynik zostaje w historii.';
  }

  @override
  String sungFor(String time) {
    return 'Zaśpiewano $time';
  }

  @override
  String get lostSong => 'Brak piosenki';

  @override
  String get lostTip =>
      'Tej piosenki nie ma już na tym komputerze. Otwórz nagranie, aby ją odzyskać albo posłuchać samego głosu.';

  @override
  String get lostUnknown =>
      'Program nie wie, z której wersji w USDB pochodzi ta piosenka, więc nie może jej pobrać. Możesz posłuchać samego głosu.';

  @override
  String get cantOpen => 'Nie można otworzyć';

  @override
  String get openingRecording => 'Otwieranie nagrania…';

  @override
  String get escGoesBack => 'Esc wraca do listy';

  @override
  String get effectsOn => 'Efekty włączone';

  @override
  String get effectsOff => 'Efekty wyłączone';

  @override
  String gainNow(String db) {
    return 'Głośność nagranego głosu: $db dB';
  }

  @override
  String songGainNow(String db) {
    return 'Tylko ta piosenka: $db dB';
  }

  @override
  String get outputLost =>
      'Wyjście audio zostało odłączone. Podłącz je ponownie, aby kontynuować.';

  @override
  String get musicChanged =>
      'Dźwięk piosenki zmienił się po nagraniu: głos może być przesunięty.';

  @override
  String get voiceEffects => 'Efekty głosu';

  @override
  String get voiceEffectsHint =>
      'Działają przy słuchaniu i eksporcie. Nagrany plik się nie zmienia.';

  @override
  String get voiceGain => 'Głośność nagranego głosu';

  @override
  String get voiceGainHint => 'Dla wszystkich nagrań';

  @override
  String get songGain => 'Głośność tylko dla tej piosenki';

  @override
  String get songGainHint =>
      'Dodaje się do głośności ogólnej, dla tego użytkownika';

  @override
  String get reverb => 'Pogłos';

  @override
  String get reverbHint => 'Echo pomieszczenia';

  @override
  String get room => 'Pomieszczenie';

  @override
  String get roomSmall => 'Mały pokój';

  @override
  String get roomStage => 'Scena';

  @override
  String get roomChurch => 'Kościół';

  @override
  String get compression => 'Kompresja';

  @override
  String get compressionHint => 'Zbliża ciche i głośne fragmenty';

  @override
  String get low => 'Basy';

  @override
  String get mid => 'Środek';

  @override
  String get high => 'Soprany';

  @override
  String get lowCut => 'Wytnij niskie dudnienie';

  @override
  String get lowCutHint => 'Usuwa stuki i drgania mikrofonu';

  @override
  String get export => 'Eksportuj';

  @override
  String get exported => 'Wyeksportowano';

  @override
  String get exportWhat => 'Co eksportować';

  @override
  String get exportFormat => 'Format';

  @override
  String get voiceAndMusic => 'Głos i muzyka';

  @override
  String get voiceOnly => 'Tylko głos';

  @override
  String get fileVoiceAndMusic => 'głos i muzyka';

  @override
  String get fileVoiceOnly => 'tylko głos';

  @override
  String get exportHint =>
      'Wychodzi tak, jak gra teraz, z obecnymi głośnościami i efektami.';

  @override
  String get video => 'Wideo';

  @override
  String get fileVideo => 'wideo';

  @override
  String get videoFps => 'Klatki na sekundę';

  @override
  String get videoFpsHint =>
      '30: mniejszy plik, szybciej gotowy; 60: płynniejszy ruch';

  @override
  String get videoHint =>
      'Krzywa, tekst i wynik, z obecnymi głośnościami i efektami. Trwa kilka minut.';

  @override
  String get errVideoTool => 'Eksport wideo wymaga UVR';

  @override
  String get errVideoToolDo =>
      'Program tworzący plik MP4 jest częścią Ultimate Vocal Remover. Zainstaluj UVR 6 na tym komputerze.';

  @override
  String timeLeft(String time) {
    return 'zostało $time';
  }

  @override
  String get showInFolder => 'Pokaż w folderze';

  @override
  String get records => 'Rekordy';

  @override
  String get history => 'Historia';

  @override
  String get noRecords => 'Nie ma jeszcze rekordów';

  @override
  String get noRecordsDetail =>
      'Zaśpiewaj całą piosenkę, aby wejść do rankingu.';

  @override
  String get noSessions => 'Nie ma jeszcze sesji';

  @override
  String get noSessionsDetail => 'Każde śpiewanie z zapisem pojawia się tutaj.';

  @override
  String get recordingWasDeleted => 'Nagranie tej sesji zostało usunięte.';

  @override
  String get sessionNotRecorded => 'Ta sesja nie była nagrywana.';

  @override
  String get incomplete => 'Niepełna';

  @override
  String get offScores => 'Poza rankingiem';

  @override
  String get oldCount => 'Stare liczenie';

  @override
  String get hasRecording => 'Z nagraniem';

  @override
  String get catAudio => 'Dźwięk';

  @override
  String get catMicrophone => 'Mikrofon i wykrywanie';

  @override
  String get catVoice => 'Głos i efekty';

  @override
  String get catVolumes => 'Głośności startowe';

  @override
  String get catRecordings => 'Nagrania';

  @override
  String get catSongs => 'Piosenki i separacja';

  @override
  String get catLook => 'Wygląd i język';

  @override
  String get catSingers => 'Użytkownicy';

  @override
  String get noSingers => 'Nie ma jeszcze użytkowników';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get output => 'Wyjście audio';

  @override
  String get systemDefault => 'Domyślne z Windows';

  @override
  String get deviceOff => 'Teraz niepodłączone; używam domyślnego z Windows';

  @override
  String get delay => 'Kompensacja opóźnienia';

  @override
  String get delayHint =>
      'Czas od wyjścia dźwięku do powrotu twojego głosu. Zmierz go przez „Kalibruj dźwięk”.';

  @override
  String delayMeasured(String when) {
    return 'Zmierzono $when';
  }

  @override
  String get calibrate => 'Kalibruj dźwięk';

  @override
  String get calibrateHint =>
      'Mierzy opóźnienie ze słuchawką przyłożoną do mikrofonu';

  @override
  String get calibrateSteps =>
      'Przyłóż jedną stronę słuchawek do mikrofonu i zostaw głośność Windows na normalnym poziomie. Przez 14 sekund zagram krótkie dźwięki. Zachowaj ciszę.';

  @override
  String get calibrating => 'Mierzę. Zachowaj ciszę i nie ruszaj słuchawek.';

  @override
  String calibrated(String heard, String played) {
    return 'Mikrofon usłyszał $heard z $played dźwięków, a opóźnienie było stałe.';
  }

  @override
  String calibrationShaky(String heard, String played) {
    return 'Mikrofon usłyszał $heard z $played dźwięków, ale opóźnienie się zmieniało. Przyłóż słuchawki bliżej i powtórz.';
  }

  @override
  String get useThis => 'Użyj tej wartości';

  @override
  String get sameVolume => 'Ta sama głośność dla wszystkich piosenek';

  @override
  String get sameVolumeHint => 'Wyrównuje piosenki nagrane głośniej lub ciszej';

  @override
  String get micHeard => 'Słyszę twój głos';

  @override
  String get micQuiet => 'Poniżej minimalnej głośności: liczy się jako cisza';

  @override
  String get sensitivity => 'Czułość mikrofonu';

  @override
  String get sensitivityHint =>
      'Minimalna głośność, by liczyć się jako głos. Niżej słyszy cichsze dźwięki.';

  @override
  String get anyOctave => 'Akceptuj każdą oktawę';

  @override
  String get anyOctaveHint => 'Ta sama nuta niżej lub wyżej też się liczy';

  @override
  String get whenSinging => 'PODCZAS ŚPIEWANIA';

  @override
  String get whenListening => 'PODCZAS SŁUCHANIA NAGRAŃ';

  @override
  String get recordByDefault => 'Zaczynaj z włączonym nagrywaniem';

  @override
  String get recordByDefaultHint => 'Możesz to zmienić przed każdą piosenką';

  @override
  String get spaceLimit => 'Miejsce na nagrania';

  @override
  String spaceLimitHint(String mb) {
    return 'Zajęte $mb MB. Po przekroczeniu limitu najstarsze są usuwane.';
  }

  @override
  String get recordingsFolder => 'Folder nagrań';

  @override
  String get exportFolder => 'Folder eksportu';

  @override
  String get songFolders => 'Folder piosenek';

  @override
  String get songFolder => 'Folder piosenek';

  @override
  String get addFolder => 'Dodaj folder';

  @override
  String get addFolderHint =>
      'Folder z piosenkami UltraStar; podfoldery też się liczą';

  @override
  String get lastFolder =>
      'Potrzebny jest co najmniej jeden folder z piosenkami.';

  @override
  String get removeFolder => 'Zdjąć ten folder z listy?';

  @override
  String removeFolderDetail(String path) {
    return '$path\nNic nie zostanie usunięte z dysku.';
  }

  @override
  String get uvrMissing => 'Oddziela głos od muzyki i zmienia tonację';

  @override
  String get installed => 'Zainstalowany';

  @override
  String get notInstalled => 'Niezainstalowany';

  @override
  String get language => 'Język';

  @override
  String get systemLanguage => 'Jak w Windows';

  @override
  String get fullScreen => 'Pełny ekran';

  @override
  String get fullScreenHint => 'F11 przełącza na każdym ekranie';

  @override
  String get version => 'Wersja';

  @override
  String removeSinger(String name) {
    return 'Wylogować i usunąć $name z listy?';
  }

  @override
  String get removeSingerDetail =>
      'Wyniki i nagrania zostają. Dodanie tej samej nazwy przywraca wszystko.';

  @override
  String get removeAccountDetail =>
      'Wylogowuje konto na tym komputerze i usuwa użytkownika z listy. Wyniki i nagrania zostają i wrócą, gdy znów zalogujesz się na to konto.';

  @override
  String deviceOn(String name) {
    return 'Podłączono: $name';
  }

  @override
  String deviceGone(String name) {
    return 'Odłączono: $name';
  }

  @override
  String get keyOriginalCurve => 'oryginalna krzywa';

  @override
  String get keyDiagnostics => 'diagnostyka';

  @override
  String get originalShown => 'Krzywa oryginalnego głosu widoczna';

  @override
  String get originalHidden => 'Krzywa oryginalnego głosu ukryta';

  @override
  String get showOriginal => 'Pokaż krzywą oryginalnego głosu';

  @override
  String get showOriginalHint =>
      'C przełącza podczas piosenki; działa też dla nagrań';

  @override
  String get cover => 'Pokrycie';

  @override
  String get showMomentum => 'Pokaż wskaźniki rozpędu i pokrycia';

  @override
  String get showMomentumHint =>
      'Rozpęd rośnie z każdym trafionym polem i spada z każdym błędem. Pokrycie to część ostatnich pól zaśpiewana czysto. Nie zmieniają wyniku';

  @override
  String get difficulty => 'Trudność wskaźników';

  @override
  String get difficultyEasy => 'Łatwy';

  @override
  String get difficultyMedium => 'Średni';

  @override
  String get difficultyHard => 'Trudny';

  @override
  String get difficultyHint =>
      'Działa od następnej piosenki i zapisuje się z sesją. Im trudniej, tym czyściej trzeba śpiewać, żeby rosnąć, i tym więcej kosztuje błąd. Nie zmienia wyniku';

  @override
  String get gaugeSize => 'Rozmiar wskaźników';

  @override
  String get gaugeSizeHint => 'Działa podczas śpiewania i odsłuchu nagrań';

  @override
  String get gaugeSmall => 'Mały';

  @override
  String get gaugeMedium => 'Średni';

  @override
  String get gaugeLarge => 'Duży';

  @override
  String get momentumCold => 'Zimno';

  @override
  String get momentumWarm => 'Rozgrzewka';

  @override
  String get momentumHot => 'W gazie';

  @override
  String get momentumFire => 'Płoniesz!';

  @override
  String bestMomentum(String count, String level) {
    return 'Największy rozpęd: $count ($level)';
  }

  @override
  String get momentumRecord => 'Rekord osobisty!';

  @override
  String get perfectRun => 'Ani jednego pudła!';

  @override
  String get diagQuiet => 'Za cicho';

  @override
  String get diagNoise => 'Nieokresowy';

  @override
  String get diagVoice => 'Ma wysokość';

  @override
  String get diagTooShort => 'Za krótko';

  @override
  String get diagLevel => 'Głośność';

  @override
  String get diagPeriod => 'Okresowość';

  @override
  String diagLimit(String value, String limit) {
    return '$value (limit $limit)';
  }

  @override
  String get diagAnalyzing => 'Oryginalny głos: analiza…';

  @override
  String get diagNoOriginal =>
      'Oryginalny głos: ta piosenka nie ma oddzielonego głosu';

  @override
  String diagCoverage(String part) {
    return '$part głosu ma wysokość przy tych limitach';
  }

  @override
  String diagLatency(String input, String output, String delay) {
    return 'Windows: wejście $input ms, wyjście $output ms · opóźnienie $delay ms';
  }

  @override
  String diagFaults(String output, String mic) {
    return 'Przerwy: $output na wyjściu, $mic w mikrofonie';
  }

  @override
  String get diagNoFaults => 'Brak przerw dźwięku';

  @override
  String diagStalls(String count) {
    return 'Zawieszenia ekranu (ponad 0,1 s): $count';
  }

  @override
  String get diagNoStalls => 'Ekran się nie zawiesił';

  @override
  String diagPeak(String db) {
    return 'Szczyt w tej piosence: $db dB (0 = przester)';
  }

  @override
  String get diagClipped => 'Przesterowane: zmniejsz wzmocnienie mikrofonu';

  @override
  String get addSongs => 'Dodaj piosenki';

  @override
  String get keyAddSongs => 'dodaj piosenki';

  @override
  String get addStep1 => 'Znajdź piosenkę na USDB';

  @override
  String get addStep1Do =>
      'Strona UltraStar ma nuty i tekst. Pobierz .txt (potrzebne jest darmowe konto).';

  @override
  String get addStep2 => 'Włóż .txt do folderu wejściowego';

  @override
  String get addStep3 => 'Przygotuj';

  @override
  String get addStep3Do =>
      'Program pobiera dźwięk z filmu YouTube wskazanego w .txt i oddziela głos od podkładu.';

  @override
  String get openUsdb => 'Otwórz USDB';

  @override
  String get openInbox => 'Otwórz folder';

  @override
  String prepareN(String count) {
    return 'Przygotuj $count';
  }

  @override
  String get prepareNone => 'Nic do przygotowania';

  @override
  String get stopPreparing => 'Zatrzymaj';

  @override
  String get haveFolder => 'Masz już piosenki UltraStar na tym komputerze?';

  @override
  String get addSongFolder => 'Dodaj folder';

  @override
  String get inboxEmpty => 'Folder wejściowy jest pusty';

  @override
  String get inboxEmptyDo =>
      'Pliki .txt, które tam włożysz, pojawią się tutaj.';

  @override
  String get issueNotASong => 'To nie jest piosenka UltraStar';

  @override
  String get issueNoVideo => 'Brak linku YouTube w znaczniku #VIDEO';

  @override
  String get issueFolderExists => 'Folder o tej nazwie już istnieje';

  @override
  String get prepWaiting => 'W kolejce';

  @override
  String get prepReady => 'Gotowa do przygotowania';

  @override
  String get prepDone => 'Gotowa do śpiewania';

  @override
  String get stepStarting => 'Start';

  @override
  String get stepDownloader => 'Pobieranie yt-dlp (24 MB)';

  @override
  String get stepJsEngine => 'Pobieranie Deno (44 MB)';

  @override
  String get stepModel => 'Pobieranie modelu separacji (913 MB)';

  @override
  String get stepDownloading => 'Pobieranie z YouTube';

  @override
  String get stepConverting => 'Konwersja dźwięku';

  @override
  String get stepUpdating => 'Aktualizacja yt-dlp';

  @override
  String get stepLoadingModel => 'Wczytywanie modelu separacji';

  @override
  String get stepSeparating => 'Oddzielanie głosu';

  @override
  String get stepSaving => 'Zapisywanie głosu i podkładu';

  @override
  String leftMinutes(String n) {
    return 'zostało około $n min';
  }

  @override
  String leftSeconds(String n) {
    return 'zostało około $n s';
  }

  @override
  String get uvrNeeded => 'Brakuje Ultimate Vocal Remover';

  @override
  String get uvrNeededDo =>
      'To on oddziela głos od muzyki. Zainstaluj wersję 6 i wróć.';

  @override
  String get uvrDownload => 'Strona UVR';

  @override
  String get searchAgainShort => 'Sprawdź ponownie';

  @override
  String get noticeTitle => 'Przed pobraniem';

  @override
  String get noticeText =>
      'Pobieraj tylko piosenki, do których masz prawo. Dźwięk pochodzi z YouTube i zostaje na tym komputerze.';

  @override
  String get firstTimeTitle => 'Pierwszy raz';

  @override
  String firstTimeText(String list) {
    return 'Program pobierze z oficjalnych stron, sprawdzając każdy plik:\n$list';
  }

  @override
  String get firstTimeTools => '• yt-dlp i Deno, do odczytu YouTube (68 MB)';

  @override
  String get firstTimeModel =>
      '• model, który oddziela głos (913 MB, w folderze UVR)';

  @override
  String get continueAction => 'Dalej';

  @override
  String prepFinished(String done, String failed) {
    return 'Przygotowanie zakończone: gotowe $done, z problemami $failed.';
  }

  @override
  String get prepRunningExit => 'Trwa przygotowanie piosenek';

  @override
  String get prepRunningExitDo =>
      'Zamknięcie teraz je przerwie. Bieżąca piosenka wróci do kolejki.';

  @override
  String get closeAnyway => 'Zamknij';

  @override
  String get closeProgram => 'Zamknij program';

  @override
  String get separationModel => 'Model separacji';

  @override
  String get separationModelHint =>
      'Domyślny to MB-Roformer-Kim. Inne modele instaluje się w samym UVR.';

  @override
  String get loadingModels => 'Odczyt modeli UVR…';

  @override
  String defaultModel(String name) {
    return '$name (domyślny)';
  }

  @override
  String get errNoUvr => 'Brakuje Ultimate Vocal Remover';

  @override
  String get errNoUvrDo => 'Zainstaluj UVR 6, aby oddzielać głos od piosenek.';

  @override
  String get errFolderExists => 'Folder o tej nazwie już istnieje';

  @override
  String get errFolderExistsDo => 'Zmień nazwę .txt lub istniejącego folderu.';

  @override
  String get errDownload => 'Nie udało się pobrać z YouTube';

  @override
  String errDownloadDo(String detail) {
    return 'Sprawdź link w znaczniku #VIDEO. ($detail)';
  }

  @override
  String get errSeparation => 'UVR nie oddzielił głosu';

  @override
  String errSeparationDo(String detail) {
    return 'Spróbuj ponownie lub wybierz inny model. ($detail)';
  }

  @override
  String get errNoStems => 'Ten model nie oddziela głosu';

  @override
  String errNoStemsDo(String detail) {
    return 'Wybierz inny model w Ustawienia > Piosenki. ($detail)';
  }

  @override
  String get errNetwork => 'Nie udało się pobrać';

  @override
  String errNetworkDo(String detail) {
    return 'Sprawdź internet i spróbuj ponownie; to, co już dotarło, zostaje. ($detail)';
  }

  @override
  String get errCorrupted => 'Pobrany plik nie zgadza się z oficjalnym';

  @override
  String errCorruptedDo(String detail) {
    return 'Spróbuj ponownie. ($detail)';
  }

  @override
  String get errDiskFull => 'Za mało miejsca na dysku';

  @override
  String errDiskFullDo(String detail) {
    return 'Zwolnij 1,1 GB na $detail.';
  }

  @override
  String get voiceHeard =>
      'Zielony: detektor słyszy twój głos (głośność i surowość). Czerwony: jedno z nich go zablokowało.';

  @override
  String get liveMonitor => 'Słysz mój głos w głośniku';

  @override
  String get liveMonitorHint =>
      'Odsłuch na żywo przez wyjście programu, z ustawieniami Głos i efekty. Wyłącz, jeśli twój mikrofon ma już własny odsłuch';

  @override
  String get liveMonitorVolume => 'Głośność odsłuchu';

  @override
  String get listenMic => 'Słyszeć mikrofon w słuchawkach';

  @override
  String get listenMicHint =>
      'Czysty głos, bez efektów, tylko gdy ten ekran jest otwarty. Używaj słuchawek: w głośnikach głos wraca do mikrofonu i piszczy';

  @override
  String get listenWithFx => 'Słyszeć mój głos z efektami';

  @override
  String get listenWithFxHint =>
      'Śpiewaj i ustawiaj efekty poniżej, słysząc wynik, tylko gdy ten ekran jest otwarty. Używaj słuchawek. Głośność nagranego głosu nie zmienia tego, co tu słyszysz';

  @override
  String get uvrReminderTitle =>
      'Ultimate Vocal Remover 6 nie został zainstalowany';

  @override
  String get dontRemind => 'Nie przypominaj więcej';

  @override
  String get keyMonitor => 'głos w głośniku';

  @override
  String get monitorName => 'Twój głos w głośniku';

  @override
  String get voiceFile => 'Głos z pliku zamiast mikrofonu (test)';

  @override
  String get voiceFileHint =>
      'Do porównywania wersji: piosenka gra, a głos z pliku jest mierzony tak, jakby szedł z mikrofonu. Użyj głosu wyeksportowanego bez efektów, który zaczyna się razem z piosenką. Nic nie jest nagrywane ani zapisywane.';

  @override
  String get voiceFilePick => 'Wybierz plik';

  @override
  String voiceFileBadge(String name) {
    return 'Test: głos z $name (nie zapisano)';
  }

  @override
  String get voiceFileLoading => 'Otwieranie pliku...';

  @override
  String get voiceFileVolume => 'Głos z pliku';

  @override
  String get keyGreenHits => 'kolory trafień';

  @override
  String get greenHitsOn => 'Kolory trafień: wł.';

  @override
  String get greenHitsOff => 'Kolory trafień: wył.';

  @override
  String get greenHits => 'Kolory trafień';

  @override
  String get greenHitsHint =>
      'Tam, gdzie trafiasz, pole i krzywa przechodzą od pomarańczowego (pół półtonu od nuty) do zielonego (0,1 lub mniej). Wyłączone: pole robi się zielone, a krzywa zostaje biała. Wynik się nie zmienia. L przełącza w trakcie piosenki';

  @override
  String get curveGap => 'Łącz krótkie przerwy krzywej';

  @override
  String get curveGapHint =>
      'Przerwy w wykrywaniu do tej długości są łączone; 0 = krzywa przerywa się przy każdej przerwie. Nie zmienia wyniku';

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
    return 'SwiftF0 $yin · min. głośność $gate dB · okno $window · $low–$high Hz · $rate/s · trafienie ±$tol · opóźnienie $delay ms · oktawa $fold';
  }

  @override
  String get foldOn => 'tak';

  @override
  String get foldOff => 'nie';

  @override
  String get catOnline => 'Ranking światowy';

  @override
  String get onlineIntro =>
      'Każdy użytkownik loguje się na swoje konto na ekranie „Kto śpiewa?” (E loguje, C tworzy konto), a kilka osób może być na tym komputerze każda na swoim koncie. Ważne wyniki trafiają do rankingu światowego, zawsze z nagranym głosem, gdy je wybierzesz (na ekranie wyniku lub w Historii), albo wszystkie automatycznie. Widać tam tylko nazwę użytkownika, nigdy e-mail, a każdy, kto ma konto, może posłuchać. Aby edytować konto lub się wylogować, użyj Ustawienia > Użytkownicy.';

  @override
  String get onlineSignIn => 'Zaloguj';

  @override
  String get onlineSignInHint => 'Mam już konto';

  @override
  String get onlineSignUp => 'Utwórz konto';

  @override
  String get onlineSignUpHint => 'E-mail, hasło i publiczna nazwa użytkownika';

  @override
  String onlineAccount(String name) {
    return 'Konto: $name';
  }

  @override
  String get onlineSignOut => 'Wyloguj';

  @override
  String get onlineSinger => 'Osoba śpiewająca na tym koncie';

  @override
  String get onlineSingerHint =>
      'Jego wyniki liczące się do rekordu mogą trafić do rankingu światowego';

  @override
  String get onlineNobody => 'Nikt';

  @override
  String get onlineQueue => 'Kolejka wysyłki';

  @override
  String onlineQueueHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wyników czeka',
      few: '$n wyniki czekają',
      one: '1 wynik czeka',
      zero: 'Nic nie czeka',
    );
    return '$_temp0';
  }

  @override
  String get onlineSend => 'Wyślij teraz';

  @override
  String get onlineEmail => 'E-mail';

  @override
  String get onlineEmailHint =>
      'Tylko do logowania i odzyskania hasła; nigdy nie jest pokazywany';

  @override
  String get onlinePassword => 'Hasło';

  @override
  String get onlinePasswordHint => 'Co najmniej 8 znaków';

  @override
  String get onlineUsername => 'Nazwa użytkownika';

  @override
  String get onlineUsernameRule =>
      'Od 3 do 20 liter bez polskich znaków, cyfr, _ . lub -; widoczna w rankingu';

  @override
  String get onlineCheckEmail =>
      'Konto utworzone. Otwórz e-mail z potwierdzeniem, a potem zaloguj się tutaj.';

  @override
  String onlineSignedIn(String name) {
    return 'Zalogowano jako $name.';
  }

  @override
  String get onlineOffline => 'Brak połączenia z rankingiem. Spróbuj później.';

  @override
  String get onlineWrongLogin => 'Zły e-mail lub hasło.';

  @override
  String get onlineEmailNotConfirmed =>
      'E-mail jeszcze niepotwierdzony: otwórz otrzymaną wiadomość.';

  @override
  String get onlineUsernameTaken => 'Ta nazwa użytkownika jest zajęta.';

  @override
  String get onlineWeakPassword => 'Słabe hasło: co najmniej 8 znaków.';

  @override
  String get onlineEmailTaken => 'Konto z tym e-mailem już istnieje.';

  @override
  String get onlineBadEmail => 'Ten e-mail wygląda na nieprawidłowy.';

  @override
  String get onlineTooMany => 'Za dużo prób. Poczekaj kilka minut.';

  @override
  String get onlineOther => 'Ranking teraz tego nie przyjął. Spróbuj później.';

  @override
  String get onlineAutoSend => 'Wysyłaj wszystkie wyniki automatycznie';

  @override
  String get onlineAutoSendHint =>
      'Wyłączone: idą tylko wybrane sesje, na ekranie wyniku lub w Historii. Włączone: każdy nowy wynik liczący się do rekordu idzie sam, z głosem.';

  @override
  String get onlineSendThis => 'Wyślij do rankingu światowego';

  @override
  String get keySendOnline => 'wyślij do rankingu';

  @override
  String get uploadPending =>
      'W kolejce do rankingu światowego: pójdzie, gdy będzie internet';

  @override
  String get uploadSent => 'Wysłano do rankingu światowego';

  @override
  String get uploadRefused => 'Ranking światowy nie przyjął tego wyniku';

  @override
  String get uploadNoAccount =>
      'Aby wysłać do rankingu światowego, ten użytkownik musi zalogować się na konto (ekran „Kto śpiewa?”, klawisz E)';

  @override
  String get jumpedShort => 'Z przeskokami';

  @override
  String get whyIncomplete => 'Poza rankingiem: utwór nie dobiegł końca';

  @override
  String get whyOff => 'Poza rankingiem: zapisano poza nim albo śpiewał gość';

  @override
  String get whyOld =>
      'Poza rankingiem: wynik pochodzi ze starego sposobu liczenia';

  @override
  String get whyPractice =>
      'Poza rankingiem światowym: zaśpiewano mniej niż 80% utworu';

  @override
  String get whyJumped =>
      'Poza rankingiem światowym: przeskok objął nuty, w przód lub w tył';

  @override
  String get uploadNotEligible =>
      'Do rankingu światowego trafiają tylko pełne wyniki, bez przeskoków i nie z ćwiczeń';

  @override
  String get showPassword => 'Pokaż hasło';

  @override
  String get hidePassword => 'Ukryj hasło';

  @override
  String get uploadNoSummary =>
      'Ta sesja pochodzi sprzed wersji 0.11 i nie ma podsumowania nuta po nucie, które sprawdza ranking światowy: nie można jej wysłać';

  @override
  String get tabOnline => 'Świat';

  @override
  String get tabLocal => 'Lokalny';

  @override
  String get keyLocal => 'lokalny';

  @override
  String get keyOnline => 'świat';

  @override
  String get keyFilter => 'filtr';

  @override
  String get boardAll => 'Wszystkie';

  @override
  String get boardMine => 'Tylko moje';

  @override
  String get boardEmpty => 'W rankingu światowym nie ma jeszcze wyników';

  @override
  String get boardEmptyDetail =>
      'Zaśpiewaj całą piosenkę i wyślij wynik, aby go tu zobaczyć.';

  @override
  String get boardMineEmpty =>
      'Żadnej z twoich piosenek nie ma w rankingu światowym';

  @override
  String boardSingers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n osoby',
      many: '$n osób',
      few: '$n osoby',
      one: '1 osoba',
    );
    return '$_temp0';
  }

  @override
  String get keyOnlineSong => 'zobacz w rankingu światowym';

  @override
  String get boardNoSong =>
      'Nikt jeszcze nie wysłał wyniku tej piosenki do rankingu światowego';

  @override
  String get boardLoading => 'Wczytywanie rankingu światowego…';

  @override
  String get errNameTaken => 'Ta nazwa jest już zajęta';

  @override
  String get errNameTakenDo =>
      'Inny użytkownik na tym komputerze ma już tę nazwę. Najpierw zmień jego nazwę (prawy przycisk > Zmień nazwę).';

  @override
  String linkAsk(String user, String account) {
    return 'Połączyć $user z kontem $account?';
  }

  @override
  String linkAskDetail(String user, String account) {
    return 'Wyniki $user na tym komputerze przejdą na konto $account, a nazwa zmieni się na $account. Nic z historii nie zginie.';
  }

  @override
  String get link => 'Połącz';

  @override
  String get userSignIn => 'Zaloguj się na konto';

  @override
  String get userSignInAgain => 'Zaloguj się ponownie';

  @override
  String get rename => 'Zmień nazwę';

  @override
  String get keySignIn => 'zaloguj';

  @override
  String get keySignUp => 'utwórz konto';

  @override
  String get keyUserMenu => 'opcje użytkownika';

  @override
  String get signInWithAccount => 'Zaloguj się kontem';

  @override
  String get userOnline => 'Połączony z rankingiem światowym';

  @override
  String get onlineNoLogin =>
      'Niezalogowany na tym komputerze: wyniki czekają w kolejce';

  @override
  String get youtubeAccount => 'Konto YouTube';

  @override
  String get youtubeAccountHint =>
      'Do filmów z ograniczeniem wiekowym. yt-dlp używa logowania z przeglądarki tylko podczas pobierania; program niczego nie zapisuje ani nie wysyła.';

  @override
  String get youtubeChromiumHint =>
      'W Windows Chrome, Edge i podobne zwykle blokują odczyt. Jeśli się nie uda, użyj Firefoksa lub pliku cookies.';

  @override
  String get youtubeAccountOff => 'Wyłączone';

  @override
  String get youtubeAccountFile => 'Plik cookies';

  @override
  String get cookiesFile => 'Plik cookies';

  @override
  String get cookiesFileHint =>
      'cookies.txt wyeksportowany z przeglądarki przez rozszerzenie (format Netscape). Nie wybrano pliku.';

  @override
  String get youtubeWarnTitle => 'Użyć Twojego konta YouTube?';

  @override
  String get youtubeWarnText =>
      'Aby pobierać filmy z ograniczeniem wiekowym, yt-dlp przy każdej pobieranej piosence odczyta pliki cookies YouTube z wybranej przeglądarki (lub z pliku) i zaloguje się jako Ty. Musisz być zalogowany do YouTube w tej przeglądarce, na koncie osoby pełnoletniej.\n\nKara-o-que nie zapisuje, nie pokazuje i nie wysyła tych cookies: trafiają tylko do yt-dlp, na Twoim komputerze. Mimo to dają dostęp do Twojego konta: nie udostępniaj pliku cookies.\n\nGoogle nie lubi automatycznego pobierania i w rzadkich przypadkach może poprosić o weryfikację lub ograniczyć konto. Jeśli wolisz, użyj konta pomocniczego.';

  @override
  String get useAccount => 'Użyj mojego konta';

  @override
  String get errAgeRestricted => 'Film z ograniczeniem wiekowym';

  @override
  String errAgeRestrictedDo(String where) {
    return 'YouTube udostępnia ten film tylko kontom pełnoletnim. Włącz „Konto YouTube” w $where i spróbuj ponownie.';
  }

  @override
  String get errAgeAccount => 'YouTube odmówił nawet z Twoim kontem';

  @override
  String errAgeAccountDo(String detail) {
    return 'Sprawdź, czy jesteś zalogowany do YouTube w tej przeglądarce, na koncie pełnoletnim, i spróbuj ponownie. ($detail)';
  }

  @override
  String get errCookies => 'Nie udało się odczytać Twojego konta YouTube';

  @override
  String errCookiesDo(String where, String detail) {
    return 'Zamknij przeglądarkę i spróbuj ponownie. Chrome i Edge w Windows zwykle to blokują: użyj Firefoksa lub pliku cookies w $where. ($detail)';
  }

  @override
  String get createScale => 'Utwórz gamę';

  @override
  String get keyCreateScale => 'utwórz gamę';

  @override
  String get scaleScreen => 'Gama do ćwiczeń';

  @override
  String get scaleIntro =>
      'Program gra gamę na fortepianie i dodaje ją do twoich piosenek. Wyniki liczą się w rankingach, jak w każdej piosence.';

  @override
  String get scaleKind => 'Gama';

  @override
  String get scaleMajor => 'Durowa';

  @override
  String get scaleNaturalMinor => 'Molowa naturalna';

  @override
  String get scaleHarmonicMinor => 'Molowa harmoniczna';

  @override
  String get scaleMelodicMinor => 'Molowa melodyczna';

  @override
  String get scaleMelodicHint =>
      'W górę z wielką sekstą i septymą, w dół jak molowa naturalna';

  @override
  String get scaleMajorPentatonic => 'Pentatonika durowa';

  @override
  String get scaleMinorPentatonic => 'Pentatonika molowa';

  @override
  String get scaleChromatic => 'Chromatyczna';

  @override
  String get scaleDorian => 'Skala dorycka';

  @override
  String get scalePhrygian => 'Skala frygijska';

  @override
  String get scaleLydian => 'Skala lidyjska';

  @override
  String get scaleMixolydian => 'Skala miksolidyjska';

  @override
  String get scaleLocrian => 'Skala lokrycka';

  @override
  String get scaleTonic => 'Tonika';

  @override
  String get scaleTonicHint =>
      'Dźwięk, od którego gama się zaczyna i na którym kończy';

  @override
  String get scaleOctave => 'Oktawa';

  @override
  String get scaleOctaveHint =>
      '4 to oktawa środkowego C. Niskim głosom zwykle pasują 2 i 3, wysokim 3 i 4';

  @override
  String get scaleSpan => 'Zakres';

  @override
  String get scaleSpanOne => '1 oktawa';

  @override
  String get scaleSpanTwo => '2 oktawy';

  @override
  String get scaleDirection => 'Kierunek';

  @override
  String get scaleUp => 'W górę';

  @override
  String get scaleDown => 'W dół';

  @override
  String get scaleUpDown => 'W górę i w dół';

  @override
  String get scaleNoteLength => 'Długość każdej nuty';

  @override
  String get scaleGap => 'Odstęp między nutami';

  @override
  String get scaleGapHint =>
      'Cisza na oddech lub przygotowanie do następnej nuty';

  @override
  String get scaleRepeats => 'Powtórzenia';

  @override
  String scaleSeconds(String s) {
    return '$s s';
  }

  @override
  String get scaleNotes => 'Nuty';

  @override
  String scaleTotal(String time) {
    return 'Łączny czas: $time';
  }

  @override
  String get scaleCreate => 'Utwórz i otwórz';

  @override
  String get scaleCreating => 'Tworzenie gamy...';

  @override
  String get scaleCreated => 'Gama utworzona, jest w sekcji Piosenki';

  @override
  String get scaleExisted => 'Ta gama już istniała: otwieram ją';

  @override
  String get scaleFolder => 'Gamy do ćwiczeń';

  @override
  String get scaleNoteNames => 'C,C#,D,D#,E,F,F#,G,G#,A,A#,H';

  @override
  String get stateExercise => 'Gama do ćwiczeń';

  @override
  String get filterExercises => 'Gamy';

  @override
  String scaleTitle(String note, String scale) {
    return 'Gama $note $scale';
  }

  @override
  String get scaleSound => 'Dźwięk';

  @override
  String get scaleSoundPiano => 'Fortepian';

  @override
  String get scaleSoundSynth => 'Syntetyczny';

  @override
  String get scaleSoundPianoHint =>
      'Nagrany fortepian koncertowy (Salamander Grand Piano, Alexander Holm, licencja CC-BY 3.0)';

  @override
  String get usdbSearch => 'Szukaj w USDB';

  @override
  String get usdbIntro =>
      'Zaloguj się na konto USDB, aby szukać piosenek i pobrać plik .txt prosto do folderu wejściowego.';

  @override
  String get usdbUser => 'Użytkownik USDB';

  @override
  String get usdbPassword => 'Hasło';

  @override
  String get usdbRemember => 'Zapamiętaj na tym komputerze';

  @override
  String get usdbRememberHint =>
      'Hasło jest przechowywane w Menedżerze poświadczeń Windows.';

  @override
  String get usdbSignIn => 'Zaloguj';

  @override
  String get usdbSignOut => 'Wyloguj';

  @override
  String get usdbForget => 'Wyloguj i zapomnij hasło';

  @override
  String usdbSignedIn(String name) {
    return 'Zalogowano jako $name';
  }

  @override
  String get usdbCreate => 'Utwórz konto USDB';

  @override
  String get usdbOpenRegister => 'Zarejestruj się na stronie';

  @override
  String get usdbArtist => 'Wykonawca';

  @override
  String get usdbTitle => 'Tytuł';

  @override
  String get usdbFind => 'Szukaj';

  @override
  String get usdbSearching => 'Szukanie w USDB...';

  @override
  String get usdbNoResults => 'Nie znaleziono piosenek.';

  @override
  String usdbResults(String count) {
    return 'Znalezione piosenki: $count';
  }

  @override
  String get usdbDownload => 'Pobierz';

  @override
  String usdbDownloaded(String file) {
    return 'Zapisano w folderze wejściowym: $file';
  }

  @override
  String get usdbDownloadedMark => 'pobrana';

  @override
  String get usdbHave => 'już pobrana';

  @override
  String get usdbSameName => 'Ta sama nazwa w twoich piosenkach';

  @override
  String get usdbSameNameTip =>
      'Masz już piosenkę tego wykonawcy o tym tytule, ale nie da się sprawdzić, czy to ta sama wersja z USDB. Jeśli to inna, pobieranie zgłosi, że folder już istnieje.';

  @override
  String get usdbDemo =>
      'Tryb demonstracyjny: udawane USDB, nic nie wychodzi z tego komputera.';

  @override
  String get usdbLicenseTitle => 'Umowa licencyjna USDB';

  @override
  String get usdbLicenseText =>
      'Tworząc konto, akceptujesz umowę licencyjną USDB: strona przechowuje i sprawdza twoje dane oraz udostępnia tylko pliki .txt (nigdy audio ani wideo). Przeczytaj całą umowę na stronie, zanim zaakceptujesz.';

  @override
  String get usdbLicenseRead => 'Przeczytaj umowę na stronie';

  @override
  String get usdbAccept => 'Akceptuję';

  @override
  String usdbAcceptWait(String seconds) {
    return 'Akceptuję ($seconds)';
  }

  @override
  String get usdbEmail => 'E-mail';

  @override
  String get usdbRepeat => 'Powtórz hasło';

  @override
  String get usdbPasswordsDiffer => 'Hasła nie są takie same.';

  @override
  String get usdbCheckMail =>
      'Konto utworzone. Jeśli USDB wyśle e-mail, potwierdź go, a potem zaloguj się tutaj.';

  @override
  String get usdbAccountCreated => 'Konto utworzone i zalogowane.';

  @override
  String get usdbSigningIn => 'Logowanie do USDB...';

  @override
  String get usdbFillSearch => 'Wypełnij co najmniej jedno pole wyszukiwania.';

  @override
  String get errUsdbOff => 'Wyszukiwanie w USDB jest wyłączone';

  @override
  String get errUsdbOffDo =>
      'Zostało wyłączone w config.json (\"usdb\": \"enabled\").';

  @override
  String get errUsdbLogin => 'Zła nazwa użytkownika lub hasło USDB';

  @override
  String get errUsdbLoginDo =>
      'Sprawdź, co wpisano. To konto strony USDB, nie rankingu światowego.';

  @override
  String get errUsdbRegister => 'USDB nie przyjęło rejestracji';

  @override
  String get errUsdbRegisterDo =>
      'Nazwa może być zajęta albo e-mail nieprawidłowy. Spróbuj innej nazwy lub zarejestruj się na stronie.';

  @override
  String get errUsdbSession => 'Sesja USDB wygasła';

  @override
  String get errUsdbSessionDo => 'Zaloguj się ponownie na konto USDB.';

  @override
  String get errUsdbSite => 'Strona USDB się zmieniła';

  @override
  String get errUsdbSiteDo =>
      'Program nie zrozumiał strony i wymaga aktualizacji. Strona została zachowana w folderze danych (usdb-paginas).';

  @override
  String get errUsdbBusy => 'USDB prosi o poczekanie';

  @override
  String get errUsdbBusyDo =>
      'Za dużo zapytań. Poczekaj kilka minut i spróbuj ponownie.';

  @override
  String get errUsdbOffline => 'Brak odpowiedzi z USDB';

  @override
  String errUsdbOfflineDo(String detail) {
    return 'Sprawdź internet lub spróbuj później. ($detail)';
  }

  @override
  String get usdbPrepareNow => 'Przygotuj teraz';

  @override
  String get usdbAutoPrepare => 'Automatycznie przygotowuj nowe utwory';

  @override
  String get usdbAutoPrepareHint =>
      'Dotyczy utworów z USDB i plików .txt w folderze wejściowym: program pobiera dźwięk z YouTube, oddziela głos i dodaje utwór do twoich piosenek, po jednym. Utwór, który się nie udał, nie jest ponawiany sam.';

  @override
  String get usdbSingReady => 'Gotowa do śpiewania';

  @override
  String usdbSingReadyTell(String title) {
    return '$title: gotowa do śpiewania, w sekcji Piosenki.';
  }

  @override
  String get usdbQueueTitle => 'Kolejka nowych utworów';

  @override
  String get usdbQueueContinue => 'Kontynuuj';

  @override
  String get usdbQueueShow => 'Pokaż kolejkę';

  @override
  String get usdbQueueHide => 'Zwiń kolejkę';

  @override
  String usdbQueueReady(String ready, String total) {
    return 'gotowe $ready z $total';
  }

  @override
  String usdbQueueFailed(String count) {
    return 'z problemami: $count';
  }

  @override
  String get usdbQueueClear => 'Wyczyść listę';

  @override
  String get usdbQueuePaused => 'Kolejka zatrzymana.';

  @override
  String get usdbQueued => 'W kolejce';

  @override
  String get usdbTxtDownloading => 'Pobieranie .txt';

  @override
  String get usdbDownloadedOnly => 'Pobrany (do przygotowania)';

  @override
  String usdbQueueMore(String count) {
    return '+$count w kolejce';
  }

  @override
  String usdbSiteWait(String seconds) {
    return 'Czekam na stronę ($seconds s)';
  }

  @override
  String autoManyTitle(String count) {
    return 'Utwory czekające w folderze wejściowym: $count';
  }

  @override
  String get autoManyText =>
      'Przygotowanie wszystkich teraz trochę potrwa (dźwięk z YouTube i oddzielenie głosu dla każdego). Jeśli wolisz, zostaw to na później i użyj przycisku Przygotuj.';

  @override
  String get autoManyYes => 'Przygotuj wszystkie';

  @override
  String get usdbWaitHint =>
      'USDB wymaga tego czekania przed każdym pobraniem. Można je skrócić, wysyłając kilka własnych utworów do bazy strony:';

  @override
  String get prepDownloaded => 'Dźwięk pobrany, czeka na oddzielenie';

  @override
  String get youtubeParallel => 'Pobrania z YouTube naraz';

  @override
  String get youtubeParallelHint =>
      'Gdy głos jednego utworu jest oddzielany (zawsze po jednym), dźwięk kolejnych już się pobiera.';

  @override
  String get addStep2Usdb =>
      'Utwory pobrane przez „Szukaj w USDB” trafiają do tego folderu same.';

  @override
  String get addStep3AutoOn =>
      'Nowe utwory przygotowują się same. Aby to wyłączyć, przejdź do Ustawienia > Piosenki i separacja.';

  @override
  String get addStep3AutoOff =>
      'Automatyczne przygotowanie jest wyłączone. Aby je włączyć, przejdź do Ustawienia > Piosenki i separacja.';

  @override
  String get usdbMoreOptions => 'Więcej opcji wyszukiwania';

  @override
  String get usdbFewerOptions => 'Mniej opcji';

  @override
  String get usdbEdition => 'Edycja';

  @override
  String get usdbLanguage => 'Język';

  @override
  String get usdbGenre => 'Gatunek';

  @override
  String get usdbYear => 'Rok';

  @override
  String get usdbCreator => 'Autor';

  @override
  String get usdbSortBy => 'Sortowanie';

  @override
  String get usdbOrderDefault => 'Jak na stronie';

  @override
  String get usdbOrderDate => 'Data';

  @override
  String get usdbOrderGolden => 'Złote nuty';

  @override
  String get usdbOrderRating => 'Ocena';

  @override
  String get usdbOrderViews => 'Wyświetlenia';

  @override
  String get usdbOrderLastChange => 'Ostatnia zmiana';

  @override
  String get usdbAscending => 'Rosnąco';

  @override
  String get usdbDescending => 'Malejąco';

  @override
  String get usdbPerPage => 'Na stronę';

  @override
  String get usdbOnlyGolden => 'Tylko ze złotymi nutami';

  @override
  String get usdbOnlyChecked => 'Tylko sprawdzone utwory [SC]';

  @override
  String get usdbPrevPage => 'Poprzednia';

  @override
  String get usdbNextPage => 'Następna';

  @override
  String usdbPage(String n) {
    return 'Strona $n';
  }

  @override
  String get usdbSavedPassword =>
      'Hasło zapisane w Menedżerze poświadczeń Windows.';

  @override
  String get usdbForgetSaved => 'Zapomnij zapisane hasło';

  @override
  String get usdbSavedNoReveal =>
      'Zapisane hasło nie jest pokazywane. Usuń je i wpisz nowe, aby je zmienić.';

  @override
  String get keyHear => 'posłuchaj sesji';

  @override
  String get shareAsk => 'Wysłać tę sesję do rankingu światowego?';

  @override
  String get shareDetail =>
      'Wynik idzie razem z nagraniem twojego głosu i krzywą tego, co zostało zaśpiewane. Każdy, kto ma konto, będzie mógł posłuchać. Piosenka nie jest wysyłana. Bez głosu wynik nie idzie. W rankingu zostaje tylko twoja najlepsza sesja z każdej piosenki i możesz ją usunąć w każdej chwili w Wyniki > Świat; kto już słuchał, mógł zachować kopię.';

  @override
  String get shareYes => 'Wyślij wynik i głos';

  @override
  String get shareWorking => 'Wysyłanie wyniku i głosu…';

  @override
  String get shareNotBest =>
      'W rankingu światowym masz już taki sam lub lepszy wynik w tej piosence';

  @override
  String shareBetter(Object points) {
    return 'W rankingu światowym masz już $points pkt w tej piosence. Wchodzi tylko wyższy wynik.';
  }

  @override
  String get shareFull =>
      'W rankingu światowym zabrakło miejsca. Sesja zostaje w kolejce i zostanie wysłana później.';

  @override
  String get hearThis => 'Posłuchaj tej sesji';

  @override
  String get hearNoLogin =>
      'Zaloguj się na konto, aby z tego skorzystać (Ustawienia > Użytkownicy)';

  @override
  String get hearGone => 'Ta sesja nie jest już udostępniana';

  @override
  String get hearNone => 'Nikt jeszcze nie udostępnił sesji z tą piosenką';

  @override
  String get hearWho => 'Kogo posłuchać?';

  @override
  String get hearLoading => 'Pobieranie sesji…';

  @override
  String get hearScale => 'Tworzenie tej gamy w twoich piosenkach…';

  @override
  String get hearMissing => 'Nie masz tej piosenki';

  @override
  String get hearMissingDownload =>
      'Program może ją teraz pobrać z USDB i YouTube i oddzielić głos. Na koniec sesja otworzy się sama. Możesz też od razu posłuchać samego głosu, z krzywą.';

  @override
  String get hearMissingUnknown =>
      'Ta sesja nie podaje, którą wersję z USDB zaśpiewano, więc program nie może jej pobrać. Możesz posłuchać samego głosu, z krzywą.';

  @override
  String get hearDownload => 'Pobierz piosenkę';

  @override
  String get hearOnlyVoice => 'Tylko głos';

  @override
  String get fetchTitle => 'Przygotowywanie piosenki';

  @override
  String get fetchHint =>
      'Sesja otworzy się sama, gdy piosenka będzie gotowa. Jeśli zamkniesz okno, przygotowanie potrwa dalej, a piosenka trafi do sekcji Piosenki.';

  @override
  String get fetchOther =>
      'Piosenka na tym komputerze to nie ta wersja, którą zaśpiewano, albo brakuje jej dźwięku. Możesz posłuchać samego głosu.';

  @override
  String get fetchLogin => 'Zaloguj się do USDB, aby pobrać piosenkę';

  @override
  String get fetchLoginHint =>
      'Piosenka jest pobierana z twojego konta USDB. Hasło jest przechowywane w sejfie systemu Windows.';

  @override
  String get hearVoiceOnly =>
      'Tylko głos: tej piosenki nie ma na tym komputerze';

  @override
  String get keyWithdraw => 'usuń z rankingu światowego';

  @override
  String get withdrawThis => 'Usuń z rankingu światowego';

  @override
  String get withdrawAsk => 'Usunąć tę sesję z rankingu światowego?';

  @override
  String get withdrawDetail =>
      'Wynik, głos i krzywa znikną z rankingu światowego. Na komputerze, na którym ją zaśpiewano, sesja zostaje i można ją wysłać ponownie.';

  @override
  String get withdrawYes => 'Usuń';

  @override
  String get withdrawWorking => 'Usuwanie…';

  @override
  String get withdrawDone => 'Sesja zniknęła z rankingu światowego';

  @override
  String get uploadNoRecording =>
      'Brak nagrania: wynik trafia do rankingu światowego tylko razem z głosem. Włącz „Nagrywaj mój głos” przed śpiewaniem';

  @override
  String get uploadNoCurve =>
      'Nagrana przed wersją 0.20, bez krzywej, która idzie z głosem: nie można jej wysłać';

  @override
  String get recordNeeded =>
      'Bez nagrania wynik nie może trafić do rankingu światowego';

  @override
  String get autoVoiceAskAll =>
      'Wysyłać automatycznie sesje wszystkich kont, z głosem?';

  @override
  String get autoVoiceDetailAll =>
      'Dotyczy wszystkich kont na tym komputerze, także tych, które zalogują się później. Każdy nowy wynik liczący się do rekordu trafia do rankingu światowego razem z nagranym głosem, bez ponownego pytania. Każdy, kto ma konto, będzie mógł go posłuchać. Włącz tylko wtedy, gdy zgadzają się wszyscy, którzy tu śpiewają. Możesz to wyłączyć w Ustawienia > Ranking światowy, a sesję usunąć w Wyniki > Świat.';

  @override
  String get autoVoiceYes => 'Zezwól';

  @override
  String get autoVoiceSettings => 'Ustaw automatyczne wysyłanie';

  @override
  String get withdrawWho => 'Którą sesję usunąć?';

  @override
  String get withdrawNone =>
      'Nie masz sesji z tą piosenką w rankingu światowym';

  @override
  String get uvrInstall => 'Zainstaluj UVR';

  @override
  String get uvrInstallTitle => 'Zainstaluj Ultimate Vocal Remover 6';

  @override
  String get uvrInstallWhy =>
      'To darmowy program, niezależny od Kara-o-que, który oddziela głos od muzyki i zmienia tonację.';

  @override
  String uvrCards(String cards) {
    return 'Karta tego komputera: $cards. Zalecana wersja jest już zaznaczona.';
  }

  @override
  String get uvrNoCard => 'nie rozpoznano';

  @override
  String get uvrPackStandard =>
      'NVIDIA od GTX 900 do RTX 40 lub brak zgodnej karty (1,7 GB)';

  @override
  String get uvrPackRtx50 => 'NVIDIA RTX 50 (1,9 GB)';

  @override
  String get uvrPackAmd => 'AMD Radeon RX 7000 lub RX 9000 (3 GB)';

  @override
  String get uvrPackDirectMl =>
      'AMD Radeon od RX 400 do RX 6000 lub Intel Arc (0,3 GB)';

  @override
  String get uvrDoubt =>
      'W razie wątpliwości wybierz pierwszą: bez zgodnej karty używa procesora, dużo wolniej. Po instalacji UVR zajmuje kilka GB.';

  @override
  String get uvrStart => 'Pobierz i zainstaluj';

  @override
  String get uvrStop => 'Zatrzymaj pobieranie';

  @override
  String get uvrHide => 'Ukryj';

  @override
  String get uvrDownloadingHint =>
      'Możesz ukryć to okno i dalej korzystać z programu. Na koniec instalator UVR otworzy się sam, ale nigdy, gdy ktoś śpiewa.';

  @override
  String get uvrReady => 'Pobrano. Instalator UVR zaraz się otworzy.';

  @override
  String get uvrOpening =>
      'Otwieranie instalatora UVR. Jego okno może pojawić się dopiero po chwili, nawet do minuty.';

  @override
  String get uvrInstalling => 'Postępuj zgodnie z oknem instalatora UVR.';

  @override
  String get uvrInstallingShow => 'Kliknij tutaj, jeśli go nie widzisz.';

  @override
  String get uvrShow => 'Pokaż instalator';

  @override
  String get uvrDone => 'Ultimate Vocal Remover 6 został zainstalowany.';

  @override
  String get uvrLine => 'Instalacja UVR';

  @override
  String get errUvrUnfinished => 'UVR nie został zainstalowany';

  @override
  String get errUvrUnfinishedDo =>
      'Jego instalator zamknięto przed końcem. Pobrany plik został zachowany: spróbuj ponownie.';

  @override
  String get uvrReminderWhat =>
      'Jest potrzebny tylko do dodawania piosenek i zmiany tonacji. Program wybiera właściwą wersję dla twojej karty graficznej, pobiera ją i otwiera instalator.';

  @override
  String updateTitle(String version) {
    return 'Jest nowa wersja: $version';
  }

  @override
  String updateWhat(String current, String size) {
    return 'Masz wersję $current. Nowa ma $size MB i ją zastąpi: twoje piosenki, wyniki, nagrania i ustawienia zostaną bez zmian. Kara-o-que? zamknie się, gdy otworzy się instalator.';
  }

  @override
  String get updateNews => 'Co nowego';

  @override
  String get updateLater => 'Nie teraz';

  @override
  String updateDownloadingHint(String version) {
    return 'Na koniec otworzy się instalator, a Kara-o-que? się zamknie. Jeśli ukryjesz to okno, instalator poczeka, aż klikniesz „Wersja $version” na pasku bocznym.';
  }

  @override
  String updateWait(String what) {
    return 'Pobrano. Instalator czeka na zakończenie: $what.';
  }

  @override
  String get updateWaitSongs => 'przygotowanie piosenek';

  @override
  String get updateWaitUvr => 'instalacja UVR';

  @override
  String get updateOpening =>
      'Otwieranie instalatora. Kara-o-que? zamknie się, gdy się pojawi.';

  @override
  String updateLine(String version) {
    return 'Wersja $version';
  }

  @override
  String get updateAvailable => 'Dostępna. Kliknij, aby zainstalować.';

  @override
  String get updateReady => 'Pobrana. Kliknij, aby zainstalować.';

  @override
  String get updateFailed =>
      'Nie zainstalowano. Kliknij, aby spróbować ponownie.';

  @override
  String get errUpdateUnfinished => 'Nowa wersja nie została zainstalowana';

  @override
  String get errUpdateUnfinishedDo =>
      'Instalator zamknięto przed końcem. Pobrany plik został zachowany: spróbuj ponownie.';

  @override
  String get sectionSing => 'Śpiewaj';

  @override
  String get evolution => 'Postępy';

  @override
  String get keyEvolution => 'postępy';

  @override
  String get keyMeasure => 'miara';

  @override
  String get measurePoints => 'Wynik';

  @override
  String get measureTuning => 'Czystość';

  @override
  String get measureSung => 'Zaśpiewane nuty';

  @override
  String get measurePointsHint =>
      'Wynik z każdego razu, od 0 do 10 000. Linia pokazuje trend.';

  @override
  String get measureTuningHint =>
      'Typowa odległość twojego głosu od nuty, w centach (100 = 1 półton). Im wyżej na wykresie, tym bliżej nuty.';

  @override
  String get measureSungHint =>
      'Przy ilu nutach piosenki było słychać twój głos, czysto lub nie.';

  @override
  String get evolutionNow => 'Teraz, jeszcze niezapisana';

  @override
  String get evolutionUnsaved => 'Zapisz sesję, aby zachować nagranie.';

  @override
  String get evolutionCounts => 'Liczy się do linii trendu';

  @override
  String get evolutionHear => 'Posłuchaj nagrania';

  @override
  String get evolutionEmpty => 'Na razie nie ma czego pokazać';

  @override
  String get evolutionEmptyDo =>
      'Zaśpiewaj tę piosenkę i zapisz sesję, aby rozpocząć wykres.';

  @override
  String get evolutionNoData =>
      'Sesje tej osoby są stare i nie zapisały tej miary.';

  @override
  String get apartIncomplete => 'Poza linią: piosenka nie została dokończona';

  @override
  String get apartChanged => 'Poza linią: inna tonacja lub tempo';

  @override
  String get apartOffBoard =>
      'Poza linią: pominięto fragmenty, więc poza rankingiem';

  @override
  String get apartOldCount => 'Poza linią: wynik liczono inaczej';

  @override
  String get oddNoVoice => 'Poza linią: prawie nie było słychać głosu';

  @override
  String get oddFarBelow => 'Poza linią: znacznie poniżej sąsiednich sesji';

  @override
  String get scaleRest => 'Przerwa na oddech';

  @override
  String get scaleRestHint =>
      'Między powtórzeniami. Gamy, które różnią się tylko tym, mają wspólny ranking';

  @override
  String scaleRestTitle(String s) {
    return 'przerwa $s';
  }

  @override
  String get soundMode => 'Tryb dźwięku';

  @override
  String get soundShared => 'Windows zwykły';

  @override
  String get soundExclusive => 'Windows wyłączny';

  @override
  String get soundSharedHint =>
      'Dźwięk przechodzi przez Windows razem z innymi programami. W tym trybie twój głos w słuchawkach jest najbardziej opóźniony';

  @override
  String get soundExclusiveHint =>
      'Zalecany, by słyszeć swój głos w słuchawkach z małym opóźnieniem. Gdy jest używany, inne programy nie mają dźwięku';

  @override
  String get soundAsioHint =>
      'Dla kart z własnym sterownikiem ASIO. Gdy mikrofon i słuchawki są na różnych kartach, po pewnym czasie może pojawić się szum: wtedy użyj wyłącznego';

  @override
  String get soundRetry => 'Spróbuj ponownie';

  @override
  String get soundFallback =>
      'Tryb dźwięku wybrany w ustawieniach nie otworzył się; używam zwykłego Windows.';

  @override
  String get soundBlock => 'Rozmiar bloku';

  @override
  String get soundBlockHint =>
      'Mniejszy to mniejsze opóźnienie. Jeśli słyszysz szum lub trzaski, zwiększ go. Po zmianie skalibruj dźwięk';

  @override
  String soundSamples(String n) {
    return 'Próbki: $n';
  }

  @override
  String get asioDriver => 'Sterownik ASIO';

  @override
  String get asioPanel => 'Panel sterownika';

  @override
  String get asioPanelHint =>
      'To w nim wybiera się mikrofon i wyjście używane do śpiewania. Włącz tylko po jednym';

  @override
  String get asioPanelOpen => 'Otwórz';

  @override
  String get asioPanelFailed =>
      'Sterownik nie jest załadowany. Wybierz ponownie tryb ASIO i spróbuj jeszcze raz.';

  @override
  String get asioMissing => 'Brak zainstalowanego sterownika ASIO';

  @override
  String get asioMissingHint =>
      'ASIO4ALL jest darmowy i działa z prawie każdą kartą. Po instalacji ten ekran sam go rozpozna';

  @override
  String get asioDownload => 'Pobierz ASIO4ALL';

  @override
  String get outputPlaybackOnly =>
      'Tylko do słuchania nagrań. Podczas śpiewania obowiązuje wyjście wybrane w panelu sterownika';

  @override
  String get soundAsio => 'ASIO (zaawansowane)';

  @override
  String get errSoundMode => 'Tryb dźwięku nie otworzył się';

  @override
  String errSoundModeDo(String detail) {
    return 'Zamknij inne programy, które używają mikrofonu lub wyjścia. Dopóki ten ekran jest otwarty, próbuję dalej; podczas śpiewania używam zwykłego Windows. ($detail)';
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
