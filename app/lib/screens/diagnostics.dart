import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/stage.dart';
import '../texts.dart';
import '../theme.dart';

/// Painel de diagnóstico (tecla D): o que o programa mede contra cada limiar, e o estado do áudio.
class Diagnostics extends StatefulWidget {
  const Diagnostics({
    super.key,
    required this.song,
    required this.frame,
    required this.original,
    required this.status,
    required this.stalls,
  });

  final SongView song;
  final ValueListenable<Frame> frame;

  /// `null` = sem vocal separado, ou ainda calculando.
  final OriginalVoice? original;
  final AudioStatus Function() status;

  /// Quantas vezes a tela travou nesta música.
  final int Function() stalls;

  @override
  State<Diagnostics> createState() => _DiagnosticsState();
}

class _DiagnosticsState extends State<Diagnostics> {
  /// Quadros entre dois desenhos: números mudando 60 vezes por segundo não se leem.
  static const _every = 5;

  /// Parte do valor novo que entra em cada quadro.
  static const _smooth = .35;

  int _frames = 0;
  double _level = -120;
  double _cmin = double.nan;
  late AudioStatus _status = widget.status();

  @override
  void initState() {
    super.initState();
    widget.frame.addListener(_tick);
  }

  @override
  void dispose() {
    widget.frame.removeListener(_tick);
    super.dispose();
  }

  void _tick() {
    final f = widget.frame.value;
    _level += _smooth * (f.levelDb - _level);
    _cmin = f.cmin.isNaN || _cmin.isNaN
        ? f.cmin
        : _cmin + _smooth * (f.cmin - _cmin);
    if (++_frames % _every == 0) {
      setState(() => _status = widget.status());
    }
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song, f = widget.frame.value, s = _status;
    final o = widget.original;
    final voiced = f.hz == null
        ? null
        : '${f.hz!.round()} Hz · ${_note(69 + 12 * math.log(f.hz! / 440) / math.ln2)}';
    final stalls = widget.stalls();
    final faults = s.outFaults + s.micFaults > 0;
    return Container(
      width: 400,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Palco.surface.withValues(alpha: .92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Palco.veil(.1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          ..._section(
            tr.yourVoice,
            level: _level,
            gate: song.gateDb,
            cmin: _cmin,
            threshold: song.threshold,
            voiced: voiced ?? tr.diagVoice,
          ),
          _text(
            s.clipped > 0
                ? tr.diagClipped
                : tr.diagPeak('${s.micPeakDb.round()}'),
            color: s.clipped > 0 ? Palco.bad : Palco.secondary,
          ),
          const SizedBox(height: 6),
          if (o == null)
            _text(song.hasVocal ? tr.diagAnalyzing : tr.diagNoOriginal)
          else
            ..._original(o, f.t),
          const SizedBox(height: 6),
          _title(tr.catAudio),
          _text('${song.microphone} · ${_rate(s.inRate)}'),
          _text('${song.output} · ${_rate(s.outRate)}'),
          _text(
            tr.diagLatency(
              '${s.inMs.round()}',
              '${s.outMs.round()}',
              '${s.delayMs.round()}',
            ),
          ),
          _text(
            faults
                ? tr.diagFaults('${s.outFaults}', '${s.micFaults}')
                : tr.diagNoFaults,
            color: faults ? Palco.amber : Palco.good,
          ),
          _text(
            stalls > 0 ? tr.diagStalls('$stalls') : tr.diagNoStalls,
            color: stalls > 0 ? Palco.amber : Palco.good,
          ),
        ],
      ),
    );
  }

  List<Widget> _original(OriginalVoice o, double t) {
    final i = (t / o.hopS).round();
    final inside = i >= 0 && i < o.pitch.length;
    return [
      ..._section(
        tr.originalVoice,
        level: inside ? o.levelDb[i] : -120,
        gate: o.gateDb,
        cmin: inside ? o.cmin[i] : double.nan,
        threshold: o.threshold,
        // Passou nos limiares, mas o trecho era curto demais.
        voiced: inside && o.pitch[i].isNaN ? tr.diagTooShort : tr.diagVoice,
      ),
      _text(tr.diagCoverage(percent(o.coverage))),
    ];
  }

  List<Widget> _section(
    String title, {
    required double level,
    required double gate,
    required double cmin,
    required double threshold,
    required String voiced,
  }) {
    final loud = level > gate;
    final periodic = loud && cmin < threshold;
    return [
      Row(
        children: [
          Expanded(child: _title(title)),
          Text(
            !loud
                ? tr.diagQuiet
                : periodic
                ? voiced
                : tr.diagNoise,
            style: inter(
              12,
              weight: FontWeight.w700,
              color: periodic ? Palco.good : Palco.amber,
            ),
          ),
        ],
      ),
      _meter(
        tr.diagLevel,
        value: level / 80 + 1,
        limit: gate / 80 + 1,
        ok: loud,
        text: tr.diagLimit('${level.round()} dB', '${gate.round()}'),
      ),
      _meter(
        tr.diagPeriod,
        value: loud && !cmin.isNaN ? cmin / .6 : 0,
        limit: threshold / .6,
        ok: periodic,
        text: tr.diagLimit(
          loud && !cmin.isNaN ? decimal(cmin, 2) : '–',
          decimal(threshold, 2),
        ),
      ),
    ];
  }

  Widget _meter(
    String label, {
    required double value,
    required double limit,
    required bool ok,
    required String text,
  }) => Row(
    spacing: 8,
    children: [
      SizedBox(width: 90, child: _text(label)),
      Expanded(
        child: SizedBox(
          height: 14,
          child: CustomPaint(
            painter: _Meter(value.clamp(0, 1), limit.clamp(0, 1), ok: ok),
          ),
        ),
      ),
      SizedBox(width: 124, child: _text(text, color: Palco.text)),
    ],
  );

  Widget _title(String text) => Text(
    text,
    style: inter(13, weight: FontWeight.w700, color: Palco.turquoise),
  );

  Widget _text(String text, {Color color = Palco.secondary}) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: inter(12, color: color),
  );

  String _rate(int hz) => '${decimal(hz / 1000, hz % 1000 == 0 ? 0 : 1)} kHz';

  static String _note(double midi) {
    const names = [
      'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B', //
    ];
    final n = midi.round();
    return '${names[n % 12]}${n ~/ 12 - 1}';
  }
}

class _Meter extends CustomPainter {
  _Meter(this.value, this.limit, {required this.ok});

  final double value;
  final double limit;
  final bool ok;

  @override
  void paint(Canvas canvas, Size size) {
    RRect bar(double width) =>
        RRect.fromLTRBR(0, 3, width, size.height - 3, const Radius.circular(4));
    canvas
      ..drawRRect(bar(size.width), Paint()..color = Palco.veil(.08))
      ..drawRRect(
        bar(size.width * value),
        Paint()..color = ok ? Palco.good : Palco.amber,
      )
      ..drawRect(
        Rect.fromLTWH(size.width * limit - 1, 0, 2, size.height),
        Paint()..color = Palco.text,
      );
  }

  @override
  bool shouldRepaint(_Meter old) =>
      old.value != value || old.limit != limit || old.ok != ok;
}
