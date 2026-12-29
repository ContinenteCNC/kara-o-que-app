import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../country.dart';
import 'account.dart';
import '../online.dart';
import '../rows.dart';
import '../src/rust/api/library.dart';
import '../src/rust/api/online.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';

/// Frase de uma falha da conta online.
String onlineProblemText(Object e) {
  final p = e is OnlineError ? e.problem : OnlineProblem.other;
  return switch (p) {
    OnlineProblem.offline => tr.onlineOffline,
    OnlineProblem.wrongLogin => tr.onlineWrongLogin,
    OnlineProblem.emailNotConfirmed => tr.onlineEmailNotConfirmed,
    OnlineProblem.usernameTaken => tr.onlineUsernameTaken,
    OnlineProblem.usernameInvalid => tr.onlineUsernameRule,
    OnlineProblem.weakPassword => tr.onlineWeakPassword,
    OnlineProblem.emailTaken => tr.onlineEmailTaken,
    OnlineProblem.badEmail => tr.onlineBadEmail,
    OnlineProblem.tooMany => tr.onlineTooMany,
    OnlineProblem.wrongCode => tr.forgotWrongCode,
    OnlineProblem.samePassword => tr.accountSamePassword,
    OnlineProblem.noLogin => tr.hearNoLogin,
    OnlineProblem.notBest => tr.shareNotBest,
    OnlineProblem.noVoice => tr.errVoice,
    OnlineProblem.full => tr.shareFull,
    OnlineProblem.gone => tr.hearGone,
    OnlineProblem.other => tr.onlineOther,
  };
}

/// Entra numa conta e liga ao usuário: [to] (menu do usuário) ou, sem ele, o usuário que já tem essa
/// conta ou o mesmo nome, ou um novo. Pergunta antes de ligar uma conta a um usuário que já existe.
/// Devolve o usuário ligado, ou `null` se não deu ou a pessoa desistiu.
Future<int?> signInAndLink(
  BuildContext context, {
  Singer? to,
  required List<Singer> users,
  bool create = false,
}) async {
  final a = await showDialog<OnlineAccount>(
    context: context,
    builder: (_) => create ? const _SignUp() : const _SignIn(),
  );
  if (a == null || !context.mounted) return null;
  return linkTo(context, a, to: to, users: users);
}

/// Liga a conta [a] (com login) a um usuário; ver [signInAndLink].
Future<int?> linkTo(
  BuildContext context,
  OnlineAccount a, {
  Singer? to,
  required List<Singer> users,
}) async {
  final online = Online.instance;
  final holder = await linkedSinger(account: a.id);
  if (holder != null && (to == null || to.id == holder)) {
    // Quem saiu (e sumiu da lista) volta com a conta.
    try {
      await linkSinger(singer: holder, account: a.id, username: a.username);
    } catch (e) {
      if (context.mounted) {
        final (title, detail) = problemText(e);
        tell(context, '$title $detail');
      }
    }
    await online.refreshPending();
    return holder;
  }
  final same = users
      .where(
        (u) => !u.guest && u.name.toLowerCase() == a.username.toLowerCase(),
      )
      .firstOrNull;
  final target = to ?? same;
  if (target != null && context.mounted) {
    final yes = await confirm(
      context,
      title: tr.linkAsk(target.name, a.username),
      detail: tr.linkAskDetail(target.name, a.username),
      yes: tr.link,
    );
    if (!yes) {
      if (holder == null) await online.signOut(a.id);
      return null;
    }
  }
  try {
    final id = target?.id ?? await addSinger(name: a.username);
    await linkSinger(singer: id, account: a.id, username: a.username);
    await online.refreshPending();
    unawaited(online.flush());
    return id;
  } catch (e) {
    if (holder == null) await online.signOut(a.id);
    if (context.mounted) {
      final (title, detail) = problemText(e);
      tell(context, '$title $detail');
    }
    return null;
  }
}

/// As linhas de Configurações > Placar online: o que vale para todos. Entrar e sair de uma conta ficam
/// na tela de usuários.
List<Widget> onlineRows(
  BuildContext context, {
  required bool auto,
  required ValueChanged<bool> onAuto,
  required Map<String, Sharing> remembered,
  required VoidCallback changed,
}) {
  final online = Online.instance;
  final queue = online.pending.value;
  final total = queue.values.fold(0, (a, b) => a + b);
  return [
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(tr.onlineIntro, style: inter(14, color: Palco.secondary)),
    ),
    // Um só para todas as contas (pedido do dono, 0.28.0).
    if (online.accounts.value.isNotEmpty)
      SwitchRow(
        tr.onlineAutoSend,
        hint: tr.onlineAutoSendHint,
        value: auto,
        onChanged: onAuto,
        autofocus: true,
      ),
    // "Não perguntar de novo", na janela de enviar: aqui se volta atrás.
    for (final a in online.accounts.value)
      if (remembered[a.id] case final r? when r.voice || r.txt != null)
        ActionRow(
          a.username,
          hint: [
            if (r.voice) tr.shareKeptVoice,
            if (r.txt case final on?) on ? tr.shareKeptTxt : tr.shareKeptNoTxt,
          ].join(' '),
          action: tr.shareAskAgain,
          onPressed: () async {
            await setSharing(
              account: a.id,
              answer: const Sharing(voice: false),
            );
            changed();
          },
        ),
    ActionRow(
      tr.onlineQueue,
      hint: tr.onlineQueueHint(total),
      action: tr.onlineSend,
      onPressed: total == 0 || online.accounts.value.isEmpty
          ? null
          : () async {
              await online.flush();
              changed();
            },
    ),
  ];
}

