import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../src/rust/api.dart';
import '../src/rust/api/prepare.dart';
import '../src/rust/api/share.dart';
import '../src/rust/api/usdb.dart';
import '../src/rust/api/usdb_queue.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'add_songs.dart' show confirmPrepare, issueText, prepRowOf, prepRowText;
import 'online.dart' show PasswordField, fieldDecoration;
import 'usdb.dart' show waitText;
import 'uvr_setup.dart';

/// Como terminou a janela [FetchSong].
sealed class Fetched {}

/// A música está na biblioteca: a sessão já pode abrir com ela.
class FetchedSong extends Fetched {
  FetchedSong(this.txt);

  final String txt;
}

/// A pessoa não quis esperar.
class FetchedVoiceOnly extends Fetched {}

/// Baixa do USDB (ou recebe de quem criou) e do YouTube e prepara a música que falta para ouvir a sessão de alguém,
/// mostrando o andamento, e fecha sozinha quando ela fica pronta. Fechar antes não para nada: a fila é do programa inteiro.
class FetchSong extends StatefulWidget {
  const FetchSong({
    super.key,
    required this.artist,
    required this.title,
    this.usdb,
    this.txt,
    required this.hash,
    required this.english,
  }) : assert(usdb != null || txt != null);

  final String artist;
  final String title;

  /// Número da música no USDB.
  final int? usdb;

  /// Ou o `.txt` que quem criou a música compartilhou.
  final String? txt;

  /// As notas cantadas: a versão baixada tem de ser a mesma.
  final String hash;
  final bool english;

  @override
  State<FetchSong> createState() => _FetchSongState();
}

class _FetchSongState extends State<FetchSong> {
  Timer? _timer;
  UsdbQueue? _queue;
  PrepStatus? _prep;

  /// Entrou na fila.
  bool _asked = false;
  bool _checking = false;

  /// Por que não vai dar; [_again] = tentar de novo pode resolver.
  String? _failure;
  bool _again = true;

  /// Falta o UVR: o botão instala em vez de tentar de novo.
  bool _noUvr = false;

  /// O USDB não aceitou o login guardado: pede outra vez.
  bool _login = false;

