import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api/create.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'create.dart';
import 'create_draft.dart';

/// Os dois caminhos de Adicionar músicas: as já feitas ou criar uma. As criações pela metade ficam à mão.
class AddChoiceScreen extends StatefulWidget {
  const AddChoiceScreen({
    super.key,
    required this.onReady,
    required this.onCreate,
    required this.onBack,
  });

  final VoidCallback onReady;
  final VoidCallback onCreate;
  final VoidCallback onBack;

  @override
  State<AddChoiceScreen> createState() => _AddChoiceScreenState();
}

class _AddChoiceScreenState extends State<AddChoiceScreen> {
  List<CreateCard> _songs = const [];
  List<CreateRow> _rows = createStatus();
  late final Timer _watch;

  @override
  void initState() {
    super.initState();
    _load();
    _watch = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final now = createStatus();
      if (now.isEmpty && _rows.isEmpty) return;
      final ended = now.length < _rows.length;
      setState(() => _rows = now);
      if (ended) _load();
    });
  }

  @override
  void dispose() {
    _watch.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final home = await createHome();
      if (mounted) setState(() => _songs = home.songs);
    } catch (_) {
      // Só o atalho some: "Criar do zero" mostra o erro.
    }
  }

  CreateRow? _row(CreateCard s) =>
      _rows.where((r) => r.dir == s.dir).firstOrNull;

  void _create() {
    CreateScreen.enter([
      for (final s in _songs)
        if (s.stage == CreateStage.ready && _row(s) == null) s,
    ]);
    widget.onCreate();
  }

  @override
  Widget build(BuildContext context) {
    final draft = SongDraft.now;
    final going = [
      for (final s in _songs)
        if (s.stage != CreateStage.ready || _row(s) != null) s,
    ];
    return BackPage(
      onBack: widget.onBack,
      child: StagePage(
        keys: [
          ('← → ↑ ↓', tr.keyChoose),
          ('Enter', tr.keyOpen),
          ('Esc', tr.keyBack),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BackTitle(tr.addSongs, onBack: widget.onBack),
            const SizedBox(height: 24),
            Row(
              spacing: 20,
              children: [
                Expanded(
                  child: _Way(
                    icon: Icons.library_music_rounded,
                    title: tr.addReady,
                    what: tr.addReadyWhat,
                    autofocus: true,
                    onTap: widget.onReady,
                  ),
                ),
                Expanded(
                  child: _Way(
                    icon: Icons.edit_note_rounded,
                    title: tr.addCreate,
                    what: tr.addCreateWhat,
                    onTap: _create,
                  ),
                ),
              ],
            ),
            if (going.isNotEmpty || !draft.empty) ...[
              const SizedBox(height: 28),
              Text(tr.addGoOn, style: inter(16, weight: FontWeight.w700)),
              const SizedBox(height: 10),
              Expanded(
                child: ListView(
                  children: [
                    if (!draft.empty)
                      _item(
                        draft.title.text.trim().isEmpty
                            ? tr.crNew
                            : draft.title.text,
                        tr.addDraft,
                        CreateScreen.openDraft,
                      ),
                    for (final s in going)
                      _item(
                        s.title,
                        '${s.artist}  ·  ${switch (_row(s)) {
                          final row? => createRowText(row),
                          null when s.stage == CreateStage.lyrics => tr.crStageLyrics,
                          null => tr.crStageNew,
                        }}',
                        () => CreateScreen.open(s.dir),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _item(String title, String state, VoidCallback choose) {
    void go() {
      choose();
      widget.onCreate();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: go,
        child: ActionRow(title, hint: state, action: tr.crOpen, onPressed: go),
      ),
    );
  }
}

/// Um dos caminhos.
class _Way extends StatefulWidget {
  const _Way({
    required this.icon,
    required this.title,
    required this.what,
    required this.onTap,
    this.autofocus = false,
  });

  final IconData icon;
  final String title;
  final String what;
  final VoidCallback onTap;
  final bool autofocus;

  @override
  State<_Way> createState() => _WayState();
}

class _WayState extends State<_Way> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Material(
    color: Palco.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        width: _focused ? 2 : 1,
        color: _focused ? Palco.coral : Palco.veil(.1),
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      autofocus: widget.autofocus,
      onTap: widget.onTap,
      onFocusChange: (on) => setState(() => _focused = on),
      child: SizedBox(
        height: 170,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Icon(widget.icon, size: 34, color: Palco.coral),
              Text(widget.title, style: sora(19, FontWeight.w700)),
              Text(widget.what, style: inter(14, color: Palco.secondary)),
            ],
          ),
        ),
      ),
    ),
  );
}
