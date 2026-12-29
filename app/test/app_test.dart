import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data' hide Int64List;

import 'package:country_flags/country_flags.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show Int64List;
import 'package:flutter_test/flutter_test.dart';
import 'package:kara_o_que/main.dart';
import 'package:kara_o_que/online.dart';
import 'package:kara_o_que/rows.dart';
import 'package:kara_o_que/screens/evolution.dart';
import 'package:kara_o_que/screens/momentum.dart';
import 'package:kara_o_que/screens/scores.dart';
import 'package:kara_o_que/screens/settings.dart';
import 'package:kara_o_que/screens/sing.dart';
import 'package:kara_o_que/screens/stage_painters.dart';
import 'package:kara_o_que/screens/update.dart';
import 'package:kara_o_que/src/rust/api.dart';
import 'package:kara_o_que/screens/create.dart';
import 'package:kara_o_que/src/rust/api/create.dart';
import 'package:kara_o_que/src/rust/api/exercise.dart';
import 'package:kara_o_que/src/rust/api/library.dart';
import 'package:kara_o_que/src/rust/api/online.dart';
import 'package:kara_o_que/src/rust/api/prepare.dart';
import 'package:kara_o_que/src/rust/api/recordings.dart';
import 'package:kara_o_que/src/rust/api/scores.dart';
import 'package:kara_o_que/src/rust/api/settings.dart';
import 'package:kara_o_que/src/rust/api/share.dart';
import 'package:kara_o_que/src/rust/api/stage.dart';
import 'package:kara_o_que/src/rust/api/update.dart';
import 'package:kara_o_que/src/rust/api/usdb.dart';
import 'package:kara_o_que/src/rust/api/usdb_queue.dart';
import 'package:kara_o_que/src/rust/frb_generated.dart';
import 'package:kara_o_que/texts.dart';
import 'package:kara_o_que/theme.dart';
import 'package:kara_o_que/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// O lado Rust, de mentira: uma música de duas frases.
class _Rust extends Fake implements RustLibApi {
  _Stage stage = _Stage();
  List<Singer> all = [
    const Singer(id: 1, name: 'Ana', sessions: 12, best: 8940, guest: false),
    const Singer(id: 2, name: 'Tio Zé', sessions: 0, guest: false),
  ];
  int opened = 0;

  /// O que foi pedido, na ordem.
  final asked = <String>[];
  final playback = _Playback();

  /// Como a sessão está no placar mundial, e a música da sessão aberta, se há.
  UploadStatus upload = UploadStatus.ready;
  UploadStatus afterSend = UploadStatus.pending;

  /// A nota da sessão que se compara com a do placar mundial; `null` = sem conta.
  int? target;

  @override
  Future<List<ShareTarget>> crateApiOnlineShareTargets({
    required Int64List sessions,
  }) async => [
    if (target case final points?)
      for (final id in sessions)
        ShareTarget(
          session: id.toInt(),
          account: 'u-1',
          username: 'Ana',
          songHash: 'h-a',
          points: points,
        ),
  ];
  bool auto = false;
  String? songOfHash = 'a';
  BigInt revision = BigInt.zero;
  List<String> microphones = ['Microfone USB'];
  VoiceSettings voice = const VoiceSettings(
    enabled: false,
    gain: 3,
    reverb: 20,
    room: Room.stage,
    compression: 40,
    low: 0,
    mid: 0,
    high: 0,
    lowCut: true,
  );
  List<RecordingCard> recordings = [
    _recording('1.json', 'Ana', 'Luz de Neon'),
    _recording('2.json', 'Tio Zé', 'Mar de Setembro'),
    _recording('3.json', 'Ana', 'Canção do Céu', problem: Problem.musicMissing),
  ];

  /// O preparo de músicas: `null` = nada preparado ainda.
  PrepStatus? prep;
  bool hasUvr = true;

  /// O instalador do UVR, e a versão pedida.
  UvrSetupStatus? uvrSetup;

  @override
  UvrSetupStatus? crateApiPrepareUvrSetupStatus() => uvrSetup;

  @override
  Future<UvrOffer> crateApiPrepareUvrOffer() async => const UvrOffer(
    cards: ['NVIDIA GeForce RTX 5070'],
    suggested: UvrPackage.rtx50,
  );

  @override
  Future<void> crateApiPrepareStartUvrSetup({
    required UvrPackage package,
    required bool english,
  }) async {
    asked.add('baixar UVR ${package.name}');
    uvrSetup = const UvrSetupStatus(
      state: UvrSetupState.downloading,
      done: .4,
      secondsLeft: 300,
    );
  }

  @override
  void crateApiPrepareOpenUvrSetup() {
    asked.add('abrir UVR');
    uvrSetup = const UvrSetupStatus(state: UvrSetupState.opening, done: 1);
  }

  @override
  bool crateApiPrepareShowUvrSetup() {
    asked.add('mostrar UVR');
    return true;
  }

  @override
  void crateApiPrepareCancelUvrSetup() {
    asked.add('parar UVR');
    uvrSetup = null;
  }

  /// A versão nova que o GitHub tem, e o download dela.
  NewVersion? newVersion;
  UvrSetupStatus? update;

  @override
  Future<NewVersion?> crateApiUpdateCheckUpdate() async => newVersion;

  @override
  Future<void> crateApiUpdateUpdateTold({required String version}) async =>
      asked.add('avisou $version');

  @override
  Future<void> crateApiUpdateStartUpdate() async {
    asked.add('baixar versão');
    update = const UvrSetupStatus(state: UvrSetupState.downloading, done: .4);
  }

  @override
  UvrSetupStatus? crateApiUpdateUpdateStatus() => update;

  @override
  void crateApiUpdateOpenUpdate() {
    asked.add('abrir versão');
    update = const UvrSetupStatus(state: UvrSetupState.opening, done: 1);
  }

  @override
  void crateApiUpdateCancelUpdate() {
    asked.add('parar versão');
    update = null;
  }

  @override
  PrepStatus? crateApiPreparePrepStatus() => prep;

  @override
  bool crateApiCreateCreating() => false;

  @override
  List<CreateRow> crateApiCreateCreateStatus() => creating;

  List<CreateRow> creating = const [];

  /// A pasta da primeira música, se foi criada aqui.
  String? created;

  @override
  Future<CreateHome> crateApiCreateCreateHome() async => CreateHome(
    uvr: true,
    englishBytes: BigInt.zero,
    portugueseBytes: BigInt.zero,
    orderBytes: BigInt.zero,
    songs: const [
      CreateCard(
        dir: 'feita',
        title: 'Lua cheia',
        artist: 'Banda',
        stage: CreateStage.ready,
        outdated: false,
        corrected: false,
      ),
      CreateCard(
        dir: 'metade',
        title: 'Mar azul',
        artist: 'Banda',
        stage: CreateStage.lyrics,
        outdated: false,
        corrected: false,
      ),
    ],
    changedCriteria: 0,
    noticeSeen: true,
  );

  @override
  Future<CreateSong> crateApiCreateCreatedSong({required String dir}) {
    asked.add('criada $dir');
    throw const AppError(problem: Problem.noNotes, detail: '');
  }

  @override
  Future<String?> crateApiCreateEditorOptions() async => null;

  @override
  Future<Editor> crateApiCreateEditorOpenTxt({
    required String txt,
    required String mark,
  }) {
    asked.add('editar de fora $txt');
    throw const AppError(problem: Problem.noNotes, detail: '');
  }

  @override
  Future<Editor> crateApiCreateEditorOpen({required String dir}) {
    asked.add('editar $dir');
    throw const AppError(problem: Problem.noNotes, detail: '');
  }

  @override
  Future<Inbox> crateApiPrepareInbox({required bool english}) async => Inbox(
    folder: r'C:\Músicas\Para baixar',
    songs: const [
      InboxSong(txt: 'a.txt', artist: 'Banda', title: 'Nova', issue: null),
      InboxSong(
        txt: 'b.txt',
        artist: 'Outra',
        title: 'Sem link',
        issue: InboxIssue.noVideo,
      ),
    ],
    uvr: hasUvr ? r'C:\UVR' : null,
    toolsMissing: true,
    modelMissing: false,
    noticeSeen: false,
  );

  @override
  Future<void> crateApiPrepareAcceptNotice() async => asked.add('aviso lido');

  @override
  Future<int> crateApiPreparePrepareSongs({required bool english}) async {
    asked.add('preparar');
    prep = const PrepStatus(
      rows: [
        PrepRow(
          txt: 'a.txt',
          artist: 'Banda',
          title: 'Nova',
          state: PrepState.working,
          step: PrepStep.separating,
          done: .5,
          secondsLeft: 130,
        ),
      ],
      step: PrepStep.separating,
      done: .5,
      secondsLeft: 130,
      running: true,
    );
    return 1;
  }

  @override
  void crateApiPrepareStopPreparing() => asked.add('parar');

  @override
  Future<void> crateApiPrepareOpenSite({required Site which}) async =>
      asked.add('site $which');

  String? usdbUser;
  String? usdbSaved;
  List<UsdbSong>? usdbHits;

  /// "Preparar músicas novas automaticamente" e a fila do USDB.
  bool usdbAuto = false;
  final usdbItems = <UsdbItem>[];
  bool usdbPaused = false;
  int usdbNewCount = 0;
  final scans = <bool>[];

  @override
  Future<bool> crateApiUsdbQueueUsdbEnqueue({
    required UsdbSong song,
    required bool english,
    required bool prepare,
  }) async {
    asked.add('usdb fila ${song.id}${prepare ? ' para ouvir' : ''}');
    if (prepare) {
      usdbItems
        ..clear()
        ..addAll(fetching);
      return fetching.isNotEmpty;
    }
    usdbItems.add(
      UsdbItem(
        id: song.id,
        artist: song.artist,
        title: song.title,
        file: '${song.artist} - ${song.title}.txt',
        state: usdbAuto ? UsdbItemState.waitingPrep : UsdbItemState.downloaded,
      ),
    );
    return true;
  }

  /// A fila depois de pedir a música de uma sessão; vazia = já está no PC.
  List<UsdbItem> fetching = const [];

  @override
  UsdbQueue crateApiUsdbQueueUsdbQueue() =>
      UsdbQueue(items: List.of(usdbItems), paused: usdbPaused);

  @override
  void crateApiUsdbQueueUsdbQueuePause() {
    asked.add('fila parar');
    usdbPaused = true;
  }

  @override
  Future<void> crateApiUsdbQueueUsdbQueueResume({
    required bool english,
  }) async => usdbPaused = false;

  @override
  void crateApiUsdbQueueUsdbQueueClear() => usdbItems.clear();

  @override
  Future<int> crateApiUsdbQueueUsdbQueueNewCount({
    required bool english,
  }) async => usdbNewCount;

  @override
  Future<void> crateApiUsdbQueueUsdbQueueScan({
    required bool english,
    required bool take,
  }) async => scans.add(take);

  @override
  Future<UsdbState> crateApiUsdbUsdbState() async =>
      UsdbState(mode: UsdbMode.online, user: usdbUser, savedUser: usdbSaved);

  @override
  Future<bool> crateApiUsdbUsdbLoginSaved() async {
    asked.add('usdb entrar guardada');
    usdbUser = usdbSaved;
    return usdbSaved != null;
  }

  @override
  Future<void> crateApiUsdbUsdbLogin({
    required String user,
    required String password,
    required bool remember,
  }) async {
    if (password == 'errada') {
      throw const AppError(problem: Problem.usdbLoginInvalid);
    }
    asked.add('usdb entrar $user lembrar=$remember');
    usdbUser = user;
    usdbSaved = remember ? user : null;
  }

  @override
  Future<void> crateApiUsdbUsdbLogout({required bool forget}) async {
    asked.add('usdb sair esquecer=$forget');
    usdbUser = null;
    if (forget) usdbSaved = null;
  }

  @override
  Future<List<UsdbSong>> crateApiUsdbUsdbSearch({
    required UsdbQuery query,
  }) async {
    asked.add(
      'usdb buscar ${query.artist}|${query.title}'
      '${query.genre.isEmpty ? '' : '|gênero ${query.genre}'}'
      '${query.order == null ? '' : '|${query.order!.name}'}'
      '${query.golden ? '|douradas' : ''}|p${query.page}',
    );
    if (usdbHits case final hits?) return hits;
    return const [
      UsdbSong(
        id: 9001,
        artist: 'Banda',
        title: 'Canção Um',
        extra: ['PT'],
        have: UsdbHave.no,
      ),
      UsdbSong(
        id: 9002,
        artist: 'Banda',
        title: 'Canção Dois',
        extra: [],
        have: UsdbHave.sameName,
      ),
      UsdbSong(
        id: 9003,
        artist: 'Banda',
        title: 'Canção Três',
        extra: [],
        have: UsdbHave.yes,
      ),
    ];
  }

  @override
  Future<String> crateApiUsdbUsdbDownload({
    required int id,
    required bool english,
  }) async {
    asked.add('usdb baixar $id');
    return 'Banda - Canção Um.txt';
  }

  @override
  BigInt crateApiSettingsDevicesRevision() => revision;

  @override
  Future<Devices> crateApiSettingsDevices() async =>
      Devices(microphones: microphones, outputs: ['Alto-falantes']);

  @override
  String crateApiAppCoreVersion() => '0.0.0';

  bool uvrReminder = false;

  @override
  List<String> crateApiSettingsCookieBrowsers() => [
    'firefox',
    'chrome',
    'edge',
  ];

  @override
  Future<String?> crateApiSettingsPickCookiesFile({
    required String title,
    String? from,
  }) async => r'D:\teste\cookies.txt';

  @override
  Future<String?> crateApiSettingsPickAudioFile({
    required String title,
    String? from,
  }) async => r'D:\teste\voz.wav';

  @override
  Future<Startup> crateApiSettingsStartup() async =>
      Startup(fullScreen: false, uvrReminder: uvrReminder);

  @override
  Future<void> crateApiSettingsForgetUvrReminder() async {
    asked.add('esquecer o UVR');
    uvrReminder = false;
  }

  @override
  Future<void> crateApiSettingsSetFullScreen({required bool on_}) async =>
      asked.add('tela cheia $on_');

  @override
  Future<UploadStatus> crateApiOnlineSendSession({required int session}) async {
    asked.add('envia $session');
    return upload = afterSend;
  }

  @override
  Future<int?> crateApiOnlineLinkedSinger({required String account}) async => 1;

  @override
  Future<List<String>> crateApiOnlineLocalUsernames() async => ['ana_canta'];

  @override
  Future<List<String>> crateApiOnlineLinkedAccounts() async => [
    for (final s in all) ?s.account,
  ];

  @override
  Future<List<SavedLogin>> crateApiOnlineSavedLogins() async => const [];

  @override
  Future<void> crateApiOnlineSaveToken({
    required String account,
    String? token,
  }) async => asked.add('token $account ${token != null}');

  @override
  Future<int> crateApiOnlinePendingCount({required String account}) async => 0;

  @override
  Future<UploadStatus> crateApiOnlineUploadStatus({
    required int session,
  }) async => upload;

  SoundMode sound = SoundMode.shared;
  List<String> drivers = [];

  @override
  Future<void> crateApiSettingsSetSoundMode({required SoundMode which}) async =>
      sound = which;

  @override
  Future<List<String>> crateApiSettingsAsioDrivers() async => drivers;

  @override
  Future<bool> crateApiSettingsAsioPanel() async {
    asked.add('painel');
    return true;
  }

  @override
  Future<SettingsView> crateApiSettingsSettings() async => SettingsView(
    usdbAutoPrepare: usdbAuto,
    gateDb: -50,
    delayMs: 67,
    calibratedAt: '2026-12-17T21:30:00',
    maxMb: 2000,
    singMusic: 1,
    singVocal: 0,
    playbackVoice: 1,
    playbackMusic: 1,
    playbackVocal: 0,
    anyOctave: true,
    record: false,
    sameVolume: true,
    fullScreen: false,
    showOriginal: true,
    showMomentum: true,
    gaugeScale: 1,
    difficulty: Difficulty.easy,
    greenHits: true,
    curveGap: 0,
    monitor: false,
    monitorDb: 0,
    youtubeParallel: 5,
    soundMode: sound,
    soundBlock: sound == SoundMode.shared ? 0 : 128,
    soundBlocks: sound == SoundMode.shared
        ? Float64List(0)
        : Float64List.fromList([64, 128]),
    asioDrivers: drivers,
    microphone: 'desligado',
    exportFolder: r'C:\Exportadas',
    recordingsFolder: r'C:\Gravações',
    usedMb: 1234,
    songFolders: const [r'C:\Músicas'],
    version: '0.0.0',
  );

  @override
  Future<void> crateApiSettingsSetNumber({
    required Number which,
    required double value,
  }) async => asked.add('${which.name} $value');

  @override
  Future<void> crateApiSettingsSetDifficulty({
    required Difficulty which,
  }) async => asked.add('dificuldade ${which.name}');

  @override
  Future<void> crateApiSettingsSetSwitch({
    required Toggle which,
    required bool on_,
  }) async => asked.add('${which.name} $on_');

  @override
  Future<void> crateApiSettingsSetChoice({
    required Choice which,
    String? value,
  }) async => asked.add('${which.name} $value');

  @override
  Future<void> crateApiSettingsRemoveSinger({required int id}) async {
    asked.add('tira $id');
    all = [
      for (final s in all)
        if (s.id != id) s,
    ];
  }

  @override
  Future<MicTest> crateApiSettingsMicTestOpen() async => soundOpens
      ? _Mic()
      : throw const AppError(problem: Problem.soundMode, detail: 'ocupado');

  bool soundOpens = true;

  @override
  Future<VoiceSettings> crateApiRecordingsVoiceSettings() async => voice;

  @override
  Future<void> crateApiRecordingsSaveVoiceSettings({
    required VoiceSettings settings,
  }) async => voice = settings;

  @override
  Future<List<RecordingCard>> crateApiRecordingsListRecordings() async =>
      recordings;

  @override
  Future<void> crateApiRecordingsDeleteRecording({required String json}) async {
    recordings = [
      for (final r in recordings)
        if (r.json != json) r,
    ];
  }