/// A conta com login de um usuário, se houver.
OnlineAccount? accountOf(Singer u) =>
    Online.instance.accounts.value.where((a) => a.id == u.account).firstOrNull;

InputDecoration fieldDecoration(String label, {String? hint, String? error}) =>
    InputDecoration(labelText: label, helperText: hint, errorText: error);

/// Campo de senha com o "olho" para mostrar o que foi digitado. O olho só pega o clique: o Tab vai
/// direto do campo para os botões.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.decoration,
    required this.onSubmitted,
    this.canReveal = true,
    this.cannotRevealTip,
  });

  final TextEditingController controller;
  final InputDecoration decoration;
  final VoidCallback onSubmitted;

  /// Falso: o olho fica cinza e o texto sempre escondido (a senha guardada no cofre, que não é mostrada).
  final bool canReveal;
  final String? cannotRevealTip;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) => TextField(
    controller: widget.controller,
    obscureText: !_shown || !widget.canReveal,
    autocorrect: false,
    enableSuggestions: false,
    decoration: widget.decoration.copyWith(
      suffixIcon: ExcludeFocus(
        child: IconButton(
          tooltip: !widget.canReveal
              ? widget.cannotRevealTip
              : _shown
              ? tr.hidePassword
              : tr.showPassword,
          icon: Icon(
            _shown && widget.canReveal
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
          onPressed: widget.canReveal
              ? () => setState(() => _shown = !_shown)
              : null,
        ),
      ),
    ),
    onSubmitted: (_) => widget.onSubmitted(),
  );
}

class _SignIn extends StatefulWidget {
  const _SignIn();

  @override
  State<_SignIn> createState() => _SignInState();
}

class _SignInState extends State<_SignIn> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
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
      final a = await Online.instance.signIn(_email.text, _password.text);
      if (mounted) Navigator.pop(context, a);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = onlineProblemText(e);
        });
      }
    }
  }

  /// Senha nova pelo código do email; depois é só entrar com ela.
  Future<void> _forgot() async {
    final email = await forgotPassword(context, _email.text);
    if (email == null || !mounted) return;
    setState(() {
      _email.text = email;
      _password.clear();
      _error = null;
    });
    tell(context, tr.forgotDone);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Palco.surface,
    title: Text(tr.onlineSignIn, style: sora(22, FontWeight.w700)),
    content: SizedBox(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          TextField(
            controller: _email,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            decoration: fieldDecoration(tr.onlineEmail),
          ),
          PasswordField(
            controller: _password,
            decoration: fieldDecoration(tr.onlinePassword, error: _error),
            onSubmitted: _go,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _forgot,
              child: Text(
                tr.forgotPassword,
                style: inter(13, color: Palco.secondary),
              ),
            ),
          ),
        ],
      ),
    ),
    actions: [
      StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
      StageButton(
        tr.onlineSignIn,
        primary: true,
        onPressed: _busy ? null : _go,
      ),
    ],
  );
}

class _SignUp extends StatefulWidget {
  const _SignUp();

  @override
  State<_SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<_SignUp> {
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _country = systemCountry();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy) return;
    if (!usernamePattern.hasMatch(_username.text)) {
      setState(() => _error = tr.onlineUsernameRule);
      return;
    }
    if (_password.text.length < 8) {
      setState(() => _error = tr.onlineWeakPassword);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final a = await Online.instance.signUp(
        _email.text,
        _password.text,
        _username.text,
        language: tr.localeName,
        country: _country,
      );
      if (!mounted) return;
      if (a == null) tell(context, tr.onlineCheckEmail);
      Navigator.pop(context, a);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = onlineProblemText(e);
        });
      }
    }
  }

  /// País da bandeira no placar: começa no do sistema; clique ou Enter troca.
  Widget _countryField() {
    final c = _country;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () async {
        final picked = await pickCountry(context, c);
        if (picked != null && mounted) setState(() => _country = picked.code);
      },
      child: InputDecorator(
        decoration: fieldDecoration(tr.country, hint: tr.countryHint),
        child: Row(
          spacing: 10,
          children: [
            Flag(c, height: 15),
            Expanded(
              child: Text(
                c == null ? tr.countryNone : countryName(c),
                style: inter(14),
              ),
            ),
            const Icon(Icons.arrow_drop_down_rounded, color: Palco.secondary),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Palco.surface,
    title: Text(tr.onlineSignUp, style: sora(22, FontWeight.w700)),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          TextField(
            controller: _username,
            autofocus: true,
            maxLength: 20,
            decoration: fieldDecoration(
              tr.onlineUsername,
              hint: tr.onlineUsernameRule,
            ),
          ),
          _countryField(),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: fieldDecoration(
              tr.onlineEmail,
              hint: tr.onlineEmailHint,
            ),
          ),
          PasswordField(
            controller: _password,
            decoration: fieldDecoration(
              tr.onlinePassword,
              hint: tr.onlinePasswordHint,
              error: _error,
            ),
            onSubmitted: _go,
          ),
        ],
      ),
    ),
    actions: [
      StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
      StageButton(
        tr.onlineSignUp,
        primary: true,
        onPressed: _busy ? null : _go,
      ),
    ],
  );
}
