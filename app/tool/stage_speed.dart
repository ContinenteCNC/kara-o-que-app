// Mede a fluidez das notas e dos mostradores em cada nível do embalo, com uma música sintética e sem áudio:
//
// flutter run --profile -d windows -t tool/stage_speed.dart --dart-define=OUT=RESULTADO.txt
//
// Leva 1 min e fecha sozinho. O primeiro teste é com os mostradores desligados.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/scheduler.dart';
import 'package:kara_o_que/screens/momentum.dart';
import 'package:kara_o_que/screens/stage_painters.dart';
import 'package:kara_o_que/src/rust/api/settings.dart';
import 'package:kara_o_que/src/rust/api/stage.dart';
import 'package:kara_o_que/texts.dart';
import 'package:kara_o_que/theme.dart';
import 'package:material_ui/material_ui.dart';

const _out = String.fromEnvironment('OUT', defaultValue: 'stage-speed.txt');
const _seconds = 10;
const _tests = [
  ('desligados', null),
  ('nível 1', 1),
  ('nível 2', 7),
  ('nível 3', 15),
  ('nível 4', 30),
];

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setLanguage('pt');
  runApp(MaterialApp(theme: palcoTheme(), home: const _Speed()));
}

/// Notas de meio segundo, com a voz no meio delas.
double _pitch(double t) => 4 + 4 * math.sin(t * 1.7);

SongView _song({required bool on}) => SongView(
  artist: '',
  title: '',
  seconds: 60,
  bpm: 120,
  notes: [
    for (var i = 0; i < 120; i++)
      NoteView(
        start: i * .5,
        end: i * .5 + .45,
        pitch: _pitch(i * .5 + .2).round(),
        kind: NoteKind.normal,
        text: 'la ',
      ),
  ],
  lines: const [LineView(first: 0, end: 120)],
  low: 0,
  high: 8,
  golden: 0,
  tone: 0,
  speed: 100,
  canChangeTone: false,
  wave: Float32List(0),
  voiceWave: Float32List(0),
  showOriginal: false,
  showNeedle: false,
  showMomentum: on,
  gaugeScale: 1.4,
  difficulty: Difficulty.easy,
  momentumSteps: Uint32List.fromList([4, 10, 16]),
  coverSteps: Float64List.fromList([.3, .45, .6]),
  exercise: false,
  guest: false,
  greenHits: true,
  curveGap: 0,
  monitor: false,
  monitorDb: 0,
  gateDb: -50,
  threshold: .15,
  swiftF0: false,
  compare: false,
  tolerance: .5,
  window: 2048,
  analyses: 60,
  minHz: 70,
  maxHz: 1100,
  anyOctave: true,
  hasVocal: false,
  musicVolume: 1,
  vocalVolume: 0,
  record: false,
  microphone: '',
  output: '',
  fallback: false,
  recordingsToDelete: 0,
  recordingsMaxMb: 0,
);

Frame _frame(double t, int count) {
  final points = [
    for (var i = math.max(0, ((t - 2.25) * 60).ceil()); i <= t * 60; i++)
      i / 60,
  ];
  return Frame(
    t: t,
    playing: true,
    ended: false,
    sungAll: false,
    lost: false,
    recording: false,
    recordFailed: false,
    points: 0,
    golden: 0,
    momentum: count,
    cover: math.min(1, count / 24),
    jumps: 0,
    levelDb: -25,
    clipping: false,
    cmin: .1,
    curveT: Float32List.fromList(points),
    curvePitch: Float32List.fromList([for (final p in points) _pitch(p)]),
    rivalT: Float32List(0),
    rivalPitch: Float32List(0),
    rivalHits: Float32List(0),
    rivalPoints: 0,
    hits: Float32List(0),
    linePoints: 0,
    linePrecision: 0,
    lines: Float32List(0),
  );
}

class _Speed extends StatefulWidget {
  const _Speed();

  @override
  State<_Speed> createState() => _SpeedState();
}

class _SpeedState extends State<_Speed> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _frames = ValueNotifier(_frame(0, 0));
  final _result = StringBuffer();
  final _timings = <FrameTiming>[];
  int _at = 0;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_timings.addAll);
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frames.dispose();
    super.dispose();
  }

  void _tick(Duration since) {
    final t = since.inMicroseconds / 1e6;
    final at = t ~/ _seconds;
    if (at != _at) {
      _note();
      if (at >= _tests.length) {
        _ticker.stop();
        File(_out).writeAsStringSync('$_result');
        exit(0);
      }
      setState(() => _at = at);
    }
    _frames.value = _frame(t, _tests[_at].$2 ?? 0);
  }

  void _note() {
    String of(int Function(FrameTiming) pick) {
      // O começo de cada teste compila e monta coisas novas: fica no pior caso, não na mediana.
      final all = [for (final x in _timings) pick(x)]..sort();
      String ms(double part) =>
          (all[((all.length - 1) * part).round()] / 1000).toStringAsFixed(2);
      return 'mediana ${ms(.5)}, p99 ${ms(.99)}, pior ${ms(1)}';
    }

    if (_timings.isEmpty) return;
    _result.writeln(
      '${_tests[_at].$1}: ${_timings.length} quadros em $_seconds s; '
      'montar (ms) ${of((x) => x.buildDuration.inMicroseconds)}; '
      'desenhar (ms) ${of((x) => x.rasterDuration.inMicroseconds)}',
    );
    _timings.clear();
  }

  @override
  Widget build(BuildContext context) {
    final song = _song(on: _tests[_at].$2 != null);
    return Scaffold(
      body: Stack(
        key: ValueKey(_at),
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: NotesPainter(song, _frames, greenHits: true),
            ),
          ),
          if (song.showMomentum)
            Positioned(right: 24, top: 8, child: Gauges(song, _frames)),
        ],
      ),
    );
  }
}
