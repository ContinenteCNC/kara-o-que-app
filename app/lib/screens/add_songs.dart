import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api.dart';
import '../src/rust/api/prepare.dart';
import '../src/rust/api/settings.dart';
import '../src/rust/api/usdb_queue.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'usdb.dart';

/// Adicionar músicas: o `.txt` do USDB na pasta de entrada, e o programa baixa e separa a voz.
class AddSongsScreen extends StatefulWidget {
  const AddSongsScreen({super.key, required this.onBack});

  /// Volta para a biblioteca, que lê as músicas de novo.
  final VoidCallback onBack;

  @override
  State<AddSongsScreen> createState() => _AddSongsScreenState();
}

String _step(PrepStep s) => switch (s) {
  PrepStep.starting => tr.stepStarting,
  PrepStep.downloader => tr.stepDownloader,
  PrepStep.jsEngine => tr.stepJsEngine,
  PrepStep.model => tr.stepModel,
  PrepStep.downloading => tr.stepDownloading,
  PrepStep.converting => tr.stepConverting,
  PrepStep.updatingDownloader => tr.stepUpdating,
  PrepStep.loadingModel => tr.stepLoadingModel,
  PrepStep.separating => tr.stepSeparating,
  PrepStep.saving => tr.stepSaving,
};

/// Arredondado como quem fala: minutos acima de 100 s, senão de 5 em 5 s.
String prepLeft(double s) => s > 100
    ? tr.leftMinutes('${(s / 60).ceil()}')
    : tr.leftSeconds('${((s / 5).ceil() * 5).clamp(5, 100)}');

/// A etapa de uma música do preparo, com porcentagem e tempo restante. O download e a separação andam juntos, em
/// músicas diferentes: cada linha tem a sua.
String prepRowText(PrepRow r) => switch (r.state) {
  PrepState.waiting => tr.prepWaiting,
  PrepState.downloaded => tr.prepDownloaded,
  PrepState.working => [
    _step(r.step ?? PrepStep.starting),
    if (r.done case final d?) percent(d),
    if (r.secondsLeft case final l?) prepLeft(l),
  ].join(' · '),
  PrepState.done => tr.prepDone,
  PrepState.failed => '',
};

/// A linha do preparo de um `.txt` da entrada, pelo nome do arquivo.
PrepRow? prepRowOf(PrepStatus? s, String? file) => file == null
    ? null
    : s?.rows
          .where((r) => r.txt.replaceAll('\\', '/').split('/').last == file)
          .firstOrNull;

/// Por que uma música da entrada não dá para preparar.
String issueText(InboxIssue issue) => switch (issue) {
  InboxIssue.notASong => tr.issueNotASong,
  InboxIssue.noVideo => tr.issueNoVideo,
  InboxIssue.folderExists => tr.issueFolderExists,
};

/// Uma linha da lista: da pasta de entrada ou do preparo.
class _Row {
  _Row(
    this.txt,
    this.title,
    this.artist,
    this.state,
    this.text,
    this.color, [
    this.done,
  ]);

  final String txt;
  final String title;
  final String artist;
  final PrepState? state;
  final String text;
  final Color color;

  /// O andamento desta música (cada uma tem o seu: os downloads andam juntos).
  final double? done;
}

class _AddSongsScreenState extends State<AddSongsScreen> {
  Inbox? _inbox;
  PrepStatus? _status;
  UsdbQueue? _usdbQueue;
  bool? _auto;
  Object? _error;
  Timer? _timer;
  bool _wasRunning = false;
  int _tick = 0;

