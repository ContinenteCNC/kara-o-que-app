import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../src/rust/api/create.dart';
import '../texts.dart';
import '../theme.dart';
import 'editor_model.dart';
import 'scale.dart' show noteName;

const handColor = Palco.turquoise;
const maskColor = Color(0xFFC25BFF);
const _original = Color(0xFFD8DEEC);
const _weak = Color(0xFF8A93A8);
const _melody = Color(0xFF3B6FB0);

/// Cor e nome do que a análise reconhece; a linha embaixo em que ela aparece.
(Color, String, int) recognisedLook(Recognised r) => switch (r) {
  Recognised.vibrato => (const Color(0xFF9B5DE5), tr.edVibrato, 0),
  Recognised.slideIn => (const Color(0xFF17A2B8), tr.edSlideIn, 1),
  Recognised.slideOut => (const Color(0xFFE05AA0), tr.edSlideOut, 1),
  Recognised.slide => (const Color(0xFFF0C419), tr.edSlide, 1),
  Recognised.melisma => (const Color(0xFF5B8DEF), tr.edMelisma, 2),
  Recognised.steady => (const Color(0xFF2E9E57), tr.edSteady, 3),
  Recognised.ramp => (const Color(0xFFE8871E), tr.edRamp, 3),
  Recognised.outside => (const Color(0xFF7D8794), tr.edOutside, 3),
  Recognised.noPitch => (const Color(0xFF5E6675), tr.edNoPitch, 3),
  Recognised.gap => (const Color(0xFFD63C3C), tr.edGap, 4),
  Recognised.borrowed => (const Color(0xFFC9A227), tr.edBorrowed, 5),
};

/// Onde cada coisa cai na tela: 8 s em 1130 px, sempre na mesma escala.
class EditorView {
  EditorView(this.size, this.left, this.low, this.high);

  static double spanOf(double width) => math.max(8, 8 * width / 1130);

  /// Faixa de baixo, com a letra e o volume.
  static const foot = 56.0;

  final Size size;
  final double left;
  final int low;
  final int high;

  double get span => spanOf(size.width);
  double get right => left + span;
  double get _height => size.height - foot;
  double get semitone => _height / (high - low);
  double get box => math.max(7, semitone);

  double x(double t) => (t - left) / span * size.width;
  double t(double x) => left + x / size.width * span;
  double y(num pitch) => _height * (1 - (pitch - low) / (high - low));
  double pitch(double y) => low + (1 - y / _height) * (high - low);

  Rect rect(Note n) => Rect.fromLTRB(
    x(n.start),
    y(n.pitch) - box / 2,
    math.max(x(n.start) + 2, x(n.end) - 1),
    y(n.pitch) + box / 2,
  );
}

/// O que aparece por cima das notas; lembrado de uma vez para a outra.
class EditorOptions {
  bool voice = true;
  bool notes = false;
  bool music = false;
  double speed = 1;
  // Padrões escolhidos pelo dono (0.35.2).
  bool doubts = false;
  bool recognised = false;
  bool volume = true;
  bool scale = true;

  Map<String, Object> toJson() => {
    'voice': voice,
    'notes': notes,
    'music': music,
    'speed': speed,
    'doubts': doubts,
    'recognised': recognised,
    'volume': volume,
    'scale': scale,
  };

  void read(Object? json) {
    if (json is! Map) return;
    bool on(String key, bool now) => switch (json[key]) {
      final bool v => v,
      _ => now,
    };
    voice = on('voice', voice);
    notes = on('notes', notes);
    music = on('music', music);
    doubts = on('doubts', doubts);
    recognised = on('recognised', recognised);
    volume = on('volume', volume);
    scale = on('scale', scale);
    if (json['speed'] case final num v) speed = v.toDouble().clamp(.1, 1);
  }
}

class EditorPainter extends CustomPainter {
  EditorPainter({
    required this.view,
    required this.data,
    required this.sheet,
    required this.options,
    required this.now,
    required this.locked,
    this.songKey,
    this.selection,
  });

  final EditorView view;
  final EditorData data;
  final NoteSheet sheet;
  final EditorOptions options;
  final double now;

  /// Corrigida à mão: as opções das dúvidas não valem mais.
  final bool locked;
  final SongKey? songKey;

  /// Seleção em caixa sendo arrastada.
  final Rect? selection;

