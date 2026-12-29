import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kara_o_que/screens/create.dart';
import 'package:kara_o_que/screens/create_draft.dart';
import 'package:kara_o_que/screens/create_song.dart';
import 'package:kara_o_que/screens/criteria.dart';
import 'package:kara_o_que/screens/editor.dart';
import 'package:kara_o_que/screens/editor_model.dart';
import 'package:kara_o_que/src/rust/api.dart';
import 'package:kara_o_que/src/rust/api/create.dart';
import 'package:kara_o_que/src/rust/frb_generated.dart';
import 'package:kara_o_que/texts.dart';
import 'package:kara_o_que/theme.dart';
import 'package:kara_o_que/widgets.dart';
import 'package:material_ui/material_ui.dart';

NoteBox box(
  double start,
  double end,
  int pitch,
  String text, {
  bool wordEnd = false,
  bool lineStart = false,
  BoxKind kind = BoxKind.normal,
}) => NoteBox(
  start: start,
  end: end,
  pitch: pitch,
  text: text,
  kind: kind,
  wordEnd: wordEnd,
  lineStart: lineStart,
);

final program = [
  box(1, 1.5, 0, 'lua', wordEnd: true, lineStart: true),
  box(1.6, 2, 2, 'che', lineStart: false),
  box(2, 2.4, 4, 'ia', wordEnd: true),
  box(3, 3.5, 5, 'mar', wordEnd: true, lineStart: true),
  box(3.6, 4.4, 7, 'a', kind: BoxKind.golden),
  box(4.4, 5, 5, '~', wordEnd: true),
  box(5.4, 6, 4, 'zul', wordEnd: true, kind: BoxKind.freestyle),
];

class _Editor extends Fake implements Editor {
  List<NoteBox>? hand;
  final saved = <List<NoteBox>?>[];
  final chosen = <(int, int?)>[];
  double t = 0;
  bool playing = false;
  double speed = 1;
  double? kept;

  /// Uma música de fora, só com a música inteira.
  bool outside = false;

  @override
  void dispose() {}

  @override
  Future<EditorData> data() async {
    final pitch = Float32List(2000)..fillRange(0, 2000, double.nan);
    for (final n in program) {
      for (var i = (n.start * 100).round(); i < n.end * 100; i++) {
        pitch[i] = n.pitch + .3 * math.sin(i / 3);
      }
    }
    return EditorData(
      step: .01,
      pitch: pitch,
      sure: Float32List(2000)..fillRange(0, 2000, .9),
      minSure: .5,
      levelDb: Float32List.fromList([
        for (var i = 0; i < 2000; i++) -30 + 20 * math.sin(i / 40),
      ]),
      gateDb: -45,
      program: program,
      hand: hand,
      doubts: [
        Doubt(
          syllable: 3,
          text: 'mar',
          start: 3,
          end: 3.5,
          reasons: const [DoubtReason.unsure],
          options: Int32List.fromList([5, 3]),
        ),
      ],
      recognised: const [
        RecognisedPart(start: 3.7, end: 4.3, what: Recognised.vibrato),
      ],
      melodies: const [MelodyLine(start: 1, end: 2.4, group: 1, voted: 1)],
      needle: 0,
      hasMusic: true,
      hasVoice: !outside,
      outside: outside,
    );
  }

  @override
  Future<EditorWave?> wave() async {
    List<double> bars(double by) => [
      for (var i = 0; i < 600; i++) .5 + .5 * math.sin(i / by),
    ];
    return EditorWave(
      seconds: 200,
      voice: Float32List.fromList([for (final v in bars(9)) v * .6]),
      music: Float32List.fromList(bars(31)),
    );
  }

  @override
  Future<void> save({List<NoteBox>? notes}) async {
    saved.add(notes);
    hand = notes;
  }

  @override
  Future<void> choose({required int syllable, int? pitch}) async =>
      chosen.add((syllable, pitch));

  @override
  void hear({required List<NoteBox> notes}) {}

  @override
  void play() => playing = true;

  @override
  void pause() => playing = false;

  @override
  void seek({required double t}) => this.t = t;

  @override
  void setSpeed({required double speed}) => this.speed = speed;

  @override
  void setVolumes({
    required double voice,
    required double music,
    required double notes,
  }) {}

  @override
  EditorNow? now() => EditorNow(t: t, playing: playing, lost: false);

