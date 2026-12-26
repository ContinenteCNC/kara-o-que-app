import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/stage.dart';
import '../theme.dart';
import 'momentum.dart';

/// Comparando os detectores: a curva do YIN (a principal), a do SwiftF0 ou as duas.
enum Voices { main, rival, both }

const yinColor = Palco.text;
const swiftF0Color = Color(0xFF00D5FF);

/// A curva do SwiftF0 onde o YIN não achou altura.
const onlySwiftF0Color = Color(0xFFFF8A1F);

/// Notas em caixas e a voz do cantor como curva contínua.
class NotesPainter extends CustomPainter {
  NotesPainter(
    this.song,
    this.frame, {
    this.original,
    this.greenHits = false,
    this.voices = Voices.both,
  }) : super(repaint: frame) {
    // Uma faixa por semitom e dois semitons de folga em cima e embaixo, como no Karaokê 1.x.
    _low = song.low - 2.5;
    _high = song.high + 2.5;
  }

  final SongView song;
  final ValueListenable<Frame> frame;

  /// Curva da voz original; `null` = escondida.
  final OriginalVoice? original;

  /// Acertos em verde (tecla L), como no Karaokê 1.x: caixa acertada verde e a curva verde por cima
  /// dela, branca no resto; 5 px, sem contorno. Desligado: a mesma caixa verde e a curva toda branca com contorno.
  final bool greenHits;

  /// Comparando os detectores (`song.compare`): de quem é a curva deste painel.
  final Voices voices;
  late final double _low;
  late final double _high;

  /// Onde fica o "agora", em fração da largura, e segundos de música à frente: os do Karaokê 1.x
  /// (NOW_FRAC, VISIBLE_SECONDS), que dão menos caixas à frente e rolagem mais rápida.
  static const nowAt = .20;
  static const after = 5.0;

  /// Segundos antes do agora, na mesma escala.
  static const before = after * nowAt / (1 - nowAt);

  /// Salto maior que isto (semitons) separa a curva em pedaços. A falha da detecção que ainda é ligada
  /// por cima vem das Configurações (`song.curveGap`, padrão 0).
  static const _jump = 6.0;

  /// Quanto a ponta da curva fica antes do agora (s). Zero desde a 0.10.2, escolhido pelo dono: a ponta
  /// treme um pouco (os pontos chegam em rajadas), mas responde mais rápido que com os 25 ms da 0.8.9.
  static const _settle = 0.0;

  /// Cor das caixas: o violeta da paleta, cheio, para o turquesa do acerto aparecer por cima.
  static const _box = Color(0xFFA78BFA);

