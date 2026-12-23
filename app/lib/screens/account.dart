import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../country.dart';
import '../online.dart';
import '../rows.dart';
import '../src/rust/api/library.dart';
import '../src/rust/api/online.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'online.dart';

/// Editar a conta online de [user] (com login): país, nome de usuário, email, senha e excluir.
Future<void> editAccount(BuildContext context, Singer user) =>
    showDialog<void>(context: context, builder: (_) => _Account(user));

class _Account extends StatefulWidget {
  const _Account(this.user);

  final Singer user;

  @override
  State<_Account> createState() => _AccountState();
}

class _AccountState extends State<_Account> {
  OnlineAccount? get _a => accountOf(widget.user);

  @override
  void initState() {
    super.initState();
    // O email novo aparece aqui assim que os links são confirmados.
    Online.instance.accounts.addListener(_changed);
    unawaited(Online.instance.refreshEmails());
  }

  @override
  void dispose() {
    Online.instance.accounts.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  Future<void> _country(OnlineAccount a) async {
    final picked = await pickCountry(context, a.country);
    if (picked == null || picked.code == a.country) return;
    try {
      await Online.instance.setCountry(a.id, picked.code);
    } catch (e) {
      if (mounted) tell(context, onlineProblemText(e));
    }
    if (mounted) setState(() {});
  }

  Future<void> _username(OnlineAccount a) async {
    final done = await showDialog<String>(
      context: context,
      builder: (_) => _Form(
        title: tr.accountUsername,
        fields: [(tr.onlineUsername, tr.onlineUsernameRule, false, a.username)],
        action: tr.save,
        run: (v) async {
          await Online.instance.changeUsername(a.id, v[0]);
          // Um nome só: o usuário deste PC passa a ter o nome novo.
          await linkSinger(
            singer: widget.user.id,
            account: a.id,
            username: v[0],
          );
          return v[0];
        },
      ),
    );
    if (done != null && mounted) {
      tell(context, tr.accountUsernameDone(done));
      setState(() {});
    }
  }

  Future<void> _email(OnlineAccount a) async {
    final done = await showDialog<String>(
      context: context,
      builder: (_) => _Form(
        title: tr.accountEmail,
        intro: tr.accountEmailIntro(a.email),
        fields: [
          (tr.accountNewEmail, null, false, ''),
          (tr.onlinePassword, null, true, ''),
        ],
        action: tr.accountEmailSend,
        run: (v) async {
          await Online.instance.changeEmail(a.id, v[1], v[0]);
          return v[0].trim();
        },
      ),
    );
    if (done != null && mounted) tell(context, tr.accountEmailSent(done));
  }

  Future<void> _password(OnlineAccount a) async {
    final done = await showDialog<String>(
      context: context,
      builder: (_) => _Form(
        title: tr.accountPassword,
        fields: [
          (tr.accountCurrentPassword, null, true, ''),
          (tr.accountNewPassword, tr.onlinePasswordHint, true, ''),
        ],
        action: tr.save,
        check: (v) => v[1].length < 8 ? tr.onlineWeakPassword : null,
        run: (v) async {
          await Online.instance.changePassword(a.id, v[0], v[1]);
          return '';
        },
      ),
    );
    if (done != null && mounted) tell(context, tr.accountPasswordDone);
  }

  Future<void> _delete(OnlineAccount a) async {
    final yes = await confirm(
      context,
      title: tr.accountDeleteAsk(a.username),
      detail: tr.accountDeleteDetail,
      yes: tr.accountDeleteGo,
    );
    if (!yes || !mounted) return;
    final done = await showDialog<String>(
      context: context,
      builder: (_) => _Form(
        title: tr.accountDelete,
        intro: tr.accountDeletePassword,
        fields: [(tr.onlinePassword, null, true, '')],
        action: tr.accountDeleteGo,
        deletes: true,
        run: (v) async {
          await Online.instance.deleteAccount(a.id, v[0]);
          // O usuário fica neste PC, só com o histórico.
          await unlinkSinger(singer: widget.user.id);
          await Online.instance.refreshPending();
          return '';
        },
      ),
    );
    if (done != null && mounted) {
      Navigator.pop(context);
      tell(context, tr.accountDeleted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = _a;
    if (a == null) {
      return AlertDialog(
        backgroundColor: Palco.surface,
        content: Text(tr.onlineNoLogin, style: inter(15)),
        actions: [
          StageButton(tr.close, onPressed: () => Navigator.pop(context)),
        ],
      );
    }
    Widget row(String label, String value, VoidCallback onPressed) =>
        ActionRow(label, hint: value, action: tr.change, onPressed: onPressed);
    return AlertDialog(
      backgroundColor: Palco.surface,
      title: Text(
        tr.accountTitle(a.username),
        style: sora(22, FontWeight.w700),
      ),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            row(tr.onlineUsername, a.username, () => _username(a)),
            row(tr.onlineEmail, a.email, () => _email(a)),
            row(tr.onlinePassword, '••••••••', () => _password(a)),
            row(
              tr.country,
              a.country == null ? tr.countryNone : countryName(a.country!),
              () => _country(a),
            ),
            ActionRow(
              tr.accountDelete,
              hint: tr.accountDeleteHint,
              action: tr.accountDeleteGo,
              deletes: true,
              onPressed: () => _delete(a),
            ),
          ],
        ),
      ),
      actions: [
        StageButton(
          tr.close,
          primary: true,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

/// Uma janela com alguns campos e um botão. [fields]: rótulo, dica, é senha, texto inicial. [run] faz o
/// trabalho e devolve o que a janela devolve; uma falha aparece embaixo, sem fechar.
class _Form extends StatefulWidget {
  const _Form({
    required this.title,
    required this.fields,
    required this.action,
    required this.run,
    this.intro,
    this.check,
    this.deletes = false,
  });

  final String title;
  final String? intro;
  final List<(String, String?, bool, String)> fields;
  final String action;
  final Future<String> Function(List<String>) run;
  final String? Function(List<String>)? check;
  final bool deletes;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _text = [
    for (final f in widget.fields) TextEditingController(text: f.$4),
  ];
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final t in _text) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy) return;
    final values = [for (final t in _text) t.text];
    if (values.any((v) => v.trim().isEmpty)) return;
    if (widget.check?.call(values) case final problem?) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await widget.run(values);
      if (mounted) Navigator.pop(context, r);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e is OnlineError ? onlineProblemText(e) : problemText(e).$1;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = widget.fields.length - 1;
    return AlertDialog(
      backgroundColor: Palco.surface,
      title: Text(widget.title, style: sora(22, FontWeight.w700)),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            if (widget.intro case final intro?)
              Text(intro, style: inter(14, color: Palco.secondary)),
            for (final (i, (label, hint, secret, _)) in widget.fields.indexed)
              if (secret)
                PasswordField(
                  controller: _text[i],
                  decoration: fieldDecoration(
                    label,
                    hint: hint,
                    error: i == last ? _error : null,
                  ),
                  onSubmitted: _go,
                )
              else
                TextField(
                  controller: _text[i],
                  autofocus: i == 0,
                  decoration: fieldDecoration(
                    label,
                    hint: hint,
                    error: i == last ? _error : null,
                  ),
                  onSubmitted: (_) => _go(),
                ),
          ],
        ),
      ),
      actions: [
        StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
        StageButton(
          widget.action,
          primary: !widget.deletes,
          onPressed: _busy ? null : _go,
        ),
      ],
    );
  }
}

