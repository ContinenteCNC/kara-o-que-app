import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api.dart';
import '../src/rust/api/recordings.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';

/// Filtro por cantor: todos, um deles, ou as sessões sem cantor.
sealed class SingerFilter {
  const SingerFilter();

  /// Opções para esta lista de cantores (`null` = sem cantor).
  static List<(SingerFilter, String)> options(Iterable<String?> singers) {
    final names = singers.whereType<String>().toSet().toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [
      (const Everyone(), tr.everyone),
      for (final n in names) (OneSinger(n), n),
      if (singers.contains(null)) (const OneSinger(null), tr.noSinger),
    ];
  }

  bool accepts(String? singer);
}

class Everyone extends SingerFilter {
  const Everyone();

  @override
  bool accepts(String? singer) => true;
}

class OneSinger extends SingerFilter {
  const OneSinger(this.name);

  final String? name;

  @override
  bool accepts(String? singer) => singer == name;

  @override
  bool operator ==(Object other) => other is OneSinger && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

class RecordingsScreen extends StatefulWidget {
  const RecordingsScreen({
    super.key,
    required this.singer,
    required this.onOpen,
    required this.onBack,
  });

  /// Cantor da vez: a lista abre nele (ninguém ainda = todos).
  final String? singer;
  final void Function(String json) onOpen;
  final VoidCallback onBack;

  @override
  State<RecordingsScreen> createState() => _RecordingsScreenState();
}

class _RecordingsScreenState extends State<RecordingsScreen> {
  /// Filtro e gravação abertos por último: a lista volta neles.
  static SingerFilter? _lastFilter;
  static String? _lastJson;

  List<RecordingCard>? _all;
  Object? _error;
  late SingerFilter _filter =
      _lastFilter ??
      (widget.singer == null ? const Everyone() : OneSinger(widget.singer));
  int _selected = 0;

  List<RecordingCard> get _shown => [
    for (final r in _all!)
      if (_filter.accepts(r.singer)) r,
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final all = await listRecordings();
      if (!mounted) return;
      setState(() {
        _all = all;
        if (!all.any((r) => _filter.accepts(r.singer))) {
          _filter = const Everyone();
        }
        final at = _shown.indexWhere((r) => r.json == _lastJson);
        _selected = at < 0 ? 0 : at;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _pick(SingerFilter f) => setState(() {
    _lastFilter = _filter = f;
    _selected = 0;
  });

  void _turn(int by) {
    final options = SingerFilter.options(_all!.map((r) => r.singer));
    final at = options.indexWhere((o) => o.$1 == _filter);
    _pick(options[(at + by) % options.length].$1);
  }

  void _open(int i) {
    final r = _shown[i];
    // Sem a música ainda há o que fazer (`openRecording`); sem a voz, não.
    if (r.problem case final problem? when !_songLost(r)) {
      final (title, detail) = textOf(problem);
      tell(context, '$title. $detail');
      return;
    }
    _lastJson = r.json;
    widget.onOpen(r.json);
  }

  bool _songLost(RecordingCard r) =>
      r.problem == Problem.musicMissing || r.problem == Problem.brokenSong;

  Future<void> _delete() async {
    final shown = _shown;
    if (shown.isEmpty) return;
    final r = shown[_selected];
    final yes = await confirm(
      context,
      title: tr.deleteRecording,
      detail: tr.deleteRecordingDetail(r.title, when(r.startedAt)),
      yes: tr.delete,
    );
    if (!yes) return;
    try {
      await deleteRecording(json: r.json);
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
    if (!mounted) return;
    // A lista fica na mesma altura.
    _lastJson = shown.elementAtOrNull(_selected + 1)?.json;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      final (title, detail) = problemText(error);
      return Glow(child: Notice(title, detail: detail));
    }
    final all = _all;
    if (all == null) return const Glow(child: SizedBox.expand());
    SingleActivator on(LogicalKeyboardKey key) =>
        SingleActivator(key, includeRepeats: false);
    return CallbackShortcuts(
      bindings: {
        on(LogicalKeyboardKey.arrowLeft): () => _turn(-1),
        on(LogicalKeyboardKey.arrowRight): () => _turn(1),
        on(LogicalKeyboardKey.delete): _delete,
        on(LogicalKeyboardKey.escape): widget.onBack,
      },
      child: StagePage(
        keys: [
          ('↑ ↓', tr.keyChoose),
          ('← →', tr.keySinger),
          ('Enter', tr.keyListen),
          ('Delete', tr.keyDelete),
          ('Esc', tr.keyBack),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.sectionRecordings, style: sora(36, FontWeight.w800)),
            const SizedBox(height: 16),
            if (all.isNotEmpty)
              Chips(
                SingerFilter.options(all.map((r) => r.singer)),
                value: _filter,
                onChanged: _pick,
              ),
            const SizedBox(height: 16),
            Expanded(child: _table(_shown)),
          ],
        ),
      ),
    );
  }

  Widget _table(List<RecordingCard> shown) {
    if (shown.isEmpty) {
      // O foco mantém as teclas da tela funcionando.
      return Focus(
        autofocus: true,
        child: Notice(tr.noRecordings, detail: tr.noRecordingsDetail),
      );
    }
    final soft = inter(14, color: Palco.secondary);
    return Panel(
      padding: const EdgeInsets.all(10),
      child: StageList(
        count: shown.length,
        selected: _selected,
        onSelect: (i) => setState(() => _selected = i),
        onOpen: _open,
        row: (i) {
          final r = shown[i];
          return Row(
            spacing: 14,
            children: [
              Expanded(child: SongName(r.title, r.artist)),
              SizedBox(
                width: 130,
                child: Text(
                  r.singer ?? tr.noSinger,
                  style: soft,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 140, child: Text(when(r.startedAt), style: soft)),
              SizedBox(
                width: 190,
                child: Text(
                  [
                    if (r.points case final p?) points(p),
                    if (r.tone != 0) tr.toneShort(signed(r.tone)),
                    if (r.speed != 100) tr.speedShort('${r.speed}'),
                  ].join(' · '),
                  style: inter(14, color: Palco.amber),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(
                width: 130,
                child: r.problem == null
                    ? Text(tr.sungFor(clock(r.sungSeconds)), style: soft)
                    : _songLost(r)
                    ? Tooltip(
                        message: tr.lostTip,
                        child: Text(
                          tr.lostSong,
                          style: inter(14, color: Palco.amber),
                        ),
                      )
                    : Text(tr.cantOpen, style: inter(14, color: Palco.bad)),
              ),
            ],
          );
        },
      ),
    );
  }
}
