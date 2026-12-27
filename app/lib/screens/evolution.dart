import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api/library.dart';
import '../src/rust/api/scores.dart';
import '../src/rust/api/stage.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'singer_filter.dart';

/// O que o gráfico mostra, uma medida de cada vez.
enum Measure {
  points,
  tuning,
  sung;

  String get label => switch (this) {
    points => tr.measurePoints,
    tuning => tr.measureTuning,
    sung => tr.measureSung,
  };

  String get hint => switch (this) {
    points => tr.measurePointsHint,
    tuning => tr.measureTuningHint,
    sung => tr.measureSungHint,
  };

  /// Na afinação, menos é melhor.
  bool get lowerIsBetter => this == tuning;

  /// Diferença até as vizinhas que é só um dia ruim, por mais que elas sejam parecidas entre si. Em 57 sessões de verdade,
  /// as piores com voz ficaram até 1900 pontos abaixo.
  double get floor => switch (this) {
    points => 2000,
    tuning => 30,
    sung => .15,
  };

  double? of(ProgressPoint p) => switch (this) {
    points => p.points.toDouble(),
    tuning => p.distance,
    sung => p.sung,
  };

  String show(double v) => switch (this) {
    points => _points(v.round()),
    tuning => '${v.round()} cents',
    sung => percent(v),
  };
}

// Dentro do enum, `points` é o valor dele.
String _points(int v) => points(v);

/// A evolução aberta. Guarda as escolhas de quem sai para ouvir uma gravação e volta.
class Evolution {
  Evolution(this.card, {this.singer, this.now, this.session});

  final SongCard card;

  /// De quem; `null` = quem cantou por último. Quem nunca cantou esta música dá lugar a quem tem o recorde.
  int? singer;

  /// A sessão que acabou de terminar e ainda não foi salva.
  final ProgressPoint? now;

  /// A sessão escolhida; `null` = a última.
  int? session;
  Measure measure = Measure.points;
}

/// Número da sessão ainda não salva.
const unsaved = -1;

/// O resultado na tela, antes de ser salvo, como um ponto da evolução.
ProgressPoint pointOf(Outcome o, Singer singer) => ProgressPoint(
  session: unsaved,
  singer: singer.id,
  singerName: singer.name,
  startedAt: DateTime.now().toIso8601String(),
  points: o.points,
  distance: o.distance,
  sung: o.sung,
  apart: switch (o) {
    Outcome(completed: false) => Apart.incomplete,
    Outcome(changed: true) => Apart.changed,
    Outcome(jumps: > 0) => Apart.offBoard,
    _ => null,
  },
  recording: null,
  recordingDeleted: false,
);

/// A tendência de [values] (na ordem, um por sessão) no ponto [at], entre 0 e o último: uma reta ajustada em volta dele,
/// em que as sessões vizinhas pesam mais. Ao contrário de uma média, não achata o começo nem o fim.
double trendAt(List<double> values, double at) {
  final width = math.max(1.5, values.length / 6);
  var (w, x, y, xx, xy) = (0.0, 0.0, 0.0, 0.0, 0.0);
  for (final (i, v) in values.indexed) {
    final d = i - at;
    final k = math.exp(-d * d / (2 * width * width));
    w += k;
    x += k * d;
    y += k * v;
    xx += k * d * d;
    xy += k * d * v;
  }
  final spread = w * xx - x * x;
  return spread < 1e-9 ? y / w : (y * xx - x * xy) / spread;
}

/// Por que uma sessão que se compara com as outras fica fora da linha mesmo assim.
enum Odd { noVoice, farBelow }

/// Com voz em menos notas que isto a sessão não diz nada (microfone mudo, ninguém cantando).
const _hardlySung = .2;

/// Quantas sessões de cada lado servem de comparação, e quantas antes: sem elas, uma nota baixa pode ser só o começo do
/// aprendizado.
const _around = 5, _before = 2;

