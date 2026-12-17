import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../home.dart';
import '../theme.dart';
import '../widgets.dart';

class BeforeScreen extends StatefulWidget {
  const BeforeScreen({
    super.key,
    required this.open,
    required this.onSing,
    required this.onRetry,
    required this.onBack,
  });

  final OpenSong open;
  final VoidCallback onSing;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  State<BeforeScreen> createState() => _BeforeScreenState();
}

class _BeforeScreenState extends State<BeforeScreen> {
  late final Timer _timer;
  double _levelDb = -120;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final stage = widget.open.stage;
      if (stage == null) return;
      setState(() => _levelDb = stage.frame(before: 0, after: 0).levelDb);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _toggleRecord() {
    if (widget.open.view == null) return;
    setState(() => widget.open.record = !widget.open.record);
  }

  @override
  Widget build(BuildContext context) {
    final open = widget.open;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyG, includeRepeats: false):
            _toggleRecord,
        const SingleActivator(LogicalKeyboardKey.escape, includeRepeats: false):
            widget.onBack,
      },
      child: StagePage(
        keys: const [
          ('Tab', 'próximo campo'),
          ('← →', 'ajustar'),
          ('G', 'gravar'),
          ('Enter', 'cantar'),
          ('Esc', 'trocar música'),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Steps(3),
            const SizedBox(height: 22),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  SizedBox(width: 300, child: _song()),
                  Expanded(
                    child: Panel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 26,
                      ),
                      child: open.error != null ? _failed() : _options(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _song() {
    final OpenSong(:card, :view, :singer) = widget.open;
    final bpm = view == null || view.bpm <= 0
        ? ''
        : ' · ${view.bpm.round()} BPM';
    Widget fact(String name, String value, [Color color = Palco.text]) => Row(
      spacing: 12,
      children: [
        Text(name, style: inter(13, color: Palco.secondary)),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: inter(13, color: color),
          ),
        ),
      ],
    );
    final best = view?.best;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2A3558), Palco.surface],
                  ),
                ),
                child: const Icon(
                  Icons.music_note_rounded,
                  size: 72,
                  color: Color(0xFF3D4A70),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            card.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: sora(26, FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '${card.artist} · ${clock(view?.seconds ?? card.seconds)}$bpm',
            style: inter(14, color: Palco.secondary),
          ),
          const SizedBox(height: 16),
          fact('Cantor', singer.name),
          const SizedBox(height: 8),
          fact(
            'Seu recorde',
            best == null ? '–' : points(best),
            best == null ? Palco.text : Palco.amber,
          ),
          const SizedBox(height: 8),
          fact('Notas douradas', view == null ? '' : '${view.golden}'),
        ],
      ),
    );
  }

  Widget _failed() {
    final (title, detail) = problemText(widget.open.error!);
    return Notice(
      title,
      detail: detail,
      action: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          StageButton('Trocar música', onPressed: widget.onBack),
          StageButton(
            'Tentar de novo',
            primary: true,
            autofocus: true,
            onPressed: widget.onRetry,
          ),
        ],
      ),
    );
  }

  Widget _options() {
    final open = widget.open;
    final view = open.view;
    if (view == null) {
      return const Notice('Abrindo a música…', busy: true);
    }
    final delete = view.recordingsToDelete;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Antes de cantar', style: sora(22, FontWeight.w700)),
        const SizedBox(height: 24),
        // Enter canta de qualquer campo; nos botões, aciona o botão.
        CallbackShortcuts(
          bindings: {
            const SingleActivator(
              LogicalKeyboardKey.enter,
              includeRepeats: false,
            ): widget.onSing,
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Palco.veil(.03),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Mnemonic(
                            'Gravar minha voz',
                            letter: 'G',
                            style: inter(14, weight: FontWeight.w600),
                          ),
                          Text(
                            open.record && delete > 0
                                ? 'O limite é de ${points(view.recordingsMaxMb.round())} MB: ao salvar, '
                                      'apago as gravações mais antigas ($delete).'
                                : 'Guarda a sua voz, sem a música, para ouvir depois.',
                            style: inter(
                              12,
                              color: open.record && delete > 0
                                  ? Palco.amber
                                  : Palco.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: open.record,
                      activeTrackColor: Palco.coral,
                      onChanged: (_) => _toggleRecord(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'VOLUMES',
                style: inter(
                  12,
                  weight: FontWeight.w600,
                  color: Palco.secondary,
                ),
              ),
              const SizedBox(height: 8),
              _volume('Música', null, open.music, (v) => open.music = v),
              _volume(
                'Voz original',
                view.hasVocal
                    ? 'Guia baixinho por trás'
                    : 'Esta música não tem a voz separada',
                open.vocal,
                view.hasVocal ? (v) => open.vocal = v : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _device(Icons.mic_none_rounded, view.microphone, LevelBars(_levelDb)),
        const SizedBox(height: 8),
        _device(Icons.headphones_rounded, view.output, null),
        if (view.fallback) ...[
          const SizedBox(height: 8),
          Text(
            'O dispositivo escolhido nas configurações não está ligado; usei o padrão do Windows.',
            style: inter(13, color: Palco.amber),
          ),
        ],
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 12,
          children: [
            StageButton(
              'Trocar música',
              icon: Icons.chevron_left_rounded,
              onPressed: widget.onBack,
            ),
            StageButton(
              'Cantar',
              icon: Icons.play_arrow_rounded,
              primary: true,
              autofocus: true,
              onPressed: widget.onSing,
            ),
          ],
        ),
      ],
    );
  }

  Widget _volume(
    String name,
    String? hint,
    double value,
    void Function(double)? onChanged,
  ) => Row(
    children: [
      SizedBox(
        width: 230,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Text(name, style: inter(14, weight: FontWeight.w600)),
            if (hint != null)
              Text(hint, style: inter(12, color: Palco.secondary)),
          ],
        ),
      ),
      Expanded(
        child: Slider(
          value: value,
          divisions: 20,
          onChanged: onChanged == null
              ? null
              : (v) => setState(() => onChanged(v)),
        ),
      ),
      SizedBox(
        width: 56,
        child: Text(
          percent(value),
          textAlign: TextAlign.right,
          style: inter(14, color: Palco.secondary),
        ),
      ),
    ],
  );

  Widget _device(IconData icon, String name, Widget? trailing) => Row(
    spacing: 10,
    children: [
      Icon(icon, size: 18, color: Palco.secondary),
      Flexible(
        child: Text(
          name,
          overflow: TextOverflow.ellipsis,
          style: inter(13, color: Palco.secondary),
        ),
      ),
      ?trailing,
    ],
  );
}
