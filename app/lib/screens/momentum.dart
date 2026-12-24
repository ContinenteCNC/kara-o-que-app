import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/settings.dart';
import '../src/rust/api/stage.dart';
import '../texts.dart';
import '../theme.dart';

/// Níveis do embalo, do mais frio ao fogo.
enum Heat {
  cold,
  warm,
  hot,
  fire;

  /// O nível de um contador; os degraus vêm do Rust.
  static Heat of(num value, List<num> steps) =>
      values[steps.where((s) => value >= s).length];

  Color get color => switch (this) {
    cold => Palco.secondary,
    warm => Palco.amber,
    hot => const Color(0xFFFF8A3D),
    fire => const Color(0xFFFF4A26),
  };

  String get label => switch (this) {
    cold => tr.momentumCold,
    warm => tr.momentumWarm,
    hot => tr.momentumHot,
    fire => tr.momentumFire,
  };
}

String difficultyName(Difficulty d) => switch (d) {
  Difficulty.easy => tr.difficultyEasy,
  Difficulty.medium => tr.difficultyMedium,
  Difficulty.hard => tr.difficultyHard,
};

/// Número entre 0 e 1 que parece sorteado, mas é sempre o mesmo para o mesmo `n`.
double scatter(num n) {
  final v = math.sin(n * 127.1 + 11.7) * 43758.5453;
  return v - v.floorToDouble();
}

/// Dois mostradores: embalo (sobe a cada caixa acertada e cai a cada errada) e cobertura (quanto das
/// últimas caixas foi cantado no tom). Só mostram; não mudam a nota. Nos dois, o segundo nível solta faíscas, o
/// terceiro também fumaça, cada vez mais grossa, e no quarto elas acendem o fogo; um erro dá um tranco no ponteiro.
///
/// Toda a animação anda com o tempo da música: em pausa, ela para junto.
class Gauges extends StatefulWidget {
  const Gauges(this.song, this.frame, {super.key});

  final SongView song;
  final ValueListenable<Frame> frame;

  /// O tamanho médio, em que tudo é desenhado.
  static const _design = Size(284, 164);

  /// Quanto da largura eles ocupam nesta música, com a margem; 0 = desligados.
  static double corner(SongView song) =>
      song.showMomentum ? _design.width * song.gaugeScale + 8 : 0;

  @override
  State<Gauges> createState() => _GaugesState();
}

class _GaugesState extends State<Gauges> {
  late final _motion = _Motion(
    widget.song.momentumSteps,
    widget.song.coverSteps,
    widget.frame.value,
  );

  @override
  void initState() {
    super.initState();
    widget.frame.addListener(_follow);
  }

  @override
  void dispose() {
    widget.frame.removeListener(_follow);
    super.dispose();
  }

  void _follow() => _motion.follow(widget.frame.value);

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox.fromSize(
      size: Gauges._design * widget.song.gaugeScale,
      child: FittedBox(
        child: CustomPaint(
          size: Gauges._design,
          painter: _GaugesPainter(
            _motion,
            widget.frame,
            difficultyName(widget.song.difficulty),
          ),
        ),
      ),
    ),
  );
}

/// O que muda de um quadro para o outro.
class _Motion {
  _Motion(this.steps, this.coverSteps, Frame first)
    : t = first.t,
      count = first.momentum,
      cover = first.cover {
    needle = _place(count);
    coverNeedle = _known;
  }

  final List<int> steps;
  final List<double> coverSteps;
  double t;
  int count;

  /// Onde o ponteiro está no arco, de 0 a 1; ele desliza até o lugar do contador.
  late double needle;

  /// Cobertura das últimas caixas (0 a 1; `NaN` = ainda são poucas) e onde o ponteiro dela está.
  double cover;
  late double coverNeedle;
  double get _known => cover.isNaN ? 0 : cover;

  /// Instantes (s da música) do último acerto e do último erro.
  double up = -10, down = -10;

  Heat get heat => Heat.of(count, steps);

  /// O nível da cobertura. Ela oscila em volta dos degraus: para descer, precisa cair [_slack] abaixo deles, senão o
  /// fogo piscaria.
  late Heat coverHeat = Heat.of(_known, coverSteps);
  static const _slack = .05;

  /// Instantes (s da música) em que cada mostrador pegou fogo.
  double lit = -10, coverLit = -10;

  /// Quanto falta para o fogo, de 0 (entrou no terceiro nível) a 1.
  double get near => (needle * 4 - Heat.hot.index).clamp(0, 1);
  double get coverNear =>
      ((coverNeedle - coverSteps[1]) / (coverSteps[2] - coverSteps[1])).clamp(
        0,
        1,
      );

