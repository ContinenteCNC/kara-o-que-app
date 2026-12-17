import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/stage.dart';
import '../texts.dart';
import '../theme.dart';
import 'stage_painters.dart';

/// O que o canto e a reprodução de gravações têm em comum.

/// Ao pular para uma frase, começa um pouco antes (s), como no 1.x.
const _lead = 1.5;

/// Um clique na barra só "gruda" na frase até esta distância (s).
const _snap = 6.0;

/// Parte da tela que só muda quando `pick` muda, não 60 vezes por segundo.
class Watch<T> extends StatefulWidget {
  const Watch(this.frame, this.pick, this.build, {super.key});

  final ValueListenable<Frame> frame;
  final T Function(Frame) pick;
  final Widget Function(T) build;

  @override
  State<Watch<T>> createState() => _WatchState<T>();
}

class _WatchState<T> extends State<Watch<T>> {
  late T _value = widget.pick(widget.frame.value);

  @override
  void initState() {
    super.initState();
    widget.frame.addListener(_changed);
  }

  @override
  void dispose() {
    widget.frame.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final value = widget.pick(widget.frame.value);
    if (value != _value) setState(() => _value = value);
  }

  @override
  Widget build(BuildContext context) => widget.build(_value);
}

/// Pulos de frase em frase.
extension SongJumps on SongView {
  List<double> get _starts => [for (final l in lines) notes[l.first].start];

  /// Para onde ir a partir de `t`; `null` = já está na última frase.
  double? lineFrom(double t, int direction) {
    final starts = [for (final s in _starts) math.max(0.0, s - _lead)];
    return direction < 0
        ? starts.lastWhere((s) => s < t - 1, orElse: () => 0)
        : starts.where((s) => s > t + .05).firstOrNull;
  }

  /// Clique na barra: com Shift, o ponto exato; sem, o começo da frase mais perto.
  double snap(double t) {
    final starts = _starts;
    if (HardwareKeyboard.instance.isShiftPressed || starts.isEmpty) return t;
    final near = starts.reduce(
      (a, b) => (a - t).abs() <= (b - t).abs() ? a : b,
    );
    return (near - t).abs() <= _snap ? math.max(0, near - _lead) : t;
  }
}

/// Desce 20% (do mudo volta a 100%); com Shift, sobe.
double volumeStep(double v) {
  final steps = (v * 5).round();
  final up = HardwareKeyboard.instance.isShiftPressed;
  final next = up ? math.min(5, steps + 1) : (steps == 0 ? 5 : steps - 1);
  return next / 5;
}

/// `Música: 80%`
String volumeHint(String name, double value) =>
    '$name: ${value == 0 ? tr.muted : percent(value)}';

/// Botão quadrado de tocar e pausar.
class PlayButton extends StatelessWidget {
  const PlayButton(this.frame, {super.key, required this.onPressed});

  final ValueListenable<Frame> frame;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: Palco.veil(.05),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: Palco.veil(.12)),
    ),
    child: InkWell(
      canRequestFocus: false,
      borderRadius: BorderRadius.circular(12),
      onTap: onPressed,
      child: SizedBox.square(
        dimension: 44,
        child: Watch(
          frame,
          (f) => f.playing,
          (playing) => Icon(
            playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            semanticLabel: playing ? tr.pause : tr.goOn,
          ),
        ),
      ),
    ),
  );
}

/// Aviso passageiro no canto das notas.
class Hint extends StatelessWidget {
  const Hint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    decoration: BoxDecoration(
      color: Palco.raised,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(text, style: inter(14, weight: FontWeight.w600)),
  );
}

class Lyrics extends StatelessWidget {
  const Lyrics(this.song, this.frame, {super.key, required this.atEnd});

  final SongView song;
  final ValueListenable<Frame> frame;

  /// O que dizer depois da última frase.
  final String atEnd;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 40),
    child: Watch(frame, _at, (at) {
      final (line, note, inside) = at;
      if (line >= song.lines.length) {
        return Center(
          child: Text(atEnd, style: inter(20, color: Palco.secondary)),
        );
      }
      final current = song.lines[line];
      final next = song.lines.elementAtOrNull(line + 1);
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                style: sora(44, FontWeight.w700).copyWith(height: 1.15),
                children: [
                  for (var i = current.first; i < current.end; i++)
                    TextSpan(
                      text: _syllable(i),
                      style: TextStyle(
                        color: i == note && inside
                            ? Palco.coral
                            : (i <= note ? Palco.text : Palco.secondary),
                      ),
                    ),
                ],
              ),
              maxLines: 1,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              next == null
                  ? ' '
                  : [for (var i = next.first; i < next.end; i++) _syllable(i)]
                        .join(),
              maxLines: 1,
              style: inter(26, color: Palco.dim),
            ),
          ),
        ],
      );
    }),
  );

  /// `~` só prolonga a sílaba anterior.
  String _syllable(int i) => song.notes[i].text.replaceAll('~', '');

  /// Frase na tela, última nota começada e se ela ainda soa.
  (int, int, bool) _at(Frame f) {
    final line = song.lines.indexWhere(
      (l) => song.notes[l.end - 1].end + .2 > f.t,
    );
    if (line < 0) return (song.lines.length, -1, false);
    final l = song.lines[line];
    var note = l.first - 1;
    while (note + 1 < l.end && song.notes[note + 1].start <= f.t) {
      note++;
    }
    return (line, note, note >= l.first && f.t < song.notes[note].end);
  }
}

/// Forma de onda com o ponto atual; o clique leva até ali.
class SongBar extends StatelessWidget {
  const SongBar(
    this.song,
    this.frame, {
    super.key,
    required this.onSeek,
    this.voice = Palco.originalWave,
  });

  final SongView song;
  final ValueListenable<Frame> frame;
  final void Function(double t) onSeek;

  /// Cor da onda da voz.
  final Color voice;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32),
    child: Row(
      spacing: 18,
      children: [
        SizedBox(
          width: 44,
          child: Watch(
            frame,
            (f) => clock(f.t),
            (t) => Text(t, style: inter(13, weight: FontWeight.w600)),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (_, box) => MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTapUp: (d) => onSeek(
                  song.snap(d.localPosition.dx / box.maxWidth * song.seconds),
                ),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size(box.maxWidth, 48),
                    painter: WavePainter(song, frame, voice: voice),
                  ),
                ),
              ),
            ),
          ),
        ),
        Text(clock(song.seconds), style: inter(13, color: Palco.secondary)),
      ],
    ),
  );
}
