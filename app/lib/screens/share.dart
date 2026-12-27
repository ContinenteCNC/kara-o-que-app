import 'package:material_ui/material_ui.dart';

import '../online.dart';
import '../rows.dart';
import '../src/rust/api/exercise.dart' show ScaleRequest, scaleOfChart;
import '../src/rust/api/online.dart' show UploadStatus;
import '../src/rust/api/recordings.dart';
import '../src/rust/api/share.dart';
import '../src/rust/api/usdb.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'fetch_song.dart';
import 'online.dart' show onlineProblemText;
import 'scale.dart' show writeScale;
import 'scores.dart' show uploadText;

String _why(Object e) =>
    e is OnlineError ? onlineProblemText(e) : problemText(e).$1;

/// Manda uma sessão ao placar mundial. Pergunta sempre: a nota vai com a voz da pessoa. Devolve o estado depois da
/// tentativa; `null` = desistiu, não dava ou falhou (o motivo já foi mostrado). [better] = a nota igual ou maior que a
/// pessoa já tem lá nesta música: só diz isso.
Future<UploadStatus?> sendOnline(
  BuildContext context,
  int session,
  UploadStatus status, {
  int? better,
}) async {
  if (status != UploadStatus.ready) {
    tell(context, uploadText(status));
    return null;
  }
  if (better != null) {
    tell(context, tr.shareBetter(points(better)));
    return null;
  }
  final yes = await confirm(
    context,
    title: tr.shareAsk,
    detail: tr.shareDetail,
    yes: tr.shareYes,
  );
  if (!yes || !context.mounted) return null;
  tell(context, tr.shareWorking);
  try {
    final after = await Online.instance.send(session);
    if (context.mounted) tell(context, uploadText(after));
    return after;
  } catch (e) {
    if (context.mounted) tell(context, _why(e));
    return null;
  }
}

/// Retira do placar mundial a sessão de uma nota da conta [account], se a pessoa confirmar. `true` = saiu.
Future<bool> withdrawOnline(
  BuildContext context,
  String account,
  int score,
) async {
  final yes = await confirm(
    context,
    title: tr.withdrawAsk,
    detail: tr.withdrawDetail,
    yes: tr.withdrawYes,
  );
  if (!yes || !context.mounted) return false;
  tell(context, tr.withdrawWorking);
  try {
    await Online.instance.withdraw(account, score);
    if (context.mounted) tell(context, tr.withdrawDone);
    return true;
  } catch (e) {
    if (context.mounted) tell(context, _why(e));
    return false;
  }
}

/// A autorização, de todas as contas deste PC, para mandar sozinho toda nota que vale, com a voz.
Future<bool> askAutoVoice(BuildContext context) => confirm(
  context,
  title: tr.autoVoiceAskAll,
  detail: tr.autoVoiceDetailAll,
  yes: tr.autoVoiceYes,
);

enum _Missing { download, voice }

/// Baixa a sessão de uma nota do placar mundial e acha a música na biblioteca, ou a traz de volta ([_bring]). Devolve
/// quem abre a sessão; `null` = não vai tocar agora.
Future<Future<Playback> Function()?> hearShared(
  BuildContext context,
  int score, {
  required bool english,
}) async {
  try {
    tell(context, tr.hearLoading);
    final heard = await Online.instance.hear(score);
    // As escalas com outra pausa têm o mesmo hash: é preciso a que foi cantada.
    final rest = await sharedRest(score: score);
    var txt = await songWithHash(hash: heard.songHash, restMs: rest);
    if (!context.mounted) return null;
    ScaffoldMessenger.of(context).clearSnackBars();
    if (txt == null) {
      final s = heard.session;
      final got = await _bring(
        context,
        artist: s.artist,
        title: s.title,
        hash: heard.songHash,
        scale: scaleOfChart(chart: s.chart, restMs: rest),
        usdb: heard.usdb,
        unknown: tr.hearMissingUnknown,
        english: english,
      );
      if (got == null) return null;
      txt = got.txt;
    }
    return () => Playback.openShared(shared: heard.session, txt: txt);
  } catch (e) {
    if (context.mounted) tell(context, _why(e));
    return null;
  }
}

/// Abre uma gravação deste PC. Se a música não está mais no lugar, procura as mesmas notas na biblioteca ou a traz de
/// volta ([_bring]). `null` = não vai tocar agora.
Future<Future<Playback> Function()?> openRecording(
  BuildContext context,
  String json, {
  required bool english,
}) async {
  try {
    final lost = await lostSong(json: json);
    if (lost == null) return () => Playback.open(json: json);
    if (!context.mounted) return null;
    var txt = lost.txt;
    if (txt == null) {
      final got = await _bring(
        context,
        artist: lost.artist,
        title: lost.title,
        hash: lost.hash,
        scale: lost.scale,
        usdb: lost.usdb,
        unknown: tr.lostUnknown,
        english: english,
      );
      if (got == null) return null;
      txt = got.txt;
    }
    return () => Playback.openLost(json: json, txt: txt);
  } catch (e) {
    if (context.mounted) tell(context, _why(e));
    return null;
  }
}

/// Uma música que não está neste computador: a escala é criada de novo, igual; a do USDB é baixada e preparada ali mesmo;
/// das outras ([unknown] explica), só a voz. Devolve o `.txt` (`null` nele = só a voz); `null` = a pessoa desistiu.
Future<({String? txt})?> _bring(
  BuildContext context, {
  required String artist,
  required String title,
  required String? hash,
  required ScaleRequest? scale,
  required int? usdb,
  required String unknown,
  required bool english,
}) async {
  if (scale != null) {
    final created = await whileSaving(
      context,
      tr.hearScale,
      writeScale(scale, remember: false),
    );
    return (txt: created.txt);
  }
  // Sem saber as notas, não daria para conferir se a versão baixada é a mesma.
  final known = hash != null && usdb != null;
  final choice = await _askMissing(
    context,
    '$title · $artist',
    known ? tr.hearMissingDownload : unknown,
    download: known,
  );
  if (choice == null || !context.mounted) return null;
  if (choice == _Missing.voice || !known) return (txt: null);
  final fetched = await showDialog<Fetched>(
    context: context,
    // Um clique fora não perde o andamento.
    barrierDismissible: false,
    builder: (_) => FetchSong(
      song: UsdbSong(
        id: usdb,
        artist: artist,
        title: title,
        extra: const [],
        have: UsdbHave.no,
      ),
      hash: hash,
      english: english,
    ),
  );
  return switch (fetched) {
    // Fechou: o que já começou continua na fila.
    null => null,
    FetchedSong(:final txt) => (txt: txt),
    FetchedVoiceOnly() => (txt: null),
  };
}

Future<_Missing?> _askMissing(
  BuildContext context,
  String song,
  String detail, {
  required bool download,
}) => showDialog<_Missing>(
  context: context,
  builder: (context) => AlertDialog(
    backgroundColor: Palco.surface,
    title: Text(tr.hearMissing, style: sora(22, FontWeight.w700)),
    content: SizedBox(
      width: 460,
      child: Text('$song\n\n$detail', style: inter(15, color: Palco.secondary)),
    ),
    actions: [
      StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
      StageButton(
        tr.hearOnlyVoice,
        primary: !download,
        autofocus: !download,
        onPressed: () => Navigator.pop(context, _Missing.voice),
      ),
      if (download)
        StageButton(
          tr.hearDownload,
          primary: true,
          autofocus: true,
          onPressed: () => Navigator.pop(context, _Missing.download),
        ),
    ],
  ),
);
