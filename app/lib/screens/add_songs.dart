import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api.dart';
import '../src/rust/api/prepare.dart';
import '../src/rust/api/settings.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';

/// Adicionar músicas: o `.txt` do USDB na pasta de entrada, e o programa baixa e separa a voz.
class AddSongsScreen extends StatefulWidget {
  const AddSongsScreen({super.key, required this.onBack});

  /// Volta para a biblioteca, que lê as músicas de novo.
  final VoidCallback onBack;

  @override
  State<AddSongsScreen> createState() => _AddSongsScreenState();
}

/// Uma linha da lista: da pasta de entrada ou do preparo.
class _Row {
  _Row(this.txt, this.title, this.artist, this.state, this.text, this.color);

  final String txt;
  final String title;
  final String artist;
  final PrepState? state;
  final String text;
  final Color color;
}

class _AddSongsScreenState extends State<AddSongsScreen> {
  Inbox? _inbox;
  PrepStatus? _status;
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
      if (mounted) setState(() => _inbox = inbox);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<Inbox> inboxSongs() => inbox(english: _english);

  void _poll() {
    final status = prepStatus();
    final running = status?.running ?? false;
    setState(() => _status = status);
    // A pasta de entrada é lida de novo de vez em quando: o usuário põe arquivos nela.
    if (_wasRunning && !running || ++_tick % 8 == 0 && !running) _load();
    _wasRunning = running;
  }

  bool get _running => _status?.running ?? false;

  int get _ready => _inbox?.songs.where((s) => s.issue == null).length ?? 0;

  Future<void> _prepare() async {
    final inbox = _inbox;
    if (inbox == null || _running || _ready == 0) return;
    if (!inbox.noticeSeen) {
      final yes = await _ask(tr.noticeTitle, tr.noticeText);
      if (!yes) return;
      await acceptNotice();
    }
    final first = [
      if (inbox.toolsMissing) tr.firstTimeTools,
      if (inbox.modelMissing) tr.firstTimeModel,
    ];
    if (first.isNotEmpty) {
      final yes = await _ask(
        tr.firstTimeTitle,
        tr.firstTimeText(first.join('\n')),
      );
      if (!yes) return;
    }
    try {
      await prepareSongs(english: _english);
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
    _poll();
  }

  Future<bool> _ask(String title, String text) async =>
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
  static String left(double s) => s > 100
      ? tr.leftMinutes('${(s / 60).ceil()}')
      : tr.leftSeconds('${((s / 5).ceil() * 5).clamp(5, 100)}');

  String _now(PrepStatus s) {
    final parts = [
      _step(s.step),
      if (s.done case final d?) percent(d),
      if (s.secondsLeft case final l?) left(l),
    ];
    return parts.join(' · ');
  }

  List<_Row> _rows() {
    final status = _status;
    final rows = <_Row>[];
    final seen = <String>{};
    for (final r in status?.rows ?? const <PrepRow>[]) {
      seen.add(r.txt);
      final (text, color) = switch (r.state) {
        PrepState.waiting => (tr.prepWaiting, Palco.secondary),
        PrepState.working => (_now(status!), Palco.turquoise),
        PrepState.done => (tr.prepDone, Palco.good),
        PrepState.failed => (_failure(r.error), Palco.bad),
      };
      rows.add(_Row(r.txt, r.title, r.artist, r.state, text, color));
    }
    for (final s in _inbox?.songs ?? const <InboxSong>[]) {
      if (seen.contains(s.txt)) continue;
      final (text, color) = switch (s.issue) {
        null => (tr.prepReady, Palco.text),
        InboxIssue.notASong => (tr.issueNotASong, Palco.amber),
        InboxIssue.noVideo => (tr.issueNoVideo, Palco.amber),
        InboxIssue.folderExists => (tr.issueFolderExists, Palco.amber),
      };
      rows.add(_Row(s.txt, s.title, s.artist, null, text, color));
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
        on(LogicalKeyboardKey.keyP): () => openInbox(english: _english),
        if (inbox.uvr != null && !_running)
          on(LogicalKeyboardKey.enter): _prepare,
        if (_running) on(LogicalKeyboardKey.delete): stopPreparing,
      },
      child: Focus(
        autofocus: true,
        child: StagePage(
          keys: [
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
    Widget step(int n, String title, String detail, Widget action) => Expanded(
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
          StageButton(
            tr.openUsdb,
            letter: 'U',
            icon: Icons.open_in_new_rounded,
            onPressed: () => openSite(which: Site.usdb),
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
        ),
      ],
    );
  }

  Widget _list() {
    final rows = _rows();
    if (rows.isEmpty) {
      return Notice(tr.inboxEmpty, detail: tr.inboxEmptyDo);
    }
    final status = _status;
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
                          value: status?.done,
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
