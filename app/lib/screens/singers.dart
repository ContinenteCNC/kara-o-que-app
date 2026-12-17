import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/library.dart';
import '../theme.dart';
import '../widgets.dart';

class SingersScreen extends StatefulWidget {
  const SingersScreen({
    super.key,
    required this.current,
    required this.song,
    required this.onPick,
  });

  final Singer? current;

  /// Música já escolhida, esperando o cantor.
  final SongCard? song;
  final void Function(Singer) onPick;

  @override
  State<SingersScreen> createState() => _SingersScreenState();
}

class _SingersScreenState extends State<SingersScreen> {
  Singers? _data;
  Object? _error;
  int? _selected;
  bool _importing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({int? select}) async {
    try {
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
    final id = await showDialog<int>(
      context: context,
      builder: (_) => const _NewSinger(),
    );
    if (id != null) await _load(select: id);
  }

  Future<void> _import() async {
    setState(() => _importing = true);
    String message;
    try {
      final n = await importOld();
      message = 'Pronto: ${n.singers} cantores e ${n.sessions} sessões.';
    } catch (e) {
      message = problemText(e).$1;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    setState(() => _importing = false);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      final (title, detail) = problemText(_error!);
      return Glow(child: Notice(title, detail: detail));
    }
    final data = _data;
    if (data == null) return const Glow(child: SizedBox.expand());
    final song = widget.song;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, includeRepeats: false):
            _add,
      },
      child: StagePage(
        keys: const [
          ('← → ↑ ↓', 'escolher cantor'),
          ('Enter', 'continuar'),
          ('N', 'novo cantor'),
          ('Ctrl+1–5', 'seções'),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Steps(1),
            const SizedBox(height: 22),
            Text('Quem vai cantar?', style: sora(40, FontWeight.w800)),
            const SizedBox(height: 10),
            Text(
              song == null
                  ? 'Escolha um cantor. Notas e gravações ficam guardadas por cantor.'
                  : 'Para cantar ${song.title}, de ${song.artist}.',
              style: inter(15, color: Palco.secondary),
            ),
            const SizedBox(height: 22),
            if (data.all.isEmpty && data.canImport) ...[
              _importPanel(),
              const SizedBox(height: 18),
            ],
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
                  for (final s in data.all) _card(s),
                  _newCard(autofocus: data.all.isEmpty),
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: StageButton(
                song == null ? 'Escolher música' : 'Continuar',
                primary: true,
                onPressed: _selected == null ? null : _continue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _importPanel() => Panel(
    child: Row(
      spacing: 20,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                'Você já usa o Karaokê neste computador',
                style: sora(17, FontWeight.w700),
              ),
              Text(
                'Trago uma cópia dos cantores, notas e configurações. O programa atual continua como está.',
                style: inter(14, color: Palco.secondary),
              ),
            ],
          ),
        ),
        StageButton(
          _importing ? 'Trazendo…' : 'Trazer meus dados',
          primary: true,
          onPressed: _importing ? null : _import,
        ),
      ],
    ),
  );

  Widget _card(Singer s) {
    final sessions = switch (s.sessions) {
      0 => 'Nunca cantou',
      1 => '1 sessão',
      final n => '$n sessões',
    };
    final best = s.best;
    return _Tile(
      key: ValueKey(s.id),
      selected: s.id == _selected,
      onSelect: () => setState(() => _selected = s.id),
      onOpen: () => widget.onPick(s),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          Avatar(s.name, id: s.id),
          Text(
            s.name,
            style: sora(17, FontWeight.w700, color: Palco.text),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            best == null ? sessions : '$sessions · recorde ${points(best)}',
            style: inter(12, color: Palco.secondary),
          ),
        ],
      ),
    );
  }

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
          'Novo cantor',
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
  });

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

class _NewSinger extends StatefulWidget {
  const _NewSinger();

  @override
  State<_NewSinger> createState() => _NewSingerState();
}

class _NewSingerState extends State<_NewSinger> {
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      final id = await addSinger(name: _name.text);
      if (mounted) Navigator.pop(context, id);
    } catch (e) {
      if (mounted) setState(() => _error = problemText(e).$1);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Palco.surface,
    title: Text('Novo cantor', style: sora(22, FontWeight.w700)),
    content: SizedBox(
      width: 380,
      child: TextField(
        controller: _name,
        autofocus: true,
        maxLength: 40,
        decoration: InputDecoration(labelText: 'Nome', errorText: _error),
        onSubmitted: (_) => _save(),
      ),
    ),
    actions: [
      StageButton('Cancelar', onPressed: () => Navigator.pop(context)),
      StageButton('Cadastrar', primary: true, onPressed: _save),
    ],
  );
}
