import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/create.dart';
import '../src/rust/api.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'stage_painters.dart' show waveShape;

/// Ouvir a música ao conferir a letra: tocar e pausar, a velocidade e a forma de onda, para andar nela.
class SongPlayer extends StatefulWidget {
  const SongPlayer({super.key, required this.dir});

  final String dir;

  @override
  State<SongPlayer> createState() => _SongPlayerState();
}

const _speeds = [.5, .75, 1.0, 1.25, 1.5, 2.0, 2.5, 3.0];

/// 1.5 -> 1,5x
String _times(double s) {
  final digits = [0, 1, 2].firstWhere((d) => s * [1, 2, 4][d] % 1 == 0);
  return '${decimal(s, digits)}x';
}

class _SongPlayerState extends State<SongPlayer>
    with SingleTickerProviderStateMixin {
  /// A última escolhida, até o programa fechar.
  static double _speed = 1;

  late final Ticker _ticker;
  final _t = ValueNotifier(0.0);
  Editor? _sound;
  EditorWave? _wave;
  Object? _error;
  bool _playing = false;
  DateTime _asked = DateTime(0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => _tick());
    unawaited(_load());
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    _sound?.pause();
    _sound?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final sound = await Editor.listen(dir: widget.dir);
      final wave = await sound.wave();
      if (!mounted) return sound.dispose();
      sound.setSpeed(speed: _speed);
      setState(() {
        _sound = sound;
        _wave = wave;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _tick() {
    final now = _sound?.now();
    // O pedido de tocar, ou de ir a outro ponto, leva um instante para chegar à placa.
    final fresh = DateTime.now().difference(_asked).inMilliseconds < 300;
    if (now == null || fresh && !now.playing) return;
    if (!fresh || (now.t - _t.value).abs() < 1) _t.value = now.t;
    if (now.playing) return;
    _ticker.stop();
    setState(() {
      _playing = false;
      if (now.lost) _error = const AppError(problem: Problem.audioDevice);
    });
  }

  void _toggle() {
    final sound = _sound!;
    if (_playing) {
      sound.pause();
      _ticker.stop();
    } else {
      // No fim, começa de novo.
      if (_t.value >= _wave!.seconds - .2) _goTo(0);
      sound.play();
      unawaited(_ticker.start());
    }
    _asked = DateTime.now();
    setState(() => _playing = !_playing);
  }

  void _goTo(double t) {
    _t.value = t.clamp(0, _wave!.seconds);
    _asked = DateTime.now();
    _sound!.seek(t: _t.value);
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      // Ainda não foi baixada: não há o que ouvir nem o que avisar.
      if (error is AppError && error.problem == Problem.musicMissing) {
        return const SizedBox.shrink();
      }
      return Text(problemText(error).$1, style: inter(13, color: Palco.amber));
    }
    final wave = _wave;
    return SizedBox(
      height: 48,
      child: Row(
        spacing: 12,
        children: [
          IconButton.filled(
            tooltip: _playing ? tr.pause : tr.edPlay,
            onPressed: wave == null ? null : _toggle,
            icon: Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            ),
          ),
          SizedBox(
            width: 92,
            child: ValueListenableBuilder(
              valueListenable: _t,
              builder: (_, t, _) => Text(
                wave == null ? '' : '${clock(t)} / ${clock(wave.seconds)}',
                style: inter(13, weight: FontWeight.w600),
              ),
            ),
          ),
          Expanded(
            child: wave == null
                ? const Center(child: LinearProgressIndicator())
                : LayoutBuilder(
                    builder: (_, box) {
                      void to(Offset at) =>
                          _goTo(at.dx / box.maxWidth * wave.seconds);
                      return MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          key: const ValueKey('song-wave'),
                          onTapDown: (e) => to(e.localPosition),
                          onHorizontalDragUpdate: (e) => to(e.localPosition),
                          child: RepaintBoundary(
                            child: CustomPaint(
                              size: box.biggest,
                              painter: _WavePainter(wave, _t),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          DropdownButton<double>(
            value: _speed,
            underline: const SizedBox(),
            dropdownColor: Palco.raised,
            items: [
              for (final s in _speeds)
                DropdownMenuItem(
                  value: s,
                  child: Text(
                    tr.edSpeed(_times(s)),
                    style: inter(13, color: Palco.text),
                  ),
                ),
            ],
            onChanged: (s) {
              setState(() => _speed = s!);
              _sound?.setSpeed(speed: s!);
            },
          ),
        ],
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.wave, this.t) : super(repaint: t);

  final EditorWave wave;
  final ValueNotifier<double> t;

  Size? _size;
  late Path _music, _voice;

  @override
  void paint(Canvas canvas, Size size) {
    if (_size != size) {
      _size = size;
      _music = waveShape(wave.music, size.width, size.height);
      _voice = waveShape(wave.voice, size.width, size.height);
    }
    final at = wave.seconds <= 0 ? 0.0 : t.value / wave.seconds * size.width;
    // O que já tocou fica mais claro.
    for (final (part, alpha) in [
      (Rect.fromLTRB(0, 0, at, size.height), 1.0),
      (Rect.fromLTRB(at, 0, size.width, size.height), .55),
    ]) {
      canvas
        ..save()
        ..clipRect(part)
        ..drawPath(_music, Paint()..color = Palco.note.withValues(alpha: alpha))
        ..drawPath(
          _voice,
          Paint()..color = Palco.turquoise.withValues(alpha: alpha),
        )
        ..restore();
    }
    canvas.drawRect(
      Rect.fromLTWH(at - 1, 0, 2, size.height),
      Paint()..color = Palco.coral,
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.wave != wave;
}