  @override
  Future<Playback> crateApiRecordingsPlaybackOpen({
    required String json,
  }) async {
    asked.add('ouve $json');
    return playback;
  }

  @override
  Future<Playback> crateApiRecordingsPlaybackOpenLost({
    required String json,
    String? txt,
  }) async {
    asked.add('ouve $json com $txt');
    return playback..voiceOnly = txt == null;
  }

  /// Por gravação: a música que não está mais no lugar.
  final lost = <String, LostSong>{};

  @override
  Future<LostSong?> crateApiRecordingsLostSong({required String json}) async =>
      lost[json];

  @override
  Future<Playback> crateApiRecordingsPlaybackOpenShared({
    required SharedSession shared,
    String? txt,
  }) async {
    asked.add('ouve ${shared.username} $txt');
    return playback..voiceOnly = txt == null;
  }

  @override
  Future<String?> crateApiShareSongWithHash({
    required String hash,
    int? restMs,
  }) async => songOfHash;

  /// "Não perguntar de novo", por conta.
  final kept = <String, Sharing>{};

  @override
  Future<Sharing> crateApiOnlineSharing({required String account}) async =>
      kept[account] ?? const Sharing(voice: false);

  @override
  Future<void> crateApiOnlineSetSharing({
    required String account,
    required Sharing answer,
  }) async => kept[account] = answer;

  /// O `.txt` a compartilhar, se a música foi criada aqui.
  String? made;

  @override
  Future<String?> crateApiShareTxtToShare({required String hash}) async => made;

  @override
  Future<String> crateApiShareReceiveTxt({
    required String txt,
    required String hash,
    required bool english,
  }) async {
    asked.add('recebe $txt $hash');
    return 'a.txt';
  }

  @override
  Future<bool> crateApiSharePrepareReceived({
    required String file,
    required bool english,
  }) async {
    asked.add('prepara $file');
    return true;
  }

  @override
  Future<bool> crateApiOnlineAutoVoice() async => auto;

  @override
  Future<void> crateApiOnlineSetAutoVoice({required bool on_}) async =>
      auto = on_;

  @override
  double? crateApiRecordingsBusyProgress() => .4;

  @override
  void crateApiRecordingsCancelBusy() => asked.add('cancela');

  @override
  Future<List<SessionCard>> crateApiScoresListSessions() async => [
    _session('Ana', 8940, recording: '1.json', upload: upload),
    _session(null, 2100, id: 2, completed: false),
    _session('Ana', 6019, id: 3, jumped: true),
  ];

  @override
  Future<List<TopPlace>> crateApiScoresSongTop({required String txt}) async =>
      const [
        TopPlace(
          singer: 'Ana',
          points: 8940,
          tone: 2,
          lastAt: '2026-12-17T21:30:00',
        ),
      ];

  @override
  Future<Singers> crateApiLibrarySingers() async =>
      Singers(all: all, last: all.firstOrNull?.id);

  /// O convidado: como no Rust, criado na primeira vez e com o nome do idioma.
  @override
  Future<int> crateApiLibraryGuestSinger({required String name}) async {
    all = [
      for (final s in all)
        if (!s.guest) s,
      Singer(id: 9, name: name, sessions: 0, guest: true),
    ];
    return 9;
  }

  @override
  Future<int> crateApiLibraryAddSinger({required String name}) async {
    all = [...all, Singer(id: 3, name: name, sessions: 0, guest: false)];
    return 3;
  }

  @override
  Future<Library> crateApiLibraryListSongs() async => Library(
    folders: ['pasta'],
    songs: [
      _song(
        'a',
        'Luz de Neon',
        Situation.ready,
        record: 8940,
        created: created,
      ),
      _song('b', 'Mar de Setembro', Situation.noAudio),
      _song('c', 'Canção do Céu', Situation.noSplit),
      for (final t in scales) _song(t, t, Situation.exercise),
      for (final t in dropped) _song(t, t, Situation.ready),
    ],
  );

  /// Postas na pasta com o programa aberto.
  final dropped = <String>[];

  /// Escalas de treino criadas (o título é também o `.txt`).
  final scales = <String>[];

  @override
  ScaleLimits crateApiExerciseScaleLimits() => const ScaleLimits(
    noteMs: (100, 4000),
    gapMs: (0, 2000),
    restMs: (500, 5000),
    repeats: (1, 20),
    octave: (1, 6),
    stepMs: 25,
  );

  /// A pausa da escala da sessão ouvida, se não é a padrão.
  int? heardRest;

  @override
  Future<int?> crateApiShareSharedRest({required int score}) async => heardRest;

  /// As sessões da música, para a evolução.
  List<ProgressPoint> progress = [
    for (final (i, points) in [4200, 4900, 9900, 5600, 6400, 7350].indexed)
      _point(i + 1, points, apart: i == 2 ? Apart.oldCount : null),
    _point(7, 8100, singer: 2),
  ];

  @override
  Future<List<ProgressPoint>> crateApiScoresSongProgress({
    required String txt,
  }) async {
    asked.add('evolução $txt');
    return progress;
  }

  /// A sessão ouvida é de uma escala.
  bool heardScale = false;

  @override
  ScaleRequest? crateApiExerciseScaleOfChart({
    required String chart,
    int? restMs,
  }) => heardScale
      ? ScaleRequest(
          kind: ScaleKind.major,
          tonic: 0,
          octave: 3,
          octaves: 1,
          direction: ScaleDirection.upDown,
          noteMs: 800,
          gapMs: 200,
          restMs: restMs ?? 1500,
          repeats: 3,
          sound: ScaleSound.piano,
        )
      : null;

  @override
  Future<ScaleRequest> crateApiExerciseLastScale() async => const ScaleRequest(
    kind: ScaleKind.major,
    tonic: 0,
    octave: 3,
    octaves: 1,
    direction: ScaleDirection.upDown,
    noteMs: 800,
    gapMs: 200,
    restMs: 1500,
    repeats: 3,
    sound: ScaleSound.piano,
  );

  @override
  ScalePreview crateApiExerciseScalePreview({required ScaleRequest request}) {
    final steps = request.kind == ScaleKind.major
        ? [0, 2, 4, 5, 7, 9, 11, 12]
        : [0, 2, 3, 5, 7, 8, 10, 12];
    final root = (request.octave - 4) * 12 + request.tonic;
    return ScalePreview(
      pitches: Int32List.fromList([for (final s in steps) root + s]),
      seconds: 12.5,
    );
  }

  @override
  Future<ScaleCreated> crateApiExerciseCreateScale({
    required ScaleRequest request,
    required String folder,
    required String title,
    required String artist,
    required List<String> noteNames,
    required bool remember,
  }) async {
    if (!remember) asked.add('sem lembrar');
    asked.add('escala $folder | $title | ${noteNames.length}');
    final existed = scales.contains(title);
    if (!existed) scales.add(title);
    return ScaleCreated(txt: title, existed: existed);
  }

  @override
  String crateApiLibraryFold({required String text}) => text.toLowerCase();

  @override
  Future<Stage> crateApiStageStageOpen({
    required String txt,
    int? singer,
  }) async {
    opened++;
    return stage..canChangeTone = hasUvr;
  }
}

ProgressPoint _point(int id, int points, {int singer = 1, Apart? apart}) =>
    ProgressPoint(
      session: id,
      singer: singer,
      singerName: singer == 1 ? 'Ana' : 'Tio Zé',
      startedAt: '2026-12-${10 + id ~/ 2}T21:30:00',
      points: points,
      distance: id == 1 ? null : 80 - points / 200,
      sung: id == 1 ? null : .9,
      apart: apart,
      recording: id == 2 ? null : '$id.json',
      recordingDeleted: id == 2,
    );

RecordingCard _recording(
  String json,
  String? singer,
  String title, {
  Problem? problem,
}) => RecordingCard(
  json: json,
  artist: 'Banda Aurora',
  title: title,
  singer: singer,
  startedAt: '2026-12-17T21:30:00',
  points: 8940,
  tone: -2,
  speed: 100,
  sungSeconds: 200,
  megabytes: 12,
  problem: problem,
);

SessionCard _session(
  String? singer,
  int points, {
  int id = 1,
  String? recording,
  bool completed = true,
  bool jumped = false,
  UploadStatus upload = UploadStatus.notEligible,
}) => SessionCard(
  id: id,
  upload: upload,
  singer: singer,
  artist: 'Banda Aurora',
  title: 'Luz de Neon',
  startedAt: '2026-12-17T21:30:00',
  points: points,
  tone: 0,
  speed: 100,
  completed: completed,
  ranked: true,
  practice: false,
  jumped: jumped,
  oldCount: false,
  recording: recording,
  recordingDeleted: false,
);

/// Voz original meio semitom acima das notas, de 2 a 14 s.
final _original = OriginalVoice(
  hopS: .01,
  pitch: Float32List.fromList([
    for (var i = 0; i < 1400; i++) i < 200 || i % 100 > 80 ? double.nan : 3.5,
  ]),
  levelDb: Float32List.fromList([for (var i = 0; i < 1400; i++) -20]),
  cmin: Float32List.fromList([for (var i = 0; i < 1400; i++) .05]),
  gateDb: -52,
  threshold: .15,
  coverage: .63,
);

/// O que as Configurações pediram ao `MicTest.listen`: "ligado efeitos".
final _listens = <String>[];

class _Mic extends Fake implements MicTest {
  @override
  double levelDb() => -30;
  @override
  bool lost() => false;
  @override
  Future<void> listen({required bool on_, required bool effects}) async =>
      _listens.add('$on_ $effects');
  @override
  Future<Calibration> calibrate() async =>
      const Calibration(ms: 69.4, heard: 10, played: 10, steady: true);
  @override
  Future<void> close() async {}
  @override
  void dispose() {}
}

class _Playback extends Fake implements Playback {
  final done = <String>[];
  final _stage = _Stage();
  bool voiceOnly = false;

  @override
  Future<PlaybackView> view() async => PlaybackView(
    song: await _stage.view(),
    singer: 'Ana',
    startedAt: '2026-12-17T21:30:00',
    points: 8940,
    voice: const VoiceSettings(
      enabled: false,
      gain: 3,
      reverb: 20,
      room: Room.stage,
      compression: 40,
      low: 0,
      mid: 0,
      high: 0,
      lowCut: true,
    ),
    songGain: 0,
    voiceVolume: 1,
    musicChanged: false,
    voiceOnly: voiceOnly,
  );

  @override
  Future<void> analyze() async {}
  @override
  Future<OriginalVoice?> original() async => _original;
  @override
  Frame frame({required double before, required double after}) =>
      _stage.frame(before: before, after: after);
  @override
  void play() => _stage.playing = true;
  @override
  void pause() => _stage.playing = false;
  @override
  void seek({required double t}) => _stage.t = t;
  @override
  void setVoice({required VoiceSettings settings, required int songGain}) =>
      done.add('${settings.enabled} ${settings.gain} $songGain');
  @override
  Future<void> saveSongGain({required int songGain}) async =>
      done.add('guarda o ganho');
  @override
  void setVolumes({
    required double voice,
    required double music,
    required double vocal,
  }) => done.add('$voice $music $vocal');
  @override
  Future<String> export_({
    required bool withMusic,
    required bool mp3,
    required String suffix,
  }) async {
    done.add('$withMusic $mp3 $suffix');
    return 'pasta/arquivo.wav';
  }

  /// O vídeo que está sendo exportado.
  _Video? video;

  bool noVideoTool = false;

  @override
  Future<VideoExport> exportVideo({
    required int width,
    required int height,
    required int fps,
    required String suffix,
  }) async {
    done.add('vídeo $width $height $fps $suffix');
    if (noVideoTool) {
      throw const AppError(problem: Problem.videoToolMissing);
    }
    return video = _Video(width * height * 4);
  }

  @override
  Frame videoScene({
    required double t,
    required double before,
    required double after,
  }) {
    _stage.t = t;
    return _stage.frame(before: before, after: after);
  }

  @override
  Future<void> close() async => done.add('close');
  @override
  void dispose() {}
}

class _Video extends Fake implements VideoExport {
  _Video(this.bytes);

  final int bytes;
  final images = <List<int>>[];
  bool cancelled = false;

  @override
  int frames() => 6;
  @override
  Future<void> add({required List<int> rgba}) async {
    expect(rgba.length, bytes);
    images.add(rgba);
  }

  @override
  Future<String> finish() async => 'pasta/arquivo.mp4';
  @override
  Future<void> cancel() async => cancelled = true;
  @override
  void dispose() {}
}

/// Imagens para olhar: KOQ_SEE=pasta.
Future<void> _see(String name) async {
  final folder = Platform.environment['KOQ_SEE'];
  if (folder == null) return;
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile(Uri.file('$folder/$name.png', windows: true)),
  );
}

SongCard _song(
  String txt,
  String title,
  Situation s, {
  int? record,
  String? created,
}) => SongCard(
  txt: txt,
  artist: 'Banda Aurora',
  title: title,
  seconds: 222,
  situation: s,
  duet: false,
  sung: record != null,
  record: record,
  recordBy: record == null ? null : 'Ana',
  titleKey: title.toLowerCase(),
  artistKey: 'banda aurora',
  lyricsKey: 'o mar chegou\nquando a luz',
  lyrics: 'O mar chegou\nQuando a luz',
  hash: 'h-$txt',
  created: created,
);

class _Stage extends Fake implements Stage {
  final done = <String>[];
  double t = 0;

  /// Falso = sem o UVR.
  bool canChangeTone = true;
  bool playing = false;
  bool ended = false;
  int jumps = 0;
  bool lost = false;
  int rememberedTone = 0;

  /// Andamento carregado (% do original).
  int speed = 100;
  int loadedTone = 0;
  bool monitor = false;

  @override
  Future<bool> toneReady({required int tone, required int speed}) async =>
      tone == 0 && speed == 100;
  @override
  Future<void> setTone({required int tone, required int speed}) async {
    this.speed = speed;
    loadedTone = tone;
    done.add(speed == 100 ? 'tone $tone' : 'tone $tone speed $speed');
  }

  /// Quem foi escolhido logo antes de cantar.
  int? singer;

  @override
  Future<void> setSinger({int? singer}) async {
    this.singer = singer;
    done.add('singer');
  }

  @override
  Future<void> reconnect() async {
    done.add('reconnect');
    lost = false;
  }

  @override
  Future<SongView> view() async => SongView(
    guest: false,
    artist: 'Banda Aurora',
    title: 'Luz de Neon',
    seconds: 20,
    bpm: 112,
    notes: [
      for (var i = 0; i < 8; i++)
        NoteView(
          start: 2.0 + i + (i > 3 ? 4 : 0),
          end: 2.8 + i + (i > 3 ? 4 : 0),
          pitch: i,
          kind: i == 2 ? NoteKind.golden : NoteKind.normal,
          text: ['Quan', 'do ', 'a ', 'luz', 'a ', 'ci', 'da', 'de'][i],
        ),
    ],
    lines: const [LineView(first: 0, end: 4), LineView(first: 4, end: 8)],
    low: 0,
    high: 7,
    golden: 1,
    tone: rememberedTone,
    speed: speed,
    canChangeTone: canChangeTone,
    wave: Float32List.fromList([.2, .8, 1, .4]),
    voiceWave: Float32List.fromList([0, .5, .3, 0]),
    showOriginal: true,
    showMomentum: showMomentum,
    gaugeScale: gaugeScale,
    difficulty: difficulty,
    momentumSteps: Uint32List.fromList([4, 10, 16]),
    coverSteps: Float64List.fromList([.3, .45, .6]),
    exercise: false,
    greenHits: true,
    curveGap: 0,
    monitor: monitor,
    monitorDb: 0,
    voiceFile: null,
    gateDb: -50,
    threshold: .15,
    tolerance: .5,
    window: 2048,
    analyses: 60,
    minHz: 70,
    maxHz: 1100,
    anyOctave: true,
    hasVocal: true,
    musicVolume: 1,
    vocalVolume: 0,
    record: false,
    best: 8940,
    microphone: 'Microfone',
    output: 'Fone',
    fallback: false,
    soundFallback: false,
    recordingsToDelete: 2,
    recordingsMaxMb: 2000,
  );

  @override
  Frame frame({required double before, required double after}) => Frame(
    t: t,
    playing: playing,
    ended: ended,
    sungAll: t > 14,
    lost: lost,
    recording: false,
    recordFailed: false,
    points: 4380,
    golden: 1,
    momentum: momentum,
    cover: cover,
    jumps: jumps,
    levelDb: -25,
    clipping: false,
    cmin: .08,
    hz: 220,
    curveT: demoT ?? Float32List.fromList([2, 2.1, 2.2]),
    curvePitch: demoPitch ?? Float32List.fromList([0, .2, double.nan]),
    hits: demoHits ?? Float32List.fromList([0, 2, 2.2]),
    line: t > 5.8 ? 0 : null,
    linePoints: 240,
    linePrecision: .8,
    lines: Float32List.fromList([.9, double.nan]),
  );

  /// Embalo de agora, e o medidor ligado em Configurações.
  int momentum = 0;
  double cover = double.nan;
  bool showMomentum = true;
  double gaugeScale = 1;
  Difficulty difficulty = Difficulty.hard;

  /// Como nas imagens do README: voz cantada e mostradores acesos.
  void showOff() {
    difficulty = Difficulty.easy;
    momentum = 18;
    cover = .63;
    t = 5.45;
    // Uma voz de mentira: segue as notas com vibrato, chega atrasada e desliza entre elas.
    final ts = <double>[], ps = <double>[];
    const notes = [(2.0, 2.8, 0), (3.0, 3.8, 1), (4.0, 4.8, 2), (5.0, 5.8, 3)];
    for (var t = 1.95; t < 5.45; t += 1 / 60) {
      final i = notes.lastIndexWhere((n) => n.$1 - .12 <= t);
      if (i < 0) continue;
      final (start, end, pitch) = notes[i];
      if (t > end + .06) {
        ts.add(t);
        ps.add(double.nan);
        continue;
      }
      final attack = ((t - start + .12) / .18).clamp(0.0, 1.0);
      final from = i == 0 ? pitch - .8 : notes[i - 1].$3.toDouble();
      final vibrato = .22 * math.sin(2 * math.pi * 5.3 * t) * attack;
      ts.add(t);
      ps.add(from + (pitch - from) * attack + vibrato + .08);
    }
    demoT = Float32List.fromList(ts);
    demoPitch = Float32List.fromList(ps);
    // As notas acertadas até o agora, para as cores do acerto aparecerem.
    demoHits = Float32List.fromList([
      for (final (i, (start, end, _)) in notes.indexed) ...[
        i.toDouble(),
        start,
        math.min(end, 5.45),
      ],
    ]);
  }

