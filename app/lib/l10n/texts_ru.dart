// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class TextsRu extends Texts {
  TextsRu([String locale = 'ru']) : super(locale);

  @override
  String get sectionLibrary => 'Песни';

  @override
  String get sectionRecordings => 'Записи';

  @override
  String get sectionScores => 'Очки';

  @override
  String get sectionSettings => 'Настройки';

  @override
  String get currentSinger => 'Текущий пользователь';

  @override
  String removedOld(String count) {
    return 'Чтобы уложиться в лимит, я удалил самые старые записи: $count.';
  }

  @override
  String get sessionSaved => 'Сессия сохранена.';

  @override
  String get space => 'Пробел';

  @override
  String get keyChoose => 'выбрать';

  @override
  String get keySinger => 'пользователь';

  @override
  String get keyListen => 'слушать';

  @override
  String get keyListenRecording => 'послушать запись';

  @override
  String get keyDelete => 'удалить';

  @override
  String get keyRemove => 'убрать';

  @override
  String get keyBack => 'назад';

  @override
  String get keyRecords => 'рекорды';

  @override
  String get keyHistory => 'история';

  @override
  String get keyPause => 'пауза';

  @override
  String get keyLine => 'строка';

  @override
  String get keyYourVoice => 'твой голос';

  @override
  String get keyMusic => 'музыка';

  @override
  String get keyOriginal => 'оригинальный голос';

  @override
  String get keyEffects => 'эффекты';

  @override
  String get keyAdjust => 'настроить';

  @override
  String get keyExport => 'экспорт';

  @override
  String get keyCategory => 'категория';

  @override
  String get keyCategories => 'категории';

  @override
  String get keySetting => 'параметр';

  @override
  String get keySettings => 'настройки';

  @override
  String get keyCalibrate => 'калибровать';

  @override
  String get keyNextField => 'следующее поле';

  @override
  String get keyRecord => 'записывать';

  @override
  String get keyContinue => 'продолжить';

  @override
  String get keySing => 'петь';

  @override
  String get keyTone => 'тональность';

  @override
  String get keySpeed => 'темп';

  @override
  String get keyChangeSong => 'сменить песню';

  @override
  String get keyOpen => 'открыть';

  @override
  String get keySearch => 'искать';

  @override
  String get keySave => 'сохранить';

  @override
  String get keySaveOff => 'сохранить вне таблицы';

  @override
  String get keyDiscard => 'отбросить';

  @override
  String get keySingAgain => 'спеть снова';

  @override
  String get keyToLibrary => 'назад к песням';

  @override
  String get keySaveAndBack => 'сохранить и вернуться';

  @override
  String get keyLouder => 'громче';

  @override
  String get keyStop => 'остановить';

  @override
  String get keyChooseSinger => 'выбрать пользователя';

  @override
  String get keyNewSinger => 'новый пользователь';

  @override
  String get music => 'Музыка';

  @override
  String get originalVoice => 'Оригинальный голос';

  @override
  String get yourVoice => 'Твой голос';

  @override
  String get muted => 'без звука';

  @override
  String get pause => 'Пауза';

  @override
  String get goOn => 'Продолжить';

  @override
  String get cancel => 'Отмена';

  @override
  String get back => 'Назад';

  @override
  String get close => 'Закрыть';

  @override
  String get tryAgain => 'Попробовать снова';

  @override
  String get delete => 'Удалить';

  @override
  String get remove => 'Убрать';

  @override
  String get change => 'Изменить';

  @override
  String get choose => 'Выбрать';

  @override
  String get start => 'Начать';

  @override
  String get repeat => 'Повторить';

  @override
  String get everyone => 'Все';

  @override
  String singerPicked(String name, String count) {
    return 'Пользователь: $name ($count)';
  }

  @override
  String get singerSearch => 'Найти пользователя';

  @override
  String get singerNotFound => 'Нет пользователя с таким именем';

  @override
  String get singersAway => 'Больше нет в разделе «Пользователи»';

  @override
  String get keySingerList => 'список пользователей';

  @override
  String get noSinger => 'Без пользователя';

  @override
  String toneShort(String tone) {
    return 'тональность $tone';
  }

  @override
  String get audioIsBack => 'Звук вернулся. Нажми Пробел, чтобы продолжить.';

  @override
  String get micLevel => 'Уровень микрофона';

  @override
  String get step1 => 'Кто поёт';

  @override
  String get step2 => 'Песня';

  @override
  String get step3 => 'Перед пением';

  @override
  String get errUnknown => 'Что-то пошло не так';

  @override
  String get errNoMic => 'Микрофон не найден';

  @override
  String get errNoMicDo => 'Подключи микрофон и попробуй снова.';

  @override
  String get errNoOutput => 'Аудиовыход не найден';

  @override
  String get errNoOutputDo => 'Подключи наушники или колонки и попробуй снова.';

  @override
  String get errAudio => 'Микрофон или аудиовыход не открылся';

  @override
  String errAudioDo(String detail) {
    return 'Закрой другие программы, которые могут использовать звук, и попробуй снова. ($detail)';
  }

  @override
  String get errSong => 'Не удалось прочитать файл этой песни';

  @override
  String get errSongDo => 'Её .txt не открывается или не в формате UltraStar.';

  @override
  String errSongLine(String line) {
    return 'В строке $line её .txt есть ошибка.';
  }

  @override
  String get errMusicMissing => 'Звука этой песни нет в папке';

  @override
  String get errMusicMissingDo =>
      '.txt указывает на файл, которого нет рядом с ним.';

  @override
  String get errMusic => 'Не удалось открыть звук этой песни';

  @override
  String errMusicDo(String detail) {
    return 'Файл может быть повреждён или в неизвестном формате. ($detail)';
  }

  @override
  String get errName => 'Нет имени';

  @override
  String get errNameDo => 'Введите имя пользователя.';

  @override
  String get errNewer => 'Твои данные из более новой версии';

  @override
  String get errNewerDo => 'Обнови Kara-o-que?, чтобы открыть их.';

  @override
  String get errStorage => 'Не удалось сохранить или прочитать данные';

  @override
  String errStorageDo(String detail) {
    return 'Проверь свободное место на диске. ($detail)';
  }

  @override
  String get errTool => 'Для смены тональности нужен UVR';

  @override
  String get errToolDo =>
      'Установи Ultimate Vocal Remover на этот компьютер или пой в оригинальной тональности.';

  @override
  String get errTone => 'Не удалось сменить тональность';

  @override
  String errToneDo(String detail) {
    return 'Пой в оригинальной тональности или попробуй снова. ($detail)';
  }

  @override
  String get errCancelled => 'Отменено';

  @override
  String get errCancelledDo => 'Ничего не изменилось.';

  @override
  String get errVoice => 'Нет файла записи';

  @override
  String get errVoiceDo =>
      'Записанного голоса больше нет в папке. Очки остаются в истории.';

  @override
  String get errExport => 'Не удалось экспортировать';

  @override
  String errExportDo(String detail) {
    return 'Проверь свободное место и папку экспорта. ($detail)';
  }

  @override
  String get errNotHeard => 'Микрофон не услышал звуки';

  @override
  String get errNotHeardDo =>
      'Приложи наушник к микрофону, сделай громче и попробуй снова.';

  @override
  String get songRecord => 'Рекорд песни';

  @override
  String get goldenNotes => 'Золотые ноты';

  @override
  String get openingSong => 'Открываю песню…';

  @override
  String get recordMyVoice => 'Записывать мой голос';

  @override
  String recordLimit(String mb, String count) {
    return 'Лимит $mb МБ: при сохранении я удаляю самые старые записи ($count).';
  }

  @override
  String get recordHint =>
      'Сохраняет твой голос без музыки, чтобы послушать потом.';

  @override
  String get volumes => 'ГРОМКОСТЬ';

  @override
  String get guideHint => 'Тихая подсказка на фоне';

  @override
  String get noVocal => 'У этой песни нет отделённого голоса';

  @override
  String get deviceFallback =>
      'Устройство из настроек не подключено; использую устройство Windows по умолчанию.';

  @override
  String get changeSong => 'Сменить песню';

  @override
  String get sing => 'Петь';

  @override
  String get tone => 'Тональность';

  @override
  String get toneOriginal => 'Оригинал';

  @override
  String toneValue(String tone) {
    return '$tone полутона';
  }

  @override
  String toneValueOne(String tone) {
    return '$tone полутон';
  }

  @override
  String get toneHint =>
      'Ниже или выше; не в оригинале очки остаются только в истории';

  @override
  String get toneSlow =>
      'В первый раз в этой тональности подготовка занимает около минуты';

  @override
  String get toneNoTool => 'Нужен установленный Ultimate Vocal Remover';

  @override
  String preparingTone(String tone) {
    return 'Готовлю песню в тональности $tone…';
  }

  @override
  String get speed => 'Темп';

  @override
  String get speedOriginal => 'Оригинал';

  @override
  String speedValue(String percent) {
    return '$percent%';
  }

  @override
  String get speedHint =>
      'Медленнее или быстрее; не в оригинале очки остаются только в истории';

  @override
  String get speedSlow =>
      'В первый раз в этом темпе подготовка занимает около минуты';

  @override
  String speedShort(String percent) {
    return 'темп $percent%';
  }

  @override
  String preparingSpeed(String percent) {
    return 'Готовлю песню в темпе $percent%…';
  }

  @override
  String preparingBoth(String tone, String percent) {
    return 'Готовлю песню в тональности $tone и темпе $percent%…';
  }

  @override
  String get changedOffBoard =>
      'Тональность или темп изменены: только в истории, вне таблицы';

  @override
  String get filterAll => 'Все';

  @override
  String get filterReady => 'Готовые';

  @override
  String get filterDuets => 'Дуэты';

  @override
  String get filterNever => 'Не петые';

  @override
  String get filterRecord => 'С рекордом';

  @override
  String get songBroken => 'В .txt этой песни ошибка, и она не открывается.';

  @override
  String get songNoAudio => 'Звука этой песни нет в её папке.';

  @override
  String get searchingSongs => 'Ищу песни…';

  @override
  String get searchHint => 'Поиск по названию, исполнителю или тексту (Ctrl+F)';

  @override
  String get noSongs => 'Песен пока нет';

  @override
  String noSongsDetail(String folders) {
    return 'Положи песни UltraStar (.txt и звук) в:\n$folders';
  }

  @override
  String get searchAgain => 'Искать снова';

  @override
  String get nothingFound => 'Песни не найдены';

  @override
  String get colSong => 'ПЕСНЯ';

  @override
  String get colLength => 'ДЛИНА';

  @override
  String get colRecord => 'РЕКОРД';

  @override
  String get colState => 'СТАТУС';

  @override
  String get stateReady => 'Готова';

  @override
  String get stateNoSplit => 'Без отдельного голоса';

  @override
  String get stateNoAudio => 'Без звука';

  @override
  String get stateBroken => 'Ошибка в .txt';

  @override
  String duetBy(String artist) {
    return '$artist · дуэт';
  }

  @override
  String get incompleteSong => 'Песня не целиком';

  @override
  String jumped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ты пропускал $n раза',
      many: 'Ты пропускал $n раз',
      few: 'Ты пропускал $n раза',
      one: 'Ты пропустил отрывок',
    );
    return '$_temp0';
  }

  @override
  String get practice => 'Тренировка';

  @override
  String newRecord(String name) {
    return 'Новый рекорд: $name';
  }

  @override
  String get completeSong => 'Вся песня';

  @override
  String aboveRecord(String difference, String best) {
    return '+$difference к прежнему рекорду ($best)';
  }

  @override
  String belowRecord(String difference, String best) {
    return '$difference до твоего рекорда ($best)';
  }

  @override
  String get notesInTune => 'Чистые ноты';

  @override
  String get golden => 'Золотые';

  @override
  String get partSung => 'Спетая часть';

  @override
  String get toLibrary => 'Назад к песням';

  @override
  String get saveOn => 'Сохранить в таблицу';

  @override
  String get save => 'Сохранить';

  @override
  String get saveOff => 'Сохранить вне таблицы';

  @override
  String get discard => 'Отбросить';

  @override
  String get singAgain => 'Спеть снова';

  @override
  String get saving => 'Сохранение…';

  @override
  String get savedBoth => 'Очки и запись сохранены.';

  @override
  String get savedScore => 'Очки сохранены.';

  @override
  String get saveBothHint =>
      'Сохранение оставляет очки и запись твоего голоса.';

  @override
  String get saveScoreHint =>
      'В этот раз запись не велась; сохранение оставит очки.';

  @override
  String get none => 'Нет';

  @override
  String ofTotal(String part, String total) {
    return '$part из $total';
  }

  @override
  String get noGolden => 'В этой песне их нет';

  @override
  String ofYourPoints(String points) {
    return '$points твоих очков';
  }

  @override
  String get averageTuning => 'Средняя точность';

  @override
  String get noNoteInTune => 'Ни одной чистой ноты';

  @override
  String get wellCentered => 'Точно в центре';

  @override
  String get nearCenter => 'Близко к центру';

  @override
  String get onTheEdge => 'На краю нот';

  @override
  String get bestLine => 'Лучшая строка';

  @override
  String get noneYet => 'Пока нет';

  @override
  String get length => 'Длина';

  @override
  String get wholeSong => 'Вся песня';

  @override
  String get stoppedEarly => 'Остановлена до конца';

  @override
  String get songScores => 'ОЧКИ ЭТОЙ ПЕСНИ';

  @override
  String get nobodyYet => 'Никто ещё не спел эту песню целиком.';

  @override
  String get pointsCaps => 'ОЧКИ';

  @override
  String get recordingNow => 'запись';

  @override
  String get recordingFailed => 'запись не удалась';

  @override
  String goldenCount(String hit, String total) {
    return 'Золотые $hit / $total';
  }

  @override
  String get perfect => 'Идеально!';

  @override
  String get great => 'Отлично!';

  @override
  String get good => 'Хорошо!';

  @override
  String get almost => 'Почти!';

  @override
  String get enterShowsResult => 'Enter показывает результат';

  @override
  String get audioOff => 'Звук отключился';

  @override
  String get paused => 'Пауза';

  @override
  String get audioOffDetail =>
      'Микрофон или аудиовыход отключился. Подключи снова: песня продолжится с начала строки.';

  @override
  String get stopDetail =>
      'Песня, остановленная на середине, остаётся в истории, но не считается рекордом.';

  @override
  String get nothingSung => 'Ты ещё ничего не спел.';

  @override
  String get discardAndLeave => 'Отбросить и выйти';

  @override
  String get leave => 'Выйти';

  @override
  String get saveAndLeave => 'Сохранить и выйти';

  @override
  String get restart => 'Начать заново';

  @override
  String get whoSings => 'Кто поёт?';

  @override
  String toSing(String title, String artist) {
    return 'Чтобы спеть $title, $artist.';
  }

  @override
  String sessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n сессии',
      many: '$n сессий',
      few: '$n сессии',
      one: '1 сессия',
      zero: 'Ещё не пел',
    );
    return '$_temp0';
  }

  @override
  String sessionsAndRecord(String sessions, String record) {
    return '$sessions · рекорд $record';
  }

  @override
  String get newSinger => 'Новый пользователь';

  @override
  String get newUserAccount =>
      'Каждый поёт со своей учётной записью: результаты хранятся в ней и могут попасть в мировой рейтинг. Там виден только логин, никогда email.';

  @override
  String get newUserMany =>
      'В отличие от большинства программ, здесь несколько человек могут оставаться в системе одновременно, каждый в своей учётной записи. Каждый входит один раз; потом перед пением достаточно выбрать свою карточку, никого не выводя из системы.';

  @override
  String get guest => 'Гость';

  @override
  String get guestHint => 'Без учётной записи · только в истории';

  @override
  String get guestOffBoard =>
      'Гость: результат остаётся только в истории, вне любого рейтинга';

  @override
  String get country => 'Страна';

  @override
  String get countryHint =>
      'Флаг появляется рядом с вашим именем в мировом рейтинге';

  @override
  String get countrySearch => 'Найти страну';

  @override
  String get countryNone => 'Без страны';

  @override
  String accountTitle(String name) {
    return 'Учётная запись $name';
  }

  @override
  String get accountHint =>
      'Логин, email, пароль, страна или удаление учётной записи';

  @override
  String get accountEdit => 'Изменить учётную запись';

  @override
  String get accountUsername => 'Сменить логин';

  @override
  String accountUsernameDone(String name) {
    return 'Теперь вы $name в мировом рейтинге, и в старых результатах тоже.';
  }

  @override
  String get accountEmail => 'Сменить email';

  @override
  String accountEmailIntro(String email) {
    return 'Сейчас: $email. Мы отправим ссылку на новый email (и ещё одну на текущий); смена вступит в силу только после подтверждения.';
  }

  @override
  String get accountNewEmail => 'Новый email';

  @override
  String get accountEmailSend => 'Отправить ссылку';

  @override
  String accountEmailSent(String email) {
    return 'Ссылка отправлена на $email. Пока вы не подтвердите, учётная запись остаётся на текущем email.';
  }

  @override
  String get accountPassword => 'Сменить пароль';

  @override
  String get accountCurrentPassword => 'Текущий пароль';

  @override
  String get accountNewPassword => 'Новый пароль';

  @override
  String get accountPasswordDone => 'Пароль изменён.';

  @override
  String get accountSamePassword => 'Новый пароль совпадает с текущим.';

  @override
  String get accountDelete => 'Удалить учётную запись';

  @override
  String get accountDeleteHint =>
      'Удаляет учётную запись и все ваши результаты из мирового рейтинга. Отменить нельзя';

  @override
  String get accountDeleteGo => 'Удалить';

  @override
  String accountDeleteAsk(String name) {
    return 'Удалить учётную запись $name?';
  }

  @override
  String get accountDeleteDetail =>
      'Учётная запись, логин и все результаты и записи голоса, отправленные в мировой рейтинг, удаляются навсегда. На этом компьютере пользователь остаётся, с историей и записями, но без учётной записи.';

  @override
  String get accountDeletePassword => 'Введите пароль для подтверждения.';

  @override
  String get accountDeleted =>
      'Учётная запись удалена. Пользователь остаётся на этом компьютере, без учётной записи.';

  @override
  String get forgotPassword => 'Забыли пароль';

  @override
  String get forgotIntro =>
      'Введите email учётной записи. Мы отправим код, чтобы вы задали новый пароль прямо здесь.';

  @override
  String get forgotSend => 'Отправить код';

  @override
  String forgotSent(String email) {
    return 'Если у $email есть учётная запись, код придёт через минуту (проверьте и спам). Введите код и новый пароль.';
  }

  @override
  String get forgotCode => 'Код из письма';

  @override
  String get forgotResend => 'Отправить снова';

  @override
  String get forgotWrongCode =>
      'Неверный или просроченный код. Проверьте его или запросите новый.';

  @override
  String get forgotDone => 'Пароль изменён. Войдите с новым паролем.';

  @override
  String get support => 'Поддержать проект';

  @override
  String get supportHint =>
      'Kara-o-que? бесплатна. Если хотите помочь, откроется страница Ko-fi в браузере';

  @override
  String get name => 'Имя';

  @override
  String get register => 'Добавить';

  @override
  String get noRecordings => 'Записей пока нет';

  @override
  String get noRecordingsDetail =>
      'Включи «Записывать мой голос» перед пением.';

  @override
  String get deleteRecording => 'Удалить запись?';

  @override
  String deleteRecordingDetail(String title, String when) {
    return '$title, $when. Файл исчезнет навсегда; очки останутся в истории.';
  }

  @override
  String sungFor(String time) {
    return 'Спето $time';
  }

  @override
  String get lostSong => 'Песни нет';

  @override
  String get lostTip =>
      'Этой песни больше нет на компьютере. Откройте запись, чтобы вернуть песню или послушать только голос.';

  @override
  String get lostUnknown =>
      'Программа не знает, из какой версии на USDB взята эта песня, поэтому не может её скачать. Можно послушать только голос.';

  @override
  String get cantOpen => 'Не открывается';

  @override
  String get openingRecording => 'Открываю запись…';

  @override
  String get escGoesBack => 'Esc возвращает к списку';

  @override
  String get effectsOn => 'Эффекты включены';

  @override
  String get effectsOff => 'Эффекты выключены';

  @override
  String gainNow(String db) {
    return 'Громкость записанного голоса: $db дБ';
  }

  @override
  String songGainNow(String db) {
    return 'Только эта песня: $db дБ';
  }

  @override
  String get outputLost =>
      'Аудиовыход отключился. Подключи его снова, чтобы продолжить.';

  @override
  String get musicChanged =>
      'Звук песни изменился после записи: голос может быть смещён.';

  @override
  String get voiceEffects => 'Эффекты голоса';

  @override
  String get voiceEffectsHint =>
      'Работают при прослушивании и экспорте. Записанный файл не меняется.';

  @override
  String get voiceGain => 'Громкость записанного голоса';

  @override
  String get voiceGainHint => 'Для всех записей';

  @override
  String get songGain => 'Громкость только для этой песни';

  @override
  String get songGainHint =>
      'Добавляется к общей громкости, для этого пользователя';

  @override
  String get reverb => 'Реверберация';

  @override
  String get reverbHint => 'Эхо помещения';

  @override
  String get room => 'Помещение';

  @override
  String get roomSmall => 'Маленькая комната';

  @override
  String get roomStage => 'Сцена';

  @override
  String get roomChurch => 'Церковь';

  @override
  String get compression => 'Компрессия';

  @override
  String get compressionHint => 'Сближает тихие и громкие места';

  @override
  String get low => 'Низкие';

  @override
  String get mid => 'Средние';

  @override
  String get high => 'Высокие';

  @override
  String get lowCut => 'Срезать низкий гул';

  @override
  String get lowCutHint => 'Убирает удары и вибрации микрофона';

  @override
  String get export => 'Экспорт';

  @override
  String get exported => 'Экспортировано';

  @override
  String get exportWhat => 'Что экспортировать';

  @override
  String get exportFormat => 'Формат';

  @override
  String get voiceAndMusic => 'Голос и музыка';

  @override
  String get voiceOnly => 'Только голос';

  @override
  String get fileVoiceAndMusic => 'голос и музыка';

  @override
  String get fileVoiceOnly => 'только голос';

  @override
  String get exportHint =>
      'Выходит так, как звучит сейчас, с текущими громкостями и эффектами.';

  @override
  String get video => 'Видео';

  @override
  String get fileVideo => 'видео';

  @override
  String get videoFps => 'Кадров в секунду';

  @override
  String get videoFpsHint =>
      '30: файл меньше и готов раньше; 60: движение плавнее';

  @override
  String get videoHint =>
      'Кривая, текст и очки, с текущими громкостями и эффектами. Займёт несколько минут.';

  @override
  String get errVideoTool => 'Для экспорта видео нужен UVR';

  @override
  String get errVideoToolDo =>
      'Программа, которая создаёт MP4, входит в Ultimate Vocal Remover. Установи UVR 6 на этот компьютер.';

  @override
  String timeLeft(String time) {
    return 'осталось $time';
  }

  @override
  String get showInFolder => 'Показать в папке';

  @override
  String get records => 'Рекорды';

  @override
  String get history => 'История';

  @override
  String get noRecords => 'Рекордов пока нет';

  @override
  String get noRecordsDetail => 'Спой песню целиком, чтобы попасть в таблицу.';

  @override
  String get noSessions => 'Сессий пока нет';

  @override
  String get noSessionsDetail =>
      'Каждый раз, когда ты поёшь и сохраняешь, это появляется здесь.';

  @override
  String get recordingWasDeleted => 'Запись этой сессии удалена.';

  @override
  String get sessionNotRecorded => 'Эта сессия не записывалась.';

  @override
  String get incomplete => 'Не целиком';

  @override
  String get offScores => 'Вне таблицы';

  @override
  String get oldCount => 'Старый подсчёт';

  @override
  String get hasRecording => 'Есть запись';

  @override
  String get catAudio => 'Звук';

  @override
  String get catMicrophone => 'Микрофон и распознавание';

  @override
  String get catVoice => 'Голос и эффекты';

  @override
  String get catVolumes => 'Начальная громкость';

  @override
  String get catRecordings => 'Записи';

  @override
  String get catSongs => 'Песни и разделение';

  @override
  String get catLook => 'Вид и язык';

  @override
  String get catSingers => 'Пользователи';

  @override
  String get noSingers => 'Пользователей пока нет';

  @override
  String get microphone => 'Микрофон';

  @override
  String get output => 'Аудиовыход';

  @override
  String get systemDefault => 'По умолчанию в Windows';

  @override
  String get deviceOff =>
      'Сейчас не подключено; использую устройство Windows по умолчанию';

  @override
  String get delay => 'Компенсация задержки';

  @override
  String get delayHint =>
      'Время от выхода звука до возвращения твоего голоса. Измерь его через «Калибровать звук».';

  @override
  String delayMeasured(String when) {
    return 'Измерено $when';
  }

  @override
  String get calibrate => 'Калибровать звук';

  @override
  String get calibrateHint => 'Измеряет задержку с наушником у микрофона';

  @override
  String get calibrateSteps =>
      'Приложи одну сторону наушников к микрофону и оставь громкость Windows на обычном уровне. Я буду 14 секунд играть короткие звуки. Соблюдай тишину.';

  @override
  String get calibrating => 'Измеряю. Соблюдай тишину и не двигай наушники.';

  @override
  String calibrated(String heard, String played) {
    return 'Микрофон услышал $heard из $played звуков, и задержка была стабильной.';
  }

  @override
  String calibrationShaky(String heard, String played) {
    return 'Микрофон услышал $heard из $played звуков, но задержка менялась. Приложи наушники ближе и повтори.';
  }

  @override
  String get useThis => 'Использовать это значение';

  @override
  String get sameVolume => 'Одинаковая громкость для всех песен';

  @override
  String get sameVolumeHint => 'Выравнивает песни, записанные громче или тише';

  @override
  String get micHeard => 'Слышу твой голос';

  @override
  String get micQuiet => 'Ниже минимальной громкости: считается тишиной';

  @override
  String get sensitivity => 'Чувствительность микрофона';

  @override
  String get sensitivityHint =>
      'Минимальная громкость, чтобы считаться голосом. Ниже — слышит более тихие звуки.';

  @override
  String get anyOctave => 'Принимать любую октаву';

  @override
  String get anyOctaveHint => 'Та же нота ниже или выше тоже засчитывается';

  @override
  String get whenSinging => 'ПРИ ПЕНИИ';

  @override
  String get whenListening => 'ПРИ ПРОСЛУШИВАНИИ ЗАПИСЕЙ';

  @override
  String get recordByDefault => 'Начинать с включённой записью';

  @override
  String get recordByDefaultHint => 'Можно изменить перед каждой песней';

  @override
  String get spaceLimit => 'Место для записей';

  @override
  String spaceLimitHint(String mb) {
    return 'Занято $mb МБ. При превышении лимита удаляются самые старые.';
  }

  @override
  String get recordingsFolder => 'Папка записей';

  @override
  String get exportFolder => 'Папка экспорта';

  @override
  String get songFolders => 'Папка песен';

  @override
  String get songFolder => 'Папка песен';

  @override
  String get addFolder => 'Добавить папку';

  @override
  String get addFolderHint =>
      'Папка с песнями UltraStar; вложенные папки тоже учитываются';

  @override
  String get lastFolder => 'Нужна хотя бы одна папка с песнями.';

  @override
  String get removeFolder => 'Убрать эту папку из списка?';

  @override
  String removeFolderDetail(String path) {
    return '$path\nС диска ничего не удаляется.';
  }

  @override
  String get uvrMissing => 'Отделяет голос от музыки и меняет тональность';

  @override
  String get installed => 'Установлен';

  @override
  String get notInstalled => 'Не установлен';

  @override
  String get language => 'Язык';

  @override
  String get systemLanguage => 'Как в Windows';

  @override
  String get fullScreen => 'Полный экран';

  @override
  String get fullScreenHint => 'F11 переключает на любом экране';

  @override
  String get version => 'Версия';

  @override
  String removeSinger(String name) {
    return 'Выйти и убрать $name из списка?';
  }

  @override
  String get removeSingerDetail =>
      'Очки и записи сохраняются. Добавив то же имя, всё вернёшь.';

  @override
  String get removeAccountDetail =>
      'Выходит из учётной записи на этом компьютере и убирает пользователя из списка. Результаты и записи сохраняются и вернутся, когда вы снова войдёте в эту учётную запись.';

  @override
  String deviceOn(String name) {
    return 'Подключено: $name';
  }

  @override
  String deviceGone(String name) {
    return 'Отключено: $name';
  }

  @override
  String get keyOriginalCurve => 'кривая оригинала';

  @override
  String get keyDiagnostics => 'диагностика';

  @override
  String get originalShown => 'Кривая оригинального голоса показана';

  @override
  String get originalHidden => 'Кривая оригинального голоса скрыта';

  @override
  String get showOriginal => 'Показывать кривую оригинального голоса';

  @override
  String get showOriginalHint =>
      'C переключает во время песни; работает и для записей';

  @override
  String get cover => 'Покрытие';

  @override
  String get showMomentum => 'Показывать приборы разгона и покрытия';

  @override
  String get showMomentumHint =>
      'Разгон растёт с каждым попаданием в блок и падает с каждой ошибкой. Покрытие — какую часть последних блоков вы спели чисто. Они не меняют очки';

  @override
  String get difficulty => 'Сложность приборов';

  @override
  String get difficultyEasy => 'Легко';

  @override
  String get difficultyMedium => 'Средне';

  @override
  String get difficultyHard => 'Сложно';

  @override
  String get difficultyHint =>
      'Действует со следующей песни и сохраняется вместе с сессией. Чем сложнее, тем чище нужно петь для роста и тем дороже ошибка. Не меняет очки';

  @override
  String get gaugeSize => 'Размер приборов';

  @override
  String get gaugeSizeHint => 'Действует при пении и при прослушивании записей';

  @override
  String get gaugeSmall => 'Маленький';

  @override
  String get gaugeMedium => 'Средний';

  @override
  String get gaugeLarge => 'Большой';

  @override
  String get momentumCold => 'Холодно';

  @override
  String get momentumWarm => 'Разогрев';

  @override
  String get momentumHot => 'В ударе';

  @override
  String get momentumFire => 'Огонь!';

  @override
  String bestMomentum(String count, String level) {
    return 'Лучший разгон: $count ($level)';
  }

  @override
  String get momentumRecord => 'Личный рекорд!';

  @override
  String get perfectRun => 'Ни одного промаха!';

  @override
  String get diagQuiet => 'Слишком тихо';

  @override
  String get diagNoise => 'Не периодичный';

  @override
  String get diagVoice => 'Есть высота';

  @override
  String get diagTooShort => 'Слишком коротко';

  @override
  String get diagLevel => 'Громкость';

  @override
  String get diagPeriod => 'Периодичность';

  @override
  String diagLimit(String value, String limit) {
    return '$value (предел $limit)';
  }

  @override
  String get diagAnalyzing => 'Оригинальный голос: анализ…';

  @override
  String get diagNoOriginal =>
      'Оригинальный голос: у этой песни нет отделённого голоса';

  @override
  String diagCoverage(String part) {
    return '$part голоса имеет высоту при этих пределах';
  }

  @override
  String diagLatency(String input, String output, String delay) {
    return 'Windows: вход $input мс, выход $output мс · задержка $delay мс';
  }

  @override
  String diagFaults(String output, String mic) {
    return 'Пропуски: $output на выходе, $mic в микрофоне';
  }

  @override
  String get diagNoFaults => 'Пропусков звука нет';

  @override
  String diagStalls(String count) {
    return 'Зависания экрана (больше 0,1 с): $count';
  }

  @override
  String get diagNoStalls => 'Экран не зависал';

  @override
  String diagPeak(String db) {
    return 'Пик в этой песне: $db дБ (0 = перегруз)';
  }

  @override
  String get diagClipped => 'Перегруз: уменьши усиление микрофона';

  @override
  String get addSongs => 'Добавить песни';

  @override
  String get keyAddSongs => 'добавить песни';

  @override
  String get addStep1 => 'Найди песню на USDB';

  @override
  String get addStep1Do =>
      'На сайте UltraStar есть ноты и текст. Скачай .txt (нужна бесплатная учётная запись).';

  @override
  String get addStep2 => 'Положи .txt во входящую папку';

  @override
  String get addStep3 => 'Подготовить';

  @override
  String get addStep3Do =>
      'Программа скачивает звук видео YouTube, указанного в .txt, и отделяет голос от минуса.';

  @override
  String get openUsdb => 'Открыть USDB';

  @override
  String get openInbox => 'Открыть папку';

  @override
  String prepareN(String count) {
    return 'Подготовить $count';
  }

  @override
  String get prepareNone => 'Нечего готовить';

  @override
  String get stopPreparing => 'Остановить';

  @override
  String get haveFolder => 'Уже есть песни UltraStar на этом компьютере?';

  @override
  String get addSongFolder => 'Добавить папку';

  @override
  String get inboxEmpty => 'Входящая папка пуста';

  @override
  String get inboxEmptyDo =>
      'Файлы .txt, которые ты туда положишь, появятся здесь.';

  @override
  String get issueNotASong => 'Это не песня UltraStar';

  @override
  String get issueNoVideo => 'Нет ссылки YouTube в теге #VIDEO';

  @override
  String get issueFolderExists => 'Папка с таким именем уже есть';

  @override
  String get prepWaiting => 'В очереди';

  @override
  String get prepReady => 'Готова к подготовке';

  @override
  String get prepDone => 'Готова к пению';

  @override
  String get stepStarting => 'Начинаю';

  @override
  String get stepDownloader => 'Скачиваю yt-dlp (24 МБ)';

  @override
  String get stepJsEngine => 'Скачиваю Deno (44 МБ)';

  @override
  String get stepModel => 'Скачиваю модель разделения (913 МБ)';

  @override
  String get stepDownloading => 'Скачиваю с YouTube';

  @override
  String get stepConverting => 'Преобразую звук';

  @override
  String get stepUpdating => 'Обновляю yt-dlp';

  @override
  String get stepLoadingModel => 'Загружаю модель разделения';

  @override
  String get stepSeparating => 'Отделяю голос';

  @override
  String get stepSaving => 'Сохраняю голос и минус';

  @override
  String leftMinutes(String n) {
    return 'осталось около $n мин';
  }

  @override
  String leftSeconds(String n) {
    return 'осталось около $n с';
  }

  @override
  String get uvrNeeded => 'Нет Ultimate Vocal Remover';

  @override
  String get uvrNeededDo =>
      'Он отделяет голос от музыки. Установи версию 6 и возвращайся.';

  @override
  String get uvrDownload => 'Страница UVR';

  @override
  String get searchAgainShort => 'Проверить снова';

  @override
  String get noticeTitle => 'Перед скачиванием';

  @override
  String get noticeText =>
      'Скачивай только песни, которые ты вправе использовать. Звук берётся с YouTube и остаётся на этом компьютере.';

  @override
  String get firstTimeTitle => 'В первый раз';

  @override
  String firstTimeText(String list) {
    return 'Программа скачает с официальных сайтов, проверяя каждый файл:\n$list';
  }

  @override
  String get firstTimeTools => '• yt-dlp и Deno, чтобы читать YouTube (68 МБ)';

  @override
  String get firstTimeModel =>
      '• модель, отделяющую голос (913 МБ, хранится в папке UVR)';

  @override
  String get continueAction => 'Продолжить';

  @override
  String prepFinished(String done, String failed) {
    return 'Подготовка завершена: готово $done, с проблемами $failed.';
  }

  @override
  String get prepRunningExit => 'Идёт подготовка песен';

  @override
  String get prepRunningExitDo =>
      'Если закрыть сейчас, она остановится. Текущая песня вернётся в очередь.';

  @override
  String get closeAnyway => 'Закрыть';

  @override
  String get closeProgram => 'Закрыть программу';

  @override
  String get separationModel => 'Модель разделения';

  @override
  String get separationModelHint =>
      'По умолчанию MB-Roformer-Kim. Другие модели ставятся через сам UVR.';

  @override
  String get loadingModels => 'Читаю модели UVR…';

  @override
  String defaultModel(String name) {
    return '$name (по умолчанию)';
  }

  @override
  String get errNoUvr => 'Нет Ultimate Vocal Remover';

  @override
  String get errNoUvrDo => 'Установи UVR 6, чтобы отделять голос от песен.';

  @override
  String get errFolderExists => 'Папка с таким именем уже есть';

  @override
  String get errFolderExistsDo => 'Переименуй .txt или существующую папку.';

  @override
  String get errDownload => 'Не удалось скачать с YouTube';

  @override
  String errDownloadDo(String detail) {
    return 'Проверь ссылку в теге #VIDEO. ($detail)';
  }

  @override
  String get errSeparation => 'UVR не отделил голос';

  @override
  String errSeparationDo(String detail) {
    return 'Попробуй снова или выбери другую модель. ($detail)';
  }

  @override
  String get errNoStems => 'Эта модель не отделяет голос';

  @override
  String errNoStemsDo(String detail) {
    return 'Выбери другую модель в Настройки > Песни. ($detail)';
  }

  @override
  String get errNetwork => 'Не удалось скачать';

  @override
  String errNetworkDo(String detail) {
    return 'Проверь интернет и попробуй снова; уже скачанное сохраняется. ($detail)';
  }

  @override
  String get errCorrupted => 'Скачанный файл не совпадает с официальным';

  @override
  String errCorruptedDo(String detail) {
    return 'Попробуй снова. ($detail)';
  }

  @override
  String get errDiskFull => 'Недостаточно места на диске';

  @override
  String errDiskFullDo(String detail) {
    return 'Освободи 1,1 ГБ на $detail.';
  }

  @override
  String get voiceHeard =>
      'Зелёный: детектор слышит твой голос (громкость и строгость). Красный: одно из них его заблокировало.';

  @override
  String get liveMonitor => 'Слышать мой голос в колонке';

  @override
  String get liveMonitorHint =>
      'Живой мониторинг через выход программы, с настройками «Голос и эффекты». Выключи, если у твоего микрофона уже есть свой мониторинг';

  @override
  String get liveMonitorVolume => 'Громкость мониторинга';

  @override
  String get listenMic => 'Слышать микрофон в наушниках';

  @override
  String get listenMicHint =>
      'Чистый голос, без эффектов, только пока открыт этот экран. Используйте наушники: через колонки голос возвращается в микрофон и свистит';

  @override
  String get listenWithFx => 'Слышать свой голос с эффектами';

  @override
  String get listenWithFxHint =>
      'Пойте и настраивайте эффекты ниже, слыша результат, только пока открыт этот экран. Используйте наушники. Громкость записанного голоса не меняет то, что вы слышите здесь';

  @override
  String get uvrReminderTitle => 'Ultimate Vocal Remover 6 не был установлен';

  @override
  String get dontRemind => 'Больше не напоминать';

  @override
  String get keyMonitor => 'голос в колонке';

  @override
  String get monitorName => 'Твой голос в колонке';

  @override
  String get voiceFile => 'Голос из файла вместо микрофона (тест)';

  @override
  String get voiceFileHint =>
      'Для сравнения версий: песня играет, а голос из файла измеряется, как будто он идёт с микрофона. Используй голос, экспортированный без эффектов и начинающийся вместе с песней. Ничего не записывается и не сохраняется.';

  @override
  String get voiceFilePick => 'Выбрать файл';

  @override
  String voiceFileBadge(String name) {
    return 'Тест: голос из $name (не сохраняется)';
  }

  @override
  String get voiceFileLoading => 'Открываю файл...';

  @override
  String get voiceFileVolume => 'Голос из файла';

  @override
  String get keyGreenHits => 'цвета попаданий';

  @override
  String get greenHitsOn => 'Цвета попаданий: вкл.';

  @override
  String get greenHitsOff => 'Цвета попаданий: выкл.';

  @override
  String get greenHits => 'Цвета попаданий';

  @override
  String get greenHitsHint =>
      'Там, где вы попадаете, блок и кривая переходят от оранжевого (полполутона от ноты) к зелёному (0,1 или меньше). Выкл.: блок становится зелёным, кривая остаётся белой. Очки не меняются. L переключает во время песни';

  @override
  String get curveGap => 'Соединять короткие разрывы кривой';

  @override
  String get curveGapHint =>
      'Разрывы распознавания до этой длины соединяются; 0 = кривая рвётся на каждом разрыве. Не меняет оценку';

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
    return 'SwiftF0 $yin · мин. громкость $gate дБ · окно $window · $low–$high Гц · $rate/с · попадание ±$tol · задержка $delay мс · октава $fold';
  }

  @override
  String get foldOn => 'да';

  @override
  String get foldOff => 'нет';

  @override
  String get catOnline => 'Мировой рейтинг';

  @override
  String get onlineIntro =>
      'Каждый пользователь входит в свою учётную запись на экране «Кто поёт?» (E — войти, C — создать), и на этом компьютере несколько человек могут быть каждый в своей учётной записи. Подходящие результаты попадают в мировой рейтинг, всегда с записью голоса, когда вы выбираете (на экране результата или в Истории), или все автоматически. Там виден только логин, никогда email, а послушать может любой, у кого есть учётная запись. Чтобы изменить учётную запись или выйти из неё, откройте Настройки > Пользователи.';

  @override
  String get onlineSignIn => 'Войти';

  @override
  String get onlineSignInHint => 'У меня уже есть учётная запись';

  @override
  String get onlineSignUp => 'Создать учётную запись';

  @override
  String get onlineSignUpHint => 'Почта, пароль и публичное имя пользователя';

  @override
  String onlineAccount(String name) {
    return 'Учётная запись: $name';
  }

  @override
  String get onlineSignOut => 'Выйти';

  @override
  String get onlineSinger => 'Певец этой учётной записи';

  @override
  String get onlineSingerHint =>
      'Его результаты, которые идут в зачёт рекорда, можно отправить в мировой рейтинг';

  @override
  String get onlineNobody => 'Никто';

  @override
  String get onlineQueue => 'Очередь отправки';

  @override
  String onlineQueueHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n результатов ждут отправки',
      few: '$n результата ждут отправки',
      one: '1 результат ждёт отправки',
      zero: 'Ничего не ждёт',
    );
    return '$_temp0';
  }

  @override
  String get onlineSend => 'Отправить сейчас';

  @override
  String get onlineEmail => 'Почта';

  @override
  String get onlineEmailHint =>
      'Только для входа и восстановления пароля; в рейтинге не видна';

  @override
  String get onlinePassword => 'Пароль';

  @override
  String get onlinePasswordHint => 'Не меньше 8 символов';

  @override
  String get onlineUsername => 'Имя пользователя';

  @override
  String get onlineUsernameRule =>
      'От 3 до 20 латинских букв, цифр, _ . или -; видно в рейтинге';

  @override
  String get onlineCheckEmail =>
      'Учётная запись создана. Откройте письмо с подтверждением и войдите здесь.';

  @override
  String onlineSignedIn(String name) {
    return 'Вы вошли как $name.';
  }

  @override
  String get onlineOffline => 'Нет связи с рейтингом. Попробуйте позже.';

  @override
  String get onlineWrongLogin => 'Неверная почта или пароль.';

  @override
  String get onlineEmailNotConfirmed =>
      'Почта ещё не подтверждена: откройте полученное письмо.';

  @override
  String get onlineUsernameTaken => 'Такое имя пользователя уже занято.';

  @override
  String get onlineWeakPassword => 'Слабый пароль: не меньше 8 символов.';

  @override
  String get onlineEmailTaken => 'Учётная запись с этой почтой уже есть.';

  @override
  String get onlineBadEmail => 'Эта почта выглядит неверной.';

  @override
  String get onlineTooMany =>
      'Слишком много попыток. Подождите несколько минут.';

  @override
  String get onlineOther => 'Рейтинг сейчас не принял. Попробуйте позже.';

  @override
  String get onlineAutoSend => 'Отправлять все результаты автоматически';

  @override
  String get onlineAutoSendHint =>
      'Выключено: уходят только выбранные сессии, на экране результата или в Истории. Включено: каждый новый зачётный результат уходит сам, с голосом.';

  @override
  String get onlineSendThis => 'Отправить в мировой рейтинг';

  @override
  String get keySendOnline => 'в мировой рейтинг';

  @override
  String get uploadPending =>
      'В очереди в мировой рейтинг: уйдёт, когда появится интернет';

  @override
  String get uploadSent => 'Отправлено в мировой рейтинг';

  @override
  String get uploadRefused => 'Мировой рейтинг не принял этот результат';

  @override
  String get uploadNoAccount =>
      'Чтобы отправить в мировой рейтинг, этому пользователю нужно войти в учётную запись (экран «Кто поёт?», клавиша E)';

  @override
  String get jumpedShort => 'С пропусками';

  @override
  String get whyIncomplete => 'Не в таблице: песня не дошла до конца';

  @override
  String get whyOff => 'Не в таблице: сохранено вне таблицы или пел гость';

  @override
  String get whyOld => 'Не в таблице: результат посчитан по старым правилам';

  @override
  String get whyPractice => 'Не в мировом рейтинге: спето меньше 80 % песни';

  @override
  String get whyJumped =>
      'Не в мировом рейтинге: перемотка вперёд или назад прошла через ноты';

  @override
  String get uploadNotEligible =>
      'В мировой рейтинг идут только полные результаты, без пропусков и не тренировки';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get uploadNoSummary =>
      'Эта сессия сделана до версии 0.11, и в ней нет сводки по каждой ноте, которую проверяет мировой рейтинг: отправить её нельзя';

  @override
  String get tabOnline => 'Мир';

  @override
  String get tabLocal => 'Локальный';

  @override
  String get keyLocal => 'локальный';

  @override
  String get keyOnline => 'мир';

  @override
  String get keyFilter => 'фильтр';

  @override
  String get boardAll => 'Все';

  @override
  String get boardMine => 'Только мои';

  @override
  String get boardEmpty => 'В мировом рейтинге пока нет результатов';

  @override
  String get boardEmptyDetail =>
      'Спой песню целиком и отправь результат, чтобы увидеть его здесь.';

  @override
  String get boardMineEmpty => 'Ни одной твоей песни нет в мировом рейтинге';

  @override
  String boardSingers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n человека',
      many: '$n человек',
      few: '$n человека',
      one: '1 человек',
    );
    return '$_temp0';
  }

  @override
  String get keyOnlineSong => 'смотреть в мировом рейтинге';

  @override
  String get boardNoSong =>
      'Для этой песни ещё никто не отправил результат в мировой рейтинг';

  @override
  String get boardLoading => 'Загрузка мирового рейтинга…';

  @override
  String get errNameTaken => 'Это имя уже занято';

  @override
  String get errNameTakenDo =>
      'Другой пользователь на этом компьютере уже так называется. Сначала переименуйте его (правый клик > Переименовать).';

  @override
  String linkAsk(String user, String account) {
    return 'Привязать $user к учётной записи $account?';
  }

  @override
  String linkAskDetail(String user, String account) {
    return 'Результаты $user на этом компьютере перейдут к учётной записи $account, а имя станет $account. Ничего из истории не пропадёт.';
  }

  @override
  String get link => 'Привязать';

  @override
  String get userSignIn => 'Войти в учётную запись';

  @override
  String get userSignInAgain => 'Снова войти в учётную запись';

  @override
  String get rename => 'Переименовать';

  @override
  String get keySignIn => 'войти';

  @override
  String get keySignUp => 'создать запись';

  @override
  String get keyUserMenu => 'параметры пользователя';

  @override
  String get signInWithAccount => 'Войти с учётной записью';

  @override
  String get userOnline => 'Подключён к мировому рейтингу';

  @override
  String get onlineNoLogin =>
      'Нет входа на этом компьютере: результаты ждут в очереди';

  @override
  String get youtubeAccount => 'Аккаунт YouTube';

  @override
  String get youtubeAccountHint =>
      'Для видео с возрастным ограничением. yt-dlp использует вход из браузера только во время загрузки; программа ничего не хранит и не отправляет.';

  @override
  String get youtubeChromiumHint =>
      'В Windows Chrome, Edge и похожие браузеры обычно блокируют чтение. Если не получится, используйте Firefox или файл cookies.';

  @override
  String get youtubeAccountOff => 'Выключено';

  @override
  String get youtubeAccountFile => 'Файл cookies';

  @override
  String get cookiesFile => 'Файл cookies';

  @override
  String get cookiesFileHint =>
      'cookies.txt, экспортированный из браузера расширением (формат Netscape). Файл не выбран.';

  @override
  String get youtubeWarnTitle => 'Использовать ваш аккаунт YouTube?';

  @override
  String get youtubeWarnText =>
      'Чтобы скачивать видео с возрастным ограничением, yt-dlp при каждой загрузке песни будет читать cookies YouTube из выбранного браузера (или из файла) и входить от вашего имени. Нужно войти в YouTube в этом браузере, в аккаунт совершеннолетнего.\n\nKara-o-que не хранит, не показывает и не отправляет эти cookies: они передаются только yt-dlp, на вашем компьютере. Но они дают доступ к аккаунту: не передавайте файл cookies другим.\n\nGoogle не любит автоматические загрузки и в редких случаях может запросить проверку или ограничить аккаунт. При желании используйте запасной аккаунт.';

  @override
  String get useAccount => 'Использовать мой аккаунт';

  @override
  String get errAgeRestricted => 'Видео с возрастным ограничением';

  @override
  String errAgeRestrictedDo(String where) {
    return 'YouTube показывает это видео только совершеннолетним аккаунтам. Включите «Аккаунт YouTube» в разделе $where и попробуйте снова.';
  }

  @override
  String get errAgeAccount => 'YouTube отказал даже с вашим аккаунтом';

  @override
  String errAgeAccountDo(String detail) {
    return 'Проверьте, что вы вошли в YouTube в этом браузере, в аккаунт совершеннолетнего, и попробуйте снова. ($detail)';
  }

  @override
  String get errCookies => 'Не удалось прочитать ваш аккаунт YouTube';

  @override
  String errCookiesDo(String where, String detail) {
    return 'Закройте браузер и попробуйте снова. Chrome и Edge в Windows обычно это блокируют: используйте Firefox или файл cookies в разделе $where. ($detail)';
  }

  @override
  String get createScale => 'Создать гамму';

  @override
  String get keyCreateScale => 'создать гамму';

  @override
  String get scaleScreen => 'Учебная гамма';

  @override
  String get scaleIntro =>
      'Программа играет гамму на фортепиано и добавляет её к вашим песням. Результаты идут в рейтинги, как у любой песни.';

  @override
  String get scaleKind => 'Гамма';

  @override
  String get scaleMajor => 'Мажор';

  @override
  String get scaleNaturalMinor => 'Натуральный минор';

  @override
  String get scaleHarmonicMinor => 'Гармонический минор';

  @override
  String get scaleMelodicMinor => 'Мелодический минор';

  @override
  String get scaleMelodicHint =>
      'Вверх с большими 6-й и 7-й ступенями, вниз как натуральный минор';

  @override
  String get scaleMajorPentatonic => 'Мажорная пентатоника';

  @override
  String get scaleMinorPentatonic => 'Минорная пентатоника';

  @override
  String get scaleChromatic => 'Хроматическая';

  @override
  String get scaleDorian => 'Дорийский лад';

  @override
  String get scalePhrygian => 'Фригийский лад';

  @override
  String get scaleLydian => 'Лидийский лад';

  @override
  String get scaleMixolydian => 'Миксолидийский лад';

  @override
  String get scaleLocrian => 'Локрийский лад';

  @override
  String get scaleTonic => 'Тоника';

  @override
  String get scaleTonicHint =>
      'Нота, с которой гамма начинается и на которой заканчивается';

  @override
  String get scaleOctave => 'Октава';

  @override
  String get scaleOctaveHint =>
      '4 — октава ноты до первой октавы. Низким голосам обычно удобны 2 и 3, высоким 3 и 4';

  @override
  String get scaleSpan => 'Диапазон';

  @override
  String get scaleSpanOne => '1 октава';

  @override
  String get scaleSpanTwo => '2 октавы';

  @override
  String get scaleDirection => 'Направление';

  @override
  String get scaleUp => 'Вверх';

  @override
  String get scaleDown => 'Вниз';

  @override
  String get scaleUpDown => 'Вверх и вниз';

  @override
  String get scaleNoteLength => 'Длительность каждой ноты';

  @override
  String get scaleGap => 'Промежуток между нотами';

  @override
  String get scaleGapHint =>
      'Тишина, чтобы вдохнуть или подготовиться к следующей ноте';

  @override
  String get scaleRepeats => 'Повторы';

  @override
  String scaleSeconds(String s) {
    return '$s с';
  }

  @override
  String get scaleNotes => 'Ноты';

  @override
  String scaleTotal(String time) {
    return 'Общая длительность: $time';
  }

  @override
  String get scaleCreate => 'Создать и открыть';

  @override
  String get scaleCreating => 'Создаём гамму...';

  @override
  String get scaleCreated => 'Гамма создана, она в разделе «Песни»';

  @override
  String get scaleExisted => 'Такая гамма уже есть: открываем её';

  @override
  String get scaleFolder => 'Учебные гаммы';

  @override
  String get scaleNoteNames => 'До,До#,Ре,Ре#,Ми,Фа,Фа#,Соль,Соль#,Ля,Ля#,Си';

  @override
  String get stateExercise => 'Учебная гамма';

  @override
  String get filterExercises => 'Гаммы';

  @override
  String scaleTitle(String note, String scale) {
    return 'Гамма $note $scale';
  }

  @override
  String get scaleSound => 'Звук';

  @override
  String get scaleSoundPiano => 'Фортепиано';

  @override
  String get scaleSoundSynth => 'Синтезатор';

  @override
  String get scaleSoundPianoHint =>
      'Записанный рояль (Salamander Grand Piano, Alexander Holm, лицензия CC-BY 3.0)';

  @override
  String get usdbSearch => 'Поиск в USDB';

  @override
  String get usdbIntro =>
      'Войдите в свою учётную запись USDB, чтобы искать песни и скачивать .txt прямо во входную папку.';

  @override
  String get usdbUser => 'Пользователь USDB';

  @override
  String get usdbPassword => 'Пароль';

  @override
  String get usdbRemember => 'Запомнить на этом ПК';

  @override
  String get usdbRememberHint =>
      'Пароль хранится в диспетчере учётных данных Windows.';

  @override
  String get usdbSignIn => 'Войти';

  @override
  String get usdbSignOut => 'Выйти';

  @override
  String get usdbForget => 'Выйти и забыть пароль';

  @override
  String usdbSignedIn(String name) {
    return 'Вход выполнен: $name';
  }

  @override
  String get usdbCreate => 'Создать учётную запись USDB';

  @override
  String get usdbOpenRegister => 'Зарегистрироваться на сайте';

  @override
  String get usdbArtist => 'Исполнитель';

  @override
  String get usdbTitle => 'Название';

  @override
  String get usdbFind => 'Искать';

  @override
  String get usdbSearching => 'Поиск в USDB...';

  @override
  String get usdbNoResults => 'Песни не найдены.';

  @override
  String usdbResults(String count) {
    return 'Найдено песен: $count';
  }

  @override
  String get usdbDownload => 'Скачать';

  @override
  String usdbDownloaded(String file) {
    return 'Сохранено во входной папке: $file';
  }

  @override
  String get usdbDownloadedMark => 'скачана';

  @override
  String get usdbHave => 'уже скачана';

  @override
  String get usdbSameName => 'То же название среди ваших песен';

  @override
  String get usdbSameNameTip =>
      'У вас уже есть песня с этим исполнителем и названием, но нельзя понять, та же ли это версия из USDB. Если другая, загрузка сообщит, что папка уже существует.';

  @override
  String get usdbDemo =>
      'Демонстрационный режим: ненастоящий USDB, ничего не уходит с этого ПК.';

  @override
  String get usdbLicenseTitle => 'Лицензионное соглашение USDB';

  @override
  String get usdbLicenseText =>
      'Создавая учётную запись, вы принимаете лицензионное соглашение USDB: сайт хранит и проверяет ваши данные и предлагает только файлы .txt (никогда аудио или видео). Прочитайте полное соглашение на сайте, прежде чем принять.';

  @override
  String get usdbLicenseRead => 'Прочитать соглашение на сайте';

  @override
  String get usdbAccept => 'Принимаю';

  @override
  String usdbAcceptWait(String seconds) {
    return 'Принимаю ($seconds)';
  }

  @override
  String get usdbEmail => 'Эл. почта';

  @override
  String get usdbRepeat => 'Повторите пароль';

  @override
  String get usdbPasswordsDiffer => 'Пароли не совпадают.';

  @override
  String get usdbCheckMail =>
      'Учётная запись создана. Если USDB пришлёт письмо, подтвердите его и войдите здесь.';

  @override
  String get usdbAccountCreated => 'Учётная запись создана, вход выполнен.';

  @override
  String get usdbSigningIn => 'Вход в USDB...';

  @override
  String get usdbFillSearch => 'Заполните хотя бы одно поле поиска.';

  @override
  String get errUsdbOff => 'Поиск в USDB выключен';

  @override
  String get errUsdbOffDo =>
      'Он выключен в config.json (\"usdb\": \"enabled\").';

  @override
  String get errUsdbLogin => 'Неверное имя пользователя или пароль USDB';

  @override
  String get errUsdbLoginDo =>
      'Проверьте ввод. Это учётная запись сайта USDB, а не мирового рейтинга.';

  @override
  String get errUsdbRegister => 'USDB не принял регистрацию';

  @override
  String get errUsdbRegisterDo =>
      'Имя может быть занято или адрес почты неверен. Попробуйте другое имя или зарегистрируйтесь на сайте.';

  @override
  String get errUsdbSession => 'Сеанс USDB завершился';

  @override
  String get errUsdbSessionDo => 'Войдите в учётную запись USDB снова.';

  @override
  String get errUsdbSite => 'Сайт USDB изменился';

  @override
  String get errUsdbSiteDo =>
      'Программа не поняла страницу сайта и нуждается в обновлении. Страница сохранена в папке данных (usdb-paginas).';

  @override
  String get errUsdbBusy => 'USDB просит подождать';

  @override
  String get errUsdbBusyDo =>
      'Слишком много запросов. Подождите несколько минут и попробуйте снова.';

  @override
  String get errUsdbOffline => 'Нет ответа от USDB';

  @override
  String errUsdbOfflineDo(String detail) {
    return 'Проверьте интернет или попробуйте позже. ($detail)';
  }

  @override
  String get usdbPrepareNow => 'Подготовить сейчас';

  @override
  String get usdbAutoPrepare => 'Готовить новые песни автоматически';

  @override
  String get usdbAutoPrepareHint =>
      'Для песен из USDB и файлов .txt во входной папке: программа скачивает звук с YouTube, отделяет голос и добавляет песню к вашим, по одной. Песня с ошибкой сама не повторяется.';

  @override
  String get usdbSingReady => 'Готова к пению';

  @override
  String usdbSingReadyTell(String title) {
    return '$title: готова к пению, в разделе «Песни».';
  }

  @override
  String get usdbQueueTitle => 'Очередь новых песен';

  @override
  String get usdbQueueContinue => 'Продолжить';

  @override
  String get usdbQueueShow => 'Показать очередь';

  @override
  String get usdbQueueHide => 'Свернуть очередь';

  @override
  String usdbQueueReady(String ready, String total) {
    return 'готово $ready из $total';
  }

  @override
  String usdbQueueFailed(String count) {
    return 'с проблемами: $count';
  }

  @override
  String get usdbQueueClear => 'Очистить список';

  @override
  String get usdbQueuePaused => 'Очередь остановлена.';

  @override
  String get usdbQueued => 'В очереди';

  @override
  String get usdbTxtDownloading => 'Скачивается .txt';

  @override
  String get usdbDownloadedOnly => 'Скачана (не подготовлена)';

  @override
  String usdbQueueMore(String count) {
    return '+$count в очереди';
  }

  @override
  String usdbSiteWait(String seconds) {
    return 'Ожидание сайта ($seconds с)';
  }

  @override
  String autoManyTitle(String count) {
    return 'Песен во входной папке: $count';
  }

  @override
  String get autoManyText =>
      'Подготовить все сейчас займёт немало времени (звук с YouTube и отделение голоса для каждой). Можно отложить и нажать «Подготовить» позже.';

  @override
  String get autoManyYes => 'Подготовить все';

  @override
  String get usdbWaitHint =>
      'USDB просит подождать перед каждым скачиванием. Ожидание можно сократить, загрузив несколько своих песен в базу сайта:';

  @override
  String get prepDownloaded => 'Звук скачан, ждёт отделения голоса';

  @override
  String get youtubeParallel => 'Одновременных загрузок с YouTube';

  @override
  String get youtubeParallelHint =>
      'Пока у одной песни отделяется голос (всегда по одной), звук следующих уже скачивается.';

  @override
  String get addStep2Usdb =>
      'Песни, скачанные через «Поиск в USDB», сами попадают в эту папку.';

  @override
  String get addStep3AutoOn =>
      'Новые песни готовятся сами. Чтобы отключить, откройте Настройки > Песни и разделение.';

  @override
  String get addStep3AutoOff =>
      'Автоматическая подготовка выключена. Чтобы включить, откройте Настройки > Песни и разделение.';

  @override
  String get usdbMoreOptions => 'Больше параметров поиска';

  @override
  String get usdbFewerOptions => 'Меньше параметров';

  @override
  String get usdbEdition => 'Издание';

  @override
  String get usdbLanguage => 'Язык';

  @override
  String get usdbGenre => 'Жанр';

  @override
  String get usdbYear => 'Год';

  @override
  String get usdbCreator => 'Автор';

  @override
  String get usdbSortBy => 'Сортировка';

  @override
  String get usdbOrderDefault => 'Как на сайте';

  @override
  String get usdbOrderDate => 'Дата';

  @override
  String get usdbOrderGolden => 'Золотые ноты';

  @override
  String get usdbOrderRating => 'Оценка';

  @override
  String get usdbOrderViews => 'Просмотры';

  @override
  String get usdbOrderLastChange => 'Последнее изменение';

  @override
  String get usdbAscending => 'По возрастанию';

  @override
  String get usdbDescending => 'По убыванию';

  @override
  String get usdbPerPage => 'На странице';

  @override
  String get usdbOnlyGolden => 'Только с золотыми нотами';

  @override
  String get usdbOnlyChecked => 'Только проверенные песни [SC]';

  @override
  String get usdbPrevPage => 'Назад';

  @override
  String get usdbNextPage => 'Далее';

  @override
  String usdbPage(String n) {
    return 'Страница $n';
  }

  @override
  String get usdbSavedPassword =>
      'Пароль сохранён в диспетчере учётных данных Windows.';

  @override
  String get usdbForgetSaved => 'Забыть сохранённый пароль';

  @override
  String get usdbSavedNoReveal =>
      'Сохранённый пароль не показывается. Сотрите его и введите новый, чтобы сменить.';

  @override
  String get keyHear => 'послушать сессию';

  @override
  String get shareAsk => 'Отправить эту сессию в мировой рейтинг?';

  @override
  String get shareDetail =>
      'Результат уходит вместе с записью вашего голоса и кривой того, что вы спели. Послушать сможет любой, у кого есть учётная запись. Песня не отправляется. Без голоса результат не уходит. В рейтинге остаётся только ваша лучшая сессия по каждой песне, и её можно убрать в любой момент в Очки > Мир; у тех, кто уже слушал, могла остаться копия.';

  @override
  String get shareWorking => 'Отправка результата и голоса…';

  @override
  String get shareNotBest =>
      'В мировом рейтинге у вас уже есть такой же или лучший результат по этой песне';

  @override
  String shareBetter(Object points) {
    return 'В мировом рейтинге по этой песне у вас уже есть результат: $points. Попадёт только более высокий.';
  }

  @override
  String get shareFull =>
      'В мировом рейтинге закончилось место. Сессия остаётся в очереди и будет отправлена позже.';

  @override
  String get hearThis => 'Послушать эту сессию';

  @override
  String get hearNoLogin =>
      'Для этого войдите в учётную запись (Настройки > Пользователи)';

  @override
  String get hearGone =>
      'Эту сессию больше нельзя послушать: доступ к ней закрыт';

  @override
  String get hearNone => 'Никто пока не поделился сессией этой песни';

  @override
  String get hearWho => 'Кого послушать?';

  @override
  String get hearLoading => 'Загрузка сессии…';

  @override
  String get hearScale => 'Эта гамма создаётся среди ваших песен…';

  @override
  String get hearMissing => 'У вас нет этой песни';

  @override
  String get hearMissingDownload =>
      'Программа может сейчас скачать её с USDB и YouTube и отделить голос. В конце сессия откроется сама. Или послушайте сразу только голос, с кривой.';

  @override
  String get hearMissingUnknown =>
      'Программа не знает, откуда скачать эту песню: в сессии не указано, какую версию с USDB пели, и никто не поделился нотами и текстом. Можно послушать только голос, с кривой.';

  @override
  String get hearDownload => 'Скачать песню';

  @override
  String get hearOnlyVoice => 'Только голос';

  @override
  String get fetchTitle => 'Подготовка песни';

  @override
  String get fetchHint =>
      'Сессия откроется сама, когда песня будет готова. Если закрыть окно, подготовка продолжится, и песня попадёт в раздел «Песни».';

  @override
  String get fetchOther =>
      'Песня на этом компьютере не той версии, которую пели, или у неё нет звука. Можно послушать только голос.';

  @override
  String get fetchLogin => 'Войдите в USDB, чтобы скачать песню';

  @override
  String get fetchLoginHint =>
      'Песня скачивается через вашу учётную запись USDB. Пароль хранится в хранилище Windows.';

  @override
  String get hearVoiceOnly => 'Только голос: этой песни нет на компьютере';

  @override
  String get keyWithdraw => 'убрать из мирового рейтинга';

  @override
  String get txtHead => 'Ноты и текст';

  @override
  String get txtAsk => 'Разрешить другим петь эту песню?';

  @override
  String get txtDetail =>
      'Эта песня создана здесь. Если поделиться её файлом .txt, любой, кто послушает сессию этой песни в мировом рейтинге, сможет подготовить её на своём компьютере. Отправляются ноты, текст с таймингом, название, исполнитель и ссылка на YouTube. Звук не отправляется: программа каждого скачивает его с YouTube. Делитесь, только если вам можно публиковать этот текст. Прекратить можно в любой момент, в «Очки > Мир»; у тех, кто уже скачал, копия останется.';

  @override
  String get txtYes => 'Поделиться';

  @override
  String get txtNo => 'Не делиться';

  @override
  String get txtDone => 'Ноты и текст теперь доступны другим';

  @override
  String get txtStop => 'Больше не делиться';

  @override
  String get txtStopAsk => 'Больше не делиться нотами и текстом?';

  @override
  String get txtStopDetail =>
      'Никто больше не сможет скачать ноты и текст, которыми вы поделились. У тех, кто уже скачал, копия останется. Ваш результат и голос останутся в рейтинге.';

  @override
  String get txtStopped => 'Ноты и текст больше не доступны другим';

  @override
  String get hearMissingMade =>
      'Автор этой песни поделился нотами и текстом. Программа может сейчас скачать звук с YouTube и отделить голос. В конце сессия откроется сама. Или послушайте сразу только голос, с кривой.';

  @override
  String get saveSend => 'Сохранить и отправить в мировой рейтинг';

  @override
  String get saveOnly => 'Только сохранить';

  @override
  String get keySaveSend => 'сохранить и отправить';

  @override
  String get keySaveOnly => 'только сохранить';

  @override
  String get shareTxtToo => 'Поделиться также нотами и текстом';

  @override
  String get shareTxtWhy =>
      'Эта песня создана здесь: так её смогут петь другие. Отправляются ноты, текст, название, исполнитель и ссылка на YouTube, но не звук. Отмечайте, только если вам можно публиковать этот текст.';

  @override
  String get shareNoAsk => 'Больше не спрашивать';

  @override
  String shareNoAskHint(String name) {
    return 'Запомнит ответ для учётной записи $name. Изменить: Настройки > Мировой рейтинг.';
  }

  @override
  String get shareNoAskLine =>
      'Уйдёт в мировой рейтинг с вашим голосом, без вопросов.';

  @override
  String get shareSettings => 'Настроить';

  @override
  String get shareKeptVoice =>
      '«Сохранить и отправить» отправляет результат и голос без вопросов.';

  @override
  String get shareKeptTxt =>
      'Ноты и текст созданных здесь песен отправляются тоже.';

  @override
  String get shareKeptNoTxt =>
      'Ноты и текст созданных здесь песен не отправляются.';

  @override
  String get shareAskAgain => 'Снова спрашивать';

  @override
  String get sentWithTxt => 'Отправлено в мировой рейтинг, с нотами и текстом';

  @override
  String get txtLater =>
      'Ноты и текст не отправлены: поделитесь позже в «Очки > Мир»';

  @override
  String get withdrawThis => 'Убрать из мирового рейтинга';

  @override
  String get withdrawAsk => 'Убрать эту сессию из мирового рейтинга?';

  @override
  String get withdrawDetail =>
      'Результат, голос и кривая исчезнут из мирового рейтинга. На компьютере, где пели, сессия останется, и её можно отправить снова. Если вы поделились нотами и текстом этой песни, они тоже будут убраны.';

  @override
  String get withdrawYes => 'Убрать';

  @override
  String get withdrawWorking => 'Удаление…';

  @override
  String get withdrawDone => 'Сессия убрана из мирового рейтинга';

  @override
  String get uploadNoRecording =>
      'Нет записи: результат попадает в мировой рейтинг только вместе с голосом. Включите «Записывать мой голос» перед пением';

  @override
  String get uploadNoCurve =>
      'Записана до версии 0.20, без кривой, которая идёт вместе с голосом: отправить её нельзя';

  @override
  String get recordNeeded =>
      'Без записи результат не может попасть в мировой рейтинг';

  @override
  String get autoVoiceAskAll =>
      'Отправлять сессии всех аккаунтов автоматически, вместе с голосом?';

  @override
  String get autoVoiceDetailAll =>
      'Действует для всех аккаунтов на этом компьютере, включая те, что войдут позже. Каждый новый зачётный результат попадает в мировой рейтинг вместе с записанным голосом, без повторного вопроса. Послушать сможет любой, у кого есть аккаунт. Включайте, только если согласны все, кто здесь поёт. Отключить можно в Настройки > Мировой рейтинг, а убрать сессию в Очки > Мир.';

  @override
  String get autoVoiceYes => 'Разрешить';

  @override
  String get withdrawWho => 'Какую сессию убрать?';

  @override
  String get withdrawNone => 'В мировом рейтинге нет ваших сессий этой песни';

  @override
  String get uvrInstall => 'Установить UVR';

  @override
  String get uvrInstallTitle => 'Установить Ultimate Vocal Remover 6';

  @override
  String get uvrInstallWhy =>
      'Это бесплатная программа, отдельная от Kara-o-que, которая отделяет голос от музыки и меняет тональность.';

  @override
  String uvrCards(String cards) {
    return 'Видеокарта этого компьютера: $cards. Рекомендуемая версия уже отмечена.';
  }

  @override
  String get uvrNoCard => 'не определена';

  @override
  String get uvrPackStandard =>
      'NVIDIA от GTX 900 до RTX 40 или нет подходящей карты (1,7 ГБ)';

  @override
  String get uvrPackRtx50 => 'NVIDIA RTX 50 (1,9 ГБ)';

  @override
  String get uvrPackAmd => 'AMD Radeon RX 7000 или RX 9000 (3 ГБ)';

  @override
  String get uvrPackDirectMl =>
      'AMD Radeon от RX 400 до RX 6000 или Intel Arc (0,3 ГБ)';

  @override
  String get uvrDoubt =>
      'Если сомневаешься, выбери первую: без подходящей карты она использует процессор, гораздо медленнее. После установки UVR занимает несколько ГБ.';

  @override
  String get uvrStart => 'Скачать и установить';

  @override
  String get uvrStop => 'Остановить загрузку';

  @override
  String get uvrHide => 'Скрыть';

  @override
  String get uvrDownloadingHint =>
      'Можно скрыть это окно и дальше пользоваться программой. В конце установщик UVR откроется сам, но никогда во время пения.';

  @override
  String get uvrReady => 'Скачано. Установщик UVR сейчас откроется.';

  @override
  String get uvrOpening =>
      'Открываю установщик UVR. Его окно может появиться не сразу, до минуты.';

  @override
  String get uvrInstalling => 'Следуй указаниям в окне установщика UVR.';

  @override
  String get uvrInstallingShow => 'Нажми здесь, если его не видно.';

  @override
  String get uvrShow => 'Показать установщик';

  @override
  String get uvrDone => 'Ultimate Vocal Remover 6 установлен.';

  @override
  String get uvrLine => 'Установка UVR';

  @override
  String get errUvrUnfinished => 'UVR не был установлен';

  @override
  String get errUvrUnfinishedDo =>
      'Его установщик закрылся до конца. Загрузка сохранена: попробуй ещё раз.';

  @override
  String get uvrReminderWhat =>
      'Он нужен только для добавления песен и смены тональности. Программа выберет подходящую версию для твоей видеокарты, скачает её и откроет установщик.';

  @override
  String updateTitle(String version) {
    return 'Есть новая версия: $version';
  }

  @override
  String updateWhat(String current, String size) {
    return 'У тебя версия $current. Новая занимает $size МБ и заменит её: песни, очки, записи и настройки останутся как есть. Kara-o-que? закроется, когда откроется установщик.';
  }

  @override
  String get updateNews => 'Что нового';

  @override
  String get updateLater => 'Не сейчас';

  @override
  String updateDownloadingHint(String version) {
    return 'В конце откроется установщик, а Kara-o-que? закроется. Если скрыть это окно, установщик подождёт, пока ты не нажмёшь «Версия $version» на боковой панели.';
  }

  @override
  String updateWait(String what) {
    return 'Скачано. Установщик ждёт завершения: $what.';
  }

  @override
  String get updateWaitSongs => 'подготовка песен';

  @override
  String get updateWaitUvr => 'установка UVR';

  @override
  String get updateOpening =>
      'Открываю установщик. Kara-o-que? закроется, когда он появится.';

  @override
  String updateLine(String version) {
    return 'Версия $version';
  }

  @override
  String get updateAvailable => 'Доступна. Нажми, чтобы установить.';

  @override
  String get updateReady => 'Скачана. Нажми, чтобы установить.';

  @override
  String get updateFailed =>
      'Не установлена. Нажми, чтобы попробовать ещё раз.';

  @override
  String get errUpdateUnfinished => 'Новая версия не была установлена';

  @override
  String get errUpdateUnfinishedDo =>
      'Установщик закрылся до конца. Загрузка сохранена: попробуй ещё раз.';

  @override
  String get sectionSing => 'Петь';

  @override
  String get evolution => 'Прогресс';

  @override
  String get keyEvolution => 'прогресс';

  @override
  String get keyMeasure => 'показатель';

  @override
  String get measurePoints => 'Очки';

  @override
  String get measureTuning => 'Точность';

  @override
  String get measureSung => 'Спетые ноты';

  @override
  String get measurePointsHint =>
      'Очки за каждое исполнение, от 0 до 10 000. Линия показывает тенденцию.';

  @override
  String get measureTuningHint =>
      'Обычное расстояние от голоса до ноты в центах (100 = 1 полутон). Чем выше на графике, тем ближе к ноте.';

  @override
  String get measureSungHint =>
      'На скольких нотах песни был слышен ваш голос, точно или нет.';

  @override
  String get evolutionNow => 'Сейчас, ещё не сохранено';

  @override
  String get evolutionUnsaved => 'Сохраните сессию, чтобы сохранить запись.';

  @override
  String get evolutionCounts => 'Учитывается в линии тенденции';

  @override
  String get evolutionHear => 'Слушать запись';

  @override
  String get evolutionEmpty => 'Пока нечего показать';

  @override
  String get evolutionEmptyDo =>
      'Спойте эту песню и сохраните сессию, чтобы начать график.';

  @override
  String get evolutionNoData =>
      'Сессии этого пользователя старые, в них нет этого показателя.';

  @override
  String get apartIncomplete => 'Вне линии: песня не допета до конца';

  @override
  String get apartChanged => 'Вне линии: другая тональность или темп';

  @override
  String get apartOffBoard => 'Вне линии: были пропуски, поэтому вне таблицы';

  @override
  String get apartOldCount => 'Вне линии: очки считались по-другому';

  @override
  String get oddNoVoice => 'Вне линии: голоса почти не было слышно';

  @override
  String get oddFarBelow => 'Вне линии: намного ниже соседних сессий';

  @override
  String get scaleRest => 'Пауза для вдоха';

  @override
  String get scaleRestHint =>
      'Между повторами. Гаммы, которые отличаются только этим, попадают в одну таблицу';

  @override
  String scaleRestTitle(String s) {
    return 'пауза $s';
  }

  @override
  String get soundMode => 'Режим звука';

  @override
  String get soundShared => 'Обычный Windows';

  @override
  String get soundExclusive => 'Монопольный Windows';

  @override
  String get soundSharedHint =>
      'Звук идёт через Windows вместе с другими программами. В этом режиме твой голос в наушниках запаздывает сильнее всего';

  @override
  String get soundExclusiveHint =>
      'Рекомендуется, чтобы слышать свой голос в наушниках с малой задержкой. Пока он используется, другие программы остаются без звука';

  @override
  String get soundAsioHint =>
      'Для звуковых карт со своим драйвером ASIO. Если микрофон и наушники на разных картах, через некоторое время может появиться шипение: тогда используй монопольный';

  @override
  String get soundRetry => 'Повторить';

  @override
  String get soundFallback =>
      'Режим звука, выбранный в настройках, не открылся; использую обычный Windows.';

  @override
  String get soundBlock => 'Размер блока';

  @override
  String get soundBlockHint =>
      'Чем меньше, тем меньше задержка. Если слышны шипение или щелчки, увеличь его. После изменения откалибруй звук';

  @override
  String soundSamples(String n) {
    return 'Сэмплов: $n';
  }

  @override
  String get asioDriver => 'Драйвер ASIO';

  @override
  String get asioPanel => 'Панель драйвера';

  @override
  String get asioPanelHint =>
      'В ней выбирают микрофон и выход для пения. Включи только по одному';

  @override
  String get asioPanelOpen => 'Открыть';

  @override
  String get asioPanelFailed =>
      'Драйвер не загружен. Выбери режим ASIO ещё раз и повтори попытку.';

  @override
  String get asioMissing => 'Драйвер ASIO не установлен';

  @override
  String get asioMissingHint =>
      'ASIO4ALL бесплатный и работает почти с любой звуковой картой. После установки этот экран сам его распознает';

  @override
  String get asioDownload => 'Скачать ASIO4ALL';

  @override
  String get outputPlaybackOnly =>
      'Только для прослушивания записей. Во время пения действует выход, выбранный в панели драйвера';

  @override
  String get soundAsio => 'ASIO (для опытных)';

  @override
  String get errSoundMode => 'Режим звука не открылся';

  @override
  String errSoundModeDo(String detail) {
    return 'Закрой другие программы, которые используют микрофон или выход. Пока этот экран открыт, я продолжаю попытки; во время пения использую обычный Windows. ($detail)';
  }

  @override
  String get sectionCreate => 'Создание песен';

  @override
  String get addReady => 'Песня уже есть или хочу скачать готовую';

  @override
  String get addReadyWhat =>
      'Готовые песни UltraStar: искать в USDB, подготовить скачанные файлы или добавить свою папку.';

  @override
  String get addCreate => 'Создать с нуля';

  @override
  String get addCreateWhat =>
      'Из ссылки YouTube или файла, плюс текст. Программа отделяет голос и делает ноты.';

  @override
  String get addGoOn => 'Продолжить с того же места';

  @override
  String get addDraft => 'Новая песня, ещё не создана';

  @override
  String get crEditNotes => 'Править ноты';

  @override
  String get crModelOnceLang =>
      'Эта загрузка нужна только для первой песни на каждом языке. Модель остаётся на компьютере для следующих.';

  @override
  String get crIntro =>
      'Превращает запись и текст в песню для пения. Программа отделяет голос, расставляет каждый слог и слышит высоту; потом ноты можно поправить.';

  @override
  String get crNew => 'Создать песню';

  @override
  String get crEmpty => 'Созданных песен пока нет';

  @override
  String get crEmptyDo => 'Нажми «Создать песню», чтобы начать.';

  @override
  String get crOpen => 'Открыть';

  @override
  String get criteria => 'Критерии анализа';

  @override
  String crCriteriaChanged(String n) {
    return 'Критерии анализа (изменено: $n)';
  }

  @override
  String get crStageNew => 'Текст ещё не проверен';

  @override
  String get crStageLyrics => 'Проверить текст';

  @override
  String get crStageReady => 'Готова к пению';

  @override
  String get crCorrected => 'Исправлена вручную';

  @override
  String get crOutdated => 'Устарела';

  @override
  String crRedoAll(String n) {
    return 'Переделать устаревшие ($n)';
  }

  @override
  String crRedoing(String n) {
    return 'Песни в очереди на переделку: $n';
  }

  @override
  String get crQueued => 'В очереди';

  @override
  String get crModelFit => 'Скачиваю модель, которая расставляет текст';

  @override
  String get crModelListen => 'Скачиваю модель, которая слушает голос';

  @override
  String get crModelOnce =>
      'Эта загрузка нужна только в первый раз. Модель остаётся на компьютере для следующих песен.';

  @override
  String get crClear => 'Очистить всё';

  @override
  String get crOpening => 'Загружаю модель';

  @override
  String get crLanguage => 'Распознаю язык';

  @override
  String get crListening => 'Слушаю текст';

  @override
  String get crAligning => 'Расставляю слоги';

  @override
  String get crPitch => 'Измеряю высоту голоса';

  @override
  String get crNotes => 'Делаю ноты';

  @override
  String crEnded(String n) {
    return 'Анализов завершено: $n. Они в разделе «Добавить песни», «Создать с нуля»';
  }

  @override
  String get crExitDo =>
      'Если закрыть сейчас, анализ создаваемой песни остановится. В следующий раз его можно повторить в разделе «Добавить песни», «Создать с нуля».';

  @override
  String get updateWaitCreate =>
      'Перед обновлением дождись конца анализа создаваемой песни.';

  @override
  String get crStop => 'Остановить';

  @override
  String get crReading => 'Читаю данные видео…';

  @override
  String crRead(String title, String length) {
    return 'Видео: $title ($length). Проверь название и исполнителя.';
  }

  @override
  String get crReadVideo => 'Прочитать видео';

  @override
  String get crSearching => 'Ищу текст…';

  @override
  String get crNoLyrics =>
      'Текста нет в базе данных (LRCLIB). Вставь его сюда, по одной фразе в строке. Если название или исполнитель неверны, исправь и нажми «Найти текст».';

  @override
  String crFoundLyrics(String song, String album) {
    return 'Текст найден в LRCLIB: $song ($album).';
  }

  @override
  String crOtherLength(String theirs, String yours) {
    return 'Внимание: та запись длится $theirs, а твоя $yours; возможно, это другая версия.';
  }

  @override
  String get crCreating => 'Копирую файлы…';

  @override
  String get crCreate => 'Создать';

  @override
  String get crTitle => 'Название';

  @override
  String get crArtist => 'Исполнитель';

  @override
  String get crLink => 'Ссылка YouTube';

  @override
  String get crOrFiles => 'Или выбери файлы на этом компьютере:';

  @override
  String get crMusicFile => 'Песня целиком';

  @override
  String get crVoiceFile => 'Только голос, если он уже отделён';

  @override
  String get crBandFile => 'Только инструменты';

  @override
  String get crTakeOff => 'Убрать файл';

  @override
  String get crNextField => 'следующее поле';

  @override
  String get crSongLanguage => 'Язык песни';

  @override
  String get crLangAuto => 'Определить';

  @override
  String get crLangPt => 'Португальский';

  @override
  String get crLangEn => 'Английский';

  @override
  String get crOrder => 'Проверить порядок текста по голосу';

  @override
  String get crOrderHint =>
      'Программа слушает голос и предлагает полный текст с повторами припева, чтобы проверить его до нот';

  @override
  String get crLyrics => 'Текст';

  @override
  String get crFindLyrics => 'Найти текст';

  @override
  String get crLyricsHint =>
      'Читая видео, программа сразу ищет и текст. Можно также вставить его сюда, по одной фразе в строке, или нажать «Найти текст». Поиск отправляет в LRCLIB только исполнителя и название.';

  @override
  String get crNeedsUvr =>
      'Чтобы отделить голос от песни, нужен UVR. Если голос уже отделён, выбери его файл.';

  @override
  String crDownload(String size) {
    return 'Только в первый раз программа скачивает модели анализа: $size. Они остаются на компьютере.';
  }

  @override
  String get crStart => 'Анализировать';

  @override
  String get crChange => 'Изменить текст или язык';

  @override
  String get crListen => 'Предложить текст по голосу';

  @override
  String get crListenWhat =>
      'Программа снова слушает голос и предлагает полный текст. Ты проверяешь его до переделки нот.';

  @override
  String get crListenCorrected =>
      'Программа снова слушает голос и предлагает полный текст. Ты проверяешь его до переделки нот, а твои ручные правки остаются там, где ещё подходят.';

  @override
  String get crDiscard => 'Отбросить';

  @override
  String get crDiscardWhat =>
      'Удаляет эту песню, пока без нот, вместе с файлами, которые программа для неё скачала или скопировала.';

  @override
  String get crGoOn => 'Программой можно пользоваться дальше: анализ идёт сам.';

  @override
  String get crCheckWhat =>
      'Проверь полный текст, который услышала программа: каждая фраза в своей строке, в том порядке, как поётся. Исправь что нужно и сделай ноты.';

  @override
  String get crChangeWhat =>
      'Измени текст или язык и сделай ноты заново. Ручные правки остаются там, где ещё подходят.';

  @override
  String get crFull => 'Полный текст, как поётся';

  @override
  String get crWritten => 'Вставленный тобой текст';

  @override
  String get crMakeNotes => 'Сделать ноты';

  @override
  String crOtherLanguage(String language) {
    return 'Похоже, голос на другом языке: $language. Проверь язык песни.';
  }

  @override
  String get crEdit => 'Править ноты';

  @override
  String get crFolder => 'Открыть папку';

  @override
  String crKept(String kept, String dropped) {
    return 'Анализ переделан, ноты с ручными правками сохранены: $kept. Новые ноты убраны, потому что касались их: $dropped.';
  }

  @override
  String crLyricsFrom(String song) {
    return 'Текст из LRCLIB: $song';
  }

  @override
  String get crUpToDate => 'Сделана по нынешним критериям';

  @override
  String get crOutdatedWhat => 'Сделана по другим критериям. Что изменилось:';

  @override
  String crWas(String name, String was, String now) {
    return '$name: было $was, теперь $now';
  }

  @override
  String get crModelName => 'Модель, отделяющая голос';

  @override
  String get crRules => 'Правила программы: новая версия';

  @override
  String get crAgain => 'Переделать ноты';

  @override
  String get crSeparate => 'Отделить голос заново';

  @override
  String get crAgainWhat =>
      'Переделка идёт по нынешним критериям и сохраняет ноты с ручными правками.';

  @override
  String get critIntro =>
      'Числа, по которым программа делает ноты. Их изменение не трогает готовые песни: они помечаются как устаревшие и меняются, только если их переделать.';

  @override
  String get critReset => 'Вернуть всё по умолчанию';

  @override
  String critUsual(String value) {
    return 'По умолчанию: $value';
  }

  @override
  String get critOn => 'вкл.';

  @override
  String get critOff => 'выкл.';

  @override
  String get updateSongs => 'Обновить список песен';

  @override
  String get noNewSongs => 'Список обновлён. Новых песен нет.';

  @override
  String newSongs(String n) {
    return 'Список обновлён. Новых песен: $n.';
  }

  @override
  String get edMark => '(изменённая)';

  @override
  String get edOutsideWhat =>
      'Исходный файл не меняется. Изменённая версия появляется в списке как отдельная песня со своей таблицей результатов.';

  @override
  String get edNoVoice =>
      'Без отделённого голоса нет кривой голоса для сравнения.';

  @override
  String get edResetOriginal => 'Вернуть исходные ноты';

  @override
  String get edResetOriginalWhat =>
      'Убирает изменённую версию из списка песен. Она сохраняется в папке .editadas песни.';

  @override
  String get edRestoreOriginal => 'Восстановить исходную ноту';

  @override
  String get edWhole => 'Песня';

  @override
  String get edOpening => 'Открываю редактор…';

  @override
  String get edSaved => 'Правки сохранены';

  @override
  String get edUndo => 'Отменить';

  @override
  String get edRedo => 'Повторить';

  @override
  String get edReset => 'Вернуть ноты программы';

  @override
  String get edResetWhat =>
      'Отбрасывает все ручные правки этой песни. Исправленная версия остаётся в папке .studio песни.';

  @override
  String get edHelp => 'Как пользоваться редактором';

  @override
  String get edIntro =>
      'Нажми на ноту, чтобы исправить её. Перетащи её, чтобы изменить высоту или место, а её края, чтобы изменить начало и конец. Двойной щелчок по пустому месту создаёт ноту.';

  @override
  String get edHelpText =>
      'Нажми на ноту, чтобы выбрать её. Перетащи ноту, чтобы изменить высоту или место; перетащи края, чтобы изменить начало и конец. Двойной щелчок по пустому месту создаёт ноту; один щелчок переносит туда иглу.\n\nЧтобы двигаться по песне, удерживай Shift и тяни или используй Shift с колёсиком мыши. Полоса сверху показывает всю песню.\n\nПравая кнопка на ноте: удалить. На пунктирном контуре, который показывает, где была нота программы: вернуть исходную.\n\nМаска, чтобы повторить такой же отрывок: обведи ноты, начав с пустого места, нажми на одну из них правой кнопкой и скопируй. Затем нажми правой кнопкой на нужную ноту и вставь. Маска остаётся рисунком, пока ты не нажмёшь на неё правой кнопкой и не применишь.\n\n«~» вместо слога продолжает предыдущий слог. Жёлтые полосы — места для проверки; если возможны разные высоты, они появляются внизу при выборе ноты. Зелёная область под текстом — громкость голоса.';

  @override
  String get edLegendSure => 'кривая: надёжная высота';

  @override
  String get edLegendUnsure => 'кривая: ненадёжная высота';

  @override
  String get edLegendHand => 'нота с ручной правкой';

  @override
  String get edLegendGolden => 'золотая нота';

  @override
  String get edVibrato => 'вибрато';

  @override
  String get edSlideIn => 'подъезд к ноте';

  @override
  String get edSlideOut => 'съезд с ноты';

  @override
  String get edSlide => 'скольжение между нотами';

  @override
  String get edMelisma => 'мелизм';

  @override
  String get edSteady => 'ровная высота';

  @override
  String get edRamp => 'наклон';

  @override
  String get edOutside => 'согласный, атака или хвост';

  @override
  String get edNoPitch => 'без высоты';

  @override
  String get edGap => 'разрыв в гласном';

  @override
  String get edBorrowed => 'взятая у соседей высота';

  @override
  String edMelody(String name) {
    return 'мелодия $name';
  }

  @override
  String edVoted(String n) {
    return 'ноты по голосованию: $n';
  }

  @override
  String get edPlay => 'Играть';

  @override
  String edSpeed(String value) {
    return 'Скорость $value';
  }

  @override
  String get edNextDoubt => 'Следующее место для проверки';

  @override
  String get edNoDoubts => 'В этой песне нечего проверять.';

  @override
  String get edVoice => 'Голос';

  @override
  String get edNotes => 'Ноты';

  @override
  String get edMusic => 'Инструменты';

  @override
  String get edDoubts => 'Проверить';

  @override
  String get edRecognised => 'Распознано';

  @override
  String get edVolume => 'Громкость голоса';

  @override
  String get edScale => 'Ноты гаммы';

  @override
  String edScaleOf(String key) {
    return 'Гамма $key';
  }

  @override
  String get edMajor => 'мажор';

  @override
  String get edMinor => 'минор';

  @override
  String get edSyllable => 'Слог';

  @override
  String get edWordEnd => 'конец слова';

  @override
  String get edLineStart => 'начинает фразу';

  @override
  String get edNormal => 'Обычная';

  @override
  String get edGolden => 'Золотая';

  @override
  String get edFreestyle => 'Свободная';

  @override
  String get edRap => 'Рэп';

  @override
  String get edHear => 'Послушать ноту';

  @override
  String get edSemitoneDown => '− полутон';

  @override
  String get edSemitoneUp => '+ полутон';

  @override
  String get edOctaveDown => '− октава';

  @override
  String get edOctaveUp => '+ октава';

  @override
  String get edOptions => 'Высота под вопросом. Варианты:';

  @override
  String get edOwn => 'Вариант программы';

  @override
  String edCheck(String why) {
    return 'Проверить: $why.';
  }

  @override
  String get edGuessed => 'высота взята у другой ноты';

  @override
  String get edPlacement => 'слог расставлен неуверенно';

  @override
  String get edOctave => 'октава может быть неверной';

  @override
  String get edUnsure => 'мало чёткой высоты в этом месте';

  @override
  String edGroup(String n) {
    return 'Нот в выделении: $n. Нажми на одну из них правой кнопкой, чтобы скопировать как маску.';
  }

  @override
  String edMaskCopy(String n) {
    return 'Скопировать как маску ($n)';
  }

  @override
  String edMaskCopied(String n) {
    return 'Нот в маске: $n. Нажми правой кнопкой на нужную ноту, чтобы вставить.';
  }

  @override
  String get edMaskPaste => 'Вставить маску сюда';

  @override
  String get edMaskPitches => 'Применить высоты';

  @override
  String get edMaskAll => 'Применить высоты и длительности';

  @override
  String get edMaskKeep => 'Оставить исходные высоты';

  @override
  String get edMaskFollow => 'Следовать высоте этого места';

  @override
  String get edMaskRemove => 'Убрать маску';

  @override
  String edMaskApplied(String n) {
    return 'Маска применена. Нот: $n.';
  }

  @override
  String get edRestore => 'Вернуть исходную ноту программы';

  @override
  String get edTooShort => 'Нота слишком короткая, её не разделить.';

  @override
  String get edIsLast => 'Это последняя нота.';

  @override
  String get edIsFirst => 'Это первая нота.';

  @override
  String get edNextPhrase =>
      'Следующая нота начинает другую фразу. Сначала сними на ней отметку «начинает фразу».';

  @override
  String get edThisPhrase =>
      'Эта нота начинает другую фразу. Сначала сними на ней отметку «начинает фразу».';

  @override
  String get edNeedsOne => 'В песне должна быть хотя бы одна нота.';

  @override
  String get edNoRoom => 'Здесь нет места для ноты.';

  @override
  String get edSplit => 'разделить';

  @override
  String get edKeyPlay => 'играть';

  @override
  String get edKeyPhrase => 'фраза';

  @override
  String get edKeyNote => 'нота';

  @override
  String get edKeyPitch => 'высота';

  @override
  String get edKeyPrevious => 'соединить с предыдущей';

  @override
  String get edKeyNext => 'соединить со следующей';

  @override
  String get edKeyDoubt => 'проверить';

  @override
  String get edKeyHear => 'послушать';

  @override
  String get errCreateText => 'Не хватает данных о песне';

  @override
  String get errCreateTextDo => 'Заполни название, исполнителя и текст.';

  @override
  String get errCreateAudio => 'Не хватает звука';

  @override
  String get errCreateAudioDo =>
      'Вставь ссылку YouTube или выбери звуковой файл.';

  @override
  String get errNotAVideo => 'Ссылка не распознана';

  @override
  String get errNotAVideoDo => 'Нужна ссылка на видео YouTube.';

  @override
  String get errLanguage => 'Язык не распознан';

  @override
  String get errLanguageDo =>
      'Выбери португальский или английский и попробуй снова.';

  @override
  String get errNoNotes => 'Ноты не найдены';

  @override
  String get errNoNotesDo =>
      'Проверь, что текст от этой записи и что в ней есть пение.';

  @override
  String get errBadNotes => 'Так ноты сохранить нельзя';

  @override
  String errBadNotesDo(String detail) {
    return 'Отмени последнее изменение и попробуй снова. ($detail)';
  }

  @override
  String get errSongBusy => 'Программа уже работает над песней';

  @override
  String get errSongBusyDo => 'Дождись конца или останови её и попробуй снова.';

  @override
  String get errAnalysis => 'Анализ не удался';

  @override
  String errAnalysisDo(String detail) {
    return 'Попробуй снова. ($detail)';
  }

  @override
  String get critOrder =>
      'Порядок текста\nhear_level|Минимальная громкость голоса|x обычной|Ниже этого — тишина, чтобы резать запись на отрывки\nhear_pause|Пауза, разделяющая отрывки|с|\nhear_min|Самый короткий отрывок|с|Более короткие отрывки голоса пропускаются\nhear_join|Соединять близкие отрывки|с|Если между ними меньше этого, они становятся одним\nhear_max|Самый длинный отрывок|с|Распознавание слушает до 30 с за раз\nhear_cut|Где резать длинный отрывок||В самом тихом месте после этой доли максимума\nhear_pad|Запас вокруг отрывка|с|\norder_jump|Цена выхода из порядка|слов|Прыжка на другую строку вместо следования тексту\norder_extra|Цена услышанного слова не из текста|слов|\norder_miss|Цена неуслышанного слова из текста|слов|\norder_unlike|Строгость сравнения слов||Больше = строже';

  @override
  String get critSyllables =>
      'Слоги\nsyl_moby|Английский: словарь Moby||Делит как словарь произношения (a-lone)\nsyl_plural|Английский: множественное число через Moby||Слово, которое есть только без s на конце, делится как основа (a-toms)\nsyl_cmu|Английский: счёт слогов CMUdict||Исправляет переносы по произношению (wan-ted)\nsyl_suffix|Английский: конечные es, ed, e соединяются||Последний кусок без гласного звука присоединяется к предыдущему слогу\nsyl_left|Минимум в начале слова|букв|При делении на слоги\nsyl_right|Минимум в конце слова|букв|При делении на слоги';

  @override
  String get critAlign =>
      'Расстановка\nalign_filler|Цена голоса вне текста||Больше = неохотнее оставляет голос без текста (крики, хор)\nalign_loud|Громкость для нормализации|x пика|\nalign_chunk|Звук за один раз|с|Больше занимает больше памяти видеокарты\nalign_pad|Запас с каждой стороны|с|';

  @override
  String get critPitch =>
      'Громкость и детекторы\nvoice_level|Минимальная громкость голоса|x обычной|Ниже этого — тишина\nlevel_window|Окно громкости|отсчётов|При 16 кГц\nlevel_typical|Обычная громкость (процентиль)|%|\nyin_threshold|Порог YIN||Второй детектор. Больше = больше охват и больше ошибок октавы\nyin_window|Окно YIN|отсчётов|При 16 кГц';

  @override
  String get critEdges =>
      'Начало и конец\nonset|Сдвинуть начало ноты|с|Минус сдвигает раньше: сеть отмечает текст чуть позже вступления голоса\ncoda_keep|Пропетый конечный согласный считается||Пропетые m, n, l входят в высоту\ncoda_tone|Тон после конечного согласного||Минимальная доля с надёжным тоном\ncoda_min|Самый короткий гласный перед конечным согласным|с|\nquiet_len|Тишина, закрывающая ноту|с|\nquiet_rel|Относительная тишина|x пика|Громкость ниже этой доли пика слога — тоже тишина\nquiet_after|Самый короткий гласный перед тишиной|с|\ndip_db|Более тихое возвращение после провала|дБ|Голос, вернувшийся настолько тише, — фоновый. 0 = выключено\ndip_rel|Дно провала|x пика|\ndip_window|Окно после провала|с|';

  @override
  String get critHeight =>
      'Высота\nconf|Минимальная уверенность детектора||В высоту входят только точки с такой уверенностью\nsmooth|Сглаживание кривой|кадров|Медиана, в кадрах по 10 мс\nattack|Пропускаемая атака|с|Начало гласного, которое не входит в высоту\nattack_min|Самый короткий гласный для пропуска атаки|с|\nmin_voiced|Минимум тона в слоге|с|Если тона меньше, слог остаётся без высоты\nquantile|Квантиль высоты||Высота ноты — этот квантиль точек (0,5 = медиана)\nsnap|Предпочтение гаммы песни|полутон|Цена ноты вне гаммы. 0 = без предпочтения\nfuse|Объединять детекторы||Наша нота, нота SwiftF0 и нота YIN соперничают в каждом куске';

  @override
  String get critSplit =>
      'Деление и соединение\nsplit_cost|Цена лишней ноты||Больше = меньше делений\nmin_piece|Минимальная длина куска|с|\nmin_diff|Минимальная разница между кусками|полутон|Соседи ближе этого становятся одним\nflat|Наибольшее колебание ровной высоты|полутон|Что колеблется сильнее — наклон, он соединяется с соседом\nmax_join|Скачок, который не соединяется никогда|полутон|';

  @override
  String get critVibrato =>
      'Вибрато\nvibrato|Распознавать вибрато||Быстрое колебание вокруг среднего становится средним\nvib_min_hz|Минимальная частота|Гц|\nvib_max_hz|Максимальная частота|Гц|\nvib_window|Окно анализа|с|\nvib_cycles|Минимум колебаний|циклов|\nvib_share|Доля колебания в полосе||Доля энергии между двумя частотами\nvib_min|Минимальная амплитуда|полутон|Ниже этого — шум детектора\nvib_max|Максимальная амплитуда|полутон|Выше этого — трель или смена ноты';

  @override
  String get critRepeats =>
      'Повторяющиеся строки\nrep_vote|Голосование между строками с одной мелодией||Большинство исправляет выбивающуюся ноту\nrep_match|Одинаковый контур||Доля на той же ноте, чтобы две строки считались близнецами\nrep_cover|Контур с нотой в обеих||Минимальная доля времени\nrep_len|Похожие длительности||Минимальное отношение длительностей двух строк\nrep_votes|Минимум голосов||Считая саму строку';

  @override
  String get critSlides =>
      'Скольжения и мелизм\nslide_end|Не учитывать съезд||Голос, который падает или растёт в конце ноты, не входит в высоту\nslide_rate|Минимальная скорость скольжения|полутонов/с|\nslide_min|Минимальный размер скольжения|полутон|\nslide_max|Максимальная длительность скольжения|с|\nslide_edge|Край ноты|с|Скольжение ближе этого к краю — подъезд или съезд\nmel_len|Мелизм: минимальная длительность|с|Виден только в редакторе; ноты не меняет\nmel_range|Мелизм: минимальный диапазон высоты|полутонов|';

  @override
  String get critFill =>
      'Без высоты\nfill_second|Использовать второй детектор (YIN)||\nfill_conf|Минимальная уверенность YIN||\nfill_level|Минимальная громкость для YIN|x минимума|Доля минимальной громкости голоса\nfill_min|Минимум тона YIN в слоге|с|\nfill_spread|Наибольший разброс YIN|полутон|Между квартилями высоты\nfill_repeat|Копировать из другого повтора строки||Прежде чем копировать у соседей';

  @override
  String get critOctave =>
      'Октава\noct_pair|Похожие соседи|полутон|Обе должны быть ближе этого друг к другу\noct_tol|Допуск после смены октавы|полутон|\noct_far|Расстояние, при котором октава сомнительна|полутон|';

  @override
  String get critFile =>
      'Файл\nbpm|BPM файла||Точность времени: каждая доля длится 15/BPM с (400 = 37,5 мс)';

  @override
  String get critReview =>
      'Места для проверки\nrev_conf|Мало тона в слоге||Уверенность ниже этого становится местом для проверки\nrev_align|Неуверенная расстановка||Уверенность расстановки ниже этого становится местом для проверки\nrev_bonus|Запас к уверенности расстановки||Прибавляется к ней при расчёте уверенности\nrev_apart|Отличие от другого повтора|полутон|Предлагает варианты, только если нота отличается сильнее\nrev_min|Самый короткий слог с вариантами|с|\nrev_low|Низкий вариант (процентиль)|%|\nrev_high|Высокий вариант (процентиль)|%|\nrev_points|Минимум точек для варианта|кадров|';

  @override
  String get edKeyDelete => 'удалить';

  @override
  String get edKeyUndo => 'отменить';

  @override
  String get edKeyRedo => 'повторить';
}
