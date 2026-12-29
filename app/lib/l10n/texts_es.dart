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
      'El programa no sabe de dónde descargar esta canción: la sesión no dice qué versión de USDB se cantó, y nadie compartió las notas y la letra. Puedes escuchar solo la voz, con la curva.';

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
  String get txtHead => 'Notas y letra';

  @override
  String get txtAsk => '¿Dejar que otras personas canten esta canción?';

  @override
  String get txtDetail =>
      'Creaste esta canción aquí. Si compartes su .txt, quien escuche una sesión de esta canción en la clasificación mundial podrá montarla en su propio ordenador. Se envían las notas, la letra con los tiempos, el título, el artista y el enlace de YouTube. El audio no se envía: el programa de cada persona lo descarga de YouTube. Compártela solo si puedes publicar esa letra. Puedes dejar de hacerlo cuando quieras, en Puntuaciones > Mundial; quien ya la descargó conserva su copia.';

  @override
  String get txtYes => 'Compartir';

  @override
  String get txtNo => 'No compartir';

  @override
  String get txtDone => 'Las notas y la letra ya están compartidas';

  @override
  String get txtStop => 'Dejar de compartir';

  @override
  String get txtStopAsk => '¿Dejar de compartir las notas y la letra?';

  @override
  String get txtStopDetail =>
      'Nadie más podrá descargar las notas y la letra que compartiste. Quien ya las descargó conserva su copia. Tu nota y tu voz siguen en la clasificación.';

  @override
  String get txtStopped => 'Las notas y la letra ya no se comparten';

  @override
  String get hearMissingMade =>
      'Quien creó esta canción compartió las notas y la letra. El programa puede descargar ahora el sonido de YouTube y separar la voz. La sesión se abre sola al final. O escucha ya solo la voz, con la curva.';

  @override
  String get saveSend => 'Guardar y enviar a la clasificación mundial';

  @override
  String get saveOnly => 'Solo guardar';

  @override
  String get keySaveSend => 'guardar y enviar';

  @override
  String get keySaveOnly => 'solo guardar';

  @override
  String get shareTxtToo => 'Compartir también las notas y la letra';

  @override
  String get shareTxtWhy =>
      'Creaste esta canción aquí: así otras personas pueden cantarla. Se envían las notas, la letra, el título, el artista y el enlace de YouTube; el audio, no. Márcalo solo si puedes publicar esa letra.';

  @override
  String get shareNoAsk => 'No volver a preguntar';

  @override
  String shareNoAskHint(String name) {
    return 'Recuerda esta respuesta para la cuenta $name. Para cambiarla: Ajustes > Clasificación mundial.';
  }

  @override
  String get shareNoAskLine =>
      'Va a la clasificación mundial con tu voz, sin preguntar.';

  @override
  String get shareSettings => 'Ajustar';

  @override
  String get shareKeptVoice =>
      '«Guardar y enviar» manda la nota y la voz sin preguntar.';

  @override
  String get shareKeptTxt =>
      'Las notas y la letra de las canciones creadas aquí van también.';

  @override
  String get shareKeptNoTxt =>
      'Las notas y la letra de las canciones creadas aquí no se envían.';

  @override
  String get shareAskAgain => 'Volver a preguntar';

  @override
  String get sentWithTxt =>
      'Enviada a la clasificación mundial, con las notas y la letra';

  @override
  String get txtLater =>
      'Las notas y la letra no se enviaron: compártelas después en Puntuaciones > Mundial';

  @override
  String get withdrawThis => 'Quitar de la clasificación mundial';

  @override
  String get withdrawAsk => '¿Quitar esta sesión de la clasificación mundial?';

  @override
  String get withdrawDetail =>
      'La nota, la voz y la curva salen de la clasificación mundial. En el ordenador donde se cantó la sesión sigue, y se puede enviar de nuevo. Si compartiste las notas y la letra de esta canción, también se quitan.';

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
  String get sectionCreate => 'Crear canciones';

  @override
  String get addReady => 'Ya la tengo o quiero descargarla lista';

  @override
  String get addReadyWhat =>
      'Canciones de UltraStar ya hechas: buscar en USDB, preparar los archivos descargados o añadir una carpeta tuya.';

  @override
  String get addCreate => 'Crear desde cero';

  @override
  String get addCreateWhat =>
      'Con el enlace de YouTube o un archivo, más la letra. El programa separa la voz y hace las notas.';

  @override
  String get addGoOn => 'Seguir donde lo dejaste';

  @override
  String get addDraft => 'Canción nueva, aún sin crear';

  @override
  String get crEditNotes => 'Editar notas';

  @override
  String get crModelOnceLang =>
      'Esta descarga solo ocurre con la primera canción de cada idioma. El modelo queda guardado en el PC para las siguientes.';

  @override
  String get crIntro =>
      'Convierte una grabación y su letra en una canción para cantar. El programa separa la voz, encaja cada sílaba y oye la altura; después puedes corregir las notas.';

  @override
  String get crNew => 'Crear una canción';

  @override
  String get crEmpty => 'Aún no hay canciones creadas';

  @override
  String get crEmptyDo => 'Haz clic en Crear una canción para empezar.';

  @override
  String get crOpen => 'Abrir';

  @override
  String get criteria => 'Criterios del análisis';

  @override
  String crCriteriaChanged(String n) {
    return 'Criterios del análisis ($n cambiados)';
  }

  @override
  String get crStageNew => 'Letra aún sin revisar';

  @override
  String get crStageLyrics => 'Revisar la letra';

  @override
  String get crStageReady => 'Lista para cantar';

  @override
  String get crCorrected => 'Corregida a mano';

  @override
  String get crOutdated => 'Desactualizada';

  @override
  String crRedoAll(String n) {
    return 'Rehacer las desactualizadas ($n)';
  }

  @override
  String crRedoing(String n) {
    return 'Canciones en cola para rehacer: $n';
  }

  @override
  String get crQueued => 'En cola';

  @override
  String get crModelFit => 'Descargando el modelo que encaja la letra';

  @override
  String get crModelListen => 'Descargando el modelo que oye la voz';

  @override
  String get crModelOnce =>
      'Esta descarga solo ocurre la primera vez. El modelo queda guardado en el PC para las próximas canciones.';

  @override
  String get crClear => 'Borrar todo';

  @override
  String get crOpening => 'Cargando el modelo';

  @override
  String get crLanguage => 'Reconociendo el idioma';

  @override
  String get crListening => 'Escuchando la letra';

  @override
  String get crAligning => 'Encajando las sílabas';

  @override
  String get crPitch => 'Midiendo la altura de la voz';

  @override
  String get crNotes => 'Haciendo las notas';

  @override
  String crEnded(String n) {
    return 'Análisis terminados: $n. Están en Añadir canciones, Crear desde cero';
  }

  @override
  String get crExitDo =>
      'Si cierras ahora, se detiene el análisis de la canción que se está creando. Al volver a abrir, puedes rehacerlo en Añadir canciones, Crear desde cero.';

  @override
  String get updateWaitCreate =>
      'Deja terminar el análisis de la canción que se está creando antes de actualizar.';

  @override
  String get crStop => 'Detener';

  @override
  String get crReading => 'Leyendo los datos del vídeo…';

  @override
  String crRead(String title, String length) {
    return 'Vídeo: $title ($length). Revisa el título y el artista.';
  }

  @override
  String get crReadVideo => 'Leer el vídeo';

  @override
  String get crSearching => 'Buscando la letra…';

  @override
  String get crNoLyrics =>
      'La letra no está en la base de datos (LRCLIB). Pégala aquí, una frase por línea. Si el título o el artista está mal, corrígelo y haz clic en Buscar la letra.';

  @override
  String crFoundLyrics(String song, String album) {
    return 'Letra encontrada en LRCLIB: $song ($album).';
  }

  @override
  String crOtherLength(String theirs, String yours) {
    return 'Atención: la grabación de allí dura $theirs y la tuya $yours; puede ser otra versión.';
  }

  @override
  String get crCreating => 'Copiando los archivos…';

  @override
  String get crCreate => 'Crear';

  @override
  String get crTitle => 'Título';

  @override
  String get crArtist => 'Artista';

  @override
  String get crLink => 'Enlace de YouTube';

  @override
  String get crOrFiles => 'O elige archivos de este ordenador:';

  @override
  String get crMusicFile => 'Canción completa';

  @override
  String get crVoiceFile => 'Solo la voz, si ya la tienes separada';

  @override
  String get crBandFile => 'Solo los instrumentos';

  @override
  String get crTakeOff => 'Quitar el archivo';

  @override
  String get crNextField => 'siguiente campo';

  @override
  String get crSongLanguage => 'Idioma de la canción';

  @override
  String get crLangAuto => 'Detectar';

  @override
  String get crLangPt => 'Portugués';

  @override
  String get crLangEn => 'Inglés';

  @override
  String get crOrder => 'Revisar el orden de la letra por la voz';

  @override
  String get crOrderHint =>
      'El programa oye la voz y propone la letra completa, con los estribillos repetidos, para que la revises antes de las notas';

  @override
  String get crLyrics => 'Letra';

  @override
  String get crFindLyrics => 'Buscar la letra';

  @override
  String get crLyricsHint =>
      'Al leer el vídeo, el programa ya busca la letra. También puedes pegarla aquí, una frase por línea, o hacer clic en Buscar la letra. La búsqueda solo envía el artista y el título a LRCLIB.';

  @override
  String get crNeedsUvr =>
      'Para separar la voz de la canción hace falta UVR. Si ya tienes la voz separada, elige su archivo.';

  @override
  String crDownload(String size) {
    return 'Solo la primera vez, el programa descarga los modelos de análisis: $size. Quedan guardados en el PC.';
  }

  @override
  String get crStart => 'Analizar';

  @override
  String get crChange => 'Cambiar la letra o el idioma';

  @override
  String get crListen => 'Proponer la letra por la voz';

  @override
  String get crListenWhat =>
      'El programa vuelve a oír la voz y propone la letra completa. La revisas antes de rehacer las notas.';

  @override
  String get crListenCorrected =>
      'El programa vuelve a oír la voz y propone la letra completa. La revisas antes de rehacer las notas, y tus correcciones a mano se mantienen donde aún encajen.';

  @override
  String get crDiscard => 'Descartar';

  @override
  String get crDiscardWhat =>
      'Borra esta canción, que aún no tiene notas, con los archivos que el programa descargó o copió para ella.';

  @override
  String get crGoOn =>
      'Puedes seguir usando el programa: el análisis continúa solo.';

  @override
  String get crCheckWhat =>
      'Revisa la letra completa que oyó el programa: cada frase en una línea, en el orden en que se canta. Corrige lo necesario y haz las notas.';

  @override
  String get crChangeWhat =>
      'Cambia la letra o el idioma y vuelve a hacer las notas. Las correcciones a mano se mantienen donde aún encajen.';

  @override
  String get crFull => 'Letra completa, como se canta';

  @override
  String get crWritten => 'Letra que pegaste';

  @override
  String get crMakeNotes => 'Hacer las notas';

  @override
  String crOtherLanguage(String language) {
    return 'La voz parece estar en otro idioma: $language. Revisa el idioma de la canción.';
  }

  @override
  String get crEdit => 'Editar las notas';

  @override
  String get crFolder => 'Abrir la carpeta';

  @override
  String crKept(String kept, String dropped) {
    return 'Análisis rehecho manteniendo las notas corregidas a mano: $kept. Notas nuevas quitadas porque las tocaban: $dropped.';
  }

  @override
  String crLyricsFrom(String song) {
    return 'Letra de LRCLIB: $song';
  }

  @override
  String get crUpToDate => 'Hecha con los criterios actuales';

  @override
  String get crOutdatedWhat => 'Hecha con otros criterios. Lo que cambió:';

  @override
  String crWas(String name, String was, String now) {
    return '$name: era $was, ahora $now';
  }

  @override
  String get crModelName => 'Modelo que separa la voz';

  @override
  String get crRules => 'Reglas del programa: versión nueva';

  @override
  String get crAgain => 'Rehacer las notas';

  @override
  String get crSeparate => 'Separar la voz de nuevo';

  @override
  String get crAgainWhat =>
      'Rehacer usa los criterios actuales y mantiene las notas corregidas a mano.';

  @override
  String get critIntro =>
      'Los números que usa el programa para hacer las notas. Cambiarlos no toca las canciones terminadas: aparecen como desactualizadas y solo cambian si las rehaces.';

  @override
  String get critReset => 'Volver todo a lo predeterminado';

  @override
  String critUsual(String value) {
    return 'Predeterminado: $value';
  }

  @override
  String get critOn => 'sí';

  @override
  String get critOff => 'no';

  @override
  String get updateSongs => 'Actualizar la lista de canciones';

  @override
  String get noNewSongs => 'Lista actualizada. Ninguna canción nueva.';

  @override
  String newSongs(String n) {
    return 'Lista actualizada. Canciones nuevas: $n.';
  }

  @override
  String get edMark => '(editada)';

  @override
  String get edOutsideWhat =>
      'El archivo original no cambia. La versión editada aparece en la lista como otra canción, con su propia clasificación.';

  @override
  String get edNoVoice =>
      'Sin la voz separada, no hay curva de la voz para comparar.';

  @override
  String get edResetOriginal => 'Volver a las notas originales';

  @override
  String get edResetOriginalWhat =>
      'Quita la versión editada de la lista de canciones. Se guarda en la carpeta .editadas de la canción.';

  @override
  String get edRestoreOriginal => 'Restaurar la nota original';

  @override
  String get edWhole => 'Canción';

  @override
  String get edOpening => 'Abriendo el editor…';

  @override
  String get edSaved => 'Correcciones guardadas';

  @override
  String get edUndo => 'Deshacer';

  @override
  String get edRedo => 'Rehacer';

  @override
  String get edReset => 'Volver a las notas del programa';

  @override
  String get edResetWhat =>
      'Descarta todas las correcciones a mano de esta canción. La versión corregida queda guardada en la carpeta .studio de la canción.';

  @override
  String get edHelp => 'Cómo usar el editor';

  @override
  String get edIntro =>
      'Haz clic en una nota para corregirla. Arrástrala para cambiar la altura o el lugar, y sus extremos para cambiar el inicio y el final. Un doble clic en un espacio vacío crea una nota.';

  @override
  String get edHelpText =>
      'Haz clic en una nota para elegirla. Arrastra la nota para cambiar la altura o el lugar; arrastra los extremos para cambiar el inicio y el final. Un doble clic en un espacio vacío crea una nota; un solo clic lleva la aguja hasta ahí.\n\nPara moverte por la canción, mantén Mayús y arrastra, o usa Mayús con la rueda del ratón. La barra de arriba muestra la canción entera.\n\nClic derecho en una nota: borrar. En el contorno punteado, que muestra dónde estaba la nota del programa: restaurar la original.\n\nMáscara, para repetir un pasaje igual: arrastra en un espacio vacío alrededor de las notas, haz clic derecho en una de ellas y copia. Después haz clic derecho en la nota de destino y pega. La máscara es solo un dibujo hasta que haces clic derecho en ella y la aplicas.\n\n“~” en lugar de la sílaba continúa la sílaba anterior. Las franjas amarillas son partes por revisar; cuando hay opciones de altura, aparecen abajo al elegir la nota. El área verde bajo la letra es el volumen de la voz.';

  @override
  String get edLegendSure => 'curva: altura fiable';

  @override
  String get edLegendUnsure => 'curva: altura incierta';

  @override
  String get edLegendHand => 'nota corregida a mano';

  @override
  String get edLegendGolden => 'nota dorada';

  @override
  String get edVibrato => 'vibrato';

  @override
  String get edSlideIn => 'entrada deslizada';

  @override
  String get edSlideOut => 'salida deslizada';

  @override
  String get edSlide => 'deslizamiento entre notas';

  @override
  String get edMelisma => 'melisma';

  @override
  String get edSteady => 'altura estable';

  @override
  String get edRamp => 'rampa';

  @override
  String get edOutside => 'consonante, ataque o cola';

  @override
  String get edNoPitch => 'sin afinación';

  @override
  String get edGap => 'hueco en la vocal';

  @override
  String get edBorrowed => 'altura prestada';

  @override
  String edMelody(String name) {
    return 'melodía $name';
  }

  @override
  String edVoted(String n) {
    return 'notas por votación: $n';
  }

  @override
  String get edPlay => 'Reproducir';

  @override
  String edSpeed(String value) {
    return 'Velocidad $value';
  }

  @override
  String get edNextDoubt => 'Siguiente punto por revisar';

  @override
  String get edNoDoubts => 'No hay nada que revisar en esta canción.';

  @override
  String get edVoice => 'Voz';

  @override
  String get edNotes => 'Notas';

  @override
  String get edMusic => 'Instrumentos';

  @override
  String get edDoubts => 'Por revisar';

  @override
  String get edRecognised => 'Reconocido';

  @override
  String get edVolume => 'Volumen de la voz';

  @override
  String get edScale => 'Notas de la escala';

  @override
  String edScaleOf(String key) {
    return 'Escala de $key';
  }

  @override
  String get edMajor => 'mayor';

  @override
  String get edMinor => 'menor';

  @override
  String get edSyllable => 'Sílaba';

  @override
  String get edWordEnd => 'fin de palabra';

  @override
  String get edLineStart => 'empieza frase';

  @override
  String get edNormal => 'Normal';

  @override
  String get edGolden => 'Dorada';

  @override
  String get edFreestyle => 'Libre';

  @override
  String get edRap => 'Rap';

  @override
  String get edHear => 'Oír la nota';

  @override
  String get edSemitoneDown => '− semitono';

  @override
  String get edSemitoneUp => '+ semitono';

  @override
  String get edOctaveDown => '− octava';

  @override
  String get edOctaveUp => '+ octava';

  @override
  String get edOptions => 'Altura dudosa. Opciones:';

  @override
  String get edOwn => 'La del programa';

  @override
  String edCheck(String why) {
    return 'Por revisar: $why.';
  }

  @override
  String get edGuessed => 'altura prestada de otra nota';

  @override
  String get edPlacement => 'encaje incierto de la sílaba';

  @override
  String get edOctave => 'la octava puede estar mal';

  @override
  String get edUnsure => 'poca afinación en esta parte';

  @override
  String edGroup(String n) {
    return 'Notas en la selección: $n. Haz clic derecho en una de ellas para copiarlas como máscara.';
  }

  @override
  String edMaskCopy(String n) {
    return 'Copiar como máscara ($n)';
  }

  @override
  String edMaskCopied(String n) {
    return 'Notas en la máscara: $n. Haz clic derecho en la nota de destino para pegar.';
  }

  @override
  String get edMaskPaste => 'Pegar la máscara aquí';

  @override
  String get edMaskPitches => 'Aplicar alturas';

  @override
  String get edMaskAll => 'Aplicar alturas y duraciones';

  @override
  String get edMaskKeep => 'Mantener las alturas originales';

  @override
  String get edMaskFollow => 'Seguir la altura del destino';

  @override
  String get edMaskRemove => 'Quitar la máscara';

  @override
  String edMaskApplied(String n) {
    return 'Máscara aplicada. Notas: $n.';
  }

  @override
  String get edRestore => 'Restaurar la original del programa';

  @override
  String get edTooShort => 'La nota es demasiado corta para dividirla.';

  @override
  String get edIsLast => 'Esta es la última nota.';

  @override
  String get edIsFirst => 'Esta es la primera nota.';

  @override
  String get edNextPhrase =>
      'La siguiente nota empieza otra frase. Desmarca antes “empieza frase” en ella.';

  @override
  String get edThisPhrase =>
      'Esta nota empieza otra frase. Desmarca antes “empieza frase” en ella.';

  @override
  String get edNeedsOne => 'La canción necesita al menos una nota.';

  @override
  String get edNoRoom => 'No hay espacio libre aquí para una nota.';

  @override
  String get edSplit => 'dividir';

  @override
  String get edKeyPlay => 'reproducir';

  @override
  String get edKeyPhrase => 'frase';

  @override
  String get edKeyNote => 'nota';

  @override
  String get edKeyPitch => 'altura';

  @override
  String get edKeyPrevious => 'unir a la anterior';

  @override
  String get edKeyNext => 'unir a la siguiente';

  @override
  String get edKeyDoubt => 'revisar';

  @override
  String get edKeyHear => 'oír';

  @override
  String get errCreateText => 'Faltan datos de la canción';

  @override
  String get errCreateTextDo => 'Rellena el título, el artista y la letra.';

  @override
  String get errCreateAudio => 'Falta el audio';

  @override
  String get errCreateAudioDo =>
      'Pega el enlace de YouTube o elige un archivo de audio.';

  @override
  String get errNotAVideo => 'Enlace no reconocido';

  @override
  String get errNotAVideoDo => 'Usa el enlace de un vídeo de YouTube.';

  @override
  String get errLanguage => 'Idioma no reconocido';

  @override
  String get errLanguageDo => 'Elige portugués o inglés e inténtalo de nuevo.';

  @override
  String get errNoNotes => 'No se encontró ninguna nota';

  @override
  String get errNoNotesDo =>
      'Revisa que la letra sea la de esta grabación y que haya voz cantada en el audio.';

  @override
  String get errBadNotes => 'Las notas no se pueden guardar así';

  @override
  String errBadNotesDo(String detail) {
    return 'Deshaz el último cambio e inténtalo de nuevo. ($detail)';
  }

  @override
  String get errSongBusy => 'El programa ya está trabajando en una canción';

  @override
  String get errSongBusyDo =>
      'Espera a que termine, o detenla, e inténtalo de nuevo.';

  @override
  String get errAnalysis => 'El análisis falló';

  @override
  String errAnalysisDo(String detail) {
    return 'Inténtalo de nuevo. ($detail)';
  }

  @override
  String get critOrder =>
      'Orden de la letra\nhear_level|Volumen mínimo de la voz|x típico|Por debajo es silencio, para cortar la grabación en partes\nhear_pause|Pausa que separa partes|s|\nhear_min|Parte mínima|s|Las partes de voz más cortas se ignoran\nhear_join|Unir partes cercanas|s|Separadas por menos de esto, pasan a ser una\nhear_max|Parte máxima|s|La transcripción oye hasta 30 s cada vez\nhear_cut|Dónde cortar una parte larga||En el punto más bajo después de esta fracción del máximo\nhear_pad|Margen en cada parte|s|\norder_jump|Precio de salir del orden|palabras|De saltar a otra línea en vez de seguir el texto\norder_extra|Precio de una palabra oída fuera de la letra|palabras|\norder_miss|Precio de una palabra de la letra no oída|palabras|\norder_unlike|Rigor al comparar palabras||Mayor = más estricto';

  @override
  String get critSyllables =>
      'Sílabas\nsyl_moby|Inglés: diccionario Moby||Divide como un diccionario de pronunciación (a-lone)\nsyl_plural|Inglés: plural con Moby||Una palabra que solo existe sin la s final se divide como la base (a-toms)\nsyl_cmu|Inglés: conteo de CMUdict||Corrige la separación por la pronunciación (wan-ted)\nsyl_suffix|Inglés: es, ed, e finales se unen||El último trozo sin sonido de vocal se pega a la sílaba anterior\nsyl_left|Mínimo al inicio de la palabra|letras|Al separar en sílabas\nsyl_right|Mínimo al final de la palabra|letras|Al separar en sílabas';

  @override
  String get critAlign =>
      'Encaje\nalign_filler|Precio de la voz fuera de la letra||Mayor = se resiste más a dejar voz sin letra (gritos, coro)\nalign_loud|Volumen para normalizar|x pico|\nalign_chunk|Audio que oye cada vez|s|Más usa más memoria de la tarjeta gráfica\nalign_pad|Margen extra en cada lado|s|';

  @override
  String get critPitch =>
      'Volumen y detectores\nvoice_level|Volumen mínimo de la voz|x típico|Por debajo es silencio\nlevel_window|Ventana del volumen|muestras|A 16 kHz\nlevel_typical|Volumen típico (percentil)|%|\nyin_threshold|Umbral de YIN||Segundo detector. Mayor = más cobertura y más errores de octava\nyin_window|Ventana de YIN|muestras|A 16 kHz';

  @override
  String get critEdges =>
      'Inicio y final\nonset|Adelantar la nota|s|Negativo adelanta: la red marca la letra un poco después de que empiece la voz\ncoda_keep|La consonante final afinada cuenta||m, n, l cantadas entran en la altura\ncoda_tone|Tono después de la consonante final||Fracción mínima con tono fiable\ncoda_min|Vocal mínima antes de la consonante final|s|\nquiet_len|Silencio que cierra la nota|s|\nquiet_rel|Silencio relativo|x pico|Un volumen por debajo de esta fracción del pico de la sílaba también es silencio\nquiet_after|Vocal mínima antes del silencio|s|\ndip_db|Regreso más bajo tras un valle|dB|Una voz que vuelve así de más baja es voz de fondo. 0 = desactivado\ndip_rel|Fondo del valle|x pico|\ndip_window|Ventana después del valle|s|';

  @override
  String get critHeight =>
      'Altura\nconf|Certeza mínima del detector||Solo los puntos con esta certeza entran en la altura\nsmooth|Suavizado de la curva|cuadros|Mediana, en cuadros de 10 ms\nattack|Ataque ignorado|s|Inicio de la vocal que no entra en la altura\nattack_min|Vocal mínima para ignorar el ataque|s|\nmin_voiced|Afinación mínima en la sílaba|s|Con menos tono que esto queda sin afinación\nquantile|Cuantil de la altura||La altura de la nota es este cuantil de los puntos (0,5 = mediana)\nsnap|Preferencia por la escala de la canción|semitono|Precio de una nota fuera de la escala. 0 = sin preferencia\nfuse|Combinar los detectores||Nuestra nota, la de SwiftF0 y la de YIN compiten en cada trozo';

  @override
  String get critSplit =>
      'Dividir y unir\nsplit_cost|Precio por nota extra||Mayor = menos divisiones\nmin_piece|Duración mínima de cada trozo|s|\nmin_diff|Diferencia mínima entre trozos|semitono|Los vecinos más cercanos que esto pasan a ser uno\nflat|Oscilación máxima de una altura estable|semitono|Lo que oscila más es una rampa y se une a un vecino\nmax_join|Salto que nunca se une|semitono|';

  @override
  String get critVibrato =>
      'Vibrato\nvibrato|Reconocer el vibrato||Una oscilación rápida alrededor de una media pasa a ser la media\nvib_min_hz|Frecuencia mínima|Hz|\nvib_max_hz|Frecuencia máxima|Hz|\nvib_window|Ventana de análisis|s|\nvib_cycles|Oscilaciones mínimas|ciclos|\nvib_share|Parte de la oscilación en la banda||Fracción de la energía entre las dos frecuencias\nvib_min|Amplitud mínima|semitono|Por debajo es ruido del detector\nvib_max|Amplitud máxima|semitono|Por encima es un trino o un cambio de nota';

  @override
  String get critRepeats =>
      'Líneas repetidas\nrep_vote|Votación entre líneas con la misma melodía||La mayoría corrige la nota que desentona\nrep_match|Contorno igual||Fracción en la misma nota para que dos líneas sean gemelas\nrep_cover|Contorno con nota en las dos||Fracción mínima del tiempo\nrep_len|Duraciones parecidas||Razón mínima entre las duraciones de las dos líneas\nrep_votes|Votos mínimos||Contando la propia línea';

  @override
  String get critSlides =>
      'Deslizamientos y melisma\nslide_end|Ignorar la salida||La voz que baja o sube al final de la nota no entra en la altura\nslide_rate|Velocidad mínima del deslizamiento|semitonos/s|\nslide_min|Tamaño mínimo del deslizamiento|semitono|\nslide_max|Duración máxima del deslizamiento|s|\nslide_edge|Borde de la nota|s|Un deslizamiento a menos de esto del extremo es entrada o salida\nmel_len|Melisma: duración mínima|s|Solo se ve en el editor; no cambia las notas\nmel_range|Melisma: rango mínimo de altura|semitonos|';

  @override
  String get critFill =>
      'Sin afinación\nfill_second|Usar el segundo detector (YIN)||\nfill_conf|Certeza mínima de YIN||\nfill_level|Volumen mínimo para YIN|x mínimo|Fracción del volumen mínimo de la voz\nfill_min|Tono mínimo de YIN en la sílaba|s|\nfill_spread|Dispersión máxima de YIN|semitono|Entre los cuartiles de la altura\nfill_repeat|Copiar de otra repetición de la línea||Antes de copiar de las vecinas';

  @override
  String get critOctave =>
      'Octava\noct_pair|Vecinas parecidas|semitono|Las dos deben estar a menos de esto una de otra\noct_tol|Tolerancia tras cambiar la octava|semitono|\noct_far|Distancia para sospechar de la octava|semitono|';

  @override
  String get critFile =>
      'Archivo\nbpm|BPM del archivo||Resolución del tiempo: cada pulso dura 15/BPM s (400 = 37,5 ms)';

  @override
  String get critReview =>
      'Puntos por revisar\nrev_conf|Poca afinación en la sílaba||Una certeza por debajo de esto pasa a ser un punto por revisar\nrev_align|Encaje incierto||Una confianza del encaje por debajo de esto pasa a ser un punto por revisar\nrev_bonus|Margen en la confianza del encaje||Se le suma al calcular la certeza\nrev_apart|Diferencia con la otra repetición|semitono|Solo ofrece opciones si la nota difiere más que esto\nrev_min|Sílaba mínima para tener opciones|s|\nrev_low|Opción baja (percentil)|%|\nrev_high|Opción alta (percentil)|%|\nrev_points|Puntos mínimos para una opción|cuadros|';

  @override
  String get edKeyDelete => 'borrar';

  @override
  String get edKeyUndo => 'deshacer';

  @override
  String get edKeyRedo => 'rehacer';
}
