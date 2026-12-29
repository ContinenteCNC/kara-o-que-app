import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../home.dart';
import '../online.dart';
import '../src/rust/api/online.dart' show UploadStatus;
import '../src/rust/api/stage.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'momentum.dart';
import 'scores.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.open,
    required this.outcome,
    required this.onSave,
    required this.onSaveAndSend,
    required this.onSendOnline,
    required this.onSettings,
    required this.onDiscard,
    required this.onAgain,
    required this.onLibrary,
    required this.onEvolution,
  });

  final OpenSong open;
  final Outcome outcome;

  /// Só salva, sem mandar a lugar nenhum.
  final void Function(bool ranked) onSave;

  /// Salva e manda ao placar mundial.
  final VoidCallback onSaveAndSend;

  /// Tentar de novo o envio de uma sessão salva.
  final VoidCallback onSendOnline;

  /// Salva sem mandar e abre as opções do placar mundial em Configurações.
  final VoidCallback onSettings;
  final VoidCallback onDiscard;
  final VoidCallback onAgain;
  final VoidCallback onLibrary;

  /// As notas da pessoa nesta música ao longo do tempo; `null` = convidado.
  final VoidCallback? onEvolution;

  bool get _jumped => outcome.jumps > 0;

  /// Outro tom ou andamento ou convidado: só vai para o histórico, então não há o que escolher.
  bool get _offBoard => outcome.changed || outcome.guest;

  /// "Salvar no placar" e "Salvar fora do placar".
  bool get _choose => _jumped && !_offBoard;

  bool get _canSend => open.saved && open.upload == UploadStatus.ready;

  bool get _dimSend => open.better != null;

  /// "Salvar e enviar" é o botão principal; senão, só dá para salvar.
  bool get _saveAndSend =>
      !open.saved &&
      outcome.upload == UploadStatus.ready &&
      open.better == null;

  /// Vai sem perguntar: o envio automático está ligado ou a pessoa mandou lembrar a resposta.
  bool get _noAsk => _saveAndSend && open.noAsk;

  @override
  Widget build(BuildContext context) {
    final saved = open.saved;
    SingleActivator on(LogicalKeyboardKey key) =>
        SingleActivator(key, includeRepeats: false);
    return CallbackShortcuts(
      bindings: {
        if (!saved) ...{
          on(LogicalKeyboardKey.keyS): () => onSave(true),
          if (_choose) on(LogicalKeyboardKey.keyF): () => onSave(false),
          on(LogicalKeyboardKey.keyD): onDiscard,
          if (_saveAndSend) on(LogicalKeyboardKey.keyO): onSaveAndSend,
          if (_noAsk) on(LogicalKeyboardKey.keyA): onSettings,
        },
        if (_canSend) on(LogicalKeyboardKey.keyO): onSendOnline,
        on(LogicalKeyboardKey.keyC): onAgain,
        on(LogicalKeyboardKey.keyE): ?onEvolution,
        on(LogicalKeyboardKey.escape): onLibrary,
      },
      child: StagePage(
        keys: [
          if (!saved) ...[
            if (_saveAndSend) ('O', tr.keySaveSend),
            ('S', _saveAndSend ? tr.keySaveOnly : tr.keySave),
            if (_choose) ('F', tr.keySaveOff),
            ('D', tr.keyDiscard),
          ],
          if (_canSend && !_dimSend) ('O', tr.keySendOnline),
          ('C', tr.keySingAgain),
          if (onEvolution != null) ('E', tr.keyEvolution),
          ('Esc', saved ? tr.keyToLibrary : tr.keySaveAndBack),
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
      return (tr.incompleteSong, Palco.secondary, Icons.flag_outlined);
    }
    if (outcome.guest) {
      return (tr.guestOffBoard, Palco.secondary, Icons.person_outline_rounded);
    }
    if (_offBoard) {
      return (tr.changedOffBoard, Palco.secondary, Icons.speed_rounded);
    }
    if (_jumped) {
      return (
        tr.jumped(outcome.jumps),
        Palco.secondary,
        Icons.fast_forward_outlined,
      );
    }
    if (outcome.practice) {
      return (tr.practice, Palco.secondary, Icons.fitness_center_outlined);
    }
    final best = outcome.previousBest;
    if (best == null || outcome.points > best) {
      return (
        tr.newRecord(open.singer.name),
        Palco.amber,
        Icons.emoji_events_outlined,
      );
    }
    return (tr.completeSong, Palco.good, Icons.check_rounded);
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
                  ? tr.aboveRecord(points(difference), points(best))
                  : tr.belowRecord(points(-difference), points(best)),
              style: inter(
                15,
                weight: FontWeight.w600,
                color: difference > 0 ? Palco.good : Palco.secondary,
              ),
            ),
          const SizedBox(height: 24),
          _bar(tr.notesInTune, outcome.precision, Palco.turquoise),
          if (golden > 0) _bar(tr.golden, outcome.golden / golden, Palco.amber),
          _bar(tr.partSung, outcome.coverage, Palco.turquoise),
          if (open.view case final v? when v.showMomentum) _momentum(v),
          const Spacer(),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (saved)
                StageButton(
                  tr.toLibrary,
                  primary: true,
                  autofocus: true,
                  onPressed: onLibrary,
                )
              else ...[
                // O mesmo botão, com o foco, quando se descobre que a nota não entraria.
                StageButton(
                  _saveAndSend
                      ? tr.saveSend
                      : _choose
                      ? tr.saveOn
                      : tr.save,
                  key: const ValueKey('salvar'),
                  letter: _saveAndSend ? 'O' : 'S',
                  icon: _saveAndSend
                      ? Icons.cloud_upload_outlined
                      : Icons.check_rounded,
                  primary: true,
                  autofocus: true,
                  onPressed: _saveAndSend ? onSaveAndSend : () => onSave(true),
                ),
                if (_saveAndSend)
                  StageButton(
                    tr.saveOnly,
                    letter: 'S',
                    onPressed: () => onSave(true),
                  ),
                if (_choose)
                  StageButton(
                    tr.saveOff,
                    letter: 'F',
                    onPressed: () => onSave(false),
                  ),
                StageButton(tr.discard, letter: 'D', onPressed: onDiscard),
              ],
              if (_canSend)
                Tooltip(
                  message: switch (open.better) {
                    final better? => tr.shareBetter(points(better)),
                    null => '',
                  },
                  child: StageButton(
                    tr.onlineSendThis,
                    letter: 'O',
                    icon: Icons.cloud_upload_outlined,
                    dimmed: _dimSend,
                    onPressed: onSendOnline,
                  ),
                ),
              StageButton(tr.singAgain, letter: 'C', onPressed: onAgain),
              if (onEvolution != null)
                StageButton(
                  tr.evolution,
                  letter: 'E',
                  icon: Icons.show_chart_rounded,
                  onPressed: onEvolution,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            saved
                ? (outcome.recorded ? tr.savedBoth : tr.savedScore)
                : (outcome.recorded ? tr.saveBothHint : tr.saveScoreHint),
            style: inter(13, color: Palco.secondary),
          ),
          if (_onlineLine() case (final text, final color))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                spacing: 12,
                children: [
                  Flexible(
                    child: Text(text, style: inter(13, color: color)),
                  ),
                  if (_noAsk)
                    InkWell(
                      canRequestFocus: false,
                      onTap: onSettings,
                      child: Mnemonic(
                        tr.shareSettings,
                        letter: 'A',
                        style: inter(13, color: Palco.secondary),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// O maior embalo a que chegou, e o que ele tem de especial.
  Widget _momentum(SongView song) {
    final heat = Heat.of(outcome.momentum, song.momentumSteps);
    final special = [
      if (outcome.perfect) tr.perfectRun,
      if (outcome.momentumRecord) tr.momentumRecord,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        spacing: 8,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 22,
            color: heat.color,
          ),
          Text(
            '${tr.bestMomentum('${outcome.momentum}', heat.label)}'
            ' · ${difficultyName(song.difficulty)}',
            style: inter(14, weight: FontWeight.w600),
          ),
          Flexible(
            child: Text(
              special,
              overflow: TextOverflow.ellipsis,
              style: inter(14, weight: FontWeight.w700, color: Palco.amber),
            ),
          ),
        ],
      ),
    );
  }

  /// Onde a nota está no ranking online, ou o que falta para ela ir.
  (String, Color)? _onlineLine() =>
      switch (open.saved ? open.upload : outcome.upload) {
        _ when _noAsk => (tr.shareNoAskLine, Palco.secondary),
        UploadStatus.ready when !open.saved && open.better != null => (
          tr.shareBetter(points(open.better!)),
          Palco.secondary,
        ),
        UploadStatus.pending => (tr.uploadPending, Palco.secondary),
        UploadStatus.sent => (tr.uploadSent, Palco.good),
        UploadStatus.refused => (tr.uploadRefused, Palco.secondary),
        UploadStatus.noSummary => (tr.uploadNoSummary, Palco.secondary),
        // Só para quem tem conta: aos outros o placar mundial não interessa.
        UploadStatus.noRecording when open.singer.account != null => (
          tr.uploadNoRecording,
          Palco.secondary,
        ),
        UploadStatus.noCurve => (tr.uploadNoCurve, Palco.secondary),
        UploadStatus.notEligible when _jumped && !_offBoard => (
          tr.whyJumped,
          Palco.secondary,
        ),
        UploadStatus.noAccount when Online.instance.available => (
          tr.uploadNoAccount,
          Palco.secondary,
        ),
        _ => null,
      };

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
              tr.golden,
              outcome.goldenTotal == 0
                  ? tr.none
                  : tr.ofTotal('${outcome.golden}', '${outcome.goldenTotal}'),
              outcome.goldenTotal == 0
                  ? tr.noGolden
                  : tr.ofYourPoints(points(outcome.goldenPoints)),
              Palco.amber,
            ),
            _fact(
              tr.averageTuning,
              cents == null ? '–' : '±$cents cents',
              // 100 cents = 1 semitom; a nota aceita até 75.
              switch (cents) {
                null => tr.noNoteInTune,
                < 20 => tr.wellCentered,
                < 35 => tr.nearCenter,
                _ => tr.onTheEdge,
              },
              Palco.text,
            ),
          ],
        ),
        Row(
          spacing: 14,
          children: [
            _fact(
              tr.bestLine,
              line == null ? '–' : percent(outcome.bestLinePrecision),
              line ?? tr.noneYet,
              Palco.turquoise,
            ),
            _fact(
              tr.length,
              clock(outcome.seconds),
              outcome.completed ? tr.wholeSong : tr.stoppedEarly,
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
          tr.songScores,
          style: inter(12, weight: FontWeight.w600, color: Palco.secondary),
        ),
        Expanded(
          child: outcome.places.isEmpty
              ? Text(tr.nobodyYet, style: inter(14, color: Palco.secondary))
              : ListView(
                  children: [
                    for (final (i, p) in outcome.places.indexed)
                      PlaceRow(
                        place: i + 1,
                        name: p.name,
                        detail: p.tone == 0 ? '' : tr.toneShort(signed(p.tone)),
                        value: p.points,
                        highlight: p.now,
                      ),
                  ],
                ),
        ),
      ],
    ),
  );
}