  /// Cada nível ocupa um quarto do arco; o último enche em tantas caixas quantas levou para chegar nele.
  double _place(int count) {
    final level = Heat.of(count, steps).index;
    final from = level == 0 ? 0 : steps[level - 1];
    final to = level < steps.length ? steps[level] : 2 * steps.last;
    return (level + math.min(1, (count - from) / (to - from))) / 4;
  }

  void follow(Frame f) {
    final dt = f.t - t;
    t = f.t;
    cover = f.cover;
    if (dt < 0 || dt > 1) {
      // Pulou para outro ponto: sem efeito de acerto nem de erro.
      count = f.momentum;
      needle = _place(count);
      coverNeedle = _known;
      up = down = lit = coverLit = -10;
      coverHeat = Heat.of(_known, coverSteps);
      return;
    }
    if (f.momentum > count) up = t;
    if (f.momentum < count) down = t;
    if (heat != Heat.fire && Heat.of(f.momentum, steps) == Heat.fire) lit = t;
    count = f.momentum;
    final now = Heat.of(_known, coverSteps);
    final held = Heat.of(_known + _slack, coverSteps);
    if (now.index > coverHeat.index) {
      coverHeat = now;
      if (now == Heat.fire) coverLit = t;
    } else if (held.index < coverHeat.index) {
      coverHeat = held;
    }
    final ease = 1 - math.exp(-dt * 9);
    needle += (_place(count) - needle) * ease;
    coverNeedle += (_known - coverNeedle) * ease;
  }
}

class _GaugesPainter extends CustomPainter {
  _GaugesPainter(this.motion, ValueListenable<Frame> frame, this.difficulty)
    : super(repaint: frame);

  final _Motion motion;

  /// Embaixo, entre os dois mostradores.
  final String difficulty;

  /// O arco vai de -[_sweep] a +[_sweep] em volta do topo (radianos).
  static const _sweep = math.pi * .7;
  static const _radius = 48.0;

  /// Do centro à borda do mostrador.
  static const _face = 61.0;

  static final _texts = <(String, double, Color), TextPainter>{};

