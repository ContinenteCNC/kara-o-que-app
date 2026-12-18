import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/stage.dart';
import '../theme.dart';

/// Notas em caixas e a voz do cantor como curva contínua.
class NotesPainter extends CustomPainter {
  NotesPainter(this.song, this.frame, {this.original}) : super(repaint: frame) {
    // Poucas notas ficariam enormes: mostra pelo menos 16 semitons.
    final extra = math.max(4.0, 16.0 - (song.high - song.low)) / 2;
    _low = song.low - extra;
    _high = song.high + extra;
  }

  final SongView song;
  final ValueListenable<Frame> frame;

  /// Curva da voz original; `null` = escondida.
  final OriginalVoice? original;
  late final double _low;
  late final double _high;

  /// Onde fica o "agora", em fração da largura.
  static const nowAt = 440 / 1280;

  /// Segundos de música na largura da tela, antes e depois do agora.
  static const before = 3.8;
  static const after = before / nowAt - before;

  /// Falha maior que isto (s), ou salto maior que isto (semitons), separa a curva em pedaços.
  static const _gap = .1;
  static const _jump = 6.0;

  /// Tempo (s) que o rastro leva para apagar depois que a voz some.
  static const _fade = .6;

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
    for (var p = _low.ceil(); p <= _high.floor(); p++) {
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
        NoteKind.normal => (Palco.note, Palco.note),
        NoteKind.golden => (Palco.amber, Palco.amber),
        NoteKind.free => (Palco.note, Palco.note.withValues(alpha: .35)),
      };
      final shape = box(n.start, n.end, n.pitch, 0);
      canvas
        ..drawRRect(shape, Paint()..color = fill.withValues(alpha: .10))
        ..drawRRect(
          shape,
          Paint()
            ..color = stroke
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }

    final hit = Paint()..color = Palco.turquoise.withValues(alpha: .85);
    for (var i = 0; i + 2 < f.hits.length; i += 3) {
      final n = song.notes[f.hits[i].toInt()];
      canvas.drawRRect(box(f.hits[i + 1], f.hits[i + 2], n.pitch, 2), hit);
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
          ..color = Palco.original
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final curve = Path();
    double? lastT, lastPitch;
    // Onde a voz sumiu: (instante, altura, até quando o rastro pode ir).
    final fading = <(double, double, double)>[];
    final analyzed = f.curveT.isEmpty ? f.t : f.curveT.last.toDouble();
    for (var i = 0; i < f.curveT.length; i++) {
      final t = f.curveT[i], pitch = f.curvePitch[i];
      if (pitch.isNaN) continue;
      final joined =
          lastT != null &&
          t - lastT <= _gap &&
          (pitch - lastPitch!).abs() < _jump;
      if (joined) {
        curve.lineTo(x(t), y(pitch));
      } else {
        if (lastT != null && t - lastT > _gap) {
          fading.add((lastT, lastPitch!, t));
        }
        curve.moveTo(x(t), y(pitch));
      }
      lastT = t;
      lastPitch = pitch;
    }
    if (lastT != null && analyzed - lastT > _gap) {
      fading.add((lastT, lastPitch!, analyzed));
    }
    final line = Paint()
      ..color = Palco.turquoise
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        curve,
        Paint.from(line)
          ..strokeWidth = 10.5
          ..color = Palco.turquoise.withValues(alpha: .18),
      )
      // Contorno escuro: a curva continua visível por cima do trecho acertado.
      ..drawPath(
        curve,
        Paint.from(line)
          ..strokeWidth = 6
          ..color = Palco.background.withValues(alpha: .7),
      );
    // Linha de cima colorida pela distância até a nota: verde na nota, amarelo a meio semitom,
    // vermelho a um semitom ou mais. Fora das notas (ou em nota livre), a cor da voz. Só desenho.
    var note = 0;
    final main = Paint.from(line)..strokeWidth = 3.5;
    double? pt, pp;
    for (var i = 0; i < f.curveT.length; i++) {
      final t = f.curveT[i].toDouble(), pitch = f.curvePitch[i].toDouble();
      if (pitch.isNaN) continue;
      if (pt != null && t - pt <= _gap && (pitch - pp!).abs() < _jump) {
        while (note < song.notes.length && song.notes[note].end < t) {
          note++;
        }
        final n = note < song.notes.length ? song.notes[note] : null;
        main.color = n == null || n.start > t || n.kind == NoteKind.free
            ? Palco.turquoise
            : closeness(((pitch + pp) / 2 - n.pitch).abs());
        canvas.drawLine(Offset(x(pt), y(pp)), Offset(x(t), y(pitch)), main);
      } else {
        canvas.drawCircle(
          Offset(x(t), y(pitch)),
          1.75,
          Paint.from(main)..color = Palco.turquoise,
        );
      }
      pt = t;
      pp = pitch;
    }

    // Rastro: quando a voz some, a curva segue na mesma altura e vai apagando. Só desenho: a nota
    // não muda.
    for (final (from, pitch, until) in fading) {
      final end = math.min(until, from + _fade);
      final a = Offset(x(from), y(pitch)), b = Offset(x(end), y(pitch));
      if (b.dx - a.dx < 1) continue;
      final left = 1 - (end - from) / _fade;
      canvas.drawLine(
        a,
        b,
        Paint.from(line)
          ..strokeWidth = 3.5
          ..shader = LinearGradient(
            colors: [
              Palco.turquoise.withValues(alpha: .8),
              Palco.turquoise.withValues(alpha: .8 * left),
            ],
          ).createShader(Rect.fromPoints(a, b.translate(0, 1))),
      );
    }

    final now = size.width * nowAt;
    final dash = Paint()
      ..color = Palco.text.withValues(alpha: .35)
      ..strokeWidth = 2;
    for (var top = 0.0; top < size.height; top += 10) {
      canvas.drawLine(Offset(now, top), Offset(now, top + 4), dash);
    }
    // A voz chega um pouco depois do som: a bolinha fica na ponta da curva.
    // Sem voz, ela acompanha o rastro e apaga junto; quando a voz volta, salta para a altura nova.
    if (lastT != null && f.t - lastT < .3 + _fade) {
      final silent = analyzed - lastT > _gap;
      final gone = silent ? math.min(analyzed - lastT, _fade) : 0.0;
      final k = 1 - gone / _fade;
      if (k > 0) {
        final tip = Offset(x(lastT + gone), y(lastPitch!));
        canvas
          ..drawCircle(
            tip,
            14,
            Paint()..color = Palco.turquoise.withValues(alpha: .25 * k),
          )
          ..drawCircle(tip, 7, Paint()..color = Palco.text.withValues(alpha: k))
          ..drawCircle(
            tip,
            5,
            Paint()..color = Palco.turquoise.withValues(alpha: k),
          );
      }
    }
  }

  @override
  bool shouldRepaint(NotesPainter old) =>
      old.song != song || old.frame != frame || old.original != original;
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

/// Cor pela distância até a nota (semitons): verde, amarelo em 0,5, vermelho de 1 em diante.
Color closeness(double distance) {
  final d = distance.clamp(0.0, 1.0);
  return d < .5
      ? Color.lerp(Palco.good, Palco.amber, d / .5)!
      : Color.lerp(Palco.amber, Palco.bad, (d - .5) / .5)!;
}
