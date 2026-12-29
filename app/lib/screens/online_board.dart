import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../country.dart';
import '../online.dart';
import '../rows.dart';
import '../src/rust/api/online.dart' as local;
import '../src/rust/api/share.dart' show txtToShare;
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'scores.dart' show PlaceRow;
import 'share.dart' show shareSongTxt, unshareSongTxt, withdrawOnline;

/// Aba Online do Placar: as músicas do placar online (lista "Geral") e o top de cada uma, com as contas
/// deste PC em destaque.
class OnlineBoard extends StatefulWidget {
  const OnlineBoard({
    super.key,
    required this.localHashes,
    this.focusHash,
    required this.onHear,
  });

  /// Hashes das músicas da biblioteca, para o filtro "Só as que tenho".
  final Set<String> localHashes;

  /// Música a mostrar ao abrir (tecla O nos Recordes).
  final String? focusHash;

  /// Ouvir a sessão de uma nota (o número dela no servidor).
  final void Function(int score) onHear;

  @override
  State<OnlineBoard> createState() => _OnlineBoardState();
}

class _OnlineBoardState extends State<OnlineBoard> {
  static bool _mine = false;
  static String? _hash;

  List<OnlineSong>? _all;
  List<String> _names = const [];
  Object? _error;
  List<OnlinePlace> _top = const [];
  List<OnlineRank> _outside = const [];
  bool _loadingTop = false;

  /// Contas deste PC no placar desta música que compartilham (`true`) ou podem compartilhar o `.txt` dela.
  List<(OnlineAccount, bool)> _txts = const [];

  List<OnlineSong> get _shown => [
    for (final s in _all ?? const <OnlineSong>[])
      if (!_mine || widget.localHashes.contains(s.hash)) s,
  ];

  int get _row {
    final i = _shown.indexWhere((s) => s.hash == _hash);
    return i < 0 ? 0 : i;
  }

  @override
  void initState() {
    super.initState();
    if (widget.focusHash case final h?) {
      _hash = h;
      if (!widget.localHashes.contains(h)) _mine = false;
    }
    _load();
  }