/// As sessões de [points] que não devem puxar a linha de [measure]: as sem voz e as muito PIORES que as vizinhas (mais de 3
/// desvios, medidos pela mediana, e nunca por menos que `measure.floor`). Uma sessão muito melhor pode ser progresso: fica.
Map<int, Odd> oddOnes(List<ProgressPoint> points, Measure measure) {
  final odd = <int, Odd>{};
  final rest = <int>[];
  for (final (i, p) in points.indexed) {
    if (p.apart != null) continue;
    final silent = p.points == 0 || (p.sung ?? 1) < _hardlySung;
    silent ? odd[i] = Odd.noVoice : rest.add(i);
  }
  final values = [for (final i in rest) measure.of(points[i])!];
  for (var k = _before; k < rest.length; k++) {
    final near = [
      ...values.sublist(math.max(0, k - _around), k),
      ...values.sublist(k + 1, math.min(rest.length, k + 1 + _around)),
    ];
    if (near.length < 4) continue;
    final middle = _median(near);
    final spread = 1.4826 * _median([for (final v in near) (v - middle).abs()]);
    final worse = measure.lowerIsBetter
        ? values[k] - middle
        : middle - values[k];
    if (worse > math.max(3 * spread, measure.floor)) {
      odd[rest[k]] = Odd.farBelow;
    }
  }
  return odd;
}

double _median(List<double> values) {
  final v = [...values]..sort();
  final half = v.length ~/ 2;
  return v.length.isOdd ? v[half] : (v[half - 1] + v[half]) / 2;
}

/// Com menos sessões que isto não há tendência.
const _trendFrom = 3;

class EvolutionScreen extends StatefulWidget {
  const EvolutionScreen({
    super.key,
    required this.of,
    required this.onOpen,
    required this.onBack,
  });

  final Evolution of;

  /// Ouvir a gravação de uma sessão.
  final void Function(String json) onOpen;
  final VoidCallback onBack;

  @override
  State<EvolutionScreen> createState() => _EvolutionScreenState();
}

class _EvolutionScreenState extends State<EvolutionScreen> {
  Evolution get _of => widget.of;
  final _picker = GlobalKey<SingerPickerState>();
  List<ProgressPoint>? _all;
  Object? _error;
  int? _hover;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final all = [...await songProgress(txt: _of.card.txt), ?_of.now];
      _of.singer ??= (await singers()).last;
      if (!all.any((p) => p.singer == _of.singer)) _of.singer = _leader(all);
      if (mounted) setState(() => _all = all);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// Quem tem a maior nota que vale; sem nenhuma, quem cantou por último.
  static int? _leader(List<ProgressPoint> all) {
    ProgressPoint? best;
    for (final p in all) {
      if (p.apart == null && p.points > (best?.points ?? -1)) best = p;
    }
    return (best ?? all.lastOrNull)?.singer;
  }

  /// As sessões da pessoa que têm a medida escolhida.
  List<ProgressPoint> get _shown => [
    for (final p in _all!)
      if (p.singer == _of.singer && _of.measure.of(p) != null) p,
  ];

  int _at(List<ProgressPoint> shown) {
    final i = shown.indexWhere((p) => p.session == _of.session);
    return i < 0 ? shown.length - 1 : i;
  }

  void _move(int by) {
    final shown = _shown;
    if (shown.isEmpty) return;
    final to = (_at(shown) + by).clamp(0, shown.length - 1);
    setState(() => _of.session = shown[to].session);
  }

  void _measure(Measure m) => setState(() {
    _of.measure = m;
    _hover = null;
  });

  void _hear(ProgressPoint p) {
    setState(() => _of.session = p.session);
    if (p.recording case final json?) return widget.onOpen(json);
    tell(
      context,
      p.session == unsaved
          ? tr.evolutionUnsaved
          : p.recordingDeleted
          ? tr.recordingWasDeleted
          : tr.sessionNotRecorded,
    );
  }

