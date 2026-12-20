import 'package:material_ui/material_ui.dart';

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
    OnlineProblem.other => tr.onlineOther,
  };
}

/// As linhas de Configurações > Ranking online.
List<Widget> onlineRows(
  BuildContext context, {
  required List<Singer> singers,
  required int? linked,
  required bool autoSend,
  required void Function(bool) onAutoSend,
  required VoidCallback changed,
}) {
  final online = Online.instance;
  final account = online.account.value;
  if (account == null) {
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Text(tr.onlineIntro, style: inter(14, color: Palco.secondary)),
      ),
      ActionRow(
        tr.onlineSignIn,
        hint: tr.onlineSignInHint,
        action: tr.onlineSignIn,
        autofocus: true,
        onPressed: () async {
          await showDialog<void>(
            context: context,
            builder: (_) => const _SignIn(),
          );
          changed();
        },
      ),
      ActionRow(
        tr.onlineSignUp,
        hint: tr.onlineSignUpHint,
        action: tr.onlineSignUp,
        onPressed: () async {
          final message = await showDialog<String>(
            context: context,
            builder: (_) => const _SignUp(),
          );
          if (message != null && context.mounted) tell(context, message);
          changed();
        },
      ),
    ];
  }
  Future<void> link(int? singer) async {
    try {
      if (singer == null) {
        if (linked != null) await unlinkSinger(singer: linked);
      } else {
        await linkSinger(
          singer: singer,
          account: account.id,
          username: account.username,
        );
      }
    } catch (e) {
      if (context.mounted) tell(context, problemText(e).$1);
    }
    await online.refreshPending();
    changed();
  }

  final count = online.pending.value;
  return [
    ActionRow(
      tr.onlineAccount(account.username),
      hint: account.email,
      action: tr.onlineSignOut,
      onPressed: () async {
        await online.signOut();
        changed();
      },
    ),
    ChoiceRow<int?>(
      tr.onlineSinger,
      hint: tr.onlineSingerHint,
      width: 300,
      autofocus: true,
      options: [
        (null, tr.onlineNobody),
        for (final s in singers) (s.id, s.name),
      ],
      value: linked,
      onChanged: link,
    ),
    SwitchRow(
      tr.onlineAutoSend,
      hint: tr.onlineAutoSendHint,
      value: autoSend,
      onChanged: onAutoSend,
    ),
    ActionRow(
      tr.onlineQueue,
      hint: tr.onlineQueueHint(count),
      action: tr.onlineSend,
      onPressed: count == 0
          ? null
          : () async {
              await online.flush();
              changed();
            },
    ),
  ];
}

InputDecoration _field(String label, {String? hint, String? error}) =>
    InputDecoration(labelText: label, helperText: hint, errorText: error);

/// Campo de senha com o "olho" para mostrar o que foi digitado. O olho só pega o clique: o Tab vai
/// direto do campo para os botões.
class _Password extends StatefulWidget {
  const _Password({
    required this.controller,
    required this.decoration,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final InputDecoration decoration;
  final VoidCallback onSubmitted;

  @override
  State<_Password> createState() => _PasswordState();
}

class _PasswordState extends State<_Password> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) => TextField(
    controller: widget.controller,
    obscureText: !_shown,
    autocorrect: false,
    enableSuggestions: false,
    decoration: widget.decoration.copyWith(
      suffixIcon: ExcludeFocus(
        child: IconButton(
          tooltip: _shown ? tr.hidePassword : tr.showPassword,
          icon: Icon(
            _shown ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
          onPressed: () => setState(() => _shown = !_shown),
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
      await Online.instance.signIn(_email.text, _password.text);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = onlineProblemText(e);
        });
      }
    }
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
            decoration: _field(tr.onlineEmail),
          ),
          _Password(
            controller: _password,
            decoration: _field(tr.onlinePassword, error: _error),
            onSubmitted: _go,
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
      final inside = await Online.instance.signUp(
        _email.text,
        _password.text,
        _username.text,
        language: tr.localeName,
      );
      if (!mounted) return;
      Navigator.pop(
        context,
        inside ? tr.onlineSignedIn(_username.text) : tr.onlineCheckEmail,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = onlineProblemText(e);
        });
      }
    }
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
            decoration: _field(tr.onlineUsername, hint: tr.onlineUsernameRule),
          ),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: _field(tr.onlineEmail, hint: tr.onlineEmailHint),
          ),
          _Password(
            controller: _password,
            decoration: _field(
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
