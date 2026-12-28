import 'dart:math' as math;

import '../src/rust/api/create.dart';
import '../texts.dart';

/// Uma nota enquanto é mexida.
class Note {
  Note(this.start, this.end, this.pitch, this.text, this.kind);

  Note.of(NoteBox b)
    : start = b.start,
      end = b.end,
      pitch = b.pitch,
      text = b.text,
      kind = b.kind,
      wordEnd = b.wordEnd,
      lineStart = b.lineStart;

  double start;
  double end;

  /// Semitons, 0 = dó central.
  int pitch;

  /// "~" continua a sílaba anterior.
  String text;
  BoxKind kind;
  bool wordEnd = false;
  bool lineStart = false;

  /// Tem altura: não é freestyle nem rap.
  bool get sung => kind == BoxKind.normal || kind == BoxKind.golden;

  double get length => end - start;

  Note copy() => Note(start, end, pitch, text, kind)
    ..wordEnd = wordEnd
    ..lineStart = lineStart;

  NoteBox get box => NoteBox(
    start: start,
    end: end,
    pitch: pitch,
    text: text,
    kind: kind,
    wordEnd: wordEnd,
    lineStart: lineStart,
  );

  /// Mesmo lugar (ms), altura, texto e tipo = a mesma nota.
  String get id =>
      '${start.toStringAsFixed(3)}|${end.toStringAsFixed(3)}|$pitch|$text|${kind.index}';

  String get _all => '$id|$wordEnd|$lineStart';
}

double _ms(double x) => (x * 1000).roundToDouble() / 1000;

/// Um trecho copiado, só a forma, para comparar com outra parte da música. Sozinho não muda nada.
class Mask {
  Mask(List<Note> from) : _first = from.first.copy() {
    shape = [for (final n in from) n.copy()];
    pitch = _original = _first.pitch;
  }

  final Note _first;
  late final List<Note> shape;

  /// Onde a primeira nota dela está; `null` = ainda não colada.
  double? at;
  late int pitch;
  late int _original;

  /// A âncora vale só no tempo: as alturas ficam as copiadas.
  bool keepPitch = false;

  List<Note> get notes {
    final t = at;
    if (t == null) return const [];
    final up = (keepPitch ? _original : pitch) - _first.pitch;
    return [
      for (final n in shape)
        Note(
          t + n.start - _first.start,
          t + n.end - _first.start,
          n.pitch + up,
          n.text,
          n.kind,
        ),
    ];
  }

  void raise(int by) {
    pitch += by;
    _original += by;
  }
}

/// As notas da música no editor, com desfazer. Toda função que recusa devolve o motivo.
class NoteSheet {
  NoteSheet(List<NoteBox> notes, List<NoteBox> program, this.total)
    : notes = [for (final n in notes) Note.of(n)],
      program = [for (final n in program) Note.of(n)] {
    _programIds = {for (final n in this.program) n.id};
  }

  static const minimum = .04;
  static const _undoLimit = 300;

  List<Note> notes;

  /// As do programa, antes da mão.
  final List<Note> program;
  late final Set<String> _programIds;
  final double total;

  /// -1 = nenhuma.
  int selected = -1;

  /// As da seleção em caixa.
  Set<int> group = {};
  Mask? mask;
  final _undo = <List<Note>>[];
  final _redo = <List<Note>>[];

  Note? get note =>
      selected >= 0 && selected < notes.length ? notes[selected] : null;

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  /// Nenhuma nota do programa é assim: a mão mudou ou criou.
  bool byHand(Note n) => !_programIds.contains(n.id);

  bool get corrected =>
      notes.length != program.length ||
      [for (var i = 0; i < notes.length; i++) i]
          .any((i) => notes[i]._all != program[i]._all);

  /// As do programa que a mão mudou ou apagou.
  Iterable<Note> get replaced {
    final here = {for (final n in notes) n.id};
    return program.where((n) => !here.contains(n.id));
  }

  List<Note> snapshot() => [for (final n in notes) n.copy()];

  bool _changed(List<Note> before) =>
      before.length != notes.length ||
      [for (var i = 0; i < notes.length; i++) i]
          .any((i) => notes[i]._all != before[i]._all);

  /// Guarda o ponto de antes, para desfazer. Falso = nada mudou.
  bool commit(List<Note> before) {
    if (!_changed(before)) return false;
    _undo.add(before);
    if (_undo.length > _undoLimit) _undo.removeAt(0);
    _redo.clear();
    return true;
  }

