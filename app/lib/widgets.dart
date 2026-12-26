import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'src/rust/api.dart';
import 'texts.dart';
import 'theme.dart';

/// Desenha a tela no tamanho do protótipo e amplia ou reduz para a janela: na TV a letra cresce junto.
class StageScale extends StatelessWidget {
  const StageScale({super.key, required this.child});

  final Widget child;

  static const _design = Size(1280, 760);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.biggest.isEmpty) return const SizedBox();
      final w = box.maxWidth / _design.width;
      final h = box.maxHeight / _design.height;
      final size = box.biggest / (w < h ? w : h);
      return FittedBox(
        fit: BoxFit.fill,
        child: SizedBox.fromSize(
          size: size,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(size: size),
            child: child,
          ),
        ),
      );
    },
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Palco.panel,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Palco.veil(.07)),
    ),
    child: child,
  );
}

/// Contorno coral em volta do que está com o foco do teclado.
class FocusRing extends StatelessWidget {
  const FocusRing({
    super.key,
    required this.on,
    required this.radius,
    required this.child,
  });

  final bool on;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: on ? _RingPainter(radius) : null,
    child: child,
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.radius);

  final double radius;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      (Offset.zero & size).inflate(4.5),
      Radius.circular(radius + 4.5),
    ),
    Paint()
      ..color = Palco.coral
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3,
  );

  @override
  bool shouldRepaint(_RingPainter old) => old.radius != radius;
}

/// Texto com a letra do atalho sublinhada.
class Mnemonic extends StatelessWidget {
  const Mnemonic(this.label, {super.key, this.letter, this.style});

  final String label;
  final String? letter;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (letter == null) return Text(label, style: style);
    final at = label.toLowerCase().indexOf(letter!.toLowerCase());
    // Em outro idioma a letra pode não estar no nome.
    if (at < 0) return Text('$label ($letter)', style: style);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: label.substring(0, at)),
          TextSpan(
            text: label[at],
            style: const TextStyle(decoration: TextDecoration.underline),
          ),
          TextSpan(text: label.substring(at + 1)),
        ],
      ),
    );
  }
}

class StageButton extends StatefulWidget {
  const StageButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.letter,
    this.primary = false,
    this.autofocus = false,
    this.dimmed = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Cinza como um botão desligado, mas responde: quem insiste fica sabendo o motivo.
  final bool dimmed;
  final IconData? icon;

  /// Letra do atalho, sublinhada no rótulo.
  final String? letter;
  final bool primary;
  final bool autofocus;

  @override
  State<StageButton> createState() => _StageButtonState();
}

class _StageButtonState extends State<StageButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.primary ? Palco.background : Palco.text;
    return Opacity(
      opacity: widget.onPressed == null || widget.dimmed ? .45 : 1,
      child: FocusRing(
        on: _focused,
        radius: 14,
        child: Material(
          color: widget.primary ? Palco.coral : Palco.veil(.04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: widget.primary
                ? BorderSide.none
                : BorderSide(color: Palco.veil(.14)),
          ),
          child: InkWell(
            autofocus: widget.autofocus,
            borderRadius: BorderRadius.circular(14),
            onTap: widget.onPressed,
            onFocusChange: (on) => setState(() => _focused = on),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 20, color: color),
                    const SizedBox(width: 8),
                  ],
                  Mnemonic(
                    widget.label,
                    letter: widget.letter,
                    style: inter(15, weight: FontWeight.w700, color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, required this.id, this.size = 72});

  final String name;
  final int id;
  final double size;

  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    final first = words.first.characters;
    final text = words.length > 1
        ? '${first.first}${words.last.characters.first}'
        : first.take(2).toString();
    return text.toUpperCase();
  }

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: Palco.avatars[id % Palco.avatars.length],
    child: Text(
      initials(name),
      style: sora(size / 3, FontWeight.w800, color: Palco.background),
    ),
  );
}

/// Barrinhas com o volume do microfone.
class LevelBars extends StatelessWidget {
  const LevelBars(this.levelDb, {this.clipping = false, super.key});

  final double levelDb;

  /// Estourou há pouco: as barras acesas ficam vermelhas.
  final bool clipping;

