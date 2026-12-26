import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/library.dart';
import '../texts.dart';
import '../theme.dart';

/// Filtro por cantor: todos, um deles, ou as sessões sem cantor.
sealed class SingerFilter {
  const SingerFilter();

  bool accepts(String? singer);
}

class Everyone extends SingerFilter {
  const Everyone();

  @override
  bool accepts(String? singer) => true;
}

class OneSinger extends SingerFilter {
  const OneSinger(this.name);

  final String? name;

  @override
  bool accepts(String? singer) => singer == name;

  @override
  bool operator ==(Object other) => other is OneSinger && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

/// Uma linha da lista de usuários.
class SingerOption {
  const SingerOption(this.filter, this.label, this.count, {this.away = false});

  final SingerFilter filter;
  final String label;

  /// Quantas gravações ou sessões são dele.
  final int count;

  /// Sem usuário, ou de quem não está mais em Usuários: no fim, à parte.
  final bool away;
}

/// As opções para esta lista de cantores, um por gravação ou sessão (`null` = sem cantor): todos, quem cantou por
/// último, os outros em ordem alfabética e, à parte, quem não está mais em Usuários e as sem usuário.
List<SingerOption> singerOptions(Iterable<String?> singers, Singers users) {
  final counts = <String?, int>{};
  for (final s in singers) {
    counts[s] = (counts[s] ?? 0) + 1;
  }
  final last = users.all.where((u) => u.id == users.last).firstOrNull?.name;
  final here = {for (final u in users.all) u.name};
  final names = counts.keys.whereType<String>().toList()
    ..sort((a, b) => fold(text: a).compareTo(fold(text: b)));
  SingerOption one(String name, {bool away = false}) =>
      SingerOption(OneSinger(name), name, counts[name]!, away: away);
  return [
    SingerOption(
      const Everyone(),
      tr.everyone,
      counts.values.fold(0, (a, b) => a + b),
    ),
    if (counts.containsKey(last) && last != null) one(last),
    for (final n in names)
      if (n != last && here.contains(n)) one(n),
    for (final n in names)
      if (!here.contains(n)) one(n, away: true),
    if (counts[null] case final n?)
      SingerOption(const OneSinger(null), tr.noSinger, n, away: true),
  ];
}

/// A opção [by] adiante da atual, dando a volta (teclas ← →).
SingerFilter singerBeside(
  List<SingerOption> options,
  SingerFilter now,
  int by,
) {
  final at = options.indexWhere((o) => o.filter == now);
  return options[(at + by) % options.length].filter;
}

/// "Usuário: Todos (42)": um botão só, que abre a lista. Serve igual com 5 ou com 100 usuários (pedido do dono, 0.28.0).
class SingerPicker extends StatefulWidget {
  const SingerPicker(
    this.options, {
    super.key,
    required this.value,
    required this.onChanged,
  });

  final List<SingerOption> options;
  final SingerFilter value;
  final ValueChanged<SingerFilter> onChanged;

  @override
  State<SingerPicker> createState() => SingerPickerState();
}

class SingerPickerState extends State<SingerPicker> {
  bool _open = false;

  /// Abre a lista embaixo do botão (clique ou tecla U).
  Future<void> open() async {
    if (_open) return;
    final box = context.findRenderObject()! as RenderBox;
    final navigator = Navigator.of(context);
    final page = navigator.overlay!.context.findRenderObject()!;
    final at = box.localToGlobal(
      box.size.bottomLeft(Offset.zero),
      ancestor: page,
    );
    setState(() => _open = true);
    final picked = await showGeneralDialog<SingerFilter>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: true,
      barrierLabel: tr.close,
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (_, _, _) => Stack(
        children: [
          Positioned(
            left: at.dx,
            top: at.dy + 6,
            bottom: 24,
            child: Align(
              alignment: Alignment.topLeft,
              child: _SingerMenu(widget.options, widget.value),
            ),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (picked != null) widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.options.firstWhere(
      (o) => o.filter == widget.value,
      orElse: () => widget.options.first,
    );
    return Material(
      color: Palco.veil(.05),
      shape: StadiumBorder(
        side: BorderSide(color: _open ? Palco.coral : Palco.veil(.12)),
      ),
      child: InkWell(
        canRequestFocus: false,
        customBorder: const StadiumBorder(),
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 9, 12, 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Text(
                  tr.singerPicked(now.label, '${now.count}'),
                  overflow: TextOverflow.ellipsis,
                  style: inter(14, weight: FontWeight.w600, color: Palco.text),
                ),
              ),
              const Icon(
                Icons.expand_more_rounded,
                size: 20,
                color: Palco.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SingerMenu extends StatefulWidget {
  const _SingerMenu(this.options, this.value);

  final List<SingerOption> options;
  final SingerFilter value;

  @override
  State<_SingerMenu> createState() => _SingerMenuState();
}

class _SingerMenuState extends State<_SingerMenu> {
  final _marked = GlobalKey();
  late List<SingerOption> _shown = widget.options;
  late int _at = _now;

  int get _now =>
      math.max(0, widget.options.indexWhere((o) => o.filter == widget.value));

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  void _search(String text) {
    final words = fold(text: text).split(' ').where((w) => w.isNotEmpty);
    setState(() {
      _shown = [
        for (final o in widget.options)
          if (words.every(fold(text: o.label).contains)) o,
      ];
      _at = words.isEmpty ? _now : 0;
    });
    _reveal();
  }

  void _move(int by) {
    if (_shown.isEmpty) return;
    setState(() => _at = (_at + by) % _shown.length);
    _reveal();
  }

  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final row = _marked.currentContext;
    if (row == null) return;
    for (final side in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(row, alignmentPolicy: side);
    }
  });

  void _choose() {
    if (_shown.elementAtOrNull(_at) case final o?) {
      Navigator.pop(context, o.filter);
    }
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1),
      const SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
          _choose,
      const SingleActivator(
        LogicalKeyboardKey.escape,
        includeRepeats: false,
      ): () =>
          Navigator.pop(context),
    },
    child: Material(
      color: Palco.surface,
      elevation: 12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Palco.veil(.12)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360, maxHeight: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                autofocus: true,
                style: inter(14, color: Palco.text),
                onChanged: _search,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: tr.singerSearch,
                  hintStyle: inter(14, color: Palco.secondary),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: Palco.secondary,
                  ),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_shown.isEmpty) _note(tr.singerNotFound),
                    for (final (i, o) in _shown.indexed) ...[
                      if (o.away && (i == 0 || !_shown[i - 1].away)) ...[
                        if (i > 0) Divider(height: 13, color: Palco.veil(.12)),
                        if (o.filter != const OneSinger(null))
                          _note(tr.singersAway),
                      ],
                      _row(i, o),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _note(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
    child: Text(text, style: inter(12, color: Palco.secondary)),
  );

  Widget _row(int i, SingerOption o) {
    final current = o.filter == widget.value;
    return Material(
      key: i == _at ? _marked : null,
      color: i == _at ? Palco.raised : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        canRequestFocus: false,
        borderRadius: BorderRadius.circular(10),
        onTap: () => Navigator.pop(context, o.filter),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: Text(
                  o.label,
                  overflow: TextOverflow.ellipsis,
                  style: inter(
                    14,
                    weight: FontWeight.w600,
                    color: current ? Palco.coral : Palco.text,
                  ),
                ),
              ),
              Text('${o.count}', style: inter(13, color: Palco.secondary)),
            ],
          ),
        ),
      ),
    );
  }
}