  bool undo() => _swap(_undo, _redo);
  bool redo() => _swap(_redo, _undo);

  bool _swap(List<List<Note>> from, List<List<Note>> to) {
    if (from.isEmpty) return false;
    to.add(snapshot());
    notes = from.removeLast();
    group = {};
    if (selected >= notes.length) selected = notes.length - 1;
    return true;
  }

  /// O espaço livre em volta da nota [i].
  (double, double) room(int i) => (
    i > 0 ? notes[i - 1].end : 0,
    i + 1 < notes.length ? notes[i + 1].start : total,
  );

  /// Leva a nota para [start], sem passar por cima das vizinhas.
  void moveTo(int i, double start, double length) {
    final (left, right) = room(i);
    final n = notes[i];
    n.start = _ms(math.max(left, math.min(start, right - length)));
    n.end = _ms(n.start + length);
  }

  void startAt(int i, double t) {
    final n = notes[i];
    n.start = _ms(math.min(math.max(t, room(i).$1), n.end - minimum));
  }

  void endAt(int i, double t) {
    final n = notes[i];
    n.end = _ms(math.max(math.min(t, room(i).$2), n.start + minimum));
  }

  /// Divide a escolhida em [at], se ele cair nela, ou no meio.
  String? split(double at) {
    final n = note!;
    if (n.length < 2 * minimum) return tr.edTooShort;
    final inside = at > n.start + minimum && at < n.end - minimum;
    final middle = _ms(inside ? at : (n.start + n.end) / 2);
    notes.insert(
      selected + 1,
      n.copy()
        ..start = middle
        ..text = '~'
        ..lineStart = false,
    );
    n
      ..end = middle
      ..wordEnd = false;
    return null;
  }

  static String _joined(String a, String b) {
    final text = '${a == '~' ? '' : a}${b == '~' ? '' : b}';
    return text.isEmpty ? '~' : text;
  }

  /// Fica a altura da escolhida.
  String? joinNext() {
    if (selected + 1 >= notes.length) return tr.edIsLast;
    final n = note!, next = notes[selected + 1];
    if (next.lineStart) return tr.edNextPhrase;
    n
      ..text = _joined(n.text, next.text)
      ..end = next.end
      ..wordEnd = next.wordEnd;
    notes.removeAt(selected + 1);
    return null;
  }

  /// Fica a altura da escolhida.
  String? joinPrevious() {
    if (selected == 0) return tr.edIsFirst;
    final n = note!, before = notes[selected - 1];
    if (n.lineStart) return tr.edThisPhrase;
    n
      ..text = _joined(before.text, n.text)
      ..start = before.start
      ..lineStart = before.lineStart;
    notes.removeAt(--selected);
    return null;
  }

  String? remove() {
    if (notes.length == 1) return tr.edNeedsOne;
    final n = note!;
    final next = selected + 1 < notes.length ? notes[selected + 1] : null;
    final before = selected > 0 ? notes[selected - 1] : null;
    if (n.lineStart) next?.lineStart = true;
    final wordGoesOn = next != null && !next.lineStart && next.text == '~';
    if (n.wordEnd && !wordGoesOn) before?.wordEnd = true;
    // A continuação herda a sílaba.
    if (next != null && n.text != '~' && next.text == '~') next.text = n.text;
    notes.removeAt(selected);
    if (selected >= notes.length) selected = notes.length - 1;
    return null;
  }

  /// Uma nota nova de 0,3 s, ou até a próxima.
  String? insert(double t, int pitch) {
    var i = notes.indexWhere((n) => n.start > t);
    if (i < 0) i = notes.length;
    final start = _ms(i > 0 ? math.max(t, notes[i - 1].end) : math.max(t, 0));
    final right = i < notes.length ? notes[i].start : total;
    final end = _ms(math.min(start + .3, right));
    if (end - start < minimum) return tr.edNoRoom;
    notes.insert(
      i,
      Note(start, end, pitch, '~', BoxKind.normal)..wordEnd = true,
    );
    selected = i;
    return null;
  }

