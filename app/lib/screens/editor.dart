import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api/create.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'create_song.dart' show softBorder;
import 'editor_model.dart';
import 'editor_painter.dart';
import 'scale.dart' show noteName, noteNames;

/// O editor de notas: ouve a voz separada, mostra a curva e as caixas, e cada correção já vai para o `.txt`.
class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    this.dir,
    this.txt,
    required this.title,
    required this.onBack,
  }) : assert((dir == null) != (txt == null));

  /// A pasta de uma música criada aqui.
  final String? dir;

  /// Ou o `.txt` de uma de fora: o original não muda, e a versão editada é outra música.
  final String? txt;
  final String title;
  final VoidCallback onBack;

  /// Grava o que ainda falta, antes de o programa fechar.
  static Future<void> flush() async => await _EditorScreenState._open?._flush();

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

enum _Drag { seek, box, pan, mask, move, start, end }

const _speeds = [1.0, .75, .5, .35, .25];

/// Onde a agulha fica, em fração da tela.
const _needleAt = .35;

class _EditorScreenState extends State<EditorScreen>
    with SingleTickerProviderStateMixin {
  static _EditorScreenState? _open;

  late final Ticker _ticker;
  final _focus = FocusNode();
  final _textFocus = FocusNode();
  final _text = TextEditingController();
  final _options = EditorOptions();

  Editor? _editor;
  EditorData? _data;
  NoteSheet? _sheet;
  Object? _error;
  String? _message;
  String? _saved;
  SongKey? _key;

  /// Onde a agulha está (s).
  double _t = 0;
  double _left = 0;
  bool _playing = false;
  DateTime _playedAt = DateTime(0);

  /// Ouvindo só um trecho: onde ele acaba e para onde a agulha volta.
  (double, double)? _part;

  /// Altura da tela; só cresce, para arrastar uma nota não fazer a tela pular.
  int _low = 0;
  int _high = 0;

  Size _size = Size.zero;
  _Drag? _drag;
  Offset _from = Offset.zero;
  late Note _was;
  List<Note> _before = const [];
  double _wasT = 0;
  int _wasPitch = 0;
  bool _moved = false;
  bool _wasPlaying = false;
  Rect? _selection;
  DateTime _clickedAt = DateTime(0);
  Offset _clicked = Offset.zero;
  Timer? _clicking;
  MouseCursor _cursor = SystemMouseCursors.precise;

  Timer? _saving;
  Future<void> _writing = Future.value();

  @override
  void initState() {
    super.initState();
    _open = this;
    _ticker = createTicker((_) => _tick());
    _load();
  }

  @override
  void dispose() {
    if (identical(_open, this)) _open = null;
    _ticker.dispose();
    _clicking?.cancel();
    _focus.dispose();
    _textFocus.dispose();
    _text.dispose();
    final editor = _editor;
    if (editor != null) {
      editor.pause();
      unawaited(_flush().whenComplete(editor.dispose));
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final options = await editorOptions();
      if (options != null) _options.read(jsonDecode(options));
      final editor = widget.dir != null
          ? await Editor.open(dir: widget.dir!)
          : await Editor.openTxt(txt: widget.txt!, mark: tr.edMark);
      if (!mounted) return editor.dispose();
      _editor = editor;
      await _reload(first: true);
      _sound();
      editor.setSpeed(speed: _options.speed);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// Lê tudo de novo: ao abrir, ao escolher uma altura e ao voltar às notas do programa.
  Future<void> _reload({bool first = false}) async {
    final d = await _editor!.data();
    if (!mounted) return;
    final total = d.levelDb.length * d.step;
    final old = _sheet;
    setState(() {
      _data = d;
      _sheet = NoteSheet(d.hand ?? d.program, d.program, total)
        ..selected = old?.selected ?? -1
        ..mask = old?.mask;
      if (first) {
        _t = d.needle > 0 && d.needle < total
            ? d.needle
            : math.max(0, (d.program.firstOrNull?.start ?? 0) - 1);
        _editor!.seek(t: _t);
        if (d.outside) {
          _message = d.hasVoice
              ? tr.edOutsideWhat
              : '${tr.edOutsideWhat} ${tr.edNoVoice}';
        }
        if (d.silent case final why?) _message = problemText(why).$1;
      }
    });
    _afterEdit();
  }

  // --- som ---

  void _sound() {
    _editor?.setVolumes(
      voice: _options.voice ? 1 : 0,
      music: _options.music ? 1 : 0,
      notes: _options.notes ? 1 : 0,
    );
  }

  void _tick() {
    final now = _editor?.now();
    if (now == null) return;
    // O pedido de tocar leva um instante para chegar à placa.
    final fresh = DateTime.now().difference(_playedAt).inMilliseconds < 300;
    if (now.playing) {
      setState(() => _t = now.t);
      if (_part case (final end, final back) when now.t >= end) {
        _pause();
        _goTo(back);
      }
    } else if (!fresh) {
      _ticker.stop();
      setState(() {
        _playing = false;
        _part = null;
        _t = now.t;
        if (now.lost) _message = tr.errAudio;
      });
    }
  }

  void _play({double? from, double? to}) {
    final editor = _editor;
    if (editor?.now() == null) return;
    if (from != null) editor!.seek(t: from);
    _part = to == null ? null : (to, _t);
    editor!.play();
    _playing = true;
    _playedAt = DateTime.now();
    if (!_ticker.isActive) unawaited(_ticker.start());
    setState(() {});
  }

  void _pause() {
    if (!_playing) return;
    _editor!.pause();
    _ticker.stop();
    _playing = false;
    _part = null;
    setState(() {});
  }

  void _toggle() => _playing ? _pause() : _play();

  void _goTo(double t) {
    _t = t.clamp(0, _sheet!.total);
    _part = null;
    _editor!.seek(t: _t);
    // Tocando, o ponto antigo ainda chega por um instante.
    _playedAt = DateTime.now();
    setState(() {});
  }

  void _hearNote() {
    final n = _sheet!.note;
    if (n == null) return;
    _play(
      from: math.max(0, n.start - 1.2),
      to: math.min(_sheet!.total, n.end + 1),
    );
  }

  /// A frase de antes ou a de depois.
  void _phrase(int by) {
    final starts = [
      for (final (i, n) in _sheet!.notes.indexed)
        if (i == 0 || n.lineStart) n.start - .3,
    ];
    final to = by > 0
        ? starts.where((s) => s > _t + .05).firstOrNull
        : starts.where((s) => s < _t - .7).lastOrNull;
    if (to != null || by < 0) _goTo(to ?? 0);
  }

  // --- mudanças: cada uma pode ser desfeita, e o `.txt` é regravado logo depois ---

  void _edit(String? Function() change) {
    final sheet = _sheet!;
    if (sheet.note == null) return;
    final before = sheet.snapshot();
    final refused = change();
    setState(() => _message = refused);
    if (refused == null) _commit(before);
  }

  void _commit(List<Note> before) {
    if (_sheet!.commit(before)) _queueSave();
    _afterEdit();
  }

  void _back({bool forward = false}) {
    if (forward ? _sheet!.redo() : _sheet!.undo()) _queueSave();
    _afterEdit();
  }

  void _afterEdit() {
    final sheet = _sheet!;
    final sung = sheet.notes.where((n) => n.sung).map((n) => n.pitch);
    if (sung.isNotEmpty) {
      final low = sung.reduce(math.min) - 3;
      final high = math.max(sung.reduce(math.max), low + 15) + 3;
      _low = _high == 0 ? low : math.min(_low, low);
      _high = _high == 0 ? high : math.max(_high, high);
    } else if (_high == 0) {
      _low = -6;
      _high = 12;
    }
    _key = _options.scale ? SongKey.of(sheet.notes) : null;
    _text.text = sheet.note?.text ?? '';
    _editor!.hear(notes: [for (final n in sheet.notes) n.box]);
    setState(() {});
  }

  void _queueSave() {
    _saving?.cancel();
    _saving = Timer(const Duration(milliseconds: 350), _save);
    setState(() => _saved = tr.saving);
  }

  Future<void> _save() async {
    if (_saving == null) return _writing;
    _saving!.cancel();
    _saving = null;
    final notes = [for (final n in _sheet!.notes) n.box];
    final job = _writing.then((_) => _editor!.save(notes: notes));
    _writing = job.catchError((Object _) {});
    try {
      await job;
      if (mounted) setState(() => _saved = tr.edSaved);
    } catch (e) {
      final (title, detail) = problemText(e);
      if (!mounted) return;
      setState(() {
        _saved = null;
        _message = '$title. $detail';
      });
    }
  }

  Future<void> _flush() async {
    await _save();
    await _writing;
    try {
      await _editor?.keepNeedle(t: _t);
      await keepEditorOptions(options: jsonEncode(_options));
    } catch (_) {
      // Só a comodidade da próxima vez.
    }
  }

  void _option(VoidCallback change) {
    change();
    _sound();
    _key = _options.scale ? SongKey.of(_sheet!.notes) : null;
    setState(() {});
  }

  Future<void> _choose(Doubt d, int? pitch) async {
    try {
      await _editor!.choose(syllable: d.syllable, pitch: pitch);
      await _reload();
    } catch (e) {
      if (mounted) setState(() => _message = problemText(e).$1);
    }
  }

  String get _resetText => _data!.outside ? tr.edResetOriginal : tr.edReset;

  Future<void> _reset() async {
    _pause();
    final yes = await confirm(
      context,
      title: _resetText,
      detail: _data!.outside ? tr.edResetOriginalWhat : tr.edResetWhat,
      yes: _resetText,
    );
    if (!yes || !mounted) return;
    _saving?.cancel();
    _saving = null;
    await _writing;
    try {
      await _editor!.save();
      _saved = null;
      await _reload();
    } catch (e) {
      if (mounted) setState(() => _message = problemText(e).$1);
    }
  }

  // --- escolher ---

  void _select(int i) {
    final sheet = _sheet!..selected = i;
    final n = sheet.notes[i], span = EditorView.spanOf(_size.width);
    if (n.start < _left + .5 || n.end > _left + span - .5) {
      _pause();
      _goTo(math.max(0, n.start - 1));
    }
    _text.text = n.text;
    setState(() => _message = null);
  }

  void _nextNote(int by) {
    final sheet = _sheet!, count = sheet.notes.length;
    if (sheet.note != null) return _select((sheet.selected + by) % count);
    final here = sheet.notes.indexWhere((n) => n.end > _t);
    _select(math.max(0, here));
  }

  /// O próximo ponto a conferir: primeiro os que têm opções.
  void _nextDoubt(int by) {
    final sheet = _sheet!;
    final options = _data!.doubts.where((d) => d.options.isNotEmpty);
    final all = [
      ...(options.isNotEmpty && !sheet.corrected ? options : _data!.doubts),
    ];
    if (all.isEmpty) return setState(() => _message = tr.edNoDoubts);
    final here = sheet.note?.start ?? _t;
    final to = by > 0
        ? all.where((d) => d.start > here + .001).firstOrNull ?? all.first
        : all.where((d) => d.start < here - .001).lastOrNull ?? all.last;
    final i = sheet.notes.indexWhere((n) => n.start >= to.start - .005);
    if (i >= 0) _select(i);
  }

  // --- mouse ---

  EditorView get _view => EditorView(_size, _left, _low, _high);

  void _follow() {
    if (_drag != null && _drag != _Drag.pan) return;
    final span = EditorView.spanOf(_size.width);
    final most = math.max(0.0, _sheet!.total - span);
    _left = (_t - span * _needleAt).clamp(0, most);
  }

  /// A nota sob o mouse; -1 = nenhuma.
  int _hit(Offset at) {
    final view = _view;
    var best = -1, distance = double.infinity;
    for (final (i, n) in _sheet!.notes.indexed) {
      final box = view.rect(n);
      if (!box.inflate(4).contains(at)) continue;
      final sideways = math.max(
        0,
        math.max(box.left - at.dx, at.dx - box.right),
      );
      final d = (at.dy - box.center.dy).abs() + sideways;
      if (d < distance) (best, distance) = (i, d);
    }
    return best;
  }

  bool _onMask(Offset at) {
    final view = _view;
    return (_sheet!.mask?.notes ?? const <Note>[]).any(
      (n) => view.rect(n).inflate(3).contains(at),
    );
  }

  _Drag _zone(int i, double x) {
    final box = _view.rect(_sheet!.notes[i]);
    final edge = math.min(7, box.width / 3);
    if (x <= box.left + edge) return _Drag.start;
    return x >= box.right - edge ? _Drag.end : _Drag.move;
  }

  void _down(PointerDownEvent e) {
    // A sílaba que estava sendo escrita é da nota de antes.
    _setText();
    _focus.requestFocus();
    final at = e.localPosition, keys = HardwareKeyboard.instance;
    if (e.buttons == kSecondaryMouseButton) {
      unawaited(_menu(at, e.position));
      return;
    }
    if (e.buttons != kPrimaryMouseButton) return;
    final sheet = _sheet!, i = _hit(at);
    _from = at;
    _moved = false;
    _wasT = _t;
    if (keys.isShiftPressed) {
      _drag = _Drag.pan;
      _wasPlaying = _playing;
      return;
    }
    if (_onMask(at) && (i < 0 || keys.isAltPressed)) {
      _drag = _Drag.mask;
      _wasT = sheet.mask!.at!;
      _wasPitch = 0;
      return;
    }
    if (i < 0) {
      _drag = _Drag.seek;
      return;
    }
    _pause();
    sheet
      ..group = {}
      ..selected = i;
    _before = sheet.snapshot();
    _was = sheet.notes[i].copy();
    _drag = _zone(i, at.dx);
    _text.text = _was.text;
    setState(() => _message = null);
  }

  void _move(PointerMoveEvent e) {
    final drag = _drag;
    if (drag == null) return;
    final by = e.localPosition - _from, sheet = _sheet!, view = _view;
    if (!_moved && by.dx.abs() < 4 && by.dy.abs() < 4) return;
    final seconds = by.dx / _size.width * view.span;
    final up = (-by.dy / view.semitone).round();
    if (!_moved && drag == _Drag.pan) _pause();
    _moved = true;
    final i = sheet.selected;
    switch (drag) {
      case _Drag.pan:
        _t = (_wasT - seconds).clamp(0, sheet.total);
      case _Drag.mask:
        sheet.mask!
          ..at = _wasT + seconds
          ..raise(up - _wasPitch);
        _wasPitch = up;
      case _Drag.seek || _Drag.box:
        _drag = _Drag.box;
        _selection = Rect.fromPoints(_from, e.localPosition);
      case _Drag.move:
        sheet
          ..moveTo(i, _was.start + seconds, _was.length)
          ..notes[i].pitch = _was.pitch + up;
      case _Drag.start:
        sheet.startAt(i, _was.start + seconds);
      case _Drag.end:
        sheet.endAt(i, _was.end + seconds);
    }
    setState(() {});
  }

  void _up(PointerUpEvent e) {
    final drag = _drag, sheet = _sheet!;
    _drag = null;
    switch (drag) {
      case _Drag.pan when _moved:
        _goTo(_t);
        if (_wasPlaying) _play();
      case _Drag.box:
        final box = _selection!, view = _view;
        _selection = null;
        sheet.group = {
          for (final (i, n) in sheet.notes.indexed)
            if (box.overlaps(view.rect(n))) i,
        };
        _message = sheet.group.isEmpty
            ? null
            : tr.edGroup('${sheet.group.length}');
      case _Drag.seek:
        _click(e.localPosition);
      case _Drag.move || _Drag.start || _Drag.end when _moved:
        _commit(_before);
      default:
    }
    setState(() {});
  }

  /// Um clique no vazio leva a agulha até ali; dois criam uma nota.
  void _click(Offset at) {
    final now = DateTime.now(), view = _view;
    final twice =
        now.difference(_clickedAt).inMilliseconds < 300 &&
        (at - _clicked).distance < 6;
    _clicking?.cancel();
    if (twice) {
      _clickedAt = DateTime(0);
      _pause();
      final sheet = _sheet!, before = sheet.snapshot();
      _message = sheet.insert(view.t(at.dx), view.pitch(at.dy).round());
      if (_message != null) return;
      _commit(before);
      _textFocus.requestFocus();
      _text.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _text.text.length,
      );
      return;
    }
    _clickedAt = now;
    _clicked = at;
    // Espera: pode ser o primeiro de um duplo.
    _clicking = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _sheet!
        ..selected = -1
        ..group = {};
      _message = null;
      _goTo(view.t(at.dx));
    });
  }

  void _wheel(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || !HardwareKeyboard.instance.isShiftPressed) {
      return;
    }
    final by = e.scrollDelta.dy.abs() > e.scrollDelta.dx.abs()
        ? e.scrollDelta.dy
        : e.scrollDelta.dx;
    _pause();
    _goTo(_t + by / _size.width * _view.span);
  }

  void _hover(PointerHoverEvent e) {
    final i = _hit(e.localPosition);
    final cursor = HardwareKeyboard.instance.isShiftPressed
        ? SystemMouseCursors.grab
        : i < 0
        ? SystemMouseCursors.precise
        : switch (_zone(i, e.localPosition.dx)) {
            _Drag.move => SystemMouseCursors.move,
            _ => SystemMouseCursors.resizeLeftRight,
          };
    if (cursor != _cursor) setState(() => _cursor = cursor);
  }

  /// Botão direito: apagar, restaurar a original do programa e a máscara.
  Future<void> _menu(Offset at, Offset global) async {
    final sheet = _sheet!, view = _view, i = _hit(at), mask = sheet.mask;
    final original = sheet.replaced
        .where((n) => view.rect(n).inflate(2).contains(at))
        .firstOrNull;
    void apply({required bool times}) {
      final before = sheet.snapshot();
      final count = sheet.applyMask(times: times);
      _message = tr.edMaskApplied('$count');
      _commit(before);
    }

    final items = <(String, VoidCallback)>[
      if (_onMask(at)) ...[
        (tr.edMaskPitches, () => apply(times: false)),
        (tr.edMaskAll, () => apply(times: true)),
        (
          mask!.keepPitch ? tr.edMaskFollow : tr.edMaskKeep,
          () => mask.keepPitch = !mask.keepPitch,
        ),
        (tr.edMaskRemove, () => sheet.mask = null),
      ] else ...[
        if (sheet.group.contains(i))
          (
            tr.edMaskCopy('${sheet.group.length}'),
            () => _message = tr.edMaskCopied('${sheet.copyMask()}'),
          ),
        if (i >= 0 && mask != null)
          (
            tr.edMaskPaste,
            () {
              final n = sheet.notes[i];
              mask
                ..at = n.start
                ..pitch = n.pitch;
            },
          ),
        if (i >= 0) (tr.delete, () => _edit(sheet.remove)),
        if (original != null)
          (
            _data!.outside ? tr.edRestoreOriginal : tr.edRestore,
            () {
              final before = sheet.snapshot();
              sheet.restore(original);
              _commit(before);
            },
          ),
      ],
    ];
    if (items.isEmpty) return;
    _pause();
    if (i >= 0) {
      setState(() => sheet.selected = i);
      _text.text = sheet.note!.text;
    }
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final point = overlay.globalToLocal(global);
    final chosen = await showMenu<VoidCallback>(
      context: context,
      color: Palco.raised,
      position: RelativeRect.fromRect(
        point & Size.zero,
        Offset.zero & overlay.size,
      ),
      items: [
        for (final (name, action) in items)
          PopupMenuItem(
            value: action,
            child: Text(name, style: inter(14)),
          ),
      ],
    );
    if (!mounted || chosen == null) return;
    chosen();
    setState(() {});
    _focus.requestFocus();
  }

  // --- teclado ---

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent || _sheet == null) return KeyEventResult.ignored;
    // Escrevendo a sílaba, as letras são da sílaba.
    if (_textFocus.hasFocus) {
      if (e.logicalKey != LogicalKeyboardKey.escape) {
        return KeyEventResult.ignored;
      }
      _focus.requestFocus();
      return KeyEventResult.handled;
    }
    final keys = HardwareKeyboard.instance, sheet = _sheet!;
    final shift = keys.isShiftPressed, control = keys.isControlPressed;
    final some = sheet.note != null;
    void raise(int by) => _edit(() {
      sheet.note!.pitch += shift ? 12 * by : by;
      return null;
    });
    void nudge(int by) => _edit(() {
      final n = sheet.note!;
      sheet.moveTo(
        sheet.selected,
        n.start + by * (shift ? .05 : .01),
        n.length,
      );
      return null;
    });
    final (action, repeats) = switch (e.logicalKey) {
      LogicalKeyboardKey.keyZ when control => (
        () => _back(forward: shift),
        true,
      ),
      LogicalKeyboardKey.keyY when control => (
        () => _back(forward: true),
        true,
      ),
      LogicalKeyboardKey.arrowLeft when control && some => (
        () => nudge(-1),
        true,
      ),
      LogicalKeyboardKey.arrowRight when control && some => (
        () => nudge(1),
        true,
      ),
      _ when control => (null, false),
      LogicalKeyboardKey.space => (_toggle, false),
      LogicalKeyboardKey.arrowUp when some => (() => raise(1), true),
      LogicalKeyboardKey.arrowDown when some => (() => raise(-1), true),
      LogicalKeyboardKey.arrowLeft => (() => _phrase(-1), true),
      LogicalKeyboardKey.arrowRight => (() => _phrase(1), true),
      LogicalKeyboardKey.tab => (() => _nextNote(shift ? -1 : 1), true),
      LogicalKeyboardKey.delete || LogicalKeyboardKey.backspace when some => (
        () => _edit(sheet.remove),
        false,
      ),
      LogicalKeyboardKey.keyS when some => (
        () => _edit(() => sheet.split(_t)),
        false,
      ),
      LogicalKeyboardKey.keyJ when some => (() => _edit(sheet.joinNext), false),
      LogicalKeyboardKey.keyH when some => (
        () => _edit(sheet.joinPrevious),
        false,
      ),
      LogicalKeyboardKey.keyO when some => (_hearNote, false),
      LogicalKeyboardKey.keyD => (() => _nextDoubt(shift ? -1 : 1), false),
      LogicalKeyboardKey.escape => (_escape, false),
      _ => (null, false),
    };
    if (action == null) return KeyEventResult.ignored;
    if (repeats || e is KeyDownEvent) action();
    return KeyEventResult.handled;
  }

  /// Tira a máscara, depois a escolha, e só então sai.
  void _escape() {
    final sheet = _sheet!;
    if (sheet.mask != null || sheet.group.isNotEmpty) {
      sheet
        ..mask = null
        ..group = {};
    } else if (sheet.selected >= 0) {
      sheet.selected = -1;
    } else {
      return unawaited(_leave());
    }
    setState(() => _message = null);
  }

  bool _leaving = false;

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    _pause();
    if (_editor != null) await _flush();
    if (mounted) widget.onBack();
  }

  // --- tela ---

  @override
  Widget build(BuildContext context) {
    final data = _data, sheet = _sheet;
    if (data == null || sheet == null) {
      final error = _error == null ? null : problemText(_error!);
      return CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): widget.onBack,
        },
        child: Scaffold(
          body: Focus(
            autofocus: true,
            child: Notice(
              error?.$1 ?? tr.edOpening,
              detail: error?.$2,
              busy: error == null,
              action: error == null
                  ? null
                  : StageButton(tr.back, onPressed: widget.onBack),
            ),
          ),
        ),
      );
    }
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              _header(sheet),
              SizedBox(height: 34, child: _overview(data, sheet)),
              Expanded(child: _roll(data, sheet)),
              _controls(data),
              SizedBox(height: 88, child: _chosen(data, sheet)),
              KeyHints([
                (tr.space, tr.edKeyPlay),
                ('← →', tr.edKeyPhrase),
                ('Tab', tr.edKeyNote),
                ('↑ ↓', tr.edKeyPitch),
                ('S', tr.edSplit),
                ('H', tr.edKeyPrevious),
                ('J', tr.edKeyNext),
                ('Del', tr.edKeyDelete),
                ('Ctrl+Z', tr.edKeyUndo),
                ('Ctrl+Y', tr.edKeyRedo),
                if (!data.outside) ('D', tr.edKeyDoubt),
                ('O', tr.edKeyHear),
                ('Esc', tr.keyBack),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _small(String label, VoidCallback? onPressed) => TextButton(
    onPressed: onPressed == null
        ? null
        : () {
            onPressed();
            if (!_textFocus.hasFocus) _focus.requestFocus();
          },
    style: TextButton.styleFrom(
      foregroundColor: Palco.text,
      backgroundColor: Palco.veil(.05),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      minimumSize: const Size(0, 34),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(label, style: inter(13, weight: FontWeight.w600)),
  );

  Widget _header(NoteSheet sheet) => Row(
    spacing: 10,
    children: [
      IconButton(
        tooltip: tr.back,
        onPressed: _leave,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      Expanded(
        child: Text(
          widget.title,
          style: sora(20, FontWeight.w700),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      if (_saved != null)
        Text(_saved!, style: inter(12, color: Palco.secondary)),
      _small(tr.edUndo, sheet.canUndo ? _back : null),
      _small(tr.edRedo, sheet.canRedo ? () => _back(forward: true) : null),
      _small(_resetText, sheet.corrected ? _reset : null),
      IconButton(
        tooltip: tr.edHelp,
        onPressed: _help,
        icon: const Icon(Icons.help_outline_rounded),
      ),
    ],
  );

  Future<void> _help() async {
    _pause();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Palco.surface,
        title: Text(tr.edHelp, style: sora(22, FontWeight.w700)),
        content: SizedBox(
          width: 720,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                Text(tr.edHelpText, style: inter(14, color: Palco.secondary)),
                Wrap(
                  spacing: 18,
                  runSpacing: 8,
                  children: [
                    for (final (color, name) in [
                      (Palco.good, tr.edLegendSure),
                      (Palco.dim, tr.edLegendUnsure),
                      (handColor, tr.edLegendHand),
                      (Palco.amber, tr.edLegendGolden),
                      for (final r in Recognised.values)
                        (recognisedLook(r).$1, recognisedLook(r).$2),
                    ])
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          Container(width: 12, height: 12, color: color),
                          Text(name, style: inter(13)),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          StageButton(
            tr.close,
            primary: true,
            autofocus: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
    if (mounted) _focus.requestFocus();
  }

  Widget _overview(EditorData data, NoteSheet sheet) => LayoutBuilder(
    builder: (context, box) => GestureDetector(
      onTapDown: (e) => _goTo(e.localPosition.dx / box.maxWidth * sheet.total),
      child: CustomPaint(
        size: box.biggest,
        painter: OverviewPainter(
          _view,
          data,
          sheet,
          _t,
          locked: sheet.corrected,
        ),
      ),
    ),
  );

  Widget _roll(EditorData data, NoteSheet sheet) => LayoutBuilder(
    builder: (context, box) {
      _size = box.biggest;
      _follow();
      return Listener(
        onPointerDown: _down,
        onPointerMove: _move,
        onPointerUp: _up,
        onPointerHover: _hover,
        onPointerSignal: _wheel,
        child: MouseRegion(
          cursor: _cursor,
          child: DecoratedBox(
            decoration: BoxDecoration(color: Palco.surface),
            child: CustomPaint(
              key: const ValueKey('editor-roll'),
              size: box.biggest,
              painter: EditorPainter(
                view: _view,
                data: data,
                sheet: sheet,
                options: _options,
                now: _t,
                locked: sheet.corrected,
                songKey: _key,
                selection: _selection,
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _check(String label, bool on, void Function(bool) set) => InkWell(
    canRequestFocus: false,
    borderRadius: BorderRadius.circular(8),
    onTap: () => _option(() => set(!on)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Icon(
            on
                ? Icons.check_box_rounded
                : Icons.check_box_outline_blank_rounded,
            size: 18,
            color: on ? Palco.coral : Palco.secondary,
          ),
          Text(label, style: inter(13)),
        ],
      ),
    ),
  );

  Widget _controls(EditorData data) {
    final o = _options;
    final names = noteNames();
    final key = _key == null
        ? null
        : '${names[_key!.root]} ${_key!.minor ? tr.edMinor : tr.edMajor}';
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        spacing: 8,
        children: [
          IconButton.filled(
            tooltip: _playing ? tr.pause : tr.edPlay,
            onPressed: data.silent == null ? _toggle : null,
            icon: Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            ),
          ),
          SizedBox(
            width: 92,
            child: Text(
              '${clock(_t)} / ${clock(_sheet!.total)}',
              style: inter(13, weight: FontWeight.w600),
            ),
          ),
          DropdownButton<double>(
            value: _speeds.contains(o.speed) ? o.speed : 1,
            underline: const SizedBox(),
            dropdownColor: Palco.raised,
            items: [
              for (final s in _speeds)
                DropdownMenuItem(
                  value: s,
                  child: Text(
                    tr.edSpeed(percent(s)),
                    style: inter(13, color: Palco.text),
                  ),
                ),
            ],
            onChanged: (s) {
              _option(() => o.speed = s!);
              _editor!.setSpeed(speed: s!);
              _focus.requestFocus();
            },
          ),
          if (!data.outside) _small(tr.edNextDoubt, () => _nextDoubt(1)),
          _check(
            data.hasVoice ? tr.edVoice : tr.edWhole,
            o.voice,
            (v) => o.voice = v,
          ),
          _check(tr.edNotes, o.notes, (v) => o.notes = v),
          if (data.hasMusic) _check(tr.edMusic, o.music, (v) => o.music = v),
          const SizedBox(width: 6),
          if (!data.outside) ...[
            _check(tr.edDoubts, o.doubts, (v) => o.doubts = v),
            _check(tr.edRecognised, o.recognised, (v) => o.recognised = v),
          ],
          if (data.hasVoice) _check(tr.edVolume, o.volume, (v) => o.volume = v),
          _check(
            key == null ? tr.edScale : tr.edScaleOf(key),
            o.scale,
            (v) => o.scale = v,
          ),
        ],
      ),
    );
  }

  /// A nota escolhida, com o que dá para fazer nela.
  Widget _chosen(EditorData data, NoteSheet sheet) {
    final n = sheet.note;
    final message = _message == null
        ? null
        : Text(_message!, style: inter(13, color: Palco.amber));
    if (n == null) {
      return Align(
        alignment: Alignment.topLeft,
        child:
            message ??
            Text(tr.edIntro, style: inter(13, color: Palco.secondary)),
      );
    }
    final doubt = doubtOf(data, n);
    final options = doubt != null && !sheet.corrected
        ? doubt.options
        : const <int>[];
    String at(double t) => decimal(t, 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            spacing: 8,
            children: [
              Text(
                '${noteName(n.pitch)}  ·  ${at(n.start)}–${at(n.end)} s'
                '  (${(n.length * 1000).round()} ms)',
                style: inter(13, weight: FontWeight.w600),
              ),
              SizedBox(
                width: 110,
                height: 34,
                child: TextField(
                  controller: _text,
                  focusNode: _textFocus,
                  style: inter(14),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: tr.edSyllable,
                    border: const OutlineInputBorder(),
                    enabledBorder: softBorder,
                  ),
                  onTapOutside: (_) => _setText(),
                  onEditingComplete: _setText,
                ),
              ),
              _check(tr.edWordEnd, n.wordEnd, (v) {
                _edit(() {
                  n.wordEnd = v;
                  return null;
                });
              }),
              if (sheet.selected > 0)
                _check(tr.edLineStart, n.lineStart, (v) {
                  _edit(() {
                    n.lineStart = v;
                    return null;
                  });
                }),
              DropdownButton<BoxKind>(
                value: n.kind,
                underline: const SizedBox(),
                dropdownColor: Palco.raised,
                items: [
                  for (final (kind, name) in [
                    (BoxKind.normal, tr.edNormal),
                    (BoxKind.golden, tr.edGolden),
                    (BoxKind.freestyle, tr.edFreestyle),
                    (BoxKind.rap, tr.edRap),
                  ])
                    DropdownMenuItem(
                      value: kind,
                      child: Text(name, style: inter(13, color: Palco.text)),
                    ),
                ],
                onChanged: (k) {
                  _edit(() {
                    n.kind = k!;
                    return null;
                  });
                  _focus.requestFocus();
                },
              ),
              _small(tr.edHear, _hearNote),
              for (final (name, by) in [
                (tr.edSemitoneDown, -1),
                (tr.edSemitoneUp, 1),
                (tr.edOctaveDown, -12),
                (tr.edOctaveUp, 12),
              ])
                _small(
                  name,
                  () => _edit(() {
                    n.pitch += by;
                    return null;
                  }),
                ),
            ],
          ),
        ),
        if (message != null)
          message
        else if (options.isNotEmpty)
          Row(
            spacing: 8,
            children: [
              Text(tr.edOptions, style: inter(13, color: Palco.secondary)),
              for (final (i, p) in options.indexed)
                _small(
                  '${String.fromCharCode(65 + i)}: ${noteName(p)}'
                  '${p == n.pitch ? ' ✓' : ''}',
                  () => unawaited(_choose(doubt!, p)),
                ),
              if (doubt!.chosen != null)
                _small(tr.edOwn, () => unawaited(_choose(doubt, null))),
            ],
          )
        else if (doubt != null && doubt.reasons.isNotEmpty)
          Text(
            tr.edCheck(doubt.reasons.map(_reason).join(', ')),
            style: inter(13, color: Palco.secondary),
          ),
      ],
    );
  }

  void _setText() {
    final n = _sheet?.note;
    final text = _text.text.trim();
    if (n == null || !_textFocus.hasFocus) return;
    _focus.requestFocus();
    _edit(() {
      n.text = text.isEmpty ? '~' : text;
      return null;
    });
  }

  static String _reason(DoubtReason r) => switch (r) {
    DoubtReason.guessed => tr.edGuessed,
    DoubtReason.placement => tr.edPlacement,
    DoubtReason.octave => tr.edOctave,
    DoubtReason.unsure => tr.edUnsure,
  };
}