  static const _names = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B', //
  ];
  static final _labels = <int, TextPainter>{};

  static TextPainter _label(int pitch) => _labels.putIfAbsent(pitch, () {
    final midi = 60 + pitch;
    return TextPainter(
      text: TextSpan(
        text: '${_names[midi % 12]}${midi ~/ 12 - 1}',
        style: TextStyle(fontSize: 11, color: Palco.veil(.32)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  });

  @override
  void paint(Canvas canvas, Size size) {
    final f = frame.value;
    canvas.clipRect(Offset.zero & size);
    final perSemitone = size.height / (_high - _low);
    double x(double t) => size.width * (nowAt + (t - f.t) / (before + after));
    double y(double pitch) => (_high - pitch) * perSemitone;

    final stripe = Paint()..color = Palco.veil(.018);
    for (var p = _low.ceil(); p <= _high; p++) {
      if (p.isEven) {
        canvas.drawRect(
          Rect.fromLTWH(0, y(p + .5), size.width, perSemitone),
          stripe,
        );
      }
    }

    // Nome de cada semitom à esquerda, como no Karaokê 1.x (0 = C4).
    // Num painel baixo eles ficariam uns sobre os outros: só um sim, um não.
    for (var p = _low.ceil(); p <= _high.floor(); p++) {
      if (perSemitone < 13 && p.isOdd) continue;
      final label = _label(p);
      label.paint(canvas, Offset(6, y(p.toDouble()) - label.height / 2));
    }

    final from = f.t - before - 1, to = f.t + after;
    // A voz acerta quando a curva passa por dentro da caixa.
    final height = 2 * song.tolerance * perSemitone;
    RRect box(double a, double b, int pitch, double inset) {
      final rect = Rect.fromLTRB(
        x(a),
        y(pitch.toDouble()) - height / 2,
        math.max(x(b), x(a) + 3),
        y(pitch.toDouble()) + height / 2,
      ).deflate(math.min(inset, (x(b) - x(a)) / 3));
      final radius = math.min(12.6 - inset, rect.shortestSide / 2);
      return RRect.fromRectAndRadius(rect, Radius.circular(radius));
    }

    for (final n in song.notes) {
      if (n.end < from || n.start > to) continue;
      final (fill, stroke) = switch (n.kind) {
        NoteKind.normal => (_box, _box.withValues(alpha: .85)),
        NoteKind.golden => (Palco.amber, Palco.amber),
        NoteKind.free => (Palco.note, Palco.note.withValues(alpha: .35)),
      };
      final shape = box(n.start, n.end, n.pitch, 0);
      canvas
        ..drawRRect(
          shape,
          Paint()
            // Roxo tão opaco quanto o verde do acerto (pedido do dono, 0.10.1).
            ..color = fill.withValues(
              alpha: switch (n.kind) {
                NoteKind.normal => .85,
                NoteKind.golden => .30,
                NoteKind.free => .10,
              },
            ),
        )
        ..drawRRect(
          shape,
          Paint()
            ..color = stroke
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }

    // Caixa acertada: o mesmo verde nos dois modos (0.10.9, pedido do dono).
    final hit = Paint()..color = const Color(0xFF5AEB82);
    // Com as duas curvas juntas, o verde seria de qual delas? Só aparece nos painéis separados.
    final hits = !song.compare
        ? f.hits
        : switch (voices) {
            Voices.main => f.hits,
            Voices.rival => f.rivalHits,
            Voices.both => const <double>[],
          };
    for (var i = 0; i + 2 < hits.length; i += 3) {
      final n = song.notes[hits[i].toInt()];
      canvas.drawRRect(box(hits[i + 1], hits[i + 2], n.pitch, 2), hit);
    }

    if (original case final o?) {
      final first = math.max(0, (from / o.hopS).floor());
      final last = math.min(o.pitch.length, (to / o.hopS).ceil());
      final path = Path();
      var previous = double.nan;
      for (var i = first; i < last; i++) {
        final pitch = o.pitch[i];
        if (!pitch.isNaN) {
          final at = Offset(x(i * o.hopS), y(pitch));
          // Comparar com NaN dá falso: depois de um silêncio começa outro pedaço.
          (pitch - previous).abs() < _jump
              ? path.lineTo(at.dx, at.dy)
              : path.moveTo(at.dx, at.dy);
        }
        previous = pitch;
      }
      canvas.drawPath(
        path,
        Paint()
          // Comparando, o laranja é de onde só o SwiftF0 achou altura.
          ..color = song.compare ? Palco.secondary : Palco.original
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final now = size.width * nowAt;
    final dash = Paint()
      ..color = Palco.text.withValues(alpha: .35)
      ..strokeWidth = 2;
    void present() {
      for (var top = 0.0; top < size.height; top += 10) {
        canvas.drawLine(Offset(now, top), Offset(now, top + 4), dash);
      }
    }

    if (song.compare) {
      _compared(canvas, f, x, y);
      present();
      return;
    }
    bool inHit(double t) {
      for (var i = 0; i + 2 < f.hits.length; i += 3) {
        if (t >= f.hits[i + 1] && t <= f.hits[i + 2]) return true;
      }
      return false;
    }

    final ([curve, green], tip) = _trace(
      f,
      f.curveT,
      f.curvePitch,
      2,
      (t) => greenHits && inHit(t) ? 1 : 0,
      x,
      y,
    );
    if (song.showMomentum) _trail(canvas, f, x, y);
    // Curva branca, como no Karaokê 1.x.
    final line = Paint()
      ..color = Palco.text
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (greenHits) {
      canvas
        ..drawPath(
          curve,
          Paint.from(line)
            ..strokeWidth = 5
            ..color = const Color(0xFFF5F5FA),
        )
        ..drawPath(
          green,
          Paint.from(line)
            ..strokeWidth = 5
            ..color = const Color(0xFF78FF96),
        );
    } else {
      canvas
        ..drawPath(
          curve,
          Paint.from(line)
            ..strokeWidth = 10.5
            ..color = Palco.text.withValues(alpha: .12),
        )
        // Contorno escuro: a curva continua visível por cima do trecho acertado.
        ..drawPath(
          curve,
          Paint.from(line)
            ..strokeWidth = 6
            ..color = Palco.background.withValues(alpha: .7),
        )
        ..drawPath(curve, Paint.from(line)..strokeWidth = 3.5);
    }

    present();
    if (tip != null) _tip(canvas, f, tip, x, y, Palco.text);
  }

  /// A voz chega um pouco depois do som: uma bolinha pequena na ponta da curva, como no 1.x.
  void _tip(
    Canvas canvas,
    Frame f,
    (double, double) tip,
    double Function(double) x,
    double Function(double) y,
    Color color,
  ) {
    if (f.t - tip.$1 >= .3) return;
    canvas.drawCircle(Offset(x(tip.$1), y(tip.$2)), 6, Paint()..color = color);
  }

  /// As curvas dos dois detectores, ou só a deste painel. Juntas, a do YIN é uma faixa larga e a do SwiftF0, um fio
  /// por dentro dela: onde concordam, as duas continuam à vista.
  void _compared(
    Canvas canvas,
    Frame f,
    double Function(double) x,
    double Function(double) y,
  ) {
    final together = voices == Voices.both;
    void draw(
      List<double> t,
      List<double> pitch,
      List<Color> colors,
      int Function(double) part,
      double width,
    ) {
      final (parts, tip) = _trace(f, t, pitch, colors.length, part, x, y);
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final path in parts) {
        canvas.drawPath(
          path,
          Paint.from(line)
            ..strokeWidth = width + 2.5
            ..color = Palco.background.withValues(alpha: .8),
        );
      }
      for (final (i, path) in parts.indexed) {
        canvas.drawPath(
          path,
          Paint.from(line)
            ..strokeWidth = width
            ..color = colors[i],
        );
      }
      if (tip != null) _tip(canvas, f, tip, x, y, colors[part(tip.$1)]);
    }

    // Só o SwiftF0 achou altura: laranja. Fora de qualquer nota, onde pode ser um engano dele, laranja apagado.
    int only(double t) {
      if (_heardAt(f.curveT, f.curvePitch, t)) return 0;
      return song.notes.any((n) => n.start <= t && t <= n.end) ? 1 : 2;
    }

    if (voices != Voices.rival) {
      draw(
        f.curveT,
        f.curvePitch,
        const [yinColor],
        (_) => 0,
        together ? 8 : 3.5,
      );
    }
    if (voices != Voices.main) {
      draw(
        f.rivalT,
        f.rivalPitch,
        [
          swiftF0Color,
          onlySwiftF0Color,
          onlySwiftF0Color.withValues(alpha: .5),
        ],
        only,
        together ? 3 : 3.5,
      );
    }
  }

  /// O ponto mais próximo de `t` tem altura? Sem nenhum ponto por perto não dá para dizer que falhou.
  static bool _heardAt(List<double> ts, List<double> pitches, double t) {
    var low = 0, high = ts.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      ts[middle] < t ? low = middle + 1 : high = middle;
    }
    if (low == ts.length || (low > 0 && t - ts[low - 1] < ts[low] - t)) low--;
    if (low < 0 || (ts[low] - t).abs() > .03) return true;
    return !pitches[low].isNaN;
  }

  /// A curva em `count` partes, conforme `part` do instante, e a ponta (instante e altura).
  (List<Path>, (double, double)?) _trace(
    Frame f,
    List<double> ts,
    List<double> pitches,
    int count,
    int Function(double) part,
    double Function(double) x,
    double Function(double) y,
  ) {
    final paths = [for (var i = 0; i < count; i++) Path()];
    final curve = paths.first;
    double? lastT, lastPitch;

    // Os pontos chegam em rajadas (de 0 a 3 por quadro de tela; a ponta oscila uns ±15 ms em volta
    // do agora). A curva vai só até um instante que anda junto com a música, um pouco antes do
    // agora: a ponta desliza em vez de pular.
    final cut = f.t - _settle;
    // Falha = tempo sem altura entre dois pontos com altura: a distância entre eles menos um passo da
    // análise. Até `song.curveGap` a linha passa por cima; 0 = quebra em toda falha, como no Karaokê 1.x.
    final step = song.analyses > 0 ? 1 / song.analyses : 1 / 60;
    final maxApart = song.curveGap + step * 1.5;
    for (var i = 0; i < ts.length; i++) {
      var t = ts[i], pitch = pitches[i];
      if (pitch.isNaN) continue;
      if (t > cut) {
        if (lastT == null || lastT >= cut || t - lastT > maxApart) break;
        // Último pedaço: até o corte, no meio do caminho entre os dois pontos.
        pitch = lastPitch! + (pitch - lastPitch) * (cut - lastT) / (t - lastT);
        t = cut;
      }
      final joined =
          lastT != null &&
          t - lastT <= maxApart &&
          (pitch - lastPitch!).abs() < _jump;
      final at = joined ? part(t) : 0;
      if (at > 0) {
        paths[at]
          ..moveTo(x(lastT!), y(lastPitch!))
          ..lineTo(x(t), y(pitch));
        curve.moveTo(x(t), y(pitch));
      } else if (joined) {
        curve.lineTo(x(t), y(pitch));
      } else {
        curve.moveTo(x(t), y(pitch));
      }
      lastT = t;
      lastPitch = pitch;
      if (t >= cut) break;
    }
    return (paths, lastT == null ? null : (lastT, lastPitch!));
  }

  /// Rastro do embalo, por baixo da curva: faíscas, depois também fumaça, depois fogo. Nasce forte na ponta e esmaece
  /// ao longo dela.
  void _trail(
    Canvas canvas,
    Frame f,
    double Function(double) x,
    double Function(double) y,
  ) {
    final steps = song.momentumSteps;
    final heat = Heat.of(f.momentum, steps);
    if (heat == Heat.cold) return;
    // Quanto falta para o fogo: a fumaça engrossa.
    final near = ((f.momentum - steps[1]) / (steps[2] - steps[1])).clamp(0, 1);
    const lasts = .9;
    for (var i = 0; i < f.curveT.length; i++) {
      final t = f.curveT[i], pitch = f.curvePitch[i];
      final age = (f.t - t) / lasts;
      if (age < 0 || age > 1 || pitch.isNaN) continue;
      // O mesmo ponto da voz tem sempre a mesma sorte, em qualquer quadro.
      final luck = (t * 60).round();
      if (heat == Heat.fire) {
        final sway = math.sin(f.t * 11 + luck * .9) * 4 * age;
        canvas.drawCircle(
          Offset(x(t) + sway, y(pitch) - 26 * age * (.5 + scatter(luck))),
          3 + 9 * (1 - age),
          Paint()
            ..color = Color.lerp(
              const Color(0xFFFFC23D),
              const Color(0xFFE8301C),
              math.min(1, age * 1.6),
            )!.withValues(alpha: .42 * (1 - age)),
        );
      } else if (heat == Heat.hot && luck.isEven) {
        canvas.drawCircle(
          Offset(
            x(t) + (scatter(luck) - .5) * 16 * age,
            y(pitch) - 46 * age * (.5 + scatter(luck + 2)),
          ),
          5 + 3 * near + 9 * age,
          Paint()
            ..color = const Color(0xFFB8BECC)
                .withValues(alpha: (.12 + .16 * near) * (1 - age)),
        );
      }
      if (luck % 4 != 0) continue;
      canvas.drawCircle(
        Offset(
          x(t) + (scatter(luck + 3) - .5) * 40 * age,
          y(pitch) - 85 * age * (.4 + scatter(luck + 5)),
        ),
        2.4 * (1 - age) + .4,
        Paint()..color = const Color(0xFFFFD98A).withValues(alpha: 1 - age),
      );
    }
  }

  @override
  bool shouldRepaint(NotesPainter old) =>
      old.song != song ||
      old.frame != frame ||
      old.original != original ||
      old.voices != voices;
}

/// Forma de onda da música com a da voz por cima, a precisão de cada frase e o ponto atual.
class WavePainter extends CustomPainter {
  WavePainter(this.song, this.frame, {required this.voice})
    : super(repaint: frame);

  final SongView song;
  final ValueListenable<Frame> frame;

  /// Cor da onda da voz.
  final Color voice;

  /// Faixa das frases, embaixo.
  static const _strip = 5.0;

  Size? _size;
  late Path _music, _voice;

  Path _shape(List<double> wave, Size size) {
    final path = Path();
    if (wave.isEmpty) return path;
    final middle = (size.height - _strip - 3) / 2;
    final width = size.width.floor();
    for (var i = 0; i < width; i++) {
      final from = i * wave.length ~/ width;
      final to = math.max(from + 1, (i + 1) * wave.length ~/ width);
      var peak = 0.0;
      for (var k = from; k < to; k++) {
        peak = math.max(peak, wave[k]);
      }
      final half = math.max(.5, peak * middle);
      path.addRect(
        Rect.fromLTRB(i.toDouble(), middle - half, i + 1, middle + half),
      );
    }
    return path;
  }

  static Color _quality(double precision) => switch (precision) {
    < .5 => Palco.bad,
    < .8 => Color.lerp(Palco.bad, Palco.amber, (precision - .5) / .3)!,
    _ => Color.lerp(Palco.amber, Palco.good, (precision - .8) / .2)!,
  };

  @override
  void paint(Canvas canvas, Size size) {
    if (_size != size) {
      _size = size;
      _music = _shape(song.wave, size);
      _voice = _shape(song.voiceWave, size);
    }
    double x(double t) =>
        song.seconds <= 0 ? 0 : (t / song.seconds).clamp(0, 1) * size.width;
    final at = x(frame.value.t);

    // O que já tocou fica mais claro.
    void waves(Rect part, double alpha) {
      canvas
        ..save()
        ..clipRect(part)
        ..drawPath(_music, Paint()..color = Palco.note.withValues(alpha: alpha))
        ..drawPath(_voice, Paint()..color = voice.withValues(alpha: alpha))
        ..restore();
    }

    waves(Rect.fromLTRB(0, 0, at, size.height), 1);
    waves(Rect.fromLTRB(at, 0, size.width, size.height), .6);

    final scores = frame.value.lines;
    for (final (i, line) in song.lines.indexed) {
      final precision = i < scores.length ? scores[i] : double.nan;
      final from = x(song.notes[line.first].start);
      final to = x(song.notes[line.end - 1].end);
      canvas.drawRRect(
        RRect.fromLTRBR(
          from,
          size.height - _strip,
          math.max(to, from + 2),
          size.height,
          const Radius.circular(2),
        ),
        Paint()
          ..color = precision.isNaN ? Palco.veil(.14) : _quality(precision),
      );
    }

    canvas.drawRRect(
      RRect.fromLTRBR(
        at - 1.5,
        0,
        at + 1.5,
        size.height,
        const Radius.circular(1.5),
      ),
      Paint()..color = Palco.coral,
    );
  }

  @override
  bool shouldRepaint(WavePainter old) =>
      old.song != song || old.frame != frame || old.voice != voice;
}

/// Ponteiro de afinação: quanto a voz está acima ou abaixo do centro da nota, de -1 a +1
/// semitom. Zero aponta para cima, abaixo do tom vai para a esquerda, acima para a direita. Só
/// mostra: a nota continua contando pela caixa.
class NeedlePainter extends CustomPainter {
  NeedlePainter(this.offset, {required this.on});

  /// Semitons até o centro da nota (o ponteiro para no fim da escala).
  final double offset;

  /// A voz está numa nota agora; senão o ponteiro fica onde estava, apagado.
  final bool on;

  /// Abertura do arco para cada lado (radianos), e quantos semitons ela mostra.
  static const _sweep = math.pi / 3;
  static const _range = 1.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 6);
    final r = math.min(size.width / 2, size.height) - 10;
    // k: semitons, de -_range a +_range.
    Offset at(double k, double radius) => center.translate(
      radius * math.sin(k / _range * _sweep),
      -radius * math.cos(k / _range * _sweep),
    );
    final arc = Rect.fromCircle(center: center, radius: r);
    final start = -math.pi / 2 - _sweep;
    // Faixas: verde dentro da caixa (±0,5, onde a nota conta), amarelo até 0,75, vermelho depois.
    for (final (from, to, color) in [
      (-1.0, -.75, Palco.bad),
      (-.75, -.5, Palco.amber),
      (-.5, .5, Palco.good),
      (.5, .75, Palco.amber),
      (.75, 1.0, Palco.bad),
    ]) {
      canvas.drawArc(
        arc,
        start + (from + _range) / _range * _sweep,
        (to - from) / _range * _sweep,
        false,
        Paint()
          ..color = color.withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6,
      );
    }
    final tick = Paint()
      ..color = Palco.text.withValues(alpha: .6)
      ..strokeWidth = 2;
    for (final k in [-.5, 0.0, .5]) {
      canvas.drawLine(at(k, r - (k == 0 ? 10 : 6)), at(k, r + 6), tick);
    }
    final k = offset.clamp(-_range, _range);
    final color = on ? Palco.text : Palco.dim;
    canvas
      ..drawLine(
        center,
        at(k, r - 4),
        Paint()
          ..color = color
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(center, 5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(NeedlePainter old) => old.offset != offset || old.on != on;
}
