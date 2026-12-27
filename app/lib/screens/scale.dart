import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api/exercise.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';

/// Gerador de escalas de treino: escolhe a escala, grava o `.txt` e o áudio na pasta de músicas e volta
/// para a Biblioteca já com ela aberta.
class ScaleScreen extends StatefulWidget {
  const ScaleScreen({super.key, required this.onDone, required this.onBack});

  /// O `.txt` criado (ou o que já existia com as mesmas notas).
  final void Function(String txt) onDone;
  final VoidCallback onBack;

  @override
  State<ScaleScreen> createState() => _ScaleScreenState();
}

extension ScaleKindLabel on ScaleKind {
  String get label => switch (this) {
    ScaleKind.major => tr.scaleMajor,
    ScaleKind.naturalMinor => tr.scaleNaturalMinor,
    ScaleKind.harmonicMinor => tr.scaleHarmonicMinor,
    ScaleKind.melodicMinor => tr.scaleMelodicMinor,
    ScaleKind.majorPentatonic => tr.scaleMajorPentatonic,
    ScaleKind.minorPentatonic => tr.scaleMinorPentatonic,
    ScaleKind.chromatic => tr.scaleChromatic,
    ScaleKind.dorian => tr.scaleDorian,
    ScaleKind.phrygian => tr.scalePhrygian,
    ScaleKind.lydian => tr.scaleLydian,
    ScaleKind.mixolydian => tr.scaleMixolydian,
    ScaleKind.locrian => tr.scaleLocrian,
  };
}

extension ScaleDirectionLabel on ScaleDirection {
  String get label => switch (this) {
    ScaleDirection.up => tr.scaleUp,
    ScaleDirection.down => tr.scaleDown,
    ScaleDirection.upDown => tr.scaleUpDown,
  };
}

/// Os nomes das 12 notas a partir do dó, no idioma atual.
List<String> noteNames() => tr.scaleNoteNames.split(',');

/// Nome de uma altura do UltraStar (0 = dó central), com a oitava: "Dó4".
String noteName(int pitch) =>
    '${noteNames()[pitch % 12]}${(pitch / 12).floor() + 4}';

/// "Escala Dó3 Maior - Sobe e desce - 0,8s": vira o título da música e o nome da pasta. Começa com
/// "Escala" para as escalas ficarem juntas na lista.
String _title(ScaleRequest r) {
  final parts = [
    tr.scaleTitle('${noteNames()[r.tonic]}${r.octave}', r.kind.label),
    if (r.octaves == 2) tr.scaleSpanTwo,
    r.direction.label,
    '${_seconds(r.noteMs)}s',
    // Só quando muda: as escalas de antes continuam com o mesmo nome.
    if (r.repeats > 1 && r.restMs != _usualRest)
      tr.scaleRestTitle('${_seconds(r.restMs)}s'),
  ];
  return parts.join(' - ');
}

/// A pausa padrão entre repetições (ms).
const _usualRest = 1500;

String _seconds(int ms) {
  final s = (ms / 1000).toStringAsFixed(ms % 100 == 0 ? 1 : 2);
  return tr.localeName == 'en' ? s : s.replaceAll('.', ',');
}

/// Grava a escala na pasta de músicas, com os textos no idioma atual. [remember] = a tela de escalas volta com ela.
Future<ScaleCreated> writeScale(ScaleRequest r, {required bool remember}) =>
    createScale(
      request: r,
      folder: tr.scaleFolder,
      title: _title(r),
      artist: tr.scaleFolder,
      noteNames: noteNames(),
      remember: remember,
    );

