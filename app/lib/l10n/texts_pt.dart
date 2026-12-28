// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class TextsPt extends Texts {
  TextsPt([String locale = 'pt']) : super(locale);

  @override
  String get sectionLibrary => 'Músicas';

  @override
  String get sectionRecordings => 'Gravações';

  @override
  String get sectionScores => 'Placar';

  @override
  String get sectionSettings => 'Configurações';

  @override
  String get currentSinger => 'Usuário da vez';

  @override
  String removedOld(String count) {
    return 'Para caber no limite, apaguei as gravações mais antigas: $count.';
  }

  @override
  String get sessionSaved => 'Sessão salva.';

  @override
  String get space => 'Espaço';

  @override
  String get keyChoose => 'escolher';

  @override
  String get keySinger => 'usuário';

  @override
  String get keyListen => 'ouvir';

  @override
  String get keyListenRecording => 'ouvir a gravação';

  @override
  String get keyDelete => 'apagar';

  @override
  String get keyRemove => 'tirar';

  @override
  String get keyBack => 'voltar';

  @override
  String get keyRecords => 'recordes';

  @override
  String get keyHistory => 'histórico';

  @override
  String get keyPause => 'pausar';

  @override
  String get keyLine => 'frase';

  @override
  String get keyYourVoice => 'sua voz';

  @override
  String get keyMusic => 'música';

  @override
  String get keyOriginal => 'voz original';

  @override
  String get keyEffects => 'efeitos';

  @override
  String get keyAdjust => 'ajustar';

  @override
  String get keyExport => 'exportar';

  @override
  String get keyCategory => 'categoria';

  @override
  String get keyCategories => 'categorias';

  @override
  String get keySetting => 'ajuste';

  @override
  String get keySettings => 'ajustes';

  @override
  String get keyCalibrate => 'calibrar';

  @override
  String get keyNextField => 'próximo campo';

  @override
  String get keyRecord => 'gravar';

  @override
  String get keyContinue => 'continuar';

  @override
  String get keySing => 'cantar';

  @override
  String get keyTone => 'tom';

  @override
  String get keySpeed => 'andamento';

  @override
  String get keyChangeSong => 'trocar música';

  @override
  String get keyOpen => 'abrir';

  @override
  String get keySearch => 'buscar';

  @override
  String get keySave => 'salvar';

  @override
  String get keySaveOff => 'salvar fora do placar';

  @override
  String get keyDiscard => 'descartar';

  @override
  String get keySingAgain => 'cantar de novo';

  @override
  String get keyToLibrary => 'voltar às músicas';

  @override
  String get keySaveAndBack => 'salvar e voltar';

  @override
  String get keyLouder => 'aumenta o volume';

  @override
  String get keyStop => 'parar';

  @override
  String get keyChooseSinger => 'escolher usuário';

  @override
  String get keyNewSinger => 'novo usuário';

  @override
  String get music => 'Música';

  @override
  String get originalVoice => 'Voz original';

  @override
  String get yourVoice => 'Sua voz';

  @override
  String get muted => 'mudo';

  @override
  String get pause => 'Pausar';

  @override
  String get goOn => 'Continuar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get back => 'Voltar';

  @override
  String get close => 'Fechar';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get delete => 'Apagar';

  @override
  String get remove => 'Tirar';

  @override
  String get change => 'Mudar';

  @override
  String get choose => 'Escolher';

  @override
  String get start => 'Começar';

  @override
  String get repeat => 'Repetir';

  @override
  String get everyone => 'Todos';

  @override
  String singerPicked(String name, String count) {
    return 'Usuário: $name ($count)';
  }

  @override
  String get singerSearch => 'Buscar usuário';

  @override
  String get singerNotFound => 'Nenhum usuário com esse nome';

  @override
  String get singersAway => 'Não estão mais em Usuários';

  @override
  String get keySingerList => 'lista de usuários';

  @override
  String get noSinger => 'Sem usuário';

  @override
  String toneShort(String tone) {
    return 'tom $tone';
  }

  @override
  String get audioIsBack => 'O áudio voltou. Espaço continua.';

  @override
  String get micLevel => 'Nível do microfone';

  @override
  String get step1 => 'Quem vai cantar';

  @override
  String get step2 => 'Música';

  @override
  String get step3 => 'Antes de cantar';

  @override
  String get errUnknown => 'Algo deu errado';

  @override
  String get errNoMic => 'Nenhum microfone encontrado';

  @override
  String get errNoMicDo => 'Ligue o microfone e tente de novo.';

  @override
  String get errNoOutput => 'Nenhuma saída de som encontrada';

  @override
  String get errNoOutputDo => 'Ligue o fone ou a caixa de som e tente de novo.';

  @override
  String get errAudio => 'O microfone ou a saída de som não abriu';

  @override
  String errAudioDo(String detail) {
    return 'Feche outros programas que possam estar usando o áudio e tente de novo. ($detail)';
  }

  @override
  String get errSong => 'Não consegui ler o arquivo desta música';

  @override
  String get errSongDo =>
      'O .txt dela não abriu ou não está no formato do UltraStar.';

  @override
  String errSongLine(String line) {
    return 'Há um erro na linha $line do .txt dela.';
  }

  @override
  String get errMusicMissing => 'O áudio desta música não está na pasta';

  @override
  String get errMusicMissingDo =>
      'O .txt indica um arquivo que não existe ao lado dele.';

  @override
  String get errMusic => 'Não consegui abrir o áudio desta música';

  @override
  String errMusicDo(String detail) {
    return 'O arquivo pode estar corrompido ou num formato que não conheço. ($detail)';
  }

  @override
  String get errName => 'Falta o nome';

  @override
  String get errNameDo => 'Digite um nome para o usuário.';

  @override
  String get errNewer => 'Seus dados são de uma versão mais nova';

  @override
  String get errNewerDo => 'Atualize o Kara-o-que? para abrir.';

  @override
  String get errStorage => 'Não consegui guardar ou ler os dados';

  @override
  String errStorageDo(String detail) {
    return 'Confira o espaço livre no disco. ($detail)';
  }

  @override
  String get errTool => 'Para mudar o tom é preciso o UVR';

  @override
  String get errToolDo =>
      'Instale o Ultimate Vocal Remover neste computador, ou cante no tom original.';

  @override
  String get errTone => 'Não consegui mudar o tom';

  @override
  String errToneDo(String detail) {
    return 'Cante no tom original ou tente de novo. ($detail)';
  }

  @override
  String get errCancelled => 'Cancelado';

  @override
  String get errCancelledDo => 'Nada foi mudado.';

  @override
  String get errVoice => 'O arquivo da gravação sumiu';

  @override
  String get errVoiceDo =>
      'A voz gravada não está mais na pasta. A nota continua no histórico.';

  @override
  String get errExport => 'Não consegui exportar';

  @override
  String errExportDo(String detail) {
    return 'Confira o espaço livre e a pasta de exportação. ($detail)';
  }

  @override
  String get errNotHeard => 'O microfone não ouviu os sons';

  @override
  String get errNotHeardDo =>
      'Encoste o fone no microfone, aumente o volume e tente de novo.';

  @override
  String get songRecord => 'Recorde da música';

  @override
  String get goldenNotes => 'Notas douradas';

  @override
  String get openingSong => 'Abrindo a música…';

  @override
  String get recordMyVoice => 'Gravar minha voz';

  @override
  String recordLimit(String mb, String count) {
    return 'O limite é de $mb MB: ao salvar, apago as gravações mais antigas ($count).';
  }

  @override
  String get recordHint => 'Guarda a sua voz, sem a música, para ouvir depois.';

  @override
  String get volumes => 'VOLUMES';

  @override
  String get guideHint => 'Guia baixinho por trás';

  @override
  String get noVocal => 'Esta música não tem a voz separada';

  @override
  String get deviceFallback =>
      'O dispositivo escolhido nas configurações não está ligado; usei o padrão do Windows.';

  @override
  String get changeSong => 'Trocar música';

  @override
  String get sing => 'Cantar';

  @override
  String get tone => 'Tom';

  @override
  String get toneOriginal => 'Original';

  @override
  String toneValue(String tone) {
    return '$tone semitons';
  }

  @override
  String toneValueOne(String tone) {
    return '$tone semitom';
  }

  @override
  String get toneHint =>
      'Mais grave ou mais agudo; fora do original a nota fica só no histórico';

  @override
  String get toneSlow =>
      'Na primeira vez neste tom, leva cerca de um minuto para preparar';

  @override
  String get toneNoTool => 'Precisa do Ultimate Vocal Remover instalado';

  @override
  String preparingTone(String tone) {
    return 'Preparando a música no tom $tone…';
  }

  @override
  String get speed => 'Andamento';

  @override
  String get speedOriginal => 'Original';

  @override
  String speedValue(String percent) {
    return '$percent%';
  }

  @override
  String get speedHint =>
      'Mais lento ou mais rápido; fora do original a nota fica só no histórico';

  @override
  String get speedSlow =>
      'Na primeira vez neste andamento, leva cerca de um minuto para preparar';

  @override
  String speedShort(String percent) {
    return 'andamento $percent%';
  }

  @override
  String preparingSpeed(String percent) {
    return 'Preparando a música no andamento $percent%…';
  }

  @override
  String preparingBoth(String tone, String percent) {
    return 'Preparando a música no tom $tone e andamento $percent%…';
  }

  @override
  String get changedOffBoard =>
      'Tom ou andamento mudado: fica só no histórico, fora do placar';

  @override
  String get filterAll => 'Todas';

  @override
  String get filterReady => 'Prontas';

  @override
  String get filterDuets => 'Duetos';

  @override
  String get filterNever => 'Nunca cantadas';

  @override
  String get filterRecord => 'Com recorde';

  @override
  String get songBroken => 'O .txt desta música tem um erro e não abre.';

  @override
  String get songNoAudio => 'O áudio desta música não está na pasta dela.';

  @override
  String get searchingSongs => 'Procurando as músicas…';

  @override
  String get searchHint =>
      'Buscar por título, artista ou trecho da letra (Ctrl+F)';

  @override
  String get noSongs => 'Nenhuma música ainda';

  @override
  String noSongsDetail(String folders) {
    return 'Ponha músicas do UltraStar (.txt e áudio) em:\n$folders';
  }

  @override
  String get searchAgain => 'Procurar de novo';

  @override
  String get nothingFound => 'Nenhuma música encontrada';

  @override
  String get colSong => 'MÚSICA';

  @override
  String get colLength => 'DURAÇÃO';

  @override
  String get colRecord => 'RECORDE';

  @override
  String get colState => 'SITUAÇÃO';

  @override
  String get stateReady => 'Pronta';

  @override
  String get stateNoSplit => 'Sem voz separada';

  @override
  String get stateNoAudio => 'Sem áudio';

  @override
  String get stateBroken => 'Erro no .txt';

  @override
  String duetBy(String artist) {
    return '$artist · dueto';
  }

  @override
  String get incompleteSong => 'Música incompleta';

  @override
  String jumped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Você pulou $n vezes',
      one: 'Você pulou um trecho',
    );
    return '$_temp0';
  }

  @override
  String get practice => 'Treino';

  @override
  String newRecord(String name) {
    return 'Novo recorde: $name';
  }

  @override
  String get completeSong => 'Música completa';

  @override
  String aboveRecord(String difference, String best) {
    return '+$difference sobre o recorde anterior ($best)';
  }

  @override
  String belowRecord(String difference, String best) {
    return 'Faltaram $difference para o seu recorde ($best)';
  }

  @override
  String get notesInTune => 'Notas no tom';

  @override
  String get golden => 'Douradas';

  @override
  String get partSung => 'Parte cantada';

  @override
  String get toLibrary => 'Voltar às músicas';

  @override
  String get saveOn => 'Salvar no placar';

  @override
  String get save => 'Salvar';

  @override
  String get saveOff => 'Salvar fora do placar';

  @override
  String get discard => 'Descartar';

  @override
  String get singAgain => 'Cantar de novo';

  @override
  String get saving => 'Salvando…';

  @override
  String get savedBoth => 'Nota e gravação salvas.';

  @override
  String get savedScore => 'Nota salva.';

  @override
  String get saveBothHint => 'Salvar guarda a nota e a gravação da sua voz.';

  @override
  String get saveScoreHint => 'Esta vez não foi gravada; salvar guarda a nota.';

  @override
  String get none => 'Nenhuma';

  @override
  String ofTotal(String part, String total) {
    return '$part de $total';
  }

  @override
  String get noGolden => 'Esta música não tem';

  @override
  String ofYourPoints(String points) {
    return '$points dos seus pontos';
  }

  @override
  String get averageTuning => 'Afinação média';

  @override
  String get noNoteInTune => 'Nenhuma nota no tom';

  @override
  String get wellCentered => 'Bem centrada';

  @override
  String get nearCenter => 'Perto do centro';

  @override
  String get onTheEdge => 'Na beirada das notas';

  @override
  String get bestLine => 'Melhor frase';

  @override
  String get noneYet => 'Nenhuma ainda';

  @override
  String get length => 'Duração';

  @override
  String get wholeSong => 'Música inteira';

  @override
  String get stoppedEarly => 'Parou antes do fim';

  @override
  String get songScores => 'PLACAR DESTA MÚSICA';

  @override
  String get nobodyYet => 'Ninguém cantou esta música inteira ainda.';

  @override
  String get pointsCaps => 'PONTOS';

  @override
  String get recordingNow => 'gravando';

  @override
  String get recordingFailed => 'a gravação falhou';

  @override
  String goldenCount(String hit, String total) {
    return 'Douradas $hit / $total';
  }

  @override
  String get perfect => 'Perfeito!';

  @override
  String get great => 'Ótimo!';

  @override
  String get good => 'Bom!';

  @override
  String get almost => 'Quase!';

  @override
  String get enterShowsResult => 'Enter mostra o resultado';

  @override
  String get audioOff => 'O áudio foi desligado';

  @override
  String get paused => 'Pausado';

  @override
  String get audioOffDetail =>
      'O microfone ou a saída de som foi desligado. Ligue de novo: a música continua do começo da frase.';

  @override
  String get stopDetail =>
      'Uma música parada no meio fica no histórico, mas não vale recorde.';

  @override
  String get nothingSung => 'Você ainda não cantou nada.';

  @override
  String get discardAndLeave => 'Descartar e sair';

  @override
  String get leave => 'Sair';

  @override
  String get saveAndLeave => 'Salvar e sair';

  @override
  String get restart => 'Recomeçar';

  @override
  String get whoSings => 'Quem vai cantar?';

  @override
  String toSing(String title, String artist) {
    return 'Para cantar $title, de $artist.';
  }

  @override
  String sessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessões',
      one: '1 sessão',
      zero: 'Nunca cantou',
    );
    return '$_temp0';
  }

  @override
  String sessionsAndRecord(String sessions, String record) {
    return '$sessions · recorde $record';
  }

  @override
  String get newSinger => 'Novo usuário';

  @override
  String get newUserAccount =>
      'Cada pessoa canta com a própria conta: as notas ficam guardadas com ela e podem ir para o placar mundial. Lá aparece só o nome de usuário, nunca o email.';

  @override
  String get newUserMany =>
      'Diferente da maioria dos programas, aqui várias pessoas podem ficar conectadas ao mesmo tempo, cada uma na sua conta. Cada uma entra uma vez; depois é só escolher o seu cartão antes de cantar, sem sair da conta de ninguém.';

  @override
  String get guest => 'Convidado';

  @override
  String get guestHint => 'Sem conta · só no histórico';

  @override
  String get guestOffBoard =>
      'Convidado: a nota fica só no histórico, fora de qualquer placar';

  @override
  String get country => 'País';

  @override
  String get countryHint =>
      'A bandeira aparece ao lado do seu nome no placar mundial';

  @override
  String get countrySearch => 'Procurar país';

  @override
  String get countryNone => 'Sem país';

  @override
  String accountTitle(String name) {
    return 'Conta $name';
  }

  @override
  String get accountHint =>
      'Nome de usuário, email, senha, país ou excluir a conta';

  @override
  String get accountEdit => 'Editar conta';

  @override
  String get accountUsername => 'Trocar o nome de usuário';

  @override
  String accountUsernameDone(String name) {
    return 'Agora você é $name no placar mundial, também nas notas antigas.';
  }

  @override
  String get accountEmail => 'Trocar o email';

  @override
  String accountEmailIntro(String email) {
    return 'Hoje: $email. Mandamos um link para o email novo (e outro para o atual); a troca só vale depois de confirmar.';
  }

  @override
  String get accountNewEmail => 'Email novo';

  @override
  String get accountEmailSend => 'Mandar o link';

  @override
  String accountEmailSent(String email) {
    return 'Link mandado para $email. Até confirmar, a conta continua no email atual.';
  }

  @override
  String get accountPassword => 'Trocar a senha';

  @override
  String get accountCurrentPassword => 'Senha atual';

  @override
  String get accountNewPassword => 'Senha nova';

  @override
  String get accountPasswordDone => 'Senha trocada.';

  @override
  String get accountSamePassword => 'A senha nova é igual à atual.';

  @override
  String get accountDelete => 'Excluir a conta';

  @override
  String get accountDeleteHint =>
      'Apaga a conta e todas as suas notas do placar mundial. Não tem volta';

  @override
  String get accountDeleteGo => 'Excluir';

  @override
  String accountDeleteAsk(String name) {
    return 'Excluir a conta $name?';
  }

  @override
  String get accountDeleteDetail =>
      'A conta, o nome de usuário e todas as notas e vozes enviadas ao placar mundial são apagados para sempre. Neste computador o usuário continua, com o histórico e as gravações, mas sem conta.';

  @override
  String get accountDeletePassword => 'Digite a senha para confirmar.';

  @override
  String get accountDeleted =>
      'Conta excluída. O usuário continua neste computador, sem conta.';

  @override
  String get forgotPassword => 'Esqueci a senha';

  @override
  String get forgotIntro =>
      'Digite o email da conta. Mandamos um código para você criar uma senha nova aqui mesmo.';

  @override
  String get forgotSend => 'Mandar o código';

  @override
  String forgotSent(String email) {
    return 'Se $email tiver conta, o código chega em instantes (olhe também o spam). Digite o código e a senha nova.';
  }

  @override
  String get forgotCode => 'Código do email';

  @override
  String get forgotResend => 'Mandar de novo';

  @override
  String get forgotWrongCode =>
      'Código errado ou vencido. Confira ou peça outro.';

  @override
  String get forgotDone => 'Senha trocada. Entre com a senha nova.';

  @override
  String get support => 'Apoiar o projeto';

  @override
  String get supportHint =>
      'O Kara-o-que? é gratuito. Se quiser ajudar, abre a página do Ko-fi no navegador';

  @override
  String get name => 'Nome';

  @override
  String get register => 'Cadastrar';

  @override
  String get noRecordings => 'Nenhuma gravação ainda';

  @override
  String get noRecordingsDetail => 'Ligue “Gravar minha voz” antes de cantar.';

  @override
  String get deleteRecording => 'Apagar a gravação?';

  @override
  String deleteRecordingDetail(String title, String when) {
    return '$title, $when. O arquivo é apagado de vez; a nota continua no histórico.';
  }

  @override
  String sungFor(String time) {
    return '$time cantados';
  }

  @override
  String get lostSong => 'Sem a música';

  @override
  String get lostTip =>
      'A música não está mais neste computador. Abra para trazê-la de volta ou ouvir só a voz.';

  @override
  String get lostUnknown =>
      'O programa não sabe de qual versão do USDB esta música veio, então não pode baixá-la. Você pode ouvir só a voz.';

  @override
  String get cantOpen => 'Não abre';

  @override
  String get openingRecording => 'Abrindo a gravação…';

  @override
  String get escGoesBack => 'Esc volta à lista';

  @override
  String get effectsOn => 'Efeitos ligados';

  @override
  String get effectsOff => 'Efeitos desligados';

  @override
  String gainNow(String db) {
    return 'Volume da voz gravada: $db dB';
  }

  @override
  String songGainNow(String db) {
    return 'Só nesta música: $db dB';
  }

  @override
  String get outputLost =>
      'A saída de som foi desligada. Ligue de novo para continuar.';

  @override
  String get musicChanged =>
      'O áudio da música mudou depois da gravação: a voz pode estar fora do lugar.';

  @override
  String get voiceEffects => 'Efeitos na voz';

  @override
  String get voiceEffectsHint =>
      'Vale ao ouvir e ao exportar. O arquivo gravado não muda.';

  @override
  String get voiceGain => 'Volume da voz gravada';

  @override
  String get voiceGainHint => 'Para todas as gravações';

  @override
  String get songGain => 'Volume só nesta música';

  @override
  String get songGainHint => 'Soma com o volume geral, para este usuário';

  @override
  String get reverb => 'Reverberação';

  @override
  String get reverbHint => 'Eco de um ambiente';

  @override
  String get room => 'Ambiente';

  @override
  String get roomSmall => 'Sala';

  @override
  String get roomStage => 'Palco';

  @override
  String get roomChurch => 'Igreja';

  @override
  String get compression => 'Compressão';

  @override
  String get compressionHint => 'Aproxima os trechos fracos dos fortes';

  @override
  String get low => 'Graves';

  @override
  String get mid => 'Médios';

  @override
  String get high => 'Agudos';

  @override
  String get lowCut => 'Cortar ruído grave';

  @override
  String get lowCutHint => 'Tira batidas no microfone e vibração';

  @override
  String get export => 'Exportar';

  @override
  String get exported => 'Exportado';

  @override
  String get exportWhat => 'O que exportar';

  @override
  String get exportFormat => 'Formato';

  @override
  String get voiceAndMusic => 'Voz e música';

  @override
  String get voiceOnly => 'Só a voz';

  @override
  String get fileVoiceAndMusic => 'voz e música';

  @override
  String get fileVoiceOnly => 'só a voz';

  @override
  String get exportHint =>
      'Sai como está tocando, com os volumes e efeitos de agora.';

  @override
  String get video => 'Vídeo';

  @override
  String get fileVideo => 'vídeo';

  @override
  String get videoFps => 'Quadros por segundo';

  @override
  String get videoFpsHint =>
      '30: arquivo menor e pronto mais cedo; 60: movimento mais suave';

  @override
  String get videoHint =>
      'A curva, a letra e a nota, com os volumes e efeitos de agora. Leva alguns minutos.';

  @override
  String get errVideoTool => 'Para exportar vídeo é preciso o UVR';

  @override
  String get errVideoToolDo =>
      'O programa que faz o MP4 vem com o Ultimate Vocal Remover. Instale o UVR 6 neste computador.';

  @override
  String timeLeft(String time) {
    return 'faltam $time';
  }

  @override
  String get showInFolder => 'Mostrar na pasta';

  @override
  String get records => 'Recordes';

  @override
  String get history => 'Histórico';

  @override
  String get noRecords => 'Nenhum recorde ainda';

  @override
  String get noRecordsDetail =>
      'Cante uma música inteira para entrar no placar.';

  @override
  String get noSessions => 'Nenhuma sessão ainda';

  @override
  String get noSessionsDetail =>
      'Cada vez que você canta e salva aparece aqui.';

  @override
  String get recordingWasDeleted => 'A gravação desta sessão foi apagada.';

  @override
  String get sessionNotRecorded => 'Esta sessão não foi gravada.';

  @override
  String get incomplete => 'Incompleta';

  @override
  String get offScores => 'Fora do placar';

  @override
  String get oldCount => 'Cálculo antigo';

  @override
  String get hasRecording => 'Tem gravação';

  @override
  String get catAudio => 'Áudio';

  @override
  String get catMicrophone => 'Microfone e detecção';

  @override
  String get catVoice => 'Voz e efeitos';

  @override
  String get catVolumes => 'Volumes ao abrir';

  @override
  String get catRecordings => 'Gravações';

  @override
  String get catSongs => 'Músicas e separação';

  @override
  String get catLook => 'Aparência e idioma';

  @override
  String get catSingers => 'Usuários';

  @override
  String get noSingers => 'Nenhum usuário ainda';

  @override
  String get microphone => 'Microfone';

  @override
  String get output => 'Saída de som';

  @override
  String get systemDefault => 'Padrão do Windows';

  @override
  String get deviceOff => 'Não está ligado agora; uso o padrão do Windows';

  @override
  String get delay => 'Compensação de atraso';

  @override
  String get delayHint =>
      'Tempo entre o som sair e a sua voz voltar ao programa. Meça com “Calibrar áudio”.';

  @override
  String delayMeasured(String when) {
    return 'Medido em $when';
  }

  @override
  String get calibrate => 'Calibrar áudio';

  @override
  String get calibrateHint => 'Mede o atraso com o fone encostado no microfone';

  @override
  String get calibrateSteps =>
      'Encoste um lado do fone no microfone e deixe o volume do Windows num nível normal. Vou tocar sons curtos por 14 segundos. Fique em silêncio.';

  @override
  String get calibrating => 'Medindo. Fique em silêncio e não mexa no fone.';

  @override
  String calibrated(String heard, String played) {
    return 'O microfone ouviu $heard de $played sons, e o atraso ficou firme.';
  }

  @override
  String calibrationShaky(String heard, String played) {
    return 'O microfone ouviu $heard de $played sons, mas o atraso variou. Encoste melhor o fone e repita.';
  }

  @override
  String get useThis => 'Usar este valor';

  @override
  String get sameVolume => 'Mesmo volume em todas as músicas';

  @override
  String get sameVolumeHint =>
      'Compensa músicas gravadas mais altas ou mais baixas';

  @override
  String get micHeard => 'Ouvindo a sua voz';

  @override
  String get micQuiet => 'Abaixo do volume mínimo: conta como silêncio';

  @override
  String get sensitivity => 'Sensibilidade do microfone';

  @override
  String get sensitivityHint =>
      'Volume mínimo para contar como voz. Mais baixo ouve sons mais fracos.';

  @override
  String get anyOctave => 'Aceitar qualquer oitava';

  @override
  String get anyOctaveHint =>
      'Cantar a mesma nota mais grave ou mais aguda também vale';

  @override
  String get whenSinging => 'AO CANTAR';

  @override
  String get whenListening => 'AO OUVIR GRAVAÇÕES';

  @override
  String get recordByDefault => 'Começar com a gravação ligada';

  @override
  String get recordByDefaultHint => 'Dá para mudar antes de cada música';

  @override
  String get spaceLimit => 'Espaço para gravações';

  @override
  String spaceLimitHint(String mb) {
    return 'Usando $mb MB. Ao passar do limite, as mais antigas são apagadas.';
  }

  @override
  String get recordingsFolder => 'Pasta das gravações';

  @override
  String get exportFolder => 'Pasta das exportações';

  @override
  String get songFolders => 'Pasta de músicas';

  @override
  String get songFolder => 'Pasta de músicas';

  @override
  String get addFolder => 'Adicionar pasta';

  @override
  String get addFolderHint =>
      'Uma pasta com músicas do UltraStar; as subpastas também entram';

  @override
  String get lastFolder => 'É preciso ter pelo menos uma pasta de músicas.';

  @override
  String get removeFolder => 'Tirar esta pasta da lista?';

  @override
  String removeFolderDetail(String path) {
    return '$path\nNada é apagado do disco.';
  }

  @override
  String get uvrMissing => 'Separa a voz da música e muda o tom';

  @override
  String get installed => 'Instalado';

  @override
  String get notInstalled => 'Não instalado';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'O do Windows';

  @override
  String get fullScreen => 'Tela cheia';

  @override
  String get fullScreenHint => 'F11 muda em qualquer tela';

  @override
  String get version => 'Versão';

  @override
  String removeSinger(String name) {
    return 'Sair e tirar $name da lista?';
  }

  @override
  String get removeSingerDetail =>
      'As notas e gravações ficam guardadas. Cadastrar o mesmo nome traz tudo de volta.';

  @override
  String get removeAccountDetail =>
      'Sai da conta neste PC e o usuário sai da lista. As notas e gravações ficam guardadas e voltam quando você entrar de novo nessa conta.';

  @override
  String deviceOn(String name) {
    return 'Ligado: $name';
  }

  @override
  String deviceGone(String name) {
    return 'Desligado: $name';
  }

  @override
  String get keyOriginalCurve => 'curva original';

  @override
  String get keyDiagnostics => 'diagnóstico';

  @override
  String get originalShown => 'Curva da voz original à mostra';

  @override
  String get originalHidden => 'Curva da voz original escondida';

  @override
  String get showOriginal => 'Mostrar a curva da voz original';

  @override
  String get showOriginalHint =>
      'C muda durante a música; vale também nas gravações';

  @override
  String get cover => 'Cobertura';

  @override
  String get showMomentum => 'Mostrar os mostradores de embalo e cobertura';

  @override
  String get showMomentumHint =>
      'Embalo sobe a cada caixa acertada e cai a cada erro. Cobertura é quanto das últimas caixas você cantou no tom. Não mudam a nota';

  @override
  String get difficulty => 'Dificuldade dos mostradores';

  @override
  String get difficultyEasy => 'Fácil';

  @override
  String get difficultyMedium => 'Médio';

  @override
  String get difficultyHard => 'Difícil';

  @override
  String get difficultyHint =>
      'Vale a partir da próxima música e fica guardada com a sessão. Quanto mais difícil, mais afinação para subir e mais se perde num erro. Não muda a nota';

  @override
  String get gaugeSize => 'Tamanho dos mostradores';

  @override
  String get gaugeSizeHint => 'Vale ao cantar e ao ouvir gravações';

  @override
  String get gaugeSmall => 'Pequeno';

  @override
  String get gaugeMedium => 'Médio';

  @override
  String get gaugeLarge => 'Grande';

  @override
  String get momentumCold => 'Frio';

  @override
  String get momentumWarm => 'Aquecendo';

  @override
  String get momentumHot => 'Embalado';

  @override
  String get momentumFire => 'Pegando fogo!';

  @override
  String bestMomentum(String count, String level) {
    return 'Maior embalo: $count ($level)';
  }

  @override
  String get momentumRecord => 'Recorde pessoal!';

  @override
  String get perfectRun => 'Sem errar nenhuma caixa!';

  @override
  String get diagQuiet => 'Volume baixo';

  @override
  String get diagNoise => 'Pouco periódico';

  @override
  String get diagVoice => 'Com tom';

  @override
  String get diagTooShort => 'Trecho curto demais';

  @override
  String get diagLevel => 'Volume';

  @override
  String get diagPeriod => 'Periodicidade';

  @override
  String diagLimit(String value, String limit) {
    return '$value (limiar $limit)';
  }

  @override
  String get diagAnalyzing => 'Voz original: analisando…';

  @override
  String get diagNoOriginal =>
      'Voz original: esta música não tem vocal separado';

  @override
  String diagCoverage(String part) {
    return '$part do vocal tem tom com esses limiares';
  }

  @override
  String diagLatency(String input, String output, String delay) {
    return 'Windows: entrada $input ms, saída $output ms · atraso $delay ms';
  }

  @override
  String diagFaults(String output, String mic) {
    return 'Falhas: $output na saída, $mic no microfone';
  }

  @override
  String get diagNoFaults => 'Nenhuma falha de áudio';

  @override
  String diagStalls(String count) {
    return 'Travadas da tela (mais de 0,1 s): $count';
  }

  @override
  String get diagNoStalls => 'Nenhuma travada da tela';

  @override
  String diagPeak(String db) {
    return 'Pico nesta música: $db dB (0 = estoura)';
  }

  @override
  String get diagClipped => 'Estourou: diminua o ganho do microfone';

  @override
  String get addSongs => 'Adicionar músicas';

  @override
  String get keyAddSongs => 'adicionar músicas';

  @override
  String get addStep1 => 'Ache a música no USDB';

  @override
  String get addStep1Do =>
      'O site do UltraStar tem as notas e a letra. Baixe o .txt (é preciso uma conta grátis).';

  @override
  String get addStep2 => 'Ponha o .txt na pasta de entrada';

  @override
  String get addStep3 => 'Prepare';

  @override
  String get addStep3Do =>
      'O programa baixa o áudio do YouTube indicado no .txt e separa a voz do instrumental.';

  @override
  String get openUsdb => 'Abrir o USDB';

  @override
  String get openInbox => 'Abrir a pasta';

  @override
  String prepareN(String count) {
    return 'Preparar $count';
  }

  @override
  String get prepareNone => 'Nada para preparar';

  @override
  String get stopPreparing => 'Parar';

  @override
  String get haveFolder => 'Já tem músicas do UltraStar no computador?';

  @override
  String get addSongFolder => 'Adicionar a pasta';

  @override
  String get inboxEmpty => 'A pasta de entrada está vazia';

  @override
  String get inboxEmptyDo => 'Os .txt que você puser nela aparecem aqui.';

  @override
  String get issueNotASong => 'Não é uma música do UltraStar';

  @override
  String get issueNoVideo => 'Sem link do YouTube na tag #VIDEO';

  @override
  String get issueFolderExists => 'Já existe uma pasta com este nome';

  @override
  String get prepWaiting => 'Na fila';

  @override
  String get prepReady => 'Pronta para preparar';

  @override
  String get prepDone => 'Pronta para cantar';

  @override
  String get stepStarting => 'Começando';

  @override
  String get stepDownloader => 'Baixando o yt-dlp (24 MB)';

  @override
  String get stepJsEngine => 'Baixando o Deno (44 MB)';

  @override
  String get stepModel => 'Baixando o modelo de separação (913 MB)';

  @override
  String get stepDownloading => 'Baixando do YouTube';

  @override
  String get stepConverting => 'Convertendo o áudio';

  @override
  String get stepUpdating => 'Atualizando o yt-dlp';

  @override
  String get stepLoadingModel => 'Carregando o modelo de separação';

  @override
  String get stepSeparating => 'Separando a voz';

  @override
  String get stepSaving => 'Salvando voz e instrumental';

  @override
  String leftMinutes(String n) {
    return 'faltam uns $n min';
  }

  @override
  String leftSeconds(String n) {
    return 'faltam uns $n s';
  }

  @override
  String get uvrNeeded => 'Falta o Ultimate Vocal Remover';

  @override
  String get uvrNeededDo =>
      'É ele que separa a voz da música. Instale a versão 6 e volte aqui.';

  @override
  String get uvrDownload => 'Página do UVR';

  @override
  String get searchAgainShort => 'Procurar de novo';

  @override
  String get noticeTitle => 'Antes de baixar';

  @override
  String get noticeText =>
      'Baixe só músicas que você tem o direito de usar. O áudio vem do YouTube e fica só neste computador.';

  @override
  String get firstTimeTitle => 'Na primeira vez';

  @override
  String firstTimeText(String list) {
    return 'O programa vai baixar dos sites oficiais, conferindo cada arquivo:\n$list';
  }

  @override
  String get firstTimeTools => '• yt-dlp e Deno, para ler o YouTube (68 MB)';

  @override
  String get firstTimeModel =>
      '• o modelo que separa a voz (913 MB, fica na pasta do UVR)';

  @override
  String get continueAction => 'Continuar';

  @override
  String prepFinished(String done, String failed) {
    return 'Preparo terminado: $done prontas, $failed com problema.';
  }

  @override
  String get prepRunningExit => 'Há músicas sendo preparadas';

  @override
  String get prepRunningExitDo =>
      'Fechar agora para o preparo. A música em andamento volta para a fila.';

  @override
  String get closeAnyway => 'Fechar';

  @override
  String get closeProgram => 'Fechar o programa';

  @override
  String get separationModel => 'Modelo de separação';

  @override
  String get separationModelHint =>
      'O padrão é o MB-Roformer-Kim. Outros modelos se instalam pelo próprio UVR.';

  @override
  String get loadingModels => 'Lendo os modelos do UVR…';

  @override
  String defaultModel(String name) {
    return '$name (padrão)';
  }

  @override
  String get errNoUvr => 'Falta o Ultimate Vocal Remover';

  @override
  String get errNoUvrDo => 'Instale o UVR 6 para separar a voz das músicas.';

  @override
  String get errFolderExists => 'Já existe uma pasta com este nome';

  @override
  String get errFolderExistsDo => 'Renomeie o .txt ou a pasta que já existe.';

  @override
  String get errDownload => 'Não baixou do YouTube';

  @override
  String errDownloadDo(String detail) {
    return 'Confira o link na tag #VIDEO. ($detail)';
  }

  @override
  String get errSeparation => 'O UVR não separou a voz';

  @override
  String errSeparationDo(String detail) {
    return 'Tente de novo ou escolha outro modelo. ($detail)';
  }

  @override
  String get errNoStems => 'Este modelo não separa a voz';

  @override
  String errNoStemsDo(String detail) {
    return 'Escolha outro modelo em Configurações > Músicas. ($detail)';
  }

  @override
  String get errNetwork => 'Não consegui baixar';

  @override
  String errNetworkDo(String detail) {
    return 'Confira a internet e tente de novo; o que já veio não se perde. ($detail)';
  }

  @override
  String get errCorrupted =>
      'O arquivo baixado não confere com o do site oficial';

  @override
  String errCorruptedDo(String detail) {
    return 'Tente de novo. ($detail)';
  }

  @override
  String get errDiskFull => 'Falta espaço no disco';

  @override
  String errDiskFullDo(String detail) {
    return 'Libere 1,1 GB em $detail.';
  }

  @override
  String get voiceHeard =>
      'Verde: o detector ouve sua voz (volume e rigor). Vermelho: algum dos dois barrou.';

  @override
  String get liveMonitor => 'Ouvir minha voz na caixa';

  @override
  String get liveMonitorHint =>
      'Retorno ao vivo pela saída do programa, com os efeitos de Voz e efeitos. Desligue se o microfone já tem retorno próprio';

  @override
  String get liveMonitorVolume => 'Volume do retorno';

  @override
  String get listenMic => 'Ouvir o microfone no fone';

  @override
  String get listenMicHint =>
      'Voz limpa, sem efeitos, só enquanto esta tela estiver aberta. Use fone de ouvido: na caixa de som a voz volta para o microfone e apita';

  @override
  String get listenWithFx => 'Ouvir minha voz com os efeitos';

  @override
  String get listenWithFxHint =>
      'Cante e ajuste os efeitos abaixo ouvindo o resultado, só enquanto esta tela estiver aberta. Use fone de ouvido. O volume da voz gravada não muda o que você ouve aqui';

  @override
  String get uvrReminderTitle => 'O Ultimate Vocal Remover 6 não foi instalado';

  @override
  String get dontRemind => 'Não lembrar mais';

  @override
  String get keyMonitor => 'voz na caixa';

  @override
  String get monitorName => 'Sua voz na caixa';

  @override
  String get voiceFile => 'Voz de um arquivo no lugar do microfone (teste)';

  @override
  String get voiceFileHint =>
      'Para comparar versões: a música toca e a voz do arquivo é medida como se viesse do microfone. Use uma voz exportada sem efeitos, que começa junto com a música. Não grava nem salva.';

  @override
  String get voiceFilePick => 'Escolher arquivo';

  @override
  String voiceFileBadge(String name) {
    return 'Teste: voz de $name (não salva)';
  }

  @override
  String get voiceFileLoading => 'Abrindo o arquivo...';

  @override
  String get voiceFileVolume => 'Voz do arquivo';

  @override
  String get keyGreenHits => 'cores do acerto';

  @override
  String get greenHitsOn => 'Cores do acerto: ligadas';

  @override
  String get greenHitsOff => 'Cores do acerto: desligadas';

  @override
  String get greenHits => 'Cores do acerto';

  @override
  String get greenHitsHint =>
      'Onde você acerta, a caixa e a curva vão do laranja (a meio semitom da nota) ao verde (a 0,1 ou menos). Desligado, a caixa fica verde e a curva é branca. A pontuação não muda. L muda durante a música';

  @override
  String get curveGap => 'Ligar falhas curtas da curva';

  @override
  String get curveGapHint =>
      'Falha da detecção até este tamanho é ligada por cima; 0 = a curva quebra em toda falha. Não muda a nota';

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
    return 'SwiftF0 $yin · volume mínimo $gate dB · janela $window · $low–$high Hz · $rate/s · acerto ±$tol · atraso $delay ms · dobra de oitava $fold';
  }

  @override
  String get foldOn => 'ligada';

  @override
  String get foldOff => 'desligada';

  @override
  String get catOnline => 'Placar mundial';

  @override
  String get onlineIntro =>
      'Cada usuário entra na sua conta, na tela \"Quem vai cantar?\" (E entra, C cria uma conta), e várias pessoas podem estar cada uma na sua conta neste PC. As notas que valem vão ao placar mundial, sempre com a voz gravada, quando você escolhe (no resultado ou no Histórico) ou todas sozinhas. Lá aparece só o nome de usuário, nunca o email, e quem tem conta pode ouvir. Para editar uma conta ou sair dela, use Configurações > Usuários.';

  @override
  String get onlineSignIn => 'Entrar';

  @override
  String get onlineSignInHint => 'Já tenho uma conta';

  @override
  String get onlineSignUp => 'Criar conta';

  @override
  String get onlineSignUpHint => 'Email, senha e um nome de usuário público';

  @override
  String onlineAccount(String name) {
    return 'Conta: $name';
  }

  @override
  String get onlineSignOut => 'Sair';

  @override
  String get onlineSinger => 'Cantor desta conta';

  @override
  String get onlineSingerHint =>
      'As notas dele que valem recorde podem ir para o placar mundial';

  @override
  String get onlineNobody => 'Nenhum';

  @override
  String get onlineQueue => 'Fila de envio';

  @override
  String onlineQueueHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n notas esperando envio',
      one: '1 nota esperando envio',
      zero: 'Nada esperando',
    );
    return '$_temp0';
  }

  @override
  String get onlineSend => 'Enviar agora';

  @override
  String get onlineEmail => 'Email';

  @override
  String get onlineEmailHint =>
      'Só para entrar e recuperar a senha; nunca aparece no placar';

  @override
  String get onlinePassword => 'Senha';

  @override
  String get onlinePasswordHint => 'Pelo menos 8 caracteres';

  @override
  String get onlineUsername => 'Nome de usuário';

  @override
  String get onlineUsernameRule =>
      'De 3 a 20 letras sem acento, números, _ . ou -; aparece no placar';

  @override
  String get onlineCheckEmail =>
      'Conta criada. Abra o email de confirmação que chegou e depois entre aqui.';

  @override
  String onlineSignedIn(String name) {
    return 'Você entrou como $name.';
  }

  @override
  String get onlineOffline => 'Sem conexão com o placar. Tente mais tarde.';

  @override
  String get onlineWrongLogin => 'Email ou senha errados.';

  @override
  String get onlineEmailNotConfirmed =>
      'Falta confirmar o email: abra a mensagem que chegou.';

  @override
  String get onlineUsernameTaken => 'Esse nome de usuário já existe.';

  @override
  String get onlineWeakPassword => 'Senha fraca: use pelo menos 8 caracteres.';

  @override
  String get onlineEmailTaken => 'Já existe uma conta com esse email.';

  @override
  String get onlineBadEmail => 'Esse email não parece válido.';

  @override
  String get onlineTooMany => 'Tentativas demais. Espere alguns minutos.';

  @override
  String get onlineOther => 'O placar não aceitou agora. Tente mais tarde.';

  @override
  String get onlineAutoSend => 'Enviar todas as notas sozinho';

  @override
  String get onlineAutoSendHint =>
      'Desligado: só vão as sessões que você escolher, no resultado ou no Histórico. Ligado: toda nota nova que vale recorde vai sozinha, com a voz.';

  @override
  String get onlineSendThis => 'Enviar ao placar mundial';

  @override
  String get keySendOnline => 'enviar ao placar mundial';

  @override
  String get uploadPending =>
      'Na fila do placar mundial: vai quando houver internet';

  @override
  String get uploadSent => 'Enviada ao placar mundial';

  @override
  String get uploadRefused => 'O placar mundial não aceitou esta nota';

  @override
  String get uploadNoAccount =>
      'Para mandar ao placar mundial, este usuário precisa entrar numa conta (tela \"Quem vai cantar?\", tecla E)';

  @override
  String get jumpedShort => 'Com pulos';

  @override
  String get whyIncomplete => 'Não vai ao placar: a música não foi até o fim';

  @override
  String get whyOff =>
      'Não vai ao placar: foi guardada fora dele, ou é do convidado';

  @override
  String get whyOld => 'Não vai ao placar: a nota é de um cálculo antigo';

  @override
  String get whyPractice =>
      'Não vai ao placar mundial: menos de 80% da música foi cantada';

  @override
  String get whyJumped =>
      'Não vai ao placar mundial: um pulo passou por cima de notas, para a frente ou para trás';

  @override
  String get uploadNotEligible =>
      'Só vão ao placar mundial notas completas, sem pulos e que não são treino';

  @override
  String get showPassword => 'Mostrar a senha';

  @override
  String get hidePassword => 'Esconder a senha';

  @override
  String get uploadNoSummary =>
      'Esta sessão é de antes da versão 0.11 e não tem o resumo nota por nota que o placar mundial confere: não dá para enviá-la';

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
  String get boardMine => 'Só as que tenho';

  @override
  String get boardEmpty => 'Ainda não há notas no placar mundial';

  @override
  String get boardEmptyDetail =>
      'Cante uma música inteira e envie a nota para ela aparecer aqui.';

  @override
  String get boardMineEmpty =>
      'Nenhuma das suas músicas está no placar mundial';

  @override
  String boardSingers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pessoas',
      one: '1 pessoa',
    );
    return '$_temp0';
  }

  @override
  String get keyOnlineSong => 'ver no placar mundial';

  @override
  String get boardNoSong =>
      'Ninguém enviou nota desta música ao placar mundial ainda';

  @override
  String get boardLoading => 'Buscando o placar mundial…';

  @override
  String get errNameTaken => 'Esse nome já está em uso';

  @override
  String get errNameTakenDo =>
      'Outro usuário deste PC já se chama assim. Troque o nome dele antes (clique direito > Renomear).';

  @override
  String linkAsk(String user, String account) {
    return 'Ligar $user à conta $account?';
  }

  @override
  String linkAskDetail(String user, String account) {
    return 'As notas de $user neste PC passam a ser da conta $account, e o nome vira $account. Nada do histórico se perde.';
  }

  @override
  String get link => 'Ligar';

  @override
  String get userSignIn => 'Entrar numa conta';

  @override
  String get userSignInAgain => 'Entrar de novo na conta';

  @override
  String get rename => 'Renomear';

  @override
  String get keySignIn => 'entrar com conta';

  @override
  String get keySignUp => 'criar conta';

  @override
  String get keyUserMenu => 'opções do usuário';

  @override
  String get signInWithAccount => 'Entrar com uma conta';

  @override
  String get userOnline => 'Conectado ao placar mundial';

  @override
  String get onlineNoLogin => 'Sem login neste PC: as notas esperam na fila';

  @override
  String get youtubeAccount => 'Conta do YouTube';

  @override
  String get youtubeAccountHint =>
      'Para vídeos com restrição de idade. O yt-dlp usa o login do navegador só na hora de baixar; o programa não guarda nem envia nada.';

  @override
  String get youtubeChromiumHint =>
      'No Windows, Chrome, Edge e parecidos costumam bloquear a leitura. Se falhar, use o Firefox ou um arquivo de cookies.';

  @override
  String get youtubeAccountOff => 'Desligada';

  @override
  String get youtubeAccountFile => 'Arquivo de cookies';

  @override
  String get cookiesFile => 'Arquivo de cookies';

  @override
  String get cookiesFileHint =>
      'cookies.txt exportado do navegador por uma extensão (formato Netscape). Nenhum arquivo escolhido.';

  @override
  String get youtubeWarnTitle => 'Usar sua conta do YouTube?';

  @override
  String get youtubeWarnText =>
      'Para baixar vídeos com restrição de idade, o yt-dlp vai ler os cookies do YouTube do navegador escolhido (ou do arquivo) a cada música baixada, e entrar como você. Você precisa estar logado no YouTube nesse navegador, numa conta de maior de idade.\n\nO Kara-o-que não guarda, não mostra e não envia esses cookies: eles só passam para o yt-dlp, no seu computador. Mesmo assim, eles dão acesso à sua conta: não compartilhe o arquivo de cookies.\n\nO Google não gosta de downloads automáticos e, em casos raros, pode pedir verificação ou limitar a conta. Se preferir, use uma conta secundária.';

  @override
  String get useAccount => 'Usar minha conta';

  @override
  String get errAgeRestricted => 'Vídeo com restrição de idade';

  @override
  String errAgeRestrictedDo(String where) {
    return 'O YouTube só libera este vídeo para contas de maior de idade. Ligue “Conta do YouTube” em $where e tente de novo.';
  }

  @override
  String get errAgeAccount => 'O YouTube não liberou nem com a sua conta';

  @override
  String errAgeAccountDo(String detail) {
    return 'Confira se você está logado no YouTube nesse navegador, numa conta de maior de idade, e tente de novo. ($detail)';
  }

  @override
  String get errCookies => 'Não consegui ler sua conta do YouTube';

  @override
  String errCookiesDo(String where, String detail) {
    return 'Feche o navegador e tente de novo. Chrome e Edge no Windows costumam bloquear: use o Firefox ou um arquivo de cookies em $where. ($detail)';
  }

  @override
  String get createScale => 'Criar escala';

  @override
  String get keyCreateScale => 'criar escala';

  @override
  String get scaleScreen => 'Escala de treino';

  @override
  String get scaleIntro =>
      'O programa toca a escala com um piano e ela entra na lista de músicas. As notas valem nos placares, como as de qualquer música.';

  @override
  String get scaleKind => 'Escala';

  @override
  String get scaleMajor => 'Maior';

  @override
  String get scaleNaturalMinor => 'Menor natural';

  @override
  String get scaleHarmonicMinor => 'Menor harmônica';

  @override
  String get scaleMelodicMinor => 'Menor melódica';

  @override
  String get scaleMelodicHint =>
      'Sobe com a 6ª e a 7ª maiores e desce como a menor natural';

  @override
  String get scaleMajorPentatonic => 'Pentatônica maior';

  @override
  String get scaleMinorPentatonic => 'Pentatônica menor';

  @override
  String get scaleChromatic => 'Cromática';

  @override
  String get scaleDorian => 'Modo dórico';

  @override
  String get scalePhrygian => 'Modo frígio';

  @override
  String get scaleLydian => 'Modo lídio';

  @override
  String get scaleMixolydian => 'Modo mixolídio';

  @override
  String get scaleLocrian => 'Modo lócrio';

  @override
  String get scaleTonic => 'Tom';

  @override
  String get scaleTonicHint => 'A nota em que a escala começa e termina';

  @override
  String get scaleOctave => 'Oitava';

  @override
  String get scaleOctaveHint =>
      'A 4 é a do dó central do piano. Vozes graves costumam ir bem na 2 e na 3; agudas, na 3 e na 4';

  @override
  String get scaleSpan => 'Extensão';

  @override
  String get scaleSpanOne => '1 oitava';

  @override
  String get scaleSpanTwo => '2 oitavas';

  @override
  String get scaleDirection => 'Sentido';

  @override
  String get scaleUp => 'Sobe';

  @override
  String get scaleDown => 'Desce';

  @override
  String get scaleUpDown => 'Sobe e desce';

  @override
  String get scaleNoteLength => 'Duração de cada nota';

  @override
  String get scaleGap => 'Espaço entre as notas';

  @override
  String get scaleGapHint =>
      'Silêncio para respirar ou se preparar para a próxima nota';

  @override
  String get scaleRepeats => 'Repetições';

  @override
  String scaleSeconds(String s) {
    return '$s s';
  }

  @override
  String get scaleNotes => 'Notas';

  @override
  String scaleTotal(String time) {
    return 'Duração total: $time';
  }

  @override
  String get scaleCreate => 'Criar e abrir';

  @override
  String get scaleCreating => 'Criando a escala...';

  @override
  String get scaleCreated => 'Escala criada, já está em Músicas';

  @override
  String get scaleExisted => 'Essa escala já existia: é ela que vai abrir';

  @override
  String get scaleFolder => 'Escalas de treino';

  @override
  String get scaleNoteNames => 'Dó,Dó#,Ré,Ré#,Mi,Fá,Fá#,Sol,Sol#,Lá,Lá#,Si';

  @override
  String get stateExercise => 'Escala de treino';

  @override
  String get filterExercises => 'Escalas';

  @override
  String scaleTitle(String note, String scale) {
    return 'Escala $note $scale';
  }

  @override
  String get scaleSound => 'Som';

  @override
  String get scaleSoundPiano => 'Piano';

  @override
  String get scaleSoundSynth => 'Sintetizado';

  @override
  String get scaleSoundPianoHint =>
      'Piano de cauda gravado (Salamander Grand Piano, de Alexander Holm, licença CC-BY 3.0)';

  @override
  String get usdbSearch => 'Buscar no USDB';

  @override
  String get usdbIntro =>
      'Entre com sua conta do USDB para buscar músicas e baixar o .txt direto para a pasta de entrada.';

  @override
  String get usdbUser => 'Usuário do USDB';

  @override
  String get usdbPassword => 'Senha';

  @override
  String get usdbRemember => 'Lembrar neste PC';

  @override
  String get usdbRememberHint =>
      'A senha fica no Gerenciador de Credenciais do Windows.';

  @override
  String get usdbSignIn => 'Entrar';

  @override
  String get usdbSignOut => 'Sair';

  @override
  String get usdbForget => 'Sair e esquecer a senha';

  @override
  String usdbSignedIn(String name) {
    return 'Conectado como $name';
  }

  @override
  String get usdbCreate => 'Criar conta no USDB';

  @override
  String get usdbOpenRegister => 'Cadastrar pelo site';

  @override
  String get usdbArtist => 'Artista';

  @override
  String get usdbTitle => 'Título';

  @override
  String get usdbFind => 'Buscar';

  @override
  String get usdbSearching => 'Buscando no USDB...';

  @override
  String get usdbNoResults => 'Nenhuma música encontrada.';

  @override
  String usdbResults(String count) {
    return '$count músicas encontradas';
  }

  @override
  String get usdbDownload => 'Baixar';

  @override
  String usdbDownloaded(String file) {
    return 'Salvo na pasta de entrada: $file';
  }

  @override
  String get usdbDownloadedMark => 'baixada';

  @override
  String get usdbHave => 'já baixada';

  @override
  String get usdbSameName => 'Mesmo nome nas suas músicas';

  @override
  String get usdbSameNameTip =>
      'Você já tem uma música com este artista e título, mas não dá para saber se é esta mesma versão do USDB. Se for outra, o download avisa que a pasta já existe.';

  @override
  String get usdbDemo =>
      'Modo de demonstração: um USDB de mentira, nada sai deste PC.';

  @override
  String get usdbLicenseTitle => 'Termo de licença do USDB';

  @override
  String get usdbLicenseText =>
      'Ao criar a conta, você aceita o termo de licença do USDB: o site guarda e confere os seus dados, e oferece só os arquivos .txt (nunca áudio nem vídeo). Leia o termo completo no site antes de aceitar.';

  @override
  String get usdbLicenseRead => 'Ler o termo no site';

  @override
  String get usdbAccept => 'Aceito';

  @override
  String usdbAcceptWait(String seconds) {
    return 'Aceito ($seconds)';
  }

  @override
  String get usdbEmail => 'E-mail';

  @override
  String get usdbRepeat => 'Repetir a senha';

  @override
  String get usdbPasswordsDiffer => 'As senhas não são iguais.';

  @override
  String get usdbCheckMail =>
      'Conta criada. Se o USDB mandar um e-mail, confirme e depois entre aqui.';

  @override
  String get usdbAccountCreated => 'Conta criada e conectada.';

  @override
  String get usdbSigningIn => 'Entrando no USDB...';

  @override
  String get usdbFillSearch => 'Preencha pelo menos um campo da busca.';

  @override
  String get errUsdbOff => 'A busca no USDB está desligada';

  @override
  String get errUsdbOffDo =>
      'Ela foi desligada no config.json (\"usdb\": \"enabled\").';

  @override
  String get errUsdbLogin => 'Usuário ou senha do USDB errados';

  @override
  String get errUsdbLoginDo =>
      'Confira o que digitou. A conta é a do site do USDB, não a do placar mundial.';

  @override
  String get errUsdbRegister => 'O USDB não aceitou o cadastro';

  @override
  String get errUsdbRegisterDo =>
      'O nome pode estar em uso ou o e-mail pode ser inválido. Tente outro nome, ou cadastre pelo site.';

  @override
  String get errUsdbSession => 'A sessão do USDB caiu';

  @override
  String get errUsdbSessionDo => 'Entre de novo na sua conta do USDB.';

  @override
  String get errUsdbSite => 'O site do USDB mudou';

  @override
  String get errUsdbSiteDo =>
      'O programa não entendeu a página do site e precisa de uma atualização. A página ficou guardada na pasta de dados (usdb-paginas).';

  @override
  String get errUsdbBusy => 'O USDB pediu para esperar';

  @override
  String get errUsdbBusyDo =>
      'Foram pedidos demais. Espere alguns minutos e tente de novo.';

  @override
  String get errUsdbOffline => 'Sem resposta do USDB';

  @override
  String errUsdbOfflineDo(String detail) {
    return 'Confira a internet ou tente mais tarde. ($detail)';
  }

  @override
  String get usdbPrepareNow => 'Preparar agora';

  @override
  String get usdbAutoPrepare => 'Preparar músicas novas automaticamente';

  @override
  String get usdbAutoPrepareHint =>
      'Vale para as baixadas do USDB e para os .txt postos na pasta \"Para baixar\": o programa baixa o áudio do YouTube, separa a voz e põe a música na lista, uma de cada vez. Música que falhou não é tentada de novo sozinha.';

  @override
  String get usdbSingReady => 'Pronta para cantar';

  @override
  String usdbSingReadyTell(String title) {
    return '$title está pronta para cantar, em Músicas.';
  }

  @override
  String get usdbQueueTitle => 'Fila de músicas novas';

  @override
  String get usdbQueueContinue => 'Continuar';

  @override
  String get usdbQueueShow => 'Mostrar a fila';

  @override
  String get usdbQueueHide => 'Recolher a fila';

  @override
  String usdbQueueReady(String ready, String total) {
    return '$ready de $total prontas';
  }

  @override
  String usdbQueueFailed(String count) {
    return '$count com problema';
  }

  @override
  String get usdbQueueClear => 'Limpar a lista';

  @override
  String get usdbQueuePaused => 'Fila parada.';

  @override
  String get usdbQueued => 'Na fila';

  @override
  String get usdbTxtDownloading => 'Baixando o .txt';

  @override
  String get usdbDownloadedOnly => 'Baixada (falta preparar)';

  @override
  String usdbQueueMore(String count) {
    return '+$count na fila';
  }

  @override
  String usdbSiteWait(String seconds) {
    return 'Aguardando o site ($seconds s)';
  }

  @override
  String autoManyTitle(String count) {
    return '$count músicas esperando na pasta de entrada';
  }

  @override
  String get autoManyText =>
      'Preparar todas agora leva um bom tempo (áudio do YouTube e separação da voz de cada uma). Se preferir, deixe para depois e use o botão Preparar quando quiser.';

  @override
  String get autoManyYes => 'Preparar todas';

  @override
  String get usdbWaitHint =>
      'O USDB pede essa espera antes de cada download. Ela pode ser reduzida enviando algumas músicas suas ao banco de dados do site:';

  @override
  String get prepDownloaded => 'Áudio baixado, aguardando a separação';

  @override
  String get youtubeParallel => 'Downloads do YouTube ao mesmo tempo';

  @override
  String get youtubeParallelHint =>
      'Enquanto a voz de uma música é separada (sempre uma por vez), os áudios das próximas já vão baixando.';

  @override
  String get addStep2Usdb =>
      'As músicas baixadas pelo \"Buscar no USDB\" já vão sozinhas para esta pasta.';

  @override
  String get addStep3AutoOn =>
      'Novas músicas são preparadas sozinhas. Para desligar, vá em Configurações > Músicas e separação.';

  @override
  String get addStep3AutoOff =>
      'O preparo automático está desligado. Para ligar, vá em Configurações > Músicas e separação.';

  @override
  String get usdbMoreOptions => 'Mais opções de busca';

  @override
  String get usdbFewerOptions => 'Menos opções';

  @override
  String get usdbEdition => 'Edição';

  @override
  String get usdbLanguage => 'Idioma';

  @override
  String get usdbGenre => 'Gênero';

  @override
  String get usdbYear => 'Ano';

  @override
  String get usdbCreator => 'Criador';

  @override
  String get usdbSortBy => 'Ordenar por';

  @override
  String get usdbOrderDefault => 'Padrão do site';

  @override
  String get usdbOrderDate => 'Data';

  @override
  String get usdbOrderGolden => 'Notas douradas';

  @override
  String get usdbOrderRating => 'Avaliação';

  @override
  String get usdbOrderViews => 'Visualizações';

  @override
  String get usdbOrderLastChange => 'Última alteração';

  @override
  String get usdbAscending => 'Crescente';

  @override
  String get usdbDescending => 'Decrescente';

  @override
  String get usdbPerPage => 'Por página';

  @override
  String get usdbOnlyGolden => 'Só com notas douradas';

  @override
  String get usdbOnlyChecked => 'Só músicas conferidas [SC]';

  @override
  String get usdbPrevPage => 'Anterior';

  @override
  String get usdbNextPage => 'Próxima';

  @override
  String usdbPage(String n) {
    return 'Página $n';
  }

  @override
  String get usdbSavedPassword =>
      'Senha guardada no Gerenciador de Credenciais do Windows.';

  @override
  String get usdbForgetSaved => 'Esquecer senha guardada';

  @override
  String get usdbSavedNoReveal =>
      'A senha guardada não é mostrada. Apague e digite para trocar.';

  @override
  String get keyHear => 'ouvir a sessão';

  @override
  String get shareAsk => 'Enviar esta sessão ao placar mundial?';

  @override
  String get shareDetail =>
      'A nota vai junto com a sua voz gravada e a curva do que você cantou. Quem tiver uma conta poderá ouvir. A música não é enviada. Sem a voz, a nota não vai. Fica no placar só a sua melhor sessão em cada música, e você pode tirá-la quando quiser, em Placar > Mundial; quem já ouviu pode ter ficado com uma cópia.';

  @override
  String get shareYes => 'Enviar nota e voz';

  @override
  String get shareWorking => 'Enviando a nota e a voz…';

  @override
  String get shareNotBest =>
      'Você já tem no placar mundial uma nota igual ou melhor nesta música';

  @override
  String shareBetter(Object points) {
    return 'Você já tem $points pontos nesta música no placar mundial. Só entra uma nota maior.';
  }

  @override
  String get shareFull =>
      'Acabou o espaço do placar mundial. A sessão fica na fila e tenta de novo depois.';

  @override
  String get hearThis => 'Ouvir esta sessão';

  @override
  String get hearNoLogin =>
      'Entre numa conta para usar isto (Configurações > Usuários)';

  @override
  String get hearGone => 'Quem cantou não deixa mais ouvir esta sessão';

  @override
  String get hearNone => 'Ninguém deixou ouvir uma sessão desta música ainda';

  @override
  String get hearWho => 'Ouvir quem?';

  @override
  String get hearLoading => 'Baixando a sessão…';

  @override
  String get hearScale => 'Criando esta escala nas suas músicas…';

  @override
  String get hearMissing => 'Você não tem esta música';

  @override
  String get hearMissingDownload =>
      'O programa pode baixá-la do USDB e do YouTube e separar a voz agora. A sessão abre sozinha no fim. Ou ouça já só a voz, com a curva.';

  @override
  String get hearMissingUnknown =>
      'Esta sessão não diz qual versão da música no USDB foi cantada, então o programa não pode baixá-la. Você pode ouvir só a voz, com a curva.';

  @override
  String get hearDownload => 'Baixar a música';

  @override
  String get hearOnlyVoice => 'Ouvir só a voz';

  @override
  String get fetchTitle => 'Preparando a música';

  @override
  String get fetchHint =>
      'A sessão abre sozinha quando a música ficar pronta. Se você fechar, ela continua sendo preparada e vai para Músicas.';

  @override
  String get fetchOther =>
      'A música que está neste computador não é a mesma versão que a pessoa cantou, ou está sem o áudio. Você pode ouvir só a voz.';

  @override
  String get fetchLogin => 'Entre no USDB para baixar a música';

  @override
  String get fetchLoginHint =>
      'A música é baixada com a sua conta do USDB. A senha fica guardada no cofre do Windows.';

  @override
  String get hearVoiceOnly => 'Só a voz: a música não está neste computador';

  @override
  String get keyWithdraw => 'tirar do placar mundial';

  @override
  String get withdrawThis => 'Tirar do placar mundial';

  @override
  String get withdrawAsk => 'Tirar esta sessão do placar mundial?';

  @override
  String get withdrawDetail =>
      'A nota, a voz e a curva saem do placar mundial. No computador em que foi cantada a sessão continua, e pode ser enviada de novo.';

  @override
  String get withdrawYes => 'Tirar';

  @override
  String get withdrawWorking => 'Tirando…';

  @override
  String get withdrawDone => 'A sessão saiu do placar mundial';

  @override
  String get uploadNoRecording =>
      'Sem gravação: a nota só vai ao placar mundial junto com a voz. Ligue \"Gravar minha voz\" antes de cantar';

  @override
  String get uploadNoCurve =>
      'Gravada antes da versão 0.20, sem a curva que vai com a voz: não dá para enviá-la';

  @override
  String get recordNeeded => 'Sem gravar, a nota não pode ir ao placar mundial';

  @override
  String get autoVoiceAskAll =>
      'Enviar sozinho as sessões de todas as contas, com a voz?';

  @override
  String get autoVoiceDetailAll =>
      'Vale para todas as contas deste computador, inclusive as que entrarem depois. Toda nota nova que vale recorde vai ao placar mundial junto com a voz gravada, sem perguntar de novo. Quem tiver uma conta poderá ouvir. Só ligue se todos que cantam aqui concordam. Você pode desligar em Configurações > Placar mundial e tirar uma sessão em Placar > Mundial.';

  @override
  String get autoVoiceYes => 'Autorizar';

  @override
  String get autoVoiceSettings => 'Ajustar o envio automático';

  @override
  String get withdrawWho => 'Tirar qual sessão?';

  @override
  String get withdrawNone =>
      'Você não tem sessão desta música no placar mundial';

  @override
  String get uvrInstall => 'Instalar o UVR';

  @override
  String get uvrInstallTitle => 'Instalar o Ultimate Vocal Remover 6';

  @override
  String get uvrInstallWhy =>
      'É um programa gratuito, à parte do Kara-o-que, que separa a voz da música e muda o tom.';

  @override
  String uvrCards(String cards) {
    return 'Placa de vídeo deste computador: $cards. A versão indicada já está marcada.';
  }

  @override
  String get uvrNoCard => 'não identificada';

  @override
  String get uvrPackStandard =>
      'NVIDIA GTX 900 até RTX 40, ou sem placa compatível (1,7 GB)';

  @override
  String get uvrPackRtx50 => 'NVIDIA RTX 50 (1,9 GB)';

  @override
  String get uvrPackAmd => 'AMD Radeon RX 7000 ou RX 9000 (3 GB)';

  @override
  String get uvrPackDirectMl =>
      'AMD Radeon RX 400 até RX 6000, ou Intel Arc (0,3 GB)';

  @override
  String get uvrDoubt =>
      'Na dúvida, use a primeira: sem placa compatível ela usa o processador, bem mais devagar. Depois de instalado, o UVR ocupa vários GB.';

  @override
  String get uvrStart => 'Baixar e instalar';

  @override
  String get uvrStop => 'Parar o download';

  @override
  String get uvrHide => 'Esconder';

  @override
  String get uvrDownloadingHint =>
      'Você pode esconder esta janela e continuar usando o programa. No fim, o instalador do UVR abre sozinho, mas nunca enquanto alguém canta.';

  @override
  String get uvrReady => 'Baixado. O instalador do UVR já vai abrir.';

  @override
  String get uvrOpening =>
      'Abrindo o instalador do UVR. A janela dele pode levar até um minuto para aparecer.';

  @override
  String get uvrInstalling => 'Siga a janela do instalador do UVR.';

  @override
  String get uvrInstallingShow => 'Clique aqui se ela não estiver à vista.';

  @override
  String get uvrShow => 'Mostrar o instalador';

  @override
  String get uvrDone => 'O Ultimate Vocal Remover 6 foi instalado.';

  @override
  String get uvrLine => 'Instalação do UVR';

  @override
  String get errUvrUnfinished => 'O UVR não foi instalado';

  @override
  String get errUvrUnfinishedDo =>
      'O instalador dele fechou antes do fim. O download ficou guardado: tente de novo.';

  @override
  String get uvrReminderWhat =>
      'Ele só é preciso para adicionar músicas e mudar o tom. O programa escolhe a versão certa para a sua placa de vídeo, baixa e abre o instalador.';

  @override
  String updateTitle(String version) {
    return 'Há uma versão nova: $version';
  }

  @override
  String updateWhat(String current, String size) {
    return 'Você tem a $current. A nova tem $size MB e entra no lugar dela: as suas músicas, notas, gravações e configurações ficam como estão. O Kara-o-que? fecha quando o instalador abrir.';
  }

  @override
  String get updateNews => 'O que mudou';

  @override
  String get updateLater => 'Agora não';

  @override
  String updateDownloadingHint(String version) {
    return 'No fim, o instalador abre e o Kara-o-que? fecha. Se você esconder esta janela, ele espera você clicar em “Versão $version” na barra lateral.';
  }

  @override
  String updateWait(String what) {
    return 'Baixada. O instalador abre quando terminar $what.';
  }

  @override
  String get updateWaitSongs => 'o preparo das músicas';

  @override
  String get updateWaitUvr => 'a instalação do UVR';

  @override
  String get updateOpening =>
      'Abrindo o instalador. O Kara-o-que? fecha quando ele aparecer.';

  @override
  String updateLine(String version) {
    return 'Versão $version';
  }

  @override
  String get updateAvailable => 'Disponível. Clique para instalar.';

  @override
  String get updateReady => 'Baixada. Clique para instalar.';

  @override
  String get updateFailed => 'Não foi instalada. Clique para tentar de novo.';

  @override
  String get errUpdateUnfinished => 'A versão nova não foi instalada';

  @override
  String get errUpdateUnfinishedDo =>
      'O instalador fechou antes do fim. O download ficou guardado: tente de novo.';

  @override
  String get sectionSing => 'Cantar';

  @override
  String get evolution => 'Evolução';

  @override
  String get keyEvolution => 'evolução';

  @override
  String get keyMeasure => 'medida';

  @override
  String get measurePoints => 'Nota';

  @override
  String get measureTuning => 'Afinação';

  @override
  String get measureSung => 'Notas cantadas';

  @override
  String get measurePointsHint =>
      'A nota de cada vez que você cantou, de 0 a 10.000. A linha mostra a tendência.';

  @override
  String get measureTuningHint =>
      'Distância típica entre a sua voz e a nota, em cents (100 = 1 semitom). Quanto mais alto no gráfico, mais perto da nota.';

  @override
  String get measureSungHint =>
      'Em quantas notas da música a sua voz foi ouvida, afinada ou não.';

  @override
  String get evolutionNow => 'Agora, ainda não salva';

  @override
  String get evolutionUnsaved => 'Salve a sessão para guardar a gravação.';

  @override
  String get evolutionCounts => 'Entra na linha da tendência';

  @override
  String get evolutionHear => 'Ouvir a gravação';

  @override
  String get evolutionEmpty => 'Nada para mostrar ainda';

  @override
  String get evolutionEmptyDo =>
      'Cante esta música e salve a sessão para começar o gráfico.';

  @override
  String get evolutionNoData =>
      'As sessões desta pessoa são antigas e não guardaram esta medida.';

  @override
  String get apartIncomplete => 'Fora da linha: a música não foi até o fim';

  @override
  String get apartChanged => 'Fora da linha: outro tom ou andamento';

  @override
  String get apartOffBoard =>
      'Fora da linha: teve pulos e ficou fora do placar';

  @override
  String get apartOldCount =>
      'Fora da linha: a nota era calculada de outro jeito';

  @override
  String get oddNoVoice => 'Fora da linha: quase não se ouviu voz';

  @override
  String get oddFarBelow => 'Fora da linha: muito abaixo das sessões vizinhas';

  @override
  String get scaleRest => 'Pausa para respirar';

  @override
  String get scaleRestHint =>
      'Entre uma repetição e outra. Escalas que só mudam nisso ficam no mesmo placar';

  @override
  String scaleRestTitle(String s) {
    return 'pausa $s';
  }

  @override
  String get soundMode => 'Modo de som';

  @override
  String get soundShared => 'Windows comum';

  @override
  String get soundExclusive => 'Windows exclusivo';

  @override
  String get soundSharedHint =>
      'O som passa pelo Windows junto com os outros programas. É o que mais atrasa a sua voz no fone';

  @override
  String get soundExclusiveHint =>
      'O indicado para ouvir a sua voz no fone com pouco atraso. Enquanto estiver em uso, os outros programas ficam sem som';

  @override
  String get soundAsioHint =>
      'Para placas com driver ASIO próprio. Com microfone e fone em placas diferentes, pode chiar depois de um tempo: nesse caso, use o exclusivo';

  @override
  String get soundRetry => 'Tentar de novo';

  @override
  String get soundFallback =>
      'O modo de som escolhido nas configurações não abriu; usei o Windows comum.';

  @override
  String get soundBlock => 'Tamanho do bloco';

  @override
  String get soundBlockHint =>
      'Menor atrasa menos. Se ouvir chiado ou estalos, aumente. Depois de trocar, calibre o áudio';

  @override
  String soundSamples(String n) {
    return '$n amostras';
  }

  @override
  String get asioDriver => 'Driver ASIO';

  @override
  String get asioPanel => 'Painel do driver';

  @override
  String get asioPanelHint =>
      'É nele que se escolhem o microfone e a saída usados ao cantar. Ligue só um de cada';

  @override
  String get asioPanelOpen => 'Abrir';

  @override
  String get asioPanelFailed =>
      'O driver não está carregado. Escolha o modo ASIO de novo e tente outra vez.';

  @override
  String get asioMissing => 'Nenhum driver ASIO instalado';

  @override
  String get asioMissingHint =>
      'O ASIO4ALL é gratuito e funciona com quase toda placa. Depois de instalar, esta tela o reconhece sozinha';

  @override
  String get asioDownload => 'Baixar o ASIO4ALL';

  @override
  String get outputPlaybackOnly =>
      'Só para ouvir gravações. Ao cantar, vale a saída escolhida no painel do driver';

  @override
  String get soundAsio => 'ASIO (avançado)';

  @override
  String get errSoundMode => 'O modo de som não abriu';

  @override
  String errSoundModeDo(String detail) {
    return 'Feche outros programas que usem o microfone ou a saída. Enquanto esta tela estiver aberta, tento de novo sozinho; ao cantar, uso o Windows comum. ($detail)';
  }
}
