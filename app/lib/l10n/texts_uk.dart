// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class TextsUk extends Texts {
  TextsUk([String locale = 'uk']) : super(locale);

  @override
  String get sectionLibrary => 'Пісні';

  @override
  String get sectionRecordings => 'Записи';

  @override
  String get sectionScores => 'Бали';

  @override
  String get sectionSettings => 'Налаштування';

  @override
  String get currentSinger => 'Поточний користувач';

  @override
  String removedOld(String count) {
    return 'Щоб вкластися в ліміт, я видалив найстаріші записи: $count.';
  }

  @override
  String get sessionSaved => 'Сесію збережено.';

  @override
  String get space => 'Пробіл';

  @override
  String get keyChoose => 'вибрати';

  @override
  String get keySinger => 'користувач';

  @override
  String get keyListen => 'слухати';

  @override
  String get keyListenRecording => 'послухати запис';

  @override
  String get keyDelete => 'видалити';

  @override
  String get keyRemove => 'прибрати';

  @override
  String get keyBack => 'назад';

  @override
  String get keyRecords => 'рекорди';

  @override
  String get keyHistory => 'історія';

  @override
  String get keyPause => 'пауза';

  @override
  String get keyLine => 'рядок';

  @override
  String get keyYourVoice => 'твій голос';

  @override
  String get keyMusic => 'музика';

  @override
  String get keyOriginal => 'оригінальний голос';

  @override
  String get keyEffects => 'ефекти';

  @override
  String get keyAdjust => 'налаштувати';

  @override
  String get keyExport => 'експорт';

  @override
  String get keyCategory => 'категорія';

  @override
  String get keyCategories => 'категорії';

  @override
  String get keySetting => 'параметр';

  @override
  String get keySettings => 'налаштування';

  @override
  String get keyCalibrate => 'калібрувати';

  @override
  String get keyNextField => 'наступне поле';

  @override
  String get keyRecord => 'записувати';

  @override
  String get keyContinue => 'продовжити';

  @override
  String get keySing => 'співати';

  @override
  String get keyTone => 'тональність';

  @override
  String get keySpeed => 'темп';

  @override
  String get keyChangeSong => 'змінити пісню';

  @override
  String get keyOpen => 'відкрити';

  @override
  String get keySearch => 'шукати';

  @override
  String get keySave => 'зберегти';

  @override
  String get keySaveOff => 'зберегти поза таблицею';

  @override
  String get keyDiscard => 'відкинути';

  @override
  String get keySingAgain => 'заспівати знову';

  @override
  String get keyToLibrary => 'назад до пісень';

  @override
  String get keySaveAndBack => 'зберегти й повернутися';

  @override
  String get keyLouder => 'гучніше';

  @override
  String get keyStop => 'зупинити';

  @override
  String get keyChooseSinger => 'вибрати користувача';

  @override
  String get keyNewSinger => 'новий користувач';

  @override
  String get music => 'Музика';

  @override
  String get originalVoice => 'Оригінальний голос';

  @override
  String get yourVoice => 'Твій голос';

  @override
  String get muted => 'без звуку';

  @override
  String get pause => 'Пауза';

  @override
  String get goOn => 'Продовжити';

  @override
  String get cancel => 'Скасувати';

  @override
  String get back => 'Назад';

  @override
  String get close => 'Закрити';

  @override
  String get tryAgain => 'Спробувати знову';

  @override
  String get delete => 'Видалити';

  @override
  String get remove => 'Прибрати';

  @override
  String get change => 'Змінити';

  @override
  String get choose => 'Вибрати';

  @override
  String get start => 'Почати';

  @override
  String get repeat => 'Повторити';

  @override
  String get everyone => 'Усі';

  @override
  String singerPicked(String name, String count) {
    return 'Користувач: $name ($count)';
  }

  @override
  String get singerSearch => 'Знайти користувача';

  @override
  String get singerNotFound => 'Немає користувача з таким іменем';

  @override
  String get singersAway => 'Більше немає в розділі «Користувачі»';

  @override
  String get keySingerList => 'список користувачів';

  @override
  String get noSinger => 'Без користувача';

  @override
  String toneShort(String tone) {
    return 'тональність $tone';
  }

  @override
  String get audioIsBack => 'Звук повернувся. Натисни Пробіл, щоб продовжити.';

  @override
  String get micLevel => 'Рівень мікрофона';

  @override
  String get step1 => 'Хто співає';

  @override
  String get step2 => 'Пісня';

  @override
  String get step3 => 'Перед співом';

  @override
  String get errUnknown => 'Щось пішло не так';

  @override
  String get errNoMic => 'Мікрофон не знайдено';

  @override
  String get errNoMicDo => 'Підключи мікрофон і спробуй знову.';

  @override
  String get errNoOutput => 'Аудіовихід не знайдено';

  @override
  String get errNoOutputDo => 'Підключи навушники або колонки і спробуй знову.';

  @override
  String get errAudio => 'Мікрофон або аудіовихід не відкрився';

  @override
  String errAudioDo(String detail) {
    return 'Закрий інші програми, які можуть використовувати звук, і спробуй знову. ($detail)';
  }

  @override
  String get errSong => 'Не вдалося прочитати файл цієї пісні';

  @override
  String get errSongDo =>
      'Її .txt не відкривається або не у форматі UltraStar.';

  @override
  String errSongLine(String line) {
    return 'У рядку $line її .txt є помилка.';
  }

  @override
  String get errMusicMissing => 'Звуку цієї пісні немає в папці';

  @override
  String get errMusicMissingDo =>
      '.txt вказує на файл, якого немає поруч із ним.';

  @override
  String get errMusic => 'Не вдалося відкрити звук цієї пісні';

  @override
  String errMusicDo(String detail) {
    return 'Файл може бути пошкоджений або в невідомому форматі. ($detail)';
  }

  @override
  String get errName => 'Немає імені';

  @override
  String get errNameDo => 'Введіть ім’я користувача.';

  @override
  String get errNewer => 'Твої дані з новішої версії';

  @override
  String get errNewerDo => 'Онови Kara-o-que?, щоб відкрити їх.';

  @override
  String get errStorage => 'Не вдалося зберегти або прочитати дані';

  @override
  String errStorageDo(String detail) {
    return 'Перевір вільне місце на диску. ($detail)';
  }

  @override
  String get errTool => 'Для зміни тональності потрібен UVR';

  @override
  String get errToolDo =>
      'Встанови Ultimate Vocal Remover на цей комп\'ютер або співай в оригінальній тональності.';

  @override
  String get errTone => 'Не вдалося змінити тональність';

  @override
  String errToneDo(String detail) {
    return 'Співай в оригінальній тональності або спробуй знову. ($detail)';
  }

  @override
  String get errCancelled => 'Скасовано';

  @override
  String get errCancelledDo => 'Нічого не змінилося.';

  @override
  String get errVoice => 'Немає файлу запису';

  @override
  String get errVoiceDo =>
      'Записаного голосу більше немає в папці. Бали залишаються в історії.';

  @override
  String get errExport => 'Не вдалося експортувати';

  @override
  String errExportDo(String detail) {
    return 'Перевір вільне місце й папку експорту. ($detail)';
  }

  @override
  String get errNotHeard => 'Мікрофон не почув звуків';

  @override
  String get errNotHeardDo =>
      'Приклади навушник до мікрофона, зроби гучніше і спробуй знову.';

  @override
  String get songRecord => 'Рекорд пісні';

  @override
  String get goldenNotes => 'Золоті ноти';

  @override
  String get openingSong => 'Відкриваю пісню…';

  @override
  String get recordMyVoice => 'Записувати мій голос';

  @override
  String recordLimit(String mb, String count) {
    return 'Ліміт $mb МБ: під час збереження я видаляю найстаріші записи ($count).';
  }

  @override
  String get recordHint =>
      'Зберігає твій голос без музики, щоб послухати потім.';

  @override
  String get volumes => 'ГУЧНІСТЬ';

  @override
  String get guideHint => 'Тиха підказка на тлі';

  @override
  String get noVocal => 'У цієї пісні немає відокремленого голосу';

  @override
  String get deviceFallback =>
      'Пристрій із налаштувань не підключено; використовую пристрій Windows за замовчуванням.';

  @override
  String get changeSong => 'Змінити пісню';

  @override
  String get sing => 'Співати';

  @override
  String get tone => 'Тональність';

  @override
  String get toneOriginal => 'Оригінал';

  @override
  String toneValue(String tone) {
    return '$tone півтона';
  }

  @override
  String toneValueOne(String tone) {
    return '$tone півтон';
  }

  @override
  String get toneHint =>
      'Нижче або вище; не в оригіналі бали лишаються тільки в історії';

  @override
  String get toneSlow =>
      'Уперше в цій тональності підготовка триває близько хвилини';

  @override
  String get toneNoTool => 'Потрібен встановлений Ultimate Vocal Remover';

  @override
  String preparingTone(String tone) {
    return 'Готую пісню в тональності $tone…';
  }

  @override
  String get speed => 'Темп';

  @override
  String get speedOriginal => 'Оригінал';

  @override
  String speedValue(String percent) {
    return '$percent%';
  }

  @override
  String get speedHint =>
      'Повільніше або швидше; не в оригіналі бали лишаються тільки в історії';

  @override
  String get speedSlow =>
      'Уперше в цьому темпі підготовка триває близько хвилини';

  @override
  String speedShort(String percent) {
    return 'темп $percent%';
  }

  @override
  String preparingSpeed(String percent) {
    return 'Готую пісню в темпі $percent%…';
  }

  @override
  String preparingBoth(String tone, String percent) {
    return 'Готую пісню в тональності $tone і темпі $percent%…';
  }

  @override
  String get changedOffBoard =>
      'Тональність або темп змінено: лише в історії, поза таблицею';

  @override
  String get filterAll => 'Усі';

  @override
  String get filterReady => 'Готові';

  @override
  String get filterDuets => 'Дуети';

  @override
  String get filterNever => 'Не співані';

  @override
  String get filterRecord => 'З рекордом';

  @override
  String get songBroken =>
      'У .txt цієї пісні помилка, і вона не відкривається.';

  @override
  String get songNoAudio => 'Звуку цієї пісні немає в її папці.';

  @override
  String get searchingSongs => 'Шукаю пісні…';

  @override
  String get searchHint => 'Пошук за назвою, виконавцем або текстом (Ctrl+F)';

  @override
  String get noSongs => 'Пісень поки немає';

  @override
  String noSongsDetail(String folders) {
    return 'Поклади пісні UltraStar (.txt і звук) у:\n$folders';
  }

  @override
  String get searchAgain => 'Шукати знову';

  @override
  String get nothingFound => 'Пісень не знайдено';

  @override
  String get colSong => 'ПІСНЯ';

  @override
  String get colLength => 'ЧАС';

  @override
  String get colRecord => 'РЕКОРД';

  @override
  String get colState => 'СТАН';

  @override
  String get stateReady => 'Готова';

  @override
  String get stateNoSplit => 'Без окремого голосу';

  @override
  String get stateNoAudio => 'Без звуку';

  @override
  String get stateBroken => 'Помилка в .txt';

  @override
  String duetBy(String artist) {
    return '$artist · дует';
  }

  @override
  String get incompleteSong => 'Пісня не повністю';

  @override
  String jumped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ти пропускав $n рази',
      many: 'Ти пропускав $n разів',
      few: 'Ти пропускав $n рази',
      one: 'Ти пропустив уривок',
    );
    return '$_temp0';
  }

  @override
  String get practice => 'Тренування';

  @override
  String newRecord(String name) {
    return 'Новий рекорд: $name';
  }

  @override
  String get completeSong => 'Уся пісня';

  @override
  String aboveRecord(String difference, String best) {
    return '+$difference до попереднього рекорду ($best)';
  }

  @override
  String belowRecord(String difference, String best) {
    return '$difference до твого рекорду ($best)';
  }

  @override
  String get notesInTune => 'Чисті ноти';

  @override
  String get golden => 'Золоті';

  @override
  String get partSung => 'Заспівана частина';

  @override
  String get toLibrary => 'Назад до пісень';

  @override
  String get saveOn => 'Зберегти в таблицю';

  @override
  String get save => 'Зберегти';

  @override
  String get saveOff => 'Зберегти поза таблицею';

  @override
  String get discard => 'Відкинути';

  @override
  String get singAgain => 'Заспівати знову';

  @override
  String get saving => 'Збереження…';

  @override
  String get savedBoth => 'Бали й запис збережено.';

  @override
  String get savedScore => 'Бали збережено.';

  @override
  String get saveBothHint => 'Збереження залишає бали й запис твого голосу.';

  @override
  String get saveScoreHint =>
      'Цього разу запис не вівся; збереження залишить бали.';

  @override
  String get none => 'Немає';

  @override
  String ofTotal(String part, String total) {
    return '$part з $total';
  }

  @override
  String get noGolden => 'У цій пісні їх немає';

  @override
  String ofYourPoints(String points) {
    return '$points твоїх балів';
  }

  @override
  String get averageTuning => 'Середня точність';

  @override
  String get noNoteInTune => 'Жодної чистої ноти';

  @override
  String get wellCentered => 'Точно в центрі';

  @override
  String get nearCenter => 'Близько до центру';

  @override
  String get onTheEdge => 'На краю нот';

  @override
  String get bestLine => 'Найкращий рядок';

  @override
  String get noneYet => 'Поки немає';

  @override
  String get length => 'Тривалість';

  @override
  String get wholeSong => 'Уся пісня';

  @override
  String get stoppedEarly => 'Зупинено до кінця';

  @override
  String get songScores => 'БАЛИ ЦІЄЇ ПІСНІ';

  @override
  String get nobodyYet => 'Ніхто ще не заспівав цю пісню повністю.';

  @override
  String get pointsCaps => 'БАЛИ';

  @override
  String get recordingNow => 'запис';

  @override
  String get recordingFailed => 'запис не вдався';

  @override
  String goldenCount(String hit, String total) {
    return 'Золоті $hit / $total';
  }

  @override
  String get perfect => 'Ідеально!';

  @override
  String get great => 'Чудово!';

  @override
  String get good => 'Добре!';

  @override
  String get almost => 'Майже!';

  @override
  String get enterShowsResult => 'Enter показує результат';

  @override
  String get audioOff => 'Звук відключився';

  @override
  String get paused => 'Пауза';

  @override
  String get audioOffDetail =>
      'Мікрофон або аудіовихід відключився. Підключи знову: пісня продовжиться з початку рядка.';

  @override
  String get stopDetail =>
      'Пісня, зупинена посередині, залишається в історії, але не рахується як рекорд.';

  @override
  String get nothingSung => 'Ти ще нічого не заспівав.';

  @override
  String get discardAndLeave => 'Відкинути й вийти';

  @override
  String get leave => 'Вийти';

  @override
  String get saveAndLeave => 'Зберегти й вийти';

  @override
  String get restart => 'Почати знову';

  @override
  String get whoSings => 'Хто співає?';

  @override
  String toSing(String title, String artist) {
    return 'Щоб заспівати $title, $artist.';
  }

  @override
  String sessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n сесії',
      many: '$n сесій',
      few: '$n сесії',
      one: '1 сесія',
      zero: 'Ще не співав',
    );
    return '$_temp0';
  }

  @override
  String sessionsAndRecord(String sessions, String record) {
    return '$sessions · рекорд $record';
  }

  @override
  String get newSinger => 'Новий користувач';

  @override
  String get newUserAccount =>
      'Кожен співає зі своїм обліковим записом: результати зберігаються в ньому й можуть потрапити до світового рейтингу. Там видно лише ім’я користувача, ніколи email.';

  @override
  String get newUserMany =>
      'На відміну від більшості програм, тут кілька людей можуть залишатися в системі одночасно, кожен у своєму обліковому записі. Кожен входить один раз; потім перед співом досить вибрати свою картку, нікого не виводячи з системи.';

  @override
  String get guest => 'Гість';

  @override
  String get guestHint => 'Без облікового запису · лише в історії';

  @override
  String get guestOffBoard =>
      'Гість: результат залишається лише в історії, поза будь-яким рейтингом';

  @override
  String get country => 'Країна';

  @override
  String get countryHint =>
      'Прапор з’являється біля вашого імені у світовому рейтингу';

  @override
  String get countrySearch => 'Знайти країну';

  @override
  String get countryNone => 'Без країни';

  @override
  String accountTitle(String name) {
    return 'Обліковий запис $name';
  }

  @override
  String get accountHint =>
      'Ім’я користувача, email, пароль, країна або видалення облікового запису';

  @override
  String get accountEdit => 'Змінити обліковий запис';

  @override
  String get accountUsername => 'Змінити ім’я користувача';

  @override
  String accountUsernameDone(String name) {
    return 'Тепер ви $name у світовому рейтингу, і в старих результатах теж.';
  }

  @override
  String get accountEmail => 'Змінити email';

  @override
  String accountEmailIntro(String email) {
    return 'Зараз: $email. Ми надішлемо посилання на новий email (і ще одне на поточний); зміна набуде чинності лише після підтвердження.';
  }

  @override
  String get accountNewEmail => 'Новий email';

  @override
  String get accountEmailSend => 'Надіслати посилання';

  @override
  String accountEmailSent(String email) {
    return 'Посилання надіслано на $email. Доки ви не підтвердите, обліковий запис лишається на поточному email.';
  }

  @override
  String get accountPassword => 'Змінити пароль';

  @override
  String get accountCurrentPassword => 'Поточний пароль';

  @override
  String get accountNewPassword => 'Новий пароль';

  @override
  String get accountPasswordDone => 'Пароль змінено.';

  @override
  String get accountSamePassword => 'Новий пароль такий самий, як поточний.';

  @override
  String get accountDelete => 'Видалити обліковий запис';

  @override
  String get accountDeleteHint =>
      'Видаляє обліковий запис і всі ваші результати зі світового рейтингу. Скасувати не можна';

  @override
  String get accountDeleteGo => 'Видалити';

  @override
  String accountDeleteAsk(String name) {
    return 'Видалити обліковий запис $name?';
  }

  @override
  String get accountDeleteDetail =>
      'Обліковий запис, ім’я користувача й усі результати й записи голосу, надіслані до світового рейтингу, видаляються назавжди. На цьому комп’ютері користувач залишається, з історією та записами, але без облікового запису.';

  @override
  String get accountDeletePassword => 'Введіть пароль для підтвердження.';

  @override
  String get accountDeleted =>
      'Обліковий запис видалено. Користувач залишається на цьому комп’ютері, без облікового запису.';

  @override
  String get forgotPassword => 'Забули пароль';

  @override
  String get forgotIntro =>
      'Введіть email облікового запису. Ми надішлемо код, щоб ви задали новий пароль просто тут.';

  @override
  String get forgotSend => 'Надіслати код';

  @override
  String forgotSent(String email) {
    return 'Якщо $email має обліковий запис, код прийде за хвилину (перевірте й спам). Введіть код і новий пароль.';
  }

  @override
  String get forgotCode => 'Код із листа';

  @override
  String get forgotResend => 'Надіслати ще раз';

  @override
  String get forgotWrongCode =>
      'Неправильний або прострочений код. Перевірте його або попросіть новий.';

  @override
  String get forgotDone => 'Пароль змінено. Увійдіть із новим паролем.';

  @override
  String get support => 'Підтримати проєкт';

  @override
  String get supportHint =>
      'Kara-o-que? безкоштовна. Якщо хочете допомогти, відкриється сторінка Ko-fi у браузері';

  @override
  String get name => 'Ім\'я';

  @override
  String get register => 'Додати';

  @override
  String get noRecordings => 'Записів поки немає';

  @override
  String get noRecordingsDetail =>
      'Увімкни «Записувати мій голос» перед співом.';

  @override
  String get deleteRecording => 'Видалити запис?';

  @override
  String deleteRecordingDetail(String title, String when) {
    return '$title, $when. Файл зникне назавжди; бали залишаться в історії.';
  }

  @override
  String sungFor(String time) {
    return 'Заспівано $time';
  }

  @override
  String get lostSong => 'Пісні немає';

  @override
  String get lostTip =>
      'Цієї пісні більше немає на комп’ютері. Відкрийте запис, щоб повернути пісню або послухати лише голос.';

  @override
  String get lostUnknown =>
      'Програма не знає, з якої версії на USDB ця пісня, тому не може її завантажити. Можна послухати лише голос.';

  @override
  String get cantOpen => 'Не відкривається';

  @override
  String get openingRecording => 'Відкриваю запис…';

  @override
  String get escGoesBack => 'Esc повертає до списку';

  @override
  String get effectsOn => 'Ефекти увімкнено';

  @override
  String get effectsOff => 'Ефекти вимкнено';

  @override
  String gainNow(String db) {
    return 'Гучність записаного голосу: $db дБ';
  }

  @override
  String songGainNow(String db) {
    return 'Лише ця пісня: $db дБ';
  }

  @override
  String get outputLost =>
      'Аудіовихід відключився. Підключи його знову, щоб продовжити.';

  @override
  String get musicChanged =>
      'Звук пісні змінився після запису: голос може бути зміщений.';

  @override
  String get voiceEffects => 'Ефекти голосу';

  @override
  String get voiceEffectsHint =>
      'Діють під час прослуховування й експорту. Записаний файл не змінюється.';

  @override
  String get voiceGain => 'Гучність записаного голосу';

  @override
  String get voiceGainHint => 'Для всіх записів';

  @override
  String get songGain => 'Гучність лише для цієї пісні';

  @override
  String get songGainHint =>
      'Додається до загальної гучності, для цього користувача';

  @override
  String get reverb => 'Реверберація';

  @override
  String get reverbHint => 'Луна приміщення';

  @override
  String get room => 'Приміщення';

  @override
  String get roomSmall => 'Маленька кімната';

  @override
  String get roomStage => 'Сцена';

  @override
  String get roomChurch => 'Церква';

  @override
  String get compression => 'Компресія';

  @override
  String get compressionHint => 'Зближує тихі й гучні місця';

  @override
  String get low => 'Низькі';

  @override
  String get mid => 'Середні';

  @override
  String get high => 'Високі';

  @override
  String get lowCut => 'Зрізати низький гул';

  @override
  String get lowCutHint => 'Прибирає удари й вібрації мікрофона';

  @override
  String get export => 'Експорт';

  @override
  String get exported => 'Експортовано';

  @override
  String get exportWhat => 'Що експортувати';

  @override
  String get exportFormat => 'Формат';

  @override
  String get voiceAndMusic => 'Голос і музика';

  @override
  String get voiceOnly => 'Лише голос';

  @override
  String get fileVoiceAndMusic => 'голос і музика';

  @override
  String get fileVoiceOnly => 'лише голос';

  @override
  String get exportHint =>
      'Виходить так, як звучить зараз, з поточною гучністю й ефектами.';

  @override
  String get video => 'Відео';

  @override
  String get fileVideo => 'відео';

  @override
  String get videoFps => 'Кадрів за секунду';

  @override
  String get videoFpsHint =>
      '30: файл менший і готовий раніше; 60: рух плавніший';

  @override
  String get videoHint =>
      'Крива, текст і бали, з поточною гучністю й ефектами. Триває кілька хвилин.';

  @override
  String get errVideoTool => 'Для експорту відео потрібен UVR';

  @override
  String get errVideoToolDo =>
      'Програма, що створює MP4, входить до Ultimate Vocal Remover. Встанови UVR 6 на цей комп’ютер.';

  @override
  String timeLeft(String time) {
    return 'залишилося $time';
  }

  @override
  String get showInFolder => 'Показати в папці';

  @override
  String get records => 'Рекорди';

  @override
  String get history => 'Історія';

  @override
  String get noRecords => 'Рекордів поки немає';

  @override
  String get noRecordsDetail =>
      'Заспівай пісню повністю, щоб потрапити до таблиці.';

  @override
  String get noSessions => 'Сесій поки немає';

  @override
  String get noSessionsDetail =>
      'Щоразу, коли ти співаєш і зберігаєш, це з\'являється тут.';

  @override
  String get recordingWasDeleted => 'Запис цієї сесії видалено.';

  @override
  String get sessionNotRecorded => 'Цю сесію не записували.';

  @override
  String get incomplete => 'Не повністю';

  @override
  String get offScores => 'Поза таблицею';

  @override
  String get oldCount => 'Старий підрахунок';

  @override
  String get hasRecording => 'Є запис';

  @override
  String get catAudio => 'Звук';

  @override
  String get catMicrophone => 'Мікрофон і розпізнавання';

  @override
  String get catVoice => 'Голос і ефекти';

  @override
  String get catVolumes => 'Початкова гучність';

  @override
  String get catRecordings => 'Записи';

  @override
  String get catSongs => 'Пісні й розділення';

  @override
  String get catLook => 'Вигляд і мова';

  @override
  String get catSingers => 'Користувачі';

  @override
  String get noSingers => 'Користувачів поки немає';

  @override
  String get microphone => 'Мікрофон';

  @override
  String get output => 'Аудіовихід';

  @override
  String get systemDefault => 'За замовчуванням у Windows';

  @override
  String get deviceOff =>
      'Зараз не підключено; використовую пристрій Windows за замовчуванням';

  @override
  String get delay => 'Компенсація затримки';

  @override
  String get delayHint =>
      'Час від виходу звуку до повернення твого голосу. Виміряй його через «Калібрувати звук».';

  @override
  String delayMeasured(String when) {
    return 'Виміряно $when';
  }

  @override
  String get calibrate => 'Калібрувати звук';

  @override
  String get calibrateHint => 'Вимірює затримку з навушником біля мікрофона';

  @override
  String get calibrateSteps =>
      'Приклади один бік навушників до мікрофона й залиш гучність Windows на звичайному рівні. Я гратиму короткі звуки 14 секунд. Зберігай тишу.';

  @override
  String get calibrating => 'Вимірюю. Зберігай тишу й не рухай навушники.';

  @override
  String calibrated(String heard, String played) {
    return 'Мікрофон почув $heard з $played звуків, і затримка була стабільною.';
  }

  @override
  String calibrationShaky(String heard, String played) {
    return 'Мікрофон почув $heard з $played звуків, але затримка змінювалася. Приклади навушники ближче й повтори.';
  }

  @override
  String get useThis => 'Використати це значення';

  @override
  String get sameVolume => 'Однакова гучність для всіх пісень';

  @override
  String get sameVolumeHint => 'Вирівнює пісні, записані гучніше чи тихіше';

  @override
  String get micHeard => 'Чую твій голос';

  @override
  String get micQuiet => 'Нижче мінімальної гучності: вважається тишею';

  @override
  String get sensitivity => 'Чутливість мікрофона';

  @override
  String get sensitivityHint =>
      'Мінімальна гучність, щоб вважатися голосом. Нижче — чує тихіші звуки.';

  @override
  String get anyOctave => 'Приймати будь-яку октаву';

  @override
  String get anyOctaveHint => 'Та сама нота нижче чи вище теж зараховується';

  @override
  String get whenSinging => 'ПІД ЧАС СПІВУ';

  @override
  String get whenListening => 'ПІД ЧАС ПРОСЛУХОВУВАННЯ ЗАПИСІВ';

  @override
  String get recordByDefault => 'Починати з увімкненим записом';

  @override
  String get recordByDefaultHint => 'Можна змінити перед кожною піснею';

  @override
  String get spaceLimit => 'Місце для записів';

  @override
  String spaceLimitHint(String mb) {
    return 'Зайнято $mb МБ. Після перевищення ліміту видаляються найстаріші.';
  }

  @override
  String get recordingsFolder => 'Папка записів';

  @override
  String get exportFolder => 'Папка експорту';

  @override
  String get songFolders => 'Папка пісень';

  @override
  String get songFolder => 'Папка пісень';

  @override
  String get addFolder => 'Додати папку';

  @override
  String get addFolderHint =>
      'Папка з піснями UltraStar; вкладені папки теж враховуються';

  @override
  String get lastFolder => 'Потрібна хоча б одна папка з піснями.';

  @override
  String get removeFolder => 'Прибрати цю папку зі списку?';

  @override
  String removeFolderDetail(String path) {
    return '$path\nЗ диска нічого не видаляється.';
  }

  @override
  String get uvrMissing => 'Відокремлює голос від музики й змінює тональність';

  @override
  String get installed => 'Встановлено';

  @override
  String get notInstalled => 'Не встановлено';

  @override
  String get language => 'Мова';

  @override
  String get systemLanguage => 'Як у Windows';

  @override
  String get fullScreen => 'Повний екран';

  @override
  String get fullScreenHint => 'F11 перемикає на будь-якому екрані';

  @override
  String get version => 'Версія';

  @override
  String removeSinger(String name) {
    return 'Вийти й прибрати $name зі списку?';
  }

  @override
  String get removeSingerDetail =>
      'Бали й записи зберігаються. Додавши те саме ім\'я, все повернеш.';

  @override
  String get removeAccountDetail =>
      'Виходить з облікового запису на цьому комп’ютері й прибирає користувача зі списку. Результати й записи зберігаються і повернуться, коли ви знову увійдете в цей обліковий запис.';

  @override
  String deviceOn(String name) {
    return 'Підключено: $name';
  }

  @override
  String deviceGone(String name) {
    return 'Відключено: $name';
  }

  @override
  String get keyOriginalCurve => 'крива оригіналу';

  @override
  String get keyDiagnostics => 'діагностика';

  @override
  String get originalShown => 'Криву оригінального голосу показано';

  @override
  String get originalHidden => 'Криву оригінального голосу приховано';

  @override
  String get showOriginal => 'Показувати криву оригінального голосу';

  @override
  String get showOriginalHint => 'C перемикає під час пісні; діє й для записів';

  @override
  String get cover => 'Покриття';

  @override
  String get showMomentum => 'Показувати прилади розгону й покриття';

  @override
  String get showMomentumHint =>
      'Розгін зростає з кожним влучанням у блок і падає з кожною помилкою. Покриття — яку частину останніх блоків ви заспівали чисто. Вони не змінюють бали';

  @override
  String get difficulty => 'Складність приладів';

  @override
  String get difficultyEasy => 'Легко';

  @override
  String get difficultyMedium => 'Середньо';

  @override
  String get difficultyHard => 'Складно';

  @override
  String get difficultyHint =>
      'Діє з наступної пісні та зберігається разом із сесією. Що складніше, то чистіше треба співати для зростання й то дорожча помилка. Не змінює бали';

  @override
  String get gaugeSize => 'Розмір приладів';

  @override
  String get gaugeSizeHint => 'Діє під час співу та прослуховування записів';

  @override
  String get gaugeSmall => 'Малий';

  @override
  String get gaugeMedium => 'Середній';

  @override
  String get gaugeLarge => 'Великий';

  @override
  String get momentumCold => 'Холодно';

  @override
  String get momentumWarm => 'Розігрів';

  @override
  String get momentumHot => 'В ударі';

  @override
  String get momentumFire => 'Вогонь!';

  @override
  String bestMomentum(String count, String level) {
    return 'Найкращий розгін: $count ($level)';
  }

  @override
  String get momentumRecord => 'Особистий рекорд!';

  @override
  String get perfectRun => 'Жодного промаху!';

  @override
  String get diagQuiet => 'Занадто тихо';

  @override
  String get diagNoise => 'Не періодичний';

  @override
  String get diagVoice => 'Є висота';

  @override
  String get diagTooShort => 'Занадто коротко';

  @override
  String get diagLevel => 'Гучність';

  @override
  String get diagPeriod => 'Періодичність';

  @override
  String diagLimit(String value, String limit) {
    return '$value (межа $limit)';
  }

  @override
  String get diagAnalyzing => 'Оригінальний голос: аналіз…';

  @override
  String get diagNoOriginal =>
      'Оригінальний голос: у цієї пісні немає відокремленого голосу';

  @override
  String diagCoverage(String part) {
    return '$part голосу має висоту за цих меж';
  }

  @override
  String diagLatency(String input, String output, String delay) {
    return 'Windows: вхід $input мс, вихід $output мс · затримка $delay мс';
  }

  @override
  String diagFaults(String output, String mic) {
    return 'Пропуски: $output на виході, $mic у мікрофоні';
  }

  @override
  String get diagNoFaults => 'Пропусків звуку немає';

  @override
  String diagStalls(String count) {
    return 'Зависання екрана (понад 0,1 с): $count';
  }

  @override
  String get diagNoStalls => 'Екран не зависав';

  @override
  String diagPeak(String db) {
    return 'Пік у цій пісні: $db дБ (0 = перевантаження)';
  }

  @override
  String get diagClipped => 'Перевантаження: зменш підсилення мікрофона';

  @override
  String get addSongs => 'Додати пісні';

  @override
  String get keyAddSongs => 'додати пісні';

  @override
  String get addStep1 => 'Знайди пісню на USDB';

  @override
  String get addStep1Do =>
      'На сайті UltraStar є ноти й текст. Завантаж .txt (потрібен безкоштовний обліковий запис).';

  @override
  String get addStep2 => 'Поклади .txt у вхідну папку';

  @override
  String get addStep3 => 'Підготувати';

  @override
  String get addStep3Do =>
      'Програма завантажує звук відео YouTube, вказаного в .txt, і відокремлює голос від мінусу.';

  @override
  String get openUsdb => 'Відкрити USDB';

  @override
  String get openInbox => 'Відкрити папку';

  @override
  String prepareN(String count) {
    return 'Підготувати $count';
  }

  @override
  String get prepareNone => 'Нічого готувати';

  @override
  String get stopPreparing => 'Зупинити';

  @override
  String get haveFolder => 'Уже маєш пісні UltraStar на цьому комп\'ютері?';

  @override
  String get addSongFolder => 'Додати папку';

  @override
  String get inboxEmpty => 'Вхідна папка порожня';

  @override
  String get inboxEmptyDo =>
      'Файли .txt, які ти туди покладеш, з\'являться тут.';

  @override
  String get issueNotASong => 'Це не пісня UltraStar';

  @override
  String get issueNoVideo => 'Немає посилання YouTube у тегу #VIDEO';

  @override
  String get issueFolderExists => 'Папка з такою назвою вже є';

  @override
  String get prepWaiting => 'У черзі';

  @override
  String get prepReady => 'Готова до підготовки';

  @override
  String get prepDone => 'Готова до співу';

  @override
  String get stepStarting => 'Починаю';

  @override
  String get stepDownloader => 'Завантажую yt-dlp (24 МБ)';

  @override
  String get stepJsEngine => 'Завантажую Deno (44 МБ)';

  @override
  String get stepModel => 'Завантажую модель розділення (913 МБ)';

  @override
  String get stepDownloading => 'Завантажую з YouTube';

  @override
  String get stepConverting => 'Перетворюю звук';

  @override
  String get stepUpdating => 'Оновлюю yt-dlp';

  @override
  String get stepLoadingModel => 'Завантажую модель розділення';

  @override
  String get stepSeparating => 'Відокремлюю голос';

  @override
  String get stepSaving => 'Зберігаю голос і мінус';

  @override
  String leftMinutes(String n) {
    return 'залишилося близько $n хв';
  }

  @override
  String leftSeconds(String n) {
    return 'залишилося близько $n с';
  }

  @override
  String get uvrNeeded => 'Немає Ultimate Vocal Remover';

  @override
  String get uvrNeededDo =>
      'Він відокремлює голос від музики. Встанови версію 6 і повертайся.';

  @override
  String get uvrDownload => 'Сторінка UVR';

  @override
  String get searchAgainShort => 'Перевірити знову';

  @override
  String get noticeTitle => 'Перед завантаженням';

  @override
  String get noticeText =>
      'Завантажуй лише пісні, які маєш право використовувати. Звук береться з YouTube і залишається на цьому комп\'ютері.';

  @override
  String get firstTimeTitle => 'Уперше';

  @override
  String firstTimeText(String list) {
    return 'Програма завантажить з офіційних сайтів, перевіряючи кожен файл:\n$list';
  }

  @override
  String get firstTimeTools => '• yt-dlp і Deno, щоб читати YouTube (68 МБ)';

  @override
  String get firstTimeModel =>
      '• модель, що відокремлює голос (913 МБ, зберігається в папці UVR)';

  @override
  String get continueAction => 'Продовжити';

  @override
  String prepFinished(String done, String failed) {
    return 'Підготовку завершено: готово $done, з проблемами $failed.';
  }

  @override
  String get prepRunningExit => 'Триває підготовка пісень';

  @override
  String get prepRunningExitDo =>
      'Якщо закрити зараз, вона зупиниться. Поточна пісня повернеться в чергу.';

  @override
  String get closeAnyway => 'Закрити';

  @override
  String get closeProgram => 'Закрити програму';

  @override
  String get separationModel => 'Модель розділення';

  @override
  String get separationModelHint =>
      'За замовчуванням MB-Roformer-Kim. Інші моделі встановлюються через сам UVR.';

  @override
  String get loadingModels => 'Читаю моделі UVR…';

  @override
  String defaultModel(String name) {
    return '$name (за замовчуванням)';
  }

  @override
  String get errNoUvr => 'Немає Ultimate Vocal Remover';

  @override
  String get errNoUvrDo =>
      'Встанови UVR 6, щоб відокремлювати голос від пісень.';

  @override
  String get errFolderExists => 'Папка з такою назвою вже є';

  @override
  String get errFolderExistsDo => 'Перейменуй .txt або наявну папку.';

  @override
  String get errDownload => 'Не вдалося завантажити з YouTube';

  @override
  String errDownloadDo(String detail) {
    return 'Перевір посилання в тегу #VIDEO. ($detail)';
  }

  @override
  String get errSeparation => 'UVR не відокремив голос';

  @override
  String errSeparationDo(String detail) {
    return 'Спробуй знову або вибери іншу модель. ($detail)';
  }

  @override
  String get errNoStems => 'Ця модель не відокремлює голос';

  @override
  String errNoStemsDo(String detail) {
    return 'Вибери іншу модель у Налаштування > Пісні. ($detail)';
  }

  @override
  String get errNetwork => 'Не вдалося завантажити';

  @override
  String errNetworkDo(String detail) {
    return 'Перевір інтернет і спробуй знову; уже завантажене зберігається. ($detail)';
  }

  @override
  String get errCorrupted => 'Завантажений файл не збігається з офіційним';

  @override
  String errCorruptedDo(String detail) {
    return 'Спробуй знову. ($detail)';
  }

  @override
  String get errDiskFull => 'Недостатньо місця на диску';

  @override
  String errDiskFullDo(String detail) {
    return 'Звільни 1,1 ГБ на $detail.';
  }

  @override
  String get voiceHeard =>
      'Зелений: детектор чує твій голос (гучність і суворість). Червоний: одне з них його заблокувало.';

  @override
  String get liveMonitor => 'Чути мій голос у колонці';

  @override
  String get liveMonitorHint =>
      'Живий моніторинг через вихід програми, з налаштуваннями «Голос і ефекти». Вимкни, якщо твій мікрофон уже має власний моніторинг';

  @override
  String get liveMonitorVolume => 'Гучність моніторингу';

  @override
  String get listenMic => 'Чути мікрофон у навушниках';

  @override
  String get listenMicHint =>
      'Чистий голос, без ефектів, лише поки відкритий цей екран. Використовуйте навушники: через колонки голос повертається в мікрофон і свистить';

  @override
  String get listenWithFx => 'Чути свій голос з ефектами';

  @override
  String get listenWithFxHint =>
      'Співайте й налаштовуйте ефекти нижче, чуючи результат, лише поки відкритий цей екран. Використовуйте навушники. Гучність записаного голосу не змінює того, що ви чуєте тут';

  @override
  String get uvrReminderTitle => 'Ultimate Vocal Remover 6 не було встановлено';

  @override
  String get dontRemind => 'Більше не нагадувати';

  @override
  String get keyMonitor => 'голос у колонці';

  @override
  String get monitorName => 'Твій голос у колонці';

  @override
  String get voiceFile => 'Голос із файлу замість мікрофона (тест)';

  @override
  String get voiceFileHint =>
      'Для порівняння версій: пісня грає, а голос із файлу вимірюється так, ніби він іде з мікрофона. Використай голос, експортований без ефектів, що починається разом із піснею. Нічого не записується і не зберігається.';

  @override
  String get voiceFilePick => 'Вибрати файл';

  @override
  String voiceFileBadge(String name) {
    return 'Тест: голос із $name (не зберігається)';
  }

  @override
  String get voiceFileLoading => 'Відкриваю файл...';

  @override
  String get voiceFileVolume => 'Голос із файлу';

  @override
  String get keyGreenHits => 'кольори влучань';

  @override
  String get greenHitsOn => 'Кольори влучань: увімк.';

  @override
  String get greenHitsOff => 'Кольори влучань: вимк.';

  @override
  String get greenHits => 'Кольори влучань';

  @override
  String get greenHitsHint =>
      'Там, де ви влучаєте, блок і крива переходять від помаранчевого (пів півтону від ноти) до зеленого (0,1 або менше). Вимк.: блок стає зеленим, крива лишається білою. Бали не змінюються. L перемикає під час пісні';

  @override
  String get curveGap => 'З\'єднувати короткі розриви кривої';

  @override
  String get curveGapHint =>
      'Розриви розпізнавання до цієї довжини з\'єднуються; 0 = крива рветься на кожному розриві. Не змінює оцінку';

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
    return 'SwiftF0 $yin · мін. гучність $gate дБ · вікно $window · $low–$high Гц · $rate/с · влучання ±$tol · затримка $delay мс · октава $fold';
  }

  @override
  String get foldOn => 'так';

  @override
  String get foldOff => 'ні';

  @override
  String get catOnline => 'Світовий рейтинг';

  @override
  String get onlineIntro =>
      'Кожен користувач входить у свій обліковий запис на екрані «Хто співає?» (E — увійти, C — створити), і на цьому комп’ютері кілька людей можуть бути кожна у своєму обліковому записі. Придатні результати потрапляють до світового рейтингу, завжди із записом голосу, коли ви обираєте (на екрані результату або в Історії), або всі автоматично. Там видно лише ім’я користувача, ніколи email, а послухати може кожен, хто має обліковий запис. Щоб змінити обліковий запис або вийти з нього, відкрийте Налаштування > Користувачі.';

  @override
  String get onlineSignIn => 'Увійти';

  @override
  String get onlineSignInHint => 'У мене вже є обліковий запис';

  @override
  String get onlineSignUp => 'Створити обліковий запис';

  @override
  String get onlineSignUpHint => 'Пошта, пароль і публічне ім\'я користувача';

  @override
  String onlineAccount(String name) {
    return 'Обліковий запис: $name';
  }

  @override
  String get onlineSignOut => 'Вийти';

  @override
  String get onlineSinger => 'Співак цього облікового запису';

  @override
  String get onlineSingerHint =>
      'Його результати, що йдуть у залік рекорду, можна надіслати до світового рейтингу';

  @override
  String get onlineNobody => 'Ніхто';

  @override
  String get onlineQueue => 'Черга надсилання';

  @override
  String onlineQueueHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n результатів чекають',
      few: '$n результати чекають',
      one: '1 результат чекає',
      zero: 'Нічого не чекає',
    );
    return '$_temp0';
  }

  @override
  String get onlineSend => 'Надіслати зараз';

  @override
  String get onlineEmail => 'Пошта';

  @override
  String get onlineEmailHint =>
      'Лише для входу та відновлення пароля; у рейтингу не видно';

  @override
  String get onlinePassword => 'Пароль';

  @override
  String get onlinePasswordHint => 'Щонайменше 8 символів';

  @override
  String get onlineUsername => 'Ім\'я користувача';

  @override
  String get onlineUsernameRule =>
      'Від 3 до 20 латинських літер, цифр, _ . або -; видно в рейтингу';

  @override
  String get onlineCheckEmail =>
      'Обліковий запис створено. Відкрийте лист із підтвердженням і увійдіть тут.';

  @override
  String onlineSignedIn(String name) {
    return 'Ви увійшли як $name.';
  }

  @override
  String get onlineOffline => 'Немає зв\'язку з рейтингом. Спробуйте пізніше.';

  @override
  String get onlineWrongLogin => 'Неправильна пошта або пароль.';

  @override
  String get onlineEmailNotConfirmed =>
      'Пошту ще не підтверджено: відкрийте отриманий лист.';

  @override
  String get onlineUsernameTaken => 'Таке ім\'я користувача вже зайняте.';

  @override
  String get onlineWeakPassword => 'Слабкий пароль: щонайменше 8 символів.';

  @override
  String get onlineEmailTaken => 'Обліковий запис із цією поштою вже існує.';

  @override
  String get onlineBadEmail => 'Ця пошта виглядає неправильною.';

  @override
  String get onlineTooMany => 'Забагато спроб. Зачекайте кілька хвилин.';

  @override
  String get onlineOther => 'Рейтинг зараз не прийняв. Спробуйте пізніше.';

  @override
  String get onlineAutoSend => 'Надсилати всі результати автоматично';

  @override
  String get onlineAutoSendHint =>
      'Вимкнено: надсилаються лише вибрані сесії, на екрані результату чи в Історії. Увімкнено: кожен новий заліковий результат іде сам, з голосом.';

  @override
  String get onlineSendThis => 'Надіслати до світового рейтингу';

  @override
  String get keySendOnline => 'до світового рейтингу';

  @override
  String get uploadPending =>
      'У черзі до світового рейтингу: піде, коли з\'явиться інтернет';

  @override
  String get uploadSent => 'Надіслано до світового рейтингу';

  @override
  String get uploadRefused => 'Світовий рейтинг не прийняв цей результат';

  @override
  String get uploadNoAccount =>
      'Щоб надіслати до світового рейтингу, цьому користувачеві треба увійти в обліковий запис (екран «Хто співає?», клавіша E)';

  @override
  String get jumpedShort => 'З пропусками';

  @override
  String get whyIncomplete => 'Не в таблиці: пісня не дійшла до кінця';

  @override
  String get whyOff => 'Не в таблиці: збережено поза таблицею або співав гість';

  @override
  String get whyOld =>
      'Не в таблиці: результат пораховано за старими правилами';

  @override
  String get whyPractice =>
      'Не у світовому рейтингу: заспівано менше 80 % пісні';

  @override
  String get whyJumped =>
      'Не у світовому рейтингу: перемотування вперед або назад пройшло через ноти';

  @override
  String get uploadNotEligible =>
      'До світового рейтингу йдуть лише повні результати, без пропусків і не тренування';

  @override
  String get showPassword => 'Показати пароль';

  @override
  String get hidePassword => 'Сховати пароль';

  @override
  String get uploadNoSummary =>
      'Ця сесія з часів до версії 0.11, і в ній немає зведення по нотах, яке перевіряє світовий рейтинг: надіслати її не можна';

  @override
  String get tabOnline => 'Світ';

  @override
  String get tabLocal => 'Локальний';

  @override
  String get keyLocal => 'локальний';

  @override
  String get keyOnline => 'світ';

  @override
  String get keyFilter => 'фільтр';

  @override
  String get boardAll => 'Усі';

  @override
  String get boardMine => 'Лише мої';

  @override
  String get boardEmpty => 'В світового рейтингу ще немає результатів';

  @override
  String get boardEmptyDetail =>
      'Заспівай пісню повністю й надішли результат, щоб побачити його тут.';

  @override
  String get boardMineEmpty => 'Жодної твоєї пісні немає у світовому рейтингу';

  @override
  String boardSingers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n людини',
      many: '$n людей',
      few: '$n людини',
      one: '1 людина',
    );
    return '$_temp0';
  }

  @override
  String get keyOnlineSong => 'дивитися у світовому рейтингу';

  @override
  String get boardNoSong =>
      'Для цієї пісні ще ніхто не надіслав результат до світового рейтингу';

  @override
  String get boardLoading => 'Завантаження світового рейтингу…';

  @override
  String get errNameTaken => 'Це ім’я вже зайняте';

  @override
  String get errNameTakenDo =>
      'Інший користувач на цьому комп’ютері вже так називається. Спершу перейменуйте його (правий клік > Перейменувати).';

  @override
  String linkAsk(String user, String account) {
    return 'Прив’язати $user до облікового запису $account?';
  }

  @override
  String linkAskDetail(String user, String account) {
    return 'Результати $user на цьому комп’ютері перейдуть до облікового запису $account, а ім’я стане $account. Нічого з історії не загубиться.';
  }

  @override
  String get link => 'Прив’язати';

  @override
  String get userSignIn => 'Увійти в обліковий запис';

  @override
  String get userSignInAgain => 'Знову увійти в обліковий запис';

  @override
  String get rename => 'Перейменувати';

  @override
  String get keySignIn => 'увійти';

  @override
  String get keySignUp => 'створити запис';

  @override
  String get keyUserMenu => 'параметри користувача';

  @override
  String get signInWithAccount => 'Увійти з обліковим записом';

  @override
  String get userOnline => 'Підключено до світового рейтингу';

  @override
  String get onlineNoLogin =>
      'Немає входу на цьому комп’ютері: результати чекають у черзі';

  @override
  String get youtubeAccount => 'Обліковий запис YouTube';

  @override
  String get youtubeAccountHint =>
      'Для відео з віковим обмеженням. yt-dlp використовує вхід із браузера лише під час завантаження; програма нічого не зберігає й не надсилає.';

  @override
  String get youtubeChromiumHint =>
      'У Windows Chrome, Edge та схожі браузери зазвичай блокують читання. Якщо не вийде, використайте Firefox або файл cookies.';

  @override
  String get youtubeAccountOff => 'Вимкнено';

  @override
  String get youtubeAccountFile => 'Файл cookies';

  @override
  String get cookiesFile => 'Файл cookies';

  @override
  String get cookiesFileHint =>
      'cookies.txt, експортований із браузера розширенням (формат Netscape). Файл не вибрано.';

  @override
  String get youtubeWarnTitle => 'Використати ваш обліковий запис YouTube?';

  @override
  String get youtubeWarnText =>
      'Щоб завантажувати відео з віковим обмеженням, yt-dlp під час кожного завантаження пісні читатиме cookies YouTube з вибраного браузера (або з файлу) і входитиме від вашого імені. Потрібно увійти в YouTube у цьому браузері, в обліковий запис повнолітньої особи.\n\nKara-o-que не зберігає, не показує й не надсилає ці cookies: вони передаються лише yt-dlp, на вашому комп\'ютері. Проте вони дають доступ до облікового запису: не передавайте файл cookies іншим.\n\nGoogle не любить автоматичні завантаження і в рідкісних випадках може попросити перевірку або обмежити обліковий запис. За бажання використайте додатковий обліковий запис.';

  @override
  String get useAccount => 'Використати мій обліковий запис';

  @override
  String get errAgeRestricted => 'Відео з віковим обмеженням';

  @override
  String errAgeRestrictedDo(String where) {
    return 'YouTube показує це відео лише повнолітнім обліковим записам. Увімкніть «Обліковий запис YouTube» у розділі $where і спробуйте ще раз.';
  }

  @override
  String get errAgeAccount =>
      'YouTube відмовив навіть із вашим обліковим записом';

  @override
  String errAgeAccountDo(String detail) {
    return 'Перевірте, що ви увійшли в YouTube у цьому браузері, в обліковий запис повнолітньої особи, і спробуйте ще раз. ($detail)';
  }

  @override
  String get errCookies => 'Не вдалося прочитати ваш обліковий запис YouTube';

  @override
  String errCookiesDo(String where, String detail) {
    return 'Закрийте браузер і спробуйте ще раз. Chrome і Edge у Windows зазвичай це блокують: використайте Firefox або файл cookies у розділі $where. ($detail)';
  }

  @override
  String get createScale => 'Створити гаму';

  @override
  String get keyCreateScale => 'створити гаму';

  @override
  String get scaleScreen => 'Навчальна гама';

  @override
  String get scaleIntro =>
      'Програма грає гаму на фортепіано і додає її до ваших пісень. Результати йдуть до рейтингів, як у будь-якої пісні.';

  @override
  String get scaleKind => 'Гама';

  @override
  String get scaleMajor => 'Мажор';

  @override
  String get scaleNaturalMinor => 'Натуральний мінор';

  @override
  String get scaleHarmonicMinor => 'Гармонічний мінор';

  @override
  String get scaleMelodicMinor => 'Мелодичний мінор';

  @override
  String get scaleMelodicHint =>
      'Угору з великими 6-м і 7-м ступенями, униз як натуральний мінор';

  @override
  String get scaleMajorPentatonic => 'Мажорна пентатоніка';

  @override
  String get scaleMinorPentatonic => 'Мінорна пентатоніка';

  @override
  String get scaleChromatic => 'Хроматична';

  @override
  String get scaleDorian => 'Дорійський лад';

  @override
  String get scalePhrygian => 'Фригійський лад';

  @override
  String get scaleLydian => 'Лідійський лад';

  @override
  String get scaleMixolydian => 'Міксолідійський лад';

  @override
  String get scaleLocrian => 'Локрійський лад';

  @override
  String get scaleTonic => 'Тоніка';

  @override
  String get scaleTonicHint =>
      'Нота, з якої гама починається і на якій закінчується';

  @override
  String get scaleOctave => 'Октава';

  @override
  String get scaleOctaveHint =>
      '4 — октава ноти до першої октави. Низьким голосам зазвичай зручні 2 і 3, високим 3 і 4';

  @override
  String get scaleSpan => 'Діапазон';

  @override
  String get scaleSpanOne => '1 октава';

  @override
  String get scaleSpanTwo => '2 октави';

  @override
  String get scaleDirection => 'Напрямок';

  @override
  String get scaleUp => 'Угору';

  @override
  String get scaleDown => 'Униз';

  @override
  String get scaleUpDown => 'Угору й униз';

  @override
  String get scaleNoteLength => 'Тривалість кожної ноти';

  @override
  String get scaleGap => 'Проміжок між нотами';

  @override
  String get scaleGapHint =>
      'Тиша, щоб вдихнути або підготуватися до наступної ноти';

  @override
  String get scaleRepeats => 'Повтори';

  @override
  String scaleSeconds(String s) {
    return '$s с';
  }

  @override
  String get scaleNotes => 'Ноти';

  @override
  String scaleTotal(String time) {
    return 'Загальна тривалість: $time';
  }

  @override
  String get scaleCreate => 'Створити й відкрити';

  @override
  String get scaleCreating => 'Створюємо гаму...';

  @override
  String get scaleCreated => 'Гаму створено, вона в розділі «Пісні»';

  @override
  String get scaleExisted => 'Така гама вже є: відкриваємо її';

  @override
  String get scaleFolder => 'Навчальні гами';

  @override
  String get scaleNoteNames => 'До,До#,Ре,Ре#,Мі,Фа,Фа#,Соль,Соль#,Ля,Ля#,Сі';

  @override
  String get stateExercise => 'Навчальна гама';

  @override
  String get filterExercises => 'Гами';

  @override
  String scaleTitle(String note, String scale) {
    return 'Гама $note $scale';
  }

  @override
  String get scaleSound => 'Звук';

  @override
  String get scaleSoundPiano => 'Фортепіано';

  @override
  String get scaleSoundSynth => 'Синтезатор';

  @override
  String get scaleSoundPianoHint =>
      'Записаний рояль (Salamander Grand Piano, Alexander Holm, ліцензія CC-BY 3.0)';

  @override
  String get usdbSearch => 'Пошук у USDB';

  @override
  String get usdbIntro =>
      'Увійдіть до свого облікового запису USDB, щоб шукати пісні й завантажувати .txt просто у вхідну теку.';

  @override
  String get usdbUser => 'Користувач USDB';

  @override
  String get usdbPassword => 'Пароль';

  @override
  String get usdbRemember => 'Запам\'ятати на цьому ПК';

  @override
  String get usdbRememberHint =>
      'Пароль зберігається в диспетчері облікових даних Windows.';

  @override
  String get usdbSignIn => 'Увійти';

  @override
  String get usdbSignOut => 'Вийти';

  @override
  String get usdbForget => 'Вийти й забути пароль';

  @override
  String usdbSignedIn(String name) {
    return 'Вхід виконано: $name';
  }

  @override
  String get usdbCreate => 'Створити обліковий запис USDB';

  @override
  String get usdbOpenRegister => 'Зареєструватися на сайті';

  @override
  String get usdbArtist => 'Виконавець';

  @override
  String get usdbTitle => 'Назва';

  @override
  String get usdbFind => 'Шукати';

  @override
  String get usdbSearching => 'Пошук у USDB...';

  @override
  String get usdbNoResults => 'Пісень не знайдено.';

  @override
  String usdbResults(String count) {
    return 'Знайдено пісень: $count';
  }

  @override
  String get usdbDownload => 'Завантажити';

  @override
  String usdbDownloaded(String file) {
    return 'Збережено у вхідній теці: $file';
  }

  @override
  String get usdbDownloadedMark => 'завантажена';

  @override
  String get usdbHave => 'уже завантажена';

  @override
  String get usdbSameName => 'Та сама назва серед ваших пісень';

  @override
  String get usdbSameNameTip =>
      'У вас уже є пісня з цим виконавцем і назвою, але не можна дізнатися, чи це та сама версія з USDB. Якщо інша, завантаження повідомить, що папка вже існує.';

  @override
  String get usdbDemo =>
      'Демонстраційний режим: несправжній USDB, нічого не виходить з цього ПК.';

  @override
  String get usdbLicenseTitle => 'Ліцензійна угода USDB';

  @override
  String get usdbLicenseText =>
      'Створюючи обліковий запис, ви приймаєте ліцензійну угоду USDB: сайт зберігає й перевіряє ваші дані та пропонує лише файли .txt (ніколи аудіо чи відео). Прочитайте повну угоду на сайті, перш ніж прийняти.';

  @override
  String get usdbLicenseRead => 'Прочитати угоду на сайті';

  @override
  String get usdbAccept => 'Приймаю';

  @override
  String usdbAcceptWait(String seconds) {
    return 'Приймаю ($seconds)';
  }

  @override
  String get usdbEmail => 'Ел. пошта';

  @override
  String get usdbRepeat => 'Повторіть пароль';

  @override
  String get usdbPasswordsDiffer => 'Паролі не збігаються.';

  @override
  String get usdbCheckMail =>
      'Обліковий запис створено. Якщо USDB надішле лист, підтвердіть його й увійдіть тут.';

  @override
  String get usdbAccountCreated => 'Обліковий запис створено, вхід виконано.';

  @override
  String get usdbSigningIn => 'Вхід до USDB...';

  @override
  String get usdbFillSearch => 'Заповніть хоча б одне поле пошуку.';

  @override
  String get errUsdbOff => 'Пошук у USDB вимкнено';

  @override
  String get errUsdbOffDo =>
      'Його вимкнено в config.json (\"usdb\": \"enabled\").';

  @override
  String get errUsdbLogin => 'Неправильне ім\'я користувача або пароль USDB';

  @override
  String get errUsdbLoginDo =>
      'Перевірте введене. Це обліковий запис сайту USDB, а не світового рейтингу.';

  @override
  String get errUsdbRegister => 'USDB не прийняв реєстрацію';

  @override
  String get errUsdbRegisterDo =>
      'Ім\'я може бути зайняте або адреса пошти неправильна. Спробуйте інше ім\'я або зареєструйтеся на сайті.';

  @override
  String get errUsdbSession => 'Сеанс USDB завершився';

  @override
  String get errUsdbSessionDo => 'Увійдіть до облікового запису USDB знову.';

  @override
  String get errUsdbSite => 'Сайт USDB змінився';

  @override
  String get errUsdbSiteDo =>
      'Програма не зрозуміла сторінку сайту й потребує оновлення. Сторінку збережено в теці даних (usdb-paginas).';

  @override
  String get errUsdbBusy => 'USDB просить зачекати';

  @override
  String get errUsdbBusyDo =>
      'Забагато запитів. Зачекайте кілька хвилин і спробуйте знову.';

  @override
  String get errUsdbOffline => 'Немає відповіді від USDB';

  @override
  String errUsdbOfflineDo(String detail) {
    return 'Перевірте інтернет або спробуйте пізніше. ($detail)';
  }

  @override
  String get usdbPrepareNow => 'Підготувати зараз';

  @override
  String get usdbAutoPrepare => 'Готувати нові пісні автоматично';

  @override
  String get usdbAutoPrepareHint =>
      'Для пісень з USDB і файлів .txt у вхідній теці: програма завантажує звук з YouTube, відокремлює голос і додає пісню до ваших, по одній. Пісня з помилкою сама не повторюється.';

  @override
  String get usdbSingReady => 'Готова до співу';

  @override
  String usdbSingReadyTell(String title) {
    return '$title: готова до співу, у розділі «Пісні».';
  }

  @override
  String get usdbQueueTitle => 'Черга нових пісень';

  @override
  String get usdbQueueContinue => 'Продовжити';

  @override
  String get usdbQueueShow => 'Показати чергу';

  @override
  String get usdbQueueHide => 'Згорнути чергу';

  @override
  String usdbQueueReady(String ready, String total) {
    return 'готово $ready з $total';
  }

  @override
  String usdbQueueFailed(String count) {
    return 'з проблемами: $count';
  }

  @override
  String get usdbQueueClear => 'Очистити список';

  @override
  String get usdbQueuePaused => 'Черга зупинена.';

  @override
  String get usdbQueued => 'У черзі';

  @override
  String get usdbTxtDownloading => 'Завантажується .txt';

  @override
  String get usdbDownloadedOnly => 'Завантажена (не підготовлена)';

  @override
  String usdbQueueMore(String count) {
    return '+$count у черзі';
  }

  @override
  String usdbSiteWait(String seconds) {
    return 'Очікування сайту ($seconds с)';
  }

  @override
  String autoManyTitle(String count) {
    return 'Пісень у вхідній теці: $count';
  }

  @override
  String get autoManyText =>
      'Підготувати всі зараз займе чимало часу (звук з YouTube і відокремлення голосу для кожної). Можна відкласти й натиснути «Підготувати» пізніше.';

  @override
  String get autoManyYes => 'Підготувати всі';

  @override
  String get usdbWaitHint =>
      'USDB просить зачекати перед кожним завантаженням. Очікування можна скоротити, завантаживши кілька власних пісень до бази сайту:';

  @override
  String get prepDownloaded => 'Звук завантажено, чекає відокремлення';

  @override
  String get youtubeParallel => 'Одночасних завантажень з YouTube';

  @override
  String get youtubeParallelHint =>
      'Поки в одній пісні відокремлюється голос (завжди по одній), звук наступних уже завантажується.';

  @override
  String get addStep2Usdb =>
      'Пісні, завантажені через «Пошук у USDB», самі потрапляють до цієї теки.';

  @override
  String get addStep3AutoOn =>
      'Нові пісні готуються самі. Щоб вимкнути, відкрийте Налаштування > Пісні й розділення.';

  @override
  String get addStep3AutoOff =>
      'Автоматичну підготовку вимкнено. Щоб увімкнути, відкрийте Налаштування > Пісні й розділення.';

  @override
  String get usdbMoreOptions => 'Більше параметрів пошуку';

  @override
  String get usdbFewerOptions => 'Менше параметрів';

  @override
  String get usdbEdition => 'Видання';

  @override
  String get usdbLanguage => 'Мова';

  @override
  String get usdbGenre => 'Жанр';

  @override
  String get usdbYear => 'Рік';

  @override
  String get usdbCreator => 'Автор';

  @override
  String get usdbSortBy => 'Сортування';

  @override
  String get usdbOrderDefault => 'Як на сайті';

  @override
  String get usdbOrderDate => 'Дата';

  @override
  String get usdbOrderGolden => 'Золоті ноти';

  @override
  String get usdbOrderRating => 'Оцінка';

  @override
  String get usdbOrderViews => 'Перегляди';

  @override
  String get usdbOrderLastChange => 'Остання зміна';

  @override
  String get usdbAscending => 'За зростанням';

  @override
  String get usdbDescending => 'За спаданням';

  @override
  String get usdbPerPage => 'На сторінці';

  @override
  String get usdbOnlyGolden => 'Лише із золотими нотами';

  @override
  String get usdbOnlyChecked => 'Лише перевірені пісні [SC]';

  @override
  String get usdbPrevPage => 'Назад';

  @override
  String get usdbNextPage => 'Далі';

  @override
  String usdbPage(String n) {
    return 'Сторінка $n';
  }

  @override
  String get usdbSavedPassword =>
      'Пароль збережено в диспетчері облікових даних Windows.';

  @override
  String get usdbForgetSaved => 'Забути збережений пароль';

  @override
  String get usdbSavedNoReveal =>
      'Збережений пароль не показується. Зітріть його й введіть новий, щоб змінити.';

  @override
  String get keyHear => 'послухати сесію';

  @override
  String get shareAsk => 'Надіслати цю сесію до світового рейтингу?';

  @override
  String get shareDetail =>
      'Результат надсилається разом із записом вашого голосу та кривою того, що ви заспівали. Послухати зможе кожен, хто має обліковий запис. Пісня не надсилається. Без голосу результат не йде. У рейтингу лишається тільки ваша найкраща сесія з кожної пісні, і її можна прибрати будь-коли в Бали > Світ; у тих, хто вже слухав, могла лишитися копія.';

  @override
  String get shareYes => 'Надіслати результат і голос';

  @override
  String get shareWorking => 'Надсилання результату й голосу…';

  @override
  String get shareNotBest =>
      'У світовому рейтингу ви вже маєте такий самий або кращий результат із цієї пісні';

  @override
  String shareBetter(Object points) {
    return 'У світовому рейтингу з цієї пісні ви вже маєте результат: $points. Потрапить лише вищий.';
  }

  @override
  String get shareFull =>
      'У світовому рейтингу скінчилося місце. Сесія лишається в черзі й буде надіслана пізніше.';

  @override
  String get hearThis => 'Послухати цю сесію';

  @override
  String get hearNoLogin =>
      'Для цього увійдіть в обліковий запис (Налаштування > Користувачі)';

  @override
  String get hearGone =>
      'Цю сесію більше не можна послухати: доступ до неї закрито';

  @override
  String get hearNone => 'Ніхто ще не поділився сесією цієї пісні';

  @override
  String get hearWho => 'Кого послухати?';

  @override
  String get hearLoading => 'Завантаження сесії…';

  @override
  String get hearScale => 'Ця гама створюється серед ваших пісень…';

  @override
  String get hearMissing => 'У вас немає цієї пісні';

  @override
  String get hearMissingDownload =>
      'Програма може зараз завантажити її з USDB і YouTube та відокремити голос. Наприкінці сесія відкриється сама. Або послухайте одразу лише голос, із кривою.';

  @override
  String get hearMissingUnknown =>
      'У цій сесії не вказано, яку версію з USDB співали, тому програма не може завантажити пісню. Можна послухати лише голос, із кривою.';

  @override
  String get hearDownload => 'Завантажити пісню';

  @override
  String get hearOnlyVoice => 'Лише голос';

  @override
  String get fetchTitle => 'Підготовка пісні';

  @override
  String get fetchHint =>
      'Сесія відкриється сама, коли пісня буде готова. Якщо закрити вікно, підготовка триватиме, і пісня потрапить до розділу «Пісні».';

  @override
  String get fetchOther =>
      'Пісня на цьому комп’ютері не тієї версії, яку співали, або в неї немає звуку. Можна послухати лише голос.';

  @override
  String get fetchLogin => 'Увійдіть в USDB, щоб завантажити пісню';

  @override
  String get fetchLoginHint =>
      'Пісня завантажується через ваш обліковий запис USDB. Пароль зберігається у сховищі Windows.';

  @override
  String get hearVoiceOnly => 'Лише голос: цієї пісні немає на комп’ютері';

  @override
  String get keyWithdraw => 'прибрати зі світового рейтингу';

  @override
  String get withdrawThis => 'Прибрати зі світового рейтингу';

  @override
  String get withdrawAsk => 'Прибрати цю сесію зі світового рейтингу?';

  @override
  String get withdrawDetail =>
      'Результат, голос і крива зникнуть зі світового рейтингу. На комп’ютері, де співали, сесія залишиться, і її можна надіслати знову.';

  @override
  String get withdrawYes => 'Прибрати';

  @override
  String get withdrawWorking => 'Прибирання…';

  @override
  String get withdrawDone => 'Сесію прибрано зі світового рейтингу';

  @override
  String get uploadNoRecording =>
      'Немає запису: результат потрапляє до світового рейтингу лише разом із голосом. Увімкніть «Записувати мій голос» перед співом';

  @override
  String get uploadNoCurve =>
      'Записана до версії 0.20, без кривої, яка йде разом із голосом: надіслати її не можна';

  @override
  String get recordNeeded =>
      'Без запису результат не може потрапити до світового рейтингу';

  @override
  String get autoVoiceAskAll =>
      'Надсилати сесії всіх облікових записів автоматично, разом із голосом?';

  @override
  String get autoVoiceDetailAll =>
      'Діє для всіх облікових записів на цьому комп’ютері, зокрема тих, що увійдуть пізніше. Кожен новий заліковий результат потрапляє до світового рейтингу разом із записаним голосом, без повторного запитання. Послухати зможе кожен, хто має обліковий запис. Вмикайте, лише якщо згодні всі, хто тут співає. Вимкнути можна в Налаштування > Світовий рейтинг, а прибрати сесію в Бали > Світ.';

  @override
  String get autoVoiceYes => 'Дозволити';

  @override
  String get autoVoiceSettings => 'Налаштувати автоматичне надсилання';

  @override
  String get withdrawWho => 'Яку сесію прибрати?';

  @override
  String get withdrawNone =>
      'У світовому рейтингу немає ваших сесій цієї пісні';

  @override
  String get uvrInstall => 'Встановити UVR';

  @override
  String get uvrInstallTitle => 'Встановити Ultimate Vocal Remover 6';

  @override
  String get uvrInstallWhy =>
      'Це безкоштовна програма, окрема від Kara-o-que, яка відокремлює голос від музики й змінює тональність.';

  @override
  String uvrCards(String cards) {
    return 'Відеокарта цього комп\'ютера: $cards. Рекомендовану версію вже позначено.';
  }

  @override
  String get uvrNoCard => 'не визначена';

  @override
  String get uvrPackStandard =>
      'NVIDIA від GTX 900 до RTX 40 або немає сумісної карти (1,7 ГБ)';

  @override
  String get uvrPackRtx50 => 'NVIDIA RTX 50 (1,9 ГБ)';

  @override
  String get uvrPackAmd => 'AMD Radeon RX 7000 або RX 9000 (3 ГБ)';

  @override
  String get uvrPackDirectMl =>
      'AMD Radeon від RX 400 до RX 6000 або Intel Arc (0,3 ГБ)';

  @override
  String get uvrDoubt =>
      'Якщо сумніваєшся, вибери першу: без сумісної карти вона використовує процесор, значно повільніше. Після встановлення UVR займає кілька ГБ.';

  @override
  String get uvrStart => 'Завантажити й встановити';

  @override
  String get uvrStop => 'Зупинити завантаження';

  @override
  String get uvrHide => 'Сховати';

  @override
  String get uvrDownloadingHint =>
      'Можна сховати це вікно й далі користуватися програмою. Наприкінці інсталятор UVR відкриється сам, але ніколи під час співу.';

  @override
  String get uvrReady => 'Завантажено. Інсталятор UVR зараз відкриється.';

  @override
  String get uvrOpening =>
      'Відкриваю інсталятор UVR. Його вікно може з’явитися не одразу, до хвилини.';

  @override
  String get uvrInstalling => 'Дотримуйся вказівок у вікні інсталятора UVR.';

  @override
  String get uvrInstallingShow => 'Натисни тут, якщо його не видно.';

  @override
  String get uvrShow => 'Показати інсталятор';

  @override
  String get uvrDone => 'Ultimate Vocal Remover 6 встановлено.';

  @override
  String get uvrLine => 'Встановлення UVR';

  @override
  String get errUvrUnfinished => 'UVR не було встановлено';

  @override
  String get errUvrUnfinishedDo =>
      'Його інсталятор закрився до кінця. Завантаження збережено: спробуй ще раз.';

  @override
  String get uvrReminderWhat =>
      'Він потрібен лише для додавання пісень і зміни тональності. Програма вибере правильну версію для твоєї відеокарти, завантажить її та відкриє інсталятор.';

  @override
  String updateTitle(String version) {
    return 'Є нова версія: $version';
  }

  @override
  String updateWhat(String current, String size) {
    return 'У тебе версія $current. Нова займає $size МБ і замінить її: пісні, бали, записи й налаштування залишаться як є. Kara-o-que? закриється, коли відкриється інсталятор.';
  }

  @override
  String get updateNews => 'Що нового';

  @override
  String get updateLater => 'Не зараз';

  @override
  String updateDownloadingHint(String version) {
    return 'Наприкінці відкриється інсталятор, а Kara-o-que? закриється. Якщо сховати це вікно, інсталятор зачекає, доки ти не натиснеш «Версія $version» на бічній панелі.';
  }

  @override
  String updateWait(String what) {
    return 'Завантажено. Інсталятор чекає на завершення: $what.';
  }

  @override
  String get updateWaitSongs => 'підготовка пісень';

  @override
  String get updateWaitUvr => 'встановлення UVR';

  @override
  String get updateOpening =>
      'Відкриваю інсталятор. Kara-o-que? закриється, коли він з’явиться.';

  @override
  String updateLine(String version) {
    return 'Версія $version';
  }

  @override
  String get updateAvailable => 'Доступна. Натисни, щоб установити.';

  @override
  String get updateReady => 'Завантажена. Натисни, щоб установити.';

  @override
  String get updateFailed => 'Не встановлена. Натисни, щоб спробувати ще раз.';

  @override
  String get errUpdateUnfinished => 'Нову версію не було встановлено';

  @override
  String get errUpdateUnfinishedDo =>
      'Інсталятор закрився до кінця. Завантаження збережено: спробуй ще раз.';

  @override
  String get sectionSing => 'Співати';

  @override
  String get evolution => 'Прогрес';

  @override
  String get keyEvolution => 'прогрес';

  @override
  String get keyMeasure => 'показник';

  @override
  String get measurePoints => 'Бали';

  @override
  String get measureTuning => 'Точність';

  @override
  String get measureSung => 'Заспівані ноти';

  @override
  String get measurePointsHint =>
      'Бали за кожне виконання, від 0 до 10 000. Лінія показує тенденцію.';

  @override
  String get measureTuningHint =>
      'Звичайна відстань від голосу до ноти в центах (100 = 1 півтон). Що вище на графіку, то ближче до ноти.';

  @override
  String get measureSungHint =>
      'На скількох нотах пісні було чути ваш голос, точно чи ні.';

  @override
  String get evolutionNow => 'Зараз, ще не збережено';

  @override
  String get evolutionUnsaved => 'Збережіть сесію, щоб зберегти запис.';

  @override
  String get evolutionCounts => 'Враховується в лінії тенденції';

  @override
  String get evolutionHear => 'Слухати запис';

  @override
  String get evolutionEmpty => 'Поки нічого показати';

  @override
  String get evolutionEmptyDo =>
      'Заспівайте цю пісню та збережіть сесію, щоб почати графік.';

  @override
  String get evolutionNoData =>
      'Сесії цього користувача старі, у них немає цього показника.';

  @override
  String get apartIncomplete => 'Поза лінією: пісню не доспівано до кінця';

  @override
  String get apartChanged => 'Поза лінією: інша тональність або темп';

  @override
  String get apartOffBoard => 'Поза лінією: були пропуски, тому поза таблицею';

  @override
  String get apartOldCount => 'Поза лінією: бали рахувалися інакше';

  @override
  String get oddNoVoice => 'Поза лінією: голосу майже не було чути';

  @override
  String get oddFarBelow => 'Поза лінією: набагато нижче за сусідні сесії';

  @override
  String get scaleRest => 'Пауза для вдиху';

  @override
  String get scaleRestHint =>
      'Між повторами. Гами, що відрізняються лише цим, потрапляють в одну таблицю';

  @override
  String scaleRestTitle(String s) {
    return 'пауза $s';
  }

  @override
  String get soundMode => 'Режим звуку';

  @override
  String get soundShared => 'Звичайний Windows';

  @override
  String get soundExclusive => 'Монопольний Windows';

  @override
  String get soundSharedHint =>
      'Звук іде через Windows разом з іншими програмами. У цьому режимі твій голос у навушниках запізнюється найбільше';

  @override
  String get soundExclusiveHint =>
      'Рекомендований, щоб чути свій голос у навушниках з малою затримкою. Поки він використовується, інші програми лишаються без звуку';

  @override
  String get soundAsioHint =>
      'Для звукових карт із власним драйвером ASIO. Якщо мікрофон і навушники на різних картах, через деякий час може з’явитися шипіння: тоді використовуй монопольний';

  @override
  String get soundRetry => 'Спробувати ще раз';

  @override
  String get soundFallback =>
      'Режим звуку, вибраний у налаштуваннях, не відкрився; використовую звичайний Windows.';

  @override
  String get soundBlock => 'Розмір блоку';

  @override
  String get soundBlockHint =>
      'Що менший, то менша затримка. Якщо чути шипіння або клацання, збільш його. Після зміни відкалібруй звук';

  @override
  String soundSamples(String n) {
    return 'Семплів: $n';
  }

  @override
  String get asioDriver => 'Драйвер ASIO';

  @override
  String get asioPanel => 'Панель драйвера';

  @override
  String get asioPanelHint =>
      'У ній вибирають мікрофон і вихід для співу. Увімкни лише по одному';

  @override
  String get asioPanelOpen => 'Відкрити';

  @override
  String get asioPanelFailed =>
      'Драйвер не завантажено. Вибери режим ASIO ще раз і спробуй знову.';

  @override
  String get asioMissing => 'Драйвер ASIO не встановлено';

  @override
  String get asioMissingHint =>
      'ASIO4ALL безкоштовний і працює майже з будь-якою звуковою картою. Після встановлення цей екран сам його розпізнає';

  @override
  String get asioDownload => 'Завантажити ASIO4ALL';

  @override
  String get outputPlaybackOnly =>
      'Лише для прослуховування записів. Під час співу діє вихід, вибраний у панелі драйвера';

  @override
  String get soundAsio => 'ASIO (для досвідчених)';

  @override
  String get errSoundMode => 'Режим звуку не відкрився';

  @override
  String errSoundModeDo(String detail) {
    return 'Закрий інші програми, які використовують мікрофон або вихід. Поки цей екран відкритий, я продовжую спроби; під час співу використовую звичайний Windows. ($detail)';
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