  @override
  Widget build(BuildContext context) => Semantics(
    label: tr.micLevel,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 2,
      children: [
        // O volume mínimo padrão para haver voz é -50 dB.
        for (final (i, db) in const [-50, -40, -30, -20].indexed)
          Container(
            width: 4,
            height: 6.0 + 4 * i,
            decoration: BoxDecoration(
              color: levelDb > db
                  ? (clipping ? Palco.bad : Palco.good)
                  : Palco.veil(.15),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
      ],
    ),
  );
}

/// Passos até começar a cantar.
class Steps extends StatelessWidget {
  const Steps(this.current, {super.key});

  final int current;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      for (final (i, label) in [tr.step2, tr.step3, tr.step1].indexed) ...[
        if (i > 0) Container(width: 28, height: 1, color: Palco.veil(.18)),
        CircleAvatar(
          radius: 11,
          backgroundColor: i + 1 == current ? Palco.coral : Palco.raised,
          child: Text(
            '${i + 1}',
            style: inter(
              12,
              weight: FontWeight.w700,
              color: switch (i + 1 - current) {
                0 => Palco.background,
                < 0 => Palco.text,
                _ => Palco.secondary,
              },
            ),
          ),
        ),
        Text(
          label,
          style: inter(
            13,
            weight: FontWeight.w600,
            color: switch (i + 1 - current) {
              0 => Palco.coral,
              < 0 => Palco.text,
              _ => Palco.secondary,
            },
          ),
        ),
      ],
    ],
  );
}

/// Conteúdo de uma seção, com as teclas no rodapé.
class StagePage extends StatelessWidget {
  const StagePage({super.key, required this.child, required this.keys});

  final Widget child;

  /// Tecla e o que ela faz.
  final List<(String, String)> keys;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(44, 36, 44, 20),
          child: child,
        ),
      ),
      Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 44),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Palco.veil(.06))),
        ),
        child: KeyHints(keys),
      ),
    ],
  );
}

class KeyHints extends StatelessWidget {
  const KeyHints(this.keys, {super.key});

  final List<(String, String)> keys;

  // Muitas teclas numa janela estreita: a linha encolhe inteira em vez de cortar.
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: _row(),
  );

  Widget _row() => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 22,
    children: [
      for (final (key, action) in keys)
        Row(
          spacing: 6,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: Palco.raised,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Palco.veil(.12)),
              ),
              child: Text(
                key,
                style: inter(11, weight: FontWeight.w600, color: Palco.text),
              ),
            ),
            Text(action, style: inter(12, color: Palco.secondary)),
          ],
        ),
    ],
  );
}

/// Aviso no meio da tela: carregando, vazio ou erro.
class Notice extends StatelessWidget {
  const Notice(
    this.title, {
    super.key,
    this.detail,
    this.busy = false,
    this.action,
  });

  final String title;
  final String? detail;
  final bool busy;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          if (busy) const CircularProgressIndicator(color: Palco.coral),
          Text(
            title,
            textAlign: TextAlign.center,
            style: sora(22, FontWeight.w700, color: Palco.text),
          ),
          if (detail != null)
            Text(
              detail!,
              textAlign: TextAlign.center,
              style: inter(15, color: Palco.secondary),
            ),
          ?action,
        ],
      ),
    ),
  );
}

/// Tempo mínimo da tela de [whileSaving]: menos que isso seria só um piscar.
const _savingAtLeast = Duration(milliseconds: 500);

/// Cobre o programa inteiro com a roda e [text] até [job] terminar, e devolve o que ele devolver (ou falha com ele).
/// Para tudo o que leva tempo para salvar (pedido do dono, 0.28.0); nenhuma tecla nem clique passa enquanto isso.
Future<T> whileSaving<T>(
  BuildContext context,
  String text,
  Future<T> job,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final cover = PageRouteBuilder<void>(
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (_, _, _) => PopScope(
      canPop: false,
      child: Scaffold(
        body: Focus(autofocus: true, child: Notice(text, busy: true)),
      ),
    ),
  );
  unawaited(navigator.push(cover));
  final least = Future<void>.delayed(_savingAtLeast);
  try {
    return await job;
  } finally {
    await least;
    if (cover.isActive) navigator.removeRoute(cover);
  }
}

