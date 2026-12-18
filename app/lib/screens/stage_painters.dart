import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/stage.dart';
import '../theme.dart';

/// Notas em caixas e a voz do cantor como curva contínua. Cores, escala e janela de tempo iguais às
/// do Karaokê 1.x (karaoke.py, desenho da tela de canto), a pedido do Bruno.
class NotesPainter extends CustomPainter {
  NotesPainter(this.song, this.frame, {this.original}) : super(repaint: frame) {
    // Uma faixa por semitom, dois semitons de folga em cima e embaixo, como no 1.x.
    _low = song.low - 2.5;
    _high = song.high + 2.5;
  }

  final SongView song;
  final ValueListenable<Frame> frame;

  /// Curva da voz original; `null` = escondida.
  final OriginalVoice? original;
  late final double _low;
  late final double _high;

  /// Onde fica o "agora", em fração da largura (1.x: NOW_FRAC).
  static const nowAt = .20;

  /// Segundos de música depois do agora (1.x: VISIBLE_SECONDS) e antes dele, na mesma escala.
  static const after = 5.0;
  static const before = after * nowAt / (1 - nowAt);

  /// Falha maior que isto (s), ou salto maior que isto (semitons), separa a curva em pedaços.
  static const _gap = .1;
  static const _jump = 6.0;

  // Cores do 1.x.
  static const _natural = Color.fromARGB(255, 32, 35, 48);
  static const _sharp = Color.fromARGB(255, 24, 26, 36);
  static const _normal = Color.fromARGB(255, 70, 110, 220);
  static const _golden = Color.fromARGB(255, 235, 185, 40);
  static const _free = Color.fromARGB(255, 100, 100, 115);
  static const _hit = Color.fromARGB(255, 90, 235, 130);
  static const _voice = Color.fromARGB(255, 245, 245, 250);
  static const _now = Color.fromARGB(255, 255, 90, 90);
  static const _labelColor = Color.fromARGB(255, 110, 115, 135);
  static const _sharps = {1, 3, 6, 8, 10};

  static const _names = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B', //
  ];
  static final _labels = <int, TextPainter>{};

  static TextPainter _label(int pitch) => _labels.putIfAbsent(pitch, () {
    final midi = 60 + pitch;
    return TextPainter(
      text: TextSpan(
        text: '${_names[midi % 12]}${midi ~/ 12 - 1}',
        style: const TextStyle(fontSize: 13, color: _labelColor),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  });

  static Color _brighter(Color c) => Color.fromARGB(
    255,
    math.min(255, (c.r * 255).round() + 40),
    math.min(255, (c.g * 255).round() + 40),
    math.min(255, (c.b * 255).round() + 40),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final f = frame.value;
    canvas.clipRect(Offset.zero & size);
    final perSemitone = size.height / (_high - _low);
    double x(double t) => size.width * (nowAt + (t - f.t) / (before + after));
    double y(double pitch) => (_high - pitch) * perSemitone;

    // Faixas: semitons sustenidos mais escuros, como as teclas pretas.
    for (var p = _low.ceil(); p <= _high.floor(); p++) {
      final color = _sharps.contains((p + 60) % 12) ? _sharp : _natural;
      canvas.drawRect(
        Rect.fromLTWH(0, y(p + .5), size.width, perSemitone + 1),
        Paint()..color = color,
      );
    }

    final from = f.t - before - 1, to = f.t + after;
    // A voz acerta quando a curva passa por dentro da caixa.
    final height = 2 * song.tolerance * perSemitone;
    RRect box(double a, double b, int pitch, double inset) {
      final rect = Rect.fromLTRB(
        x(a),
        y(pitch.toDouble()) - height / 2 + inset,
        math.max(x(b), x(a) + 4),
        y(pitch.toDouble()) + height / 2 - inset,
      );
      final radius = math.min(rect.height * .4, rect.width / 2);
      return RRect.fromRectAndRadius(rect, Radius.circular(radius));
    }

    for (final n in song.notes) {
      if (n.end < from || n.start > to) continue;
      final base = switch (n.kind) {
        NoteKind.normal => _normal,
        NoteKind.golden => _golden,
        NoteKind.free => _free,
      };
      final active = n.start <= f.t && f.t < n.end;
      canvas.drawRRect(
        box(n.start, n.end, n.pitch, 1),
        Paint()..color = active ? _brighter(base) : base,
      );
    }

    final hit = Paint()..color = _hit;
    for (var i = 0; i + 2 < f.hits.length; i += 3) {
      final n = song.notes[f.hits[i].toInt()];
      canvas.drawRRect(box(f.hits[i + 1], f.hits[i + 2], n.pitch, 4), hit);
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
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Curva do cantor, 5 px. Cor pela distância até a nota (verde na nota, amarela a meio
    // semitom, vermelha a um semitom); fora das notas, branca como no 1.x. Só desenho.
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;
    var note = 0;
    double? lastT, lastPitch;
    for (var i = 0; i < f.curveT.length; i++) {
      final t = f.curveT[i].toDouble(), pitch = f.curvePitch[i].toDouble();
      if (pitch.isNaN) continue;
      if (lastT != null &&
          t - lastT <= _gap &&
          (pitch - lastPitch!).abs() < _jump) {
        while (note < song.notes.length && song.notes[note].end < t) {
          note++;
        }
        final n = note < song.notes.length ? song.notes[note] : null;
        line.color = n == null || n.start > t || n.kind == NoteKind.free
            ? _voice
            : closeness(((pitch + lastPitch) / 2 - n.pitch).abs());
        canvas.drawLine(
          Offset(x(lastT), y(lastPitch)),
          Offset(x(t), y(pitch)),
          line,
        );
      }
      lastT = t;
      lastPitch = pitch;
    }

    // Linha "agora" e nomes dos semitons à esquerda.
    final now = size.width * nowAt;
    canvas.drawLine(
      Offset(now, 0),
      Offset(now, size.height),
      Paint()
        ..color = _now
        ..strokeWidth = 2,
    );
    for (var p = _low.ceil(); p <= _high.floor(); p++) {
      final label = _label(p);
      label.paint(canvas, Offset(4, y(p.toDouble()) - label.height / 2));
    }

    // A voz chega um pouco depois do som: a bolinha branca fica na ponta da curva.
    if (lastT != null && f.t - lastT < .3) {
      canvas.drawCircle(
        Offset(x(lastT), y(lastPitch!)),
        6,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(NotesPainter old) =>
      old.song != song || old.frame != frame || old.original != original;
}

/// Cor pela distância até a nota (semitons): verde, amarelo em 0,5, vermelho de 1 em diante.
Color closeness(double distance) {
  final d = distance.clamp(0.0, 1.0);
  return d < .5
      ? Color.lerp(Palco.good, Palco.amber, d / .5)!
      : Color.lerp(Palco.amber, Palco.bad, (d - .5) / .5)!;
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
