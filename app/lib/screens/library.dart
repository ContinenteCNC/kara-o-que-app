import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/library.dart';
import '../theme.dart';
import '../widgets.dart';

enum _Filter {
  all('Todas'),
  ready('Prontas'),
  duets('Duetos'),
  neverSung('Nunca cantadas'),
  withRecord('Com recorde');

  const _Filter(this.label);

  final String label;

  bool accepts(SongCard s) => switch (this) {
    all => true,
    ready => s.canSing,
    duets => s.duet,
    neverSung => !s.sung,
    withRecord => s.record != null,
  };
}

extension on SongCard {
  bool get canSing =>
      situation == Situation.ready || situation == Situation.noSplit;
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.onPick, required this.onBack});

  final void Function(SongCard) onPick;
  final VoidCallback onBack;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const _rowHeight = 60.0;

  /// Última música escolhida: a lista volta nela.
  static String? _lastTxt;

  Library? _data;
  Object? _error;
  List<SongCard> _shown = const [];
  int _selected = 0;
  _Filter _filter = _Filter.all;
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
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
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// Refaz a lista com o filtro e a busca: todas as palavras, em qualquer ordem, sem acentos.
  void _refresh() {
    final words = fold(text: _search.text)
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    _shown = [
      for (final s in _data?.songs ?? const <SongCard>[])
        if (_filter.accepts(s) && words.every(s.key.contains)) s,
    ];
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
    final top = _selected * _rowHeight;
    final low = top + _rowHeight - view.viewportDimension;
    final to = view.pixels.clamp(low < 0 ? 0.0 : low, top);
    view.jumpTo(to.clamp(0, view.maxScrollExtent).toDouble());
  }

  void _open([int? index]) {
    if (index != null) setState(() => _selected = index);
    final song = _shown.elementAtOrNull(_selected);
    if (song == null) return;
    if (!song.canSing) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            song.situation == Situation.broken
                ? 'O .txt desta música tem um erro e não abre.'
                : 'O áudio desta música não está na pasta dela.',
          ),
        ),
      );
      return;
    }
    _lastTxt = song.txt;
    widget.onPick(song);
  }

  void _escape() {
    if (_search.text.isEmpty) {
      widget.onBack();
    } else {
      _search.clear();
      setState(_refresh);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      final (title, detail) = problemText(_error!);
      return Glow(child: Notice(title, detail: detail));
    }
    final data = _data;
    if (data == null) {
      return const Glow(child: Notice('Procurando as músicas…', busy: true));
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
      },
      child: StagePage(
        keys: const [
          ('↑ ↓', 'escolher'),
          ('Enter', 'abrir'),
          ('Ctrl+F', 'buscar'),
          ('Esc', 'voltar'),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Biblioteca', style: sora(36, FontWeight.w800)),
            const SizedBox(height: 20),
            TextField(
              controller: _search,
              focusNode: _searchFocus,
              autofocus: true,
              style: inter(15, color: Palco.text),
              onChanged: (_) => setState(_refresh),
              decoration: InputDecoration(
                hintText:
                    'Buscar por título, artista ou trecho da letra (Ctrl+F)',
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
            Wrap(
              spacing: 10,
              children: [for (final f in _Filter.values) _chip(f)],
            ),
            const SizedBox(height: 16),
            Expanded(child: _table(data)),
          ],
        ),
      ),
    );
  }

  Widget _chip(_Filter f) {
    final on = f == _filter;
    final count = _data!.songs.where(f.accepts).length;
    return Material(
      color: on ? Palco.coral : Palco.veil(.05),
      shape: StadiumBorder(
        side: on ? BorderSide.none : BorderSide(color: Palco.veil(.12)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => setState(() {
          _filter = f;
          _refresh();
        }),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(
            '${f.label}  $count',
            style: inter(
              13,
              weight: FontWeight.w600,
              color: on ? Palco.background : Palco.text,
            ),
          ),
        ),
      ),
    );
  }

  Widget _table(Library data) {
    if (data.songs.isEmpty) {
      return Notice(
        'Nenhuma música ainda',
        detail:
            'Ponha músicas do UltraStar (.txt e áudio) em:\n${data.folders.join('\n')}',
        action: StageButton('Procurar de novo', onPressed: _load),
      );
    }
    if (_shown.isEmpty) return const Notice('Nenhuma música encontrada');
    final head = inter(12, weight: FontWeight.w600, color: Palco.secondary);
    return Panel(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: _columns(
              Text('MÚSICA', style: head),
              Text('DURAÇÃO', style: head),
              Text('RECORDE', style: head),
              Text('SITUAÇÃO', style: head),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              itemExtent: _rowHeight,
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
      Situation.ready => ('Pronta', Palco.good),
      Situation.noSplit => ('Sem voz separada', Palco.amber),
      Situation.noAudio => ('Sem áudio', Palco.bad),
      Situation.broken => ('Erro no .txt', Palco.bad),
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
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.title,
                  style: inter(15, weight: FontWeight.w600, color: Palco.text),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  s.duet ? '${s.artist} · dueto' : s.artist,
                  style: inter(13, color: Palco.secondary),
                  overflow: TextOverflow.ellipsis,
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
                Text(label, style: inter(13, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
