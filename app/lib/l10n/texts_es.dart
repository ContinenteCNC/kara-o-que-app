// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class TextsEs extends Texts {
  TextsEs([String locale = 'es']) : super(locale);

  @override
  String get sectionLibrary => 'Canciones';

  @override
  String get sectionRecordings => 'Grabaciones';

  @override
  String get sectionScores => 'Puntuaciones';

  @override
  String get sectionSettings => 'Ajustes';

  @override
  String get currentSinger => 'Usuario actual';

  @override
  String removedOld(String count) {
    return 'Para no pasar del límite, borré las grabaciones más antiguas: $count.';
  }

  @override
  String get sessionSaved => 'Sesión guardada.';

  @override
  String get space => 'Espacio';

  @override
  String get keyChoose => 'elegir';

  @override
  String get keySinger => 'usuario';

  @override
  String get keyListen => 'escuchar';

  @override
  String get keyListenRecording => 'escuchar la grabación';

  @override
  String get keyDelete => 'borrar';

  @override
  String get keyRemove => 'quitar';

  @override
  String get keyBack => 'volver';

  @override
  String get keyRecords => 'récords';

  @override
  String get keyHistory => 'historial';

  @override
  String get keyPause => 'pausa';

  @override
  String get keyLine => 'línea';

  @override
  String get keyYourVoice => 'tu voz';

  @override
  String get keyMusic => 'música';

  @override
  String get keyOriginal => 'voz original';

  @override
  String get keyEffects => 'efectos';

  @override
  String get keyAdjust => 'ajustar';

  @override
  String get keyExport => 'exportar';

  @override
  String get keyCategory => 'categoría';

  @override
  String get keyCategories => 'categorías';

  @override
  String get keySetting => 'ajuste';

  @override
  String get keySettings => 'ajustes';

  @override
  String get keyCalibrate => 'calibrar';

  @override
  String get keyNextField => 'campo siguiente';

  @override
  String get keyRecord => 'grabar';

  @override
  String get keyContinue => 'continuar';

  @override
  String get keySing => 'cantar';

  @override
  String get keyTone => 'tono';

  @override
  String get keySpeed => 'tempo';

  @override
  String get keyChangeSong => 'cambiar canción';

  @override
  String get keyOpen => 'abrir';

  @override
  String get keySearch => 'buscar';

  @override
  String get keySave => 'guardar';

  @override
  String get keySaveOff => 'guardar fuera del marcador';

  @override
  String get keyDiscard => 'descartar';

  @override
  String get keySingAgain => 'cantar de nuevo';

  @override
  String get keyToLibrary => 'volver a las canciones';

  @override
  String get keySaveAndBack => 'guardar y volver';

  @override
  String get keyLouder => 'subir volumen';

  @override
  String get keyStop => 'parar';

  @override
  String get keyChooseSinger => 'elegir usuario';

  @override
  String get keyNewSinger => 'nuevo usuario';

  @override
  String get music => 'Música';

  @override
  String get originalVoice => 'Voz original';

  @override
  String get yourVoice => 'Tu voz';

  @override
  String get muted => 'silenciado';

  @override
  String get pause => 'Pausa';

  @override
  String get goOn => 'Continuar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get back => 'Volver';

  @override
  String get close => 'Cerrar';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get delete => 'Borrar';

  @override
  String get remove => 'Quitar';

  @override
  String get change => 'Cambiar';

  @override
  String get choose => 'Elegir';

  @override
  String get start => 'Empezar';

  @override
  String get repeat => 'Repetir';

  @override
  String get everyone => 'Todos';

  @override
  String singerPicked(String name, String count) {
    return 'Usuario: $name ($count)';
  }

  @override
  String get singerSearch => 'Buscar usuario';

  @override
  String get singerNotFound => 'Ningún usuario con ese nombre';

  @override
  String get singersAway => 'Ya no están en Usuarios';

  @override
  String get keySingerList => 'lista de usuarios';

  @override
  String get noSinger => 'Sin usuario';

  @override
  String toneShort(String tone) {
    return 'tono $tone';
  }

  @override
  String get audioIsBack => 'El audio volvió. Pulsa Espacio para continuar.';

  @override
  String get micLevel => 'Nivel del micrófono';

  @override
  String get step1 => 'Quién canta';

  @override
  String get step2 => 'Canción';

  @override
  String get step3 => 'Antes de cantar';

  @override
  String get errUnknown => 'Algo salió mal';

  @override
  String get errNoMic => 'No encontré ningún micrófono';

  @override
  String get errNoMicDo => 'Conecta un micrófono e inténtalo de nuevo.';

  @override
  String get errNoOutput => 'No encontré ninguna salida de audio';

  @override
  String get errNoOutputDo =>
      'Conecta auriculares o altavoces e inténtalo de nuevo.';

  @override
  String get errAudio => 'El micrófono o la salida de audio no se abrió';

  @override
  String errAudioDo(String detail) {
    return 'Cierra otros programas que puedan estar usando el audio e inténtalo de nuevo. ($detail)';
  }

  @override
  String get errSong => 'No pude leer el archivo de esta canción';

  @override
  String get errSongDo => 'Su .txt no se abrió o no está en formato UltraStar.';

  @override
  String errSongLine(String line) {
    return 'Hay un error en la línea $line de su .txt.';
  }

  @override
  String get errMusicMissing =>
      'El audio de esta canción no está en la carpeta';

  @override
  String get errMusicMissingDo =>
      'El .txt indica un archivo que no está a su lado.';

  @override
  String get errMusic => 'No pude abrir el audio de esta canción';

  @override
  String errMusicDo(String detail) {
    return 'El archivo puede estar dañado o en un formato desconocido. ($detail)';
  }

  @override
  String get errName => 'Falta el nombre';

  @override
  String get errNameDo => 'Escribe un nombre para el usuario.';

  @override
  String get errNewer => 'Tus datos son de una versión más nueva';

  @override
  String get errNewerDo => 'Actualiza Kara-o-que? para abrirlos.';

  @override
  String get errStorage => 'No pude guardar o leer los datos';

  @override
  String errStorageDo(String detail) {
    return 'Revisa el espacio libre en el disco. ($detail)';
  }

  @override
  String get errTool => 'Cambiar el tono necesita UVR';

  @override
  String get errToolDo =>
      'Instala Ultimate Vocal Remover en este equipo o canta en el tono original.';

  @override
  String get errTone => 'No pude cambiar el tono';

  @override
  String errToneDo(String detail) {
    return 'Canta en el tono original o inténtalo de nuevo. ($detail)';
  }

  @override
  String get errCancelled => 'Cancelado';

  @override
  String get errCancelledDo => 'No se cambió nada.';

  @override
  String get errVoice => 'Falta el archivo de la grabación';

  @override
  String get errVoiceDo =>
      'La voz grabada ya no está en la carpeta. La puntuación sigue en el historial.';

  @override
  String get errExport => 'No pude exportar';

  @override
  String errExportDo(String detail) {
    return 'Revisa el espacio libre y la carpeta de exportación. ($detail)';
  }

  @override
  String get errNotHeard => 'El micrófono no oyó los sonidos';

  @override
  String get errNotHeardDo =>
      'Acerca el auricular al micrófono, sube el volumen e inténtalo de nuevo.';

  @override
  String get songRecord => 'Récord de la canción';

  @override
  String get goldenNotes => 'Notas doradas';

  @override
  String get openingSong => 'Abriendo la canción…';

  @override
  String get recordMyVoice => 'Grabar mi voz';

  @override
  String recordLimit(String mb, String count) {
    return 'El límite es $mb MB: al guardar, borro las grabaciones más antiguas ($count).';
  }

  @override
  String get recordHint =>
      'Guarda tu voz, sin la música, para escucharla después.';

  @override
  String get volumes => 'VOLÚMENES';

  @override
  String get guideHint => 'Una guía suave de fondo';

  @override
  String get noVocal => 'Esta canción no tiene la voz separada';

  @override
  String get deviceFallback =>
      'El dispositivo elegido en los ajustes no está conectado; uso el predeterminado de Windows.';

  @override
  String get changeSong => 'Cambiar canción';

  @override
  String get sing => 'Cantar';

  @override
  String get tone => 'Tono';

  @override
  String get toneOriginal => 'Original';

  @override
  String toneValue(String tone) {
    return '$tone semitonos';
  }

  @override
  String toneValueOne(String tone) {
    return '$tone semitono';
  }

  @override
  String get toneHint =>
      'Más grave o más agudo; fuera del original la puntuación queda solo en el historial';

  @override
  String get toneSlow =>
      'La primera vez en este tono tarda cerca de un minuto en prepararse';

  @override
  String get toneNoTool => 'Necesita Ultimate Vocal Remover instalado';

  @override
  String preparingTone(String tone) {
    return 'Preparando la canción en el tono $tone…';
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
      'Más lento o más rápido; fuera del original la puntuación queda solo en el historial';

  @override
  String get speedSlow =>
      'La primera vez en este tempo tarda cerca de un minuto en prepararse';

  @override
  String speedShort(String percent) {
    return 'tempo $percent %';
  }

  @override
  String preparingSpeed(String percent) {
    return 'Preparando la canción al $percent % del tempo…';
  }

  @override
  String preparingBoth(String tone, String percent) {
    return 'Preparando la canción en el tono $tone al $percent % del tempo…';
  }

  @override
  String get changedOffBoard =>
      'Tono o tempo cambiado: queda solo en el historial, fuera del marcador';

  @override
  String get filterAll => 'Todas';

  @override
  String get filterReady => 'Listas';

  @override
  String get filterDuets => 'Dúos';

  @override
  String get filterNever => 'Nunca cantadas';

  @override
  String get filterRecord => 'Con récord';

  @override
  String get songBroken =>
      'El .txt de esta canción tiene un error y no se abre.';

  @override
  String get songNoAudio => 'El audio de esta canción no está en su carpeta.';

  @override
  String get searchingSongs => 'Buscando canciones…';

  @override
  String get searchHint => 'Busca por título, artista o letra (Ctrl+F)';

  @override
  String get noSongs => 'Todavía no hay canciones';

  @override
  String noSongsDetail(String folders) {
    return 'Pon canciones de UltraStar (.txt y audio) en:\n$folders';
  }

  @override
  String get searchAgain => 'Buscar de nuevo';

  @override
  String get nothingFound => 'No encontré canciones';

  @override
  String get colSong => 'CANCIÓN';

  @override
  String get colLength => 'DURACIÓN';

  @override
  String get colRecord => 'RÉCORD';

  @override
  String get colState => 'ESTADO';

  @override
  String get stateReady => 'Lista';

  @override
  String get stateNoSplit => 'Sin voz separada';

  @override
  String get stateNoAudio => 'Sin audio';

  @override
  String get stateBroken => 'Error en el .txt';

  @override
  String duetBy(String artist) {
    return '$artist · dúo';
  }

  @override
  String get incompleteSong => 'Canción incompleta';

  @override
  String jumped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Saltaste $n veces',
      one: 'Saltaste una parte',
    );
    return '$_temp0';
  }

  @override
  String get practice => 'Práctica';

  @override
  String newRecord(String name) {
    return 'Nuevo récord: $name';
  }

  @override
  String get completeSong => 'Canción completa';

  @override
  String aboveRecord(String difference, String best) {
    return '+$difference sobre el récord anterior ($best)';
  }

  @override
  String belowRecord(String difference, String best) {
    return 'A $difference de tu récord ($best)';
  }

  @override
  String get notesInTune => 'Notas afinadas';

  @override
  String get golden => 'Doradas';

  @override
  String get partSung => 'Parte cantada';

  @override
  String get toLibrary => 'Volver a las canciones';

  @override
  String get saveOn => 'Guardar en el marcador';

  @override
  String get save => 'Guardar';

  @override
  String get saveOff => 'Guardar fuera del marcador';

  @override
  String get discard => 'Descartar';

  @override
  String get singAgain => 'Cantar de nuevo';

  @override
  String get saving => 'Guardando…';

  @override
  String get savedBoth => 'Puntuación y grabación guardadas.';

  @override
  String get savedScore => 'Puntuación guardada.';

  @override
  String get saveBothHint =>
      'Al guardar se conservan la puntuación y la grabación de tu voz.';

  @override
  String get saveScoreHint =>
      'Esta vez no se grabó; al guardar se conserva la puntuación.';

  @override
  String get none => 'Ninguna';

  @override
  String ofTotal(String part, String total) {
    return '$part de $total';
  }

  @override
  String get noGolden => 'Esta canción no tiene';

  @override
  String ofYourPoints(String points) {
    return '$points de tus puntos';
  }

  @override
  String get averageTuning => 'Afinación media';

  @override
  String get noNoteInTune => 'Ninguna nota afinada';

  @override
  String get wellCentered => 'Bien centrada';

  @override
  String get nearCenter => 'Cerca del centro';

  @override
  String get onTheEdge => 'En el borde de las notas';

  @override
  String get bestLine => 'Mejor línea';

  @override
  String get noneYet => 'Ninguna todavía';

  @override
  String get length => 'Duración';

  @override
  String get wholeSong => 'Canción completa';

  @override
  String get stoppedEarly => 'Parada antes del final';

  @override
  String get songScores => 'PUNTUACIONES DE ESTA CANCIÓN';

  @override
  String get nobodyYet => 'Nadie ha cantado esta canción completa todavía.';

  @override
  String get pointsCaps => 'PUNTOS';

  @override
  String get recordingNow => 'grabando';

  @override
  String get recordingFailed => 'la grabación falló';

  @override
  String goldenCount(String hit, String total) {
    return 'Doradas $hit / $total';
  }

  @override
  String get perfect => '¡Perfecto!';

  @override
  String get great => '¡Muy bien!';

  @override
  String get good => '¡Bien!';

  @override
  String get almost => '¡Casi!';

  @override
  String get enterShowsResult => 'Enter muestra el resultado';

  @override
  String get audioOff => 'El audio se desconectó';

  @override
  String get paused => 'En pausa';

  @override
  String get audioOffDetail =>
      'El micrófono o la salida de audio se desconectó. Vuelve a conectarlo: la canción sigue desde el inicio de la línea.';

  @override
  String get stopDetail =>
      'Una canción parada a la mitad queda en el historial, pero no cuenta como récord.';

  @override
  String get nothingSung => 'Todavía no has cantado nada.';

  @override
  String get discardAndLeave => 'Descartar y salir';

  @override
  String get leave => 'Salir';

  @override
  String get saveAndLeave => 'Guardar y salir';

  @override
  String get restart => 'Empezar de nuevo';

  @override
  String get whoSings => '¿Quién canta?';

  @override
  String toSing(String title, String artist) {
    return 'Para cantar $title, de $artist.';
  }

  @override
  String sessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sesiones',
      one: '1 sesión',
      zero: 'Nunca cantó',
    );
    return '$_temp0';
  }

  @override
  String sessionsAndRecord(String sessions, String record) {
    return '$sessions · récord $record';
  }

  @override
  String get newSinger => 'Nuevo usuario';

  @override
  String get newUserAccount =>
      'Cada persona canta con su propia cuenta: las puntuaciones se guardan con ella y pueden ir a la clasificación mundial. Allí solo aparece el nombre de usuario, nunca el correo.';

  @override
  String get newUserMany =>
      'A diferencia de la mayoría de los programas, aquí varias personas pueden seguir conectadas a la vez, cada una en su cuenta. Cada una entra una vez; después basta con elegir tu tarjeta antes de cantar, sin cerrar la cuenta de nadie.';

  @override
  String get guest => 'Invitado';

  @override
  String get guestHint => 'Sin cuenta · solo en el historial';

  @override
  String get guestOffBoard =>
      'Invitado: la puntuación queda solo en el historial, fuera de cualquier clasificación';

  @override
  String get country => 'País';

  @override
  String get countryHint =>
      'La bandera aparece junto a tu nombre en la clasificación mundial';

  @override
  String get countrySearch => 'Buscar país';

  @override
  String get countryNone => 'Sin país';

  @override
  String accountTitle(String name) {
    return 'Cuenta $name';
  }

  @override
  String get accountHint =>
      'Nombre de usuario, correo, contraseña, país o eliminar la cuenta';

  @override
  String get accountEdit => 'Editar cuenta';

  @override
  String get accountUsername => 'Cambiar el nombre de usuario';

  @override
  String accountUsernameDone(String name) {
    return 'Ahora eres $name en la clasificación mundial, también en las puntuaciones antiguas.';
  }

  @override
  String get accountEmail => 'Cambiar el correo';

  @override
  String accountEmailIntro(String email) {
    return 'Ahora: $email. Enviamos un enlace al correo nuevo (y otro al actual); el cambio solo vale después de confirmar.';
  }

  @override
  String get accountNewEmail => 'Correo nuevo';

  @override
  String get accountEmailSend => 'Enviar el enlace';

  @override
  String accountEmailSent(String email) {
    return 'Enlace enviado a $email. Hasta que confirmes, la cuenta sigue con el correo actual.';
  }

  @override
  String get accountPassword => 'Cambiar la contraseña';

  @override
  String get accountCurrentPassword => 'Contraseña actual';

  @override
  String get accountNewPassword => 'Contraseña nueva';

  @override
  String get accountPasswordDone => 'Contraseña cambiada.';

  @override
  String get accountSamePassword => 'La contraseña nueva es igual a la actual.';

  @override
  String get accountDelete => 'Eliminar la cuenta';

  @override
  String get accountDeleteHint =>
      'Borra la cuenta y todas tus puntuaciones de la clasificación mundial. No se puede deshacer';

  @override
  String get accountDeleteGo => 'Eliminar';

  @override
  String accountDeleteAsk(String name) {
    return '¿Eliminar la cuenta $name?';
  }

  @override
  String get accountDeleteDetail =>
      'La cuenta, el nombre de usuario y todas las puntuaciones y voces enviadas a la clasificación mundial se borran para siempre. En este ordenador el usuario sigue, con el historial y las grabaciones, pero sin cuenta.';

  @override
  String get accountDeletePassword => 'Escribe la contraseña para confirmar.';

  @override
  String get accountDeleted =>
      'Cuenta eliminada. El usuario sigue en este ordenador, sin cuenta.';

  @override
  String get forgotPassword => 'Olvidé la contraseña';

  @override
  String get forgotIntro =>
      'Escribe el correo de la cuenta. Te enviamos un código para crear una contraseña nueva aquí mismo.';

  @override
  String get forgotSend => 'Enviar el código';

  @override
  String forgotSent(String email) {
    return 'Si $email tiene cuenta, el código llega en un momento (mira también en spam). Escribe el código y la contraseña nueva.';
  }

  @override
  String get forgotCode => 'Código del correo';

  @override
  String get forgotResend => 'Enviar de nuevo';

  @override
  String get forgotWrongCode =>
      'Código incorrecto o caducado. Revísalo o pide otro.';

  @override
  String get forgotDone =>
      'Contraseña cambiada. Entra con la contraseña nueva.';

  @override
  String get support => 'Apoyar el proyecto';

  @override
  String get supportHint =>
      'Kara-o-que? es gratuito. Si quieres ayudar, esto abre la página de Ko-fi en el navegador';

  @override
  String get name => 'Nombre';

  @override
  String get register => 'Añadir';

  @override
  String get noRecordings => 'Todavía no hay grabaciones';

  @override
  String get noRecordingsDetail => 'Activa “Grabar mi voz” antes de cantar.';

  @override
  String get deleteRecording => '¿Borrar la grabación?';

  @override
  String deleteRecordingDetail(String title, String when) {
    return '$title, $when. El archivo se borra para siempre; la puntuación queda en el historial.';
  }

  @override
  String sungFor(String time) {
    return '$time cantados';
  }

  @override
  String get lostSong => 'Sin la canción';

  @override
  String get lostTip =>
      'La canción ya no está en este ordenador. Abre la grabación para recuperarla o para escuchar solo la voz.';

  @override
  String get lostUnknown =>
      'El programa no sabe de qué versión de USDB vino esta canción, así que no puede descargarla. Puedes escuchar solo la voz.';

  @override
  String get cantOpen => 'No se puede abrir';

  @override
  String get openingRecording => 'Abriendo la grabación…';

  @override
  String get escGoesBack => 'Esc vuelve a la lista';

  @override
  String get effectsOn => 'Efectos activados';

  @override
  String get effectsOff => 'Efectos desactivados';

  @override
  String gainNow(String db) {
    return 'Volumen de la voz grabada: $db dB';
  }

  @override
  String songGainNow(String db) {
    return 'Solo esta canción: $db dB';
  }

  @override
  String get outputLost =>
      'La salida de audio se desconectó. Vuelve a conectarla para continuar.';

  @override
  String get musicChanged =>
      'El audio de la canción cambió después de la grabación: la voz puede quedar desfasada.';

  @override
  String get voiceEffects => 'Efectos de voz';

  @override
  String get voiceEffectsHint =>
      'Se aplican al escuchar y al exportar. El archivo grabado no cambia.';

  @override
  String get voiceGain => 'Volumen de la voz grabada';

  @override
  String get voiceGainHint => 'Para todas las grabaciones';

  @override
  String get songGain => 'Volumen solo de esta canción';

  @override
  String get songGainHint => 'Se suma al volumen general, para este usuario';

  @override
  String get reverb => 'Reverberación';

  @override
  String get reverbHint => 'El eco de una sala';

  @override
  String get room => 'Sala';

  @override
  String get roomSmall => 'Sala pequeña';

  @override
  String get roomStage => 'Escenario';

  @override
  String get roomChurch => 'Iglesia';

  @override
  String get compression => 'Compresión';

  @override
  String get compressionHint => 'Acerca las partes suaves y fuertes';

  @override
  String get low => 'Graves';

  @override
  String get mid => 'Medios';

  @override
  String get high => 'Agudos';

  @override
  String get lowCut => 'Cortar retumbo grave';

  @override
  String get lowCutHint => 'Quita golpes y vibraciones del micrófono';

  @override
  String get export => 'Exportar';

  @override
  String get exported => 'Exportado';

  @override
  String get exportWhat => 'Qué exportar';

  @override
  String get exportFormat => 'Formato';

  @override
  String get voiceAndMusic => 'Voz y música';

  @override
  String get voiceOnly => 'Solo voz';

  @override
  String get fileVoiceAndMusic => 'voz y música';

  @override
  String get fileVoiceOnly => 'solo voz';

  @override
  String get exportHint =>
      'Sale tal como suena, con los volúmenes y efectos actuales.';

  @override
  String get video => 'Vídeo';

  @override
  String get fileVideo => 'vídeo';

  @override
  String get videoFps => 'Fotogramas por segundo';

  @override
  String get videoFpsHint =>
      '30: archivo más pequeño y listo antes; 60: movimiento más suave';

  @override
  String get videoHint =>
      'La curva, la letra y la puntuación, con los volúmenes y efectos actuales. Tarda unos minutos.';

  @override
  String get errVideoTool => 'Exportar vídeo necesita UVR';

  @override
  String get errVideoToolDo =>
      'El programa que hace el MP4 viene con Ultimate Vocal Remover. Instala UVR 6 en este equipo.';

  @override
  String timeLeft(String time) {
    return 'quedan $time';
  }

  @override
  String get showInFolder => 'Mostrar en la carpeta';

  @override
  String get records => 'Récords';

  @override
  String get history => 'Historial';

  @override
  String get noRecords => 'Todavía no hay récords';

  @override
  String get noRecordsDetail =>
      'Canta una canción completa para entrar en el marcador.';

  @override
  String get noSessions => 'Todavía no hay sesiones';

  @override
  String get noSessionsDetail => 'Cada vez que cantes y guardes aparece aquí.';

  @override
  String get recordingWasDeleted => 'La grabación de esta sesión se borró.';

  @override
  String get sessionNotRecorded => 'Esta sesión no se grabó.';

  @override
  String get incomplete => 'Incompleta';

  @override
  String get offScores => 'Fuera del marcador';

  @override
  String get oldCount => 'Puntuación antigua';

  @override
  String get hasRecording => 'Tiene grabación';

  @override
  String get catAudio => 'Audio';

  @override
  String get catMicrophone => 'Micrófono y detección';

  @override
  String get catVoice => 'Voz y efectos';

  @override
  String get catVolumes => 'Volúmenes iniciales';

  @override
  String get catRecordings => 'Grabaciones';

  @override
  String get catSongs => 'Canciones y separación';

  @override
  String get catLook => 'Apariencia e idioma';

  @override
  String get catSingers => 'Usuarios';

  @override
  String get noSingers => 'Todavía no hay usuarios';

  @override
  String get microphone => 'Micrófono';

  @override
  String get output => 'Salida de audio';

  @override
  String get systemDefault => 'Predeterminado de Windows';

  @override
  String get deviceOff =>
      'No está conectado ahora; uso el predeterminado de Windows';

  @override
  String get delay => 'Compensación de retardo';

  @override
  String get delayHint =>
      'Tiempo desde que sale el sonido hasta que vuelve tu voz. Mídelo con “Calibrar audio”.';

  @override
  String delayMeasured(String when) {
    return 'Medido el $when';
  }

  @override
  String get calibrate => 'Calibrar audio';

  @override
  String get calibrateHint =>
      'Mide el retardo con el auricular pegado al micrófono';

  @override
  String get calibrateSteps =>
      'Pega un lado del auricular al micrófono y deja el volumen de Windows en un nivel normal. Tocaré sonidos cortos durante 14 segundos. Quédate en silencio.';

  @override
  String get calibrating =>
      'Midiendo. Quédate en silencio y no muevas el auricular.';

  @override
  String calibrated(String heard, String played) {
    return 'El micrófono oyó $heard de $played sonidos, y el retardo fue estable.';
  }

  @override
  String calibrationShaky(String heard, String played) {
    return 'El micrófono oyó $heard de $played sonidos, pero el retardo varió. Acerca más el auricular y repite.';
  }

  @override
  String get useThis => 'Usar este valor';

  @override
  String get sameVolume => 'Mismo volumen en todas las canciones';

  @override
  String get sameVolumeHint =>
      'Iguala canciones grabadas más fuertes o más suaves';

  @override
  String get micHeard => 'Oyendo tu voz';

  @override
  String get micQuiet => 'Por debajo del volumen mínimo: cuenta como silencio';

  @override
  String get sensitivity => 'Sensibilidad del micrófono';

  @override
  String get sensitivityHint =>
      'Volumen mínimo para contar como voz. Más bajo oye sonidos más suaves.';

  @override
  String get anyOctave => 'Aceptar cualquier octava';

  @override
  String get anyOctaveHint =>
      'Cantar la misma nota más grave o más aguda también cuenta';

  @override
  String get whenSinging => 'AL CANTAR';

  @override
  String get whenListening => 'AL ESCUCHAR GRABACIONES';

  @override
  String get recordByDefault => 'Empezar con la grabación activada';

  @override
  String get recordByDefaultHint => 'Puedes cambiarlo antes de cada canción';

  @override
  String get spaceLimit => 'Espacio para grabaciones';

  @override
  String spaceLimitHint(String mb) {
    return 'En uso: $mb MB. Al pasar el límite, se borran las más antiguas.';
  }

  @override
  String get recordingsFolder => 'Carpeta de grabaciones';

  @override
  String get exportFolder => 'Carpeta de exportación';

  @override
  String get songFolders => 'Carpeta de canciones';

  @override
  String get songFolder => 'Carpeta de canciones';

  @override
  String get addFolder => 'Añadir una carpeta';

  @override
  String get addFolderHint =>
      'Una carpeta con canciones de UltraStar; incluye las subcarpetas';

  @override
  String get lastFolder => 'Hace falta al menos una carpeta de canciones.';

  @override
  String get removeFolder => '¿Quitar esta carpeta de la lista?';

  @override
  String removeFolderDetail(String path) {
    return '$path\nNo se borra nada del disco.';
  }

  @override
  String get uvrMissing => 'Separa la voz de la música y cambia el tono';

  @override
  String get installed => 'Instalado';

  @override
  String get notInstalled => 'No instalado';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'El mismo de Windows';

  @override
  String get fullScreen => 'Pantalla completa';

  @override
  String get fullScreenHint => 'F11 cambia en cualquier pantalla';

  @override
  String get version => 'Versión';

  @override
  String removeSinger(String name) {
    return '¿Salir y quitar a $name de la lista?';
  }

  @override
  String get removeSingerDetail =>
      'Las puntuaciones y grabaciones se conservan. Añadir el mismo nombre lo trae todo de vuelta.';

  @override
  String get removeAccountDetail =>
      'Sale de la cuenta en este PC y quita el usuario de la lista. Las puntuaciones y grabaciones se conservan y vuelven cuando entres de nuevo en esa cuenta.';

  @override
  String deviceOn(String name) {
    return 'Conectado: $name';
  }

  @override
  String deviceGone(String name) {
    return 'Desconectado: $name';
  }

  @override
  String get keyOriginalCurve => 'curva original';

  @override
  String get keyDiagnostics => 'diagnóstico';

  @override
  String get originalShown => 'Curva de la voz original visible';

  @override
  String get originalHidden => 'Curva de la voz original oculta';

  @override
  String get showOriginal => 'Mostrar la curva de la voz original';

  @override
  String get showOriginalHint =>
      'C la cambia durante la canción; también vale en las grabaciones';

  @override
  String get cover => 'Cobertura';

  @override
  String get showMomentum => 'Mostrar los indicadores de racha y cobertura';

  @override
  String get showMomentumHint =>
      'La racha sube con cada caja acertada y baja con cada error. La cobertura es cuánto de las últimas cajas cantaste afinado. No cambian la puntuación';

  @override
  String get difficulty => 'Dificultad de los indicadores';

  @override
  String get difficultyEasy => 'Fácil';

  @override
  String get difficultyMedium => 'Medio';

  @override
  String get difficultyHard => 'Difícil';

  @override
  String get difficultyHint =>
      'Vale desde la próxima canción y se guarda con la sesión. Cuanto más difícil, más afinación hace falta para subir y más se pierde con un error. No cambia la puntuación';

  @override
  String get gaugeSize => 'Tamaño de los indicadores';

  @override
  String get gaugeSizeHint => 'Vale al cantar y al escuchar grabaciones';

  @override
  String get gaugeSmall => 'Pequeño';

  @override
  String get gaugeMedium => 'Mediano';

  @override
  String get gaugeLarge => 'Grande';

  @override
  String get momentumCold => 'Frío';

  @override
  String get momentumWarm => 'Calentando';

  @override
  String get momentumHot => 'En racha';

  @override
  String get momentumFire => '¡En llamas!';

  @override
  String bestMomentum(String count, String level) {
    return 'Mejor racha: $count ($level)';
  }

  @override
  String get momentumRecord => '¡Récord personal!';

  @override
  String get perfectRun => '¡Sin fallar ninguna caja!';

  @override
  String get diagQuiet => 'Muy bajo';

  @override
  String get diagNoise => 'No periódico';

  @override
  String get diagVoice => 'Tiene altura';

  @override
  String get diagTooShort => 'Muy corto';

  @override
  String get diagLevel => 'Volumen';

  @override
  String get diagPeriod => 'Periodicidad';

  @override
  String diagLimit(String value, String limit) {
    return '$value (límite $limit)';
  }

  @override
  String get diagAnalyzing => 'Voz original: analizando…';

  @override
  String get diagNoOriginal =>
      'Voz original: esta canción no tiene la voz separada';

  @override
  String diagCoverage(String part) {
    return '$part de la voz tiene altura con estos límites';
  }

  @override
  String diagLatency(String input, String output, String delay) {
    return 'Windows: entrada $input ms, salida $output ms · retardo $delay ms';
  }

  @override
  String diagFaults(String output, String mic) {
    return 'Cortes: $output en la salida, $mic en el micrófono';
  }

  @override
  String get diagNoFaults => 'Sin cortes de audio';

  @override
  String diagStalls(String count) {
    return 'Pantalla trabada (más de 0,1 s): $count';
  }

  @override
  String get diagNoStalls => 'La pantalla no se trabó';

  @override
  String diagPeak(String db) {
    return 'Pico en esta canción: $db dB (0 = satura)';
  }

  @override
  String get diagClipped => 'Saturó: baja la ganancia del micrófono';

  @override
  String get addSongs => 'Añadir canciones';

  @override
  String get keyAddSongs => 'añadir canciones';

  @override
  String get addStep1 => 'Busca la canción en USDB';

  @override
  String get addStep1Do =>
      'El sitio de UltraStar tiene las notas y la letra. Descarga el .txt (se necesita una cuenta gratuita).';

  @override
  String get addStep2 => 'Pon el .txt en la carpeta de entrada';

  @override
  String get addStep3 => 'Preparar';

  @override
  String get addStep3Do =>
      'El programa descarga el audio del vídeo de YouTube indicado en el .txt y separa la voz del instrumental.';

  @override
  String get openUsdb => 'Abrir USDB';

  @override
  String get openInbox => 'Abrir la carpeta';

  @override
  String prepareN(String count) {
    return 'Preparar $count';
  }

  @override
  String get prepareNone => 'Nada que preparar';

  @override
  String get stopPreparing => 'Parar';

  @override
  String get haveFolder => '¿Ya tienes canciones de UltraStar en este equipo?';

  @override
  String get addSongFolder => 'Añadir la carpeta';

  @override
  String get inboxEmpty => 'La carpeta de entrada está vacía';

  @override
  String get inboxEmptyDo => 'Los .txt que pongas ahí aparecen aquí.';

  @override
  String get issueNotASong => 'No es una canción de UltraStar';

  @override
  String get issueNoVideo => 'Sin enlace de YouTube en la etiqueta #VIDEO';

  @override
  String get issueFolderExists => 'Ya existe una carpeta con este nombre';

  @override
  String get prepWaiting => 'En cola';

  @override
  String get prepReady => 'Lista para preparar';

  @override
  String get prepDone => 'Lista para cantar';

  @override
  String get stepStarting => 'Empezando';

  @override
  String get stepDownloader => 'Descargando yt-dlp (24 MB)';

  @override
  String get stepJsEngine => 'Descargando Deno (44 MB)';

  @override
  String get stepModel => 'Descargando el modelo de separación (913 MB)';

  @override
  String get stepDownloading => 'Descargando de YouTube';

  @override
  String get stepConverting => 'Convirtiendo el audio';

  @override
  String get stepUpdating => 'Actualizando yt-dlp';

  @override
  String get stepLoadingModel => 'Cargando el modelo de separación';

  @override
  String get stepSeparating => 'Separando la voz';

  @override
  String get stepSaving => 'Guardando voz e instrumental';

  @override
  String leftMinutes(String n) {
    return 'faltan unos $n min';
  }

  @override
  String leftSeconds(String n) {
    return 'faltan unos $n s';
  }

  @override
  String get uvrNeeded => 'Falta Ultimate Vocal Remover';

  @override
  String get uvrNeededDo =>
      'Es lo que separa la voz de la música. Instala la versión 6 y vuelve.';

  @override
  String get uvrDownload => 'Página de UVR';

  @override
  String get searchAgainShort => 'Buscar otra vez';

  @override
  String get noticeTitle => 'Antes de descargar';

  @override
  String get noticeText =>
      'Descarga solo canciones que tengas derecho a usar. El audio viene de YouTube y se queda en este equipo.';

  @override
  String get firstTimeTitle => 'La primera vez';

  @override
  String firstTimeText(String list) {
    return 'El programa descargará de los sitios oficiales, comprobando cada archivo:\n$list';
  }

  @override
  String get firstTimeTools => '• yt-dlp y Deno, para leer YouTube (68 MB)';

  @override
  String get firstTimeModel =>
      '• el modelo que separa la voz (913 MB, guardado en la carpeta de UVR)';

  @override
  String get continueAction => 'Continuar';

  @override
  String prepFinished(String done, String failed) {
    return 'Preparación terminada: $done listas, $failed con problemas.';
  }

  @override
  String get prepRunningExit => 'Se están preparando canciones';

  @override
  String get prepRunningExitDo =>
      'Cerrar ahora la detiene. La canción en curso vuelve a la cola.';

  @override
  String get closeAnyway => 'Cerrar';

  @override
  String get closeProgram => 'Cerrar el programa';

  @override
  String get separationModel => 'Modelo de separación';

  @override
  String get separationModelHint =>
      'El predeterminado es MB-Roformer-Kim. Otros modelos se instalan desde el propio UVR.';

  @override
  String get loadingModels => 'Leyendo los modelos de UVR…';

  @override
  String defaultModel(String name) {
    return '$name (predeterminado)';
  }

  @override
  String get errNoUvr => 'Falta Ultimate Vocal Remover';

  @override
  String get errNoUvrDo =>
      'Instala UVR 6 para separar la voz de las canciones.';

  @override
  String get errFolderExists => 'Ya existe una carpeta con este nombre';

  @override
  String get errFolderExistsDo =>
      'Cambia el nombre del .txt o de la carpeta existente.';

  @override
  String get errDownload => 'No pude descargar de YouTube';

  @override
  String errDownloadDo(String detail) {
    return 'Revisa el enlace de la etiqueta #VIDEO. ($detail)';
  }

  @override
  String get errSeparation => 'UVR no separó la voz';

  @override
  String errSeparationDo(String detail) {
    return 'Inténtalo de nuevo o elige otro modelo. ($detail)';
  }

  @override
  String get errNoStems => 'Este modelo no separa la voz';

  @override
  String errNoStemsDo(String detail) {
    return 'Elige otro modelo en Ajustes > Canciones. ($detail)';
  }

  @override
  String get errNetwork => 'No pude descargar';

  @override
  String errNetworkDo(String detail) {
    return 'Revisa internet e inténtalo de nuevo; lo que ya llegó se conserva. ($detail)';
  }

  @override
  String get errCorrupted => 'El archivo descargado no coincide con el oficial';

  @override
  String errCorruptedDo(String detail) {
    return 'Inténtalo de nuevo. ($detail)';
  }

  @override
  String get errDiskFull => 'No hay espacio suficiente en el disco';

  @override
  String errDiskFullDo(String detail) {
    return 'Libera 1,1 GB en $detail.';
  }

  @override
  String get voiceHeard =>
      'Verde: el detector oye tu voz (volumen y rigor). Rojo: uno de los dos la bloqueó.';

  @override
  String get liveMonitor => 'Oír mi voz en el altavoz';

  @override
  String get liveMonitorHint =>
      'Retorno en vivo por la salida del programa, con los ajustes de Voz y efectos. Desactívalo si tu micrófono ya tiene retorno propio';

  @override
  String get liveMonitorVolume => 'Volumen del retorno';

  @override
  String get listenMic => 'Oír el micrófono en los auriculares';

  @override
  String get listenMicHint =>
      'Voz limpia, sin efectos, solo mientras esta pantalla esté abierta. Usa auriculares: en los altavoces la voz vuelve al micrófono y se acopla';

  @override
  String get listenWithFx => 'Oír mi voz con los efectos';

  @override
  String get listenWithFxHint =>
      'Canta y ajusta los efectos de abajo oyendo el resultado, solo mientras esta pantalla esté abierta. Usa auriculares. El volumen de la voz grabada no cambia lo que oyes aquí';

  @override
  String get uvrReminderTitle => 'Ultimate Vocal Remover 6 no se instaló';

  @override
  String get dontRemind => 'No recordar más';

  @override
  String get keyMonitor => 'voz en el altavoz';

  @override
  String get monitorName => 'Tu voz en el altavoz';

  @override
  String get voiceFile => 'Voz de un archivo en lugar del micrófono (prueba)';

  @override
  String get voiceFileHint =>
      'Para comparar versiones: la canción suena y la voz del archivo se mide como si viniera del micrófono. Usa una voz exportada sin efectos que empiece con la canción. No graba ni guarda.';

  @override
  String get voiceFilePick => 'Elegir archivo';

  @override
  String voiceFileBadge(String name) {
    return 'Prueba: voz de $name (no se guarda)';
  }

  @override
  String get voiceFileLoading => 'Abriendo el archivo...';

  @override
  String get voiceFileVolume => 'Voz del archivo';

  @override
  String get keyGreenHits => 'colores del acierto';

  @override
  String get greenHitsOn => 'Colores del acierto: sí';

  @override
  String get greenHitsOff => 'Colores del acierto: no';

  @override
  String get greenHits => 'Colores del acierto';

  @override
  String get greenHitsHint =>
      'Donde aciertas, la caja y la curva van del naranja (a medio semitono de la nota) al verde (a 0,1 o menos). Desactivado, la caja se pone verde y la curva es blanca. La puntuación no cambia. L cambia durante la canción';

  @override
  String get curveGap => 'Unir huecos cortos de la curva';

  @override
  String get curveGapHint =>
      'Los huecos de detección de hasta esta duración se unen; 0 = la curva se corta en cada hueco. No cambia la nota';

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
    return 'SwiftF0 $yin · volumen mínimo $gate dB · ventana $window · $low–$high Hz · $rate/s · acierto ±$tol · retardo $delay ms · octava $fold';
  }

  @override
  String get foldOn => 'sí';

  @override
  String get foldOff => 'no';

  @override
  String get catOnline => 'Clasificación mundial';

  @override
  String get onlineIntro =>
      'Cada usuario entra en su cuenta en la pantalla \"¿Quién canta?\" (E entra, C crea una cuenta), y varias personas pueden estar cada una en su cuenta en este ordenador. Las notas válidas van a la clasificación mundial, siempre con la voz grabada, cuando eliges (en el resultado o en el Historial) o todas solas. Allí solo aparece el nombre de usuario, nunca el email, y quien tiene cuenta puede escuchar. Para editar una cuenta o salir de ella, usa Ajustes > Usuarios.';

  @override
  String get onlineSignIn => 'Entrar';

  @override
  String get onlineSignInHint => 'Ya tengo una cuenta';

  @override
  String get onlineSignUp => 'Crear cuenta';

  @override
  String get onlineSignUpHint =>
      'Correo, contraseña y un nombre de usuario público';

  @override
  String onlineAccount(String name) {
    return 'Cuenta: $name';
  }

  @override
  String get onlineSignOut => 'Salir';

  @override
  String get onlineSinger => 'Cantante de esta cuenta';

  @override
  String get onlineSingerHint =>
      'Sus notas que valen récord pueden ir a la clasificación mundial';

  @override
  String get onlineNobody => 'Ninguno';

  @override
  String get onlineQueue => 'Cola de envío';

  @override
  String onlineQueueHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n puntuaciones en espera',
      one: '1 puntuación en espera',
      zero: 'Nada en espera',
    );
    return '$_temp0';
  }

  @override
  String get onlineSend => 'Enviar ahora';

  @override
  String get onlineEmail => 'Correo';

  @override
  String get onlineEmailHint =>
      'Solo para entrar y recuperar la contraseña; nunca aparece en la clasificación';

  @override
  String get onlinePassword => 'Contraseña';

  @override
  String get onlinePasswordHint => 'Al menos 8 caracteres';

  @override
  String get onlineUsername => 'Nombre de usuario';

  @override
  String get onlineUsernameRule =>
      'De 3 a 20 letras sin tilde, números, _ . o -; aparece en la clasificación';

  @override
  String get onlineCheckEmail =>
      'Cuenta creada. Abre el correo de confirmación y luego entra aquí.';

  @override
  String onlineSignedIn(String name) {
    return 'Has entrado como $name.';
  }

  @override
  String get onlineOffline =>
      'Sin conexión con la clasificación. Inténtalo más tarde.';

  @override
  String get onlineWrongLogin => 'Correo o contraseña incorrectos.';

  @override
  String get onlineEmailNotConfirmed =>
      'Falta confirmar el correo: abre el mensaje que recibiste.';

  @override
  String get onlineUsernameTaken => 'Ese nombre de usuario ya existe.';

  @override
  String get onlineWeakPassword =>
      'Contraseña débil: usa al menos 8 caracteres.';

  @override
  String get onlineEmailTaken => 'Ya existe una cuenta con ese correo.';

  @override
  String get onlineBadEmail => 'Ese correo no parece válido.';

  @override
  String get onlineTooMany => 'Demasiados intentos. Espera unos minutos.';

  @override
  String get onlineOther =>
      'La clasificación no lo aceptó ahora. Inténtalo más tarde.';

  @override
  String get onlineAutoSend => 'Enviar todas las notas solas';

  @override
  String get onlineAutoSendHint =>
      'Apagado: solo van las sesiones que elijas, en el resultado o en el Historial. Encendido: toda nota nueva que vale récord va sola, con la voz.';

  @override
  String get onlineSendThis => 'Enviar a la clasificación mundial';

  @override
  String get keySendOnline => 'enviar a la clasificación mundial';

  @override
  String get uploadPending =>
      'En la cola de la clasificación mundial: se envía cuando haya internet';

  @override
  String get uploadSent => 'Enviada a la clasificación mundial';

  @override
  String get uploadRefused => 'La clasificación mundial no aceptó esta nota';

  @override
  String get uploadNoAccount =>
      'Para enviarla a la clasificación mundial, este usuario necesita entrar en una cuenta (pantalla \"¿Quién canta?\", tecla E)';

  @override
  String get jumpedShort => 'Con saltos';

  @override
  String get whyIncomplete => 'No va al marcador: la canción no llegó al final';

  @override
  String get whyOff =>
      'No va al marcador: se guardó fuera de ella o es del invitado';

  @override
  String get whyOld =>
      'No va al marcador: la puntuación es de un cálculo antiguo';

  @override
  String get whyPractice =>
      'No va a la clasificación mundial: se cantó menos del 80 % de la canción';

  @override
  String get whyJumped =>
      'No va a la clasificación mundial: un salto pasó por encima de notas, hacia delante o hacia atrás';

  @override
  String get uploadNotEligible =>
      'Solo van a la clasificación mundial notas completas, sin saltos y que no son práctica';

  @override
  String get showPassword => 'Mostrar la contraseña';

  @override
  String get hidePassword => 'Ocultar la contraseña';

  @override
  String get uploadNoSummary =>
      'Esta sesión es de antes de la versión 0.11 y no tiene el resumen nota por nota que revisa la clasificación mundial: no se puede enviar';

  @override
  String get tabOnline => 'Mundial';

  @override
  String get tabLocal => 'Local';

  @override
  String get keyLocal => 'local';

  @override
  String get keyOnline => 'mundial';

  @override
  String get keyFilter => 'filtro';

  @override
  String get boardAll => 'Todas';

  @override
  String get boardMine => 'Solo las mías';

  @override
  String get boardEmpty => 'Aún no hay notas en la clasificación mundial';

  @override
  String get boardEmptyDetail =>
      'Canta una canción entera y envía la nota para verla aquí.';

  @override
  String get boardMineEmpty =>
      'Ninguna de tus canciones está en la clasificación mundial';

  @override
  String boardSingers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n personas',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String get keyOnlineSong => 'ver en la clasificación mundial';

  @override
  String get boardNoSong =>
      'Nadie ha enviado aún una nota de esta canción a la clasificación mundial';

  @override
  String get boardLoading => 'Cargando la clasificación mundial…';

  @override
  String get errNameTaken => 'Ese nombre ya está en uso';

  @override
  String get errNameTakenDo =>
      'Otro usuario de este ordenador ya se llama así. Cámbiale el nombre antes (clic derecho > Renombrar).';

  @override
  String linkAsk(String user, String account) {
    return '¿Vincular $user a la cuenta $account?';
  }

  @override
  String linkAskDetail(String user, String account) {
    return 'Las notas de $user en este ordenador pasan a ser de la cuenta $account, y el nombre pasa a ser $account. No se pierde nada del historial.';
  }

  @override
  String get link => 'Vincular';

  @override
  String get userSignIn => 'Entrar en una cuenta';

  @override
  String get userSignInAgain => 'Volver a entrar en la cuenta';

  @override
  String get rename => 'Renombrar';

  @override
  String get keySignIn => 'entrar con cuenta';

  @override
  String get keySignUp => 'crear cuenta';

  @override
  String get keyUserMenu => 'opciones del usuario';

  @override
  String get signInWithAccount => 'Entrar con una cuenta';

  @override
  String get userOnline => 'Conectado a la clasificación mundial';

  @override
  String get onlineNoLogin =>
      'Sin sesión en este ordenador: las notas esperan en la cola';

  @override
  String get youtubeAccount => 'Cuenta de YouTube';

  @override
  String get youtubeAccountHint =>
      'Para vídeos con restricción de edad. yt-dlp usa la sesión del navegador solo al descargar; el programa no guarda ni envía nada.';

  @override
  String get youtubeChromiumHint =>
      'En Windows, Chrome, Edge y similares suelen bloquear la lectura. Si falla, usa Firefox o un archivo de cookies.';

  @override
  String get youtubeAccountOff => 'Desactivada';

  @override
  String get youtubeAccountFile => 'Archivo de cookies';

  @override
  String get cookiesFile => 'Archivo de cookies';

  @override
  String get cookiesFileHint =>
      'cookies.txt exportado del navegador con una extensión (formato Netscape). Ningún archivo elegido.';

  @override
  String get youtubeWarnTitle => '¿Usar tu cuenta de YouTube?';

  @override
  String get youtubeWarnText =>
      'Para descargar vídeos con restricción de edad, yt-dlp leerá las cookies de YouTube del navegador elegido (o del archivo) en cada canción descargada, y entrará como tú. Debes tener la sesión de YouTube iniciada en ese navegador, con una cuenta de mayor de edad.\n\nKara-o-que no guarda, no muestra ni envía esas cookies: solo pasan a yt-dlp, en tu ordenador. Aun así, dan acceso a tu cuenta: no compartas el archivo de cookies.\n\nA Google no le gustan las descargas automáticas y, en casos raros, puede pedir verificación o limitar la cuenta. Si lo prefieres, usa una cuenta secundaria.';

  @override
  String get useAccount => 'Usar mi cuenta';

  @override
  String get errAgeRestricted => 'Vídeo con restricción de edad';

  @override
  String errAgeRestrictedDo(String where) {
    return 'YouTube solo permite este vídeo a cuentas de mayores de edad. Activa “Cuenta de YouTube” en $where e inténtalo de nuevo.';
  }

  @override
  String get errAgeAccount => 'YouTube no lo permitió ni con tu cuenta';

  @override
  String errAgeAccountDo(String detail) {
    return 'Comprueba que tienes la sesión de YouTube iniciada en ese navegador, con una cuenta de mayor de edad, e inténtalo de nuevo. ($detail)';
  }

  @override
  String get errCookies => 'No pude leer tu cuenta de YouTube';

  @override
  String errCookiesDo(String where, String detail) {
    return 'Cierra el navegador e inténtalo de nuevo. Chrome y Edge en Windows suelen bloquearlo: usa Firefox o un archivo de cookies en $where. ($detail)';
  }

  @override
  String get createScale => 'Crear escala';

  @override
  String get keyCreateScale => 'crear escala';

  @override
  String get scaleScreen => 'Escala de práctica';

  @override
  String get scaleIntro =>
      'El programa toca la escala con un piano y la añade a tus canciones. Las puntuaciones cuentan en las clasificaciones, como las de cualquier canción.';

  @override
  String get scaleKind => 'Escala';

  @override
  String get scaleMajor => 'Mayor';

  @override
  String get scaleNaturalMinor => 'Menor natural';

  @override
  String get scaleHarmonicMinor => 'Menor armónica';

  @override
  String get scaleMelodicMinor => 'Menor melódica';

  @override
  String get scaleMelodicHint =>
      'Sube con la 6.ª y la 7.ª mayores y baja como la menor natural';

  @override
  String get scaleMajorPentatonic => 'Pentatónica mayor';

  @override
  String get scaleMinorPentatonic => 'Pentatónica menor';

  @override
  String get scaleChromatic => 'Cromática';

  @override
  String get scaleDorian => 'Modo dórico';

  @override
  String get scalePhrygian => 'Modo frigio';

  @override
  String get scaleLydian => 'Modo lidio';

  @override
  String get scaleMixolydian => 'Modo mixolidio';

  @override
  String get scaleLocrian => 'Modo locrio';

  @override
  String get scaleTonic => 'Tónica';

  @override
  String get scaleTonicHint => 'La nota donde la escala empieza y termina';

  @override
  String get scaleOctave => 'Octava';

  @override
  String get scaleOctaveHint =>
      '4 es la octava del do central. Las voces graves suelen ir bien en 2 y 3; las agudas en 3 y 4';

  @override
  String get scaleSpan => 'Extensión';

  @override
  String get scaleSpanOne => '1 octava';

  @override
  String get scaleSpanTwo => '2 octavas';

  @override
  String get scaleDirection => 'Sentido';

  @override
  String get scaleUp => 'Sube';

  @override
  String get scaleDown => 'Baja';

  @override
  String get scaleUpDown => 'Sube y baja';

  @override
  String get scaleNoteLength => 'Duración de cada nota';

  @override
  String get scaleGap => 'Espacio entre notas';

  @override
  String get scaleGapHint =>
      'Silencio para respirar o prepararse para la siguiente nota';

  @override
  String get scaleRepeats => 'Repeticiones';

  @override
  String scaleSeconds(String s) {
    return '$s s';
  }

  @override
  String get scaleNotes => 'Notas';

  @override
  String scaleTotal(String time) {
    return 'Duración total: $time';
  }

  @override
  String get scaleCreate => 'Crear y abrir';

  @override
  String get scaleCreating => 'Creando la escala...';

  @override
  String get scaleCreated => 'Escala creada, ya está en Canciones';

  @override
  String get scaleExisted => 'Esta escala ya existía: abriéndola';

  @override
  String get scaleFolder => 'Escalas de práctica';

  @override
  String get scaleNoteNames => 'Do,Do#,Re,Re#,Mi,Fa,Fa#,Sol,Sol#,La,La#,Si';

  @override
  String get stateExercise => 'Escala de práctica';

  @override
  String get filterExercises => 'Escalas';

  @override
  String scaleTitle(String note, String scale) {
    return 'Escala $note $scale';
  }

  @override
  String get scaleSound => 'Sonido';

  @override
  String get scaleSoundPiano => 'Piano';

  @override
  String get scaleSoundSynth => 'Sintetizado';

  @override
  String get scaleSoundPianoHint =>
      'Piano de cola grabado (Salamander Grand Piano, de Alexander Holm, licencia CC-BY 3.0)';

  @override
  String get usdbSearch => 'Buscar en USDB';

  @override
  String get usdbIntro =>
      'Inicia sesión con tu cuenta de USDB para buscar canciones y descargar el .txt directamente en la carpeta de entrada.';

  @override
  String get usdbUser => 'Usuario de USDB';

  @override
  String get usdbPassword => 'Contraseña';

  @override
  String get usdbRemember => 'Recordar en este PC';

  @override
  String get usdbRememberHint =>
      'La contraseña se guarda en el Administrador de credenciales de Windows.';

  @override
  String get usdbSignIn => 'Entrar';

  @override
  String get usdbSignOut => 'Salir';

  @override
  String get usdbForget => 'Salir y olvidar la contraseña';

  @override
  String usdbSignedIn(String name) {
    return 'Conectado como $name';
  }

  @override
  String get usdbCreate => 'Crear cuenta en USDB';

  @override
  String get usdbOpenRegister => 'Registrarse en el sitio';

  @override
  String get usdbArtist => 'Artista';

  @override
  String get usdbTitle => 'Título';

  @override
  String get usdbFind => 'Buscar';

  @override
  String get usdbSearching => 'Buscando en USDB...';

  @override
  String get usdbNoResults => 'No se encontró ninguna canción.';

  @override
  String usdbResults(String count) {
    return '$count canciones encontradas';
  }

  @override
  String get usdbDownload => 'Descargar';

  @override
  String usdbDownloaded(String file) {
    return 'Guardado en la carpeta de entrada: $file';
  }

  @override
  String get usdbDownloadedMark => 'descargada';

  @override
  String get usdbHave => 'ya descargada';

  @override
  String get usdbSameName => 'Mismo nombre en tus canciones';

  @override
  String get usdbSameNameTip =>
      'Ya tienes una canción con este artista y título, pero no se puede saber si es esta misma versión del USDB. Si es otra, la descarga avisará de que la carpeta ya existe.';

  @override
  String get usdbDemo =>
      'Modo de demostración: un USDB de mentira, nada sale de este PC.';

  @override
  String get usdbLicenseTitle => 'Acuerdo de licencia de USDB';

  @override
  String get usdbLicenseText =>
      'Al crear la cuenta aceptas el acuerdo de licencia de USDB: el sitio guarda y revisa tus datos, y ofrece solo los archivos .txt (nunca audio ni vídeo). Lee el acuerdo completo en el sitio antes de aceptar.';

  @override
  String get usdbLicenseRead => 'Leer el acuerdo en el sitio';

  @override
  String get usdbAccept => 'Acepto';

  @override
  String usdbAcceptWait(String seconds) {
    return 'Acepto ($seconds)';
  }

  @override
  String get usdbEmail => 'Correo electrónico';

  @override
  String get usdbRepeat => 'Repetir la contraseña';

  @override
  String get usdbPasswordsDiffer => 'Las contraseñas no coinciden.';

  @override
  String get usdbCheckMail =>
      'Cuenta creada. Si USDB te envía un correo, confírmalo y luego entra aquí.';

  @override
  String get usdbAccountCreated => 'Cuenta creada y conectada.';

  @override
  String get usdbSigningIn => 'Entrando en USDB...';

  @override
  String get usdbFillSearch => 'Rellena al menos un campo de la búsqueda.';

  @override
  String get errUsdbOff => 'La búsqueda en USDB está desactivada';

  @override
  String get errUsdbOffDo =>
      'Se desactivó en config.json (\"usdb\": \"enabled\").';

  @override
  String get errUsdbLogin => 'Usuario o contraseña de USDB incorrectos';

  @override
  String get errUsdbLoginDo =>
      'Revisa lo que escribiste. Es la cuenta del sitio USDB, no la del clasificación mundial.';

  @override
  String get errUsdbRegister => 'USDB no aceptó el registro';

  @override
  String get errUsdbRegisterDo =>
      'Puede que el nombre esté en uso o que el correo no sea válido. Prueba otro nombre o regístrate en el sitio.';

  @override
  String get errUsdbSession => 'La sesión de USDB se cerró';

  @override
  String get errUsdbSessionDo => 'Vuelve a entrar en tu cuenta de USDB.';

  @override
  String get errUsdbSite => 'El sitio de USDB cambió';

  @override
  String get errUsdbSiteDo =>
      'El programa no entendió la página del sitio y necesita una actualización. La página quedó guardada en la carpeta de datos (usdb-paginas).';

  @override
  String get errUsdbBusy => 'USDB pidió esperar';

  @override
  String get errUsdbBusyDo =>
      'Demasiadas peticiones. Espera unos minutos y vuelve a intentarlo.';

  @override
  String get errUsdbOffline => 'Sin respuesta de USDB';

  @override
  String errUsdbOfflineDo(String detail) {
    return 'Revisa internet o inténtalo más tarde. ($detail)';
  }

  @override
  String get usdbPrepareNow => 'Preparar ahora';

  @override
  String get usdbAutoPrepare => 'Preparar canciones nuevas automáticamente';

  @override
  String get usdbAutoPrepareHint =>
      'Vale para las descargadas del USDB y para los .txt puestos en la carpeta de entrada: el programa descarga el audio de YouTube, separa la voz y la añade a tus canciones, una por vez. Una canción que falló no se reintenta sola.';

  @override
  String get usdbSingReady => 'Lista para cantar';

  @override
  String usdbSingReadyTell(String title) {
    return '$title está lista para cantar, en Canciones.';
  }

  @override
  String get usdbQueueTitle => 'Cola de canciones nuevas';

  @override
  String get usdbQueueContinue => 'Continuar';

  @override
  String get usdbQueueShow => 'Mostrar la cola';

  @override
  String get usdbQueueHide => 'Contraer la cola';

  @override
  String usdbQueueReady(String ready, String total) {
    return '$ready de $total listas';
  }

  @override
  String usdbQueueFailed(String count) {
    return '$count con problemas';
  }

  @override
  String get usdbQueueClear => 'Limpiar la lista';

  @override
  String get usdbQueuePaused => 'Cola detenida.';

  @override
  String get usdbQueued => 'En cola';

  @override
  String get usdbTxtDownloading => 'Descargando el .txt';

  @override
  String get usdbDownloadedOnly => 'Descargada (falta preparar)';

  @override
  String usdbQueueMore(String count) {
    return '+$count en cola';
  }

  @override
  String usdbSiteWait(String seconds) {
    return 'Esperando al sitio ($seconds s)';
  }

  @override
  String autoManyTitle(String count) {
    return '$count canciones esperando en la carpeta de entrada';
  }

  @override
  String get autoManyText =>
      'Prepararlas todas ahora lleva un buen rato (audio de YouTube y separación de la voz de cada una). Si prefieres, déjalo para después y usa el botón Preparar cuando quieras.';

  @override
  String get autoManyYes => 'Preparar todas';

  @override
  String get usdbWaitHint =>
      'El USDB pide esta espera antes de cada descarga. Se puede reducir subiendo algunas canciones tuyas a la base de datos del sitio:';

  @override
  String get prepDownloaded => 'Audio descargado, esperando la separación';

  @override
  String get youtubeParallel => 'Descargas de YouTube a la vez';

  @override
  String get youtubeParallelHint =>
      'Mientras se separa la voz de una canción (siempre una por vez), el audio de las siguientes ya se va descargando.';

  @override
  String get addStep2Usdb =>
      'Las canciones descargadas con \"Buscar en USDB\" ya van solas a esta carpeta.';

  @override
  String get addStep3AutoOn =>
      'Las canciones nuevas se preparan solas. Para desactivarlo, ve a Ajustes > Canciones y separación.';

  @override
  String get addStep3AutoOff =>
      'La preparación automática está desactivada. Para activarla, ve a Ajustes > Canciones y separación.';

  @override
  String get usdbMoreOptions => 'Más opciones de búsqueda';

  @override
  String get usdbFewerOptions => 'Menos opciones';

  @override
  String get usdbEdition => 'Edición';

  @override
  String get usdbLanguage => 'Idioma';

  @override
  String get usdbGenre => 'Género';

  @override
  String get usdbYear => 'Año';

  @override
  String get usdbCreator => 'Creador';

  @override
  String get usdbSortBy => 'Ordenar por';

  @override
  String get usdbOrderDefault => 'Orden del sitio';

  @override
  String get usdbOrderDate => 'Fecha';

  @override
  String get usdbOrderGolden => 'Notas doradas';

  @override
  String get usdbOrderRating => 'Valoración';

  @override
  String get usdbOrderViews => 'Visitas';

  @override
  String get usdbOrderLastChange => 'Última modificación';

  @override
  String get usdbAscending => 'Ascendente';

  @override
  String get usdbDescending => 'Descendente';

  @override
  String get usdbPerPage => 'Por página';

  @override
  String get usdbOnlyGolden => 'Solo con notas doradas';

  @override
  String get usdbOnlyChecked => 'Solo canciones revisadas [SC]';

  @override
  String get usdbPrevPage => 'Anterior';

  @override
  String get usdbNextPage => 'Siguiente';

  @override
  String usdbPage(String n) {
    return 'Página $n';
  }

  @override
  String get usdbSavedPassword =>
      'Contraseña guardada en el Administrador de credenciales de Windows.';

  @override
  String get usdbForgetSaved => 'Olvidar la contraseña guardada';

  @override
  String get usdbSavedNoReveal =>
      'La contraseña guardada no se muestra. Bórrala y escribe otra para cambiarla.';

  @override
  String get keyHear => 'escuchar la sesión';

  @override
  String get shareAsk => '¿Enviar esta sesión a la clasificación mundial?';

  @override
  String get shareDetail =>
      'La nota va junto con tu voz grabada y la curva de lo que cantaste. Quien tenga una cuenta podrá escucharla. La canción no se envía. Sin la voz, la nota no va. En la clasificación queda solo tu mejor sesión de cada canción, y puedes quitarla cuando quieras en Puntuaciones > Mundial; quien ya la escuchó puede haberse quedado con una copia.';

  @override
  String get shareYes => 'Enviar nota y voz';

  @override
  String get shareWorking => 'Enviando la nota y la voz…';

  @override
  String get shareNotBest =>
      'Ya tienes en la clasificación mundial una nota igual o mejor en esta canción';

  @override
  String shareBetter(Object points) {
    return 'Ya tienes $points puntos en esta canción en la clasificación mundial. Solo entra una nota mayor.';
  }

  @override
  String get shareFull =>
      'La clasificación mundial se quedó sin espacio. La sesión sigue en la cola y se intentará de nuevo más tarde.';

  @override
  String get hearThis => 'Escuchar esta sesión';

  @override
  String get hearNoLogin =>
      'Entra en una cuenta para usar esto (Ajustes > Usuarios)';

  @override
  String get hearGone =>
      'Esta sesión ya no se puede escuchar: quien la cantó dejó de compartirla';

  @override
  String get hearNone =>
      'Nadie ha compartido todavía una sesión de esta canción';

  @override
  String get hearWho => '¿A quién escuchar?';

  @override
  String get hearLoading => 'Descargando la sesión…';

  @override
  String get hearScale => 'Creando esta escala en tus canciones…';

  @override
  String get hearMissing => 'No tienes esta canción';

  @override
  String get hearMissingDownload =>
      'El programa puede descargarla ahora de USDB y YouTube y separar la voz. La sesión se abre sola al final. O escucha ya solo la voz, con la curva.';

  @override
  String get hearMissingUnknown =>
      'Esta sesión no dice qué versión de USDB se cantó, así que el programa no puede descargarla. Puedes escuchar solo la voz, con la curva.';

  @override
  String get hearDownload => 'Descargar la canción';

  @override
  String get hearOnlyVoice => 'Escuchar solo la voz';

  @override
  String get fetchTitle => 'Preparando la canción';

  @override
  String get fetchHint =>
      'La sesión se abre sola cuando la canción esté lista. Si cierras, la canción sigue preparándose y va a Canciones.';

  @override
  String get fetchOther =>
      'La canción de este ordenador no es la misma versión que se cantó, o le falta el audio. Puedes escuchar solo la voz.';

  @override
  String get fetchLogin => 'Entra en USDB para descargar la canción';

  @override
  String get fetchLoginHint =>
      'La canción se descarga con tu cuenta de USDB. La contraseña se guarda en el almacén de Windows.';

  @override
  String get hearVoiceOnly =>
      'Solo la voz: la canción no está en este ordenador';

  @override
  String get keyWithdraw => 'quitar de la clasificación mundial';

  @override
  String get withdrawThis => 'Quitar de la clasificación mundial';

  @override
  String get withdrawAsk => '¿Quitar esta sesión de la clasificación mundial?';

  @override
  String get withdrawDetail =>
      'La nota, la voz y la curva salen de la clasificación mundial. En el ordenador donde se cantó la sesión sigue, y se puede enviar de nuevo.';

  @override
  String get withdrawYes => 'Quitar';

  @override
  String get withdrawWorking => 'Quitando…';

  @override
  String get withdrawDone => 'La sesión salió de la clasificación mundial';

  @override
  String get uploadNoRecording =>
      'Sin grabación: la nota solo va a la clasificación mundial junto con la voz. Activa \"Grabar mi voz\" antes de cantar';

  @override
  String get uploadNoCurve =>
      'Grabada antes de la versión 0.20, sin la curva que va con la voz: no se puede enviar';

  @override
  String get recordNeeded =>
      'Sin grabar, la nota no puede ir a la clasificación mundial';

  @override
  String get autoVoiceAskAll =>
      '¿Enviar solas las sesiones de todas las cuentas, con la voz?';

  @override
  String get autoVoiceDetailAll =>
      'Vale para todas las cuentas de este ordenador, incluidas las que entren después. Toda nota nueva que vale récord va a la clasificación mundial junto con la voz grabada, sin volver a preguntar. Quien tenga una cuenta podrá escucharla. Actívalo solo si todos los que cantan aquí están de acuerdo. Puedes apagarlo en Ajustes > Clasificación mundial y quitar una sesión en Puntuaciones > Mundial.';

  @override
  String get autoVoiceYes => 'Autorizar';

  @override
  String get autoVoiceSettings => 'Ajustar el envío automático';

  @override
  String get withdrawWho => '¿Qué sesión quitar?';

  @override
  String get withdrawNone =>
      'No tienes ninguna sesión de esta canción en la clasificación mundial';

  @override
  String get uvrInstall => 'Instalar UVR';

  @override
  String get uvrInstallTitle => 'Instalar Ultimate Vocal Remover 6';

  @override
  String get uvrInstallWhy =>
      'Es un programa gratuito, aparte de Kara-o-que, que separa la voz de la música y cambia el tono.';

  @override
  String uvrCards(String cards) {
    return 'Tarjeta de este equipo: $cards. La versión indicada ya está marcada.';
  }

  @override
  String get uvrNoCard => 'no identificada';

  @override
  String get uvrPackStandard =>
      'NVIDIA GTX 900 a RTX 40, o sin tarjeta compatible (1,7 GB)';

  @override
  String get uvrPackRtx50 => 'NVIDIA RTX 50 (1,9 GB)';

  @override
  String get uvrPackAmd => 'AMD Radeon RX 7000 o RX 9000 (3 GB)';

  @override
  String get uvrPackDirectMl =>
      'AMD Radeon RX 400 a RX 6000, o Intel Arc (0,3 GB)';

  @override
  String get uvrDoubt =>
      'En caso de duda, usa la primera: sin tarjeta compatible usa el procesador, mucho más despacio. Una vez instalado, UVR ocupa varios GB.';

  @override
  String get uvrStart => 'Descargar e instalar';

  @override
  String get uvrStop => 'Detener la descarga';

  @override
  String get uvrHide => 'Ocultar';

  @override
  String get uvrDownloadingHint =>
      'Puedes ocultar esta ventana y seguir usando el programa. Al terminar, el instalador de UVR se abre solo, pero nunca mientras alguien canta.';

  @override
  String get uvrReady =>
      'Descargado. El instalador de UVR se abrirá enseguida.';

  @override
  String get uvrOpening =>
      'Abriendo el instalador de UVR. Su ventana puede tardar hasta un minuto en aparecer.';

  @override
  String get uvrInstalling => 'Sigue la ventana del instalador de UVR.';

  @override
  String get uvrInstallingShow => 'Haz clic aquí si no la ves.';

  @override
  String get uvrShow => 'Mostrar el instalador';

  @override
  String get uvrDone => 'Ultimate Vocal Remover 6 se instaló.';

  @override
  String get uvrLine => 'Instalación de UVR';

  @override
  String get errUvrUnfinished => 'UVR no se instaló';

  @override
  String get errUvrUnfinishedDo =>
      'Su instalador se cerró antes de terminar. La descarga se conserva: inténtalo de nuevo.';

  @override
  String get uvrReminderWhat =>
      'Solo hace falta para añadir canciones y cambiar el tono. El programa elige la versión correcta para tu tarjeta gráfica, la descarga y abre el instalador.';

  @override
  String updateTitle(String version) {
    return 'Hay una versión nueva: $version';
  }

  @override
  String updateWhat(String current, String size) {
    return 'Tienes la $current. La nueva ocupa $size MB y la reemplaza: tus canciones, puntuaciones, grabaciones y ajustes se quedan como están. Kara-o-que? se cierra cuando se abre el instalador.';
  }

  @override
  String get updateNews => 'Qué ha cambiado';

  @override
  String get updateLater => 'Ahora no';

  @override
  String updateDownloadingHint(String version) {
    return 'Al terminar, se abre el instalador y Kara-o-que? se cierra. Si ocultas esta ventana, espera a que hagas clic en «Versión $version» en la barra lateral.';
  }

  @override
  String updateWait(String what) {
    return 'Descargada. El instalador espera a que termine: $what.';
  }

  @override
  String get updateWaitSongs => 'la preparación de las canciones';

  @override
  String get updateWaitUvr => 'la instalación de UVR';

  @override
  String get updateOpening =>
      'Abriendo el instalador. Kara-o-que? se cierra cuando aparezca.';

  @override
  String updateLine(String version) {
    return 'Versión $version';
  }

  @override
  String get updateAvailable => 'Disponible. Haz clic para instalarla.';

  @override
  String get updateReady => 'Descargada. Haz clic para instalarla.';

  @override
  String get updateFailed =>
      'No se instaló. Haz clic para intentarlo de nuevo.';

  @override
  String get errUpdateUnfinished => 'La versión nueva no se instaló';

  @override
  String get errUpdateUnfinishedDo =>
      'El instalador se cerró antes de terminar. La descarga se conserva: inténtalo de nuevo.';

  @override
  String get sectionSing => 'Cantar';

  @override
  String get evolution => 'Evolución';

  @override
  String get keyEvolution => 'evolución';

  @override
  String get keyMeasure => 'medida';

  @override
  String get measurePoints => 'Puntuación';

  @override
  String get measureTuning => 'Afinación';

  @override
  String get measureSung => 'Notas cantadas';

  @override
  String get measurePointsHint =>
      'La puntuación de cada vez que cantaste, de 0 a 10.000. La línea muestra la tendencia.';

  @override
  String get measureTuningHint =>
      'Distancia típica entre tu voz y la nota, en cents (100 = 1 semitono). Cuanto más alto en el gráfico, más cerca de la nota.';

  @override
  String get measureSungHint =>
      'En cuántas notas de la canción se oyó tu voz, afinada o no.';

  @override
  String get evolutionNow => 'Ahora, aún sin guardar';

  @override
  String get evolutionUnsaved =>
      'Guarda la sesión para conservar la grabación.';

  @override
  String get evolutionCounts => 'Cuenta para la línea de tendencia';

  @override
  String get evolutionHear => 'Escuchar la grabación';

  @override
  String get evolutionEmpty => 'Aún no hay nada que mostrar';

  @override
  String get evolutionEmptyDo =>
      'Canta esta canción y guarda la sesión para empezar el gráfico.';

  @override
  String get evolutionNoData =>
      'Las sesiones de esta persona son antiguas y no guardaron esta medida.';

  @override
  String get apartIncomplete =>
      'Fuera de la línea: la canción no llegó al final';

  @override
  String get apartChanged => 'Fuera de la línea: otro tono o tempo';

  @override
  String get apartOffBoard =>
      'Fuera de la línea: hubo saltos y quedó fuera del marcador';

  @override
  String get apartOldCount =>
      'Fuera de la línea: la puntuación se calculaba de otra forma';

  @override
  String get oddNoVoice => 'Fuera de la línea: casi no se oyó voz';

  @override
  String get oddFarBelow =>
      'Fuera de la línea: muy por debajo de las sesiones vecinas';

  @override
  String get scaleRest => 'Pausa para respirar';

  @override
  String get scaleRestHint =>
      'Entre una repetición y otra. Las escalas que solo cambian en esto comparten el mismo marcador';

  @override
  String scaleRestTitle(String s) {
    return 'pausa $s';
  }

  @override
  String get soundMode => 'Modo de sonido';

  @override
  String get soundShared => 'Windows normal';

  @override
  String get soundExclusive => 'Windows exclusivo';

  @override
  String get soundSharedHint =>
      'El sonido pasa por Windows junto con los demás programas. Es el que más retrasa tu voz en los auriculares';

  @override
  String get soundExclusiveHint =>
      'El recomendado para oír tu voz en los auriculares con poco retraso. Mientras esté en uso, los demás programas se quedan sin sonido';

  @override
  String get soundAsioHint =>
      'Para tarjetas con controlador ASIO propio. Con micrófono y auriculares en tarjetas distintas, puede sonar un siseo después de un rato: en ese caso, usa el exclusivo';

  @override
  String get soundRetry => 'Intentar de nuevo';

  @override
  String get soundFallback =>
      'El modo de sonido elegido en los ajustes no se abrió; uso el Windows normal.';

  @override
  String get soundBlock => 'Tamaño del bloque';

  @override
  String get soundBlockHint =>
      'Cuanto menor, menos retraso. Si oyes siseo o chasquidos, auméntalo. Después de cambiarlo, calibra el audio';

  @override
  String soundSamples(String n) {
    return '$n muestras';
  }

  @override
  String get asioDriver => 'Controlador ASIO';

  @override
  String get asioPanel => 'Panel del controlador';

  @override
  String get asioPanelHint =>
      'En él se eligen el micrófono y la salida usados al cantar. Activa solo uno de cada';

  @override
  String get asioPanelOpen => 'Abrir';

  @override
  String get asioPanelFailed =>
      'El controlador no está cargado. Elige otra vez el modo ASIO e inténtalo de nuevo.';

  @override
  String get asioMissing => 'Ningún controlador ASIO instalado';

  @override
  String get asioMissingHint =>
      'ASIO4ALL es gratuito y funciona con casi cualquier tarjeta. Después de instalarlo, esta pantalla lo reconoce sola';

  @override
  String get asioDownload => 'Descargar ASIO4ALL';

  @override
  String get outputPlaybackOnly =>
      'Solo para escuchar grabaciones. Al cantar vale la salida elegida en el panel del controlador';

  @override
  String get soundAsio => 'ASIO (avanzado)';

  @override
  String get errSoundMode => 'El modo de sonido no se abrió';

  @override
  String errSoundModeDo(String detail) {
    return 'Cierra otros programas que usen el micrófono o la salida. Mientras esta pantalla esté abierta, lo sigo intentando; al cantar, uso el Windows normal. ($detail)';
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