  @override
  Future<void> keepNeedle({required double t}) async => kept = t;
}

class _Rust extends Fake implements RustLibApi {
  final editor = _Editor();
  final done = <String>[];
  List<CreateRow> rows = const [];
  CreateStage stage = CreateStage.ready;
  List<Criterion> criteria = const [];
  NewSong? made;
  bool inDatabase = true;
  Completer<void>? wait;
  String? options;

  @override
  Future<Editor> crateApiCreateEditorOpen({required String dir}) async =>
      editor;

  @override
  Future<Editor> crateApiCreateEditorOpenTxt({
    required String txt,
    required String mark,
  }) async {
    done.add('open $txt $mark');
    return editor..outside = true;
  }

  /// Falso = o vídeo ainda não foi baixado.
  bool hasAudio = true;

  @override
  Future<Editor> crateApiCreateEditorListen({required String dir}) async {
    if (!hasAudio) throw const AppError(problem: Problem.musicMissing);
    done.add('listen $dir');
    return editor;
  }

  @override
  Future<String?> crateApiCreateEditorOptions() async => options;

  @override
  Future<void> crateApiCreateKeepEditorOptions({
    required String options,
  }) async => this.options = options;

  @override
  List<CreateRow> crateApiCreateCreateStatus() => rows;

  @override
  Future<CreateHome> crateApiCreateCreateHome() async => CreateHome(
    uvr: true,
    englishBytes: BigInt.from(1262055246),
    portugueseBytes: BigInt.from(1262122456),
    orderBytes: BigInt.from(1617824864),
    songs: [
      CreateCard(
        dir: 'a',
        title: 'Lua cheia',
        artist: 'Banda',
        stage: stage,
        outdated: true,
        corrected: true,
      ),
    ],
    changedCriteria: 1,
    noticeSeen: true,
  );

  @override
  Future<CreateSong> crateApiCreateCreatedSong({required String dir}) async =>
      CreateSong(
        dir: dir,
        txt: 'a.txt',
        title: 'Lua cheia',
        artist: 'Banda',
        stage: stage,
        language: 'pt',
        languageAuto: false,
        written: 'lua cheia\nmar azul',
        lyrics: 'lua cheia\nmar azul',
        changedLyrics: const [],
        changedNotes: const [Changed(key: 'min_piece', was: .1, now: .2)],
        newRules: false,
        corrected: true,
        canSeparate: true,
      );

  @override
  Future<List<Criterion>> crateApiCreateCreateCriteria() async => criteria;

  @override
  Future<bool> crateApiCreateSetCriterion({
    required String key,
    required double value,
  }) async {
    done.add('$key=$value');
    return true;
  }

  @override
  Future<VideoInfo> crateApiCreateReadVideo({required String link}) async =>
      const VideoInfo(
        videoTitle: 'Banda - Lua cheia (Clipe)',
        title: 'Lua cheia',
        artist: 'Banda',
        seconds: 200,
      );

  @override
  Future<FoundLyrics?> crateApiCreateFindLyrics({
    required String artist,
    required String title,
    double? seconds,
  }) async {
    await wait?.future;
    if (!inDatabase) return null;
    return const FoundLyrics(
      text: 'lua cheia\nmar azul',
      artist: 'Banda',
      title: 'Lua cheia',
      album: 'Disco',
      seconds: 230,
      sameLength: false,
    );
  }

  @override
  String? crateApiCreateGuessLanguage({required String lyrics}) => 'pt';

  @override
  Future<void> crateApiCreateAnalyseSong({
    required String dir,
    String? lyrics,
    String? language,
  }) async => done.add('analyse $dir ${lyrics?.length} $language');
}

