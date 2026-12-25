import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../home.dart';
import '../online.dart';
import '../src/rust/api/library.dart';
import 'online.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';

/// Novo usuário = entrar numa conta ou criar uma. Só sem o placar online configurado (compilação de
/// teste) o usuário pode ser só um nome neste PC. Devolve o usuário; `null` = desistiu.
Future<int?> newUser(BuildContext context, List<Singer> users) async {
  if (!Online.instance.available) {
    return showDialog<int>(
      context: context,
      builder: (_) => const _NewSinger(),
    );
  }
  final create = await showDialog<bool>(
    context: context,
    builder: (_) => const _NewUser(),
  );
  if (create == null || !context.mounted) return null;
  return signInAndLink(context, users: users, create: create);
}

class SingersScreen extends StatefulWidget {
  const SingersScreen({
    super.key,
    required this.current,
    required this.open,
    required this.onPick,
    required this.onBack,
  });

  final Singer? current;

  /// A música que espera quem vai cantar: escolher um usuário já começa o canto.
  final OpenSong open;
  final void Function(Singer) onPick;
  final VoidCallback onBack;

  @override
  State<SingersScreen> createState() => _SingersScreenState();
}

class _SingersScreenState extends State<SingersScreen> {
  Singers? _data;
  Object? _error;
  int? _selected;

  @override
  void initState() {
    super.initState();
    _load();
    Online.instance.accounts.addListener(_accountsChanged);
  }

  @override
  void dispose() {
    Online.instance.accounts.removeListener(_accountsChanged);
    super.dispose();
  }

