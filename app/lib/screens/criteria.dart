import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api/create.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';

/// Nome, unidade e explicação de cada critério. Nos `.arb` há um texto por grupo, com uma linha
/// `código|nome|unidade|explicação` para cada um.
({String name, String unit, String help}) criterionText(
  CriterionGroup group,
  String key,
) {
  for (final line in _texts(group).split('\n')) {
    final parts = line.split('|');
    if (parts.length == 4 && parts[0] == key) {
      return (name: parts[1], unit: parts[2], help: parts[3]);
    }
  }
  return (name: key, unit: '', help: '');
}

String _texts(CriterionGroup g) => switch (g) {
  CriterionGroup.order => tr.critOrder,
  CriterionGroup.syllables => tr.critSyllables,
  CriterionGroup.align => tr.critAlign,
  CriterionGroup.pitch => tr.critPitch,
  CriterionGroup.edges => tr.critEdges,
  CriterionGroup.height => tr.critHeight,
  CriterionGroup.split => tr.critSplit,
  CriterionGroup.vibrato => tr.critVibrato,
  CriterionGroup.repeats => tr.critRepeats,
  CriterionGroup.slides => tr.critSlides,
  CriterionGroup.fill => tr.critFill,
  CriterionGroup.octave => tr.critOctave,
  CriterionGroup.file => tr.critFile,
  CriterionGroup.review => tr.critReview,
};

/// A primeira linha de cada grupo é o título dele.
String groupTitle(CriterionGroup g) => _texts(g).split('\n').first;

/// O valor como a tela mostra, com a unidade.
String criterionValue(CriterionGroup group, String key, double value) {
  final unit = criterionText(group, key).unit;
  final digits = value == value.roundToDouble()
      ? 0
      : ((value * 100).roundToDouble() / 100 == value ? 2 : 3);
  final number = decimal(value, digits);
  return unit.isEmpty ? number : '$number $unit';
}

/// Os números que a análise usa. As músicas já feitas não mudam: aparecem como desatualizadas.
class CriteriaScreen extends StatefulWidget {
  const CriteriaScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<CriteriaScreen> createState() => _CriteriaScreenState();
}

class _CriteriaScreenState extends State<CriteriaScreen> {
  List<Criterion>? _all;
  CriterionGroup _group = CriterionGroup.order;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => _try(() async {});

  Future<void> _set(String key, double value) =>
      _try(() => setCriterion(key: key, value: value));

  Future<void> _reset() => _try(resetCriteria);

  Future<void> _try(Future<void> Function() change) async {
    try {
      await change();
      final all = await createCriteria();
      if (mounted) setState(() => _all = all);
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = _all ?? const <Criterion>[];
    bool changed(Criterion c) => c.value != c.default_;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onBack,
      },
      child: StagePage(
        keys: [
          ('↑ ↓', tr.keyChoose),
          ('← →', tr.keyAdjust),
          ('Esc', tr.keyBack),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(tr.criteria, style: sora(36, FontWeight.w800)),
                ),
                StageButton(
                  tr.critReset,
                  onPressed: all.any(changed) ? _reset : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(tr.critIntro, style: inter(14, color: Palco.secondary)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final g in CriterionGroup.values)
                  ChoiceChip(
                    label: Text(
                      '${groupTitle(g)}'
                      '${all.any((c) => c.group == g && changed(c)) ? ' •' : ''}',
                    ),
                    selected: g == _group,
                    showCheckmark: false,
                    selectedColor: Palco.coral,
                    side: BorderSide(color: Palco.veil(.1)),
                    onSelected: (_) => setState(() => _group = g),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView(
                key: ValueKey(_group),
                children: [
                  for (final c in all.where((c) => c.group == _group)) ...[
                    _row(c),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(Criterion c) {
    final (:name, :help, unit: _) = criterionText(c.group, c.key);
    final usual = c.value == c.default_
        ? null
        : tr.critUsual(
            c.switch_
                ? (c.default_ == 1 ? tr.critOn : tr.critOff)
                : criterionValue(c.group, c.key, c.default_),
          );
    final lines = [if (help.isNotEmpty) help, ?usual];
    final hint = lines.isEmpty ? null : lines.join('  ·  ');
    if (c.switch_) {
      return SwitchRow(
        name,
        hint: hint,
        value: c.value == 1,
        onChanged: (on) => _set(c.key, on ? 1 : 0),
      );
    }
    return NumberRow(
      name,
      hint: hint,
      width: 340,
      value: c.value,
      min: c.min,
      max: c.max,
      step: c.step,
      show: (v) => criterionValue(c.group, c.key, v),
      onChanged: (v) {
        // A barra anda em frações: volta para o passo, sem sobras de conta.
        final steps = ((v - c.min) / c.step).round();
        final exact = double.parse((c.min + steps * c.step).toStringAsFixed(4));
        _set(c.key, exact.clamp(c.min, c.max));
      },
    );
  }
}