  /// Volta só esta caixa do programa: as que ocupam o lugar dela saem ou encolhem.
  void restore(Note original) {
    double away(Note n) => math.max(
      0,
      math.max(n.start, original.start) - math.min(n.end, original.end),
    );
    // A mesma sílaba, já mudada à mão e a até 1 s: é ela que volta, não uma segunda.
    Note? same;
    if (original.text != '~') {
      for (final n in notes) {
        if (!byHand(n) || n.text != original.text || away(n) > 1) continue;
        if (same == null || away(n) < away(same)) same = n;
      }
    }
    final out = <Note>[];
    for (final n in notes) {
      if (identical(n, same)) continue;
      final over =
          math.min(n.end, original.end) - math.max(n.start, original.start);
      if (over > 0 && over >= .5 * n.length) continue;
      if (over > 0) {
        n.start < original.start
            ? n.end = original.start
            : n.start = original.end;
      }
      if (n.length >= minimum) out.add(n);
    }
    var at = out.indexWhere((n) => n.start >= original.end);
    if (at < 0) at = out.length;
    out.insert(at, original.copy());
    // Apagada a primeira da frase, a seguinte tinha virado o começo: deixa de ser.
    if (original.lineStart && at + 1 < out.length) {
      final next = out[at + 1];
      final was = program.where((n) => n.id == next.id).firstOrNull;
      if (was != null) next.lineStart = was.lineStart;
    }
    notes = out;
    selected = at;
  }

  /// A seleção vira máscara; a primeira nota é a âncora.
  int copyMask() {
    final picked = [for (final i in group.toList()..sort()) notes[i]];
    if (picked.isNotEmpty) mask = Mask(picked);
    group = {};
    return picked.length;
  }

  /// Aplica as alturas da máscara, e as durações se [times]. Devolve em quantas notas.
  int applyMask({required bool times}) {
    final shape = mask?.notes ?? const [];
    if (shape.isEmpty) return 0;
    var first = notes.indexWhere((n) => n.end > shape[0].start + minimum / 2);
    if (first < 0) return 0;
    double off(int i) => i < notes.length
        ? (notes[i].start - shape[0].start).abs()
        : double.infinity;
    if (off(first) > off(first + 1)) first++;
    final count = math.min(shape.length, notes.length - first);
    for (var k = 0; k < count; k++) {
      final n = notes[first + k]..pitch = shape[k].pitch;
      if (!times) continue;
      n
        ..start = _ms(shape[k].start)
        ..end = _ms(shape[k].end);
    }
    if (times) {
      // Sem sobrepor: cada uma começa depois da anterior.
      final last = math.min(first + count, notes.length - 1);
      for (var i = math.max(1, first); i <= last; i++) {
        final n = notes[i], left = notes[i - 1].end;
        if (n.start < left) n.start = _ms(left);
        if (n.length < minimum) n.end = _ms(n.start + minimum);
      }
    }
    return count;
  }
}

/// O tom que mais se parece com o tempo cantado em cada uma das 12 notas (perfis de Krumhansl-Kessler).
class SongKey {
  const SongKey._(this.root, this.minor);

  final int root;
  final bool minor;

  static const _major = [
    6.35, 2.23, 3.48, 2.33, 4.38, 4.09, //
    2.52, 5.19, 2.39, 3.66, 2.29, 2.88,
  ];
  static const _minor = [
    6.33, 2.68, 3.52, 5.38, 2.60, 3.53, //
    2.54, 4.75, 3.98, 2.69, 3.34, 3.17,
  ];

  bool has(int pitch) =>
      (minor ? const {0, 2, 3, 5, 7, 8, 10} : const {0, 2, 4, 5, 7, 9, 11})
          .contains((pitch - root) % 12);

  static SongKey? of(Iterable<Note> notes) {
    final time = List.filled(12, 0.0);
    for (final n in notes) {
      if (n.sung) time[n.pitch % 12] += n.length;
    }
    if (time.every((t) => t <= 0)) return null;
    double mean(List<double> x) => x.reduce((a, b) => a + b) / 12;
    double alike(List<double> profile, int root) {
      final (mt, mp) = (mean(time), mean(profile));
      var both = 0.0, tt = 0.0, pp = 0.0;
      for (var i = 0; i < 12; i++) {
        final t = time[i] - mt, p = profile[(i - root) % 12] - mp;
        both += t * p;
        tt += t * t;
        pp += p * p;
      }
      return tt == 0 ? 0 : both / math.sqrt(tt * pp);
    }

    var best = const SongKey._(0, false), top = -2.0;
    for (final minor in [false, true]) {
      for (var root = 0; root < 12; root++) {
        final a = alike(minor ? _minor : _major, root);
        if (a > top) (best, top) = (SongKey._(root, minor), a);
      }
    }
    return best;
  }
}