  void _accountsChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load({int? select}) async {
    try {
      // O convidado sempre existe, com o nome no idioma das telas.
      await guestSinger(name: tr.guest);
      final data = await singers();
      if (!mounted) return;
      setState(() {
        _data = data;
        final wanted = select ?? widget.current?.id ?? data.last;
        final known = data.all.any((s) => s.id == wanted);
        _selected = known ? wanted : data.all.firstOrNull?.id;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _continue() {
    final singer = _data?.all.where((s) => s.id == _selected).firstOrNull;
    if (singer != null) widget.onPick(singer);
  }

  Future<void> _add() async {
    final id = await newUser(context, _data?.all ?? const []);
    if (id != null) await _load(select: id);
  }

  /// Entrar com uma conta (ou criar uma): o usuário dela aparece já escolhido.
  Future<void> _account({Singer? to, bool create = false}) async {
    if (!Online.instance.available) return;
    final id = await signInAndLink(
      context,
      to: to,
      users: _data?.all ?? const [],
      create: create,
    );
    await _load(select: id);
  }

  Future<void> _rename(Singer s) async {
    final ok = await showDialog<int>(
      context: context,
      builder: (_) => _NewSinger(rename: s),
    );
    if (ok != null) await _load(select: s.id);
  }

  /// Menu de um usuário: clique direito, ou a tecla Menu sobre o escolhido.
  Future<void> _menu(Singer s, [Offset? at]) async {
    if (s.guest) return;
    final box = context.findRenderObject() as RenderBox?;
    final where = at ?? box?.localToGlobal(box.size.center(Offset.zero));
    if (where == null) return;
    final online = Online.instance.available;
    final signedIn = accountOf(s) != null;
    final choice = await showMenu<String>(
      context: context,
      color: Palco.surface,
      position: RelativeRect.fromLTRB(where.dx, where.dy, where.dx, where.dy),
      items: [
        if (online && s.online == null)
          PopupMenuItem(value: 'in', child: Text(tr.userSignIn)),
        if (online && s.online != null && !signedIn)
          PopupMenuItem(value: 'in', child: Text(tr.userSignInAgain)),
        if (s.online == null)
          PopupMenuItem(value: 'rename', child: Text(tr.rename)),
      ],
    );
    if (!mounted) return;
    switch (choice) {
      case 'in':
        await _account(to: s);
      case 'rename':
        await _rename(s);
    }
  }

  Singer? get _chosen => _data?.all.where((s) => s.id == _selected).firstOrNull;

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      final (title, detail) = problemText(_error!);
      return Notice(title, detail: detail);
    }
    final data = _data;
    if (data == null) return const SizedBox.expand();
    final OpenSong(:card, :tone, :speed) = widget.open;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape, includeRepeats: false):
            widget.onBack,
        const SingleActivator(LogicalKeyboardKey.keyN, includeRepeats: false):
            _add,
        if (Online.instance.available) ...{
          const SingleActivator(LogicalKeyboardKey.keyE, includeRepeats: false):
              _account,
          const SingleActivator(
            LogicalKeyboardKey.keyC,
            includeRepeats: false,
          ): () =>
              _account(create: true),
        },
        const SingleActivator(LogicalKeyboardKey.contextMenu): () {
          if (_chosen case final s?) _menu(s);
        },
        const SingleActivator(LogicalKeyboardKey.f10, shift: true): () {
          if (_chosen case final s?) _menu(s);
        },
      },
      child: StagePage(
        keys: [
          ('← → ↑ ↓', tr.keyChooseSinger),
          ('Enter', tr.keySing),
          ('N', tr.keyNewSinger),
          if (Online.instance.available) ...[
            ('E', tr.keySignIn),
            ('C', tr.keySignUp),
          ],
          ('Menu', tr.keyUserMenu),
          ('Esc', tr.keyBack),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Steps(3),
            const SizedBox(height: 22),
            Text(tr.whoSings, style: sora(40, FontWeight.w800)),
            const SizedBox(height: 10),
            Text(
              [
                tr.toSing(card.title, card.artist),
                // O tom veio de quem cantou por último: quem canta agora precisa ver.
                if (tone != 0)
                  '${tr.tone}: ${tone.abs() == 1 ? tr.toneValueOne(signed(tone)) : tr.toneValue(signed(tone))}.',
                if (speed != 100) '${tr.speed}: ${tr.speedValue('$speed')}.',
              ].join(' '),
              style: inter(15, color: Palco.secondary),
            ),
            const SizedBox(height: 22),
            Expanded(
              child: GridView(
                // Espaço para o contorno de foco.
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 18,
                  crossAxisSpacing: 18,
                  mainAxisExtent: 178,
                ),
                children: [
                  // O convidado sempre primeiro; depois os outros, em ordem alfabética.
                  for (final s in data.all)
                    if (s.guest) _card(s),
                  for (final s in data.all)
                    if (!s.guest) _card(s),
                  _newCard(autofocus: data.all.isEmpty),
                ],
              ),
            ),
            Row(
              spacing: 12,
              children: [
                const Spacer(),
                StageButton(
                  tr.back,
                  icon: Icons.chevron_left_rounded,
                  onPressed: widget.onBack,
                ),
                StageButton(
                  tr.sectionSing,
                  icon: Icons.play_arrow_rounded,
                  primary: true,
                  onPressed: _selected == null ? null : _continue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(Singer s) {
    if (s.guest) return _guestCard(s);
    final sessions = tr.sessions(s.sessions);
    final best = s.best;
    final signedIn = accountOf(s) != null;
    return _Tile(
      key: ValueKey(s.id),
      selected: s.id == _selected,
      onSelect: () => setState(() => _selected = s.id),
      onOpen: () => widget.onPick(s),
      onMenu: (at) => _menu(s, at),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          Avatar(s.name, id: s.id),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Flexible(
                child: Text(
                  s.name,
                  style: sora(17, FontWeight.w700, color: Palco.text),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (s.online != null)
                Tooltip(
                  message: signedIn ? tr.userOnline : tr.onlineNoLogin,
                  child: Icon(
                    signedIn
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_off_outlined,
                    size: 18,
                    color: signedIn ? Palco.good : Palco.secondary,
                    semanticLabel: signedIn ? tr.userOnline : tr.onlineNoLogin,
                  ),
                ),
            ],
          ),
          Text(
            best == null
                ? sessions
                : tr.sessionsAndRecord(sessions, points(best)),
            style: inter(12, color: Palco.secondary),
          ),
        ],
      ),
    );
  }

  /// O convidado: canta sem conta, só no histórico. Sem menu (não tem conta nem troca de nome).
  Widget _guestCard(Singer s) => _Tile(
    key: ValueKey(s.id),
    selected: s.id == _selected,
    onSelect: () => setState(() => _selected = s.id),
    onOpen: () => widget.onPick(s),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 10,
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: Palco.veil(.08),
          child: const Icon(
            Icons.person_outline_rounded,
            size: 34,
            color: Palco.secondary,
          ),
        ),
        Text(
          s.name,
          style: sora(17, FontWeight.w700, color: Palco.text),
          overflow: TextOverflow.ellipsis,
        ),
        Text(tr.guestHint, style: inter(12, color: Palco.secondary)),
      ],
    ),
  );