  /// [again]: depois de retirar uma sessão; a música pode ter saído da lista.
  Future<void> _load({bool again = false}) async {
    setState(() => _error = null);
    try {
      final (board, names) = await (
        Online.instance.board(),
        local.localUsernames(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _all = board;
        _names = names;
      });
      final focus = widget.focusHash;
      if (!again && focus != null && !board.any((s) => s.hash == focus)) {
        tell(context, tr.boardNoSong);
      }
      await _pickRow(_row);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  bool _isLocal(String name) =>
      _names.any((n) => n.toLowerCase() == name.toLowerCase());

  Future<void> _pickRow(int i) async {
    final song = _shown.elementAtOrNull(i);
    setState(() {
      _hash = song?.hash;
      _top = const [];
      _outside = const [];
      _txts = const [];
    });
    if (song == null) return;
    setState(() => _loadingTop = true);
    try {
      final top = await Online.instance.top(song.hash);
      final missing = [
        for (final n in _names)
          if (!top.any((p) => p.username.toLowerCase() == n.toLowerCase())) n,
      ];
      final outside = await Online.instance.places(song.hash, missing);
      if (!mounted || _hash != song.hash) return;
      setState(() {
        _top = top;
        _outside = outside..sort((a, b) => a.place.compareTo(b.place));
      });
      await _loadTxts(song.hash);
    } catch (_) {
      // A lista continua; o painel fica vazio até a próxima escolha.
    } finally {
      if (mounted) setState(() => _loadingTop = false);
    }
  }

  /// Só as músicas criadas neste PC podem ser compartilhadas; tirar do ar dá de qualquer um.
  Future<void> _loadTxts(String hash) async {
    final mine = <String, OnlineAccount>{};
    for (final p in _shownPlaces) {
      if (_owner(p) case final a?) mine[a.id] = a;
    }
    if (mine.isEmpty) return;
    final here = await txtToShare(hash: hash) != null;
    final txts = <(OnlineAccount, bool)>[];
    for (final a in mine.values) {
      final shared = (await Online.instance.sharedTxts(a.id))?.contains(hash);
      if (shared != null && (shared || here)) txts.add((a, shared));
    }
    if (mounted && _hash == hash) setState(() => _txts = txts);
  }

  Future<void> _changeTxt(OnlineAccount a, bool shared) async {
    final hash = _hash;
    if (hash == null) return;
    final change = shared ? unshareSongTxt : shareSongTxt;
    if (!await change(context, a.id, hash) || !mounted) return;
    try {
      await _loadTxts(hash);
    } catch (_) {
      // A mudança já foi feita; o botão se acerta na próxima escolha.
    }
  }

  void _filter(bool mine) {
    setState(() => _mine = mine);
    _pickRow(_row);
  }

  Iterable<OnlinePlace> get _shownPlaces =>
      _top.followedBy(_outside.map((r) => r.entry));

  /// Uma nota entre várias, perguntando de quem; com uma só, ela mesma.
  Future<OnlinePlace?> _choose(
    List<OnlinePlace> places,
    String title,
    IconData? icon,
  ) async {
    if (places.length == 1) return places.single;
    return showDialog<OnlinePlace>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Palco.surface,
        title: Text(title, style: sora(22, FontWeight.w700)),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (final (i, p) in places.indexed)
                  StageButton(
                    '${p.username} · ${points(p.points)}',
                    icon: icon,
                    autofocus: i == 0,
                    onPressed: () => Navigator.pop(context, p),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }

  /// Tecla O: ouve a sessão desta música; com várias, pergunta de quem.
  Future<void> _hear() async {
    if (_loadingTop) return;
    final open = [
      for (final p in _shownPlaces)
        if (p.shared && p.score != null) p,
    ];
    if (open.isEmpty) return tell(context, tr.hearNone);
    final place = await _choose(open, tr.hearWho, Icons.play_arrow_rounded);
    if (place != null) widget.onHear(place.score!);
  }

  /// A conta deste PC dona da nota, se é uma que se pode retirar.
  OnlineAccount? _owner(OnlinePlace p) =>
      p.score == null ? null : Online.instance.accountNamed(p.username);

  /// Tecla Del: retira a sessão da pessoa nesta música.
  Future<void> _withdrawMine() async {
    if (_loadingTop) return;
    final mine = [
      for (final p in _shownPlaces)
        if (_owner(p) != null) p,
    ];
    if (mine.isEmpty) return tell(context, tr.withdrawNone);
    final place = await _choose(mine, tr.withdrawWho, null);
    if (place != null) await _withdraw(place);
  }

  Future<void> _withdraw(OnlinePlace p) async {
    final account = _owner(p);
    if (account == null || !mounted) return;
    if (await withdrawOnline(context, account.id, p.score!) && mounted) {
      await _load(again: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Focus(
        autofocus: true,
        child: CallbackShortcuts(
          bindings: {const SingleActivator(LogicalKeyboardKey.enter): _load},
          child: Notice(
            tr.onlineOffline,
            action: StageButton(tr.tryAgain, primary: true, onPressed: _load),
          ),
        ),
      );
    }
    final all = _all;
    if (all == null) return Notice(tr.boardLoading, busy: true);
    if (all.isEmpty) {
      return Focus(
        autofocus: true,
        child: Notice(tr.boardEmpty, detail: tr.boardEmptyDetail),
      );
    }
    final shown = _shown;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _filter(!_mine),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _filter(!_mine),
        const SingleActivator(LogicalKeyboardKey.keyO, includeRepeats: false):
            _hear,
        const SingleActivator(LogicalKeyboardKey.delete, includeRepeats: false):
            _withdrawMine,
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Chips(
            [(false, tr.boardAll), (true, tr.boardMine)],
            value: _mine,
            onChanged: _filter,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: shown.isEmpty
                ? Focus(autofocus: true, child: Notice(tr.boardMineEmpty))
                : _lists(shown),
          ),
        ],
      ),
    );
  }

  Widget _lists(List<OnlineSong> shown) {
    final song = shown[_row];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Expanded(
          flex: 3,
          child: Panel(
            padding: const EdgeInsets.all(10),
            child: StageList(
              key: ValueKey('online $_mine'),
              count: shown.length,
              selected: _row,
              onSelect: _pickRow,
              onOpen: (_) {},
              row: (i) {
                final s = shown[i];
                return Row(
                  spacing: 14,
                  children: [
                    Expanded(child: SongName(s.title, s.artist)),
                    SizedBox(
                      width: 90,
                      child: Text(
                        tr.boardSingers(s.singers),
                        style: inter(13, color: Palco.secondary),
                      ),
                    ),
                    SizedBox(
                      width: 190,
                      child: Row(
                        spacing: 6,
                        children: [
                          Flag(s.leaderCountry),
                          Expanded(
                            child: Text(
                              '${points(s.points)} ${s.leader}',
                              style: inter(
                                14,
                                color: Palco.amber,
                                weight: _isLocal(s.leader)
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Panel(
            child: ListView(
              children: [
                Text(song.title, style: sora(22, FontWeight.w700)),
                const SizedBox(height: 14),
                if (_loadingTop && _top.isEmpty)
                  const Center(child: CircularProgressIndicator()),
                for (final (i, p) in _top.indexed) _place(i + 1, p),
                if (_outside.isNotEmpty) ...[
                  const Divider(height: 20),
                  for (final r in _outside) _place(r.place, r.entry),
                ],
                for (final (a, shared) in _txts) ...[
                  const SizedBox(height: 18),
                  Text(
                    [tr.txtHead, if (_txts.length > 1) a.username].join(' · '),
                    style: inter(13, color: Palco.secondary),
                  ),
                  const SizedBox(height: 6),
                  StageButton(
                    shared ? tr.txtStop : tr.txtYes,
                    icon: shared
                        ? Icons.cloud_off_rounded
                        : Icons.lyrics_outlined,
                    onPressed: () => _changeTxt(a, shared),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _place(int place, OnlinePlace p) => PlaceRow(
    place: place,
    name: p.username,
    detail: [
      when(p.sungAt.toIso8601String()),
      if (p.tone != 0) tr.toneShort(signed(p.tone)),
    ].join(' · '),
    value: p.points,
    highlight: _isLocal(p.username),
    country: p.country,
    onHear: p.shared && p.score != null ? () => widget.onHear(p.score!) : null,
    onWithdraw: _owner(p) == null ? null : () => _withdraw(p),
  );
}