  /// O `.txt` recebido, na pasta de entrada, e se ele já entrou no preparo.
  String? _file;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) => _poll());
    // A janela do login abre por cima desta: só depois de ela existir.
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _fail(Object e) {
    final (title, detail) = problemText(e);
    _failure = '$title. $detail';
    _noUvr = needsUvr(e);
  }

  Future<void> _start() async {
    setState(() {
      _failure = null;
      _noUvr = false;
      _asked = false;
      _started = false;
    });
    final made = widget.txt;
    try {
      if (made == null && (_login || !await _signedIn())) {
        if (!mounted) return;
        final yes = await showDialog<bool>(
          context: context,
          builder: (_) => const _UsdbLogin(),
        );
        if (!mounted) return;
        if (yes != true) return Navigator.pop(context);
        _login = false;
      }
      final box = await inbox(english: widget.english);
      if (box.uvr == null) {
        throw const AppError(problem: Problem.uvrMissing);
      }
      if (box.toolsMissing || box.modelMissing || !box.noticeSeen) {
        if (!mounted) return;
        final yes = await confirmPrepare(context, box);
        if (!mounted) return;
        if (!yes) return Navigator.pop(context);
      }
      if (made != null) {
        _file = await receiveTxt(
          txt: made,
          hash: widget.hash,
          english: widget.english,
        );
        if (!mounted) return;
        _asked = true;
        return await _poll();
      }
      final queued = await usdbEnqueue(
        song: UsdbSong(
          id: widget.usdb!,
          artist: widget.artist,
          title: widget.title,
          extra: const [],
          have: UsdbHave.no,
        ),
        english: widget.english,
        prepare: true,
      );
      if (!mounted) return;
      if (queued) {
        _asked = true;
        _poll();
      } else {
        // Já está na biblioteca, e mesmo assim não serviu.
        setState(() {
          _failure = tr.fetchOther;
          _again = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _fail(e));
    }
  }

  /// `true` = há login no USDB, ou a senha guardada serviu.
  Future<bool> _signedIn() async {
    if ((await usdbState()).user != null) return true;
    try {
      return await usdbLoginSaved();
    } on AppError catch (e) {
      if (e.problem == Problem.usdbLoginInvalid) return false;
      rethrow;
    }
  }

  UsdbItem? get _item =>
      _queue?.items.where((i) => i.id == widget.usdb).firstOrNull;

  /// A música ficou pronta: abre, se for mesmo a que foi cantada.
  Future<void> _finish() async {
    _checking = true;
    try {
      final txt = await songWithHash(hash: widget.hash);
      if (!mounted) return;
      if (txt != null) return Navigator.pop(context, FetchedSong(txt));
      setState(() {
        _failure = tr.fetchOther;
        _again = false;
      });
    } catch (e) {
      if (mounted) setState(() => _fail(e));
    } finally {
      _checking = false;
    }
  }

  /// O andamento do `.txt` recebido: entra no preparo assim que der, e o resto é como o das outras.
  Future<void> _pollReceived() async {
    if (!_started) {
      _checking = true;
      try {
        _started = await prepareReceived(file: _file!, english: widget.english);
      } catch (e) {
        if (mounted) setState(() => _fail(e));
      } finally {
        _checking = false;
      }
      if (!mounted || !_started) return;
    }
    setState(() => _prep = prepStatus());
    final row = prepRowOf(_prep, _file);
    if (row?.state == PrepState.done) return _finish();
    if (row?.state == PrepState.failed) {
      setState(
        () => _fail(row!.error ?? const AppError(problem: Problem.storage)),
      );
    } else if (_prep?.failure case final e? when !_prep!.running) {
      setState(() => _fail(e));
    }
  }

  Future<void> _poll() async {
    if (!mounted || !_asked || _failure != null || _checking) return;
    if (_file != null) return _pollReceived();
    setState(() {
      _queue = usdbQueue();
      _prep = prepStatus();
    });
    final item = _item;
    if (item?.state == UsdbItemState.failed) {
      setState(() {
        if (item?.issue case final issue?) {
          _failure = issueText(issue);
        } else {
          _fail(item?.error ?? const AppError(problem: Problem.storage));
        }
      });
    } else if (item?.state == UsdbItemState.ready) {
      await _finish();
    } else if (_queue?.blocked case final e?) {
      setState(() {
        _login =
            e.problem == Problem.usdbNotLoggedIn ||
            e.problem == Problem.usdbLoginInvalid;
        _fail(e);
      });
    }
  }

  /// A etapa, e quanto dela já foi (`null` = não dá para saber).
  (String, double?) get _step {
    if (widget.txt != null) {
      return switch (_started ? prepRowOf(_prep, _file) : null) {
        final r? => (prepRowText(r), r.done),
        null => (tr.prepWaiting, null),
      };
    }
    final i = _item;
    if (_queue?.paused ?? false) return (tr.usdbQueuePaused, 0);
    return switch (i?.state) {
      null => (tr.usdbQueued, null),
      UsdbItemState.waiting => (tr.usdbQueued, null),
      UsdbItemState.downloading => (waitText(i?.wait), null),
      UsdbItemState.preparing => switch (prepRowOf(_prep, i?.file)) {
        final r? => (prepRowText(r), r.done),
        null => (tr.prepWaiting, null),
      },
      _ => (tr.prepWaiting, null),
    };
  }

  @override
  Widget build(BuildContext context) {
    final failure = _failure;
    final (step, done) = _step;
    return AlertDialog(
      backgroundColor: Palco.surface,
      title: Text(tr.fetchTitle, style: sora(22, FontWeight.w700)),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            Text(
              '${widget.title} · ${widget.artist}',
              style: inter(15, weight: FontWeight.w600),
            ),
            if (failure != null)
              Text(failure, style: inter(15, color: Palco.bad))
            else ...[
              LinearProgressIndicator(
                value: done,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: Palco.turquoise,
                backgroundColor: Palco.veil(.06),
              ),
              Text(step, style: inter(14, color: Palco.turquoise)),
              Text(tr.fetchHint, style: inter(14, color: Palco.secondary)),
            ],
          ],
        ),
      ),
      actions: [
        StageButton(tr.close, onPressed: () => Navigator.pop(context)),
        StageButton(
          tr.hearOnlyVoice,
          autofocus: true,
          primary: failure != null && !_again,
          onPressed: () => Navigator.pop(context, FetchedVoiceOnly()),
        ),
        if (failure != null && _noUvr)
          UvrButton(onDone: _start)
        else if (failure != null && _again)
          StageButton(tr.tryAgain, primary: true, onPressed: _start),
      ],
    );
  }
}

/// Entrar no USDB sem sair de onde se está. `true` = entrou.
class _UsdbLogin extends StatefulWidget {
  const _UsdbLogin();

  @override
  State<_UsdbLogin> createState() => _UsdbLoginState();
}

class _UsdbLoginState extends State<_UsdbLogin> {
  final _user = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _user.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await usdbLogin(
        user: _user.text,
        password: _password.text,
        remember: true,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final (title, detail) = problemText(e);
      setState(() {
        _busy = false;
        _error = '$title. $detail';
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Palco.surface,
    title: Text(tr.fetchLogin, style: sora(22, FontWeight.w700)),
    content: SizedBox(
      width: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(tr.fetchLoginHint, style: inter(15, color: Palco.secondary)),
          TextField(
            controller: _user,
            autofocus: true,
            autocorrect: false,
            decoration: fieldDecoration(tr.usdbUser),
          ),
          PasswordField(
            controller: _password,
            decoration: fieldDecoration(tr.usdbPassword, error: _error),
            onSubmitted: _go,
          ),
        ],
      ),
    ),
    actions: [
      StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
      StageButton(
        tr.usdbOpenRegister,
        icon: Icons.open_in_new_rounded,
        onPressed: () => openSite(which: Site.usdbRegister),
      ),
      StageButton(tr.usdbSignIn, primary: true, onPressed: _busy ? null : _go),
    ],
  );
}