  Widget _newCard({required bool autofocus}) => _Tile(
    selected: false,
    autofocus: autofocus,
    dashed: true,
    onSelect: () => setState(() => _selected = null),
    onOpen: _add,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 12,
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: Palco.veil(.04),
          child: const Icon(
            Icons.add_rounded,
            size: 30,
            color: Palco.secondary,
          ),
        ),
        Mnemonic(
          tr.newSinger,
          letter: 'N',
          style: inter(15, weight: FontWeight.w600, color: Palco.secondary),
        ),
      ],
    ),
  );
}

/// Cartão que o teclado seleciona ao passar e o mouse abre com um clique.
class _Tile extends StatefulWidget {
  const _Tile({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onOpen,
    required this.child,
    this.dashed = false,
    this.autofocus = false,
    this.onMenu,
  });

  final void Function(Offset at)? onMenu;
  final bool selected;
  final bool dashed;
  final bool autofocus;
  final VoidCallback onSelect;
  final VoidCallback onOpen;
  final Widget child;

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => FocusRing(
    on: _focused,
    radius: 20,
    child: Material(
      color: widget.dashed
          ? Colors.transparent
          : (widget.selected ? Palco.raised : Palco.panel),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Palco.veil(widget.dashed ? .16 : .07),
          width: widget.dashed ? 2 : 1,
        ),
      ),
      child: InkWell(
        onSecondaryTapUp: widget.onMenu == null
            ? null
            : (d) => widget.onMenu!(d.globalPosition),
        autofocus: widget.selected || widget.autofocus,
        borderRadius: BorderRadius.circular(20),
        onTap: widget.onOpen,
        onFocusChange: (on) {
          setState(() => _focused = on);
          if (on) widget.onSelect();
        },
        child: Padding(padding: const EdgeInsets.all(14), child: widget.child),
      ),
    ),
  );
}

/// Novo usuário: entrar com uma conta ou criar uma, explicando que várias contas ficam conectadas
/// juntas neste PC (pouco comum em outros programas).
class _NewUser extends StatelessWidget {
  const _NewUser();

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Palco.surface,
    title: Text(tr.newSinger, style: sora(22, FontWeight.w700)),
    content: SizedBox(
      width: 480,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Text(tr.newUserAccount, style: inter(15)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              const Icon(
                Icons.people_outline_rounded,
                size: 20,
                color: Palco.secondary,
              ),
              Expanded(
                child: Text(
                  tr.newUserMany,
                  style: inter(14, color: Palco.secondary),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
      StageButton(
        tr.signInWithAccount,
        onPressed: () => Navigator.pop(context, false),
      ),
      StageButton(
        tr.onlineSignUp,
        primary: true,
        autofocus: true,
        onPressed: () => Navigator.pop(context, true),
      ),
    ],
  );
}

class _NewSinger extends StatefulWidget {
  const _NewSinger({this.rename});

  /// Trocar o nome deste, em vez de cadastrar.
  final Singer? rename;

  @override
  State<_NewSinger> createState() => _NewSingerState();
}

class _NewSingerState extends State<_NewSinger> {
  late final _name = TextEditingController(text: widget.rename?.name);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      final old = widget.rename;
      final id = old == null
          ? await addSinger(name: _name.text)
          : await renameSinger(
              id: old.id,
              name: _name.text,
            ).then((_) => old.id);
      if (mounted) Navigator.pop(context, id);
    } catch (e) {
      if (mounted) setState(() => _error = problemText(e).$1);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Palco.surface,
    title: Text(
      widget.rename == null ? tr.newSinger : tr.rename,
      style: sora(22, FontWeight.w700),
    ),
    content: SizedBox(
      width: 380,
      child: TextField(
        controller: _name,
        autofocus: true,
        maxLength: 40,
        decoration: InputDecoration(labelText: tr.name, errorText: _error),
        onSubmitted: (_) => _save(),
      ),
    ),
    actions: [
      StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
      StageButton(
        widget.rename == null ? tr.register : tr.save,
        primary: true,
        onPressed: _save,
      ),
    ],
  );
}
