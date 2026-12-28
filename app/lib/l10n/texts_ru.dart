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
  String get shareYes => 'Отправить результат и голос';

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
      'В этой сессии не указано, какую версию с USDB пели, поэтому программа не может скачать песню. Можно послушать только голос, с кривой.';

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
  String get withdrawThis => 'Убрать из мирового рейтинга';

  @override
  String get withdrawAsk => 'Убрать эту сессию из мирового рейтинга?';

  @override
  String get withdrawDetail =>
      'Результат, голос и кривая исчезнут из мирового рейтинга. На компьютере, где пели, сессия останется, и её можно отправить снова.';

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
  String get autoVoiceSettings => 'Настроить автоматическую отправку';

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
