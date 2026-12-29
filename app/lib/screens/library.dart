import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api/library.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'scale.dart';

enum _Filter {
  all,
  ready,
  duets,
  neverSung,
  withRecord,
  exercises;

  String get label => switch (this) {
    all => tr.filterAll,
    ready => tr.filterReady,
    duets => tr.filterDuets,
    neverSung => tr.filterNever,
    withRecord => tr.filterRecord,
    exercises => tr.filterExercises,
  };

  bool accepts(SongCard s) => switch (this) {
    all => true,
    ready => s.canSing,
    duets => s.duet,
    neverSung => !s.sung,
    withRecord => s.record != null,
    exercises => s.situation == Situation.exercise,
  };
}

/// Onde a busca achou a música, do mais ao menos importante.
enum _Match { titleStart, titleWord, name, lyrics }

final _notWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

extension on SongCard {
  /// `null` = falta alguma das palavras.
  _Match? match(List<String> words) {
    if (words.isEmpty || titleKey.startsWith(words.join(' '))) {
      return _Match.titleStart;
    }
    final title = titleKey.split(_notWord);
    if (words.every((w) => title.any((t) => t.startsWith(w)))) {
      return _Match.titleWord;
    }
    bool named(String w) => titleKey.contains(w) || artistKey.contains(w);
    if (words.every(named)) return _Match.name;
    return words.every((w) => named(w) || lyricsKey.contains(w))
        ? _Match.lyrics
        : null;
  }

  /// A frase da letra com mais palavras da busca, se a música só foi achada por ela.
  String? found(List<String> words) {
    if (match(words) != _Match.lyrics) return null;
    var (best, most) = ('', 0);
    for (final line in lyrics.split('\n')) {
      final key = fold(text: line);
      final n = words.where(key.contains).length;
      if (n > most) (best, most) = (line.trim(), n);
    }
    return most > 0 ? '“$best”' : null;
  }

