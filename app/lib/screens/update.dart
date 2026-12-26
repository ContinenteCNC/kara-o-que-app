import 'dart:async';
import 'dart:ui' show AppExitType;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/app.dart';
import '../src/rust/api/prepare.dart';
import '../src/rust/api/settings.dart' show closeWindow;
import '../src/rust/api/update.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'add_songs.dart' show prepLeft;

/// Fecha o programa pelo caminho do X da janela, que antes guarda o que falta. Os testes a trocam.
/// No Windows, `exitApplication` derruba o programa (falha na `flutter_windows.dll` 3.50.3) e ele leva 5 s para sair.
Future<void> Function() closeProgram = () async {
  if (!closeWindow()) {
    await ServicesBinding.instance.exitApplication(AppExitType.cancelable);
  }
};

/// O pé em que a versão nova está, em uma linha.
String updateLine(UvrSetupStatus? s) => switch (s?.state) {
  UvrSetupState.downloading => _downloading(s!),
  UvrSetupState.ready => tr.updateReady,
  UvrSetupState.opening || UvrSetupState.installing => tr.updateOpening,
  UvrSetupState.failed => tr.updateFailed,
  UvrSetupState.done || null => tr.updateAvailable,
};

String _downloading(UvrSetupStatus s) =>
    [percent(s.done), if (s.secondsLeft case final l?) prepLeft(l)].join(' · ');

/// Oferece a versão nova, baixa e abre o instalador. O instalador só abre com esta janela à vista e com [waitFor] vazio
/// (o que ainda está andando), depois de [beforeOpening]. Quem fecha o programa é a `Home`.
Future<void> showUpdate(
  BuildContext context,
  NewVersion version, {
  required String? Function() waitFor,
  required Future<void> Function() beforeOpening,
}) => showDialog<void>(
  context: context,
  builder: (_) => _Update(version, waitFor, beforeOpening),
);

class _Update extends StatefulWidget {
  const _Update(this.version, this.waitFor, this.beforeOpening);

  final NewVersion version;
  final String? Function() waitFor;
  final Future<void> Function() beforeOpening;

  @override
  State<_Update> createState() => _UpdateState();
}

class _UpdateState extends State<_Update> {
  late final Timer _timer;
  UvrSetupStatus? _status = updateStatus();
  Object? _error;
  bool _starting = false;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => _look());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _look() {
    setState(() => _status = updateStatus());
    if (_status?.state == UvrSetupState.ready &&
        !_opening &&
        widget.waitFor() == null) {
      unawaited(_open());
    }
  }

  Future<void> _open() async {
    setState(() => _opening = true);
    try {
      await widget.beforeOpening();
      openUpdate();
    } catch (e) {
      _error = e;
    }
    if (mounted) setState(() => _opening = false);
  }

  Future<void> _start() async {
    setState(() {
      _error = null;
      _starting = true;
    });
    try {
      await startUpdate();
    } catch (e) {
      _error = e;
    }
    if (!mounted) return;
    setState(() {
      _starting = false;
      _status = updateStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = _status?.state;
    final opening =
        _opening ||
        state == UvrSetupState.opening ||
        state == UvrSetupState.installing;
    final downloading = state == UvrSetupState.downloading;
    final running = opening || downloading || state == UvrSetupState.ready;
    void close() => Navigator.pop(context);
    return PopScope(
      // O programa já vai fechar: ninguém começa a cantar agora.
      canPop: !opening,
      child: AlertDialog(
        backgroundColor: Palco.surface,
        title: Text(
          tr.updateTitle(widget.version.version),
          style: sora(22, FontWeight.w700),
        ),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: running ? _progress(opening, downloading) : _offer(),
          ),
        ),
        actions: opening
            ? null
            : running
            ? [
                StageButton(tr.uvrStop, onPressed: cancelUpdate),
                StageButton(
                  tr.uvrHide,
                  primary: true,
                  autofocus: true,
                  onPressed: close,
                ),
              ]
            : [
                StageButton(
                  tr.updateNews,
                  onPressed: () => openSite(which: Site.lastRelease),
                ),
                StageButton(tr.updateLater, onPressed: close),
                StageButton(
                  tr.uvrStart,
                  primary: true,
                  autofocus: true,
                  icon: Icons.download_rounded,
                  onPressed: _starting ? null : _start,
                ),
              ],
      ),
    );
  }

  Widget _text(String text, {Color color = Palco.secondary}) =>
      Text(text, style: inter(15, color: color));

  List<Widget> _offer() {
    final error = _error ?? _status?.error;
    if (error != null) {
      final (title, detail) = problemText(error);
      return [_text('$title. $detail', color: Palco.bad)];
    }
    return [
      _text(tr.updateWhat(coreVersion(), '${widget.version.sizeMb.ceil()}')),
    ];
  }

  List<Widget> _progress(bool opening, bool downloading) {
    final wait = widget.waitFor();
    return [
      LinearProgressIndicator(
        value: downloading ? _status!.done : null,
        minHeight: 8,
        borderRadius: BorderRadius.circular(4),
        color: Palco.turquoise,
        backgroundColor: Palco.veil(.06),
      ),
      _text(
        downloading
            ? _downloading(_status!)
            : opening || wait == null
            ? tr.updateOpening
            : tr.updateWait(wait),
        color: Palco.turquoise,
      ),
      if (downloading) _text(tr.updateDownloadingHint(widget.version.version)),
    ];
  }
}
