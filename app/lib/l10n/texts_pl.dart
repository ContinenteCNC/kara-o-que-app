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
      'Program nie wie, skąd pobrać tę piosenkę: sesja nie podaje, którą wersję z USDB zaśpiewano, i nikt nie udostępnił nut i tekstu. Możesz posłuchać samego głosu, z krzywą.';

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
  String get txtHead => 'Nuty i tekst';

  @override
  String get txtAsk => 'Pozwolić innym śpiewać tę piosenkę?';

  @override
  String get txtDetail =>
      'Ta piosenka powstała tutaj. Jeśli udostępnisz jej plik .txt, każdy, kto posłucha sesji tej piosenki w rankingu światowym, będzie mógł przygotować ją na swoim komputerze. Wysyłane są nuty, tekst z czasami, tytuł, wykonawca i link do YouTube. Dźwięk nie jest wysyłany: program każdej osoby pobiera go z YouTube. Udostępniaj tylko wtedy, gdy wolno ci opublikować ten tekst. Możesz przestać w każdej chwili, w Wyniki > Świat; kto już pobrał, zachowuje kopię.';

  @override
  String get txtYes => 'Udostępnij';

  @override
  String get txtNo => 'Nie udostępniaj';

  @override
  String get txtDone => 'Nuty i tekst są udostępnione';

  @override
  String get txtStop => 'Przestań udostępniać';

  @override
  String get txtStopAsk => 'Przestań udostępniać nuty i tekst?';

  @override
  String get txtStopDetail =>
      'Nikt więcej nie pobierze udostępnionych nut i tekstu. Kto już je pobrał, zachowuje kopię. Twój wynik i głos zostają w rankingu.';

  @override
  String get txtStopped => 'Nuty i tekst nie są już udostępniane';

  @override
  String get hearMissingMade =>
      'Osoba, która stworzyła tę piosenkę, udostępniła nuty i tekst. Program może teraz pobrać dźwięk z YouTube i oddzielić głos. Na koniec sesja otworzy się sama. Możesz też od razu posłuchać samego głosu, z krzywą.';

  @override
  String get saveSend => 'Zapisz i wyślij do rankingu światowego';

  @override
  String get saveOnly => 'Tylko zapisz';

  @override
  String get keySaveSend => 'zapisz i wyślij';

  @override
  String get keySaveOnly => 'tylko zapisz';

  @override
  String get shareTxtToo => 'Udostępnij też nuty i tekst';

  @override
  String get shareTxtWhy =>
      'Ta piosenka powstała tutaj: dzięki temu inni mogą ją śpiewać. Wysyłane są nuty, tekst, tytuł, wykonawca i link do YouTube, bez dźwięku. Zaznacz tylko wtedy, gdy wolno ci opublikować ten tekst.';

  @override
  String get shareNoAsk => 'Nie pytaj ponownie';

  @override
  String shareNoAskHint(String name) {
    return 'Zapamiętuje tę odpowiedź dla konta $name. Zmiana: Ustawienia > Ranking światowy.';
  }

  @override
  String get shareNoAskLine =>
      'Trafi do rankingu światowego z twoim głosem, bez pytania.';

  @override
  String get shareSettings => 'Dostosuj';

  @override
  String get shareKeptVoice =>
      '„Zapisz i wyślij” wysyła wynik i głos bez pytania.';

  @override
  String get shareKeptTxt =>
      'Nuty i tekst piosenek stworzonych tutaj też są wysyłane.';

  @override
  String get shareKeptNoTxt =>
      'Nuty i tekst piosenek stworzonych tutaj nie są wysyłane.';

  @override
  String get shareAskAgain => 'Pytaj znowu';

  @override
  String get sentWithTxt =>
      'Wysłano do rankingu światowego, z nutami i tekstem';

  @override
  String get txtLater =>
      'Nuty i tekst nie zostały wysłane: udostępnij je później w Wyniki > Świat';

  @override
  String get withdrawThis => 'Usuń z rankingu światowego';

  @override
  String get withdrawAsk => 'Usunąć tę sesję z rankingu światowego?';

  @override
  String get withdrawDetail =>
      'Wynik, głos i krzywa znikną z rankingu światowego. Na komputerze, na którym ją zaśpiewano, sesja zostaje i można ją wysłać ponownie. Jeśli nuty i tekst tej piosenki są przez ciebie udostępnione, też znikną.';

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
  String get sectionCreate => 'Tworzenie piosenek';

  @override
  String get addReady => 'Mam już piosenkę albo chcę pobrać gotową';

  @override
  String get addReadyWhat =>
      'Gotowe piosenki UltraStar: szukaj w USDB, przygotuj pobrane pliki albo dodaj własny folder.';

  @override
  String get addCreate => 'Utwórz od zera';

  @override
  String get addCreateWhat =>
      'Z linku YouTube albo z pliku, plus tekst. Program oddziela głos i robi nuty.';

  @override
  String get addGoOn => 'Kontynuuj od miejsca przerwania';

  @override
  String get addDraft => 'Nowa piosenka, jeszcze nieutworzona';

  @override
  String get crEditNotes => 'Edytuj nuty';

  @override
  String get crModelOnceLang =>
      'To pobieranie odbywa się tylko przy pierwszej piosence w każdym języku. Model zostaje na komputerze dla następnych.';

  @override
  String get crIntro =>
      'Zamienia nagranie i tekst w piosenkę do śpiewania. Program oddziela głos, dopasowuje każdą sylabę i słucha wysokości; potem możesz poprawić nuty.';

  @override
  String get crNew => 'Utwórz piosenkę';

  @override
  String get crEmpty => 'Nie ma jeszcze utworzonych piosenek';

  @override
  String get crEmptyDo => 'Kliknij Utwórz piosenkę, aby zacząć.';

  @override
  String get crOpen => 'Otwórz';

  @override
  String get criteria => 'Kryteria analizy';

  @override
  String crCriteriaChanged(String n) {
    return 'Kryteria analizy (zmienione: $n)';
  }

  @override
  String get crStageNew => 'Tekst jeszcze niesprawdzony';

  @override
  String get crStageLyrics => 'Sprawdź tekst';

  @override
  String get crStageReady => 'Gotowa do śpiewania';

  @override
  String get crCorrected => 'Poprawiona ręcznie';

  @override
  String get crOutdated => 'Nieaktualna';

  @override
  String crRedoAll(String n) {
    return 'Zrób ponownie nieaktualne ($n)';
  }

  @override
  String crRedoing(String n) {
    return 'Piosenki w kolejce do ponownego zrobienia: $n';
  }

  @override
  String get crQueued => 'W kolejce';

  @override
  String get crModelFit => 'Pobieranie modelu, który dopasowuje tekst';

  @override
  String get crModelListen => 'Pobieranie modelu, który słucha głosu';

  @override
  String get crModelOnce =>
      'To pobieranie odbywa się tylko za pierwszym razem. Model zostaje na komputerze dla następnych piosenek.';

  @override
  String get crClear => 'Wyczyść wszystko';

  @override
  String get crOpening => 'Wczytywanie modelu';

  @override
  String get crLanguage => 'Rozpoznawanie języka';

  @override
  String get crListening => 'Słuchanie tekstu';

  @override
  String get crAligning => 'Dopasowywanie sylab';

  @override
  String get crPitch => 'Pomiar wysokości głosu';

  @override
  String get crNotes => 'Tworzenie nut';

  @override
  String crEnded(String n) {
    return 'Zakończone analizy: $n. Są w Dodaj piosenki, Utwórz od zera';
  }

  @override
  String get crExitDo =>
      'Jeśli zamkniesz teraz, analiza tworzonej piosenki się zatrzyma. Następnym razem możesz ją powtórzyć w Dodaj piosenki, Utwórz od zera.';

  @override
  String get updateWaitCreate =>
      'Przed aktualizacją poczekaj na koniec analizy tworzonej piosenki.';

  @override
  String get crStop => 'Zatrzymaj';

  @override
  String get crReading => 'Czytanie danych filmu…';

  @override
  String crRead(String title, String length) {
    return 'Film: $title ($length). Sprawdź tytuł i wykonawcę.';
  }

  @override
  String get crReadVideo => 'Odczytaj film';

  @override
  String get crSearching => 'Szukanie tekstu…';

  @override
  String get crNoLyrics =>
      'Tekstu nie ma w bazie danych (LRCLIB). Wklej go tutaj, jedna fraza w wierszu. Jeśli tytuł lub wykonawca jest błędny, popraw go i kliknij Szukaj tekstu.';

  @override
  String crFoundLyrics(String song, String album) {
    return 'Tekst znaleziony w LRCLIB: $song ($album).';
  }

  @override
  String crOtherLength(String theirs, String yours) {
    return 'Uwaga: tamto nagranie trwa $theirs, a twoje $yours; to może być inna wersja.';
  }

  @override
  String get crCreating => 'Kopiowanie plików…';

  @override
  String get crCreate => 'Utwórz';

  @override
  String get crTitle => 'Tytuł';

  @override
  String get crArtist => 'Wykonawca';

  @override
  String get crLink => 'Link YouTube';

  @override
  String get crOrFiles => 'Albo wybierz pliki z tego komputera:';

  @override
  String get crMusicFile => 'Cała piosenka';

  @override
  String get crVoiceFile => 'Sam głos, jeśli jest już oddzielony';

  @override
  String get crBandFile => 'Same instrumenty';

  @override
  String get crTakeOff => 'Usuń plik';

  @override
  String get crNextField => 'następne pole';

  @override
  String get crSongLanguage => 'Język piosenki';

  @override
  String get crLangAuto => 'Wykryj';

  @override
  String get crLangPt => 'Portugalski';

  @override
  String get crLangEn => 'Angielski';

  @override
  String get crOrder => 'Sprawdź kolejność tekstu na podstawie głosu';

  @override
  String get crOrderHint =>
      'Program słucha głosu i proponuje pełny tekst, z powtórzonymi refrenami, do sprawdzenia przed zrobieniem nut';

  @override
  String get crLyrics => 'Tekst';

  @override
  String get crFindLyrics => 'Szukaj tekstu';

  @override
  String get crLyricsHint =>
      'Przy odczycie filmu program od razu szuka tekstu. Możesz też wkleić go tutaj, jedna fraza w wierszu, albo kliknąć Szukaj tekstu. Wyszukiwanie wysyła do LRCLIB tylko wykonawcę i tytuł.';

  @override
  String get crNeedsUvr =>
      'Do oddzielenia głosu od muzyki potrzebny jest UVR. Jeśli głos jest już oddzielony, wybierz jego plik.';

  @override
  String crDownload(String size) {
    return 'Tylko za pierwszym razem program pobiera modele analizy: $size. Zostają na komputerze.';
  }

  @override
  String get crStart => 'Analizuj';

  @override
  String get crChange => 'Zmień tekst lub język';

  @override
  String get crListen => 'Zaproponuj tekst na podstawie głosu';

  @override
  String get crListenWhat =>
      'Program jeszcze raz słucha głosu i proponuje pełny tekst. Sprawdzasz go, zanim nuty zostaną zrobione ponownie.';

  @override
  String get crListenCorrected =>
      'Program jeszcze raz słucha głosu i proponuje pełny tekst. Sprawdzasz go, zanim nuty zostaną zrobione ponownie, a twoje ręczne poprawki zostają tam, gdzie nadal pasują.';

  @override
  String get crDiscard => 'Odrzuć';

  @override
  String get crDiscardWhat =>
      'Usuwa tę piosenkę, która nie ma jeszcze nut, razem z plikami, które program dla niej pobrał lub skopiował.';

  @override
  String get crGoOn => 'Możesz dalej używać programu: analiza trwa sama.';

  @override
  String get crCheckWhat =>
      'Sprawdź pełny tekst, który usłyszał program: każda fraza w osobnym wierszu, w kolejności śpiewania. Popraw, co trzeba, i zrób nuty.';

  @override
  String get crChangeWhat =>
      'Zmień tekst lub język i zrób nuty ponownie. Ręczne poprawki zostają tam, gdzie nadal pasują.';

  @override
  String get crFull => 'Pełny tekst, tak jak jest śpiewany';

  @override
  String get crWritten => 'Tekst wklejony przez ciebie';

  @override
  String get crMakeNotes => 'Zrób nuty';

  @override
  String crOtherLanguage(String language) {
    return 'Głos wydaje się być w innym języku: $language. Sprawdź język piosenki.';
  }

  @override
  String get crEdit => 'Edytuj nuty';

  @override
  String get crFolder => 'Otwórz folder';

  @override
  String crKept(String kept, String dropped) {
    return 'Analiza powtórzona z zachowaniem ręcznie poprawionych nut: $kept. Nowe nuty usunięte, bo ich dotykały: $dropped.';
  }

  @override
  String crLyricsFrom(String song) {
    return 'Tekst z LRCLIB: $song';
  }

  @override
  String get crUpToDate => 'Zrobiona według obecnych kryteriów';

  @override
  String get crOutdatedWhat =>
      'Zrobiona według innych kryteriów. Co się zmieniło:';

  @override
  String crWas(String name, String was, String now) {
    return '$name: było $was, teraz $now';
  }

  @override
  String get crModelName => 'Model, który oddziela głos';

  @override
  String get crRules => 'Reguły programu: nowa wersja';

  @override
  String get crAgain => 'Zrób nuty ponownie';

  @override
  String get crSeparate => 'Oddziel głos ponownie';

  @override
  String get crAgainWhat =>
      'Ponowne zrobienie używa obecnych kryteriów i zachowuje ręcznie poprawione nuty.';

  @override
  String get critIntro =>
      'Liczby, których program używa do robienia nut. Zmiana nie rusza gotowych piosenek: pokazują się jako nieaktualne i zmieniają się tylko, gdy zrobisz je ponownie.';

  @override
  String get critReset => 'Przywróć wszystkie domyślne';

  @override
  String critUsual(String value) {
    return 'Domyślnie: $value';
  }

  @override
  String get critOn => 'wł.';

  @override
  String get critOff => 'wył.';

  @override
  String get updateSongs => 'Odśwież listę piosenek';

  @override
  String get noNewSongs => 'Lista odświeżona. Brak nowych piosenek.';

  @override
  String newSongs(String n) {
    return 'Lista odświeżona. Nowe piosenki: $n.';
  }

  @override
  String get edMark => '(edytowana)';

  @override
  String get edOutsideWhat =>
      'Oryginalny plik się nie zmienia. Edytowana wersja pojawia się na liście jako osobna piosenka z własną tabelą wyników.';

  @override
  String get edNoVoice =>
      'Bez oddzielonego głosu nie ma krzywej głosu do porównania.';

  @override
  String get edResetOriginal => 'Wróć do oryginalnych nut';

  @override
  String get edResetOriginalWhat =>
      'Usuwa edytowaną wersję z listy piosenek. Pozostaje zachowana w folderze .editadas piosenki.';

  @override
  String get edRestoreOriginal => 'Przywróć oryginalną nutę';

  @override
  String get edWhole => 'Piosenka';

  @override
  String get edOpening => 'Otwieranie edytora…';

  @override
  String get edSaved => 'Poprawki zapisane';

  @override
  String get edUndo => 'Cofnij';

  @override
  String get edRedo => 'Ponów';

  @override
  String get edReset => 'Wróć do nut programu';

  @override
  String get edResetWhat =>
      'Odrzuca wszystkie ręczne poprawki w tej piosence. Poprawiona wersja zostaje w folderze .studio piosenki.';

  @override
  String get edHelp => 'Jak używać edytora';

  @override
  String get edIntro =>
      'Kliknij nutę, aby ją poprawić. Przeciągnij ją, aby zmienić wysokość lub miejsce, a jej końce, aby zmienić początek i koniec. Dwukrotne kliknięcie pustego miejsca tworzy nutę.';

  @override
  String get edHelpText =>
      'Kliknij nutę, aby ją wybrać. Przeciągnij nutę, aby zmienić wysokość lub miejsce; przeciągnij końce, aby zmienić początek i koniec. Dwukrotne kliknięcie pustego miejsca tworzy nutę; jedno kliknięcie przenosi tam igłę.\n\nAby poruszać się po piosence, przytrzymaj Shift i przeciągaj albo użyj Shift z kółkiem myszy. Pasek u góry pokazuje całą piosenkę.\n\nPrawy przycisk na nucie: usuń. Na kropkowanym obrysie, który pokazuje, gdzie była nuta programu: przywróć oryginał.\n\nMaska, aby powtórzyć taki sam fragment: przeciągnij w pustym miejscu wokół nut, kliknij jedną z nich prawym przyciskiem i skopiuj. Potem kliknij prawym przyciskiem nutę docelową i wklej. Maska jest tylko rysunkiem, dopóki nie klikniesz jej prawym przyciskiem i nie zastosujesz.\n\n„~” zamiast sylaby przedłuża poprzednią sylabę. Żółte pasy to miejsca do sprawdzenia; gdy możliwych jest kilka wysokości, pojawiają się na dole po wybraniu nuty. Zielony obszar pod tekstem to głośność głosu.';

  @override
  String get edLegendSure => 'krzywa: pewna wysokość';

  @override
  String get edLegendUnsure => 'krzywa: niepewna wysokość';

  @override
  String get edLegendHand => 'nuta poprawiona ręcznie';

  @override
  String get edLegendGolden => 'złota nuta';

  @override
  String get edVibrato => 'vibrato';

  @override
  String get edSlideIn => 'podjazd do nuty';

  @override
  String get edSlideOut => 'zjazd z nuty';

  @override
  String get edSlide => 'przejście między nutami';

  @override
  String get edMelisma => 'melizmat';

  @override
  String get edSteady => 'równa wysokość';

  @override
  String get edRamp => 'rampa';

  @override
  String get edOutside => 'spółgłoska, atak lub wybrzmienie';

  @override
  String get edNoPitch => 'bez wysokości';

  @override
  String get edGap => 'przerwa w samogłosce';

  @override
  String get edBorrowed => 'pożyczona wysokość';

  @override
  String edMelody(String name) {
    return 'melodia $name';
  }

  @override
  String edVoted(String n) {
    return 'nuty z głosowania: $n';
  }

  @override
  String get edPlay => 'Odtwórz';

  @override
  String edSpeed(String value) {
    return 'Prędkość $value';
  }

  @override
  String get edNextDoubt => 'Następne miejsce do sprawdzenia';

  @override
  String get edNoDoubts => 'W tej piosence nie ma nic do sprawdzenia.';

  @override
  String get edVoice => 'Głos';

  @override
  String get edNotes => 'Nuty';

  @override
  String get edMusic => 'Instrumenty';

  @override
  String get edDoubts => 'Do sprawdzenia';

  @override
  String get edRecognised => 'Rozpoznane';

  @override
  String get edVolume => 'Głośność głosu';

  @override
  String get edScale => 'Nuty gamy';

  @override
  String edScaleOf(String key) {
    return 'Gama $key';
  }

  @override
  String get edMajor => 'dur';

  @override
  String get edMinor => 'moll';

  @override
  String get edSyllable => 'Sylaba';

  @override
  String get edWordEnd => 'koniec słowa';

  @override
  String get edLineStart => 'zaczyna frazę';

  @override
  String get edNormal => 'Zwykła';

  @override
  String get edGolden => 'Złota';

  @override
  String get edFreestyle => 'Dowolna';

  @override
  String get edRap => 'Rap';

  @override
  String get edHear => 'Posłuchaj nuty';

  @override
  String get edSemitoneDown => '− półton';

  @override
  String get edSemitoneUp => '+ półton';

  @override
  String get edOctaveDown => '− oktawa';

  @override
  String get edOctaveUp => '+ oktawa';

  @override
  String get edOptions => 'Niepewna wysokość. Możliwości:';

  @override
  String get edOwn => 'Ta z programu';

  @override
  String edCheck(String why) {
    return 'Do sprawdzenia: $why.';
  }

  @override
  String get edGuessed => 'wysokość pożyczona z innej nuty';

  @override
  String get edPlacement => 'niepewne dopasowanie sylaby';

  @override
  String get edOctave => 'oktawa może być błędna';

  @override
  String get edUnsure => 'mało wyraźnej wysokości w tym miejscu';

  @override
  String edGroup(String n) {
    return 'Nuty w zaznaczeniu: $n. Kliknij jedną z nich prawym przyciskiem, aby skopiować jako maskę.';
  }

  @override
  String edMaskCopy(String n) {
    return 'Kopiuj jako maskę ($n)';
  }

  @override
  String edMaskCopied(String n) {
    return 'Nuty w masce: $n. Kliknij nutę docelową prawym przyciskiem, aby wkleić.';
  }

  @override
  String get edMaskPaste => 'Wklej maskę tutaj';

  @override
  String get edMaskPitches => 'Zastosuj wysokości';

  @override
  String get edMaskAll => 'Zastosuj wysokości i długości';

  @override
  String get edMaskKeep => 'Zachowaj oryginalne wysokości';

  @override
  String get edMaskFollow => 'Podążaj za wysokością celu';

  @override
  String get edMaskRemove => 'Usuń maskę';

  @override
  String edMaskApplied(String n) {
    return 'Maska zastosowana. Nuty: $n.';
  }

  @override
  String get edRestore => 'Przywróć oryginał programu';

  @override
  String get edTooShort => 'Ta nuta jest za krótka, aby ją podzielić.';

  @override
  String get edIsLast => 'To jest ostatnia nuta.';

  @override
  String get edIsFirst => 'To jest pierwsza nuta.';

  @override
  String get edNextPhrase =>
      'Następna nuta zaczyna inną frazę. Najpierw odznacz na niej „zaczyna frazę”.';

  @override
  String get edThisPhrase =>
      'Ta nuta zaczyna inną frazę. Najpierw odznacz na niej „zaczyna frazę”.';

  @override
  String get edNeedsOne => 'Piosenka potrzebuje co najmniej jednej nuty.';

  @override
  String get edNoRoom => 'Nie ma tu miejsca na nutę.';

  @override
  String get edSplit => 'podziel';

  @override
  String get edKeyPlay => 'odtwórz';

  @override
  String get edKeyPhrase => 'fraza';

  @override
  String get edKeyNote => 'nuta';

  @override
  String get edKeyPitch => 'wysokość';

  @override
  String get edKeyPrevious => 'połącz z poprzednią';

  @override
  String get edKeyNext => 'połącz z następną';

  @override
  String get edKeyDoubt => 'sprawdź';

  @override
  String get edKeyHear => 'posłuchaj';

  @override
  String get errCreateText => 'Brakuje danych piosenki';

  @override
  String get errCreateTextDo => 'Wpisz tytuł, wykonawcę i tekst.';

  @override
  String get errCreateAudio => 'Brakuje dźwięku';

  @override
  String get errCreateAudioDo =>
      'Wklej link YouTube albo wybierz plik dźwiękowy.';

  @override
  String get errNotAVideo => 'Nie rozpoznano linku';

  @override
  String get errNotAVideoDo => 'Użyj linku do filmu na YouTube.';

  @override
  String get errLanguage => 'Nie rozpoznano języka';

  @override
  String get errLanguageDo =>
      'Wybierz portugalski lub angielski i spróbuj ponownie.';

  @override
  String get errNoNotes => 'Nie znaleziono żadnej nuty';

  @override
  String get errNoNotesDo =>
      'Sprawdź, czy tekst pasuje do tego nagrania i czy słychać w nim śpiew.';

  @override
  String get errBadNotes => 'Nut nie można tak zapisać';

  @override
  String errBadNotesDo(String detail) {
    return 'Cofnij ostatnią zmianę i spróbuj ponownie. ($detail)';
  }

  @override
  String get errSongBusy => 'Program pracuje już nad piosenką';

  @override
  String get errSongBusyDo =>
      'Poczekaj, aż skończy, albo zatrzymaj, i spróbuj ponownie.';

  @override
  String get errAnalysis => 'Analiza się nie powiodła';

  @override
  String errAnalysisDo(String detail) {
    return 'Spróbuj ponownie. ($detail)';
  }

  @override
  String get critOrder =>
      'Kolejność tekstu\nhear_level|Minimalna głośność głosu|x typowa|Poniżej to cisza, do cięcia nagrania na fragmenty\nhear_pause|Pauza, która dzieli fragmenty|s|\nhear_min|Najkrótszy fragment|s|Krótsze fragmenty głosu są pomijane\nhear_join|Łącz bliskie fragmenty|s|Gdy dzieli je mniej, stają się jednym\nhear_max|Najdłuższy fragment|s|Transkrypcja słucha do 30 s naraz\nhear_cut|Gdzie ciąć długi fragment||W najcichszym miejscu po tej części maksimum\nhear_pad|Margines wokół fragmentu|s|\norder_jump|Koszt wyjścia z kolejności|słowa|Przeskoku do innego wiersza zamiast trzymania się tekstu\norder_extra|Koszt usłyszanego słowa spoza tekstu|słowa|\norder_miss|Koszt nieusłyszanego słowa z tekstu|słowa|\norder_unlike|Surowość porównywania słów||Więcej = surowiej';

  @override
  String get critSyllables =>
      'Sylaby\nsyl_moby|Angielski: słownik Moby||Dzieli jak słownik wymowy (a-lone)\nsyl_plural|Angielski: liczba mnoga przez Moby||Słowo, które istnieje tylko bez końcowego s, dzieli się jak podstawa (a-toms)\nsyl_cmu|Angielski: liczba sylab z CMUdict||Poprawia podział według wymowy (wan-ted)\nsyl_suffix|Angielski: łącz końcowe es, ed, e||Ostatni kawałek bez dźwięku samogłoski łączy się z poprzednią sylabą\nsyl_left|Minimum na początku słowa|litery|Przy dzieleniu słów\nsyl_right|Minimum na końcu słowa|litery|Przy dzieleniu słów';

  @override
  String get critAlign =>
      'Dopasowanie\nalign_filler|Koszt głosu spoza tekstu||Więcej = mniej chętnie zostawia głos bez tekstu (okrzyki, chór)\nalign_loud|Głośność do normalizacji|x szczyt|\nalign_chunk|Dźwięk słuchany naraz|s|Więcej zużywa więcej pamięci karty graficznej\nalign_pad|Zapas po każdej stronie|s|';

  @override
  String get critPitch =>
      'Głośność i detektory\nvoice_level|Minimalna głośność głosu|x typowa|Poniżej to cisza\nlevel_window|Okno głośności|próbki|Przy 16 kHz\nlevel_typical|Typowa głośność (percentyl)|%|\nyin_threshold|Próg YIN||Drugi detektor. Więcej = większe pokrycie i więcej błędów oktawy\nyin_window|Okno YIN|próbki|Przy 16 kHz';

  @override
  String get critEdges =>
      'Początek i koniec\nonset|Przyspiesz nutę|s|Ujemne przyspiesza: sieć zaznacza tekst nieco po wejściu głosu\ncoda_keep|Śpiewana końcowa spółgłoska się liczy||Śpiewane m, n, l wchodzą do wysokości\ncoda_tone|Ton po końcowej spółgłosce||Minimalna część z pewnym tonem\ncoda_min|Najkrótsza samogłoska przed końcową spółgłoską|s|\nquiet_len|Cisza, która zamyka nutę|s|\nquiet_rel|Cisza względna|x szczyt|Głośność poniżej tej części szczytu sylaby to też cisza\nquiet_after|Najkrótsza samogłoska przed ciszą|s|\ndip_db|Cichszy powrót po dołku|dB|Głos wracający o tyle ciszej to głos w tle. 0 = wyłączone\ndip_rel|Dno dołka|x szczyt|\ndip_window|Okno po dołku|s|';

  @override
  String get critHeight =>
      'Wysokość\nconf|Minimalna pewność detektora||Tylko tak pewne punkty liczą się do wysokości\nsmooth|Wygładzanie krzywej|ramki|Mediana, w ramkach po 10 ms\nattack|Pomijany atak|s|Początek samogłoski, który nie wchodzi do wysokości\nattack_min|Najkrótsza samogłoska, by pominąć atak|s|\nmin_voiced|Minimalny ton w sylabie|s|Przy mniejszej ilości tonu zostaje bez wysokości\nquantile|Kwantyl wysokości||Wysokość nuty to ten kwantyl punktów (0,5 = mediana)\nsnap|Preferencja gamy piosenki|półton|Koszt nuty spoza gamy. 0 = bez preferencji\nfuse|Łączenie detektorów||Nasza nuta, ta z SwiftF0 i ta z YIN konkurują o każdy kawałek';

  @override
  String get critSplit =>
      'Dzielenie i łączenie\nsplit_cost|Koszt dodatkowej nuty||Więcej = mniej podziałów\nmin_piece|Najmniejsza długość kawałka|s|\nmin_diff|Najmniejsza różnica między kawałkami|półton|Sąsiedzi bliżsi niż to stają się jednym\nflat|Największe wahanie równej wysokości|półton|Co waha się bardziej, jest rampą i łączy się z sąsiadem\nmax_join|Skok, który nigdy się nie łączy|półton|';

  @override
  String get critVibrato =>
      'Vibrato\nvibrato|Rozpoznawaj vibrato||Szybkie wahanie wokół średniej staje się średnią\nvib_min_hz|Najmniejsza częstotliwość|Hz|\nvib_max_hz|Największa częstotliwość|Hz|\nvib_window|Okno analizy|s|\nvib_cycles|Minimalna liczba wahań|cykle|\nvib_share|Część wahania w paśmie||Część energii między tymi dwiema częstotliwościami\nvib_min|Najmniejsza amplituda|półton|Poniżej to szum detektora\nvib_max|Największa amplituda|półton|Powyżej to tryl albo zmiana nuty';

  @override
  String get critRepeats =>
      'Powtórzone wiersze\nrep_vote|Głosowanie między wierszami o tej samej melodii||Większość poprawia nutę, która odstaje\nrep_match|Jednakowy kontur||Część na tej samej nucie, by dwa wiersze były bliźniacze\nrep_cover|Kontur z nutą w obu||Minimalna część czasu\nrep_len|Podobne długości||Minimalny stosunek długości obu wierszy\nrep_votes|Minimum głosów||Licząc sam wiersz';

  @override
  String get critSlides =>
      'Przejścia i melizmat\nslide_end|Pomijaj zjazd||Głos, który opada lub rośnie na końcu nuty, nie wchodzi do wysokości\nslide_rate|Najmniejsza prędkość przejścia|półtony/s|\nslide_min|Najmniejsza wielkość przejścia|półton|\nslide_max|Najdłuższe przejście|s|\nslide_edge|Brzeg nuty|s|Przejście bliżej końca niż to jest podjazdem lub zjazdem\nmel_len|Melizmat: najkrótszy czas|s|Widać go tylko w edytorze; nie zmienia nut\nmel_range|Melizmat: najmniejszy zakres wysokości|półtony|';

  @override
  String get critFill =>
      'Bez wysokości\nfill_second|Używaj drugiego detektora (YIN)||\nfill_conf|Minimalna pewność YIN||\nfill_level|Minimalna głośność dla YIN|x minimum|Część minimalnej głośności głosu\nfill_min|Minimalny ton YIN w sylabie|s|\nfill_spread|Największy rozrzut YIN|półton|Między kwartylami wysokości\nfill_repeat|Kopiuj z innego powtórzenia wiersza||Przed kopiowaniem od sąsiadów';

  @override
  String get critOctave =>
      'Oktawa\noct_pair|Podobni sąsiedzi|półton|Obie muszą być bliżej siebie niż to\noct_tol|Tolerancja po zmianie oktawy|półton|\noct_far|Odległość, przy której oktawa jest podejrzana|półton|';

  @override
  String get critFile =>
      'Plik\nbpm|BPM pliku||Rozdzielczość czasu: każde uderzenie trwa 15/BPM s (400 = 37,5 ms)';

  @override
  String get critReview =>
      'Miejsca do sprawdzenia\nrev_conf|Mało tonu w sylabie||Pewność poniżej tego staje się miejscem do sprawdzenia\nrev_align|Niepewne dopasowanie||Pewność dopasowania poniżej tego staje się miejscem do sprawdzenia\nrev_bonus|Zapas dla pewności dopasowania||Dodawany do niej przy obliczaniu pewności\nrev_apart|Różnica od innego powtórzenia|półton|Daje możliwości tylko, gdy nuta różni się bardziej niż to\nrev_min|Najkrótsza sylaba z możliwościami|s|\nrev_low|Niska możliwość (percentyl)|%|\nrev_high|Wysoka możliwość (percentyl)|%|\nrev_points|Minimum punktów dla możliwości|ramki|';

  @override
  String get edKeyDelete => 'usuń';

  @override
  String get edKeyUndo => 'cofnij';

  @override
  String get edKeyRedo => 'ponów';
}
