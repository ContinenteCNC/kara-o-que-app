import 'dart:ui' show AppExitResponse;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../home.dart';
import '../src/rust/api/stage.dart';
import '../theme.dart';
import '../widgets.dart';
import 'stage_painters.dart';

/// Como o canto terminou.
enum SingEnd { result, save, discard }

class SingScreen extends StatefulWidget {
  const SingScreen({super.key, required this.open, required this.onEnd});

  final OpenSong open;
  final Future<void> Function(SingEnd) onEnd;

  @override
  State<SingScreen> createState() => _SingScreenState();
}

class _SingScreenState extends State<SingScreen>
    with SingleTickerProviderStateMixin {
  /// Ao pular para uma frase, começa um pouco antes (s), como no 1.x.
  static const _lead = 1.5;

  /// Um clique na barra só "gruda" na frase até esta distância (s).
  static const _snap = 6.0;

  /// Tempo do elogio na tela (s).
  static const _praise = 2.0;

  late final Stage _stage = widget.open.stage!;
  late final SongView _song = widget.open.view!;
  late final List<double> _lineStarts = [
    for (final l in _song.lines)
      math.max(0, _song.notes[l.first].start - _lead),
  ];
  late final ValueNotifier<Frame> _frame;
  late final Ticker _ticker;
  late final AppLifecycleListener _lifecycle;
  final _focus = FocusNode();

  /// A pergunta de pausa está aberta.
  bool _asking = false;
  bool _ending = false;
  late double _music = widget.open.music;
  late double _vocal = widget.open.vocal;

  /// Aviso passageiro (volume), com a hora de sumir.
  String? _hint;
  int _hintId = 0;

  Frame _read() =>
      _stage.frame(before: NotesPainter.before, after: NotesPainter.after);

  @override
  void initState() {
    super.initState();
    _frame = ValueNotifier(_read());
    _ticker = createTicker((_) => _tick())..start();
    _lifecycle = AppLifecycleListener(
      onExitRequested: () async {
        if (!_hasSomething) return AppExitResponse.exit;
        _pause();
        return AppExitResponse.cancel;
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _ticker.dispose();
    _frame.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _tick() {
    final f = _read();
    _frame.value = f;
    if (f.ended && !_asking) _end(SingEnd.result);
    if (f.lost && !_asking) _pause();
  }

  /// Já passou por alguma nota, ou há gravação: sair perderia algo.
  bool get _hasSomething {
    final f = _frame.value;
    return f.recording || f.jumps > 0 || f.t > _song.notes.first.start;
  }

  Future<void> _end(SingEnd end) async {
    if (_ending) return;
    _ending = true;
    _ticker.stop();
    await widget.onEnd(end);
  }

  Future<void> _pause() async {
    if (_asking || _ending) return;
    _asking = true;
    final wasPlaying = _frame.value.playing;
    _stage.pause();
    final answer = await showDialog<PauseAnswer>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          PauseDialog(hasSomething: _hasSomething, lost: _frame.value.lost),
    );
    if (!mounted) return;
    _asking = false;
    switch (answer ?? PauseAnswer.goOn) {
      case PauseAnswer.goOn:
        if (wasPlaying) _stage.play();
      case PauseAnswer.restart:
        _stage.sing(record: widget.open.record);
      case PauseAnswer.save:
        await _end(SingEnd.save);
      case PauseAnswer.discard:
        await _end(SingEnd.discard);
    }
  }

  void _toggle() => _frame.value.playing ? _stage.pause() : _stage.play();

  void _line(int direction) {
    final t = _frame.value.t;
    final to = direction < 0
        ? _lineStarts.lastWhere((s) => s < t - 1, orElse: () => 0)
        : _lineStarts.firstWhere((s) => s > t + .05, orElse: () => -1);
    if (to >= 0) _stage.seek(t: to);
  }

  void _seekTo(double t) {
    if (HardwareKeyboard.instance.isShiftPressed) return _stage.seek(t: t);
    final starts = [for (final l in _song.lines) _song.notes[l.first].start];
    final near = starts.reduce(
      (a, b) => (a - t).abs() <= (b - t).abs() ? a : b,
    );
    _stage.seek(t: (near - t).abs() <= _snap ? math.max(0, near - _lead) : t);
  }

  /// Desce 20% (do mudo volta a 100%); com Shift, sobe.
  double _step(double v) {
    final steps = (v * 5).round();
    final up = HardwareKeyboard.instance.isShiftPressed;
    final next = up ? math.min(5, steps + 1) : (steps == 0 ? 5 : steps - 1);
    return next / 5;
  }

  Future<void> _volume(String name, {double? music, double? vocal}) async {
    _music = widget.open.music = music ?? _music;
    _vocal = widget.open.vocal = vocal ?? _vocal;
    _stage.setVolumes(music: _music, vocal: _vocal);
    final value = music ?? vocal!;
    final id = ++_hintId;
    setState(() => _hint = '$name: ${value == 0 ? 'mudo' : percent(value)}');
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (mounted && id == _hintId) setState(() => _hint = null);
  }

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final action = switch (e.logicalKey) {
      LogicalKeyboardKey.space => _toggle,
      LogicalKeyboardKey.escape || LogicalKeyboardKey.keyR => _pause,
      LogicalKeyboardKey.arrowLeft ||
      LogicalKeyboardKey.comma => () => _line(-1),
      LogicalKeyboardKey.arrowRight ||
      LogicalKeyboardKey.period => () => _line(1),
      LogicalKeyboardKey.keyM => () => _volume('Música', music: _step(_music)),
      LogicalKeyboardKey.keyV when _song.hasVocal => () => _volume(
        'Voz original',
        vocal: _step(_vocal),
      ),
      LogicalKeyboardKey.enter when _frame.value.sungAll => () => _end(
        SingEnd.result,
      ),
      _ => null,
    };
    if (action == null) return KeyEventResult.ignored;
    if (e is KeyDownEvent) action();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _focus,
    autofocus: true,
    onKeyEvent: _key,
    child: Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -1.2),
            radius: .9,
            colors: [Palco.coral.withValues(alpha: .10), Colors.transparent],
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: 84, child: _header()),
            Expanded(flex: 43, child: _notes()),
            Expanded(flex: 19, child: _lyrics()),
            SizedBox(height: 70, child: _bar()),
            const Padding(
              padding: EdgeInsets.fromLTRB(32, 0, 32, 12),
              child: KeyHints([
                ('Espaço', 'pausar'),
                ('← →', 'frase'),
                ('M', 'música'),
                ('V', 'voz original'),
                ('Shift', 'aumenta o volume'),
                ('Esc', 'parar'),
              ]),
            ),
          ],
        ),
      ),
    ),
  );

  /// Só reconstrói quando `pick` muda, não 60 vezes por segundo.
  Widget _watch<T>(T Function(Frame) pick, Widget Function(T) build) =>
      _Select<T>(frame: _frame, pick: pick, build: build);

  Widget _header() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32),
    child: Row(
      spacing: 18,
      children: [
        Material(
          color: Palco.veil(.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Palco.veil(.12)),
          ),
          child: InkWell(
            canRequestFocus: false,
            borderRadius: BorderRadius.circular(12),
            onTap: _toggle,
            child: SizedBox.square(
              dimension: 44,
              child: _watch(
                (f) => f.playing,
                (playing) => Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  semanticLabel: playing ? 'Pausar' : 'Continuar',
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                _song.title,
                style: sora(20, FontWeight.w700),
                overflow: TextOverflow.ellipsis,
              ),
              _watch(
                (f) => (f.recording, f.recordFailed),
                (r) => Row(
                  spacing: 6,
                  children: [
                    Text(
                      [
                        _song.artist,
                        if (r.$1) 'gravando',
                        if (r.$2) 'a gravação falhou',
                      ].join(' · '),
                      style: inter(
                        13,
                        color: r.$2 ? Palco.amber : Palco.secondary,
                      ),
                    ),
                    if (r.$1)
                      const CircleAvatar(radius: 4, backgroundColor: Palco.bad),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
          decoration: BoxDecoration(
            color: Palco.panel,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Palco.veil(.07)),
          ),
          child: Row(
            spacing: 10,
            children: [
              Avatar(
                widget.open.singer.name,
                id: widget.open.singer.id,
                size: 32,
              ),
              Text(
                widget.open.singer.name,
                style: inter(14, weight: FontWeight.w600),
              ),
              _watch(
                (f) => (f.levelDb / 10).floor(),
                (l) => LevelBars(l * 10 + 5),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 150,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'PONTOS',
                style: inter(
                  11,
                  weight: FontWeight.w600,
                  color: Palco.secondary,
                ),
              ),
              _watch(
                (f) => f.points,
                (p) => Text(
                  points(p),
                  style: sora(34, FontWeight.w800).copyWith(height: 1.1),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _notes() => Stack(
    fit: StackFit.expand,
    children: [
      Positioned.fill(
        child: RepaintBoundary(
          child: CustomPaint(painter: NotesPainter(_song, _frame)),
        ),
      ),
      if (_song.golden > 0)
        Positioned(
          left: 24,
          top: 14,
          child: Row(
            spacing: 6,
            children: [
              const Icon(
                Icons.star_outline_rounded,
                size: 18,
                color: Palco.amber,
              ),
              _watch(
                (f) => f.golden,
                (g) => Text(
                  'Douradas $g / ${_song.golden}',
                  style: inter(13, weight: FontWeight.w600, color: Palco.amber),
                ),
              ),
            ],
          ),
        ),
      LayoutBuilder(
        builder: (_, box) => Padding(
          padding: EdgeInsets.only(
            left: box.maxWidth * NotesPainter.nowAt + 30,
            top: 14,
          ),
          child: Align(
            alignment: Alignment.topLeft,
            child: _watch(_praiseFor, (p) {
              if (p == null) return const SizedBox();
              final (text, color) = p;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  text,
                  style: inter(14, weight: FontWeight.w700, color: color),
                ),
              );
            }),
          ),
        ),
      ),
      if (_hint != null)
        Positioned(
          right: 32,
          top: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Palco.raised,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(_hint!, style: inter(14, weight: FontWeight.w600)),
          ),
        ),
    ],
  );

  (String, Color)? _praiseFor(Frame f) {
    final line = f.line;
    if (line == null || f.linePoints == 0) return null;
    final notes = _song.lines[line];
    if (f.t - _song.notes[notes.end - 1].end > _praise) return null;
    final (word, color) = switch (f.linePrecision) {
      >= .9 => ('Perfeito!', Palco.good),
      >= .7 => ('Ótimo!', Palco.good),
      >= .4 => ('Bom!', Palco.turquoise),
      _ => ('Quase!', Palco.secondary),
    };
    return ('$word +${points(f.linePoints)}', color);
  }

  Widget _lyrics() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 40),
    child: _watch(_lyricAt, (at) {
      final (line, note, inside) = at;
      if (line >= _song.lines.length) {
        return Center(
          child: Text(
            'Enter mostra o resultado',
            style: inter(20, color: Palco.secondary),
          ),
        );
      }
      final current = _song.lines[line];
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
              line + 1 < _song.lines.length
                  ? [
                      for (
                        var i = _song.lines[line + 1].first;
                        i < _song.lines[line + 1].end;
                        i++
                      )
                        _syllable(i),
                    ].join()
                  : ' ',
              maxLines: 1,
              style: inter(26, color: Palco.dim),
            ),
          ),
        ],
      );
    }),
  );

  /// `~` só prolonga a sílaba anterior.
  String _syllable(int i) => _song.notes[i].text.replaceAll('~', '');

  /// Frase na tela, última nota começada e se ela ainda soa.
  (int, int, bool) _lyricAt(Frame f) {
    final line = _song.lines.indexWhere(
      (l) => _song.notes[l.end - 1].end + .2 > f.t,
    );
    if (line < 0) return (_song.lines.length, -1, false);
    final l = _song.lines[line];
    var note = l.first - 1;
    while (note + 1 < l.end && _song.notes[note + 1].start <= f.t) {
      note++;
    }
    return (line, note, note >= l.first && f.t < _song.notes[note].end);
  }

  Widget _bar() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32),
    child: Row(
      spacing: 18,
      children: [
        SizedBox(
          width: 44,
          child: _watch(
            (f) => clock(f.t),
            (t) => Text(t, style: inter(13, weight: FontWeight.w600)),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (_, box) => MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTapUp: (d) =>
                    _seekTo(d.localPosition.dx / box.maxWidth * _song.seconds),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size(box.maxWidth, 48),
                    painter: WavePainter(_song, _frame),
                  ),
                ),
              ),
            ),
          ),
        ),
        Text(clock(_song.seconds), style: inter(13, color: Palco.secondary)),
      ],
    ),
  );
}