  /// Curva da voz das imagens do README.
  Float32List? demoT, demoPitch, demoHits;

  @override
  void noteStall({required double t, required double ms}) => stalls.add(ms);
  final stalls = <double>[];

  @override
  Future<OriginalVoice?> original() async => _original;
  @override
  AudioStatus audioStatus() => const AudioStatus(
    inRate: 48000,
    outRate: 44100,
    inMs: 22,
    outMs: 25,
    delayMs: 70,
    outFaults: 0,
    micFaults: 2,
    micPeakDb: -8,
    clipped: 0,
  );

  /// A nota comparada com a do placar mundial.
  int points = 9215;

  @override
  Future<Outcome> outcome() async => Outcome(
    guest: false,
    points: 9215,
    precision: .92,
    coverage: 1,
    distance: 22,
    sung: 1,
    completed: true,
    jumps: jumps,
    speed: speed,
    changed: speed != 100 || loadedTone != 0,
    exercise: false,
    practice: false,
    golden: 1,
    goldenTotal: 1,
    goldenPoints: 800,
    bestLine: 'Quando a luz',
    bestLinePrecision: .98,
    momentum: 18,
    momentumRecord: true,
    perfect: false,
    cents: 18,
    seconds: 20,
    recorded: recorded,
    upload: saveUpload == UploadStatus.pending
        ? UploadStatus.ready
        : saveUpload,
    target: ShareTarget(
      session: 0,
      account: 'u-1',
      username: 'ana_canta',
      songHash: 'h-a',
      points: points,
    ),
    previousBest: 8940,
    places: const [Place(name: 'Ana', tone: 0, points: 9215, now: true)],
  );

  @override
  void sing({required bool record}) {
    done.add('sing $record');
    t = 0;
    playing = true;
    ended = false;
  }

  @override
  void play() => playing = true;
  @override
  void pause() => playing = false;
  @override
  void seek({required double t}) {
    this.t = t;
    jumps++;
  }

  @override
  void setVolumes({required double music, required double vocal}) =>
      done.add('volumes $music $vocal');

  /// Como a sessão fica no placar mundial ao salvar.
  UploadStatus saveUpload = UploadStatus.notEligible;

  bool recorded = false;

  /// Quanto demora para salvar.
  Duration saveTime = Duration.zero;

  @override
  Future<Saved> save({required bool ranked, required bool auto}) async {
    done.add('save $ranked');
    if (!auto) done.add('sem envio automático');
    if (saveTime > Duration.zero) await Future<void>.delayed(saveTime);
    return Saved(removed: 0, session: 7, upload: saveUpload);
  }

  @override
  Future<void> discard() async => done.add('discard');
  @override
  Future<void> setMonitor({required bool on_, required double gainDb}) async =>
      done.add('monitor $on_ $gainDb');
  String? voice;
  @override
  String? voiceInput() => voice;
  @override
  void setVoiceVolume({required double volume}) =>
      done.add('volume da voz $volume');
  @override
  Future<void> setVoiceInput({String? path}) async {
    voice = path;
    done.add('voz $path');
  }

  @override
  Future<void> close() async => done.add('close');
  @override
  void dispose() {}
}