/// Aviso passageiro embaixo da tela.
/// Sobe quando músicas novas ficam prontas (fim de um preparo): a biblioteca lê a lista de novo.
final songsChanged = ValueNotifier<int>(0);

void tell(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..clearSnackBars()
  ..showSnackBar(SnackBar(content: Text(text)));

/// Onde fica a conta do YouTube nas configurações.
String get songSettings => '${tr.sectionSettings} > ${tr.catSongs}';

/// O que aconteceu e o que fazer.
(String, String) problemText(Object error) => error is AppError
    ? textOf(error.problem, error.detail)
    : (tr.errUnknown, '$error');

(String, String) textOf(Problem problem, [String? detail]) {
  final why = detail ?? '?';
  return switch (problem) {
    Problem.noMicrophone => (tr.errNoMic, tr.errNoMicDo),
    Problem.noOutput => (tr.errNoOutput, tr.errNoOutputDo),
    Problem.audioDevice => (tr.errAudio, tr.errAudioDo(why)),
    Problem.brokenSong => (
      tr.errSong,
      detail == null ? tr.errSongDo : tr.errSongLine(detail),
    ),
    Problem.musicMissing => (tr.errMusicMissing, tr.errMusicMissingDo),
    Problem.musicUnreadable => (tr.errMusic, tr.errMusicDo(why)),
    Problem.emptyName => (tr.errName, tr.errNameDo),
    Problem.nameTaken => (tr.errNameTaken, tr.errNameTakenDo),
    Problem.newerDatabase => (tr.errNewer, tr.errNewerDo),
    Problem.storage => (tr.errStorage, tr.errStorageDo(why)),
    Problem.toneToolMissing => (tr.errTool, tr.errToolDo),
    Problem.toneFailed => (tr.errTone, tr.errToneDo(why)),
    Problem.cancelled => (tr.errCancelled, tr.errCancelledDo),
    Problem.voiceMissing => (tr.errVoice, tr.errVoiceDo),
    Problem.exportFailed => (tr.errExport, tr.errExportDo(why)),
    Problem.videoToolMissing => (tr.errVideoTool, tr.errVideoToolDo),
    Problem.notHeard => (tr.errNotHeard, tr.errNotHeardDo),
    Problem.uvrMissing => (tr.errNoUvr, tr.errNoUvrDo),
    Problem.uvrUnfinished => (tr.errUvrUnfinished, tr.errUvrUnfinishedDo),
    Problem.updateUnfinished => (
      tr.errUpdateUnfinished,
      tr.errUpdateUnfinishedDo,
    ),
    Problem.folderExists => (tr.errFolderExists, tr.errFolderExistsDo),
    Problem.downloadFailed => (tr.errDownload, tr.errDownloadDo(why)),
    Problem.ageRestricted => (
      tr.errAgeRestricted,
      tr.errAgeRestrictedDo(songSettings),
    ),
    Problem.ageRestrictedAccount => (tr.errAgeAccount, tr.errAgeAccountDo(why)),
    Problem.cookiesFailed => (
      tr.errCookies,
      tr.errCookiesDo(songSettings, why),
    ),
    Problem.separationFailed => (tr.errSeparation, tr.errSeparationDo(why)),
    Problem.noStems => (tr.errNoStems, tr.errNoStemsDo(why)),
    Problem.networkFailed => (tr.errNetwork, tr.errNetworkDo(why)),
    Problem.corrupted => (tr.errCorrupted, tr.errCorruptedDo(why)),
    Problem.diskFull => (tr.errDiskFull, tr.errDiskFullDo(why)),
    Problem.usdbOff => (tr.errUsdbOff, tr.errUsdbOffDo),
    Problem.usdbLoginInvalid => (tr.errUsdbLogin, tr.errUsdbLoginDo),
    Problem.usdbRegisterRefused => (tr.errUsdbRegister, tr.errUsdbRegisterDo),
    Problem.usdbNotLoggedIn => (tr.errUsdbSession, tr.errUsdbSessionDo),
    Problem.usdbSiteChanged => (tr.errUsdbSite, tr.errUsdbSiteDo),
    Problem.usdbBusy => (tr.errUsdbBusy, tr.errUsdbBusyDo),
    Problem.usdbUnreachable => (tr.errUsdbOffline, tr.errUsdbOfflineDo(why)),
  };
}
