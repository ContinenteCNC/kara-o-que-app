import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../country.dart';
import '../online.dart';
import '../rows.dart';
import '../src/rust/api/library.dart';
import '../src/rust/api/online.dart' show UploadStatus;
import '../src/rust/api/scores.dart';
import '../src/rust/api/share.dart' show ShareStatus;
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'online_board.dart';
import 'recordings.dart';
import 'share.dart';

class ScoresScreen extends StatefulWidget {
  const ScoresScreen({
    super.key,
    required this.onOpen,
    required this.onHear,
    required this.onBack,
  });

  final void Function(String json) onOpen;

  /// Ouvir a sessão de uma nota do placar mundial (o número dela no servidor).
  final void Function(int score) onHear;
  final VoidCallback onBack;

  @override
  State<ScoresScreen> createState() => _ScoresScreenState();

  /// Os testes começam sempre em Local.
  @visibleForTesting
  static void forgetView() {
    _ScoresScreenState._view = _View.records;
    _ScoresScreenState._focusHash = null;
  }
}

/// As abas do Placar.
/// Na ordem das abas: do seu ao de todos (pedido do dono, 0.19.4). O Placar abre em Local.
enum _View { history, records, online }

class _ScoresScreenState extends State<ScoresScreen> {
  /// O que estava aberto: quem ouve uma gravação volta na mesma linha.
  static _View _view = _View.records;
  static String? _focusHash;

  bool get _history => _view == _View.history;
  static SingerFilter _filter = const Everyone();
  static int _song = 0;
  static int _session = 0;

  List<SongCard> _songs = const [];
  List<SessionCard>? _sessions;
  List<TopPlace> _top = const [];
  Set<String> _localHashes = const {};
  Object? _error;