  static final _texts = <(String, double, Color, bool), TextPainter>{};

  static TextPainter _text(
    String s,
    double size,
    Color color, {
    bool bold = false,
  }) {
    if (_texts.length > 2000) _texts.clear();
    return _texts.putIfAbsent(
      (s, size, color, bold),
      () => TextPainter(
        text: TextSpan(
          text: s,
          style: inter(
            size,
            color: color,
            weight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
    );
  }

  bool _seen(double start, double end) =>
      end >= view.left && start <= view.right;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final bottom = size.height - EditorView.foot;
    _keys(canvas, size);
    if (options.doubts) _doubts(canvas, bottom);
    if (options.recognised) _recognised(canvas, size, bottom);
    if (options.volume && data.hasVoice) _volume(canvas, size, bottom);
    _notes(canvas, bottom);
    _curve(canvas);
    for (final n in sheet.replaced) {
      if (_seen(n.start, n.end)) _dashed(canvas, view.rect(n), _original, 1.5);
    }
    _choices(canvas);
    final chosen = Paint()
      ..color = maskColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final i in sheet.group) {
      if (i < sheet.notes.length) {
        canvas.drawRect(view.rect(sheet.notes[i]).inflate(2), chosen);
      }
    }
    if (selection case final r?) {
      canvas.drawRect(r, Paint()..color = maskColor.withValues(alpha: .12));
      _dashed(canvas, r, maskColor, 1);
    }
    for (final n in sheet.mask?.notes ?? const <Note>[]) {
      if (_seen(n.start, n.end)) _dashed(canvas, view.rect(n), maskColor, 2);
    }
    canvas.drawRect(
      Rect.fromLTWH(view.x(now) - 1, 0, 2, size.height),
      Paint()..color = Palco.coral,
    );
  }

  /// Uma faixa por semitom, como no canto: sustenidos mais escuros, linha forte em cada dó.
  void _keys(Canvas canvas, Size size) {
    final dark = Paint()..color = Palco.veil(.035);
    final line = Paint()..color = Palco.veil(.08);
    final strong = Paint()..color = Palco.veil(.22);
    final picked = switch (sheet.note) {
      final n? when n.sung => n.pitch,
      _ => null,
    };
    for (var p = view.low; p <= view.high; p++) {
      final k = p % 12, top = view.y(p + .5), end = view.y(p - .5);
      if (const {1, 3, 6, 8, 10}.contains(k)) {
        canvas.drawRect(Rect.fromLTRB(0, top, size.width, end), dark);
      }
      if (k == 0 || k == 5) {
        canvas.drawRect(
          Rect.fromLTWH(0, end, size.width, 1),
          k == 0 ? strong : line,
        );
      }
      final scale = songKey?.has(p) ?? false;
      if (view.semitone < 6 && k != 0 && p != picked) continue;
      final font = math.max(
        7.0,
        math.min(11.0, view.semitone + 1).floorToDouble(),
      );
      final color = scale ? Palco.amber : (k == 0 ? Palco.text : Palco.dim);
      final name = _text(
        noteName(p),
        font,
        p == picked ? Palco.background : color,
        bold: k == 0 || scale || p == picked,
      );
      if (p == picked) {
        canvas.drawRect(
          Rect.fromLTWH(
            1,
            view.y(p) - name.height / 2,
            name.width + 6,
            name.height,
          ),
          Paint()..color = color,
        );
      }
      name.paint(canvas, Offset(4, view.y(p) - name.height / 2));
    }
  }

  void _doubts(Canvas canvas, double bottom) {
    for (final d in data.doubts) {
      if (!_seen(d.start, d.end)) continue;
      final strong = d.options.isNotEmpty && !locked;
      canvas.drawRect(
        Rect.fromLTRB(view.x(d.start), 0, view.x(d.end), bottom),
        Paint()..color = Palco.amber.withValues(alpha: strong ? .3 : .12),
      );
    }
  }

  void _recognised(Canvas canvas, Size size, double bottom) {
    for (final r in data.recognised) {
      if (!_seen(r.start, r.end)) continue;
      final (color, _, lane) = recognisedLook(r.what);
      final x0 = view.x(r.start), x1 = math.max(x0 + 1, view.x(r.end));
      final wide = switch (r.what) {
        Recognised.vibrato ||
        Recognised.ramp ||
        Recognised.slide ||
        Recognised.slideIn ||
        Recognised.slideOut => true,
        _ => false,
      };
      if (wide) {
        canvas.drawRect(
          Rect.fromLTRB(x0, 0, x1, bottom),
          Paint()..color = color.withValues(alpha: .13),
        );
      }
      canvas.drawRect(
        Rect.fromLTRB(
          x0,
          bottom - 8 * (lane + 1),
          x1,
          bottom - 8 * (lane + 1) + 6,
        ),
        Paint()..color = color.withValues(alpha: .9),
      );
    }
    for (final m in data.melodies) {
      if (!_seen(m.start, m.end)) continue;
      final box = Rect.fromLTRB(view.x(m.start), 2, view.x(m.end), 17);
      canvas.drawRect(box, Paint()..color = _melody.withValues(alpha: .85));
      final name = tr.edMelody(_letters(m.group));
      final text = m.voted > 0 ? '$name · ${tr.edVoted('${m.voted}')}' : name;
      canvas
        ..save()
        ..clipRect(box);
      _text(
        text,
        11,
        Colors.white,
        bold: true,
      ).paint(canvas, Offset(math.max(box.left, 0) + 4, 3));
      canvas.restore();
    }
  }

  /// 1 = A, 27 = A2.
  static String _letters(int group) {
    final letter = String.fromCharCode(65 + (group - 1) % 26);
    return group > 26 ? '$letter${(group - 1) ~/ 26 + 1}' : letter;
  }

  (int, int) _frames(int length) => (
    math.max(0, (view.left / data.step).floor()),
    math.min(length, (view.right / data.step).ceil()),
  );

  /// Volume da voz embaixo da letra: 60 dB de altura.
  void _volume(Canvas canvas, Size size, double bottom) {
    const height = EditorView.foot - 4;
    double y(double db) => bottom + 2 + height * (-db / 60).clamp(0, 1);
    final (from, to) = _frames(data.levelDb.length);
    if (from >= to) return;
    final area = Path()..moveTo(view.x(from * data.step), size.height - 2);
    for (var i = from; i < to; i++) {
      area.lineTo(view.x(i * data.step), y(data.levelDb[i]));
    }
    area
      ..lineTo(view.x((to - 1) * data.step), size.height - 2)
      ..close();
    canvas.drawPath(area, Paint()..color = Palco.good.withValues(alpha: .22));
    if (data.gateDb > -60) {
      final gate = y(data.gateDb), dash = Paint()..color = _weak;
      for (var x = 0.0; x < size.width; x += 6) {
        canvas.drawRect(Rect.fromLTWH(x, gate, 3, 1), dash);
      }
    }
  }

  void _notes(Canvas canvas, double bottom) {
    var textEnd = -9.0, apart = true;
    for (final (i, n) in sheet.notes.indexed) {
      if (!_seen(n.start, n.end)) {
        apart = n.wordEnd;
        continue;
      }
      final box = view.rect(n), chosen = i == sheet.selected;
      final on = n.start <= now && now < n.end, past = n.end <= now;
      final color = sheet.byHand(n)
          ? handColor
          : (n.kind == BoxKind.golden ? Palco.amber : Palco.note);
      if (n.sung) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(3)),
          Paint()..color = color.withValues(alpha: past ? .45 : .7),
        );
      } else {
        _dashed(canvas, box, color, 2);
      }
      if (chosen) {
        final edge = Paint()..color = Palco.text;
        canvas
          ..drawRect(
            box.inflate(2),
            Paint()
              ..color = Palco.text
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          )
          ..drawRect(
            Rect.fromLTWH(box.left - 3, box.top - 2, 3, box.height + 4),
            edge,
          )
          ..drawRect(
            Rect.fromLTWH(box.right, box.top - 2, 3, box.height + 4),
            edge,
          );
      }
      if (n.lineStart) {
        final dots = Paint()..color = Palco.secondary;
        for (var y = 0.0; y < bottom; y += 6) {
          canvas.drawRect(Rect.fromLTWH(box.left - 3, y, 1, 2), dots);
        }
      }
      if (n.text != '~') {
        final text = _text(
          n.text,
          15,
          chosen ? handColor : (on ? Palco.coral : Palco.text),
          bold: on || chosen,
        );
        final gap = apart || n.lineStart ? 6 : 1;
        final x = math.max(box.left, textEnd + gap);
        text.paint(canvas, Offset(x, bottom + 17 - text.height / 2));
        textEnd = x + text.width;
      }
      apart = n.wordEnd;
    }
  }

  void _curve(Canvas canvas) {
    final (from, to) = _frames(data.pitch.length);
    final sure = Paint()..color = Palco.good, weak = Paint()..color = _weak;
    for (var i = from; i < to; i++) {
      final p = data.pitch[i];
      if (p.isNaN || p < view.low || p > view.high) continue;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(view.x(i * data.step), view.y(p)),
          width: 3,
          height: 3,
        ),
        data.sure[i] >= data.minSure ? sure : weak,
      );
    }
  }

  /// As alturas possíveis da sílaba escolhida.
  void _choices(Canvas canvas) {
    final n = sheet.note;
    if (n == null || locked) return;
    final d = doubtOf(data, n);
    if (d == null) return;
    final line = Paint()..color = handColor;
    for (final (i, p) in d.options.indexed) {
      final x0 = view.x(d.start), x1 = view.x(d.end);
      canvas.drawRect(
        Rect.fromLTRB(x0, view.y(p) - 1, x1, view.y(p) + 1),
        line,
      );
      final name = _text(
        String.fromCharCode(65 + i),
        14,
        handColor,
        bold: true,
      );
      name.paint(
        canvas,
        Offset(x1 + 5 + (i.isOdd ? 14 : 0), view.y(p) - name.height / 2),
      );
    }
  }

  void _dashed(Canvas canvas, Rect r, Color color, double width) {
    final paint = Paint()
      ..color = color.withValues(alpha: .8)
      ..strokeWidth = width;
    void line(Offset a, Offset b) {
      final length = (b - a).distance;
      if (length <= 0) return;
      final step = (b - a) / length;
      for (var d = 0.0; d < length; d += 7) {
        canvas.drawLine(
          a + step * d,
          a + step * math.min(d + 4, length),
          paint,
        );
      }
    }

    line(r.topLeft, r.topRight);
    line(r.bottomLeft, r.bottomRight);
    line(r.topLeft, r.bottomLeft);
    line(r.topRight, r.bottomRight);
  }

  @override
  bool shouldRepaint(EditorPainter old) => true;
}

