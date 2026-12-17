import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/before.dart';
import 'screens/library.dart';
import 'screens/result.dart';
import 'screens/sing.dart';
import 'screens/singers.dart';
import 'src/rust/api/library.dart';
import 'src/rust/api/stage.dart';
import 'theme.dart';
import 'widgets.dart';

enum Section {
  sing('Cantar', Icons.mic_none_rounded),
  library('Biblioteca', Icons.library_music_outlined),
  recordings('Gravações', Icons.album_outlined),
  scores('Placar', Icons.emoji_events_outlined),
  settings('Configurações', Icons.settings_outlined);

  const Section(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Uma música aberta para cantar.
class OpenSong {
  OpenSong(this.card, this.singer);

  final SongCard card;
  final Singer singer;
  Stage? stage;
  SongView? view;
  Object? error;

  /// Escolhas da tela "Antes de cantar", mantidas em "Cantar de novo".
  bool record = false;
  double music = 1;
  double vocal = 0;

  bool singing = false;
  Outcome? outcome;
  bool saved = false;
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Section _section = Section.sing;
  Singer? _singer;

  /// Escolhida na biblioteca antes do cantor.
  SongCard? _waiting;
  OpenSong? _open;
  final _focus = FocusScopeNode();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onExitRequested: () async {
        await _leaveResult();
        return AppExitResponse.exit;
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _tell(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _go(Section section) async {
    if (_open?.singing ?? false) return;
    await _leaveResult();
    _closeSong();
    setState(() {
      _section = section;
      _waiting = null;
    });
  }

  void _closeSong() {
    final stage = _open?.stage;
    _open = null;
    if (stage != null) unawaited(stage.close().whenComplete(stage.dispose));
  }

  /// Sair do resultado sem responder guarda a nota; com pulos, fora do placar, como no 1.x.
  Future<void> _leaveResult() async {
    final open = _open;
    if (open?.outcome case final outcome? when !open!.saved) {
      await _save(open, ranked: outcome.jumps == 0);
    }
  }

  Future<void> _save(OpenSong open, {required bool ranked}) async {
    open.saved = true;
    try {
      final removed = await open.stage!.save(ranked: ranked);
      if (removed > 0 && mounted) {
        _tell(
          'Para caber no limite, apaguei as gravações mais antigas: $removed.',
        );
      }
    } catch (e) {
      final (title, detail) = problemText(e);
      if (mounted) _tell('$title. $detail');
    }
    if (mounted) setState(() {});
  }

  Future<void> _pick(SongCard card) async {
    final singer = _singer;
    if (singer == null) {
      setState(() {
        _waiting = card;
        _section = Section.sing;
      });
      return;
    }
    _closeSong();
    final open = OpenSong(card, singer);
    setState(() {
      _open = open;
      _waiting = null;
      _section = Section.sing;
    });
    await _load(open);
  }

  Future<void> _load(OpenSong open) async {
    setState(() => open.error = null);
    try {
      final stage = await Stage.open(
        txt: open.card.txt,
        singer: open.singer.id,
      );
      final view = await stage.view();
      if (!mounted || _open != open) {
        await stage.close();
        stage.dispose();
        return;
      }
      setState(() {
        open
          ..stage = stage
          ..view = view
          ..record = view.record
          ..music = view.musicVolume
          ..vocal = view.vocalVolume;
      });
    } catch (e) {
      if (mounted && _open == open) setState(() => open.error = e);
    }
  }

  void _singNow() {
    final open = _open!;
    open.stage!.setVolumes(music: open.music, vocal: open.vocal);
    open.stage!.sing(record: open.record);
    setState(() {
      open
        ..singing = true
        ..outcome = null
        ..saved = false;
    });
  }

  Future<void> _finished(SingEnd end) async {
    final open = _open!;
    switch (end) {
      case SingEnd.result:
        try {
          open.stage!.pause();
          final outcome = await open.stage!.outcome();
          if (mounted) setState(() => open.outcome = outcome);
        } catch (e) {
          if (mounted) _tell(problemText(e).$1);
        }
      case SingEnd.save:
        // Incompleta: fica no histórico, mas nunca vale recorde.
        final jumps = open.stage!.frame(before: 0, after: 0).jumps;
        await _save(open, ranked: jumps == 0);
        if (mounted) _tell('Sessão salva.');
      case SingEnd.discard:
        await open.stage!.discard();
    }
    if (!mounted) return;
    setState(() => open.singing = false);
    if (end != SingEnd.result) await _go(Section.library);
  }

  Widget _page() {
    final open = _open;
    if (open != null) {
      if (open.outcome case final outcome?) {
        return ResultScreen(
          open: open,
          outcome: outcome,
          onSave: (ranked) => _save(open, ranked: ranked),
          onDiscard: () async {
            open.saved = true;
            await open.stage!.discard();
            await _go(Section.library);
          },
          onAgain: () async {
            await _leaveResult();
            _singNow();
          },
          onLibrary: () => _go(Section.library),
        );
      }
      return BeforeScreen(
        open: open,
        onSing: _singNow,
        onRetry: () => _load(open),
        onBack: () => _go(Section.library),
      );
    }
    return switch (_section) {
      Section.sing => SingersScreen(
        current: _singer,
        song: _waiting,
        onPick: (singer) {
          setState(() => _singer = singer);
          final waiting = _waiting;
          if (waiting != null) {
            _pick(waiting);
          } else {
            _go(Section.library);
          }
        },
      ),
      Section.library => LibraryScreen(
        onPick: _pick,
        onBack: () => _go(Section.sing),
      ),
      _ => Glow(
        child: Notice(
          _section.label,
          detail: 'Esta tela chega na próxima etapa. Até lá, use o Karaokê atual para isto.',
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    if (open != null && open.singing) {
      return SingScreen(open: open, onEnd: _finished);
    }
    return CallbackShortcuts(
      bindings: {
        for (final (i, section) in Section.values.indexed)
          SingleActivator(
            LogicalKeyboardKey(LogicalKeyboardKey.digit1.keyId + i),
            control: true,
          ): () =>
              _go(section),
      },
      child: FocusScope(
        node: _focus,
        autofocus: true,
        child: Scaffold(
          body: Row(
            children: [
              _Sidebar(
                current: open != null ? Section.sing : _section,
                singer: _singer,
                onGo: _go,
              ),
              Expanded(child: _page()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.current,
    required this.singer,
    required this.onGo,
  });

  final Section current;
  final Singer? singer;
  final void Function(Section) onGo;

  @override
  Widget build(BuildContext context) => Container(
    width: 240,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
    decoration: BoxDecoration(
      color: Palco.surface,
      border: Border(right: BorderSide(color: Palco.veil(.06))),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
          child: Row(
            spacing: 10,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Palco.coral,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.mic_none_rounded,
                  size: 22,
                  color: Palco.background,
                ),
              ),
              Text('Kara-o-que?', style: sora(20, FontWeight.w800)),
            ],
          ),
        ),
        for (final (i, section) in Section.values.indexed)
          _item(section, 'Ctrl+${i + 1}'),
        const Spacer(),
        if (singer != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Palco.veil(.03),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text('Cantor da vez', style: inter(12, color: Palco.secondary)),
                Text(
                  singer!.name,
                  style: inter(14, weight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _item(Section section, String keys) {
    final on = section == current;
    return Material(
      color: on ? Palco.raised : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: on
            ? BorderSide(color: Palco.coral.withValues(alpha: .45))
            : BorderSide.none,
      ),
      child: InkWell(
        // As seções têm Ctrl+número; o Tab fica para o conteúdo da tela.
        canRequestFocus: false,
        borderRadius: BorderRadius.circular(12),
        onTap: () => onGo(section),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            spacing: 12,
            children: [
              Icon(
                section.icon,
                size: 20,
                color: on ? Palco.coral : Palco.secondary,
              ),
              Expanded(
                child: Text(
                  section.label,
                  maxLines: 1,
                  softWrap: false,
                  style: inter(
                    15,
                    weight: on ? FontWeight.w600 : FontWeight.w500,
                    color: on ? Palco.text : Palco.secondary,
                  ),
                ),
              ),
              Text(keys, style: inter(12, color: Palco.dim)),
            ],
          ),
        ),
      ),
    );
  }
}