/// "Esqueci a senha": manda o código para o email e, com ele, põe a senha nova. Devolve o email quando deu
/// certo, para a janela de entrar já vir com ele.
Future<String?> forgotPassword(BuildContext context, String email) =>
    showDialog<String>(context: context, builder: (_) => _Forgot(email));

class _Forgot extends StatefulWidget {
  const _Forgot(this.email);

  final String email;

  @override
  State<_Forgot> createState() => _ForgotState();
}

class _ForgotState extends State<_Forgot> {
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _sent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _work(Future<void> Function() f) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
    } catch (e) {
      if (mounted) setState(() => _error = onlineProblemText(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _send() => _work(() async {
    if (_email.text.trim().isEmpty) return;
    await Online.instance.sendPasswordCode(_email.text);
    if (mounted) setState(() => _sent = true);
  });

  Future<void> _reset() => _work(() async {
    if (_code.text.trim().isEmpty) return;
    if (_password.text.length < 8) {
      setState(() => _error = tr.onlineWeakPassword);
      return;
    }
    await Online.instance.resetPassword(
      _email.text,
      _code.text,
      _password.text,
    );
    if (mounted) Navigator.pop(context, _email.text.trim());
  });

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Palco.surface,
    title: Text(tr.forgotPassword, style: sora(22, FontWeight.w700)),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            _sent ? tr.forgotSent(_email.text.trim()) : tr.forgotIntro,
            style: inter(14, color: Palco.secondary),
          ),
          TextField(
            controller: _email,
            enabled: !_sent,
            autofocus: !_sent,
            keyboardType: TextInputType.emailAddress,
            decoration: fieldDecoration(
              tr.onlineEmail,
              error: _sent ? null : _error,
            ),
            onSubmitted: (_) => _send(),
          ),
          if (_sent) ...[
            TextField(
              controller: _code,
              autofocus: true,
              decoration: fieldDecoration(tr.forgotCode),
            ),
            PasswordField(
              controller: _password,
              decoration: fieldDecoration(
                tr.accountNewPassword,
                hint: tr.onlinePasswordHint,
                error: _error,
              ),
              onSubmitted: _reset,
            ),
          ],
        ],
      ),
    ),
    actions: [
      StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
      if (_sent) StageButton(tr.forgotResend, onPressed: _busy ? null : _send),
      StageButton(
        _sent ? tr.save : tr.forgotSend,
        primary: true,
        onPressed: _busy ? null : (_sent ? _reset : _send),
      ),
    ],
  );
}