class _ScaleScreenState extends State<ScaleScreen> {
  late ScaleRequest _r;
  final _limits = scaleLimits();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _r = const ScaleRequest(
      kind: ScaleKind.major,
      tonic: 0,
      octave: 3,
      octaves: 1,
      direction: ScaleDirection.upDown,
      noteMs: 800,
      gapMs: 200,
      restMs: _usualRest,
      repeats: 3,
      sound: ScaleSound.piano,
    );
    lastScale().then((r) {
      if (mounted) setState(() => _r = r);
    });
  }

  void _set({
    ScaleKind? kind,
    int? tonic,
    int? octave,
    int? octaves,
    ScaleDirection? direction,
    int? noteMs,
    int? gapMs,
    int? restMs,
    int? repeats,
    ScaleSound? sound,
  }) => setState(() {
    _r = ScaleRequest(
      kind: kind ?? _r.kind,
      tonic: tonic ?? _r.tonic,
      octave: octave ?? _r.octave,
      octaves: octaves ?? _r.octaves,
      direction: direction ?? _r.direction,
      noteMs: noteMs ?? _r.noteMs,
      gapMs: gapMs ?? _r.gapMs,
      restMs: restMs ?? _r.restMs,
      repeats: repeats ?? _r.repeats,
      sound: sound ?? _r.sound,
    );
  });

  Future<void> _create() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final created = await whileSaving(
        context,
        tr.scaleCreating,
        writeScale(_r, remember: true),
      );
      if (!mounted) return;
      tell(context, created.existed ? tr.scaleExisted : tr.scaleCreated);
      widget.onDone(created.txt);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        tell(context, problemText(e).$1);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = scalePreview(request: _r);
    const width = 300.0;
    final l = _limits;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape, includeRepeats: false):
            widget.onBack,
        // As linhas usam Enter e as setas; criar fica numa letra.
        const SingleActivator(LogicalKeyboardKey.keyC, includeRepeats: false):
            _create,
      },
      child: StagePage(
        keys: [
          ('↑ ↓', tr.keyChoose),
          ('← →', tr.keyAdjust),
          ('C', tr.scaleCreate),
          ('Esc', tr.keyBack),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.scaleScreen, style: sora(36, FontWeight.w800)),
            const SizedBox(height: 8),
            Text(tr.scaleIntro, style: inter(14, color: Palco.secondary)),
            const SizedBox(height: 20),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  Expanded(
                    flex: 3,
                    child: ListView(
                      children: [
                        for (final row in <Widget>[
                          ChoiceRow<ScaleKind>(
                            tr.scaleKind,
                            hint: _r.kind == ScaleKind.melodicMinor
                                ? tr.scaleMelodicHint
                                : null,
                            autofocus: true,
                            width: width,
                            options: [
                              for (final k in ScaleKind.values) (k, k.label),
                            ],
                            value: _r.kind,
                            onChanged: (k) => _set(kind: k),
                          ),
                          ChoiceRow<int>(
                            tr.scaleTonic,
                            hint: tr.scaleTonicHint,
                            width: width,
                            options: [
                              for (var i = 0; i < 12; i++) (i, noteNames()[i]),
                            ],
                            value: _r.tonic,
                            onChanged: (t) => _set(tonic: t),
                          ),
                          ChoiceRow<int>(
                            tr.scaleOctave,
                            hint: tr.scaleOctaveHint,
                            width: width,
                            wrap: false,
                            options: [
                              for (var o = l.octave.$1; o <= l.octave.$2; o++)
                                (o, '$o'),
                            ],
                            value: _r.octave,
                            onChanged: (o) => _set(octave: o),
                          ),
                          ChoiceRow<int>(
                            tr.scaleSpan,
                            width: width,
                            options: [
                              (1, tr.scaleSpanOne),
                              (2, tr.scaleSpanTwo),
                            ],
                            value: _r.octaves,
                            onChanged: (o) => _set(octaves: o),
                          ),
                          ChoiceRow<ScaleDirection>(
                            tr.scaleDirection,
                            width: width,
                            options: [
                              for (final d in ScaleDirection.values)
                                (d, d.label),
                            ],
                            value: _r.direction,
                            onChanged: (d) => _set(direction: d),
                          ),
                          NumberRow(
                            tr.scaleNoteLength,
                            width: width,
                            value: _r.noteMs.toDouble(),
                            min: l.noteMs.$1.toDouble(),
                            max: l.noteMs.$2.toDouble(),
                            step: l.stepMs.toDouble(),
                            show: (v) => tr.scaleSeconds(_seconds(v.round())),
                            onChanged: (v) => _set(noteMs: v.round()),
                          ),
                          NumberRow(
                            tr.scaleGap,
                            hint: tr.scaleGapHint,
                            width: width,
                            value: _r.gapMs.toDouble(),
                            min: l.gapMs.$1.toDouble(),
                            max: l.gapMs.$2.toDouble(),
                            step: l.stepMs.toDouble(),
                            show: (v) => tr.scaleSeconds(_seconds(v.round())),
                            onChanged: (v) => _set(gapMs: v.round()),
                          ),
                          NumberRow(
                            tr.scaleRepeats,
                            width: width,
                            value: _r.repeats.toDouble(),
                            min: l.repeats.$1.toDouble(),
                            max: l.repeats.$2.toDouble(),
                            step: 1,
                            show: (v) => '${v.round()}×',
                            onChanged: (v) => _set(repeats: v.round()),
                          ),
                          if (_r.repeats > 1)
                            NumberRow(
                              tr.scaleRest,
                              hint: tr.scaleRestHint,
                              width: width,
                              value: _r.restMs.toDouble(),
                              min: l.restMs.$1.toDouble(),
                              max: l.restMs.$2.toDouble(),
                              step: 100,
                              show: (v) => tr.scaleSeconds(_seconds(v.round())),
                              onChanged: (v) => _set(restMs: v.round()),
                            ),
                          ChoiceRow<ScaleSound>(
                            tr.scaleSound,
                            hint: _r.sound == ScaleSound.piano
                                ? tr.scaleSoundPianoHint
                                : null,
                            width: width,
                            options: [
                              (ScaleSound.piano, tr.scaleSoundPiano),
                              (ScaleSound.synth, tr.scaleSoundSynth),
                            ],
                            value: _r.sound,
                            onChanged: (v) => _set(sound: v),
                          ),
                        ]) ...[row, const SizedBox(height: 8)],
                      ],
                    ),
                  ),
                  Expanded(flex: 2, child: _summary(preview)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summary(ScalePreview preview) => Panel(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_title(_r), style: sora(20, FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          tr.scaleTotal(clock(preview.seconds)),
          style: inter(14, color: Palco.secondary),
        ),
        const SizedBox(height: 20),
        Text(
          tr.scaleNotes.toUpperCase(),
          style: inter(12, weight: FontWeight.w600, color: Palco.secondary),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in preview.pitches)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: p % 12 == _r.tonic
                          ? Palco.coral.withValues(alpha: .18)
                          : Palco.veil(.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      noteName(p),
                      style: inter(13, weight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: StageButton(
            _busy ? tr.scaleCreating : tr.scaleCreate,
            icon: Icons.piano_rounded,
            letter: 'C',
            primary: true,
            onPressed: _busy ? null : _create,
          ),
        ),
      ],
    ),
  );
}
