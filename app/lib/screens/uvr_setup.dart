import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../src/rust/api.dart';
import '../src/rust/api/prepare.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'add_songs.dart' show prepLeft;

/// Sobe quando o UVR acaba de ser instalado: quem mostra que ele falta lê de novo.
final uvrInstalled = ValueNotifier<int>(0);

/// Este erro se resolve instalando o UVR.
bool needsUvr(Object? error) =>
    error is AppError &&
    switch (error.problem) {
      Problem.uvrMissing ||
      Problem.uvrUnfinished ||
      Problem.videoToolMissing ||
      Problem.toneToolMissing => true,
      _ => false,
    };

/// "Instalar o UVR", para qualquer mensagem que diga que ele falta.
class UvrButton extends StatelessWidget {
  const UvrButton({super.key, this.primary = true, this.onDone});

  final bool primary;

  /// Depois de instalado, se a janela ficou aberta até o fim.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) => StageButton(
    tr.uvrInstall,
    primary: primary,
    icon: Icons.download_rounded,
    onPressed: () async {
      if (await installUvr(context)) onDone?.call();
    },
  );
}

/// A janela [installUvr] está à vista: ela mesma conta como terminou.
bool uvrDialogOpen = false;

/// Escolhe a versão para a placa de vídeo, baixa e abre o instalador do UVR. `true` = ficou instalado.
/// Esconder a janela não para o download.
Future<bool> installUvr(BuildContext context) async {
  uvrDialogOpen = true;
  try {
    return await showDialog<bool>(
          context: context,
          builder: (_) => const _UvrSetup(),
        ) ??
        false;
  } finally {
    uvrDialogOpen = false;
  }
}

/// O andamento em uma linha; `null` = nada andando.
String? uvrSetupLine(UvrSetupStatus? s) => switch (s?.state) {
  UvrSetupState.downloading => [
    percent(s!.done),
    if (s.secondsLeft case final l?) prepLeft(l),
  ].join(' · '),
  UvrSetupState.ready => tr.uvrReady,
  UvrSetupState.opening => tr.uvrOpening,
  UvrSetupState.installing => tr.uvrInstalling,
  _ => null,
};

String _label(UvrPackage p) => switch (p) {
  UvrPackage.standard => tr.uvrPackStandard,
  UvrPackage.rtx50 => tr.uvrPackRtx50,
  UvrPackage.amd => tr.uvrPackAmd,
  UvrPackage.directMl => tr.uvrPackDirectMl,
};

class _UvrSetup extends StatefulWidget {
  const _UvrSetup();

  @override
  State<_UvrSetup> createState() => _UvrSetupState();
}

class _UvrSetupState extends State<_UvrSetup> {
  Timer? _timer;
  UvrOffer? _offer;
  UvrPackage? _package;
  UvrSetupStatus? _status = uvrSetupStatus();
  Object? _error;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _look();
    _timer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => setState(() => _status = uvrSetupStatus()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _look() async {
    try {
      final offer = await uvrOffer();
      if (!mounted) return;
      setState(() {
        _offer = offer;
        _package ??= offer.suggested;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _start() async {
    final package = _package;
    if (package == null || _starting) return;
    setState(() {
      _error = null;
      _starting = true;
    });
    try {
      await startUvrSetup(package: package, english: tr.localeName != 'pt');
    } catch (e) {
      _error = e;
    }
    if (!mounted) return;
    setState(() {
      _starting = false;
      _status = uvrSetupStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final state = status?.state;
    final done = state == UvrSetupState.done;
    final line = uvrSetupLine(status);
    final downloaded =
        state == UvrSetupState.opening || state == UvrSetupState.installing;
    final offer = _offer;
    return AlertDialog(
      backgroundColor: Palco.surface,
      title: Text(tr.uvrInstallTitle, style: sora(22, FontWeight.w700)),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: done
              ? [_text(tr.uvrDone, color: Palco.good)]
              : line != null
              ? _progress(status!, line, downloaded)
              : offer == null
              ? [if (_error case final e?) _failure(e)]
              : _choose(offer, _error ?? status?.error),
        ),
      ),
      actions: [
        if (done)
          StageButton(
            tr.continueAction,
            primary: true,
            autofocus: true,
            onPressed: () => Navigator.pop(context, true),
          )
        else if (line != null) ...[
          // Com a janela do UVR aberta, quem cancela é ela.
          if (!downloaded) StageButton(tr.uvrStop, onPressed: cancelUvrSetup),
          if (state == UvrSetupState.installing)
            StageButton(tr.uvrShow, onPressed: showUvrSetup),
          StageButton(
            tr.uvrHide,
            primary: true,
            autofocus: true,
            onPressed: () => Navigator.pop(context, false),
          ),
        ] else ...[
          StageButton(
            tr.uvrDownload,
            onPressed: () => openSite(which: Site.uvr),
          ),
          StageButton(
            tr.cancel,
            onPressed: () => Navigator.pop(context, false),
          ),
          StageButton(
            tr.uvrStart,
            primary: true,
            autofocus: true,
            onPressed: offer == null || _starting ? null : _start,
          ),
        ],
      ],
    );
  }

  Widget _text(String text, {Color color = Palco.secondary}) =>
      Text(text, style: inter(15, color: color));

  Widget _failure(Object error) {
    final (title, detail) = problemText(error);
    return _text('$title. $detail', color: Palco.bad);
  }

  List<Widget> _progress(UvrSetupStatus status, String line, bool downloaded) =>
      [
        LinearProgressIndicator(
          value: downloaded ? null : status.done,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          color: Palco.turquoise,
          backgroundColor: Palco.veil(.06),
        ),
        _text(line, color: Palco.turquoise),
        if (!downloaded) _text(tr.uvrDownloadingHint),
      ];

  List<Widget> _choose(UvrOffer offer, Object? error) => [
    if (error != null) _failure(error) else _text(tr.uvrInstallWhy),
    _text(
      tr.uvrCards(offer.cards.isEmpty ? tr.uvrNoCard : offer.cards.join('; ')),
    ),
    RadioGroup<UvrPackage>(
      groupValue: _package,
      onChanged: (p) => setState(() => _package = p),
      child: Column(
        children: [
          for (final p in UvrPackage.values)
            RadioListTile<UvrPackage>(
              value: p,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: Palco.coral,
              title: Text(_label(p), style: inter(14)),
            ),
        ],
      ),
    ),
    Text(tr.uvrDoubt, style: inter(13, color: Palco.secondary)),
  ];
}