  /// Pasta de entrada "To download" em todo idioma que não é o português, como no 1.x.
  bool get _english => tr.localeName != 'pt';

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final inbox = await inboxSongs();
      final auto = (await settings()).usdbAutoPrepare;
      if (mounted) {
        setState(() {
          _inbox = inbox;
          _auto = auto;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<Inbox> inboxSongs() => inbox(english: _english);

  void _poll() {
    final status = prepStatus();
    final running = status?.running ?? false;
    final queue = usdbQueue();
    // Uma música do USDB acabou de chegar na pasta: lê a pasta já, sem esperar a volta do relógio.
    final arrived = _arrived(_usdbQueue) != _arrived(queue);
    setState(() {
      _status = status;
      _usdbQueue = queue;
    });
    // A pasta de entrada é lida de novo de vez em quando, também durante o preparo: o usuário põe arquivos nela
    // e o "Buscar no USDB" também.
    if (_wasRunning && !running || arrived || ++_tick % 8 == 0) _load();
    _wasRunning = running;
  }

  /// Quantas músicas da fila do USDB já baixaram o .txt.
  static int _arrived(UsdbQueue? q) =>
      q?.items
          .where(
            (i) =>
                i.state != UsdbItemState.waiting &&
                i.state != UsdbItemState.downloading,
          )
          .length ??
      0;

  bool get _running => _status?.running ?? false;

  int get _ready => _inbox?.songs.where((s) => s.issue == null).length ?? 0;

  Future<void> _prepare() async {
    final inbox = _inbox;
    if (inbox == null || _running || _ready == 0) return;
    if (!await confirmPrepare(context, inbox)) return;
    try {
      await prepareSongs(english: _english);
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
    _poll();
  }

  /// Busca no USDB dentro do programa; na volta, lê a pasta de entrada de novo.
  Future<void> _usdb() async {
    final prepare = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => UsdbScreen(
          english: _english,
          confirm: (b) => confirmPrepare(context, b),
        ),
      ),
    );
    if (!mounted) return;
    await _load();
    if (prepare ?? false) await _prepare();
  }

  Future<void> _addFolder() async {
    final path = await pickFolder(title: tr.songFolders);
    if (path == null) return;
    try {
      await addSongFolder(path: path);
      widget.onBack();
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
  }

  List<_Row> _rows() {
    final status = _status;
    final rows = <_Row>[];
    final seen = <String>{};
    for (final r in status?.rows ?? const <PrepRow>[]) {
      seen.add(r.txt);
      final (text, color) = switch (r.state) {
        PrepState.waiting => (tr.prepWaiting, Palco.secondary),
        PrepState.working => (prepRowText(r), Palco.turquoise),
        PrepState.downloaded => (prepRowText(r), Palco.secondary),
        PrepState.done => (tr.prepDone, Palco.good),
        PrepState.failed => (_failure(r.error), Palco.bad),
      };
      rows.add(_Row(r.txt, r.title, r.artist, r.state, text, color, r.done));
    }
    for (final s in _inbox?.songs ?? const <InboxSong>[]) {
      if (seen.contains(s.txt)) continue;
      final (text, color) = switch (s.issue) {
        null => (tr.prepReady, Palco.text),
        final InboxIssue issue => (issueText(issue), Palco.amber),
      };
      rows.add(_Row(s.txt, s.title, s.artist, null, text, color));
    }
    // As que ainda estão vindo do USDB (na contagem do site ou baixando o .txt).
    for (final i in _usdbQueue?.items ?? const <UsdbItem>[]) {
      if (i.state != UsdbItemState.waiting &&
          i.state != UsdbItemState.downloading) {
        continue;
      }
      final text = i.state == UsdbItemState.waiting
          ? tr.usdbQueued
          : waitText(i.wait);
      rows.add(
        _Row('usdb:${i.id}', i.title, i.artist, null, text, Palco.secondary),
      );
    }
    return rows;
  }

  String _failure(AppError? e) {
    if (e == null) return '';
    final (title, detail) = problemText(e);
    return '$title. $detail';
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      final (title, detail) = problemText(error);
      return Glow(child: Notice(title, detail: detail));
    }
    final inbox = _inbox;
    if (inbox == null) return const Glow(child: SizedBox.expand());
    SingleActivator on(LogicalKeyboardKey key) =>
        SingleActivator(key, includeRepeats: false);
    final failure = _status?.failure;
    return CallbackShortcuts(
      bindings: {
        on(LogicalKeyboardKey.escape): widget.onBack,
        on(LogicalKeyboardKey.keyU): () => openSite(which: Site.usdb),
        on(LogicalKeyboardKey.keyB): _usdb,
        on(LogicalKeyboardKey.keyP): () => openInbox(english: _english),
        if (inbox.uvr != null && !_running)
          on(LogicalKeyboardKey.enter): _prepare,
        if (_running) on(LogicalKeyboardKey.delete): stopPreparing,
      },
      child: Focus(
        autofocus: true,
        child: StagePage(
          keys: [
            ('B', tr.usdbSearch),
            ('U', tr.openUsdb),
            ('P', tr.openInbox),
            if (_running)
              ('Delete', tr.stopPreparing)
            else
              ('Enter', tr.addStep3),
            ('Esc', tr.keyBack),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 18,
            children: [
              Text(tr.addSongs, style: sora(36, FontWeight.w800)),
              if (inbox.uvr == null) _noUvr() else _steps(inbox),
              if (failure != null)
                Text(
                  _failure(failure),
                  style: inter(14, weight: FontWeight.w600, color: Palco.bad),
                ),
              Expanded(child: _list()),
              Row(
                spacing: 12,
                children: [
                  Text(tr.haveFolder, style: inter(14, color: Palco.secondary)),
                  TextButton(
                    onPressed: _addFolder,
                    child: Text(
                      tr.addSongFolder,
                      style: inter(
                        14,
                        weight: FontWeight.w600,
                        color: Palco.coral,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _noUvr() => Panel(
    child: Row(
      spacing: 16,
      children: [
        const Icon(Icons.warning_amber_rounded, color: Palco.amber, size: 32),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(tr.uvrNeeded, style: inter(16, weight: FontWeight.w700)),
              Text(tr.uvrNeededDo, style: inter(14, color: Palco.secondary)),
            ],
          ),
        ),
        StageButton(tr.uvrDownload, onPressed: () => openSite(which: Site.uvr)),
        StageButton(tr.searchAgainShort, onPressed: _load),
      ],
    ),
  );

  Widget _steps(Inbox inbox) {
    Widget step(
      int n,
      String title,
      String detail,
      Widget action, {
      String? note,
    }) => Expanded(
      child: Panel(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              spacing: 10,
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: Palco.raised,
                  child: Text('$n', style: inter(12, weight: FontWeight.w700)),
                ),
                Expanded(
                  child: Text(
                    title,
                    style: inter(15, weight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 56,
              child: Text(
                detail,
                style: inter(13, color: Palco.secondary),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            action,
            if (note != null)
              Text(note, style: inter(12, color: Palco.secondary)),
          ],
        ),
      ),
    );
    final ready = _ready;
    return Row(
      spacing: 14,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        step(
          1,
          tr.addStep1,
          tr.addStep1Do,
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              StageButton(
                tr.usdbSearch,
                letter: 'B',
                primary: true,
                icon: Icons.search_rounded,
                onPressed: _usdb,
              ),
              StageButton(
                tr.openUsdb,
                letter: 'U',
                icon: Icons.open_in_new_rounded,
                onPressed: () => openSite(which: Site.usdb),
              ),
            ],
          ),
        ),
        step(
          2,
          tr.addStep2,
          inbox.folder,
          StageButton(
            tr.openInbox,
            letter: 'P',
            icon: Icons.folder_open_rounded,
            onPressed: () => openInbox(english: _english),
          ),
          note: tr.addStep2Usdb,
        ),
        step(
          3,
          tr.addStep3,
          tr.addStep3Do,
          _running
              ? StageButton(
                  tr.stopPreparing,
                  icon: Icons.stop_rounded,
                  onPressed: stopPreparing,
                )
              : StageButton(
                  ready == 0 ? tr.prepareNone : tr.prepareN('$ready'),
                  primary: ready > 0,
                  icon: Icons.download_rounded,
                  onPressed: ready == 0 ? null : _prepare,
                ),
          note: switch (_auto) {
            true => tr.addStep3AutoOn,
            false => tr.addStep3AutoOff,
            null => null,
          },
        ),
      ],
    );
  }

  Widget _list() {
    final rows = _rows();
    if (rows.isEmpty) {
      return Notice(tr.inboxEmpty, detail: tr.inboxEmptyDo);
    }
    return Panel(
      padding: const EdgeInsets.all(10),
      child: ListView.builder(
        itemCount: rows.length,
        itemExtent: 64,
        itemBuilder: (_, i) {
          final r = rows[i];
          final working = r.state == PrepState.working;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 16,
              children: [
                Expanded(flex: 4, child: SongName(r.title, r.artist)),
                Expanded(
                  flex: 5,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Text(
                        r.text,
                        style: inter(
                          13,
                          weight: FontWeight.w600,
                          color: r.color,
                        ),
                        maxLines: working ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (working)
                        LinearProgressIndicator(
                          value: r.done,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                          color: Palco.turquoise,
                          backgroundColor: Palco.veil(.06),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// O aviso de direitos (uma vez) e o que a primeira vez baixa. `false` = a pessoa desistiu.
Future<bool> confirmPrepare(BuildContext context, Inbox inbox) async {
  if (!inbox.noticeSeen) {
    final yes = await _ask(context, tr.noticeTitle, tr.noticeText);
    if (!yes) return false;
    await acceptNotice();
  }
  if (!context.mounted) return false;
  final first = [
    if (inbox.toolsMissing) tr.firstTimeTools,
    if (inbox.modelMissing) tr.firstTimeModel,
  ];
  if (first.isEmpty) return true;
  return _ask(context, tr.firstTimeTitle, tr.firstTimeText(first.join('\n')));
}

Future<bool> _ask(BuildContext context, String title, String text) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Palco.surface,
        title: Text(title, style: sora(22, FontWeight.w700)),
        content: SizedBox(
          width: 460,
          child: Text(text, style: inter(15, color: Palco.secondary)),
        ),
        actions: [
          StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
          StageButton(
            tr.continueAction,
            primary: true,
            autofocus: true,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    ) ??
    false;