/// Parte da tela que só muda quando `pick` muda.
class _Select<T> extends StatefulWidget {
  const _Select({
    super.key,
    required this.frame,
    required this.pick,
    required this.build,
  });

  final ValueListenable<Frame> frame;
  final T Function(Frame) pick;
  final Widget Function(T) build;

  @override
  State<_Select<T>> createState() => _SelectState<T>();
}

class _SelectState<T> extends State<_Select<T>> {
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

enum PauseAnswer { goOn, restart, save, discard }

class PauseDialog extends StatelessWidget {
  const PauseDialog({
    super.key,
    required this.hasSomething,
    required this.lost,
  });

  /// Há nota ou gravação para salvar.
  final bool hasSomething;

  /// O microfone ou a saída foi desligado: não dá para continuar.
  final bool lost;

  @override
  Widget build(BuildContext context) {
    void answer(PauseAnswer a) => Navigator.pop(context, a);
    SingleActivator on(LogicalKeyboardKey key) =>
        SingleActivator(key, includeRepeats: false);
    return CallbackShortcuts(
      bindings: {
        if (!lost) ...{
          on(LogicalKeyboardKey.escape): () => answer(PauseAnswer.goOn),
          on(LogicalKeyboardKey.keyR): () => answer(PauseAnswer.restart),
        },
        if (hasSomething)
          on(LogicalKeyboardKey.keyS): () => answer(PauseAnswer.save),
        on(LogicalKeyboardKey.keyD): () => answer(PauseAnswer.discard),
      },
      child: AlertDialog(
        backgroundColor: Palco.surface,
        title: Text(
          lost ? 'O áudio foi desligado' : 'Pausado',
          style: sora(26, FontWeight.w800),
        ),
        content: Text(
          lost
              ? 'O microfone ou a saída de som foi desligado. Ligue de novo e abra a música outra vez.'
              : hasSomething
              ? 'Uma música parada no meio fica no histórico, mas não vale recorde.'
              : 'Você ainda não cantou nada.',
          style: inter(15, color: Palco.secondary),
        ),
        actions: [
          StageButton(
            hasSomething ? 'Descartar e sair' : 'Sair (D)',
            letter: 'D',
            onPressed: () => answer(PauseAnswer.discard),
          ),
          if (hasSomething)
            StageButton(
              'Salvar e sair',
              letter: 'S',
              autofocus: lost,
              onPressed: () => answer(PauseAnswer.save),
            ),
          if (!lost) ...[
            StageButton(
              'Recomeçar',
              letter: 'R',
              onPressed: () => answer(PauseAnswer.restart),
            ),
            StageButton(
              'Continuar',
              primary: true,
              autofocus: true,
              onPressed: () => answer(PauseAnswer.goOn),
            ),
          ],
        ],
      ),
    );
  }
}