/// A dúvida da sílaba em que a nota começa.
Doubt? doubtOf(EditorData data, Note n) {
  for (final d in data.doubts) {
    if (d.start - .005 <= n.start && n.start < d.end) return d;
  }
  return null;
}

/// A música inteira, com o trecho à vista.
class OverviewPainter extends CustomPainter {
  OverviewPainter(
    this.view,
    this.data,
    this.sheet,
    this.now, {
    required this.locked,
  });

  final EditorView view;
  final EditorData data;
  final NoteSheet sheet;
  final double now;
  final bool locked;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double t) => t / sheet.total * size.width;
    canvas.drawRect(
      Rect.fromLTRB(
        x(view.left),
        0,
        math.max(x(view.left) + 3, x(view.right)),
        size.height,
      ),
      Paint()..color = Palco.veil(.12),
    );
    final normal = Paint()..color = Palco.secondary;
    final golden = Paint()..color = Palco.amber;
    final range = view.high - view.low;
    for (final n in sheet.notes) {
      canvas.drawRect(
        Rect.fromLTWH(
          x(n.start),
          4 + (size.height - 10) * (1 - (n.pitch - view.low) / range),
          math.max(1.5, x(n.length)),
          2,
        ),
        n.kind == BoxKind.golden ? golden : normal,
      );
    }
    if (!locked) {
      final doubt = Paint()..color = Palco.amber;
      for (final d in data.doubts) {
        if (d.options.isEmpty) continue;
        canvas.drawRect(
          Rect.fromLTWH(
            x(d.start),
            size.height - 5,
            math.max(2, x(d.end - d.start)),
            5,
          ),
          doubt,
        );
      }
    }
    canvas.drawRect(
      Rect.fromLTWH(x(now) - 1, 0, 2, size.height),
      Paint()..color = Palco.coral,
    );
  }

  @override
  bool shouldRepaint(OverviewPainter old) => true;
}