  static TextPainter _text(String text, double size, Color color) {
    if (_texts.length > 200) _texts.clear();
    return _texts.putIfAbsent(
      (text, size, color),
      () => TextPainter(
        text: TextSpan(
          text: text,
          style: size > 20
              ? sora(size, FontWeight.w800, color: color)
              : inter(size, weight: FontWeight.w700, color: color),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final m = motion, t = m.t, heat = m.heat;
    // De 1 a 0 logo depois do acerto; a fumaça dura mais.
    final pulse = heat == Heat.cold
        ? 0.0
        : math.exp(-math.max(0, t - m.up) * 6);
    // Errou: o ponteiro treme forte e o aro acende em vermelho, por meio segundo.
    final fall = math.exp(-math.max(0, t - m.down) * 6);
    final middle = size.height - 74;
    final left = Offset(70, middle), right = Offset(size.width - 70, middle);
    final coverHeat = m.coverHeat;

    // Fumaça e chamas saem por trás da moldura.
    for (final (center, place, h, near, lit) in [
      (left, m.needle, heat, m.near, m.lit),
      (right, m.coverNeedle, coverHeat, m.coverNear, m.coverLit),
    ]) {
      if (h == Heat.hot) _smoke(canvas, center, near, t);
      if (h == Heat.fire) {
        // O fogo nasce num clarão e cresce em meio segundo.
        final age = t - lit;
        _flames(canvas, center, _face + 5, place, math.min(1, age / .5), t);
        final flash = math.exp(-age * 7);
        if (flash > .02) {
          final glow = _face + 24 + 22 * (1 - flash);
          const light = Color(0xFFFFE9A8);
          canvas.drawCircle(
            center,
            glow,
            Paint()
              ..shader = RadialGradient(
                colors: [
                  light.withValues(alpha: flash),
                  light.withValues(alpha: 0),
                ],
                stops: const [.65, 1],
              ).createShader(Rect.fromCircle(center: center, radius: glow)),
          );
        }
      }
    }
    _cowl(canvas, size, left, right);
    final mode = _text(difficulty, 11, Palco.secondary);
    mode.paint(
      canvas,
      Offset((size.width - mode.width) / 2, middle + 55 - mode.height / 2),
    );

    _dial(
      canvas,
      left,
      place: m.needle,
      zones: [for (final h in Heat.values) (h.index / 4, h.color)],
      number: '${m.count}',
      name: heat.label,
      color: heat.color,
      dim: heat == Heat.cold,
      pulse: pulse,
      fall: fall,
      wobble: _shake(heat, t) + .07 * fall * math.sin((t - m.down) * 45),
    );
    final unknown = m.cover.isNaN;
    _dial(
      canvas,
      right,
      place: m.coverNeedle,
      zones: [
        for (final h in Heat.values)
          (h == Heat.cold ? 0 : m.coverSteps[h.index - 1], h.color),
      ],
      number: unknown ? '–' : percent(m.cover),
      name: tr.cover,
      color: coverHeat.color,
      dim: unknown || coverHeat == Heat.cold,
      wobble: _shake(coverHeat, t + 5),
    );

    for (final (center, place, h) in [
      (left, m.needle, heat),
      (right, m.coverNeedle, coverHeat),
    ]) {
      if (h != Heat.cold) _sparks(canvas, center, place, t, h);
    }
  }

  /// Tremor do ponteiro: leve no terceiro nível, mais forte no fogo.
  static double _shake(Heat heat, double t) =>
      .012 *
      math.sin(t * 61) *
      switch (heat) {
        Heat.hot => .7,
        Heat.fire => 1.3,
        _ => 0,
      };

  /// Fumaça que sobe sem parar e engrossa quando o fogo está perto (`near` de 0 a 1).
  static void _smoke(Canvas canvas, Offset center, double near, double t) {
    const puffs = 14;
    for (var i = 0; i < puffs; i++) {
      final life = t * .55 + i / puffs;
      final age = life - life.floor();
      final seed = i + 17 * (life.floor() % 89);
      final x = (scatter(seed) - .5) * 80 * (1 - .3 * age);
      canvas.drawCircle(
        center.translate(
          x + 6 * math.sin(age * 5 + i),
          -_face * .75 - 52 * age,
        ),
        6 + 4 * near + 11 * age,
        Paint()
          ..color = const Color(0xFFB8BECC).withValues(
            alpha: (.16 + .3 * near) * math.min(1, age * 6) * (1 - age),
          ),
      );
    }
  }

  static Offset _at(Offset center, double place, double r) {
    final a = (place * 2 - 1) * _sweep;
    return center.translate(r * math.sin(a), -r * math.cos(a));
  }

  /// A capa do painel, com um só contorno em volta dos dois mostradores.
  void _cowl(Canvas canvas, Size size, Offset left, Offset right) {
    Path around(double r) => Path.combine(
      PathOperation.union,
      Path.combine(
        PathOperation.union,
        Path()..addOval(Rect.fromCircle(center: left, radius: r)),
        Path()..addOval(Rect.fromCircle(center: right, radius: r)),
      ),
      Path()..addRRect(
        RRect.fromLTRBR(
          left.dx,
          left.dy - r * .72,
          right.dx,
          left.dy + r,
          const Radius.circular(4),
        ),
      ),
    );
    final shape = around(_face + 8);
    canvas
      ..drawPath(
        shape,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF34405F), Color(0xFF161D31)],
          ).createShader(shape.getBounds()),
      )
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Palco.veil(.55), Palco.veil(.06)],
          ).createShader(shape.getBounds()),
      );
  }

  void _dial(
    Canvas canvas,
    Offset center, {
    required double place,
    required List<(double, Color)> zones,
    required String number,
    required String name,
    required Color color,
    required bool dim,
    double pulse = 0,
    double fall = 0,
    double wobble = 0,
  }) {
    final disc = Rect.fromCircle(center: center, radius: _face);
    canvas
      ..drawCircle(
        center,
        _face,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xFF1A2238), Color(0xFF080C17)],
          ).createShader(disc),
      )
      // Aro metálico: claro em cima, escuro embaixo.
      ..drawCircle(
        center,
        _face,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE6EAF2), Color(0xFF6B758E), Color(0xFF2B344C)],
          ).createShader(disc),
      );
    if (fall > .02) {
      canvas.drawCircle(
        center,
        _face,
        Paint()
          ..color = Palco.bad.withValues(alpha: fall)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }
    if (pulse > .02) {
      canvas.drawCircle(
        center,
        _face + 8 * (1 - pulse),
        Paint()
          ..color = color.withValues(alpha: .8 * pulse)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    final arc = Rect.fromCircle(center: center, radius: _radius);
    const start = -math.pi / 2 - _sweep, whole = _sweep * 2, gap = .025;
    for (final (i, (from, zone)) in zones.indexed) {
      final to = i + 1 < zones.length ? zones[i + 1].$1 : 1.0;
      final a = start + whole * from + gap;
      final length = whole * (to - from) - 2 * gap;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = zone.withValues(alpha: .38);
      canvas.drawArc(arc, a, length, false, paint);
      final filled = ((place - from) / (to - from)).clamp(0.0, 1.0) * length;
      if (filled > 0) {
        canvas.drawArc(arc, a, filled, false, paint..color = zone);
      }
    }

    for (var i = 0; i <= 20; i++) {
      final long = i % 5 == 0;
      canvas.drawLine(
        _at(center, i / 20, _radius - (long ? 12 : 8)),
        _at(center, i / 20, _radius - 4),
        Paint()
          ..color = Palco.veil(long ? .75 : .3)
          ..strokeWidth = long ? 2 : 1,
      );
    }
    // Ponteiro de carro: fino na ponta, com o eixo no centro.
    final tip = _at(center, place + wobble, _radius + 1);
    final way = (tip - center) / (tip - center).distance;
    final side = Offset(-way.dy, way.dx) * 3.2;
    final back = center - way * 9;
    canvas
      ..drawPath(
        Path()
          ..moveTo(back.dx + side.dx, back.dy + side.dy)
          ..lineTo(tip.dx, tip.dy)
          ..lineTo(back.dx - side.dx, back.dy - side.dy)
          ..close(),
        Paint()..color = Palco.coral,
      )
      ..drawCircle(center, 7, Paint()..color = const Color(0xFF3A4560))
      ..drawCircle(center, 3, Paint()..color = const Color(0xFF0B101D));

    final value = _text(number, 21, dim ? Palco.secondary : Palco.text);
    canvas
      ..save()
      ..translate(center.dx, center.dy + 23)
      ..scale(1 + .28 * pulse);
    value.paint(canvas, Offset(-value.width / 2, -value.height / 2));
    canvas.restore();
    // Encolhe o que não couber dentro do aro.
    final label = _text(name, 10.5, color);
    final fit = math.min(1.0, 66 / label.width);
    canvas
      ..save()
      ..translate(center.dx, center.dy + 43)
      ..scale(fit);
    label.paint(canvas, Offset(-label.width / 2, -label.height / 2));
    canvas.restore();
  }

  /// Línguas de fogo em volta do arco, até onde ele está cheio.
  static void _flames(
    Canvas canvas,
    Offset center,
    double r,
    double upTo,
    double grown,
    double t,
  ) {
    Offset at(double place, double radius) => _at(center, place, radius);
    const tongues = 15;
    for (final (tall, color) in const [
      (1.0, Color(0xB3E8301C)),
      (.68, Color(0xCCFF7A1F)),
      (.38, Color(0xE6FFD257)),
    ]) {
      final path = Path();
      for (var i = 0; i < tongues; i++) {
        final place = (i + .5) / tongues;
        if (place > upTo) break;
        final flicker =
            (.62 +
                .25 * math.sin(t * (9 + 5 * scatter(i)) + i * 2.1) +
                .13 * math.sin(t * 23 + i * 4.7)) *
            grown;
        final a = at(place - .055, r), b = at(place + .055, r);
        final root = at(place, r + 6);
        // O fogo sobe: a ponta sai do arco e vai para cima.
        final out = at(place, r + 6 + 14 * tall * flicker);
        final tip = out.translate(
          3 * math.sin(t * 7 + i),
          -20 * tall * flicker,
        );
        path
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(
            (a.dx + out.dx) / 2 + (a.dx - root.dx) * .5,
            (a.dy + out.dy) / 2,
            tip.dx,
            tip.dy,
          )
          ..quadraticBezierTo(
            (b.dx + out.dx) / 2 + (b.dx - root.dx) * .5,
            (b.dy + out.dy) / 2,
            b.dx,
            b.dy,
          )
          ..close();
      }
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  /// Faíscas que saem da ponta do ponteiro.
  static void _sparks(
    Canvas canvas,
    Offset center,
    double place,
    double t,
    Heat heat,
  ) {
    const edge = _face;
    final n = heat == Heat.fire ? 14 : 9;
    for (var i = 0; i < n; i++) {
      final life = t * 1.4 + i / n;
      final age = life - life.floor();
      final seed = i + 31 * (life.floor() % 97);
      final from = _at(center, place, edge + 4);
      final to = _at(
        center,
        place + (scatter(seed) - .5) * .35,
        edge + 14 + 26 * scatter(seed + 7),
      );
      final p = Offset.lerp(from, to, 1 - (1 - age) * (1 - age))!;
      canvas.drawCircle(
        p.translate(0, 10 * age * age),
        2.2 * (1 - age) + .4,
        Paint()
          ..color = Color.lerp(
            const Color(0xFFFFF0B0),
            heat.color,
            age,
          )!.withValues(alpha: 1 - age),
      );
    }
  }

  @override
  bool shouldRepaint(_GaugesPainter old) =>
      old.motion != motion || old.difficulty != difficulty;
}
