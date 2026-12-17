import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../home.dart';
import '../src/rust/api/stage.dart';
import '../theme.dart';
import '../widgets.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.open,
    required this.outcome,
    required this.onSave,
    required this.onDiscard,
    required this.onAgain,
    required this.onLibrary,
  });

  final OpenSong open;
  final Outcome outcome;
  final void Function(bool ranked) onSave;
  final VoidCallback onDiscard;
  final VoidCallback onAgain;
  final VoidCallback onLibrary;

  bool get _jumped => outcome.jumps > 0;

  @override
  Widget build(BuildContext context) {
    final saved = open.saved;
    SingleActivator on(LogicalKeyboardKey key) =>
        SingleActivator(key, includeRepeats: false);
    return CallbackShortcuts(
      bindings: {
        if (!saved) ...{
          on(LogicalKeyboardKey.keyS): () => onSave(true),
          if (_jumped) on(LogicalKeyboardKey.keyF): () => onSave(false),
          on(LogicalKeyboardKey.keyD): onDiscard,
        },
        on(LogicalKeyboardKey.keyC): onAgain,
        on(LogicalKeyboardKey.escape): onLibrary,
      },
      child: StagePage(
        keys: [
          if (!saved) ...[
            ('S', 'salvar'),
            if (_jumped) ('F', 'salvar fora do placar'),
            ('D', 'descartar'),
          ],
          ('C', 'cantar de novo'),
          ('Esc', saved ? 'voltar à Biblioteca' : 'salvar e voltar'),
        ],
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [
            Expanded(flex: 145, child: _score(saved)),
            Expanded(
              flex: 100,
              child: Column(
                spacing: 14,
                children: [
                  _facts(),
                  Expanded(child: _places()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// O que esta nota vale, e a comparação com o recorde.
  (String, Color, IconData) get _badge {
    if (!outcome.completed) {
      return ('Música incompleta', Palco.secondary, Icons.flag_outlined);
    }
    if (_jumped) {
      final n = outcome.jumps;
      return (
        n == 1 ? 'Você pulou um trecho' : 'Você pulou $n vezes',
        Palco.secondary,
        Icons.fast_forward_outlined,
      );
    }
    if (outcome.practice) {
      return ('Treino', Palco.secondary, Icons.fitness_center_outlined);
    }
    final best = outcome.previousBest;
    if (best == null || outcome.points > best) {
      return (
        'Novo recorde: ${open.singer.name}',
        Palco.amber,
        Icons.emoji_events_outlined,
      );
    }
    return ('Música completa', Palco.good, Icons.check_rounded);
  }

  Widget _score(bool saved) {
    final (badge, color, icon) = _badge;
    final best = outcome.previousBest;
    final difference = best == null ? 0 : outcome.points - best;
    final golden = outcome.goldenTotal;
    return Panel(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Icon(icon, size: 18, color: color),
                Text(
                  badge,
                  style: inter(13, weight: FontWeight.w700, color: color),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '${open.card.title} · ${open.card.artist}',
            style: inter(15, color: Palco.secondary),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            points(outcome.points),
            style: sora(88, FontWeight.w800).copyWith(height: 1.1),
          ),
          if (best != null && difference != 0)
            Text(
              difference > 0
                  ? '+${points(difference)} sobre o recorde anterior (${points(best)})'
                  : 'Faltaram ${points(-difference)} para o seu recorde (${points(best)})',
              style: inter(
                15,
                weight: FontWeight.w600,
                color: difference > 0 ? Palco.good : Palco.secondary,
              ),
            ),
          const SizedBox(height: 24),
          _bar('Notas no tom', outcome.precision, Palco.turquoise),
          if (golden > 0)
            _bar('Douradas', outcome.golden / golden, Palco.amber),
          _bar('Parte cantada', outcome.coverage, Palco.turquoise),
          const Spacer(),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (saved)
                StageButton(
                  'Voltar à Biblioteca',
                  primary: true,
                  autofocus: true,
                  onPressed: onLibrary,
                )
              else ...[
                StageButton(
                  _jumped ? 'Salvar no placar' : 'Salvar',
                  letter: 'S',
                  icon: Icons.check_rounded,
                  primary: true,
                  autofocus: true,
                  onPressed: () => onSave(true),
                ),
                if (_jumped)
                  StageButton(
                    'Salvar fora do placar',
                    letter: 'f',
                    onPressed: () => onSave(false),
                  ),
                StageButton('Descartar', letter: 'D', onPressed: onDiscard),
              ],
              StageButton('Cantar de novo', letter: 'C', onPressed: onAgain),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            saved
                ? (outcome.recorded ? 'Nota e gravação salvas.' : 'Nota salva.')
                : (outcome.recorded
                      ? 'Salvar guarda a nota e a gravação da sua voz.'
                      : 'Esta vez não foi gravada; salvar guarda a nota.'),
            style: inter(13, color: Palco.secondary),
          ),
        ],
      ),
    );
  }

  Widget _bar(String label, double value, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      spacing: 14,
      children: [
        SizedBox(width: 130, child: Text(label, style: inter(14))),
        Expanded(
          child: LinearProgressIndicator(
            value: value.clamp(0, 1),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            color: color,
            backgroundColor: Palco.veil(.06),
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            percent(value),
            textAlign: TextAlign.right,
            style: inter(14, color: Palco.secondary),
          ),
        ),
      ],
    ),
  );

  Widget _facts() {
    final cents = outcome.cents;
    final line = outcome.bestLine;
    return Column(
      spacing: 14,
      children: [
        Row(
          spacing: 14,
          children: [
            _fact(
              'Douradas',
              outcome.goldenTotal == 0
                  ? 'Nenhuma'
                  : '${outcome.golden} de ${outcome.goldenTotal}',
              outcome.goldenTotal == 0
                  ? 'Esta música não tem'
                  : '${points(outcome.goldenPoints)} dos seus pontos',
              Palco.amber,
            ),
            _fact(
              'Afinação média',
              cents == null ? '–' : '±$cents cents',
              // 100 cents = 1 semitom; a nota aceita até 75.
              switch (cents) {
                null => 'Nenhuma nota no tom',
                < 20 => 'Bem centrada',
                < 35 => 'Perto do centro',
                _ => 'Na beirada das notas',
              },
              Palco.text,
            ),
          ],
        ),
        Row(
          spacing: 14,
          children: [
            _fact(
              'Melhor frase',
              line == null ? '–' : percent(outcome.bestLinePrecision),
              line ?? 'Nenhuma ainda',
              Palco.turquoise,
            ),
            _fact(
              'Duração',
              clock(outcome.seconds),
              outcome.completed ? 'Música inteira' : 'Parou antes do fim',
              Palco.text,
            ),
          ],
        ),
      ],
    );
  }

  Widget _fact(
    String name,
    String value,
    String detail,
    Color color,
  ) => Expanded(
    child: Panel(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            name.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: inter(12, weight: FontWeight.w600, color: Palco.secondary),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: sora(28, FontWeight.w800, color: color)),
          ),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: inter(13, color: Palco.secondary),
          ),
        ],
      ),
    ),
  );

  Widget _places() => Panel(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Text(
          'PLACAR DESTA MÚSICA',
          style: inter(12, weight: FontWeight.w600, color: Palco.secondary),
        ),
        Expanded(
          child: outcome.places.isEmpty
              ? Text(
                  'Ninguém cantou esta música inteira ainda.',
                  style: inter(14, color: Palco.secondary),
                )
              : ListView(
                  children: [
                    for (final (i, p) in outcome.places.indexed)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: p.now ? Palco.raised : null,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          spacing: 12,
                          children: [
                            SizedBox(
                              width: 22,
                              child: Text(
                                '${i + 1}',
                                style: sora(
                                  14,
                                  FontWeight.w700,
                                  color: i == 0 ? Palco.amber : Palco.secondary,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                p.name,
                                overflow: TextOverflow.ellipsis,
                                style: inter(14, weight: FontWeight.w600),
                              ),
                            ),
                            Text(
                              points(p.points),
                              style: inter(
                                14,
                                weight: FontWeight.w600,
                                color: i == 0 ? Palco.amber : Palco.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    ),
  );
}
