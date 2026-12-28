import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../home.dart';
import '../online.dart';
import '../rows.dart';
import '../src/rust/api/recordings.dart' show busyProgress, cancelBusy;
import '../src/rust/api/settings.dart' show pickAudioFile;
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'uvr_setup.dart';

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

  /// O tom e o andamento escolhidos já estão prontos no disco.
  bool _toneReady = true;

  /// Andamentos oferecidos (% do original).
  static final _speeds = [for (var p = 50; p <= 150; p += 5) p];

  bool get _canChange =>
      !widget.open.preparing && (widget.open.view?.canChangeTone ?? false);

  void _tone(int by) {
    if (!_canChange) return;
    _setTone((widget.open.tone + by).clamp(-6, 6).toInt());
  }

  void _speed(int by) {
    if (!_canChange) return;
    _setSpeed((widget.open.speed + 5 * by).clamp(50, 150).toInt());
  }

  Future<void> _setTone(int tone) async {
    setState(() => widget.open.tone = tone);
    await _checkReady();
  }

  Future<void> _setSpeed(int speed) async {
    setState(() => widget.open.speed = speed);
    await _checkReady();
  }

  Future<void> _checkReady() async {
    final open = widget.open;
    final (tone, speed) = (open.tone, open.speed);
    final ready = await open.stage!.toneReady(tone: tone, speed: speed);
    if (mounted && open.tone == tone && open.speed == speed) {
      setState(() => _toneReady = ready);
    }
  }

  @override
  void didUpdateWidget(BeforeScreen old) {
    super.didUpdateWidget(old);
    _opened();
  }

  /// A música acabou de abrir (ou já estava aberta ao mostrar a tela): tom lembrado e retorno.
  void _opened() {
    final open = widget.open;
    if (open.view != null && !_asked) {
      _asked = true;
      _monitor = open.monitor ?? open.view!.monitor;
      _monitorDb = open.monitor == null ? open.view!.monitorDb : open.monitorDb;
      _voiceFile = open.stage?.voiceInput();
      _setTone(open.tone);
    }
  }

  bool _asked = false;

  /// Retorno da voz ao vivo: ligado e volume (dB), como estão salvos.
  bool? _monitor;
  double _monitorDb = 0;

  Future<void> _setMonitor(bool on, double db) async {
    setState(() {
      _monitor = on;
      _monitorDb = db;
    });
    widget.open
      ..monitor = on
      ..monitorDb = db;
    try {
      await widget.open.stage?.setMonitor(on_: on, gainDb: db);
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
  }

  @override
  void initState() {
    super.initState();
    _opened();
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
            widget.open.preparing ? cancelBusy : widget.onBack,
        for (final key in const [
          SingleActivator(LogicalKeyboardKey.add),
          SingleActivator(LogicalKeyboardKey.numpadAdd),
          SingleActivator(LogicalKeyboardKey.equal),
          SingleActivator(LogicalKeyboardKey.equal, shift: true),
        ])
          key: () => _tone(1),
        for (final key in const [
          SingleActivator(LogicalKeyboardKey.minus),
          SingleActivator(LogicalKeyboardKey.numpadSubtract),
        ])
          key: () => _tone(-1),
        const SingleActivator(LogicalKeyboardKey.period): () => _speed(1),
        const SingleActivator(LogicalKeyboardKey.numpadDecimal): () =>
            _speed(1),
        const SingleActivator(LogicalKeyboardKey.comma): () => _speed(-1),
        const SingleActivator(LogicalKeyboardKey.numpadComma): () => _speed(-1),
      },
      child: StagePage(
        keys: [
          ('Tab', tr.keyNextField),
          ('← →', tr.keyAdjust),
          ('+ −', tr.keyTone),
          (', .', tr.keySpeed),
          ('G', tr.keyRecord),
          ('Enter', tr.keyContinue),
          ('Esc', tr.keyChangeSong),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Steps(2),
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
    final OpenSong(:card, :view) = widget.open;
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
          // O de quem canta só depois de escolher quem é: aqui vai o primeiro lugar da música.
          fact(
            tr.songRecord,
            card.record == null
                ? '–'
                : [points(card.record!), ?card.recordBy].join(' · '),
            card.record == null ? Palco.text : Palco.amber,
          ),
          const SizedBox(height: 8),
          fact(tr.goldenNotes, view == null ? '' : '${view.golden}'),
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
          StageButton(tr.changeSong, onPressed: widget.onBack),
          if (needsUvr(widget.open.error))
            UvrButton(primary: false, onDone: widget.onRetry),
          StageButton(
            tr.tryAgain,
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
      return Notice(tr.openingSong, busy: true);
    }
    if (open.preparing) return _preparing();
    final delete = view.recordingsToDelete;
    // As opções rolam quando não cabem; os botões ficam sempre inteiros embaixo. Sem isso, a
    // metade de baixo do Cantar saía da área que recebe cliques (0.9.0, com o retorno ligado).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr.step3, style: sora(22, FontWeight.w700)),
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
                                    tr.recordMyVoice,
                                    letter: 'G',
                                    style: inter(14, weight: FontWeight.w600),
                                  ),
                                  Text(
                                    open.record && delete > 0
                                        ? tr.recordLimit(
                                            points(
                                              view.recordingsMaxMb.round(),
                                            ),
                                            '$delete',
                                          )
                                        : !open.record &&
                                              Online.instance.available
                                        ? tr.recordNeeded
                                        : tr.recordHint,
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
                      const SizedBox(height: 8),
                      _monitorRow(),
                      const SizedBox(height: 8),
                      _voiceRow(),
                      const SizedBox(height: 8),
                      ChoiceRow<int>(
                        tr.tone,
                        hint: !view.canChangeTone
                            ? tr.toneNoTool
                            : (_toneReady || open.tone == 0
                                  ? tr.toneHint
                                  : tr.toneSlow),
                        hintColor:
                            view.canChangeTone && !_toneReady && open.tone != 0
                            ? Palco.amber
                            : null,
                        options: [
                          for (
                            var n = view.canChangeTone ? -6 : 0;
                            n <= (view.canChangeTone ? 6 : 0);
                            n++
                          )
                            (
                              n,
                              n == 0
                                  ? tr.toneOriginal
                                  : n.abs() == 1
                                  ? tr.toneValueOne(signed(n))
                                  : tr.toneValue(signed(n)),
                            ),
                        ],
                        value: open.tone,
                        onEnter: widget.onSing,
                        onChanged: _setTone,
                      ),
                      const SizedBox(height: 8),
                      ChoiceRow<int>(
                        tr.speed,
                        hint: !view.canChangeTone
                            ? tr.toneNoTool
                            : (_toneReady || open.speed == 100
                                  ? tr.speedHint
                                  : tr.speedSlow),
                        // Fora do original a nota não vale placar: o aviso fica à vista.
                        hintColor: view.canChangeTone && open.speed != 100
                            ? Palco.amber
                            : null,
                        wrap: false,
                        options: [
                          for (final p in view.canChangeTone ? _speeds : [100])
                            (
                              p,
                              p == 100 ? tr.speedOriginal : tr.speedValue('$p'),
                            ),
                        ],
                        value: open.speed,
                        onEnter: widget.onSing,
                        onChanged: _setSpeed,
                      ),
                      // Quem baixar escondendo a janela vê o tom liberado sozinho (home.dart).
                      if (!view.canChangeTone) ...[
                        const SizedBox(height: 8),
                        const UvrButton(primary: false),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        'VOLUMES',
                        style: inter(
                          12,
                          weight: FontWeight.w600,
                          color: Palco.secondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _volume(
                        tr.music,
                        null,
                        open.music,
                        (v) => open.music = v,
                      ),
                      _volume(
                        tr.originalVoice,
                        view.hasVocal ? tr.guideHint : tr.noVocal,
                        open.vocal,
                        view.hasVocal ? (v) => open.vocal = v : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _device(
                  Icons.mic_none_rounded,
                  view.microphone,
                  LevelBars(_levelDb),
                ),
                const SizedBox(height: 8),
                _device(Icons.headphones_rounded, view.output, null),
                if (view.fallback) ...[
                  const SizedBox(height: 8),
                  Text(tr.deviceFallback, style: inter(13, color: Palco.amber)),
                ],
                if (view.soundFallback) ...[
                  const SizedBox(height: 8),
                  Text(tr.soundFallback, style: inter(13, color: Palco.amber)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 12,
          children: [
            StageButton(
              tr.changeSong,
              icon: Icons.chevron_left_rounded,
              onPressed: widget.onBack,
            ),
            StageButton(
              tr.goOn,
              icon: Icons.chevron_right_rounded,
              primary: true,
              autofocus: true,
              onPressed: widget.onSing,
            ),
          ],
        ),
      ],
    );
  }

  /// Voz na caixa pela saída do programa, com os efeitos de Voz e efeitos.
  Widget _monitorRow() {
    final on = _monitor ?? false;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Palco.veil(.03),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      tr.liveMonitor,
                      style: inter(14, weight: FontWeight.w600),
                    ),
                    Text(
                      tr.liveMonitorHint,
                      style: inter(12, color: Palco.secondary),
                    ),
                  ],
                ),
              ),
              Switch(
                value: on,
                activeTrackColor: Palco.coral,
                onChanged: (v) => _setMonitor(v, _monitorDb),
              ),
            ],
          ),
          if (on)
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _monitorDb,
                    min: -20,
                    max: 20,
                    divisions: 40,
                    onChanged: (v) => _setMonitor(true, v.roundToDouble()),
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: Text(
                    '${signed(_monitorDb.round())} dB',
                    textAlign: TextAlign.right,
                    style: inter(14, color: Palco.secondary),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  /// Teste: a voz de um arquivo no lugar do microfone (para comparar versões). Não grava nem salva.
  String? _voiceFile;
  bool _voiceLoading = false;

  Future<void> _setVoice(String? path) async {
    final stage = widget.open.stage;
    if (stage == null) return;
    setState(() => _voiceLoading = true);
    try {
      await stage.setVoiceInput(path: path);
      _voiceFile = path;
      if (path != null) widget.open.record = false;
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
    if (mounted) setState(() => _voiceLoading = false);
  }

  Future<String?> _pickVoice() => pickAudioFile(
    title: tr.voiceFile,
    from: _voiceFile ?? widget.open.view?.voiceFile,
  );

  Widget _voiceRow() {
    final on = _voiceFile != null;
    final name = (_voiceFile ?? '').split(RegExp(r'[\\/]')).last;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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
                Text(tr.voiceFile, style: inter(14, weight: FontWeight.w600)),
                Text(
                  _voiceLoading
                      ? tr.voiceFileLoading
                      : on
                      ? name
                      : tr.voiceFileHint,
                  style: inter(12, color: on ? Palco.amber : Palco.secondary),
                ),
              ],
            ),
          ),
          if (on)
            StageButton(
              tr.voiceFilePick,
              onPressed: _voiceLoading
                  ? null
                  : () async {
                      final path = await _pickVoice();
                      if (path != null) await _setVoice(path);
                    },
            ),
          Switch(
            value: on,
            activeTrackColor: Palco.amber,
            onChanged: _voiceLoading
                ? null
                : (v) async {
                    if (!v) return _setVoice(null);
                    final last = widget.open.view?.voiceFile;
                    final path = last ?? await _pickVoice();
                    if (path != null) await _setVoice(path);
                  },
          ),
        ],
      ),
    );
  }

  Widget _preparing() => Focus(
    autofocus: true,
    child: Notice(
      switch ((widget.open.tone, widget.open.speed)) {
        (final t, 100) => tr.preparingTone(signed(t)),
        (0, final s) => tr.preparingSpeed('$s'),
        (final t, final s) => tr.preparingBoth(signed(t), '$s'),
      },
      action: SizedBox(
        width: 420,
        child: Column(
          spacing: 20,
          children: [
            LinearProgressIndicator(
              value: busyProgress(),
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
              color: Palco.turquoise,
              backgroundColor: Palco.veil(.06),
            ),
            StageButton(tr.cancel, onPressed: cancelBusy),
          ],
        ),
      ),
    ),
  );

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