  bool get canSing =>
      situation == Situation.ready ||
      situation == Situation.noSplit ||
      situation == Situation.exercise;
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.onPick,
    required this.onAdd,
    required this.onEdit,
  });

  final void Function(SongCard) onPick;

  /// Adicionar músicas: baixar prontas ou criar.
  final VoidCallback onAdd;

  /// Editar as notas: as de uma criada aqui, ou uma versão editada de qualquer outra.
  final void Function(SongCard) onEdit;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const _rowHeight = 60.0;

  /// O que as achadas só pela letra têm a mais, para o trecho.
  static const _foundHeight = 18.0;

  /// Última música escolhida: a lista volta nela.
  static String? _lastTxt;

  Library? _data;
  Object? _error;
  List<SongCard> _shown = const [];
  int _selected = 0;
  _Filter _filter = _Filter.all;

  /// No gerador de escalas.
  bool _scale = false;

  /// Escala recém-criada: abre sozinha quando a lista voltar.
  String? _openWhenLoaded;
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
    songsChanged.addListener(_load);
  }

  @override
  void dispose() {
    songsChanged.removeListener(_load);
    _search.dispose();
    _searchFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await listSongs();
      if (!mounted) return;
      setState(() {
        _data = data;
        _refresh();
        final last = _shown.indexWhere((s) => s.txt == _lastTxt);
        _selected = last < 0 ? 0 : last;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
      final created = _openWhenLoaded;
      _openWhenLoaded = null;
      if (created != null) {
        final at = _shown.indexWhere((s) => s.txt == created);
        if (at >= 0) _open(at);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// Procurando de novo nas pastas, a pedido.
  bool _updating = false;

  /// Lê as pastas de novo, sem mexer na busca, no filtro nem na música escolhida.
  Future<void> _update() async {
    if (_updating) return;
    _lastTxt = _shown.elementAtOrNull(_selected)?.txt ?? _lastTxt;
    final had = {for (final s in _data!.songs) s.txt};
    setState(() => _updating = true);
    // Rápido demais, pareceria que nada aconteceu.
    await (
      _load(),
      Future<void>.delayed(const Duration(milliseconds: 500)),
    ).wait;
    if (!mounted) return;
    setState(() => _updating = false);
    if (_error != null) return;
    final fresh = _data!.songs.where((s) => !had.contains(s.txt)).length;
    tell(context, fresh == 0 ? tr.noNewSongs : tr.newSongs('$fresh'));
  }

  /// Daqui em diante, na lista, as achadas só pela letra.
  int _firstFound = 0;

  double _heightOf(int i) =>
      i < _firstFound ? _rowHeight : _rowHeight + _foundHeight;

  /// As palavras da busca, sem acentos.
  List<String> _words = const [];

  /// Refaz a lista com o filtro e a busca: todas as palavras, em qualquer ordem. Primeiro as que têm o texto no
  /// título, depois no artista e por último as achadas só pela letra; em cada grupo, a ordem de sempre.
  void _refresh() {
    _words = fold(text: _search.text)
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final groups = <_Match, List<SongCard>>{};
    for (final s in _data?.songs ?? const <SongCard>[]) {
      if (!_filter.accepts(s)) continue;
      if (s.match(_words) case final m?) (groups[m] ??= []).add(s);
    }
    _shown = [for (final m in _Match.values) ...?groups[m]];
    _firstFound = _shown.length - (groups[_Match.lyrics]?.length ?? 0);
    _selected = 0;
  }

  void _move(int by, {bool wrap = false}) {
    if (_shown.isEmpty) return;
    final to = _selected + by;
    setState(() {
      _selected = wrap
          ? to % _shown.length
          : to.clamp(0, _shown.length - 1).toInt();
    });
    _reveal();
  }

  void _reveal() {
    if (!_scroll.hasClients) return;
    final view = _scroll.position;
    final found = math.max(0, _selected - _firstFound);
    final top = _selected * _rowHeight + found * _foundHeight;
    final low = top + _heightOf(_selected) - view.viewportDimension;
    final to = view.pixels.clamp(low < 0 ? 0.0 : low, top);
    view.jumpTo(to.clamp(0, view.maxScrollExtent).toDouble());
  }

  void _open([int? index]) {
    if (index != null) setState(() => _selected = index);
    final song = _shown.elementAtOrNull(_selected);
    if (song == null) return;
    if (!song.canSing) {
      tell(
        context,
        song.situation == Situation.broken ? tr.songBroken : tr.songNoAudio,
      );
      return;
    }
    _lastTxt = song.txt;
    widget.onPick(song);
  }

  void _escape() {
    if (_search.text.isEmpty) return;
    _search.clear();
    setState(_refresh);
  }

  void _add() => widget.onAdd();

  void _createScale() => setState(() => _scale = true);

  @override
  Widget build(BuildContext context) {
    if (_scale) {
      void back({String? txt}) {
        setState(() {
          _scale = false;
          _data = null;
          // Todas as músicas, para a escala nova aparecer mesmo com filtro ou busca.
          _filter = _Filter.all;
          _search.clear();
          if (txt != null) _lastTxt = _openWhenLoaded = txt;
        });
        _load();
      }

      return ScaleScreen(
        onBack: () => setState(() => _scale = false),
        onDone: (txt) => back(txt: txt),
      );
    }
    if (_error != null) {
      final (title, detail) = problemText(_error!);
      return Notice(title, detail: detail);
    }
    final data = _data;
    if (data == null) {
      return Notice(tr.searchingSongs, busy: true);
    }
    SingleActivator on(LogicalKeyboardKey key) => SingleActivator(key);
    return CallbackShortcuts(
      bindings: {
        on(LogicalKeyboardKey.arrowDown): () => _move(1, wrap: true),
        on(LogicalKeyboardKey.arrowUp): () => _move(-1, wrap: true),
        on(LogicalKeyboardKey.pageDown): () => _move(6),
        on(LogicalKeyboardKey.pageUp): () => _move(-6),
        const SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
            _open,
        const SingleActivator(LogicalKeyboardKey.escape, includeRepeats: false):
            _escape,
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            _searchFocus.requestFocus,
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): _add,
        const SingleActivator(LogicalKeyboardKey.f5, includeRepeats: false):
            _update,
        const SingleActivator(LogicalKeyboardKey.keyE, control: true):
            _createScale,
      },
      child: StagePage(
        keys: [
          ('↑ ↓', tr.keyChoose),
          ('Enter', tr.keyOpen),
          ('Ctrl+F', tr.keySearch),
          ('Ctrl+N', tr.keyAddSongs),
          ('Ctrl+E', tr.keyCreateScale),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Steps(1),
            const SizedBox(height: 22),
            Row(
              children: [
                Text(tr.sectionLibrary, style: sora(36, FontWeight.w800)),
                const SizedBox(width: 10),
                // O foco fica na busca.
                ExcludeFocus(
                  child: SizedBox.square(
                    dimension: 40,
                    child: _updating
                        ? const Padding(
                            padding: EdgeInsets.all(10),
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : IconButton(
                            tooltip: tr.updateSongs,
                            onPressed: _update,
                            color: Palco.secondary,
                            icon: const Icon(Icons.sync_rounded),
                          ),
                  ),
                ),
                const Spacer(),
                StageButton(
                  tr.createScale,
                  icon: Icons.piano_rounded,
                  onPressed: _createScale,
                ),
                const SizedBox(width: 12),
                StageButton(
                  tr.addSongs,
                  icon: Icons.add_rounded,
                  onPressed: _add,
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _search,
              focusNode: _searchFocus,
              autofocus: true,
              style: inter(15, color: Palco.text),
              onChanged: (_) => setState(_refresh),
              decoration: InputDecoration(
                hintText: tr.searchHint,
                hintStyle: inter(15, color: Palco.secondary),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Palco.secondary,
                ),
                filled: true,
                fillColor: Palco.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Palco.veil(.08)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Chips(
              [
                for (final f in _Filter.values)
                  (f, '${f.label}  ${data.songs.where(f.accepts).length}'),
              ],
              value: _filter,
              onChanged: (f) => setState(() {
                _filter = f;
                _refresh();
              }),
            ),
            const SizedBox(height: 16),
            Expanded(child: _table(data)),
          ],
        ),
      ),
    );
  }

  Widget _table(Library data) {
    if (data.songs.isEmpty) {
      return Notice(
        tr.noSongs,
        detail: tr.noSongsDetail(data.folders.join('\n')),
        action: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            StageButton(tr.searchAgain, onPressed: _load),
            StageButton(tr.addSongs, primary: true, onPressed: _add),
          ],
        ),
      );
    }
    if (_shown.isEmpty) return Notice(tr.nothingFound);
    final head = inter(12, weight: FontWeight.w600, color: Palco.secondary);
    return Panel(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: _columns(
              Text(tr.colSong, style: head),
              Text(tr.colLength, style: head),
              Text(tr.colRecord, style: head),
              Text(tr.colState, style: head),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              itemExtentBuilder: (i, _) =>
                  i < _shown.length ? _heightOf(i) : null,
              itemCount: _shown.length,
              itemBuilder: (_, i) => _row(i),
            ),
          ),
        ],
      ),
    );
  }

  Widget _columns(Widget song, Widget time, Widget record, Widget state) => Row(
    children: [
      Expanded(child: song),
      SizedBox(width: 100, child: time),
      SizedBox(width: 190, child: record),
      SizedBox(width: 170, child: state),
    ],
  );

  Widget _row(int i) {
    final s = _shown[i];
    final on = i == _selected;
    final (label, color) = switch (s.situation) {
      Situation.ready => (tr.stateReady, Palco.good),
      Situation.noSplit => (tr.stateNoSplit, Palco.amber),
      Situation.exercise => (tr.stateExercise, Palco.secondary),
      Situation.noAudio => (tr.stateNoAudio, Palco.bad),
      Situation.broken => (tr.stateBroken, Palco.bad),
    };
    final record = s.record;
    return Material(
      color: on ? Palco.raised : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // O foco fica na busca; as setas andam na lista.
        canRequestFocus: false,
        onTap: () => _open(i),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                width: 3,
                color: on ? Palco.coral : Colors.transparent,
              ),
            ),
          ),
          child: _columns(
            Row(
              children: [
                Expanded(
                  child: SongName(
                    s.title,
                    s.duet ? tr.duetBy(s.artist) : s.artist,
                    found: s.found(_words),
                  ),
                ),
                if (s.created != null ||
                    s.situation == Situation.ready ||
                    s.situation == Situation.noSplit)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ExcludeFocus(
                      // O foco fica na busca.
                      child: TextButton.icon(
                        onPressed: () {
                          _lastTxt = s.txt;
                          widget.onEdit(s);
                        },
                        icon: const Icon(Icons.edit_rounded, size: 16),
                        label: Text(tr.crEditNotes),
                        style: TextButton.styleFrom(
                          foregroundColor: Palco.secondary,
                          textStyle: inter(13, weight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Text(
              s.seconds > 0 ? clock(s.seconds) : '',
              style: inter(14, color: Palco.secondary),
            ),
            record == null
                ? const SizedBox()
                : Row(
                    spacing: 6,
                    children: [
                      const Icon(
                        Icons.emoji_events_outlined,
                        size: 16,
                        color: Palco.amber,
                      ),
                      Flexible(
                        child: Text(
                          '${points(record)} ${s.recordBy ?? ''}',
                          style: inter(14, color: Palco.amber),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
            Row(
              spacing: 8,
              children: [
                CircleAvatar(radius: 4, backgroundColor: color),
                // Em alguns idiomas o estado é comprido: corta com reticências.
                Flexible(
                  child: Text(
                    label,
                    style: inter(13, color: color),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
