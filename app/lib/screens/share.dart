import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show Int64List;
import 'package:material_ui/material_ui.dart';

import '../online.dart';
import '../rows.dart';
import '../src/rust/api/exercise.dart' show ScaleRequest, scaleOfChart;
import '../src/rust/api/online.dart'
    show
        ShareTarget,
        Sharing,
        UploadStatus,
        autoVoice,
        setSharing,
        shareTargets,
        sharing;
import '../src/rust/api/recordings.dart';
import '../src/rust/api/share.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'fetch_song.dart';
import 'online.dart' show onlineProblemText;
import 'scale.dart' show writeScale;
import 'scores.dart' show uploadText;

String _why(Object e) =>
    e is OnlineError ? onlineProblemText(e) : problemText(e).$1;

/// O que vai ao placar mundial além da nota e da voz: o `.txt` da música, se foi criada aqui e a pessoa deixou.
typedef SendPlan = ({ShareTarget target, String? txt});

/// Os botões de [askShare] que não mandam nada.
enum Declined { onlySave, cancel }

/// Pergunta o que mandar, numa janela só: a nota com a voz e, se a música foi criada aqui, as notas e a letra. O que a
/// pessoa mandou lembrar não é perguntado de novo; sem nada a perguntar, nem abre. [atResult] = o outro botão é "Só
/// salvar"; [offer] = o [txtToOffer] já pedido. Devolve um [SendPlan] ou um [Declined].
Future<Object> askShare(
  BuildContext context,
  ShareTarget target, {
  required bool atResult,
  Future<String?>? offer,
}) async {
  final (known, always, made) = await (
    sharing(account: target.account),
    autoVoice(),
    offer ?? txtToOffer(target),
  ).wait;
  final voice = known.voice || always;
  final txt = known.txt;
  if (voice && (made == null || txt != null)) {
    return (target: target, txt: txt == true ? made : null);
  }
  if (!context.mounted) return Declined.cancel;
  final answer = await showDialog<Object>(
    context: context,
    builder: (_) => _ShareDialog(
      username: target.username,
      voice: !voice,
      txt: made == null ? null : txt ?? true,
      atResult: atResult,
    ),
  );
  if (answer is! _Answer) return answer ?? Declined.cancel;
  if (answer.remember) {
    await setSharing(
      account: target.account,
      answer: Sharing(
        voice: known.voice || !voice,
        txt: made == null ? txt : answer.txt,
      ),
    );
  }
  return (target: target, txt: answer.txt ? made : null);
}

/// O `.txt` a oferecer: de uma música criada aqui, que a conta ainda não compartilha.
Future<String?> txtToOffer(ShareTarget t) async {
  try {
    final txt = await txtToShare(hash: t.songHash);
    if (txt == null) return null;
    final shared = await Online.instance
        .sharedTxts(t.account)
        .timeout(const Duration(seconds: 4));
    return shared == null || shared.contains(t.songHash) ? null : txt;
  } catch (_) {
    // Sem internet: dá para compartilhar depois, em Placar > Mundial.
    return null;
  }
}

typedef _Answer = ({bool txt, bool remember});

class _ShareDialog extends StatefulWidget {
  const _ShareDialog({
    required this.username,
    required this.voice,
    required this.txt,
    required this.atResult,
  });

  final String username;

  /// Falta autorizar a nota com a voz (senão, só as notas e a letra).
  final bool voice;

  /// A caixa das notas e da letra, marcada ou não; `null` = a música não foi criada aqui.
  final bool? txt;
  final bool atResult;

  @override
  State<_ShareDialog> createState() => _ShareDialogState();
}

class _ShareDialogState extends State<_ShareDialog> {
  late bool _txt = widget.txt ?? false;

  /// Só vale se a pessoa compartilhar.
  bool _remember = false;

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Palco.surface,
    title: Text(
      widget.voice ? tr.shareAsk : tr.txtAsk,
      style: sora(22, FontWeight.w700),
    ),
    content: SizedBox(
      width: 500,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.voice)
              Text(tr.shareDetail, style: inter(15, color: Palco.secondary)),
            const SizedBox(height: 10),
            if (widget.txt != null)
              _check(
                tr.shareTxtToo,
                tr.shareTxtWhy,
                _txt,
                (on) => setState(() => _txt = on),
              ),
            _check(
              tr.shareNoAsk,
              tr.shareNoAskHint(widget.username),
              _remember,
              (on) => setState(() => _remember = on),
            ),
          ],
        ),
      ),
    ),
    actions: [
      StageButton(
        widget.atResult ? tr.saveOnly : tr.cancel,
        onPressed: () => Navigator.pop(
          context,
          widget.atResult ? Declined.onlySave : Declined.cancel,
        ),
      ),
      StageButton(
        tr.txtYes,
        icon: Icons.cloud_upload_outlined,
        primary: true,
        autofocus: true,
        onPressed: () =>
            Navigator.pop(context, (txt: _txt, remember: _remember)),
      ),
    ],
  );

  Widget _check(
    String title,
    String hint,
    bool value,
    ValueChanged<bool> onChanged,
  ) => CheckboxListTile(
    value: value,
    onChanged: (on) => onChanged(on ?? false),
    controlAffinity: ListTileControlAffinity.leading,
    contentPadding: EdgeInsets.zero,
    activeColor: Palco.coral,
    title: Text(title, style: inter(15, weight: FontWeight.w600)),
    subtitle: Text(hint, style: inter(13, color: Palco.secondary)),
  );
}