  void _hearSelected() {
    final shown = _shown;
    if (shown.isNotEmpty) _hear(shown[_at(shown)]);
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      final (title, detail) = problemText(error);
      return _page(Notice(title, detail: detail), const []);
    }
    if (_all == null) return const SizedBox.expand();
    final shown = _shown;
    return _page(
      shown.isEmpty
          ? Notice(
              tr.evolutionEmpty,
              detail: _all!.isEmpty ? tr.evolutionEmptyDo : tr.evolutionNoData,
            )
          : _content(shown),
      [
        ('← →', tr.keyChoose),
        ('Tab', tr.keyMeasure),
        ('U', tr.keySingerList),
        ('Enter', tr.keyListenRecording),
      ],
    );
  }

  Widget _page(Widget child, List<(String, String)> keys) {
    SingleActivator on(LogicalKeyboardKey key) =>
        SingleActivator(key, includeRepeats: false);
    final names = <int, (String, int)>{};
    for (final p in _all ?? const <ProgressPoint>[]) {
      names[p.singer] = (p.singerName, (names[p.singer]?.$2 ?? 0) + 1);
    }
    return CallbackShortcuts(
      bindings: {
        on(LogicalKeyboardKey.escape): widget.onBack,
        if (_all != null) ...{
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _move(-1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _move(1),
          on(LogicalKeyboardKey.tab): () => _measure(
            Measure.values[(_of.measure.index + 1) % Measure.values.length],
          ),
          on(LogicalKeyboardKey.keyU): () => _picker.currentState?.open(),
          on(LogicalKeyboardKey.enter): _hearSelected,
        },
      },
      child: Focus(
        autofocus: true,
        child: StagePage(
          keys: [...keys, ('Esc', tr.keyBack)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: 18,
                children: [
                  Text(tr.evolution, style: sora(36, FontWeight.w800)),
                  Expanded(
                    child: Text(
                      '${_of.card.title} · ${_of.card.artist}',
                      overflow: TextOverflow.ellipsis,
                      style: inter(15, color: Palco.secondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                spacing: 20,
                children: [
                  if (names.isNotEmpty)
                    SingerPicker(
                      key: _picker,
                      [
                        for (final (name, count) in names.values)
                          SingerOption(OneSinger(name), name, count),
                      ],
                      value: OneSinger(names[_of.singer]?.$1),
                      onChanged: (f) => setState(() {
                        final name = (f as OneSinger).name;
                        _of.singer = names.entries
                            .firstWhere((e) => e.value.$1 == name)
                            .key;
                        _hover = null;
                      }),
                    ),
                  Expanded(
                    child: Chips(
                      [for (final m in Measure.values) (m, m.label)],
                      value: _of.measure,
                      onChanged: _measure,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(_of.measure.hint, style: inter(13, color: Palco.secondary)),
              const SizedBox(height: 12),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(List<ProgressPoint> shown) {
    final m = _of.measure;
    final chart = _Chart(shown, m);
    final selected = _at(shown);
    final at = _hover ?? selected;
    return Column(
      spacing: 14,
      children: [
        Expanded(
          child: Panel(
            padding: const EdgeInsets.fromLTRB(8, 12, 12, 8),
            child: LayoutBuilder(
              builder: (context, box) {
                final size = box.biggest;
                void hover(Offset at) {
                  final i = chart.nearest(size, at);
                  if (i != _hover) setState(() => _hover = i);
                }

                return MouseRegion(
                  cursor: _hover != null && shown[_hover!].recording != null
                      ? SystemMouseCursors.click
                      : MouseCursor.defer,
                  onHover: (e) => hover(e.localPosition),
                  onExit: (_) => setState(() => _hover = null),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (e) {
                      final i = chart.nearest(size, e.localPosition);
                      if (i != null) _hear(shown[i]);
                    },
                    child: CustomPaint(
                      size: size,
                      painter: _EvolutionPainter(
                        chart,
                        selected: selected,
                        hover: _hover,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        _detail(shown[at], m, chart.odd[at]),
      ],
    );
  }

  /// A sessão sob o mouse ou escolhida: data, valor, por que está fora da linha e a gravação.
  Widget _detail(ProgressPoint p, Measure m, Odd? odd) => Panel(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    child: SizedBox(
      height: 48,
      child: Row(
        spacing: 24,
        children: [
          Text(
            m.show(m.of(p)!),
            style: sora(
              24,
              FontWeight.w800,
              color: p.apart == null && odd == null
                  ? Palco.text
                  : Palco.secondary,
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.session == unsaved ? tr.evolutionNow : when(p.startedAt),
                  style: inter(14, weight: FontWeight.w600),
                ),
                Text(
                  switch (p.apart) {
                    null => switch (odd) {
                      null => tr.evolutionCounts,
                      Odd.noVoice => tr.oddNoVoice,
                      Odd.farBelow => tr.oddFarBelow,
                    },
                    Apart.incomplete => tr.apartIncomplete,
                    Apart.changed => tr.apartChanged,
                    Apart.offBoard => tr.apartOffBoard,
                    Apart.oldCount => tr.apartOldCount,
                  },
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: inter(13, color: Palco.secondary),
                ),
              ],
            ),
          ),
          if (p.recording != null)
            StageButton(
              tr.evolutionHear,
              icon: Icons.play_arrow_rounded,
              onPressed: () => _hear(p),
            )
          else
            Text(
              p.session == unsaved
                  ? tr.evolutionUnsaved
                  : p.recordingDeleted
                  ? tr.recordingWasDeleted
                  : tr.sessionNotRecorded,
              style: inter(13, color: Palco.secondary),
            ),
        ],
      ),
    ),
  );
}

/// Onde fica cada sessão. Uma por passo, na ordem em que foram cantadas: várias do mesmo dia ficariam umas por cima das
/// outras numa escala de tempo.
class _Chart {
  _Chart(this.points, this.measure)
    : values = [for (final p in points) measure.of(p)!] {
    _top = switch (measure) {
      Measure.points => 10000,
      Measure.sung => 1,
      Measure.tuning =>
        math.max(1, (values.reduce(math.max) / 100).ceil()) * 100,
    };
    odd = oddOnes(points, measure);
    line = [
      for (final (i, p) in points.indexed)
        if (p.apart == null && !odd.containsKey(i)) i,
    ];
    for (final i in line) {
      final b = best;
      final better =
          b == null ||
          (measure.lowerIsBetter
              ? values[i] < values[b]
              : values[i] > values[b]);
      if (better) best = i;
    }
  }

  final List<ProgressPoint> points;
  final Measure measure;
  final List<double> values;

  late final Map<int, Odd> odd;

  /// As sessões que entram na linha, e a melhor delas.
  late final List<int> line;
  int? best;
  late final double _top;

  static const _pad = EdgeInsets.fromLTRB(70, 26, 30, 30);

  Rect plot(Size size) => _pad.deflateRect(Offset.zero & size);

  double x(Rect plot, double i) {
    if (points.length == 1) return plot.center.dx;
    final inner = plot.deflate(18);
    return inner.left + inner.width * i / (points.length - 1);
  }

  /// O melhor fica sempre em cima.
  double y(Rect plot, double v) {
    final part = (v / _top).clamp(0.0, 1.0);
    return measure.lowerIsBetter
        ? plot.top + plot.height * part
        : plot.bottom - plot.height * part;
  }

  Offset at(Rect plot, int i) =>
      Offset(x(plot, i.toDouble()), y(plot, values[i]));

  /// A sessão mais perto do mouse, na horizontal.
  int? nearest(Size size, Offset to) {
    final p = plot(size);
    if (!p.inflate(14).contains(to)) return null;
    if (points.length == 1) return 0;
    final inner = p.deflate(18);
    final i = (to.dx - inner.left) / inner.width * (points.length - 1);
    return i.round().clamp(0, points.length - 1);
  }

  Iterable<double> get ticks => [for (var k = 0; k <= 4; k++) _top * k / 4];

  String tick(double v) => switch (measure) {
    Measure.tuning => '${v.round()}',
    _ => measure.show(v),
  };
}

class _EvolutionPainter extends CustomPainter {
  _EvolutionPainter(this.chart, {required this.selected, this.hover});

  final _Chart chart;
  final int selected;
  final int? hover;

  TextPainter _text(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final plot = chart.plot(size);
    final soft = inter(12, color: Palco.secondary);
    final grid = Paint()
      ..color = Palco.veil(.07)
      ..strokeWidth = 1;
    for (final v in chart.ticks) {
      final y = chart.y(plot, v);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      final label = _text(chart.tick(v), soft);
      label.paint(
        canvas,
        Offset(plot.left - 12 - label.width, y - label.height / 2),
      );
    }

    // A data na primeira sessão de cada dia, enquanto couber.
    var free = double.negativeInfinity;
    String? day;
    for (final (i, p) in chart.points.indexed) {
      final date = when(p.startedAt).split(' ').first;
      if (date == day) continue;
      day = date;
      final label = _text(date, soft);
      final x = chart.x(plot, i.toDouble());
      final left = (x - label.width / 2).clamp(0.0, size.width - label.width);
      if (left < free) continue;
      free = left + label.width + 14;
      canvas.drawLine(
        Offset(x, plot.bottom),
        Offset(x, plot.bottom + 5),
        Paint()..color = Palco.veil(.25),
      );
      label.paint(canvas, Offset(left, plot.bottom + 9));
    }

    if (hover case final i?) {
      final x = chart.x(plot, i.toDouble());
      canvas.drawLine(
        Offset(x, plot.top),
        Offset(x, plot.bottom),
        Paint()..color = Palco.veil(.16),
      );
    }

    final line = chart.line;
    if (line.length >= _trendFrom) {
      final values = [for (final i in line) chart.values[i]];
      final path = Path();
      final steps = math.min(400, (line.length - 1) * 10);
      for (var s = 0; s <= steps; s++) {
        final at = (line.length - 1) * s / steps;
        final k = math.min(at.floor(), line.length - 2);
        final i = line[k] + (line[k + 1] - line[k]) * (at - k);
        final to = Offset(chart.x(plot, i), chart.y(plot, trendAt(values, at)));
        s == 0 ? path.moveTo(to.dx, to.dy) : path.lineTo(to.dx, to.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = Palco.turquoise.withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Com muitas sessões os pontos encolhem para não virarem uma faixa.
    final step = plot.width / math.max(1, chart.points.length - 1);
    final r = (step * .4).clamp(2.5, 6.0);
    for (final (i, p) in chart.points.indexed) {
      final at = chart.at(plot, i);
      if (p.apart != null || chart.odd.containsKey(i)) {
        canvas.drawCircle(
          at,
          r - 1,
          Paint()
            ..color = Palco.veil(.32)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        continue;
      }
      canvas
        ..drawCircle(at, r + 1.5, Paint()..color = Palco.surface)
        ..drawCircle(
          at,
          r,
          Paint()..color = i == chart.best ? Palco.amber : Palco.turquoise,
        );
    }
    canvas.drawCircle(
      chart.at(plot, selected),
      r + 5,
      Paint()
        ..color = Palco.coral
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    if (hover case final i? when i != selected) {
      canvas.drawCircle(
        chart.at(plot, i),
        r + 5,
        Paint()
          ..color = Palco.text
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    if (chart.best case final i?) {
      final label = _text(
        '★ ${chart.measure.show(chart.values[i])}',
        inter(13, weight: FontWeight.w700, color: Palco.amber),
      );
      final at = chart.at(plot, i);
      final above = at.dy - r - 10 - label.height;
      label.paint(
        canvas,
        Offset(
          (at.dx - label.width / 2).clamp(plot.left, size.width - label.width),
          above < 0 ? at.dy + r + 10 : above,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_EvolutionPainter old) =>
      old.chart.points != chart.points ||
      old.chart.measure != chart.measure ||
      old.selected != selected ||
      old.hover != hover;
}
