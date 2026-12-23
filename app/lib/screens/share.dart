import 'package:material_ui/material_ui.dart';

import '../online.dart';
import '../rows.dart';
import '../src/rust/api/exercise.dart' show scaleOfChart;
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

/// A autorização, por conta, para mandar sozinho toda nota que vale, com a voz.
Future<bool> askAutoVoice(BuildContext context, String username) => confirm(
  context,
  title: tr.autoVoiceAsk(username),
  detail: tr.autoVoiceDetail,
  yes: tr.autoVoiceYes,
);

enum _Missing { download, voice }

/// Baixa a sessão de uma nota do placar mundial e acha a música na biblioteca. Uma escala que não está aqui é criada de
/// novo, igual; uma música, baixada e preparada ali mesmo, se a sessão diz qual é a versão do USDB. Ou só a voz. Devolve quem abre a sessão; `null` = não vai tocar agora.
Future<Future<Playback> Function()?> hearShared(
  BuildContext context,
  int score, {
  required bool english,
}) async {
  try {
    tell(context, tr.hearLoading);
    final heard = await Online.instance.hear(score);
    var txt = await songWithHash(hash: heard.songHash);
    if (!context.mounted) return null;
    ScaffoldMessenger.of(context).clearSnackBars();
    if (txt == null) {
      if (scaleOfChart(chart: heard.session.chart) case final scale?) {
        tell(context, tr.hearScale);
        txt = (await writeScale(scale, remember: false)).txt;
        if (!context.mounted) return null;
      }
    }
    if (txt == null) {
      final choice = await _askMissing(context, heard);
      if (choice == null) return null;
      if (choice == _Missing.download && context.mounted) {
        final fetched = await _fetch(context, heard, english: english);
        if (fetched == null) return null;
        if (fetched is FetchedSong) txt = fetched.txt;
      }
    }
    return () => Playback.openShared(shared: heard.session, txt: txt);
  } catch (e) {
    if (context.mounted) tell(context, _why(e));
    return null;
  }
}

Future<_Missing?> _askMissing(BuildContext context, Heard heard) =>
    showDialog<_Missing>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Palco.surface,
        title: Text(tr.hearMissing, style: sora(22, FontWeight.w700)),
        content: SizedBox(
          width: 460,
          child: Text(
            [
              '${heard.session.title} · ${heard.session.artist}',
              heard.usdb == null
                  ? tr.hearMissingUnknown
                  : tr.hearMissingDownload,
            ].join('\n\n'),
            style: inter(15, color: Palco.secondary),
          ),
        ),
        actions: [
          StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
          StageButton(
            tr.hearOnlyVoice,
            primary: heard.usdb == null,
            autofocus: heard.usdb == null,
            onPressed: () => Navigator.pop(context, _Missing.voice),
          ),
          if (heard.usdb != null)
            StageButton(
              tr.hearDownload,
              primary: true,
              autofocus: true,
              onPressed: () => Navigator.pop(context, _Missing.download),
            ),
        ],
      ),
    );

/// Baixa e prepara a música com o andamento na tela. `null` = a pessoa fechou (o que já começou continua na fila).
Future<Fetched?> _fetch(
  BuildContext context,
  Heard heard, {
  required bool english,
}) => showDialog<Fetched>(
  context: context,
  // Um clique fora não perde o andamento.
  barrierDismissible: false,
  builder: (_) => FetchSong(
    song: UsdbSong(
      id: heard.usdb!,
      artist: heard.session.artist,
      title: heard.session.title,
      extra: const [],
      have: UsdbHave.no,
    ),
    hash: heard.songHash,
    english: english,
  ),
);
