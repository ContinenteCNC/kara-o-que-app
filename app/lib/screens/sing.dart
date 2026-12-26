import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show AppExitResponse;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../home.dart';
import '../src/rust/api/settings.dart';
import '../src/rust/api/stage.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'diagnostics.dart';
import 'momentum.dart';
import 'song_view.dart';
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
  /// Tempo do elogio na tela (s).
  static const _praise = 2.0;

  late final Stage _stage = widget.open.stage!;

  /// Teste: a voz vem deste arquivo, não do microfone.
  late final String? _voiceFile = _stage.voiceInput();

  /// Volume da voz do arquivo que toca junto (teste); a detecção não muda.
  double _voiceVolume = 1;

  late final SongView _song = widget.open.view!;

  /// Acertos em verde (tecla L); começa como está em Configurações.
  late bool _greenHits = _song.greenHits;
  late final ValueNotifier<Frame> _frame;
  late final Ticker _ticker;
  late final AppLifecycleListener _lifecycle;
  final _focus = FocusNode();

  /// A pergunta de pausa está aberta.
  bool _asking = false;
  bool _ending = false;
  late double _music = widget.open.music;
  late double _vocal = widget.open.vocal;

  OriginalVoice? _original;
  late bool _showOriginal = _song.showOriginal;
  late bool _showNeedle = _song.showNeedle;

  /// Última posição do ponteiro (semitons até o centro da nota) e a nota onde ela foi medida.
  double _needle = 0;
  int _needleNote = 0;
  bool _diagnostics = false;

  /// Comparando os detectores: um painel para cada um, em vez das curvas juntas (tecla T).
  bool _apart = false;

  /// Tempo sem quadro novo que já se percebe.
  static const _stallMs = 100;
  Duration _lastTick = Duration.zero;
  int _stalls = 0;

  /// Aviso passageiro (volume), com a hora de sumir.
  String? _hint;
  int _hintId = 0;

  Frame _read() =>
      _stage.frame(before: NotesPainter.before, after: NotesPainter.after);

  @override
  void initState() {
    super.initState();
    _frame = ValueNotifier(_read());
    _ticker = createTicker(_tick)..start();
    if (_song.hasVocal) unawaited(_loadOriginal());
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

  Future<void> _loadOriginal() async {
    final original = await _stage.original();
    if (mounted) setState(() => _original = original);
  }

  void _toggleNeedle() {
    setState(() => _showNeedle = !_showNeedle);
    unawaited(_show(_showNeedle ? tr.needleShown : tr.needleHidden));
  }

  /// Posição do ponteiro: o último ponto da curva contra a nota que soava nele. Sem voz ou fora
  /// das notas, fica onde estava (apagado).
  (double, bool) _needleFor(Frame f) {
    final i = f.curveT.length - 1;
    if (i < 0 || f.hz == null) return (_needle, false);
    final t = f.curveT[i], pitch = f.curvePitch[i];
    if (pitch.isNaN) return (_needle, false);
    final notes = _song.notes;
    if (_needleNote >= notes.length || notes[_needleNote].start > t) {
      _needleNote = 0;
    }
    while (_needleNote < notes.length && notes[_needleNote].end < t) {
      _needleNote++;
    }
    if (_needleNote >= notes.length) return (_needle, false);
    final n = notes[_needleNote];
    if (n.start > t || n.kind == NoteKind.free) return (_needle, false);
    _needle = ((pitch - n.pitch) * 50).roundToDouble() / 50;
    return (_needle, true);
  }

  void _toggleOriginal() {
    setState(() => _showOriginal = !_showOriginal);
    unawaited(_show(_showOriginal ? tr.originalShown : tr.originalHidden));
  }

  void _tick(Duration now) {
    final f = _read();
    final gap = (now - _lastTick).inMicroseconds / 1000;
    _lastTick = now;
    if (gap > _stallMs && f.playing && _frame.value.playing) {
      _stalls++;
      _stage.noteStall(t: f.t, ms: gap);
    }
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
      builder: (_) => PauseDialog(
        _stage,
        hasSomething: _hasSomething,
        lost: _frame.value.lost,
      ),
    );
    if (!mounted) return;
    _asking = false;
    switch (answer ?? PauseAnswer.goOn) {
      case PauseAnswer.goOn:
        if (wasPlaying) _stage.play();
      case PauseAnswer.reconnected:
        await _show(tr.audioIsBack);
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
    final to = _song.lineFrom(_frame.value.t, direction);
    if (to != null) _stage.seek(t: to);
  }

  Future<void> _volume(String name, {double? music, double? vocal}) async {
    _music = widget.open.music = music ?? _music;
    _vocal = widget.open.vocal = vocal ?? _vocal;
    _stage.setVolumes(music: _music, vocal: _vocal);
    await _show(volumeHint(name, music ?? vocal!));
  }

  /// G desce e Shift+G sobe o volume da voz na caixa, nos degraus de M e V (100% = 0 dB; mudo = desligado).
  /// Fica salvo, como na tela Antes de cantar. Acima de 0 dB, só pelo controle de lá.
  Future<void> _stepMonitor() async {
    final open = widget.open;
    final on = open.monitor ?? open.view?.monitor ?? false;
    final db = open.monitor == null
        ? (open.view?.monitorDb ?? 0)
        : open.monitorDb;
    final now = on ? math.min(1.0, math.pow(10, db / 20).toDouble()) : 0.0;
    final next = volumeStep(now);
    final nextOn = next > 0;
    final nextDb = nextOn
        ? (20 * math.log(next) / math.ln10 * 10).round() / 10
        : db;
    open
      ..monitor = nextOn
      ..monitorDb = nextDb;
    unawaited(_show(volumeHint(tr.monitorName, next)));
    try {
      await _stage.setMonitor(on_: nextOn, gainDb: nextDb);
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
  }

  String _params() {
    final s = _song;
    String n(double v, [int d = 2]) => decimal(v, d);
    return tr.detectionParams(
      s.compare
          ? 'YIN + SwiftF0'
          : s.swiftF0
          ? 'SwiftF0'
          : 'YIN',
      n(s.threshold),
      '${s.gateDb.round()}',
      '${s.window}',
      '${s.minHz.round()}',
      '${s.maxHz.round()}',
      '${s.analyses.round()}',
      n(s.tolerance),
      '${_stage.audioStatus().delayMs.round()}',
      s.anyOctave ? tr.foldOn : tr.foldOff,
    );
  }

  Future<void> _show(String hint) async {
    final id = ++_hintId;
    setState(() => _hint = hint);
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
      LogicalKeyboardKey.keyM => () => _volume(
        tr.music,
        music: volumeStep(_music),
      ),
      LogicalKeyboardKey.keyV when _song.hasVocal => () => _volume(
        tr.originalVoice,
        vocal: volumeStep(_vocal),
      ),
      LogicalKeyboardKey.keyC when _song.hasVocal => _toggleOriginal,
      LogicalKeyboardKey.keyP => _toggleNeedle,
      LogicalKeyboardKey.keyL => () {
        setState(() => _greenHits = !_greenHits);
        unawaited(_show(_greenHits ? tr.greenHitsOn : tr.greenHitsOff));
      },
      LogicalKeyboardKey.keyT when _song.compare => () {
        setState(() => _apart = !_apart);
        unawaited(_show(_apart ? tr.curvesApart : tr.curvesTogether));
      },
      LogicalKeyboardKey.keyG when _voiceFile != null => () {
        _voiceVolume = volumeStep(_voiceVolume);
        _stage.setVoiceVolume(volume: _voiceVolume);
        unawaited(_show(volumeHint(tr.voiceFileVolume, _voiceVolume)));
      },
      LogicalKeyboardKey.keyG => _stepMonitor,
      LogicalKeyboardKey.keyD => () => setState(
        () => _diagnostics = !_diagnostics,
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
      body: Column(
        children: [
          SizedBox(height: 84, child: _header()),
          Expanded(child: _notes()),
          // Letra com a altura do Karaokê 1.x: sobra mais tela para as notas.
          SizedBox(
            height: 135,
            child: Lyrics(_song, _frame, atEnd: tr.enterShowsResult),
          ),
          SizedBox(
            height: 70,
            child: SongBar(_song, _frame, onSeek: (t) => _stage.seek(t: t)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, 12),
            child: KeyHints([
              (tr.space, tr.keyPause),
              ('← →', tr.keyLine),
              ('M', tr.keyMusic),
              if (_song.hasVocal) ...[
                ('V', tr.keyOriginal),
                ('C', tr.keyOriginalCurve),
              ],
              ('P', tr.keyNeedle),
              ('G', tr.keyMonitor),
              ('L', tr.keyGreenHits),
              ('Shift', tr.keyLouder),
              if (_song.compare) ('T', tr.keySplit),
              ('D', tr.keyDiagnostics),
              ('Esc', tr.keyStop),
            ]),
          ),
        ],
      ),
    ),
  );

  /// Só reconstrói quando `pick` muda, não 60 vezes por segundo.
  Widget _watch<T>(T Function(Frame) pick, Widget Function(T) build) =>
      Watch<T>(_frame, pick, build);

  Widget _header() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32),
    child: Row(
      spacing: 18,
      children: [
        PlayButton(_frame, onPressed: _toggle),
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
                        if (r.$1) tr.recordingNow,
                        if (r.$2) tr.recordingFailed,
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
                (f) => ((f.levelDb / 10).floor(), f.clipping, f.hz != null),
                (l) => Row(
                  spacing: 8,
                  children: [
                    LevelBars(l.$1 * 10 + 5, clipping: l.$2),
                    // Verde: passou no volume mínimo e no rigor da detecção (há altura).
                    Tooltip(
                      message: tr.voiceHeard,
                      // Sem animação: troca de cor no mesmo quadro (o CircleAvatar desbota).
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: l.$3 ? Palco.good : Palco.bad,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_song.compare)
          _bothPoints()
        else
          SizedBox(
            width: 150,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  tr.pointsCaps,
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

  /// Legenda das curvas, com a nota de cada detector.
  Widget _bothPoints() {
    Widget row(String name, Color color, int Function(Frame) pick) => Row(
      spacing: 8,
      children: [
        Container(
          width: 18,
          height: 5,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        Expanded(
          child: Text(name, style: inter(13, weight: FontWeight.w600)),
        ),
        _watch(
          pick,
          (p) => Text(
            points(p),
            style: sora(24, FontWeight.w800).copyWith(height: 1.2),
          ),
        ),
      ],
    );
    return SizedBox(
      width: 190,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          row('YIN', yinColor, (f) => f.points),
          row('SwiftF0', swiftF0Color, (f) => f.rivalPoints),
          Row(
            spacing: 8,
            children: [
              Container(width: 18, height: 4, color: onlySwiftF0Color),
              Text(tr.onlySwiftF0, style: inter(11, color: Palco.secondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _curves([Voices voices = Voices.both]) => RepaintBoundary(
    child: CustomPaint(
      painter: NotesPainter(
        _song,
        _frame,
        original: _showOriginal ? _original : null,
        greenHits: _greenHits,
        voices: voices,
      ),
    ),
  );

  Widget _panel(Voices voices, String name, Color color) => Expanded(
    child: Stack(
      fit: StackFit.expand,
      children: [
        _curves(voices),
        Positioned(
          right: 32,
          bottom: 8,
          child: Text(
            name,
            style: inter(14, weight: FontWeight.w700, color: color),
          ),
        ),
      ],
    ),
  );

  /// Onde começa o que aparece no canto de cima, à esquerda dos mostradores.
  double get _corner => 32 + Gauges.corner(_song);

  Widget _notes() => Stack(
    fit: StackFit.expand,
    children: [
      Positioned.fill(
        child: _song.compare && _apart
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _panel(Voices.main, 'YIN', yinColor),
                  Container(height: 2, color: Palco.veil(.2)),
                  _panel(Voices.rival, 'SwiftF0', swiftF0Color),
                ],
              )
            : _curves(),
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
                  tr.goldenCount('$g', '${_song.golden}'),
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
      if (_showNeedle)
        Positioned(
          right: 32,
          bottom: 14,
          width: 150,
          height: 84,
          child: _watch(
            _needleFor,
            (n) => CustomPaint(painter: NeedlePainter(n.$1, on: n.$2)),
          ),
        ),
      if (_song.showMomentum)
        Positioned(right: 24, top: 8, child: Gauges(_song, _frame)),
      if (_diagnostics)
        Positioned(
          right: _corner,
          top: 10,
          child: Diagnostics(
            song: _song,
            frame: _frame,
            original: _original,
            status: _stage.audioStatus,
            stalls: () => _stalls,
          ),
        ),
      if (_voiceFile case final file?)
        Positioned(
          left: 32,
          top: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr.voiceFileBadge(file.split(RegExp(r'[\\/]')).last),
                style: inter(13, color: Palco.amber, weight: FontWeight.w600),
              ),
              // Para conferir que o 1.x e este rodam com os mesmos valores.
              Text(_params(), style: inter(12, color: Palco.amber)),
            ],
          ),
        ),
      if (_hint != null)
        Positioned(
          right: _corner + (_diagnostics ? 416 : 0),
          top: 10,
          child: Hint(_hint!),
        ),
    ],
  );

  (String, Color)? _praiseFor(Frame f) {
    final line = f.line;
    if (line == null || f.linePoints == 0) return null;
    final notes = _song.lines[line];
    if (f.t - _song.notes[notes.end - 1].end > _praise) return null;
    final (word, color) = switch (f.linePrecision) {
      >= .9 => (tr.perfect, Palco.good),
      >= .7 => (tr.great, Palco.good),
      >= .4 => (tr.good, Palco.turquoise),
      _ => (tr.almost, Palco.secondary),
    };
    return ('$word +${points(f.linePoints)}', color);
  }
}

enum PauseAnswer {
  goOn,
  restart,
  save,
  discard,

  /// O dispositivo desligado voltou; a música espera em pausa.
  reconnected,
}

class PauseDialog extends StatefulWidget {
  const PauseDialog(
    this.stage, {
    super.key,
    required this.hasSomething,
    required this.lost,
  });

  final Stage stage;

  /// Há nota ou gravação para salvar.
  final bool hasSomething;

  /// O microfone ou a saída foi desligado: não dá para continuar.
  final bool lost;

  @override
  State<PauseDialog> createState() => _PauseDialogState();
}

class _PauseDialogState extends State<PauseDialog> {
  Timer? _timer;

  bool get hasSomething => widget.hasSomething;
  bool get lost => widget.lost;

  @override
  void initState() {
    super.initState();
    if (!lost) return;
    var seen = devicesRevision();
    var trying = false;
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) async {
      final now = devicesRevision();
      if (now == seen || trying) return;
      seen = now;
      trying = true;
      try {
        await widget.stage.reconnect();
        if (mounted) Navigator.pop(context, PauseAnswer.reconnected);
      } catch (_) {
        // Ainda não voltou: espera a próxima mudança.
      }
      trying = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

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
          lost ? tr.audioOff : tr.paused,
          style: sora(26, FontWeight.w800),
        ),
        content: Text(
          lost
              ? tr.audioOffDetail
              : hasSomething
              ? tr.stopDetail
              : tr.nothingSung,
          style: inter(15, color: Palco.secondary),
        ),
        actions: [
          StageButton(
            hasSomething ? tr.discardAndLeave : tr.leave,
            letter: 'D',
            onPressed: () => answer(PauseAnswer.discard),
          ),
          if (hasSomething)
            StageButton(
              tr.saveAndLeave,
              letter: 'S',
              autofocus: lost,
              onPressed: () => answer(PauseAnswer.save),
            ),
          if (!lost) ...[
            StageButton(
              tr.restart,
              letter: 'R',
              onPressed: () => answer(PauseAnswer.restart),
            ),
            StageButton(
              tr.goOn,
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
