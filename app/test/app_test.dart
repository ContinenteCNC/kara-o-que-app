import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kara_o_que/main.dart';
import 'package:kara_o_que/src/rust/api/library.dart';
import 'package:kara_o_que/src/rust/api/stage.dart';
import 'package:kara_o_que/src/rust/frb_generated.dart';
import 'package:kara_o_que/theme.dart';
import 'package:kara_o_que/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// O lado Rust, de mentira: uma música de duas frases.
class _Rust extends Fake implements RustLibApi {
  final stage = _Stage();
  List<Singer> all = [
    const Singer(id: 1, name: 'Ana', sessions: 12, best: 8940),
    const Singer(id: 2, name: 'Tio Zé', sessions: 0),
  ];
  int opened = 0;

  @override
  Future<Singers> crateApiLibrarySingers() async =>
      Singers(all: all, last: all.firstOrNull?.id, canImport: true);

  @override
  Future<int> crateApiLibraryAddSinger({required String name}) async {
    all = [...all, Singer(id: 3, name: name, sessions: 0)];
    return 3;
  }

  @override
  Future<Library> crateApiLibraryListSongs() async => Library(
    folders: ['pasta'],
    songs: [
      _song('a', 'Luz de Neon', Situation.ready, record: 8940),
      _song('b', 'Mar de Setembro', Situation.noAudio),
      _song('c', 'Canção do Céu', Situation.noSplit),
    ],
  );

  @override
  String crateApiLibraryFold({required String text}) => text.toLowerCase();

  @override
  Future<Stage> crateApiStageStageOpen({
    required String txt,
    int? singer,
  }) async {
    opened++;
    return stage;
  }
}

SongCard _song(String txt, String title, Situation s, {int? record}) =>
    SongCard(
      txt: txt,
      artist: 'Banda Aurora',
      title: title,
      seconds: 222,
      situation: s,
      duet: false,
      sung: record != null,
      record: record,
      recordBy: record == null ? null : 'Ana',
      key: 'banda aurora ${title.toLowerCase()} quando a luz',
    );

class _Stage extends Fake implements Stage {
  final done = <String>[];
  double t = 0;
  bool playing = false;
  bool ended = false;
  int jumps = 0;

  @override
  Future<SongView> view() async => SongView(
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
    wave: Float32List.fromList([.2, .8, 1, .4]),
    hasVocal: true,
    musicVolume: 1,
    vocalVolume: 0,
    record: false,
    best: 8940,
    microphone: 'Microfone',
    output: 'Fone',
    fallback: false,
    recordingsToDelete: 2,
    recordingsMaxMb: 2000,
  );

  @override
  Frame frame({required double before, required double after}) => Frame(
    t: t,
    playing: playing,
    ended: ended,
    sungAll: t > 14,
    lost: false,
    recording: false,
    recordFailed: false,
    points: 4380,
    golden: 1,
    jumps: jumps,
    levelDb: -25,
    curveT: Float32List.fromList([2, 2.1, 2.2]),
    curvePitch: Float32List.fromList([0, .2, double.nan]),
    hits: Float32List.fromList([0, 2, 2.2]),
    line: t > 5.8 ? 0 : null,
    linePoints: 240,
    linePrecision: .8,
  );

  @override
  Future<Outcome> outcome() async => Outcome(
    points: 9215,
    precision: .92,
    coverage: 1,
    completed: true,
    jumps: jumps,
    practice: false,
    golden: 1,
    goldenTotal: 1,
    goldenPoints: 800,
    bestLine: 'Quando a luz',
    bestLinePrecision: .98,
    cents: 18,
    seconds: 20,
    recorded: false,
    previousBest: 8940,
    places: const [Place(name: 'Ana', points: 9215, now: true)],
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
  @override
  Future<int> save({required bool ranked}) async {
    done.add('save $ranked');
    return 0;
  }

  @override
  Future<void> discard() async => done.add('discard');
  @override
  Future<void> close() async => done.add('close');
  @override
  void dispose() {}
}

void main() {
  late _Rust rust;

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
    rust = _Rust();
    RustLib.initMock(api: rust);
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

  /// Do cantor ao canto, só com Enter.
  Future<void> sing(WidgetTester tester) async {
    await start(tester);
    for (var i = 0; i < 3; i++) {
      await key(tester, LogicalKeyboardKey.enter);
    }
    expect(rust.stage.done, ['volumes 1.0 0.0', 'sing false']);
    expect(find.text('4.380'), findsOneWidget);
  }

  testWidgets('do cantor ao resultado só com o teclado', (tester) async {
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
    await key(tester, LogicalKeyboardKey.keyS);
    expect(rust.stage.done.last, 'save true');
    expect(find.text('Nota salva.'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Biblioteca'), findsWidgets);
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
    expect(find.text('Biblioteca'), findsWidgets);
  });

  testWidgets('a busca filtra, e uma música sem áudio não abre', (
    tester,
  ) async {
    await start(tester);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Todas  3'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'LUZ mar');
    await tester.pump();
    expect(find.text('Mar de Setembro'), findsOneWidget);
    expect(find.text('Luz de Neon'), findsNothing);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.textContaining('não está na pasta'), findsOneWidget);
    expect(rust.opened, 0);
  });

  testWidgets('cadastrar um cantor já o escolhe', (tester) async {
    rust.all = [];
    await start(tester);
    expect(find.text('Trazer meus dados'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.keyN);
    await tester.enterText(find.byType(TextField), 'Lu');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Cantor da vez'), findsOneWidget);
    expect(find.text('Lu'), findsOneWidget);
  });

  test('números e nomes', () {
    expect(
      (points(940), points(8940), points(10000)),
      ('940', '8.940', '10.000'),
    );
    expect((clock(222.9), clock(double.nan)), ('3:42', '0:00'));
    expect((Avatar.initials('bruno'), Avatar.initials('Tio Zé')), ('BR', 'TZ'));
  });
}