void main() {
  late _Rust rust;
  late _Board board;

  // Sem as fontes de verdade, cada letra vira um quadrado largo e nada cabe.
  setUpAll(() async {
    for (final family in ['Sora', 'Inter']) {
      final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
      final font = FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await font.load();
    }
  });

  setUp(() {
    setLanguage('pt');
    SettingsScreen.forgetCategory();
    ScoresScreen.forgetView();
    rust = _Rust();
    RustLib.initMock(api: rust);
    Online.instance.reader = board = _Board();
  });
  tearDown(RustLib.dispose);

  Future<void> start(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1280, 760)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const KaraOQueApp());
    await tester.pumpAndSettle();
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey k) async {
    await tester.sendKeyEvent(k);
    // A tela de canto anima sem parar: não dá para esperar "assentar".
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Da música ao canto, só com Enter; quem canta é a última pergunta.
  Future<void> sing(WidgetTester tester, {bool check = true}) async {
    await start(tester);
    for (var i = 0; i < 3; i++) {
      await key(tester, LogicalKeyboardKey.enter);
    }
    if (!check) return;
    expect(rust.stage.done, ['singer', 'volumes 1.0 0.0', 'sing false']);
    expect(find.text('4.380'), findsOneWidget);
  }

  // Imagens do README, com a música sintética dos testes:
  // KOQ_SHOTS=1 flutter test test/app_test.dart --plain-name "imagens do README" --update-goldens
  testWidgets('imagens do README', (tester) async {
    final fonts =
        '${Platform.environment['FLUTTER_ROOT'] ?? r'D:\dev\flutter'}'
        '/bin/cache/artifacts/material_fonts';
    // Os ícones (o texto sem família, como o nome das notas, sai em blocos).
    for (final (family, file) in [
      ('MaterialIcons', 'materialicons-regular.otf'),
    ]) {
      final bytes = File('$fonts/$file').readAsBytesSync();
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
    for (final lang in ['pt', 'en']) {
      setLanguage(lang);
      rust = _Rust();
      RustLib.dispose();
      RustLib.initMock(api: rust);
      rust.stage
        ..showOff()
        ..saveUpload = UploadStatus.ready
        ..t = 0;
      await tester.pumpWidget(const SizedBox());
      await sing(tester, check: false);
      rust.stage.t = 5.45;
      // O mesmo tamanho lógico, com o dobro de pixels.
      tester.view
        ..physicalSize = const Size(2560, 1520)
        ..devicePixelRatio = 2;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../docs/img/cantar-$lang.png'),
      );
      rust.stage
        ..t = 20
        ..ended = true;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../docs/img/resultado-$lang.png'),
      );
      await key(tester, LogicalKeyboardKey.escape);
    }
  }, skip: Platform.environment['KOQ_SHOTS'] == null);

  testWidgets('imagens do README do USDB', (tester) async {
    final fonts =
        '${Platform.environment['FLUTTER_ROOT'] ?? r'D:\dev\flutter'}'
        '/bin/cache/artifacts/material_fonts';
    final bytes = File('$fonts/materialicons-regular.otf').readAsBytesSync();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    for (final lang in ['pt', 'en']) {
      setLanguage(lang);
      rust = _Rust();
      RustLib.dispose();
      RustLib.initMock(api: rust);
      await tester.pumpWidget(const SizedBox());
      await start(tester);
      tester.view
        ..physicalSize = const Size(2560, 1520)
        ..devicePixelRatio = 2;
      // Com a fila andando o spinner gira sem parar: aí só um quadro.
      Future<void> shot(String name, {bool settle = true}) async {
        settle ? await tester.pumpAndSettle() : await tester.pump();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../../docs/usdb/$name-$lang.png'),
        );
      }

      rust.usdbHits = const [
        UsdbSong(
          id: 1,
          artist: 'Banda Aurora',
          title: 'Luz de Neon',
          extra: ['Portuguese', '3 ★'],
          have: UsdbHave.no,
        ),
        UsdbSong(
          id: 2,
          artist: 'Banda Aurora',
          title: 'Luz de Neon (Acústico)',
          extra: ['Portuguese'],
          have: UsdbHave.no,
        ),
        UsdbSong(
          id: 3,
          artist: 'Banda Aurora',
          title: 'Noite de Verão',
          extra: ['Portuguese'],
          have: UsdbHave.no,
        ),
        UsdbSong(
          id: 4,
          artist: 'Neon Kids',
          title: 'Neon Lights',
          extra: ['English', '5 ★'],
          have: UsdbHave.no,
        ),
      ];
      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await key(tester, LogicalKeyboardKey.keyN);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await key(tester, LogicalKeyboardKey.enter);
      await shot('1-adicionar');
      await key(tester, LogicalKeyboardKey.keyB);
      await tester.enterText(find.byType(TextField).at(0), 'lia_canta');
      await tester.enterText(find.byType(TextField).at(1), 'example-password');
      await shot('2-entrar');
      await tester.tap(find.text(tr.usdbCreate));
      await shot('4-termo');
      await tester.pump(const Duration(seconds: 6));
      await tester.tap(find.text(tr.usdbAccept));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(2), 'lia_canta');
      await tester.enterText(find.byType(TextField).at(3), 'lia@example.com');
      await shot('5-criar-conta');
      await tester.tap(find.text(tr.cancel));
      await tester.pumpAndSettle();
      await tester.tap(find.text(tr.usdbSignIn));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(1), 'neon');
      await tester.tap(find.text(tr.usdbMoreOptions));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(3), 'Portuguese');
      await tester.tap(find.text(tr.usdbFind).first);
      await tester.pumpAndSettle();
      // A fila: uma na contagem do site, outra esperando a vez.
      rust.usdbItems
        ..clear()
        ..addAll(const [
          UsdbItem(
            id: 1,
            artist: 'Banda Aurora',
            title: 'Luz de Neon',
            state: UsdbItemState.downloading,
            wait: 18,
          ),
          UsdbItem(
            id: 3,
            artist: 'Banda Aurora',
            title: 'Noite de Verão',
            state: UsdbItemState.waiting,
          ),
        ]);
      await tester.pump(const Duration(milliseconds: 600));
      await shot('3-buscar', settle: false);
      rust.usdbItems.clear();
      await tester.pump(const Duration(milliseconds: 600));
    }
  }, skip: Platform.environment['KOQ_SHOTS'] == null);

  testWidgets('da música ao resultado só com o teclado', (tester) async {
    await sing(tester);
    rust.stage.t = 6.2;
    await tester.pump();
    await tester.pump();
    expect(find.text('Ótimo! +240'), findsOneWidget);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('9.215'), findsWidgets);
    expect(find.text('+275 sobre o recorde anterior (8.940)'), findsOneWidget);
    // Salvar já volta às músicas.
    await key(tester, LogicalKeyboardKey.keyS);
    await tester.pumpAndSettle();
    expect(find.text('Nota salva.'), findsOneWidget);
    expect(find.text('Músicas'), findsWidgets);
    expect(rust.stage.done.where((d) => d.startsWith('save')).length, 1);
    expect(rust.stage.done.last, 'close');
  });

  testWidgets(
    'sair do resultado sem responder salva; com pulos, fora do placar',
    (tester) async {
      await sing(tester);
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(rust.stage.t, .5);
      rust.stage.ended = true;
      await tester.pump();
      await key(tester, LogicalKeyboardKey.shiftLeft);
      expect(find.text('Você pulou um trecho'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.escape);
      expect(rust.stage.done, contains('save false'));
    },
  );

  testWidgets('quem canta é a última pergunta, em toda música', (tester) async {
    await start(tester);
    // O programa abre na lista de músicas, sem perguntar quem canta.
    expect(find.text('Quem vai cantar?'), findsNothing);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Quem vai cantar?'), findsNothing);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Quem vai cantar?'), findsOneWidget);
    expect(rust.stage.done, isEmpty);
    // Esc volta às opções, com a música ainda aberta.
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Quem vai cantar?'), findsNothing);
    expect(find.text('Gravar minha voz'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    // Outro usuário, que não o último: um clique no cartão e já canta.
    final other = rust.all.lastWhere((s) => !s.guest);
    await tester.tap(find.text(other.name).last);
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(rust.stage.singer, other.id);
    expect(find.byType(SingScreen), findsOneWidget);
    expect(rust.opened, 1);
    // Na música seguinte pergunta de novo, com quem cantou por último já escolhido.
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.keyD);
    for (var i = 0; i < 2; i++) {
      await key(tester, LogicalKeyboardKey.enter);
    }
    expect(find.text('Quem vai cantar?'), findsOneWidget);
    rust.stage.singer = null;
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.stage.singer, other.id);
  });

  testWidgets(
    'aparelho que muda em "Quem vai cantar?": reabre e pergunta de novo',
    (tester) async {
      await start(tester);
      for (var i = 0; i < 2; i++) {
        await key(tester, LogicalKeyboardKey.enter);
      }
      rust.stage.lost = true;
      rust.revision = BigInt.one;
      await tester.pump(const Duration(seconds: 1));
      rust.stage.lost = false;
      await key(tester, LogicalKeyboardKey.shiftLeft);
      expect(rust.opened, 2);
      expect(find.text('Quem vai cantar?'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.enter);
      expect(find.byType(SingScreen), findsOneWidget);
    },
  );

  testWidgets('Esc no canto pergunta; a tecla segurada não responde', (
    tester,
  ) async {
    await sing(tester);
    rust.stage.t = 3;
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Pausado'), findsOneWidget);
    expect(rust.stage.playing, isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Pausado'), findsNothing);
    expect(rust.stage.playing, isTrue);
    await key(tester, LogicalKeyboardKey.space);
    expect(rust.stage.playing, isFalse);
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.keyD);
    expect(rust.stage.done, contains('discard'));
    expect(find.text('Músicas'), findsWidgets);
  });

  testWidgets('a busca filtra, e uma música sem áudio não abre', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('Todas  3'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'LUZ setem');
    await tester.pump();
    expect(find.text('Mar de Setembro'), findsOneWidget);
    expect(find.text('Luz de Neon'), findsNothing);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.textContaining('não está na pasta'), findsOneWidget);
    expect(rust.opened, 0);
  });

  testWidgets('a busca põe o título antes da letra e mostra o trecho', (
    tester,
  ) async {
    await start(tester);
    double top(String t) => tester.getTopLeft(find.text(t)).dy;
    // Sem busca, a ordem de sempre.
    expect(top('Luz de Neon'), lessThan(top('Mar de Setembro')));
    expect(find.text('“O mar chegou”'), findsNothing);
    await tester.enterText(find.byType(TextField), 'mar');
    await tester.pump();
    expect(top('Mar de Setembro'), lessThan(top('Luz de Neon')));
    expect(top('Luz de Neon'), lessThan(top('Canção do Céu')));
    // Só nas duas que a busca achou pela letra.
    expect(find.text('“O mar chegou”'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    // Uma palavra do meio do título vem antes da letra; o artista acha todas, sem trecho.
    await tester.enterText(find.byType(TextField), 'aurora');
    await tester.pump();
    expect(top('Luz de Neon'), lessThan(top('Mar de Setembro')));
    expect(find.textContaining('“'), findsNothing);
  });

  testWidgets('adicionar músicas: dois caminhos, e as criadas na lista', (
    tester,
  ) async {
    CreateScreen.forget();
    rust.created = 'feita';
    await start(tester);
    // Sem uma seção no menu.
    expect(find.text(tr.sectionCreate), findsNothing);
    await tester.tap(find.text('Adicionar músicas'));
    await tester.pumpAndSettle();
    await _see('caminhos');
    expect(find.text('Mar azul'), findsOneWidget);
    expect(find.text('Lua cheia'), findsNothing);
    await tester.tap(find.text(tr.addCreate));
    await tester.pumpAndSettle();
    expect(find.text(tr.crIntro), findsOneWidget);
    await key(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mar azul'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'criada metade');
    await tester.tap(find.text('Cantar'));
    await tester.pumpAndSettle();
    expect(find.text(tr.addReady), findsNothing);

    // A barra lateral leva à que está andando.
    rust.creating = const [
      CreateRow(dir: 'feita', step: CreateStep.notes, seconds: 1),
    ];
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text(tr.crEditNotes).first);
    await tester.pump();
    expect(find.text(tr.errSongBusy), findsOneWidget);
    await tester.tap(find.text(tr.sectionCreate));
    await tester.pump();
    await tester.pump();
    expect(rust.asked.last, 'criada feita');
    rust.creating = const [];
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Cantar'));
    await tester.pumpAndSettle();
    await _see('lista-cantar');
    await tester.tap(find.text(tr.crEditNotes).first);
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'editar feita');
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('cantar: atualizar a lista e editar uma de fora', (tester) async {
    await start(tester);
    // As duas com áudio; a que não tem e as escalas ficam sem.
    expect(find.text(tr.crEditNotes), findsNWidgets(2));
    await key(tester, LogicalKeyboardKey.arrowDown);
    await tester.enterText(find.byType(TextField), 'o');
    await tester.pump();
    rust.dropped.add('Oceano novo');
    await tester.tap(find.byTooltip(tr.updateSongs));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await _see('lista-atualizada');
    expect(find.text('Oceano novo'), findsOneWidget);
    expect(find.text(tr.newSongs('1')), findsOneWidget);
    expect(find.text('o'), findsOneWidget);
    await tester.tap(find.text(tr.crEditNotes).first);
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'editar de fora Oceano novo');
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('adicionar músicas: avisos antes, andamento depois', (
    tester,
  ) async {
    await start(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await key(tester, LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Preparar 1'), findsOneWidget);
    expect(find.text('Sem link do YouTube na tag #VIDEO'), findsOneWidget);
    expect(
      find.textContaining('Configurações > Músicas e separação'),
      findsOneWidget,
    );
    await key(tester, LogicalKeyboardKey.keyU);
    expect(rust.asked.last, 'site Site.usdb');
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Antes de baixar'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Na primeira vez'), findsOneWidget);
    expect(find.textContaining('yt-dlp e Deno'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.asked.sublist(rust.asked.length - 2), [
      'aviso lido',
      'preparar',
    ]);
    expect(
      find.text('Separando a voz · 50% · faltam uns 3 min'),
      findsOneWidget,
    );
    // Uma música vindo do USDB aparece na caixa sem sair da tela.
    rust.usdbItems.add(
      const UsdbItem(
        id: 77,
        artist: 'Banda',
        title: 'Vindo do Site',
        state: UsdbItemState.downloading,
        wait: 9,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Vindo do Site'), findsOneWidget);
    expect(find.text('Aguardando o site (9 s)'), findsOneWidget);
    rust.usdbItems.clear();
    await key(tester, LogicalKeyboardKey.delete);
    expect(rust.asked.last, 'parar');
    rust.prep = null;
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text(tr.addReady), findsOneWidget);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Músicas'), findsWidgets);
  });

  testWidgets('USDB: entrar, buscar, baixar e sair', (tester) async {
    await start(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await key(tester, LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.keyB);
    await tester.pumpAndSettle();
    expect(find.text('Usuário do USDB'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'maria');
    await tester.enterText(find.byType(TextField).at(1), 'errada');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Usuário ou senha do USDB errados'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField).at(1), 'certa');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'usdb entrar maria lembrar=true');
    expect(find.text('Conectado como maria'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'banda');
    await tester.tap(find.text('Buscar').first);
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'usdb buscar banda||p0');
    expect(find.text('3 músicas encontradas'), findsOneWidget);
    // Já baixada (mesmo número): marcada e sem download. Mesmo nome: só o aviso.
    expect(find.text('já baixada'), findsOneWidget);
    expect(find.text('Mesmo nome nas suas músicas'), findsOneWidget);
    await tester.tap(find.text('Canção Três'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'usdb buscar banda||p0');
    // A busca completa, com os campos do site, e as páginas.
    await tester.tap(find.text('Mais opções de busca'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(4), 'Rock');
    await tester.tap(find.text('Só com notas douradas'));
    rust.usdbHits = [
      for (var i = 0; i < 100; i++)
        UsdbSong(
          id: 100 + i,
          artist: 'Banda',
          title: 'Faixa $i',
          extra: [],
          have: UsdbHave.no,
        ),
    ];
    await tester.tap(find.text('Buscar').first);
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'usdb buscar banda||gênero Rock|douradas|p0');
    expect(find.text('100 músicas encontradas · Página 1'), findsOneWidget);
    await tester.tap(find.text('Próxima'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'usdb buscar banda||gênero Rock|douradas|p1');
    expect(find.text('Anterior'), findsOneWidget);
    rust.usdbHits = null;
    await tester.tap(find.text('Menos opções'));
    await tester.tap(find.text('Buscar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Canção Um'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'usdb fila 9001');
    expect(find.text('baixada'), findsOneWidget);
    // Sem o preparo automático: a música espera o botão.
    expect(find.text('Preparar agora'), findsOneWidget);
    await tester.tap(find.text('Fila de músicas novas'));
    await tester.pumpAndSettle();
    expect(find.text('Baixada (falta preparar)'), findsOneWidget);
    expect(find.text('Preparar agora'), findsOneWidget);
    // Sair sem esquecer: a caixa de senha já vem com pontos (a senha guardada) e Entrar usa a do cofre.
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    final box = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(box.controller!.text, isNotEmpty);
    expect(box.controller!.text.trim().replaceAll('\u200b', ''), isEmpty);
    // O olho fica desligado: a senha guardada não é mostrada.
    expect(
      find.text('Senha guardada no Gerenciador de Credenciais do Windows.'),
      findsOneWidget,
    );
    final eye = find.descendant(
      of: find.byType(TextField).at(1),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(eye).onPressed, isNull);
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'usdb entrar guardada');
    expect(find.text('Conectado como maria'), findsOneWidget);
    await tester.tap(find.text('Sair e esquecer a senha'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'usdb sair esquecer=true');
    expect(find.text('Usuário do USDB'), findsOneWidget);
    // Esc volta mesmo sem nenhum campo com o foco.
    FocusManager.instance.primaryFocus?.unfocus();
    await key(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Usuário do USDB'), findsNothing);
    expect(find.text('Adicionar músicas'), findsWidgets);
  });

  testWidgets('USDB: fila automática com a contagem do site', (tester) async {
    rust.usdbAuto = true;
    rust.usdbUser = 'maria';
    await start(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await key(tester, LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.keyB);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'banda');
    await tester.tap(find.text('Buscar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Canção Um'));
    await tester.pumpAndSettle();
    // Primeira vez: o aviso e as ferramentas pedem confirmação, como no botão Preparar.
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'usdb fila 9001');
    expect(find.text('Fila de músicas novas'), findsOneWidget);
    // Recolhida por padrão, com o resumo.
    expect(find.text('0 de 1 prontas'), findsOneWidget);
    expect(find.text('Banda - Canção Um'), findsNothing);
    final box = find.ancestor(
      of: find.text('Fila de músicas novas'),
      matching: find.byType(Container),
    );
    expect(tester.getSize(box.first).height, lessThan(70));
    // A contagem do site aparece na fila.
    rust.usdbItems[0] = const UsdbItem(
      id: 9001,
      artist: 'Banda',
      title: 'Canção Um',
      state: UsdbItemState.downloading,
      wait: 12,
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Canção Um: Aguardando o site (12 s)'), findsOneWidget);
    expect(find.textContaining('Ela pode ser reduzida'), findsNothing);
    await tester.tap(find.text('Fila de músicas novas'));
    await tester.pump();
    expect(find.text('Banda - Canção Um'), findsOneWidget);
    expect(find.text('Aguardando o site (12 s)'), findsOneWidget);
    expect(find.textContaining('Ela pode ser reduzida'), findsOneWidget);
    expect(find.text('usdb.animux.de'), findsOneWidget);
    rust.usdbItems[0] = const UsdbItem(
      id: 9001,
      artist: 'Banda',
      title: 'Canção Um',
      file: 'a.txt',
      state: UsdbItemState.preparing,
    );
    rust.prep = const PrepStatus(
      rows: [
        PrepRow(
          txt: 'a.txt',
          artist: 'Banda',
          title: 'Canção Um',
          state: PrepState.working,
          step: PrepStep.separating,
          done: .5,
        ),
      ],
      step: PrepStep.separating,
      done: .5,
      running: true,
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('50%'), findsWidgets);
    expect(find.text('Preparar agora'), findsNothing);
    await tester.tap(find.text('Parar').first);
    expect(rust.asked.last, 'fila parar');
    rust.usdbPaused = false;
    rust.prep = null;
    rust.usdbItems[0] = const UsdbItem(
      id: 9001,
      artist: 'Banda',
      title: 'Canção Um',
      file: 'a.txt',
      state: UsdbItemState.ready,
    );
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    expect(find.text('Pronta para cantar'), findsWidgets);
    expect(
      find.textContaining('Canção Um está pronta para cantar'),
      findsOneWidget,
    );
    // Sem link do YouTube: o motivo aparece e a fila segue.
    rust.usdbItems.add(
      const UsdbItem(
        id: 9002,
        artist: 'Banda',
        title: 'Canção Dois',
        file: 'b.txt',
        state: UsdbItemState.failed,
        issue: InboxIssue.noVideo,
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Sem link do YouTube na tag #VIDEO'), findsOneWidget);
    // Recolhida de novo: a falha continua avisada.
    await tester.tap(find.text('Fila de músicas novas'));
    await tester.pump();
    expect(find.text('Sem link do YouTube na tag #VIDEO'), findsNothing);
    expect(find.text('1 com problema'), findsOneWidget);
    rust.usdbItems.clear();
  });

  testWidgets('fechar o programa pela barra lateral', (tester) async {
    var exits = 0;
    final close = closeProgram;
    closeProgram = () async => exits++;
    addTearDown(() => closeProgram = close);
    await start(tester);
    await tester.tap(find.text('Fechar o programa'));
    expect(exits, 1);
  });

  testWidgets('muitos .txt na pasta ao abrir: pergunta antes', (tester) async {
    rust.usdbNewCount = 8;
    await start(tester);
    expect(
      find.text('8 músicas esperando na pasta de entrada'),
      findsOneWidget,
    );
    await tester.tap(find.text('Preparar todas'));
    await tester.pumpAndSettle();
    expect(rust.scans.first, isTrue);
  });

  testWidgets('USDB: criar conta só depois de 5 s no termo', (tester) async {
    await start(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await key(tester, LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.keyB);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criar conta no USDB'));
    await tester.pumpAndSettle();
    expect(find.text('Aceito (5)'), findsOneWidget);
    await tester.tap(find.text('Aceito (5)'));
    await tester.pump();
    expect(find.text('Termo de licença do USDB'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.text('Aceito'));
    await tester.pumpAndSettle();
    expect(find.text('Repetir a senha'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
  });

  testWidgets('criar escala de treino: entra na biblioteca e abre', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('Criar escala'), findsOneWidget);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await key(tester, LogicalKeyboardKey.keyE);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    expect(find.text('Escala de treino'), findsOneWidget);
    expect(find.text('Escala Dó3 Maior - Sobe e desce - 0,8s'), findsOneWidget);
    // → na primeira linha troca a escala; ↓ → sobe o tom.
    await key(tester, LogicalKeyboardKey.arrowRight);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowRight);
    await key(tester, LogicalKeyboardKey.arrowRight);
    const title = 'Escala Ré3 Menor natural - Sobe e desce - 0,8s';
    expect(find.text(title), findsOneWidget);
    expect(find.text('Fá3'), findsOneWidget);
    expect(find.text('Fá#3'), findsNothing);
    await key(tester, LogicalKeyboardKey.keyC);
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'escala Escalas de treino | $title | 12');
    // A escala nova abre sozinha, como uma música.
    expect(rust.opened, 1);
    expect(find.text('Escala criada, já está em Músicas'), findsOneWidget);
  });

  testWidgets('a tela de escala cabe em todos os idiomas', (tester) async {
    for (final (language, _) in languages) {
      setLanguage(language);
      await start(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await key(tester, LogicalKeyboardKey.keyE);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      expect(tester.takeException(), isNull, reason: language);
      // Passa pelos nomes de escala mais compridos (menores e modos).
      for (var i = 0; i < 11; i++) {
        await key(tester, LogicalKeyboardKey.arrowRight);
        expect(tester.takeException(), isNull, reason: language);
      }
      for (var i = 0; i < 9; i++) {
        await key(tester, LogicalKeyboardKey.arrowDown);
        expect(tester.takeException(), isNull, reason: language);
      }
      await tester.pumpWidget(const SizedBox());
    }
    setLanguage('pt');
  });

  testWidgets('sem o UVR, baixa e instala sem travar o programa', (
    tester,
  ) async {
    rust.hasUvr = false;
    await start(tester);
    await tester.tap(find.text('Adicionar músicas'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text(tr.addReady));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(find.text('Falta o Ultimate Vocal Remover'), findsOneWidget);
    await tester.tap(find.text('Instalar o UVR'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(find.textContaining('NVIDIA GeForce RTX 5070'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Página do UVR'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(rust.asked.last, 'site Site.uvr');

    // A versão da placa já vem marcada.
    await tester.tap(find.text('Baixar e instalar'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(rust.asked.last, 'baixar UVR rtx50');
    expect(find.text('40% · faltam uns 5 min'), findsWidgets);
    await tester.tap(find.text('Parar o download'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(rust.asked.last, 'parar UVR');
    await tester.tap(find.textContaining('NVIDIA GTX 900'));
    await tester.tap(find.text('Baixar e instalar'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(rust.asked.last, 'baixar UVR standard');

    // Escondida, a janela volta pela barra lateral, e o instalador abre quando chega.
    await tester.tap(find.text('Esconder'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Instalar o Ultimate Vocal Remover 6'), findsNothing);
    expect(find.text('Instalação do UVR'), findsOneWidget);
    rust.uvrSetup = const UvrSetupStatus(state: UvrSetupState.ready, done: 1);
    await tester.pump(const Duration(seconds: 1));
    expect(rust.asked.last, 'abrir UVR');
    await tester.pump(const Duration(seconds: 1));
    // Enquanto a janela do UVR não aparece, diz que demora; depois, o clique a traz para a frente.
    expect(find.textContaining('Abrindo o instalador do UVR'), findsOneWidget);
    await tester.tap(find.text('Instalação do UVR'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(find.text('Parar o download'), findsNothing);
    await tester.tap(find.text('Esconder'));
    rust.uvrSetup = const UvrSetupStatus(
      state: UvrSetupState.installing,
      done: 1,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Instalação do UVR'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(rust.asked.last, 'mostrar UVR');
    expect(find.text('Instalar o Ultimate Vocal Remover 6'), findsNothing);
    await tester.tap(find.text('Cantar'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text('Adicionar músicas'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text(tr.addReady));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text('Instalar o UVR'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(find.text('Mostrar o instalador'), findsOneWidget);

    // A janela do UVR fechou antes do fim: diz o que houve e deixa tentar de novo.
    rust.uvrSetup = const UvrSetupStatus(
      state: UvrSetupState.failed,
      done: 0,
      error: AppError(problem: Problem.uvrUnfinished),
    );
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(find.textContaining('O UVR não foi instalado'), findsOneWidget);
    expect(find.text('Baixar e instalar'), findsOneWidget);

    rust
      ..hasUvr = true
      ..uvrSetup = const UvrSetupStatus(state: UvrSetupState.done, done: 1);
    await key(tester, LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text('Continuar'));
    await tester.pump(const Duration(seconds: 1));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(find.text('Falta o Ultimate Vocal Remover'), findsNothing);
  });

  testWidgets('sem o UVR, a mudança de tom e as configurações o instalam', (
    tester,
  ) async {
    rust.hasUvr = false;
    await start(tester);
    await key(tester, LogicalKeyboardKey.enter);
    await tester.ensureVisible(find.text('Instalar o UVR'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(find.text('Instalar o UVR'), findsOneWidget);
    // Escondido o download, o tom é liberado sozinho no fim, sem sair da tela.
    rust
      ..hasUvr = true
      ..uvrSetup = const UvrSetupStatus(state: UvrSetupState.done, done: 1);
    await tester.pump(const Duration(seconds: 1));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(find.text('Instalar o UVR'), findsNothing);
  });

  const newer = NewVersion(version: '0.99.0', sizeMb: 17.3, told: false);
  const downloaded = UvrSetupStatus(state: UvrSetupState.ready, done: 1);

  testWidgets('versão nova: avisa, baixa, abre o instalador e fecha', (
    tester,
  ) async {
    var exits = 0;
    final close = closeProgram;
    closeProgram = () async => exits++;
    addTearDown(() => closeProgram = close);
    rust.newVersion = newer;
    await start(tester);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Há uma versão nova: 0.99.0'), findsOneWidget);
    expect(find.textContaining('18 MB'), findsOneWidget);
    expect(rust.asked, contains('avisou 0.99.0'));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('O que mudou'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(rust.asked.last, 'site Site.lastRelease');

    // Baixar é um Enter; com músicas sendo preparadas, o instalador espera.
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.asked.last, 'baixar versão');
    expect(find.text('40%'), findsWidgets);
    rust
      ..prep = const PrepStatus(
        rows: [],
        step: PrepStep.separating,
        running: true,
      )
      ..update = downloaded;
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(
      find.textContaining('quando terminar o preparo das músicas'),
      findsOneWidget,
    );
    expect(rust.asked, isNot(contains('abrir versão')));
    rust.prep = null;
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(rust.asked.last, 'abrir versão');

    // Abrindo, a janela não sai da frente; o programa só fecha com o instalador à vista.
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Há uma versão nova: 0.99.0'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(exits, 0);
    rust.update = const UvrSetupStatus(
      state: UvrSetupState.installing,
      done: 1,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(exits, 1);
  });

  testWidgets('versão nova: escondida, espera o clique na barra lateral', (
    tester,
  ) async {
    rust.newVersion = newer;
    await start(tester);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Há uma versão nova: 0.99.0'), findsNothing);
    expect(rust.asked.where((a) => a == 'avisou 0.99.0'), hasLength(1));

    await tester.tap(find.text('Versão 0.99.0'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Baixar e instalar'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text('Esconder'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    rust.update = downloaded;
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Baixada. Clique para instalar.'), findsOneWidget);
    expect(rust.asked, isNot(contains('abrir versão')));
    await tester.tap(find.text('Versão 0.99.0'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(rust.asked.last, 'abrir versão');

    // O instalador nem abriu: diz o que houve e deixa tentar de novo.
    rust.update = const UvrSetupStatus(
      state: UvrSetupState.failed,
      done: 0,
      error: AppError(problem: Problem.updateUnfinished),
    );
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(
      find.textContaining('A versão nova não foi instalada'),
      findsOneWidget,
    );
    expect(find.text('Baixar e instalar'), findsOneWidget);
  });

  testWidgets('versão nova: nada aparece cantando nem para quem já viu', (
    tester,
  ) async {
    await start(tester);
    expect(find.textContaining('Versão 0.'), findsNothing);
    await tester.pumpWidget(const SizedBox());

    rust.newVersion = newer;
    await start(tester);
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(SingScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Há uma versão nova: 0.99.0'), findsNothing);
    await tester.pumpWidget(const SizedBox());

    rust.newVersion = const NewVersion(
      version: '0.99.0',
      sizeMb: 17.3,
      told: true,
    );
    await start(tester);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Há uma versão nova: 0.99.0'), findsNothing);
    expect(find.text('Disponível. Clique para instalar.'), findsOneWidget);
  });

  testWidgets('cantando, o instalador do UVR espera', (tester) async {
    rust.uvrSetup = const UvrSetupStatus(
      state: UvrSetupState.downloading,
      done: .9,
    );
    await start(tester);
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.enter);
    rust.uvrSetup = const UvrSetupStatus(state: UvrSetupState.ready, done: 1);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SingScreen), findsOneWidget);
    expect(rust.asked, isNot(contains('abrir UVR')));
  });

  Future<void> go(WidgetTester tester, LogicalKeyboardKey digit) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await key(tester, digit);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
  }

  // Imagens do tutorial do README (só português), com os dados de mentira dos testes:
  // KOQ_SHOTS=1 flutter test test/app_test.dart --plain-name "tutorial do README" --update-goldens
  testWidgets('tutorial do README', (tester) async {
    final fonts =
        '${Platform.environment['FLUTTER_ROOT'] ?? r'D:\dev\flutter'}'
        '/bin/cache/artifacts/material_fonts';
    final bytes = File('$fonts/materialicons-regular.otf').readAsBytesSync();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    // KOQ_SHOTS_LANG=en faz as imagens dos READMEs nas outras línguas (docs/img/tutorial-en).
    final lang = Platform.environment['KOQ_SHOTS_LANG'] ?? 'pt';
    final dir = lang == 'pt' ? 'tutorial' : 'tutorial-$lang';
    setLanguage(lang);
    rust.all = [
      ...rust.all,
      const Singer(
        id: 5,
        name: 'lia_canta',
        sessions: 4,
        best: 9120,
        online: 'lia_canta',
        account: 'u-1',
        guest: false,
      ),
    ];
    Online.instance.accounts.value = const [
      OnlineAccount('u-1', 'lia_canta', 'demo@example.com'),
    ];
    addTearDown(() => Online.instance.accounts.value = const []);
    await start(tester);
    tester.view
      ..physicalSize = const Size(2560, 1520)
      ..devicePixelRatio = 2;
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> shot(String name) async {
      await settle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../docs/img/$dir/$name.png'),
      );
    }

    await shot('02-escolher-musica');
    await key(tester, LogicalKeyboardKey.enter);
    await shot('03-antes-de-cantar');
    await key(tester, LogicalKeyboardKey.enter);
    await shot('01-usuarios');
    await go(tester, LogicalKeyboardKey.digit1);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await key(tester, LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await shot('13-adicionar-caminhos');
    await key(tester, LogicalKeyboardKey.enter);
    await shot('05-adicionar-musicas');
    await key(tester, LogicalKeyboardKey.escape);
    await go(tester, LogicalKeyboardKey.digit2);
    await shot('06-gravacoes');
    rust.playback._stage.showOff();
    await key(tester, LogicalKeyboardKey.enter);
    await shot('07-ouvir-gravacao');
    await key(tester, LogicalKeyboardKey.escape);
    await go(tester, LogicalKeyboardKey.digit3);
    await shot('08-placar-recordes');
    await key(tester, LogicalKeyboardKey.tab);
    await shot('10-placar-online');
    await key(tester, LogicalKeyboardKey.tab);
    await shot('09-placar-historico');
    await key(tester, LogicalKeyboardKey.tab);
    await go(tester, LogicalKeyboardKey.digit4);
    await shot('11-configuracoes-audio');
    for (var i = 0; i < 5; i++) {
      await key(tester, LogicalKeyboardKey.arrowDown);
    }
    await shot('12-configuracoes-musicas');
  }, skip: Platform.environment['KOQ_SHOTS'] == null);

  testWidgets('o tom lembrado é preparado antes de cantar', (tester) async {
    rust.stage.rememberedTone = 1;
    await start(tester);
    for (var i = 0; i < 1; i++) {
      await key(tester, LogicalKeyboardKey.enter);
    }
    expect(find.text('+1 semitom'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.numpadAdd);
    expect(find.text('+2 semitons'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    // O tom fica pronto antes da última pergunta, que o mostra.
    expect(rust.stage.done, ['tone 2']);
    expect(find.textContaining('Tom: +2 semitons.'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.stage.done, [
      'tone 2',
      'singer',
      'volumes 1.0 0.0',
      'sing false',
    ]);
  });

  testWidgets('andamento mudado: preparado junto com o tom e fora do placar', (
    tester,
  ) async {
    await start(tester);
    for (var i = 0; i < 1; i++) {
      await key(tester, LogicalKeyboardKey.enter);
    }
    expect(find.text('Andamento'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await key(tester, LogicalKeyboardKey.comma);
    }
    expect(find.text('80%'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.numpadAdd);
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.stage.done, [
      'tone 1 speed 80',
      'singer',
      'volumes 1.0 0.0',
      'sing false',
    ]);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      find.text(
        'Tom ou andamento mudado: fica só no histórico, fora do placar',
      ),
      findsOneWidget,
    );
    expect(find.text('Salvar no placar'), findsNothing);
    expect(find.text('Salvar fora do placar'), findsNothing);
  });

  testWidgets('o microfone que cai e volta continua a música em pausa', (
    tester,
  ) async {
    await sing(tester);
    rust.stage
      ..t = 5
      ..lost = true;
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(find.text('O áudio foi desligado'), findsOneWidget);
    rust.revision = BigInt.one;
    await key(tester, LogicalKeyboardKey.shiftLeft);
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(rust.stage.done.last, 'reconnect');
    expect(find.text('O áudio foi desligado'), findsNothing);
    expect(rust.stage.playing, isFalse);
    expect(find.textContaining('Espaço continua'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.space);
    expect(rust.stage.playing, isTrue);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('usuários: um botão com lista, busca e contagem', (tester) async {
    rust
      ..all = [
        for (final (i, n) in ['Zeca', 'Bia', 'Ana'].indexed)
          Singer(id: i, name: n, sessions: 1, guest: false),
      ]
      ..recordings = [
        _recording('1.json', 'Ana', 'Uma'),
        _recording('2.json', 'Bia', 'Duas'),
        _recording('3.json', 'Zeca', 'Três'),
        _recording('4.json', 'Zeca', 'Quatro'),
        _recording('5.json', 'Antigo', 'Cinco'),
        _recording('6.json', null, 'Seis'),
      ];
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit2);
    await tester.tap(find.text('Usuário: Todos (6)'));
    await tester.pumpAndSettle();
    // Todos, quem cantou por último, os outros em ordem, e à parte quem saiu e as sem usuário.
    double y(String text) => tester.getTopLeft(find.text(text).last).dy;
    final order = [
      'Todos',
      'Zeca',
      'Ana',
      'Bia',
      'Não estão mais em Usuários',
      'Antigo',
      'Sem usuário',
    ].map(y).toList();
    expect(order, [...order]..sort());
    await tester.enterText(find.byType(TextField), 'an');
    await tester.pump();
    expect(find.text('Sem usuário').hitTestable(), findsNothing);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Usuário: Antigo (1)'), findsOneWidget);
    expect(find.text('Cinco'), findsOneWidget);
    expect(find.text('Uma'), findsNothing);
    // Tecla U; Esc fecha só a lista.
    await key(tester, LogicalKeyboardKey.keyU);
    expect(find.byType(TextField), findsOneWidget);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Usuário: Antigo (1)'), findsOneWidget);
    // As setas trocam sem abrir a lista.
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(find.text('Usuário: Sem usuário (1)'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowRight);
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(find.text('Usuário: Zeca (2)'), findsOneWidget);
  });

  testWidgets('usuários: 100 nomes cabem, e as setas rolam a lista', (
    tester,
  ) async {
    String name(int i) => 'Pessoa ${'$i'.padLeft(3, '0')}';
    rust
      ..all = [
        for (var i = 0; i < 100; i++)
          Singer(id: i, name: name(i), sessions: 1, guest: false),
      ]
      ..recordings = [
        for (var i = 0; i < 100; i++) _recording('$i.json', name(i), 'Uma $i'),
      ];
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit2);
    await key(tester, LogicalKeyboardKey.keyU);
    expect(tester.takeException(), isNull);
    // Para cima, do primeiro ao último.
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(find.text(name(99)).hitTestable(), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Usuário: ${name(99)} (1)'), findsOneWidget);
  });

  testWidgets('tudo do rodapé funciona com o mouse', (tester) async {
    Future<void> click(Finder what) async {
      await tester.tap(what);
      // Tocando, a tela nunca para de se mexer.
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await start(tester);
    // Com Ctrl, e o foco no campo de busca.
    await click(find.text('Ctrl+E'));
    expect(find.text('Escala de treino'), findsOneWidget);
    await click(find.text('Esc'));
    expect(find.text('Escala de treino'), findsNothing);
    expect(HardwareKeyboard.instance.logicalKeysPressed, isEmpty);

    await click(find.text('Gravações').first);
    await click(find.text('→'));
    expect(find.text('Mar de Setembro'), findsNothing);
    await click(find.text('Enter'));
    expect(rust.asked, ['ouve 1.json']);
    await click(find.text(tr.keyPause));
    expect(rust.playback._stage.playing, isFalse);
    await click(find.bySemanticsLabel('${tr.keyYourVoice} −'));
    expect(rust.playback.done.last, '0.8 1.0 0.0');
    await click(find.bySemanticsLabel('${tr.keyYourVoice} +'));
    expect(rust.playback.done.last, '1.0 1.0 0.0');
    await click(find.text(tr.keyExport));
    await click(find.text('Exportar').last);
    expect(rust.playback.done.last, 'true true voz e música');
    await click(find.text('Fechar'));
    await click(find.text('Esc'));
    expect(rust.playback.done.last, 'close');
    await click(find.text('Delete'));
    await click(find.text('Apagar'));
    expect(rust.recordings.length, 2);
    // O filtro vale até o programa fechar: volta para os outros testes.
    await click(find.text('←'));
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('gravações: filtro, ouvir, efeitos, exportar e apagar', (
    tester,
  ) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit2);
    expect(find.text('Mar de Setembro'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(find.text('Mar de Setembro'), findsNothing);
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.asked, ['ouve 1.json']);
    expect(rust.playback._stage.playing, isTrue);
    await key(tester, LogicalKeyboardKey.keyT);
    await key(tester, LogicalKeyboardKey.numpadAdd);
    await key(tester, LogicalKeyboardKey.keyG);
    expect(rust.playback.done, ['true 3 0', 'true 4 0', '0.8 1.0 0.0']);
    // O painel aberto usa as setas; Esc fecha o painel antes de sair.
    await key(tester, LogicalKeyboardKey.keyF);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(rust.playback.done.last, 'true 5 0');
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Ambiente'), findsNothing);
    await key(tester, LogicalKeyboardKey.keyE);
    expect(rust.playback._stage.playing, isFalse);
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.playback.done.last, 'true true voz e música');
    expect(find.text('pasta/arquivo.wav'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.escape);
    expect(rust.voice.gain, 5);
    expect(rust.playback.done.last, 'close');
    // O Enter cai no "Cancelar": apagar exige escolher.
    await key(tester, LogicalKeyboardKey.delete);
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.recordings.length, 3);
    await key(tester, LogicalKeyboardKey.delete);
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();
    expect(rust.recordings.length, 2);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('exportar vídeo sem o UVR: a mensagem instala', (tester) async {
    rust.playback.noVideoTool = true;
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit2);
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.keyE);
    await tester.tap(find.byIcon(Icons.chevron_left_rounded).first);
    await tester.pump();
    await tester.tap(find.widgetWithText(StageButton, 'Exportar'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(
      find.textContaining('Para exportar vídeo é preciso'),
      findsOneWidget,
    );
    await tester.tap(find.text('Instalar o UVR'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(tester.takeException(), isNull);
    // Instalado, o vídeo começa sozinho.
    rust.playback.done.clear();
    rust.uvrSetup = const UvrSetupStatus(state: UvrSetupState.done, done: 1);
    await key(tester, LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text('Continuar'));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(rust.playback.done, contains('vídeo 1920 1080 60 vídeo'));
  });

  testWidgets('exportar vídeo e instalar o UVR cabem em todos os idiomas', (
    tester,
  ) async {
    addTearDown(() => setLanguage('pt'));
    for (final (language, _) in languages) {
      setLanguage(language);
      rust.playback.noVideoTool = true;
      rust.uvrSetup = null;
      await start(tester);
      await go(tester, LogicalKeyboardKey.digit2);
      await key(tester, LogicalKeyboardKey.enter);
      await key(tester, LogicalKeyboardKey.keyE);
      await tester.tap(find.byIcon(Icons.chevron_left_rounded).first);
      await tester.pump();
      expect(find.text(tr.videoHint), findsOneWidget, reason: language);
      await tester.tap(find.widgetWithText(StageButton, tr.export));
      await key(tester, LogicalKeyboardKey.shiftLeft);
      expect(
        find.textContaining(tr.errVideoTool),
        findsOneWidget,
        reason: language,
      );
      await tester.tap(find.text(tr.uvrInstall));
      await key(tester, LogicalKeyboardKey.shiftLeft);
      expect(find.text(tr.uvrDoubt), findsOneWidget, reason: language);
      for (final state in UvrSetupState.values) {
        rust.uvrSetup = UvrSetupStatus(state: state, done: .5);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: '$language $state');
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('exportar vídeo: todas as imagens, na ordem, até o fim', (
    tester,
  ) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit2);
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.keyE);
    await tester.tap(find.byIcon(Icons.chevron_left_rounded).first);
    await tester.pump();
    expect(find.text('Vídeo'), findsOneWidget);
    expect(find.text('MP4 1920 x 1080'), findsOneWidget);
    // Linhas: o quê, formato, quadros por segundo.
    await tester.tap(find.byIcon(Icons.chevron_left_rounded).at(1));
    await tester.tap(find.byIcon(Icons.chevron_left_rounded).at(2));
    await tester.pump();
    // As imagens de verdade precisam do relógio de verdade.
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(StageButton, 'Exportar'));
      final limit = DateTime.now().add(const Duration(seconds: 30));
      while (rust.playback.video?.images.length != 6 &&
          DateTime.now().isBefore(limit)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump(const Duration(milliseconds: 200));
    expect(rust.playback.done.last, 'vídeo 1280 720 30 vídeo');
    final video = rust.playback.video!;
    expect(video.images.length, 6);
    expect(video.cancelled, isFalse);
    expect(find.text('pasta/arquivo.mp4'), findsOneWidget);
    // As caixas andam: uma imagem não é igual à outra.
    expect(video.images.first, isNot(equals(video.images.last)));
    // O fundo é liso até as bordas: luzes fracas viram anéis visíveis em 8 bits.
    for (final (x, y) in [(3, 3), (1276, 3), (640, 6), (3, 540), (3, 716)]) {
      final at = (y * 1280 + x) * 4;
      expect(video.images.first.sublist(at, at + 3), [
        0x0E,
        0x14,
        0x24,
      ], reason: '$x, $y');
    }
    // KOQ_VIDEO_SHOT=ARQUIVO guarda a primeira imagem, em RGBA de 1280 x 720.
    if (Platform.environment['KOQ_VIDEO_SHOT'] case final path?) {
      File(path).writeAsBytesSync(video.images.first);
    }
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.escape);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('gravação sem a música: traz de volta ou toca só a voz', (
    tester,
  ) async {
    LostSong song({String? txt, ScaleRequest? scale, int? usdb}) => LostSong(
      artist: 'Banda Aurora',
      title: 'Canção do Céu',
      txt: txt,
      hash: 'h-a',
      scale: scale,
      usdb: usdb,
    );
    Future<void> open() async {
      await tester.tap(find.text('Sem a música'));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await start(tester);
    await go(tester, LogicalKeyboardKey.digit2);
    expect(find.text('Não abre'), findsNothing);
    // Noutro lugar da biblioteca: abre direto.
    rust.lost['3.json'] = song(txt: 'b.txt');
    await open();
    expect(rust.asked.last, 'ouve 3.json com b.txt');
    await key(tester, LogicalKeyboardKey.escape);
    // Uma escala: cria de novo.
    rust.lost['3.json'] = song(scale: await rust.crateApiExerciseLastScale());
    await open();
    expect(
      rust.asked.last,
      'ouve 3.json com Escala Dó3 Maior - Sobe e desce - 0,8s',
    );
    await key(tester, LogicalKeyboardKey.escape);
    // Com o número do USDB: oferece baixar.
    rust.lost['3.json'] = song(usdb: 777);
    await open();
    expect(find.text('Baixar a música'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    // Sem saber a versão: só a voz.
    rust.lost['3.json'] = song();
    await open();
    expect(find.text('Baixar a música'), findsNothing);
    await tester.tap(find.text('Ouvir só a voz'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(rust.asked.last, 'ouve 3.json com null');
    await key(tester, LogicalKeyboardKey.escape);
  });

  testWidgets('diagnóstico e curva da voz original', (tester) async {
    await sing(tester);
    rust.stage.t = 2.5;
    NotesPainter notes() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<NotesPainter>()
        .single;
    expect(notes().original, isNotNull);
    await key(tester, LogicalKeyboardKey.keyC);
    expect(notes().original, isNull);
    expect(find.text('Curva da voz original escondida'), findsOneWidget);
    expect(find.text('Periodicidade'), findsNothing);
    await key(tester, LogicalKeyboardKey.keyD);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('Periodicidade'), findsNWidgets(2));
    expect(find.text('220 Hz · A3'), findsOneWidget);
    expect(find.text('Com tom'), findsOneWidget);
    expect(find.text('Pico nesta música: -8 dB (0 = estoura)'), findsOneWidget);
    expect(find.text('Falhas: 0 na saída, 2 no microfone'), findsOneWidget);
    final before = rust.stage.stalls.length;
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 16));
    expect(rust.stage.stalls.skip(before), [250]);
    await key(tester, LogicalKeyboardKey.keyD);
    expect(find.text('Periodicidade'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('placar e histórico', (tester) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    expect(find.textContaining('tom +2'), findsOneWidget);
    // Abas na ordem Histórico, Local, Mundial; o Tab anda para a direita e volta ao começo.
    expect(
      tester.getTopLeft(find.text('Histórico')).dx,
      lessThan(tester.getTopLeft(find.text('Local')).dx),
    );
    expect(
      tester.getTopLeft(find.text('Local')).dx,
      lessThan(tester.getTopLeft(find.text('Mundial')).dx),
    );
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.tab);
    expect(find.text('Incompleta'), findsOneWidget);
    // O que não pode ir ao placar diz por quê.
    expect(find.text('Com pulos'), findsOneWidget);
    expect(find.byTooltip(tr.whyJumped), findsOneWidget);
    expect(find.byTooltip(tr.whyIncomplete), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.asked, ['ouve 1.json']);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Incompleta'), findsOneWidget);
    // A sessão da Ana pode ir ao placar mundial: O envia (a primeira linha está escolhida).
    rust.target = 10;
    expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);
    await key(tester, LogicalKeyboardKey.keyO);
    await tester.tap(find.text('Compartilhar'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'envia 1');
    expect(
      find.text('Na fila do placar mundial: vai quando houver internet'),
      findsOneWidget,
    );
    await key(tester, LogicalKeyboardKey.tab);
  });

  testWidgets('evolução pelo Placar local: medidas, usuários e ouvir', (
    tester,
  ) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await key(tester, LogicalKeyboardKey.keyE);
    expect(rust.asked, ['evolução a']);
    expect(find.text('Usuário: Ana (6)'), findsOneWidget);
    // Abre na última sessão.
    expect(find.text('7.350'), findsOneWidget);
    expect(find.text('Entra na linha da tendência'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await key(tester, LogicalKeyboardKey.arrowLeft);
    }
    expect(find.text('9.900'), findsOneWidget);
    expect(find.textContaining('calculada de outro jeito'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.asked.last, 'ouve 3.json');
    // Volta na mesma sessão; a que não tem gravação diz por quê.
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('9.900'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('A gravação desta sessão foi apagada.'), findsWidgets);
    expect(rust.asked.last, 'evolução a');
    await key(tester, LogicalKeyboardKey.tab);
    expect(find.textContaining('cents'), findsWidgets);
    await key(tester, LogicalKeyboardKey.tab);
    expect(find.text('90%'), findsOneWidget);
    // Outro usuário.
    await key(tester, LogicalKeyboardKey.keyU);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Usuário: Tio Zé (1)'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Local'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets(
    'evolução logo depois da troca do detector: quase só notas antigas',
    (tester) async {
      for (final now in [null, 5100]) {
        rust.progress = [
          for (final (i, points) in [4200, 4900, 4600, 5600].indexed)
            _point(i + 1, points, apart: Apart.oldCount),
          if (now != null) _point(5, now),
        ];
        await start(tester);
        await go(tester, LogicalKeyboardKey.digit3);
        await key(tester, LogicalKeyboardKey.keyE);
        expect(tester.takeException(), isNull);
        expect(
          find.text(now == null ? tr.apartOldCount : tr.evolutionCounts),
          findsOneWidget,
        );
        await tester.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets('a evolução cabe em todos os idiomas', (tester) async {
    addTearDown(() => setLanguage('pt'));
    for (final (language, _) in languages) {
      setLanguage(language);
      rust.progress = [
        _point(1, 4000),
        for (final (i, apart) in Apart.values.indexed)
          _point(i + 2, 4300 + 100 * i, apart: apart),
        _point(9, 5000),
      ];
      await start(tester);
      await go(tester, LogicalKeyboardKey.digit3);
      await key(tester, LogicalKeyboardKey.keyE);
      // As três medidas, com cada motivo de ficar fora da linha.
      for (var measure = 0; measure < 3; measure++) {
        expect(tester.takeException(), isNull, reason: '$language $measure');
        for (var i = 0; i < rust.progress.length; i++) {
          await key(
            tester,
            measure.isEven
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight,
          );
          expect(tester.takeException(), isNull, reason: '$language $i');
        }
        await key(tester, LogicalKeyboardKey.tab);
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('clicar num ponto da evolução abre a gravação', (tester) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await tester.tap(find.text('Evolução'));
    await tester.pumpAndSettle();
    final plot = tester.getRect(
      find.descendant(
        of: find.byType(EvolutionScreen),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && '${w.painter}'.contains('Evolution'),
        ),
      ),
    );
    await tester.tapAt(plot.centerRight - const Offset(48, 0));
    await tester.pump(const Duration(milliseconds: 100));
    expect(rust.asked.last, 'ouve 6.json');
  });

  testWidgets('evolução pelo resultado: a sessão de agora entra sem salvar', (
    tester,
  ) async {
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    await key(tester, LogicalKeyboardKey.space);
    await key(tester, LogicalKeyboardKey.keyE);
    expect(find.text('Usuário: Ana (7)'), findsOneWidget);
    expect(find.text('Agora, ainda não salva'), findsOneWidget);
    expect(find.text('9.215'), findsOneWidget);
    expect(rust.stage.done, isNot(contains('save true')));
    // Ouvir uma antiga e voltar não perde o resultado.
    await key(tester, LogicalKeyboardKey.arrowLeft);
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.asked.last, 'ouve 6.json');
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Salvar'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.keyS);
    await tester.pump(const Duration(seconds: 1));
    expect(rust.stage.done, contains('save true'));
  });

  test('a tendência acompanha uma reta até as pontas', () {
    final line = [for (var i = 0; i < 9; i++) 1000.0 + 250 * i];
    for (final at in [0.0, 3.5, 8.0]) {
      expect(trendAt(line, at), closeTo(1000 + 250 * at, 1e-6));
    }
    expect(trendAt([5, 5, 5], 1), closeTo(5, 1e-9));
    // Um dia ruim não derruba a linha até ele.
    final bad = [...line]..[4] = 0;
    expect(trendAt(bad, 4), greaterThan(1000));
  });

  test('sessões fora do padrão não puxam a linha da evolução', () {
    ProgressPoint of(int points, {double? sung = 1, double? distance = 50}) =>
        ProgressPoint(
          session: 1,
          singer: 1,
          singerName: 'Ana',
          startedAt: '2026-12-25T10:00:00',
          points: points,
          sung: sung,
          distance: distance,
          recordingDeleted: false,
        );
    Map<int, Odd> odd(List<int> points) =>
        oddOnes([for (final p in points) of(p)], Measure.points);

    // Um microfone mudo no meio de notas parecidas; o dia um pouco pior no fim fica.
    expect(
      odd([5000, 4900, 5100, 5000, 0, 5100, 4900, 5000, 5100, 4900, 4500]),
      {4: Odd.noVoice},
    );
    expect(odd([5000, 4900, 5100, 5000, 900, 5100, 4900]), {4: Odd.farBelow});
    // Nota alta, começo do aprendizado e progresso rápido ficam.
    expect(odd([5000, 4900, 5100, 5000, 9000, 5100, 4900]), isEmpty);
    expect(odd([1000, 2600, 3700, 4100, 4300, 4400, 4500]), isEmpty);
    expect(odd([4100, 4000, 500]), isEmpty);
    // Com quase nenhuma nota cantada, a afinação das poucas não vira recorde.
    final mute = [
      for (var i = 0; i < 6; i++) of(4000),
      of(100, sung: .05, distance: 2),
    ];
    for (final m in Measure.values) {
      expect(oddOnes(mute, m), {6: Odd.noVoice});
    }
    // Na afinação, pior é mais longe da nota.
    final far = [
      for (final d in <double>[50, 52, 48, 120, 51, 10, 50])
        of(4000, distance: d),
    ];
    expect(oddOnes(far, Measure.tuning), {3: Odd.farBelow});
  });

  test('a cor do acerto vai do laranja ao verde sem degraus', () {
    const green = Color(0xFF5AEB82), orange = Color(0xFFFF7A2F);
    int far(Color a, Color b) => [
      (a.r - b.r).abs(),
      (a.g - b.g).abs(),
      (a.b - b.b).abs(),
    ].map((v) => (v * 255).round()).reduce(math.max);
    for (final d in [0.0, .05, .1]) {
      expect(far(hitColor(d, .5), green), lessThan(2));
    }
    expect(far(hitColor(.5, .5), orange), lessThan(2));
    var last = hitColor(.1, .5);
    for (var d = .1; d <= .5; d += .002) {
      final now = hitColor(d, .5);
      expect(far(now, last), lessThan(10));
      last = now;
    }
  });

  testWidgets('aba Mundial do placar: geral, filtro e top', (tester) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    // Recordes: O abre o placar mundial da música escolhida (Luz de Neon).
    await key(tester, LogicalKeyboardKey.keyO);
    expect(find.text('2 pessoas'), findsOneWidget);
    expect(find.text('Luz de Neon'), findsWidgets);
    expect(find.text('ze_voz'), findsOneWidget);
    // A bandeira do país ao lado do nome; quem não escolheu país fica sem.
    expect(find.byType(CountryFlag), findsWidgets);
    expect(find.byTooltip('Brasil'), findsWidgets);
    // A conta deste PC fora do top aparece no fim, com a posição.
    expect(find.text('ana_canta'), findsOneWidget);
    expect(find.text('31'), findsOneWidget);
    expect(find.text('1 pessoa'), findsOneWidget);
    // Filtro: só as músicas da biblioteca.
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(find.text('1 pessoa'), findsNothing);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(find.text('1 pessoa'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.tab);
    expect(find.text('Incompleta'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.tab);
    expect(find.textContaining('tom +2'), findsOneWidget);
  });

  testWidgets('salvar e enviar: uma tela, uma janela e de volta às músicas', (
    tester,
  ) async {
    rust.stage.saveUpload = UploadStatus.ready;
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // O botão principal, com o foco: o Enter abre a janela, e outro Enter manda.
    expect(find.text('Salvar e enviar ao placar mundial'), findsOneWidget);
    expect(find.text('Só salvar'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Enviar esta sessão ao placar mundial?'), findsOneWidget);
    // A música não foi criada aqui.
    expect(find.text('Compartilhar também as notas e a letra'), findsNothing);
    // O Esc fecha a janela sem fazer nada.
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Só salvar'), findsOneWidget);
    expect(rust.stage.done, isNot(contains('save true')));
    await key(tester, LogicalKeyboardKey.keyO);
    await key(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(rust.stage.done, contains('save true'));
    expect(rust.asked.last, 'envia 7');
    expect(
      find.text('Na fila do placar mundial: vai quando houver internet'),
      findsOneWidget,
    );
    expect(find.text('Mar de Setembro'), findsOneWidget);
    expect(find.text('Cantar de novo'), findsNothing);
    // Sem marcar "Não perguntar de novo", pergunta na próxima.
    expect(rust.kept, isEmpty);
  });

  testWidgets('só salvar, no resultado ou na janela: não manda nada', (
    tester,
  ) async {
    rust
      ..auto = true
      ..stage.saveUpload = UploadStatus.ready;
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Com o envio automático ligado, "Só salvar" também não manda.
    await key(tester, LogicalKeyboardKey.keyS);
    await tester.pumpAndSettle();
    expect(
      rust.stage.done,
      containsAllInOrder(['save true', 'sem envio automático']),
    );
    expect(find.text('Mar de Setembro'), findsOneWidget);
    expect(find.text('Nota salva.'), findsOneWidget);
    expect(rust.asked, isNot(contains('envia 7')));
    await tester.pumpWidget(const SizedBox());
    rust
      ..auto = false
      ..stage = _Stage()
      ..stage.saveUpload = UploadStatus.ready;
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await key(tester, LogicalKeyboardKey.enter);
    await tester.tap(find.text('Só salvar').last);
    await tester.pumpAndSettle();
    expect(rust.stage.done, contains('save true'));
    expect(find.text('Mar de Setembro'), findsOneWidget);
    expect(rust.asked, isNot(contains('envia 7')));
    // Não mandar não vira um "não" para sempre.
    expect(rust.kept, isEmpty);
  });

  testWidgets('música criada aqui: as notas e a letra vão juntas, e lembra', (
    tester,
  ) async {
    final board = _Board();
    Online.instance.reader = board;
    addTearDown(() => Online.instance.reader = null);
    rust
      ..made = 'notas'
      ..afterSend = UploadStatus.sent
      ..stage.saveUpload = UploadStatus.ready;
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Compartilhar também as notas e a letra'), findsOneWidget);
    // Já marcada; "Não perguntar de novo", não.
    List<bool?> boxes() => [
      for (final c in tester.widgetList<CheckboxListTile>(
        find.byType(CheckboxListTile),
      ))
        c.value,
    ];
    expect(boxes(), [true, false]);
    await tester.tap(find.text('Não perguntar de novo'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compartilhar'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'envia 7');
    expect(board.asked, ['notas u-1 h-a']);
    expect(
      find.text('Enviada ao placar mundial, com as notas e a letra'),
      findsOneWidget,
    );
    expect(rust.kept, {'u-1': const Sharing(voice: true, txt: true)});
    // Na próxima, um botão só.
    await tester.pumpWidget(const SizedBox());
    board
      ..asked.clear()
      ..txts = {};
    rust
      ..asked.clear()
      ..stage = _Stage()
      ..stage.saveUpload = UploadStatus.ready;
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      find.text('Vai ao placar mundial com a sua voz, sem perguntar.'),
      findsOneWidget,
    );
    await key(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(rust.asked, contains('envia 7'));
    expect(board.asked, ['notas u-1 h-a']);
  });

  testWidgets('lembrou só a voz: na música criada aqui pergunta o resto', (
    tester,
  ) async {
    final board = _Board();
    Online.instance.reader = board;
    addTearDown(() => Online.instance.reader = null);
    rust
      ..made = 'notas'
      ..afterSend = UploadStatus.sent
      ..kept['u-1'] = const Sharing(voice: true)
      ..stage.saveUpload = UploadStatus.ready;
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await key(tester, LogicalKeyboardKey.enter);
    expect(
      find.text('Deixar outras pessoas cantarem esta música?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Compartilhar também as notas e a letra'));
    await tester.tap(find.text('Não perguntar de novo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compartilhar'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'envia 7');
    expect(board.asked, isEmpty);
    expect(rust.kept['u-1'], const Sharing(voice: true, txt: false));
  });

  testWidgets('o fim da música cabe nos 10 idiomas', (tester) async {
    Online.instance.reader = _Board();
    addTearDown(() {
      Online.instance.reader = null;
      setLanguage('pt');
    });
    rust
      ..made = 'notas'
      ..stage.saveUpload = UploadStatus.ready;
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    for (final (language, _) in languages) {
      setLanguage(language);
      await tester.pumpAndSettle();
      expect(
        find.textContaining(tr.saveSend),
        findsOneWidget,
        reason: language,
      );
      await key(tester, LogicalKeyboardKey.keyO);
      expect(find.text(tr.shareTxtToo), findsOneWidget, reason: language);
      expect(tester.takeException(), isNull, reason: language);
      final see = Platform.environment['KOQ_SEE'];
      if (see != null) {
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(Uri.file('$see/janela-$language.png')),
        );
      }
      await key(tester, LogicalKeyboardKey.escape);
      if (see != null) {
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(Uri.file('$see/fim-$language.png')),
        );
      }
    }
  });

  testWidgets('salvando: só a roda, até voltar às músicas', (tester) async {
    rust.stage
      ..saveUpload = UploadStatus.ready
      ..recorded = true
      ..saveTime = const Duration(seconds: 2);
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Salvando…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // Nem o resultado nem a barra lateral: nada para clicar, e nenhuma tecla passa.
    expect(find.text('Cantar de novo'), findsNothing);
    expect(find.text('Configurações'), findsNothing);
    for (final k in [
      LogicalKeyboardKey.keyS,
      LogicalKeyboardKey.keyO,
      LogicalKeyboardKey.keyC,
      LogicalKeyboardKey.escape,
    ]) {
      await tester.sendKeyEvent(k);
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Salvando…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Salvando…'), findsNothing);
    expect(rust.stage.done.where((d) => d.startsWith('save')), ['save true']);
    expect(find.text('Mar de Setembro'), findsOneWidget);
  });

  testWidgets('nota maior no placar mundial: só salva, e explica', (
    tester,
  ) async {
    const better =
        'Você já tem 5.012 pontos nesta música no placar mundial. Só entra uma nota maior.';
    final board = _Board()..voice = true;
    Online.instance.reader = board;
    addTearDown(() => Online.instance.reader = null);
    rust
      ..target = 5012
      ..stage.points = 5012
      ..stage.saveUpload = UploadStatus.ready;
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Só dá para salvar, e o motivo está escrito.
    expect(find.text('Salvar e enviar ao placar mundial'), findsNothing);
    expect(find.text('Salvar'), findsOneWidget);
    expect(find.text(better), findsOneWidget);
    // No Histórico, a nuvem cortada, com a mesma explicação.
    await tester.pumpWidget(const SizedBox());
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.tab);
    expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
    expect(find.byIcon(Icons.cloud_upload_outlined), findsNothing);
    await key(tester, LogicalKeyboardKey.keyO);
    expect(find.text(better), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(rust.asked, isNot(contains(startsWith('envia'))));
    // Uma nota maior que a de lá, ou a de lá sem a voz: envia como sempre.
    final online = Online.instance;
    rust.target = 5013;
    expect(await online.better([1]), isEmpty);
    rust.target = 10;
    expect(await online.better([1]), {1: 5012});
    board.voice = false;
    expect(await online.better([1]), isEmpty);
  });

  testWidgets('envio recusado: a sessão fica salva e ele diz', (tester) async {
    rust
      ..afterSend = UploadStatus.refused
      ..stage.saveUpload = UploadStatus.ready;
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await key(tester, LogicalKeyboardKey.keyO);
    await tester.tap(find.text('Compartilhar'));
    await tester.pumpAndSettle();
    expect(rust.stage.done, contains('save true'));
    expect(rust.kept, isEmpty);
    expect(find.text('O placar mundial não aceitou esta nota'), findsWidgets);
  });

  testWidgets('placar mundial sem conta: tudo opcional', (tester) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit4);
    // Antes de Usuários, a última categoria: o que vale para todos; entrar fica na tela de usuários.
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(find.text('Placar mundial'), findsWidgets);
    // Sem conta não há o que enviar sozinho.
    expect(find.byType(Switch), findsNothing);
    expect(find.text('Sair'), findsNothing);
    await go(tester, LogicalKeyboardKey.digit1);
    for (var i = 0; i < 2; i++) {
      await key(tester, LogicalKeyboardKey.enter);
    }
    // Entrar e criar conta ficam no cartão "Novo usuário" (e nas teclas E e C), sem botões no rodapé.
    expect(find.text('Entrar com uma conta'), findsNothing);
    expect(find.text('Criar conta'), findsNothing);
    // O convidado está sempre lá, sem conta e fora do placar.
    expect(find.text('Convidado'), findsOneWidget);
    expect(find.text('Sem conta · só no histórico'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.keyE);
    expect(find.text('Senha'), findsOneWidget);
    bool hidden() => tester
        .widget<TextField>(find.widgetWithText(TextField, 'Senha'))
        .obscureText;
    expect(hidden(), isTrue);
    await tester.tap(find.byTooltip('Mostrar a senha'));
    await tester.pump();
    expect(hidden(), isFalse);
    expect(find.byTooltip('Esconder a senha'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Senha'), findsNothing);
  });

  testWidgets('com conta: enviar sozinho começa desligado', (tester) async {
    rust.all = [
      ...rust.all,
      const Singer(
        id: 5,
        name: 'bia',
        sessions: 1,
        online: 'bia',
        account: 'u-1',
        guest: false,
      ),
    ];
    Online.instance.accounts.value = const [
      OnlineAccount('u-1', 'bia', 'b@x.y'),
    ];
    addTearDown(() => Online.instance.accounts.value = const []);
    await start(tester);
    for (var i = 0; i < 2; i++) {
      await key(tester, LogicalKeyboardKey.enter);
    }
    // O usuário com conta tem a nuvem no cartão.
    expect(find.byIcon(Icons.cloud_done_outlined), findsOneWidget);
    await go(tester, LogicalKeyboardKey.digit4);
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.arrowUp);
    // Editar e sair ficam só em Usuários.
    expect(find.text('Sair'), findsNothing);
    expect(find.text('Enviar todas as notas sozinho'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    await tester.tap(find.text('Usuários'));
    await tester.pumpAndSettle();
    expect(find.text('bia'), findsOneWidget);
    expect(find.textContaining('b@x.y'), findsOneWidget);
    expect(find.text('Editar conta'), findsOneWidget);
    // Entrar com outra conta sem precisar escolher uma música antes.
    await tester.tap(find.text('Novo usuário'));
    await tester.pumpAndSettle();
    expect(find.textContaining('várias pessoas podem ficar'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    // O convidado vem primeiro e não tem botão; cada um dos outros pode sair.
    final guest = tester.getTopLeft(find.text('Convidado').last).dy;
    expect(guest < tester.getTopLeft(find.text('bia')).dy, isTrue);
    expect(
      find.text('Sair'),
      findsNWidgets(rust.all.where((s) => !s.guest).length),
    );
  });

  testWidgets('editar a conta: nome, email, senha, país e excluir', (
    tester,
  ) async {
    rust.all = [
      ...rust.all,
      const Singer(
        id: 5,
        name: 'bia',
        sessions: 1,
        online: 'bia',
        account: 'u-1',
        guest: false,
      ),
    ];
    Online.instance.accounts.value = const [
      OnlineAccount('u-1', 'bia', 'b@x.y', 'BR'),
    ];
    addTearDown(() => Online.instance.accounts.value = const []);
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit4);
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.arrowUp);
    await tester.tap(find.text('Usuários'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar conta'));
    await tester.pumpAndSettle();
    for (final t in ['b@x.y', 'Brasil', 'Excluir a conta']) {
      expect(find.text(t), findsOneWidget);
    }
    // Excluir pergunta antes e depois pede a senha; desistir não apaga nada.
    await tester.tap(find.text('Excluir').first);
    await tester.pumpAndSettle();
    expect(find.text('Excluir a conta bia?'), findsOneWidget);
    await tester.tap(find.text('Cancelar').last);
    await tester.pumpAndSettle();
    expect(find.text('Excluir a conta bia?'), findsNothing);
    // Senha: a nova precisa de 8 caracteres, conferido antes de ir ao servidor.
    await tester.tap(find.text(tr.change).at(2));
    await tester.pumpAndSettle();
    expect(find.text('Senha atual'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'velha123');
    await tester.enterText(find.byType(TextField).at(1), 'curta');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(
      find.text('Senha fraca: use pelo menos 8 caracteres.'),
      findsOneWidget,
    );
  });

  testWidgets('esqueci a senha fica na janela de entrar', (tester) async {
    await start(tester);
    for (var i = 0; i < 2; i++) {
      await key(tester, LogicalKeyboardKey.enter);
    }
    await key(tester, LogicalKeyboardKey.keyE);
    await tester.enterText(find.byType(TextField).first, 'lia@example.com');
    await tester.tap(find.text('Esqueci a senha'));
    await tester.pumpAndSettle();
    expect(find.text('Mandar o código'), findsOneWidget);
    expect(find.text('lia@example.com'), findsWidgets);
    await tester.tap(find.text('Cancelar').last);
    await tester.pumpAndSettle();
    expect(find.text('Mandar o código'), findsNothing);
  });

  testWidgets('conta do YouTube: avisa antes de ligar', (tester) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit4);
    await tester.tap(find.text('Músicas e separação'));
    await tester.pumpAndSettle();
    expect(find.text('Conta do YouTube'), findsOneWidget);
    ChoiceRow<String?> row() => tester.widget(
      find.byWidgetPredicate(
        (w) => w is ChoiceRow<String?> && w.label == 'Conta do YouTube',
      ),
    );
    expect(row().options.map((o) => o.$2), [
      'Desligada',
      'Firefox',
      'Chrome',
      'Edge',
      'Arquivo de cookies',
    ]);
    // Não dá a volta: de "Desligada", a seta da esquerda não faz nada.
    expect(row().wrap, isFalse);
    await tester.tap(find.byIcon(Icons.chevron_left_rounded).last);
    await tester.pumpAndSettle();
    expect(find.text('Usar sua conta do YouTube?'), findsNothing);
    row().onChanged('firefox');
    await tester.pumpAndSettle();
    expect(find.text('Usar sua conta do YouTube?'), findsOneWidget);
    // Enquanto pergunta, a caixa já mostra a escolha.
    expect(row().value, 'firefox');
    // Cancelar é o padrão; a caixa volta a "Desligada".
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.asked.where((a) => a.startsWith('youtube')), isEmpty);
    expect(row().value, isNull);
    row().onChanged('file');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Usar minha conta'));
    await tester.pumpAndSettle();
    expect(rust.asked.sublist(rust.asked.length - 2), [
      'cookiesFile D:\\teste\\cookies.txt',
      'youtubeCookies file',
    ]);
  });

  test('restrição de idade aponta para a configuração', () {
    final (title, detail) = textOf(Problem.ageRestricted);
    expect(title, 'Vídeo com restrição de idade');
    expect(detail, contains('Configurações > Músicas e separação'));
    final (_, cookies) = textOf(Problem.cookiesFailed, 'DPAPI');
    expect(cookies, allOf(contains('Firefox'), contains('(DPAPI)')));
  });

  testWidgets('configurações só com o teclado', (tester) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit4);
    expect(find.text('desligado'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(find.text('Sensibilidade do microfone'), findsOneWidget);
    expect(find.text('Volume do retorno'), findsNothing);
    await key(tester, LogicalKeyboardKey.arrowRight);
    // Ouvir o microfone: liga sem efeitos e mostra o volume do retorno.
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(_listens.last, 'true false');
    expect(find.text('Volume do retorno'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowRight);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(rust.asked, ['gateDb -45.0', 'delayMs 65.0']);
    await key(tester, LogicalKeyboardKey.keyC);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('69 ms'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(find.text('12 sessões'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowRight);
    // O convidado (primeiro) não sai da lista.
    await key(tester, LogicalKeyboardKey.delete);
    expect(find.text('Sair e tirar Convidado da lista?'), findsNothing);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.delete);
    await tester.tap(find.text('Sair').last);
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'tira 1');
    expect(find.text('Ana'), findsNothing);
  });

  testWidgets('medidor de embalo: sobe, cai e aparece no resultado', (
    tester,
  ) async {
    await sing(tester);
    expect(find.byType(Gauges), findsOneWidget);
    // Cada nível desenha os seus efeitos nos dois mostradores.
    for (final (t, count) in [
      (2.0, 1),
      (2.5, 4),
      (3.0, 10),
      (3.5, 16),
      (3.6, 40),
      (3.9, 10),
      (4.2, 4),
      (9.0, 0),
    ]) {
      rust.stage
        ..t = t
        ..momentum = count
        ..cover = math.min(1, count / 20);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
    }
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      find.text('Maior embalo: 18 (Pegando fogo!) · Difícil'),
      findsOneWidget,
    );
    expect(find.text('Recorde pessoal!'), findsOneWidget);
    expect(Heat.of(3, [4, 10, 16]), Heat.cold);
    expect(Heat.of(15, [4, 10, 16]), Heat.hot);
  });

  testWidgets('mostradores ao ouvir uma gravação, no tamanho escolhido', (
    tester,
  ) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit2);
    for (final scale in [.7, 1.0, 1.4]) {
      rust.playback._stage
        ..gaugeScale = scale
        ..momentum = 18
        ..cover = .7;
      await key(tester, LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        tester.getSize(find.byType(Gauges)).width,
        closeTo(284 * scale, 1),
      );
      expect(tester.takeException(), isNull);
      await key(tester, LogicalKeyboardKey.escape);
    }
    rust.playback._stage.showMomentum = false;
    await key(tester, LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(Gauges), findsNothing);
  });

  testWidgets('dificuldade e tamanho dos mostradores em Configurações', (
    tester,
  ) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit4);
    await tester.tap(find.text('Volumes ao abrir'));
    await tester.pumpAndSettle();
    Future<void> next(String label) async {
      final row = find.widgetWithText(SettingRow, label);
      await tester.scrollUntilVisible(
        row,
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(
        find.descendant(
          of: row,
          matching: find.byIcon(Icons.chevron_right_rounded),
        ),
      );
      await tester.pumpAndSettle();
    }

    await next('Dificuldade dos mostradores');
    await next('Tamanho dos mostradores');
    expect(rust.asked, ['dificuldade medium', 'gaugeScale 1.4']);
  });

  testWidgets('medidor de embalo desligado some do canto e do resultado', (
    tester,
  ) async {
    rust.stage.showMomentum = false;
    await sing(tester);
    expect(find.byType(Gauges), findsNothing);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.textContaining('Maior embalo'), findsNothing);
  });

  testWidgets('tudo cabe na tela em todos os idiomas', (tester) async {
    for (final (language, _) in languages) {
      setLanguage(language);
      await start(tester);
      // Da música a "Quem vai cantar?", com tom e andamento mudados à vista.
      await key(tester, LogicalKeyboardKey.enter);
      expect(tester.takeException(), isNull, reason: language);
      await key(tester, LogicalKeyboardKey.numpadAdd);
      await key(tester, LogicalKeyboardKey.comma);
      await key(tester, LogicalKeyboardKey.enter);
      expect(find.text(tr.whoSings), findsOneWidget, reason: language);
      expect(tester.takeException(), isNull, reason: language);
      for (final digit in [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit3,
        LogicalKeyboardKey.digit4,
      ]) {
        await go(tester, digit);
        expect(tester.takeException(), isNull);
      }
      for (var i = 0; i < 7; i++) {
        await key(tester, LogicalKeyboardKey.arrowDown);
        expect(tester.takeException(), isNull);
      }
      await key(tester, LogicalKeyboardKey.arrowDown);
      await tester.pumpWidget(const SizedBox());
    }
    setLanguage('en');
    expect(points(8940), '8,940');
    setLanguage('de');
    expect(points(8940), '8.940');
    expect(languageOf('pt_BR'), 'pt');
    expect(languageOf('uk-UA'), 'uk');
    expect(languageOf('ja_JP'), 'en');
    setLanguage('pt');
  });

  testWidgets('avisa o microfone ligado agora', (tester) async {
    await start(tester);
    rust
      ..revision = BigInt.one
      ..microphones = ['Microfone USB', 'Fone'];
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Ligado: Fone'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.f11);
    expect(rust.asked, ['tela cheia true', 'fullScreen true']);
  });

  testWidgets('Ko-fi discreto em Aparência e idioma', (tester) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit4);
    for (var i = 0; i < 6; i++) {
      await key(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(find.text('Apoiar o projeto'), findsOneWidget);
    await tester.tap(find.text('Ko-fi'));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'site ${Site.koFi}');
  });

  testWidgets('Ko-fi só com o ícone ao lado da versão', (tester) async {
    await start(tester);
    expect(find.byTooltip('Apoiar o projeto'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ko-fi')));
    await tester.pumpAndSettle();
    expect(rust.asked.last, 'site ${Site.koFi}');
  });

  testWidgets('cadastro escolhe o país da bandeira', (tester) async {
    await start(tester);
    for (var i = 0; i < 2; i++) {
      await key(tester, LogicalKeyboardKey.enter);
    }
    await key(tester, LogicalKeyboardKey.keyC);
    expect(find.text('País'), findsOneWidget);
    await tester.tap(find.text('País'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'portu');
    await tester.pump();
    await tester.tap(find.text('Portugal'));
    await tester.pumpAndSettle();
    expect(find.text('Portugal'), findsOneWidget);
    expect(find.byTooltip('Portugal'), findsOneWidget);
  });

  testWidgets('novo usuário só com conta, explicando várias contas', (
    tester,
  ) async {
    rust.all = [];
    await start(tester);
    for (var i = 0; i < 2; i++) {
      await key(tester, LogicalKeyboardKey.enter);
    }
    expect(find.text('Trazer meus dados'), findsNothing);
    await key(tester, LogicalKeyboardKey.keyN);
    expect(find.textContaining('várias pessoas podem ficar'), findsOneWidget);
    expect(find.text('Nome'), findsNothing);
    // Criar conta é o botão escolhido: Enter abre o cadastro.
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.textContaining('várias pessoas podem ficar'), findsNothing);
    expect(find.text('Senha'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.keyN);
    await tester.tap(find.text('Entrar com uma conta').last);
    await tester.pumpAndSettle();
    expect(find.text('Senha'), findsOneWidget);
  });

  testWidgets('Voz e efeitos: ouvir com os efeitos até sair da categoria', (
    tester,
  ) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit4);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(find.text('Ouvir minha voz com os efeitos'), findsOneWidget);
    expect(find.text('Ouvindo a sua voz'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowRight);
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(_listens.last, 'true true');
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(_listens.last, 'false false');
    // Em Áudio o medidor voltou (0.16).
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(find.text('Ouvindo a sua voz'), findsOneWidget);
  });

  testWidgets('modo de som', (tester) async {
    Future<void> choose(SoundMode m, List<String> drivers) async {
      rust
        ..sound = m
        ..drivers = drivers;
      SettingsScreen.forgetCategory();
      await tester.pumpWidget(const SizedBox());
      await start(tester);
      await go(tester, LogicalKeyboardKey.digit4);
    }

    await choose(SoundMode.shared, []);
    // A barra, o interruptor de ouvir e só então o resto, como nas outras categorias.
    double top(String text) => tester.getTopLeft(find.text(text).first).dy;
    expect(top('Ouvir o microfone no fone'), lessThan(top('Modo de som')));
    expect(top('Modo de som'), lessThan(top('Microfone')));
    expect(find.text('Tamanho do bloco'), findsNothing);
    await choose(SoundMode.asio, []);
    expect(find.text('Baixar o ASIO4ALL'), findsOneWidget);
    expect(find.text('Tamanho do bloco'), findsNothing);
    // Instalado com a tela aberta: ela percebe.
    rust.drivers = ['ASIO4ALL v2'];
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Baixar o ASIO4ALL'), findsNothing);
    expect(find.text('128 amostras'), findsOneWidget);
    await tester.tap(find.text('Abrir'));
    await tester.pump();
    expect(rust.asked, contains('painel'));
    // O modo que não abre não ocupa os aparelhos com outro: avisa e tenta de novo sozinho.
    rust.soundOpens = false;
    await choose(SoundMode.asio, ['ASIO4ALL v2']);
    expect(find.text('O modo de som não abriu'), findsNWidgets(2));
    rust.soundOpens = true;
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('O modo de som não abriu'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test('números e nomes', () {
    expect(
      (points(940), points(8940), points(10000)),
      ('940', '8.940', '10.000'),
    );
    expect((clock(222.9), clock(double.nan)), ('3:42', '0:00'));
    expect((Avatar.initials('lia'), Avatar.initials('Tio Zé')), ('LI', 'TZ'));
  });

  testWidgets('com o retorno ligado, o Continuar inteiro recebe o clique', (
    tester,
  ) async {
    rust.stage.monitor = true;
    tester.view
      ..physicalSize = const Size(1100, 620)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const KaraOQueApp());
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.enter);
    expect(tester.takeException(), isNull);
    final button = find.ancestor(
      of: find.text('Continuar').last,
      matching: find.byType(InkWell),
    );
    final r = tester.getRect(button.first);
    await tester.tapAt(Offset(r.center.dx, r.bottom - 2));
    await key(tester, LogicalKeyboardKey.shiftLeft);
    expect(find.text('Quem vai cantar?'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.stage.done, contains('sing false'));
    // G desce o volume da voz na caixa (100% -> 80%), Shift+G volta.
    await key(tester, LogicalKeyboardKey.keyG);
    expect(find.text('Sua voz na caixa: 80%'), findsOneWidget);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await key(tester, LogicalKeyboardKey.keyG);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(
      rust.stage.done,
      containsAllInOrder(['monitor true -1.9', 'monitor true 0.0']),
    );
    await tester.pump(const Duration(seconds: 2));
    await key(tester, LogicalKeyboardKey.escape);
  });

  testWidgets('o aviso do UVR que faltou: instalar ou não lembrar mais', (
    tester,
  ) async {
    rust.uvrReminder = true;
    await start(tester);
    expect(
      find.text('O Ultimate Vocal Remover 6 não foi instalado'),
      findsOneWidget,
    );
    await tester.tap(find.text('Instalar o UVR'));
    await tester.pumpAndSettle();
    expect(find.text('Baixar e instalar'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(rust.asked, isNot(contains('esquecer o UVR')));

    await tester.pumpWidget(const SizedBox());
    await start(tester);
    await tester.tap(find.text('Não lembrar mais'));
    await tester.pumpAndSettle();
    expect(rust.asked, contains('esquecer o UVR'));
    expect(
      find.text('O Ultimate Vocal Remover 6 não foi instalado'),
      findsNothing,
    );
  });

  testWidgets('a voz de um arquivo no lugar do microfone', (tester) async {
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const KaraOQueApp());
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.enter);
    final row = find.ancestor(
      of: find.text('Voz de um arquivo no lugar do microfone (teste)'),
      matching: find.byType(Row),
    );
    await tester.tap(
      find.descendant(of: row.first, matching: find.byType(Switch)),
    );
    await tester.pumpAndSettle();
    expect(rust.stage.done, contains(r'voz D:\teste\voz.wav'));
    expect(find.text('voz.wav'), findsOneWidget);
    await tester.tap(find.text('Continuar').last);
    await key(tester, LogicalKeyboardKey.shiftLeft);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Teste: voz de voz.wav (não salva)'), findsOneWidget);
    expect(rust.stage.done, contains('sing false'));
    await key(tester, LogicalKeyboardKey.keyG);
    expect(find.text('Voz do arquivo: 80%'), findsOneWidget);
    expect(rust.stage.done, contains('volume da voz 0.8'));
    await tester.pump(const Duration(seconds: 2));
    rust.stage.voice = null;
    await key(tester, LogicalKeyboardKey.escape);
  });

  testWidgets('ouvir a sessão de outra pessoa pelo placar mundial', (
    tester,
  ) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await key(tester, LogicalKeyboardKey.keyO);
    expect(find.byTooltip('Ouvir esta sessão'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.keyO);
    expect(board.asked, ['ouve 41']);
    expect(rust.asked, ['ouve ze_voz a']);
    // Não se exporta a voz dos outros, e os ajustes daqui não mudam os da pessoa que ouve.
    await key(tester, LogicalKeyboardKey.keyE);
    expect(find.text('Exportar'), findsNothing);
    expect(find.text('exportar'), findsNothing);
    await key(tester, LogicalKeyboardKey.numpadAdd);
    await key(tester, LogicalKeyboardKey.pageUp);
    expect(rust.playback.done, contains('true 4 0'));
    expect(rust.playback.done, isNot(contains('guarda o ganho')));
    await key(tester, LogicalKeyboardKey.escape);
    expect(rust.voice.gain, 3);
    // Volta na mesma música do placar. O clique nos fones faz o mesmo.
    expect(find.text('ze_voz'), findsOneWidget);
    await tester.tap(find.byTooltip('Ouvir esta sessão'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(board.asked.length, 2);
    await key(tester, LogicalKeyboardKey.escape);
    // Quem cantou tirou a sessão.
    board.failure = OnlineProblem.gone;
    await key(tester, LogicalKeyboardKey.keyO);
    expect(
      find.text('Quem cantou não deixa mais ouvir esta sessão'),
      findsOneWidget,
    );
    // Música sem sessão liberada.
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.keyO);
    expect(
      find.text('Ninguém deixou ouvir uma sessão desta música ainda'),
      findsOneWidget,
    );
  });

  testWidgets('ouvir uma escala que não está aqui: cria e toca', (
    tester,
  ) async {
    rust
      ..songOfHash = null
      ..heardScale = true;
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await key(tester, LogicalKeyboardKey.keyO);
    await tester.tap(find.byTooltip('Ouvir esta sessão').first);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    const title = 'Escala Dó3 Maior - Sobe e desce - 0,8s';
    expect(rust.asked, [
      'sem lembrar',
      'escala Escalas de treino | $title | 12',
      'ouve ze_voz $title',
    ]);
    expect(find.text('Você não tem esta música'), findsNothing);
    await key(tester, LogicalKeyboardKey.escape);
  });

  testWidgets('ouvir uma sessão sem ter a música', (tester) async {
    rust
      ..songOfHash = null
      ..usdbSaved = 'fulano';
    board
      ..two = true
      ..usdb = 777;
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await key(tester, LogicalKeyboardKey.keyO);
    // Duas pessoas: pergunta de quem.
    await key(tester, LogicalKeyboardKey.keyO);
    expect(find.text('Ouvir quem?'), findsOneWidget);
    await tester.tap(find.textContaining('lia ·'));
    await tester.pumpAndSettle();
    expect(board.asked, ['ouve 42']);
    expect(find.text('Você não tem esta música'), findsOneWidget);
    // Só a voz.
    await tester.tap(find.text('Ouvir só a voz'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(rust.asked.last, 'ouve ze_voz null');
    expect(
      find.text('Só a voz: a música não está neste computador'),
      findsOneWidget,
    );
    await key(tester, LogicalKeyboardKey.escape);
    // Sem o número da versão, não há como baixar a certa.
    board.usdb = null;
    await tester.tap(find.byTooltip('Ouvir esta sessão').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('não diz qual versão'), findsOneWidget);
    expect(find.textContaining('ninguém compartilhou'), findsOneWidget);
    expect(find.text('Baixar a música'), findsNothing);
    expect(find.text('Buscar no USDB'), findsNothing);
  });

  testWidgets('ouvir uma sessão: baixa a música ali mesmo e abre', (
    tester,
  ) async {
    UsdbItem item(UsdbItemState state, {AppError? error}) => UsdbItem(
      id: 777,
      artist: 'Banda Aurora',
      title: 'Luz de Neon',
      file: 'a.txt',
      state: state,
      error: error,
      wait: 9,
    );
    Future<void> pump() async {
      for (var i = 0; i < 14; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    rust
      ..songOfHash = null
      ..fetching = [item(UsdbItemState.downloading)];
    board.usdb = 777;
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await key(tester, LogicalKeyboardKey.keyO);
    Future<void> download() async {
      await tester.tap(find.byTooltip('Ouvir esta sessão').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Baixar a música'));
      await pump();
    }

    // Sem login no USDB: pede ali mesmo e continua.
    await download();
    expect(find.text('Entre no USDB para baixar a música'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'fulano');
    await tester.enterText(find.byType(TextField).last, 'senha');
    await tester.tap(find.text('Entrar').last);
    await pump();
    // A primeira vez: o aviso de direitos e o que falta baixar.
    while (find.text('Continuar').evaluate().isNotEmpty) {
      await tester.tap(find.text('Continuar').last);
      await pump();
    }
    expect(rust.asked, contains('usdb fila 777 para ouvir'));
    expect(find.text('Aguardando o site (9 s)'), findsOneWidget);
    // Falhou: diz o motivo e deixa tentar de novo.
    rust.usdbItems[0] = item(
      UsdbItemState.failed,
      error: const AppError(problem: Problem.downloadFailed),
    );
    await pump();
    expect(find.text('Aguardando o site (9 s)'), findsNothing);
    await tester.tap(find.text('Tentar de novo'));
    await pump();
    while (find.text('Continuar').evaluate().isNotEmpty) {
      await tester.tap(find.text('Continuar').last);
      await pump();
    }
    expect(find.text('Aguardando o site (9 s)'), findsOneWidget);
    // Pronta, com as mesmas notas: a sessão abre sozinha.
    rust
      ..songOfHash = 'a'
      ..usdbItems[0] = item(UsdbItemState.ready);
    await pump();
    expect(find.text('Preparando a música'), findsNothing);
    expect(rust.asked.last, 'ouve ze_voz a');
    await key(tester, LogicalKeyboardKey.escape);
    // Já está no PC, mas com outras notas: só a voz.
    rust
      ..songOfHash = null
      ..fetching = const [];
    await download();
    while (find.text('Continuar').evaluate().isNotEmpty) {
      await tester.tap(find.text('Continuar').last);
      await pump();
    }
    expect(find.textContaining('não é a mesma versão'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
    await tester.tap(find.text('Ouvir só a voz'));
    await pump();
    expect(rust.asked.last, 'ouve ze_voz null');
    await key(tester, LogicalKeyboardKey.escape);
  });

  testWidgets('ouvir uma música criada por alguém: monta do .txt e abre', (
    tester,
  ) async {
    PrepStatus now(PrepState state, [AppError? error]) => PrepStatus(
      rows: [
        PrepRow(
          txt: r'D:\Para baixar\a.txt',
          artist: 'Banda Aurora',
          title: 'Luz de Neon',
          state: state,
          step: state == PrepState.working ? PrepStep.separating : null,
          error: error,
        ),
      ],
      step: PrepStep.separating,
      running: state == PrepState.working,
    );
    Future<void> pump() async {
      for (var i = 0; i < 14; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> go2() async {
      await pump();
      while (find.text('Continuar').evaluate().isNotEmpty) {
        await tester.tap(find.text('Continuar').last);
        await pump();
      }
    }

    rust.songOfHash = null;
    board.txt = 'notas';
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await key(tester, LogicalKeyboardKey.keyO);
    await tester.tap(find.byTooltip('Ouvir esta sessão').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Quem criou esta música'), findsOneWidget);
    rust.prep = now(PrepState.working);
    await tester.tap(find.text('Baixar a música'));
    await go2();
    // Não passa pelo USDB.
    expect(find.text('Entre no USDB para baixar a música'), findsNothing);
    expect(
      rust.asked,
      containsAllInOrder(['recebe notas h-a', 'prepara a.txt']),
    );
    rust.prep = now(
      PrepState.failed,
      const AppError(problem: Problem.downloadFailed),
    );
    await pump();
    rust.prep = now(PrepState.working);
    await tester.tap(find.text('Tentar de novo'));
    await go2();
    expect(rust.asked.where((a) => a == 'prepara a.txt').length, 2);
    rust
      ..songOfHash = 'a'
      ..prep = now(PrepState.done);
    await pump();
    expect(rust.asked.last, 'ouve ze_voz a');
    await key(tester, LogicalKeyboardKey.escape);
  });

  testWidgets('compartilhar o .txt depois, e tirar do ar', (tester) async {
    const ask = 'Deixar outras pessoas cantarem esta música?';
    Online.instance.accounts.value = const [
      OnlineAccount('u-1', 'ze_voz', 'ze@teste'),
    ];
    addTearDown(() => Online.instance.accounts.value = const []);
    rust
      ..target = 10
      ..made = 'notas'
      ..afterSend = UploadStatus.sent;
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.tab);
    // Pelo Histórico, a mesma janela; sem a caixa marcada, só a nota.
    await key(tester, LogicalKeyboardKey.keyO);
    await tester.tap(find.text('Compartilhar também as notas e a letra'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compartilhar'));
    await tester.pumpAndSettle();
    expect(rust.asked, ['envia 1']);
    expect(board.asked, isEmpty);
    // Mudou de ideia: no placar mundial. O Enter compartilha.
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.keyO);
    expect(find.text('Notas e letra'), findsOneWidget);
    await tester.tap(find.text('Compartilhar'));
    await tester.pumpAndSettle();
    expect(find.text(ask), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(board.asked, ['notas u-1 h-a']);
    expect(find.text('Compartilhar'), findsNothing);
    await tester.tap(find.text('Parar de compartilhar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Parar de compartilhar').last);
    await tester.pumpAndSettle();
    expect(board.asked.last, 'fora u-1 h-a');
    expect(find.text('Compartilhar'), findsOneWidget);
    // Uma música que não foi criada aqui, ou um servidor sem essa parte: nem pergunta.
    board.txts = null;
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(find.text('Compartilhar'), findsNothing);
  });

  testWidgets('enviar pelo Histórico pede autorização', (tester) async {
    rust.target = 10;
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.tab);
    // Sem o sim, não vai nada.
    await key(tester, LogicalKeyboardKey.keyO);
    expect(find.text('Enviar esta sessão ao placar mundial?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(rust.asked, isEmpty);
    rust.afterSend = UploadStatus.sent;
    await key(tester, LogicalKeyboardKey.keyO);
    await tester.tap(find.text('Compartilhar'));
    await tester.pumpAndSettle();
    expect(rust.asked, ['envia 1']);
    expect(find.byIcon(Icons.cloud_done_outlined), findsOneWidget);
    // Já enviada: só diz isso. Tirar fica no placar mundial.
    await key(tester, LogicalKeyboardKey.keyO);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Tirar'), findsNothing);
    // Sem gravação: explica, sem perguntar.
    rust.upload = UploadStatus.noRecording;
    await tester.pumpWidget(const SizedBox());
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await key(tester, LogicalKeyboardKey.keyO);
    expect(find.textContaining('Sem gravação: a nota só vai'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('tirar do placar mundial só as próprias sessões', (tester) async {
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    await key(tester, LogicalKeyboardKey.keyO);
    // Ninguém com login: nada a tirar.
    expect(find.text('ze_voz'), findsOneWidget);
    expect(find.text('Tirar'), findsNothing);
    await key(tester, LogicalKeyboardKey.delete);
    expect(find.textContaining('Você não tem sessão desta'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    final accounts = Online.instance.accounts;
    accounts.value = const [OnlineAccount('u-9', 'Lia', 'l@x.y')];
    addTearDown(() => accounts.value = const []);
    board.two = true;
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit3);
    // Só na linha da Lia, e o Enter cai no "Cancelar".
    expect(find.text('ze_voz'), findsOneWidget);
    expect(find.text('Tirar'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.delete);
    expect(find.text('Tirar esta sessão do placar mundial?'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    expect(board.asked, isEmpty);
    await tester.tap(find.text('Tirar'));
    await tester.pumpAndSettle();
    board.two = false;
    await tester.tap(find.text('Tirar').last);
    await tester.pumpAndSettle();
    expect(board.asked, ['tira u-9 42']);
    expect(find.text('A sessão saiu do placar mundial'), findsOneWidget);
    expect(find.text('Tirar'), findsNothing);
  });

  /// Do cantor com conta ao resultado.
  Future<void> resultOfBia(WidgetTester tester) async {
    rust.all = [
      const Singer(
        id: 5,
        name: 'bia',
        sessions: 1,
        online: 'bia',
        account: 'u-1',
        guest: false,
      ),
    ];
    final accounts = Online.instance.accounts;
    accounts.value = const [OnlineAccount('u-1', 'bia', 'b@x.y')];
    addTearDown(() => accounts.value = const []);
    await sing(tester);
    rust.stage
      ..t = 20
      ..ended = true;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('vai sem perguntar: avisa e leva às opções', (tester) async {
    rust
      ..auto = true
      ..kept['u-1'] = const Sharing(voice: true, txt: true)
      ..stage.saveUpload = UploadStatus.ready;
    await resultOfBia(tester);
    expect(
      find.text('Vai ao placar mundial com a sua voz, sem perguntar.'),
      findsOneWidget,
    );
    // Quem foi mudar isso não quer mandar esta: só salva.
    await key(tester, LogicalKeyboardKey.keyA);
    await tester.pumpAndSettle();
    expect(rust.stage.done, contains('sem envio automático'));
    expect(rust.asked, isNot(contains('envia 7')));
    // O que a conta mandou lembrar sai com um clique.
    await tester.tap(find.text('Voltar a perguntar'));
    await tester.pumpAndSettle();
    expect(rust.kept['u-1'], const Sharing(voice: false));
    expect(find.text('Voltar a perguntar'), findsNothing);
    // Uma opção só para todas as contas; ligar pede a autorização e liga a gravação.
    expect(find.text('Enviar todas as notas sozinho'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(rust.auto, isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.enter);
    expect(rust.auto, isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Autorizar'));
    await tester.pumpAndSettle();
    expect(rust.auto, isTrue);
    expect(rust.asked.last, 'record true');
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('o email novo aparece sem reiniciar', (tester) async {
    rust.all = [
      const Singer(
        id: 5,
        name: 'bia',
        sessions: 1,
        online: 'bia',
        account: 'u-1',
        guest: false,
      ),
    ];
    final accounts = Online.instance.accounts;
    accounts.value = const [OnlineAccount('u-1', 'bia', 'velho@x.y')];
    addTearDown(() => accounts.value = const []);
    await start(tester);
    await go(tester, LogicalKeyboardKey.digit4);
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.arrowUp);
    await tester.tap(find.text('Usuários'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar conta'));
    await tester.pumpAndSettle();
    expect(find.text('velho@x.y'), findsOneWidget);
    accounts.value = const [OnlineAccount('u-1', 'bia', 'novo@x.y')];
    await tester.pumpAndSettle();
    expect(find.text('novo@x.y'), findsOneWidget);
    expect(find.textContaining('novo@x.y ·'), findsOneWidget);
    expect(find.textContaining('velho@x.y'), findsNothing);
  });
}

/// O placar mundial sem servidor.
class _Board implements OnlineReader {
  @override
  Future<List<OnlineSong>> board() async => const [
    OnlineSong('h-a', 'Banda Aurora', 'Luz de Neon', 2, 'ze_voz', 9120, 'BR'),
    OnlineSong('h-x', 'Outra Banda', 'Fora da Biblioteca', 1, 'lia', 7000),
  ];

  @override
  Future<List<OnlinePlace>> top(String songHash) async => [
    OnlinePlace(
      'ze_voz',
      9120,
      0,
      DateTime(2026, 12, 20, 20, 30),
      'BR',
      41,
      songHash == 'h-a',
    ),
    if (two)
      OnlinePlace('lia', 8000, 0, DateTime(2026, 12, 20), null, 42, true),
  ];

  /// Duas pessoas deixaram ouvir a mesma música.
  bool two = false;

  /// As notas de [places] têm a voz.
  bool voice = false;

  /// Número da música no USDB que veio com a sessão.
  int? usdb;
  OnlineProblem? failure;
  final asked = <String>[];

  @override
  Future<Heard> hear(int score) async {
    if (failure case final f?) throw OnlineError(f);
    asked.add('ouve $score');
    return Heard(
      SharedSession(
        score: score,
        username: 'ze_voz',
        points: 9120,
        sungAt: '2026-12-20T20:30:00',
        artist: 'Banda Aurora',
        title: 'Luz de Neon',
        chart: '',
      ),
      'h-a',
      usdb,
    );
  }

  @override
  Future<void> withdraw(String account, int score) async {
    if (failure case final f?) throw OnlineError(f);
    asked.add('tira $account $score');
  }

  /// O `.txt` que alguém compartilhou.
  String? txt;
  Set<String>? txts = {};

  @override
  Future<Set<String>?> sharedTxts(String account) async => txts;

  @override
  Future<void> shareTxt(String account, String songHash, String? txt) async {
    asked.add('${txt ?? 'fora'} $account $songHash');
    txts = {if (txt != null) songHash};
  }

  @override
  Future<String?> songTxt(String songHash) async => txt;

  @override
  Future<List<OnlineRank>> places(String songHash, List<String> names) async =>
      [
        for (final n in names)
          OnlineRank(
            31,
            OnlinePlace(n, 5012, 0, DateTime(2026, 12, 20), null, 50, voice),
          ),
      ];
}