/// Manda uma sessão já salva ao placar mundial. Devolve o estado depois da tentativa; `null` = desistiu, não dava ou
/// falhou (o motivo já foi mostrado). [better] = a nota igual ou maior que a pessoa já tem lá nesta música: só diz isso.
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
  try {
    final targets = await shareTargets(sessions: Int64List.fromList([session]));
    if (!context.mounted) return null;
    if (targets.isEmpty) {
      tell(context, uploadText(UploadStatus.noAccount));
      return null;
    }
    final plan = await askShare(context, targets.first, atResult: false);
    if (plan is! SendPlan || !context.mounted) return null;
    return await sendPlan(context, session, plan);
  } catch (e) {
    if (context.mounted) tell(context, _why(e));
    return null;
  }
}

/// Manda a sessão e o que mais a pessoa deixou, dizendo o resultado. `null` = falhou.
Future<UploadStatus?> sendPlan(
  BuildContext context,
  int session,
  SendPlan plan,
) async {
  tell(context, tr.shareWorking);
  try {
    final after = await Online.instance.send(session);
    final said = await sendTxt(plan, after);
    if (context.mounted) tell(context, said);
    return after;
  } catch (e) {
    if (context.mounted) tell(context, _why(e));
    return null;
  }
}

/// Depois da nota, as notas e a letra, se a pessoa deixou. O servidor só as aceita com a sessão lá. Devolve o que dizer.
Future<String> sendTxt(SendPlan plan, UploadStatus after) async {
  final (:target, :txt) = plan;
  if (txt == null) return uploadText(after);
  if (after == UploadStatus.sent) {
    try {
      await Online.instance.shareTxt(target.account, target.songHash, txt);
      return tr.sentWithTxt;
    } catch (_) {}
  }
  return '${uploadText(after)}. ${tr.txtLater}';
}

/// Compartilha o `.txt` da música com estas notas, se a pessoa autorizar. `true` = foi.
Future<bool> shareSongTxt(
  BuildContext context,
  String account,
  String hash,
) async {
  final yes = await confirm(
    context,
    title: tr.txtAsk,
    detail: tr.txtDetail,
    yes: tr.txtYes,
    no: tr.txtNo,
    yesFirst: true,
  );
  if (!yes || !context.mounted) return false;
  return _changeTxt(context, tr.txtDone, () async {
    final txt = await txtToShare(hash: hash);
    if (txt == null) throw const OnlineError(OnlineProblem.other);
    await Online.instance.shareTxt(account, hash, txt);
  });
}

/// O `.txt` que quem criou a música compartilhou; sem ele ainda dá para ouvir a voz.
Future<String?> _sharedTxt(String hash) async {
  try {
    return await Online.instance.songTxt(hash);
  } catch (_) {
    return null;
  }
}

/// Tira do ar o `.txt` compartilhado. `true` = saiu.
Future<bool> unshareSongTxt(
  BuildContext context,
  String account,
  String hash,
) async {
  final yes = await confirm(
    context,
    title: tr.txtStopAsk,
    detail: tr.txtStopDetail,
    yes: tr.txtStop,
  );
  if (!yes || !context.mounted) return false;
  return _changeTxt(
    context,
    tr.txtStopped,
    () => Online.instance.shareTxt(account, hash, null),
  );
}

Future<bool> _changeTxt(
  BuildContext context,
  String done,
  Future<void> Function() change,
) async {
  try {
    await whileSaving(context, tr.saving, change());
    if (context.mounted) tell(context, done);
    return true;
  } catch (e) {
    if (context.mounted) tell(context, _why(e));
    return false;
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
      final scale = scaleOfChart(chart: s.chart, restMs: rest);
      // Criada no programa: quem criou pode ter compartilhado o `.txt`.
      final made = scale == null && heard.usdb == null
          ? await _sharedTxt(heard.songHash)
          : null;
      if (!context.mounted) return null;
      final got = await _bring(
        context,
        artist: s.artist,
        title: s.title,
        hash: heard.songHash,
        scale: scale,
        usdb: heard.usdb,
        made: made,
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
/// a criada no programa vem do `.txt` que quem criou compartilhou ([made]);
/// das outras ([unknown] explica), só a voz. Devolve o `.txt` (`null` nele = só a voz); `null` = a pessoa desistiu.
Future<({String? txt})?> _bring(
  BuildContext context, {
  required String artist,
  required String title,
  required String? hash,
  required ScaleRequest? scale,
  required int? usdb,
  String? made,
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
  final known = hash != null && (usdb != null || made != null);
  final choice = await _askMissing(
    context,
    '$title · $artist',
    !known
        ? unknown
        : made != null
        ? tr.hearMissingMade
        : tr.hearMissingDownload,
    download: known,
  );
  if (choice == null || !context.mounted) return null;
  if (choice == _Missing.voice || !known) return (txt: null);
  final fetched = await showDialog<Fetched>(
    context: context,
    // Um clique fora não perde o andamento.
    barrierDismissible: false,
    builder: (_) => FetchSong(
      artist: artist,
      title: title,
      usdb: usdb,
      txt: made,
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