  List<SessionCard> get _shown => [
    for (final s in _sessions!)
      if (_filter.accepts(s.singer)) s,
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final (songs, sessions) = await (listSongs(), listSessions()).wait;
      if (!mounted) return;
      setState(() {
        _songs = [
          for (final s in songs.songs)
            if (s.record != null) s,
        ];
        _sessions = sessions;
        _localHashes = {for (final s in songs.songs) ?s.hash};
        if (_song >= _songs.length) _song = 0;
        if (!sessions.any((s) => _filter.accepts(s.singer))) {
          _filter = const Everyone();
        }
        if (_session >= _shown.length) _session = 0;
      });
      await _loadTop();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _loadTop() async {
    final song = _songs.elementAtOrNull(_song);
    if (song == null) return;
    final top = await songTop(txt: song.txt);
    if (mounted && _songs[_song].txt == song.txt) setState(() => _top = top);
  }

  void _turn(int by) {
    if (!_history) return;
    final options = SingerFilter.options(_sessions!.map((s) => s.singer));
    final at = options.indexWhere((o) => o.$1 == _filter);
    _pick(options[(at + by) % options.length].$1);
  }

  void _pick(SingerFilter f) => setState(() {
    _filter = f;
    _session = 0;
  });

  void _open(int i) {
    final s = _shown[i];
    if (s.recording case final json?) return widget.onOpen(json);
    tell(
      context,
      s.recordingDeleted ? tr.recordingWasDeleted : tr.sessionNotRecorded,
    );
  }

  SessionCard? get _selected =>
      _history ? _shown.elementAtOrNull(_session) : null;

  bool get _canSend => _selected?.upload == UploadStatus.ready;

  bool _sending = false;

  /// Tecla O no Local: o placar online da música escolhida.
  void _seeOnline() {
    final hash = _songs.elementAtOrNull(_song)?.hash;
    if (hash == null) return;
    setState(() {
      _view = _View.online;
      _focusHash = hash;
    });
  }

  /// "Enviar ao ranking online" da sessão escolhida.
  Future<void> _send(SessionCard s) async {
    if (_sending || s.upload != UploadStatus.ready) return;
    setState(() => _sending = true);
    try {
      final status = await Online.instance.send(s.id);
      if (mounted) tell(context, uploadText(status));
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
    _sending = false;
    await _load();
  }

  /// Deixar outros ouvirem a sessão escolhida, ou parar de deixar.
  Future<void> _share(SessionCard s) async {
    if (_sending) return;
    _sending = true;
    final changed = await changeShare(context, s.id, s.share);
    _sending = false;
    if (changed) await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      final (title, detail) = problemText(error);
      return Glow(child: Notice(title, detail: detail));
    }
    final sessions = _sessions;
    if (sessions == null) return const Glow(child: SizedBox.expand());
    SingleActivator on(LogicalKeyboardKey key) =>
        SingleActivator(key, includeRepeats: false);
    void show(_View v) => setState(() {
      _view = v;
      _focusHash = null;
    });
    void toggle() =>
        show(_View.values[(_view.index + 1) % _View.values.length]);
    return CallbackShortcuts(
      bindings: {
        on(LogicalKeyboardKey.tab): toggle,
        on(LogicalKeyboardKey.arrowLeft): () => _turn(-1),
        on(LogicalKeyboardKey.arrowRight): () => _turn(1),
        on(LogicalKeyboardKey.keyO): () {
          if (_view == _View.records) return _seeOnline();
          final s = _selected;
          if (s == null) return;
          if (_canSend) {
            _send(s);
            return;
          }
          // Não dá para enviar: diz o porquê.
          tell(context, uploadText(s.upload));
        },
        if (_history)
          on(LogicalKeyboardKey.keyL): () {
            if (_selected case final s?) _share(s);
          },
        on(LogicalKeyboardKey.escape): widget.onBack,
      },
      child: StagePage(
        keys: [
          (
            'Tab',
            switch (_view) {
              _View.history => tr.keyLocal,
              _View.records => tr.keyOnline,
              _View.online => tr.keyHistory,
            },
          ),
          ('↑ ↓', tr.keyChoose),
          if (_view == _View.records && _songs.isNotEmpty)
            ('O', tr.keyOnlineSong),
          if (_view == _View.online) ...[
            ('← →', tr.keyFilter),
            ('O', tr.keyHear),
          ],
          if (_history) ...[
            ('← →', tr.keySinger),
            ('Enter', tr.keyListenRecording),
            if (_canSend) ('O', tr.keySendOnline),
            if (_selected?.share == ShareStatus.ready) ('L', tr.keyShare),
            if (_selected?.share == ShareStatus.shared) ('L', tr.keyUnshare),
          ],
          ('Esc', tr.keyBack),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 28,
              children: [
                Text(tr.sectionScores, style: sora(36, FontWeight.w800)),
                Expanded(
                  child: Chips(
                    [
                      (_View.history, tr.history),
                      (_View.records, tr.tabLocal),
                      (_View.online, tr.tabOnline),
                    ],
                    value: _view,
                    onChanged: show,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_history && sessions.isNotEmpty) ...[
              Chips(
                SingerFilter.options(sessions.map((s) => s.singer)),
                value: _filter,
                onChanged: _pick,
              ),
              const SizedBox(height: 16),
            ],
            Expanded(
              child: switch (_view) {
                _View.records => _records(),
                _View.history => _sessionsTable(_shown),
                _View.online => OnlineBoard(
                  key: ValueKey(_focusHash),
                  localHashes: _localHashes,
                  focusHash: _focusHash,
                  onHear: widget.onHear,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(String title, String detail) =>
      Focus(autofocus: true, child: Notice(title, detail: detail));

  Widget _records() {
    if (_songs.isEmpty) return _empty(tr.noRecords, tr.noRecordsDetail);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Expanded(
          flex: 3,
          child: Panel(
            padding: const EdgeInsets.all(10),
            child: StageList(
              key: const ValueKey('records'),
              count: _songs.length,
              selected: _song,
              onSelect: (i) {
                setState(() => _song = i);
                _loadTop();
              },
              onOpen: (_) {},
              row: (i) {
                final s = _songs[i];
                return Row(
                  spacing: 14,
                  children: [
                    Expanded(child: SongName(s.title, s.artist)),
                    SizedBox(
                      width: 160,
                      child: Text(
                        '${points(s.record!)} ${s.recordBy ?? ''}',
                        style: inter(14, color: Palco.amber),
                        overflow: TextOverflow.ellipsis,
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
                Text(_songs[_song].title, style: sora(22, FontWeight.w700)),
                const SizedBox(height: 14),
                for (final (i, p) in _top.indexed)
                  PlaceRow(
                    place: i + 1,
                    name: p.singer,
                    detail: [
                      when(p.lastAt),
                      if (p.tone != 0) tr.toneShort(signed(p.tone)),
                    ].join(' · '),
                    value: p.points,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sessionsTable(List<SessionCard> shown) {
    if (shown.isEmpty) return _empty(tr.noSessions, tr.noSessionsDetail);
    final soft = inter(14, color: Palco.secondary);
    return Panel(
      padding: const EdgeInsets.all(10),
      child: StageList(
        key: const ValueKey('history'),
        count: shown.length,
        selected: _session,
        onSelect: (i) => setState(() => _session = i),
        onOpen: _open,
        row: (i) {
          final s = shown[i];
          return Row(
            spacing: 14,
            children: [
              Expanded(child: SongName(s.title, s.artist)),
              SizedBox(
                width: 120,
                child: Text(
                  s.singer ?? tr.noSinger,
                  style: soft,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 136, child: Text(when(s.startedAt), style: soft)),
              SizedBox(
                width: 120,
                child: Text(
                  [
                    if (s.points case final p?) points(p) else '–',
                    if (s.tone != 0) tr.toneShort(signed(s.tone)),
                  ].join(' · '),
                  style: inter(14, color: Palco.amber),
                ),
              ),
              SizedBox(
                width: 150,
                child: Text(
                  [
                    if (!s.completed)
                      tr.incomplete
                    else if (s.speed != 100)
                      tr.speedShort('${s.speed}')
                    else if (!s.ranked)
                      tr.offScores
                    else if (s.oldCount)
                      tr.oldCount
                    else if (s.practice)
                      tr.practice,
                  ].join(),
                  style: soft,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 26, child: _uploadIcon(s)),
              SizedBox(width: 22, child: _shareIcon(s)),
              SizedBox(
                width: 22,
                child: s.recording == null
                    ? null
                    : Icon(
                        Icons.album_outlined,
                        size: 20,
                        color: Palco.turquoise,
                        semanticLabel: tr.hasRecording,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Ícone do ranking online numa linha do histórico; o de "pode enviar" envia com um clique.
extension on _ScoresScreenState {
  Widget? _uploadIcon(SessionCard s) {
    final (icon, color) = switch (s.upload) {
      UploadStatus.ready => (Icons.cloud_upload_outlined, Palco.secondary),
      UploadStatus.pending => (Icons.cloud_queue_rounded, Palco.secondary),
      UploadStatus.sent => (Icons.cloud_done_outlined, Palco.good),
      UploadStatus.refused => (Icons.cloud_off_outlined, Palco.secondary),
      // Valeria, mas falta a conta ou o resumo: um ícone apagado, que explica ao passar o mouse.
      UploadStatus.noAccount ||
      UploadStatus.noSummary => (Icons.cloud_outlined, Palco.veil(.25)),
      _ => (null, null),
    };
    if (icon == null) return null;
    final shown = Tooltip(
      message: uploadText(s.upload),
      child: Icon(
        icon,
        size: 20,
        color: color,
        semanticLabel: uploadText(s.upload),
      ),
    );
    if (s.upload != UploadStatus.ready) return shown;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: () => _send(s), child: shown),
    );
  }

  /// Fones: verde = outros podem ouvir; cinza = a pessoa pode deixar. O clique troca.
  Widget? _shareIcon(SessionCard s) {
    final (text, color) = switch (s.share) {
      ShareStatus.ready => (tr.shareThis, Palco.secondary),
      ShareStatus.shared => (tr.shareShared, Palco.good),
      _ => (null, null),
    };
    if (text == null) return null;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _share(s),
        child: Tooltip(
          message: text,
          child: Icon(
            Icons.headphones_outlined,
            size: 20,
            color: color,
            semanticLabel: text,
          ),
        ),
      ),
    );
  }
}

/// Frase do estado de uma sessão no ranking online.
String uploadText(UploadStatus s) => switch (s) {
  UploadStatus.ready => tr.onlineSendThis,
  UploadStatus.pending => tr.uploadPending,
  UploadStatus.sent => tr.uploadSent,
  UploadStatus.refused => tr.uploadRefused,
  UploadStatus.noAccount => tr.uploadNoAccount,
  UploadStatus.noSummary => tr.uploadNoSummary,
  UploadStatus.notEligible => tr.uploadNotEligible,
};

/// Um lugar no placar.
class PlaceRow extends StatelessWidget {
  const PlaceRow({
    super.key,
    required this.place,
    required this.name,
    this.detail = '',
    required this.value,
    this.highlight = false,
    this.country,
    this.onHear,
  });

  final int place;
  final String name;

  /// Bandeira ao lado do nome (placar online).
  final String? country;
  final String detail;
  final int value;
  final bool highlight;

  /// Ouvir a sessão, se quem cantou deixou.
  final VoidCallback? onHear;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: highlight ? Palco.raised : null,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      spacing: 12,
      children: [
        SizedBox(
          width: 22,
          child: Text(
            '$place',
            style: sora(
              14,
              FontWeight.w700,
              color: place == 1 ? Palco.amber : Palco.secondary,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 6,
                children: [
                  if (country != null) Flag(country),
                  Flexible(
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: inter(14, weight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              if (detail.isNotEmpty)
                Text(detail, style: inter(12, color: Palco.secondary)),
            ],
          ),
        ),
        if (onHear != null)
          Tooltip(
            message: tr.hearThis,
            child: InkWell(
              canRequestFocus: false,
              borderRadius: BorderRadius.circular(6),
              onTap: onHear,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.headphones_rounded,
                  size: 20,
                  color: Palco.turquoise,
                  semanticLabel: tr.hearThis,
                ),
              ),
            ),
          ),
        Text(
          points(value),
          style: inter(
            14,
            weight: FontWeight.w600,
            color: place == 1 ? Palco.amber : Palco.text,
          ),
        ),
      ],
    ),
  );
}
