import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/stage.dart';
import '../theme.dart';

/// Notas em caixas e a voz do cantor como curva contínua.
class NotesPainter extends CustomPainter {
  NotesPainter(this.song, this.frame) : super(repaint: frame) {
    // Poucas notas ficariam enormes: mostra pelo menos 16 semitons.
    final extra = math.max(4.0, 16.0 - (song.high - song.low)) / 2;
    _low = song.low - extra;
    _high = song.high + extra;
  }

  final SongView song;
  final ValueListenable<Frame> frame;
  late final double _low;
  late final double _high;

  /// Onde fica o "agora", em fração da largura.
  static const nowAt = 440 / 1280;

  /// Segundos de música na largura da tela, antes e depois do agora.
  static const before = 3.8;
  static const after = before / nowAt - before;

  /// Altura da caixa, em semitons: a voz acerta quando a curva passa por dentro dela.
  static const _box = 1.5;

  /// Falha maior que isto (s), ou salto maior que isto (semitons), separa a curva em pedaços.
  static const _gap = .1;
  static const _jump = 6.0;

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

    final from = f.t - before - 1, to = f.t + after;
    final height = _box * perSemitone;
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

    final curve = Path();
    double? lastT, lastPitch;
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
        curve.moveTo(x(t), y(pitch));
      }
      lastT = t;
      lastPitch = pitch;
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
      )
      ..drawPath(curve, Paint.from(line)..strokeWidth = 3.5);

    final now = size.width * nowAt;
    final dash = Paint()
      ..color = Palco.text.withValues(alpha: .35)
      ..strokeWidth = 2;
    for (var top = 0.0; top < size.height; top += 10) {
      canvas.drawLine(Offset(now, top), Offset(now, top + 4), dash);
    }
    // A voz chega um pouco depois do som: a bolinha fica na ponta da curva.
    if (lastT != null && f.t - lastT < .3) {
      final tip = Offset(x(lastT), y(lastPitch!));
      canvas
        ..drawCircle(
          tip,
          14,
          Paint()..color = Palco.turquoise.withValues(alpha: .25),
        )
        ..drawCircle(tip, 7, Paint()..color = Palco.text)
        ..drawCircle(tip, 5, Paint()..color = Palco.turquoise);
    }
  }

  @override
  bool shouldRepaint(NotesPainter old) =>
      old.song != song || old.frame != frame;
}

/// Volume da música do começo ao fim, com o ponto atual.
class WavePainter extends CustomPainter {
  WavePainter(this.song, this.frame) : super(repaint: frame);

  final SongView song;
  final ValueListenable<Frame> frame;

  @override
  void paint(Canvas canvas, Size size) {
    final at = song.seconds <= 0
        ? 0.0
        : (frame.value.t / song.seconds).clamp(0.0, 1.0) * size.width;
    final wave = song.wave;
    final bars = size.width ~/ 4;
    final played = Paint()..color = Palco.turquoise;
    final rest = Paint()..color = Palco.secondary.withValues(alpha: .35);
    for (var i = 0; i < bars && wave.isNotEmpty; i++) {
      final level = wave[i * wave.length ~/ bars];
      final height = math.max(3.0, level * (size.height - 8));
      canvas.drawRRect(
        RRect.fromLTRBR(
          i * 4,
          (size.height - height) / 2,
          i * 4 + 2.4,
          (size.height + height) / 2,
          const Radius.circular(1.2),
        ),
        i * 4 < at ? played : rest,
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
  bool shouldRepaint(WavePainter old) => old.song != song || old.frame != frame;
}