void main() {
  late _Rust rust;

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
    CreateScreen.forget();
    rust = _Rust();
    RustLib.initMock(api: rust);
  });
  tearDown(RustLib.dispose);

  Future<void> show(WidgetTester tester, Widget child) async {
    tester.view
      ..physicalSize = const Size(1280, 760)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: palcoTheme(),
        builder: (_, child) => StageScale(child: child!),
        home: Scaffold(body: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Imagens para olhar: KOQ_SEE=pasta.
  Future<void> see(WidgetTester tester, String name) async {
    final folder = Platform.environment['KOQ_SEE'];
    if (folder == null) return;
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(Uri.file('$folder/$name.png', windows: true)),
    );
  }

  Widget list({void Function(CreateSong)? onEdit}) => Row(
    children: [
      const SizedBox(width: 250),
      Expanded(
        child: CreateScreen(
          english: false,
          onEdit: onEdit ?? (_) {},
          onSing: (txt) => rust.done.add('sing $txt'),
          onBack: () => rust.done.add('back'),
        ),
      ),
    ],
  );

  Future<void> editor(WidgetTester tester) => show(
    tester,
    EditorScreen(
      dir: 'a',
      title: 'Banda - Lua cheia',
      onBack: () => rust.done.add('back'),
    ),
  );

  /// Onde uma nota está na tela.
  Offset at(WidgetTester tester, double t, double pitch) {
    final roll = tester.getRect(find.byKey(const ValueKey('editor-roll')));
    final span = math.max(8, 8 * roll.width / 1130);
    // A mais grave é 0, e a mais aguda 7: de -3 a 15.
    const low = -3, high = 15;
    return Offset(
      roll.left + t / span * roll.width,
      roll.top + (roll.height - 56) * (1 - (pitch - low) / (high - low)),
    );
  }

  test('folha de notas: dividir, juntar, apagar, criar e desfazer', () {
    final s = NoteSheet(program, program, 20)..selected = 0;
    expect(s.corrected, isFalse);
    var before = s.snapshot();
    expect(s.split(1.2), isNull);
    s.commit(before);
    expect([s.notes[0].end, s.notes[1].start], [1.2, 1.2]);
    expect([s.notes[0].wordEnd, s.notes[1].wordEnd], [false, true]);
    expect(s.notes[1].text, '~');
    before = s.snapshot();
    expect(s.joinNext(), isNull);
    s.commit(before);
    expect(s.corrected, isFalse);
    expect(s.undo() && s.undo(), isTrue);
    expect(s.undo(), isFalse);
    expect(s.notes.length, program.length);

    // A frase seguinte não se junta a esta.
    s.selected = 2;
    expect(s.joinNext(), tr.edNextPhrase);
    s.selected = 3;
    expect(s.joinPrevious(), tr.edThisPhrase);
    // Apagar a primeira da frase passa o começo para a seguinte.
    expect(s.remove(), isNull);
    expect(s.notes[3].lineStart, isTrue);
    expect(s.replaced.map((n) => n.text), ['mar']);
    s.restore(s.program[3]);
    expect(s.notes[3].text, 'mar');
    expect(s.corrected, isFalse);

    expect(s.insert(2.45, 3), isNull);
    expect([s.note!.start, s.note!.end], [2.45, 2.75]);
    expect(s.insert(2.42, 3), tr.edNoRoom);
  });

  test('folha de notas: arrastar não passa por cima das vizinhas', () {
    final s = NoteSheet(program, program, 20);
    s.moveTo(1, 0, .4);
    expect([s.notes[1].start, s.notes[1].end], [1.5, 1.9]);
    s.endAt(1, 9);
    expect(s.notes[1].end, 2);
    s.startAt(1, 9);
    expect(s.notes[1].start, closeTo(1.96, 1e-9));
  });

  test('máscara: alturas transpostas ou iguais, e durações', () {
    final s = NoteSheet(program, program, 20)..group = {0, 1, 2};
    expect(s.copyMask(), 3);
    s.mask!
      ..at = 3
      ..pitch = 5;
    expect(s.applyMask(times: false), 3);
    expect([for (final n in s.notes.skip(3).take(3)) n.pitch], [5, 7, 9]);
    s.mask!.keepPitch = true;
    s.applyMask(times: true);
    expect([for (final n in s.notes.skip(3).take(3)) n.pitch], [0, 2, 4]);
    expect(s.notes[4].start, closeTo(3.6, 1e-9));
    expect(s.notes[5].end, closeTo(4.4, 1e-9));
  });

  test('tom da música', () {
    final scale = [0, 2, 4, 5, 7, 9, 11, 12, 7, 4, 0];
    final key = SongKey.of([
      for (final (i, p) in scale.indexed)
        Note(i.toDouble(), i + .9, p + 2, 'a', BoxKind.normal),
    ])!;
    expect([key.root, key.minor], [2, false]);
    expect(key.has(6), isTrue);
    expect(key.has(5), isFalse);
    expect(SongKey.of(const []), isNull);
  });

  testWidgets('editor: arrastar, teclado, desfazer e salvar', (tester) async {
    await editor(tester);
    await see(tester, 'editor');
    await tester.tapAt(at(tester, 1.8, 2));
    await tester.pumpAndSettle();
    await see(tester, 'editor-nota');
    expect(find.text(tr.edHear), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump(const Duration(milliseconds: 400));
    expect(rust.editor.saved.last![1].pitch, 3);
    expect(find.text(tr.edSaved), findsOneWidget);

    final step = at(tester, 0, 1).dy - at(tester, 0, 0).dy;
    final mouse = await tester.startGesture(
      at(tester, 2.2, 4),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(Offset(0, step));
    await mouse.moveBy(Offset(0, step));
    await mouse.up();
    await tester.pump(const Duration(milliseconds: 400));
    expect(rust.editor.saved.last![2].pitch, 6);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await tester.pump(const Duration(milliseconds: 400));
    expect(rust.editor.saved.last![2].pitch, 4);

    // Botão direito apaga.
    await tester.tapAt(at(tester, 2.2, 4), buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text(tr.delete).last);
    await tester.pump(const Duration(seconds: 1));
    expect(rust.editor.saved.last!.length, program.length - 1);
    await see(tester, 'editor-mudado');

    // Sair logo depois de mudar grava antes; Esc tira a escolha e depois sai.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    final count = rust.editor.saved.length;
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(rust.done, ['back']);
    expect(rust.editor.saved.length, count + 1);
    expect(rust.editor.kept, isNotNull);
    expect(rust.options, contains('"doubts":false'));
  });

  testWidgets('editor: escrever a sílaba não aciona os atalhos', (
    tester,
  ) async {
    await editor(tester);
    await tester.tapAt(at(tester, 1.8, 2));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.enterText(find.byType(TextField), 'chê');
    // Clicar noutra nota grava o texto na de antes.
    await tester.tapAt(at(tester, 3.2, 5));
    await tester.pump(const Duration(seconds: 1));
    final notes = rust.editor.saved.last!;
    expect(notes.length, program.length);
    expect([notes[1].text, notes[3].text], ['chê', 'mar']);
  });

  testWidgets('editor: o que vem marcado, e a escolha lembrada', (
    tester,
  ) async {
    final scale = find.textContaining(tr.edScaleOf('').trim());
    bool on(Finder label) {
      final box = find.ancestor(of: label, matching: find.byType(InkWell));
      final icon = find.descendant(of: box.first, matching: find.byType(Icon));
      return tester.widget<Icon>(icon).icon == Icons.check_box_rounded;
    }

    await editor(tester);
    expect(on(scale), isTrue);
    expect(on(find.text(tr.edDoubts)), isFalse);
    expect(on(find.text(tr.edRecognised)), isFalse);
    await tester.tap(find.text(tr.edDoubts));
    await tester.pumpAndSettle();
    await show(tester, const SizedBox());
    await editor(tester);
    expect(on(find.text(tr.edDoubts)), isTrue);
  });

  testWidgets('editor: opções da dúvida, criar nota e tocar', (tester) async {
    await editor(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.pumpAndSettle();
    expect(find.text(tr.edOptions), findsOneWidget);
    await tester.tap(find.textContaining('B: '));
    await tester.pumpAndSettle();
    expect(rust.editor.chosen, [(3, 3)]);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump(const Duration(milliseconds: 50));
    expect(rust.editor.playing, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(rust.editor.playing, isFalse);

    // Um clique leva a agulha; dois criam uma nota.
    final view = tester.getRect(find.byKey(const ValueKey('editor-roll')));
    final empty = Offset(view.right - 60, view.top + 60);
    await tester.tapAt(empty);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(empty);
    await tester.pump(const Duration(milliseconds: 800));
    expect(rust.editor.saved.last!.length, program.length + 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editor: música de fora, sem a voz separada', (tester) async {
    for (final (language, _) in languages) {
      setLanguage(language);
      await tester.pumpWidget(const SizedBox());
      await show(
        tester,
        EditorScreen(
          txt: 'b.txt',
          title: 'Banda - Lua cheia',
          onBack: () => rust.done.add('back'),
        ),
      );
      await see(tester, 'de-fora-$language');
      expect(tester.takeException(), isNull, reason: language);
      expect(rust.done.last, 'open b.txt ${tr.edMark}');
      expect(find.textContaining(tr.edOutsideWhat), findsOneWidget);
      expect(find.textContaining(tr.edNoVoice), findsOneWidget);
      expect(find.text(tr.edResetOriginal), findsOneWidget);
      expect(find.text(tr.edNextDoubt), findsNothing);
      expect(find.text(tr.edWhole), findsOneWidget);
    }
  });

  testWidgets('conferir a letra: ouvir, velocidade e barra', (tester) async {
    rust.stage = CreateStage.lyrics;
    addTearDown(CreateScreen.forget);
    await show(tester, list());
    await tester.tap(find.text('Lua cheia'));
    await tester.pumpAndSettle();
    await see(tester, 'letra-pt');
    expect(rust.done, ['listen a']);
    final sound = rust.editor;

    await tester.tap(find.byTooltip(tr.edPlay));
    await tester.pump(const Duration(milliseconds: 50));
    expect(sound.playing, isTrue);
    final wave = tester.getRect(find.byKey(const ValueKey('song-wave')));
    await tester.tapAt(wave.center);
    await tester.pump(const Duration(milliseconds: 50));
    expect(sound.t, closeTo(100, 1));
    await tester.dragFrom(wave.center, Offset(wave.width / 4, 0));
    await tester.pump(const Duration(milliseconds: 50));
    expect(sound.t, closeTo(150, 1));

    await tester.tap(find.byType(DropdownButton<double>));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(tr.edSpeed('3x')).last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(sound.speed, 3);
    await tester.tap(find.byTooltip(tr.pause));
    await tester.pumpAndSettle();
    expect(sound.playing, isFalse);
    // Sair para o som.
    await tester.tap(find.byTooltip(tr.edPlay));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(sound.playing, isFalse);
  });

  testWidgets('conferir a letra sem áudio: sem o tocador', (tester) async {
    rust
      ..stage = CreateStage.lyrics
      ..hasAudio = false;
    addTearDown(CreateScreen.forget);
    await show(tester, list());
    await tester.tap(find.text('Lua cheia'));
    await tester.pumpAndSettle();
    expect(find.byTooltip(tr.edPlay), findsNothing);
    expect(find.text(tr.crMakeNotes), findsOneWidget);
  });

  testWidgets('lista, música pronta e volta', (tester) async {
    CreateSong? edited;
    await show(tester, list(onEdit: (s) => edited = s));
    await see(tester, 'lista');
    expect(find.textContaining(tr.crOutdated), findsOneWidget);
    await tester.tap(find.text(tr.crOpen));
    await tester.pumpAndSettle();
    await see(tester, 'pronta');
    expect(
      find.text('Duração mínima de cada pedaço: era 0,10 s, agora 0,20 s'),
      findsOneWidget,
    );
    await tester.tap(find.text(tr.crEdit));
    expect(edited!.dir, 'a');
    await tester.tap(find.text(tr.sectionSing));
    await tester.tap(find.text(tr.crAgain));
    await tester.pumpAndSettle();
    expect(rust.done, ['sing a.txt', 'analyse a null null']);

    rust.rows = const [
      CreateRow(
        dir: 'a',
        step: CreateStep.aligning,
        done: .4,
        secondsLeft: 12,
        seconds: 8,
      ),
    ];
    await tester.pump(const Duration(milliseconds: 300));
    await see(tester, 'andando');
    expect(find.textContaining(tr.crAligning), findsOneWidget);
    rust
      ..rows = const []
      ..stage = CreateStage.lyrics;
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await see(tester, 'letra');
    expect(find.byType(LyricsField), findsNWidgets(2));
    await tester.tap(find.text(tr.crMakeNotes));
    await tester.pumpAndSettle();
    expect(rust.done.last, 'analyse a 18 pt');
  });

  testWidgets('música nova: vídeo, letra e aviso de outra versão', (
    tester,
  ) async {
    await show(tester, list());
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'https://youtu.be/x');
    await tester.pump();
    await tester.tap(find.text(tr.crReadVideo));
    await tester.pumpAndSettle();
    // A letra vem junto, e a conferência pela voz continua ligada.
    expect(find.text('Lua cheia'), findsOneWidget);
    expect(find.text('lua cheia\nmar azul'), findsOneWidget);
    expect(find.textContaining('3:50'), findsOneWidget);
    expect(SongDraft.now.order, isTrue);
    expect(find.text(tr.crDownload('2,88 GB')), findsOneWidget);
    await see(tester, 'nova');
    expect(tester.takeException(), isNull);
  });

  // Como o de app_test.dart: KOQ_SHOTS=1 flutter test test/create_test.dart --plain-name "tutorial do README"
  // --update-goldens, e com KOQ_SHOTS_LANG=en.
  testWidgets('tutorial do README', (tester) async {
    final fonts =
        '${Platform.environment['FLUTTER_ROOT'] ?? r'D:\dev\flutter'}'
        '/bin/cache/artifacts/material_fonts';
    final bytes = File('$fonts/materialicons-regular.otf').readAsBytesSync();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    final lang = Platform.environment['KOQ_SHOTS_LANG'] ?? 'pt';
    final dir = lang == 'pt' ? 'tutorial' : 'tutorial-$lang';
    setLanguage(lang);
    Future<void> shot(String name) async {
      tester.view
        ..physicalSize = const Size(2560, 1520)
        ..devicePixelRatio = 2;
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../docs/img/$dir/$name.png'),
      );
    }

    await editor(tester);
    await tester.tapAt(at(tester, 1.8, 2));
    await shot('15-editor-de-notas');
    await tester.pumpWidget(const SizedBox());
    await show(tester, list());
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'https://youtu.be/x');
    await tester.pump();
    await tester.tap(find.text(tr.crReadVideo));
    await shot('14-criar-musica');
  }, skip: Platform.environment['KOQ_SHOTS'] == null);

  testWidgets('música nova: letra que não está na base pede para colar', (
    tester,
  ) async {
    rust.inDatabase = false;
    await show(tester, list());
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'https://youtu.be/x');
    await tester.pump();
    await tester.tap(find.text(tr.crReadVideo));
    await tester.pumpAndSettle();
    expect(find.text(tr.crNoLyrics), findsOneWidget);
    await see(tester, 'sem-letra');
    // A colada à mão não é trocada por uma leitura nova.
    await tester.enterText(find.byType(TextField).last, 'minha letra');
    rust.inDatabase = true;
    await tester.pump();
    expect(find.text(tr.crNoLyrics), findsNothing);
    await tester.tap(find.text(tr.crReadVideo));
    await tester.pumpAndSettle();
    expect(SongDraft.now.lyrics.text, 'minha letra');
  });

  testWidgets('sair no meio e voltar: continua de onde parou', (tester) async {
    await show(tester, list());
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'https://youtu.be/x');
    await tester.pump();
    rust.wait = Completer();
    await tester.tap(find.text(tr.crReadVideo));
    await tester.pump();
    await show(tester, const SizedBox());
    // A busca termina com a pessoa em outra tela.
    rust.wait!.complete();
    await tester.pumpAndSettle();
    await show(tester, list());
    expect(find.text('https://youtu.be/x'), findsOneWidget);
    expect(find.text('lua cheia\nmar azul'), findsOneWidget);
    await tester.tap(find.text(tr.crClear));
    await tester.pumpAndSettle();
    expect(find.text('https://youtu.be/x'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text(tr.crOpen), findsOneWidget);
    expect(rust.done, isEmpty);

    // A letra mexida na conferência também fica.
    rust.stage = CreateStage.lyrics;
    await tester.tap(find.text(tr.crOpen));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'outra');
    await show(tester, const SizedBox());
    await show(tester, list());
    expect(find.text('outra'), findsOneWidget);
  });

  testWidgets('voltar com a análise andando não mostra outra tela', (
    tester,
  ) async {
    rust.stage = CreateStage.new_;
    await show(tester, list());
    await tester.tap(find.text(tr.crOpen));
    await tester.pumpAndSettle();
    expect(find.text(tr.crStart), findsOneWidget);
    rust.rows = const [
      CreateRow(dir: 'a', step: CreateStep.orderModel, done: .4, seconds: 8),
    ];
    await tester.pump(const Duration(milliseconds: 300));
    await see(tester, 'baixando');
    expect(find.text(tr.crModelOnce), findsOneWidget);
    await show(tester, const SizedBox());
    Widget screen() => MaterialApp(
      theme: palcoTheme(),
      builder: (_, child) => StageScale(child: child!),
      home: Scaffold(body: list()),
    );
    await tester.pumpWidget(screen());
    for (var i = 0; i < 4; i++) {
      expect(find.text(tr.crStart), findsNothing);
      expect(find.textContaining(tr.crModelListen), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 20));
    }
    // Ao terminar, nada de velho aparece antes da tela seguinte.
    rust
      ..rows = const []
      ..stage = CreateStage.ready;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 25));
      expect(find.text(tr.crStart), findsNothing);
    }
    expect(find.text(tr.crEdit), findsOneWidget);
  });

  testWidgets('criar e editar: tudo cabe em todas as línguas', (tester) async {
    addTearDown(CreateScreen.forget);
    for (final (language, _) in languages) {
      setLanguage(language);
      void fits(String what) =>
          expect(tester.takeException(), isNull, reason: '$language $what');
      CreateScreen.forget();
      await tester.pumpWidget(const SizedBox());
      await editor(tester);
      fits('editor');
      await tester.tapAt(at(tester, 1.8, 2));
      await tester.pumpAndSettle();
      await see(tester, 'editor-$language');
      fits('nota');
      await tester.tap(find.byIcon(Icons.help_outline_rounded));
      await tester.pumpAndSettle();
      await see(tester, 'ajuda-$language');
      fits('ajuda');
      await tester.pumpWidget(const SizedBox());
      await show(tester, list());
      await see(tester, 'lista-$language');
      fits('lista');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).first,
        'https://youtu.be/x',
      );
      await tester.pump();
      await tester.tap(find.text(tr.crReadVideo));
      await tester.pumpAndSettle();
      await see(tester, 'nova-$language');
      fits('nova');
    }
  });

  testWidgets('critérios: volta com Esc, no rodapé e pela seta', (
    tester,
  ) async {
    await show(tester, list());
    final back = [
      () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      () => tester.tap(find.text('Esc')),
      () => tester.tap(find.byTooltip(tr.back)),
      () async {
        await tester.tap(find.text(groupTitle(CriterionGroup.edges)).first);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      },
    ];
    for (final go in back) {
      await tester.tap(find.text(tr.crCriteriaChanged('1')));
      await tester.pumpAndSettle();
      expect(find.byType(CriteriaScreen), findsOneWidget);
      await go();
      await tester.pumpAndSettle();
      expect(find.byType(CriteriaScreen), findsNothing);
    }
    expect(rust.done, isEmpty);
  });

  testWidgets('critérios: todos com nome, em todas as línguas', (tester) async {
    // Os códigos vêm do Rust: a lista está em `koq-studio/src/criteria.rs`.
    final source = File('../crates/koq-studio/src/criteria.rs')
        .readAsStringSync();
    final items = [
      ...RegExp(
        r'^    ([A-Z]\w+) (Lyrics|Notes) (\w+): (\w+) = ([^,]+), ([^,]+), ([^,]+), ([^;]+);',
        multiLine: true,
      ).allMatches(source),
    ];
    expect(items.length, greaterThan(70));
    double number(String s) => switch (s) {
      'true' => 1,
      'false' => 0,
      _ => double.parse(s),
    };
    rust.criteria = [
      for (final m in items)
        Criterion(
          key: m[3]!,
          group: CriterionGroup.values.byName(m[1]!.toLowerCase()),
          lyrics: m[2] == 'Lyrics',
          switch_: m[4] == 'bool',
          value: number(m[5]!),
          default_: number(m[5]!),
          min: number(m[6]!),
          max: number(m[7]!),
          step: number(m[8]!),
        ),
    ];
    for (final (language, _) in languages) {
      setLanguage(language);
      for (final c in rust.criteria) {
        expect(criterionText(c.group, c.key).name, isNot(c.key), reason: c.key);
      }
      await show(tester, CriteriaScreen(key: UniqueKey(), onBack: () {}));
      for (final g in CriterionGroup.values) {
        await tester.tap(find.text(groupTitle(g)).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$language $g');
      }
      await see(tester, 'criterios-$language');
      await tester.tap(find.text(groupTitle(CriterionGroup.edges)).first);
      await tester.pumpAndSettle();
      await see(tester, 'criterios-borda-$language');
    }
  });
}
