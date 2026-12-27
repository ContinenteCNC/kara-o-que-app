import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api/recordings.dart';
import '../src/rust/api/settings.dart';
import '../src/rust/api/stage.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'momentum.dart';
import 'song_view.dart';
import 'stage_painters.dart';
import 'uvr_setup.dart';
import 'video_stage.dart';

/// Ouve uma gravação com a música, os efeitos e a curva.
class PlaybackScreen extends StatefulWidget {
  const PlaybackScreen({
    super.key,
    required this.open,
    this.shared = false,
    required this.onBack,
  });

  /// Abre a gravação deste PC ou a sessão de outra pessoa.
  final Future<Playback> Function() open;

  /// Sessão de outra pessoa: não se exporta, e os ajustes da voz valem só enquanto ela toca.
  final bool shared;
  final VoidCallback onBack;

  @override
  State<PlaybackScreen> createState() => _PlaybackScreenState();
}

class _PlaybackScreenState extends State<PlaybackScreen>
    with SingleTickerProviderStateMixin {
  /// Limites do ganho (dB), como no 1.x.
  static const _maxGain = 24;
  static const _maxSongGain = 30;

  Playback? _playback;
  late PlaybackView _view;
  late VoiceSettings _voice;
  late int _songGain;
  late double _voiceVolume, _music, _vocal;
  ValueNotifier<Frame>? _frame;
  late final Ticker _ticker;
  Object? _error;

  /// Lista de dispositivos de quando a saída caiu.
  BigInt? _lostAt;
  bool _opening = false;
  bool _panel = false;
  OriginalVoice? _original;
  late bool _showOriginal;
  final _focus = FocusNode();
  final _panelFocus = FocusScopeNode();
  String? _hint;
  int _hintId = 0;
  Timer? _saving;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => _tick());
    _open();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame?.dispose();
    _focus.dispose();
    _panelFocus.dispose();
    _saveVoice();
    _close(_playback);
    super.dispose();
  }

  void _close(Playback? p) {
    if (p != null) unawaited(p.close().whenComplete(p.dispose));
  }

  /// `at`: volta a este ponto, em pausa (a saída caiu e voltou).
  Future<void> _open({double? at}) async {
    if (_opening) return;
    _opening = true;
    setState(() => _error = null);
    try {
      final playback = await widget.open();
      final view = await playback.view();
      if (!mounted) return _close(playback);
      _close(_playback);
      _playback = playback;
      if (at == null) {
        _view = view;
        _showOriginal = view.song.showOriginal;
        _voice = view.voice;
        _songGain = view.songGain;
        _voiceVolume = view.voiceVolume;
        _music = view.song.musicVolume;
        _vocal = view.song.vocalVolume;
        _frame = ValueNotifier(_read(playback));
        playback.play();
      } else {
        playback
          ..setVolumes(voice: _voiceVolume, music: _music, vocal: _vocal)
          ..setVoice(settings: _voice, songGain: _songGain)
          ..seek(t: at);
      }
      _lostAt = null;
      unawaited(playback.analyze());
      if (_original == null && view.song.hasVocal) {
        unawaited(_loadOriginal(playback));
      }
      if (!_ticker.isActive) unawaited(_ticker.start());
      if (at != null) unawaited(_show(tr.audioIsBack));
    } catch (e) {
      if (mounted && at == null) _error = e;
    }
    _opening = false;
    if (mounted) setState(() {});
  }

  Future<void> _loadOriginal(Playback p) async {
    final original = await p.original();
    if (mounted) setState(() => _original = original);
  }

  void _toggleOriginal() {
    setState(() => _showOriginal = !_showOriginal);
    unawaited(_show(_showOriginal ? tr.originalShown : tr.originalHidden));
  }

  Frame _read(Playback p) =>
      p.frame(before: NotesPainter.before, after: NotesPainter.after);

  void _tick() {
    final playback = _playback!;
    final f = _read(playback);
    _frame!.value = f;
    if (!f.lost) return;
    final now = devicesRevision();
    if (_lostAt == null) {
      _lostAt = now;
      setState(() {});
    } else if (_lostAt != now && !_opening) {
      _lostAt = now;
      _open(at: f.t);
    }
  }

  void _toggle() =>
      _frame!.value.playing ? _playback!.pause() : _playback!.play();

  void _line(int direction) {
    final to = _view.song.lineFrom(_frame!.value.t, direction);
    if (to != null) _playback!.seek(t: to);
  }

  Future<void> _show(String hint) async {
    final id = ++_hintId;
    setState(() => _hint = hint);
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (mounted && id == _hintId) setState(() => _hint = null);
  }

  void _volume(String name, {double? voice, double? music, double? vocal}) {
    _voiceVolume = voice ?? _voiceVolume;
    _music = music ?? _music;
    _vocal = vocal ?? _vocal;
    _playback!.setVolumes(voice: _voiceVolume, music: _music, vocal: _vocal);
    _show(volumeHint(name, voice ?? music ?? vocal!));
  }

  void _setVoice(VoiceSettings v) {
    setState(() => _voice = v);
    _playback!.setVoice(settings: v, songGain: _songGain);
    if (widget.shared) return;
    // O arquivo só é gravado quando o dedo para.
    _saving?.cancel();
    _saving = Timer(const Duration(milliseconds: 600), _saveVoice);
  }

  void _saveVoice() {
    if (_saving == null) return;
    _saving!.cancel();
    _saving = null;
    unawaited(saveVoiceSettings(settings: _voice));
  }

  void _gain(int by) {
    _setVoice(
      _voice.copyWith(
        enabled: true,
        gain: (_voice.gain + by).clamp(0, _maxGain).toInt(),
      ),
    );
    _show(tr.gainNow(signed(_voice.gain)));
  }

  void _setSongGain(int db) {
    setState(() => _songGain = db.clamp(-_maxSongGain, _maxSongGain).toInt());
    _setVoice(_voice.copyWith(enabled: true));
    if (!widget.shared) {
      unawaited(_playback!.saveSongGain(songGain: _songGain));
    }
    _show(tr.songGainNow(signed(_songGain)));
  }

  void _effects() {
    _setVoice(_voice.copyWith(enabled: !_voice.enabled));
    _show(_voice.enabled ? tr.effectsOn : tr.effectsOff);
  }

  void _togglePanel() {
    setState(() => _panel = !_panel);
    // Com o painel aberto, as setas ajustam a voz; as letras continuam valendo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) (_panel ? _panelFocus : _focus).requestFocus();
    });
  }

  Future<void> _export() async {
    _playback!.pause();
    // Atrás da janela nada muda, e um vídeo precisa da placa de vídeo inteira.
    _ticker.stop();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ExportDialog(
        _playback!,
        _view,
        original: _showOriginal ? _original : null,
      ),
    );
    if (mounted && !_ticker.isActive) unawaited(_ticker.start());
  }

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final (action, repeats) = switch (e.logicalKey) {
      LogicalKeyboardKey.escape => (
        _panel ? _togglePanel : widget.onBack,
        false,
      ),
      LogicalKeyboardKey.keyF => (_togglePanel, false),
      LogicalKeyboardKey.keyT => (_effects, false),
      LogicalKeyboardKey.keyE when !widget.shared => (
        () => unawaited(_export()),
        false,
      ),
      LogicalKeyboardKey.keyG => (
        () => _volume(tr.yourVoice, voice: volumeStep(_voiceVolume)),
        false,
      ),
      LogicalKeyboardKey.keyM when !_view.voiceOnly => (
        () => _volume(tr.music, music: volumeStep(_music)),
        false,
      ),
      LogicalKeyboardKey.keyV when _view.song.hasVocal => (
        () => _volume(tr.originalVoice, vocal: volumeStep(_vocal)),
        false,
      ),
      LogicalKeyboardKey.keyC when _view.song.hasVocal => (
        _toggleOriginal,
        false,
      ),
      LogicalKeyboardKey.equal ||
      LogicalKeyboardKey.add ||
      LogicalKeyboardKey.numpadAdd => (() => _gain(1), true),
      LogicalKeyboardKey.minus ||
      LogicalKeyboardKey.numpadSubtract => (() => _gain(-1), true),
      LogicalKeyboardKey.pageUp => (() => _setSongGain(_songGain + 1), true),
      LogicalKeyboardKey.pageDown => (() => _setSongGain(_songGain - 1), true),
      LogicalKeyboardKey.space => (_toggle, false),
      LogicalKeyboardKey.arrowLeft ||
      LogicalKeyboardKey.comma => (() => _line(-1), false),
      LogicalKeyboardKey.arrowRight ||
      LogicalKeyboardKey.period => (() => _line(1), false),
      _ => (null, false),
    };
    if (action == null) return KeyEventResult.ignored;
    if (repeats || e is KeyDownEvent) action();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final frame = _frame;
    if (_error != null || frame == null) {
      return CallbackShortcuts(
        bindings: {
          const SingleActivator(
            LogicalKeyboardKey.escape,
            includeRepeats: false,
          ): widget.onBack,
        },
        child: Scaffold(body: _error == null ? _busy() : _failed(_error!)),
      );
    }
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _key,
      child: Scaffold(
        body: Column(
          children: [
            SizedBox(height: 84, child: _header(frame)),
            Expanded(
              flex: 62,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(flex: 43, child: _notes(frame)),
                        Expanded(
                          flex: 19,
                          child: Lyrics(
                            _view.song,
                            frame,
                            atEnd: tr.escGoesBack,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_panel) _voicePanel(),
                ],
              ),
            ),
            SizedBox(
              height: 70,
              child: SongBar(
                _view.song,
                frame,
                voice: Palco.text,
                onSeek: (t) => _playback!.seek(t: t),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 0, 32, 6),
              child: KeyHints(
                volumes: const {'M', 'V', 'G'},
                [
                  (tr.space, tr.keyPause),
                  ('← →', tr.keyLine),
                  ('G', tr.keyYourVoice),
                  if (!_view.voiceOnly) ('M', tr.keyMusic),
                  if (_view.song.hasVocal) ...[
                    ('V', tr.keyOriginal),
                    ('C', tr.keyOriginalCurve),
                  ],
                  ('T', tr.keyEffects),
                  ('F', tr.keyAdjust),
                  if (!widget.shared) ('E', tr.keyExport),
                  ('Esc', tr.keyBack),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _busy() =>
      Focus(autofocus: true, child: Notice(tr.openingRecording, busy: true));

  Widget _failed(Object error) {
    final (title, detail) = problemText(error);
    return Notice(
      title,
      detail: detail,
      action: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          StageButton(tr.back, onPressed: widget.onBack),
          if (needsUvr(error)) UvrButton(primary: false, onDone: _open),
          StageButton(
            tr.tryAgain,
            primary: true,
            autofocus: true,
            onPressed: _open,
          ),
        ],
      ),
    );
  }

  Widget _header(ValueNotifier<Frame> frame) {
    final song = _view.song;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        spacing: 18,
        children: [
          PlayButton(frame, onPressed: _toggle),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  song.title,
                  style: sora(20, FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  [
                    song.artist,
                    _view.singer ?? tr.noSinger,
                    when(_view.startedAt),
                    if (song.tone != 0) tr.toneShort(signed(song.tone)),
                    if (song.speed != 100) tr.speedShort('${song.speed}'),
                  ].join(' · '),
                  style: inter(13, color: Palco.secondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          StageButton(
            _voice.enabled ? tr.effectsOn : tr.effectsOff,
            icon: Icons.graphic_eq_rounded,
            onPressed: _togglePanel,
          ),
          if (_view.points case final p?)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  tr.pointsCaps,
                  style: inter(
                    11,
                    weight: FontWeight.w600,
                    color: Palco.secondary,
                  ),
                ),
                Text(
                  points(p),
                  style: sora(34, FontWeight.w800).copyWith(height: 1.1),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _notes(ValueNotifier<Frame> frame) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: CustomPaint(
          painter: NotesPainter(
            _view.song,
            frame,
            original: _showOriginal ? _original : null,
            greenHits: _view.song.greenHits,
          ),
        ),
      ),
      Positioned(
        left: 32,
        top: 10,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            if (_lostAt != null) _warning(tr.outputLost),
            if (_view.voiceOnly) _warning(tr.hearVoiceOnly),
            if (_view.musicChanged) _warning(tr.musicChanged),
            if (_view.song.fallback) _warning(tr.deviceFallback),
          ],
        ),
      ),
      if (_view.song.showMomentum)
        Positioned(right: 24, top: 8, child: Gauges(_view.song, frame)),
      if (_hint != null)
        Positioned(
          right: 32 + Gauges.corner(_view.song),
          top: 10,
          child: Hint(_hint!),
        ),
    ],
  );

  Widget _warning(String text) =>
      Text(text, style: inter(13, color: Palco.amber));

  Widget _voicePanel() => Container(
    width: 460,
    margin: const EdgeInsets.only(right: 20),
    child: Panel(
      padding: const EdgeInsets.all(14),
      child: FocusScope(
        node: _panelFocus,
        child: ListView(
          children: [
            for (final row in [
              ...voiceRows(_voice, _setVoice, width: 210),
              NumberRow(
                tr.songGain,
                hint: tr.songGainHint,
                value: _songGain.toDouble(),
                min: -_maxSongGain.toDouble(),
                max: _maxSongGain.toDouble(),
                step: 1,
                width: 210,
                show: (v) => '${signed(v.round())} dB',
                onChanged: (v) => _setSongGain(v.round()),
              ),
            ])
              Padding(padding: const EdgeInsets.only(bottom: 6), child: row),
          ],
        ),
      ),
    ),
  );
}

/// Escolhe o que exportar, mostra o andamento e onde ficou.
class ExportDialog extends StatefulWidget {
  const ExportDialog(this.playback, this.view, {super.key, this.original});

  final Playback playback;
  final PlaybackView view;

  /// Curva da voz original no vídeo; `null` = escondida.
  final OriginalVoice? original;

  @override
  State<ExportDialog> createState() => _ExportDialogState();
}

enum _What { video, voiceAndMusic, voiceOnly }

class _ExportDialogState extends State<ExportDialog> {
  /// Quanto da barra é do som do vídeo, que fica pronto antes das imagens.
  static const _sound = .03;

  _What _what = _What.voiceAndMusic;
  int _height = 1080;
  int _fps = 60;
  bool _cancelled = false;

  /// Desde que as imagens começaram.
  final _drawing = Stopwatch();
  bool _mp3 = true;
  Timer? _timer;
  double _done = 0;
  String? _path;
  String? _failed;

  /// O vídeo parou porque falta o UVR: o botão instala em vez de exportar.
  bool _noUvr = false;

  bool get _working => _timer != null;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final video = _what == _What.video;
    _drawing.reset();
    setState(() {
      _failed = null;
      _noUvr = false;
      _cancelled = false;
      _done = 0;
      _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
        // As imagens do vídeo dizem elas mesmas quanto andaram.
        final done = _drawing.isRunning ? null : busyProgress();
        setState(() {
          if (done != null) _done = video ? done * _sound : done;
        });
      });
    });
    try {
      _path = video
          ? await _video()
          : await widget.playback.export_(
              withMusic: _what == _What.voiceAndMusic,
              mp3: _mp3,
              suffix: _what == _What.voiceAndMusic
                  ? tr.fileVoiceAndMusic
                  : tr.fileVoiceOnly,
            );
      if (_path == null) _failed = tr.errCancelled;
    } catch (e) {
      final (title, detail) = problemText(e);
      _failed = '$title. $detail';
      _noUvr = needsUvr(e);
    }
    _drawing.stop();
    if (!mounted) return;
    setState(() {
      _timer!.cancel();
      _timer = null;
    });
  }

  /// `null` = cancelado.
  Future<String?> _video() async {
    final video = await widget.playback.exportVideo(
      width: _height * 16 ~/ 9,
      height: _height,
      fps: _fps,
      suffix: tr.fileVideo,
    );
    _drawing.start();
    try {
      return await renderVideo(
        widget.playback,
        widget.view,
        video,
        original: widget.original,
        height: _height,
        fps: _fps,
        progress: (p) => _done = _sound + (1 - _sound) * p,
        cancelled: () => _cancelled || !mounted,
      );
    } finally {
      video.dispose();
    }
  }

  void _cancel() {
    _cancelled = true;
    cancelBusy();
  }

  /// Quanto falta, depois que o ritmo se firma.
  String get _left {
    final spent = _drawing.elapsedMilliseconds / 1000;
    if (spent < 4) return percent(_done);
    final seconds = spent * (1 - _done) / (_done - _sound);
    return '${percent(_done)} · ${tr.timeLeft(clock(seconds))}';
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape, includeRepeats: false):
          _working ? _cancel : () => Navigator.pop(context),
    },
    child: AlertDialog(
      backgroundColor: Palco.surface,
      title: Text(
        _path == null ? tr.export : tr.exported,
        style: sora(24, FontWeight.w800),
      ),
      content: SizedBox(width: 560, child: _content()),
      actions: [
        if (_path case final path?) ...[
          StageButton(tr.showInFolder, onPressed: () => revealFile(path: path)),
          StageButton(
            tr.close,
            primary: true,
            autofocus: true,
            onPressed: () => Navigator.pop(context),
          ),
        ] else if (_working)
          StageButton(tr.cancel, autofocus: true, onPressed: _cancel)
        else ...[
          StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
          if (_noUvr && _what == _What.video)
            UvrButton(onDone: _start)
          else
            StageButton(
              tr.export,
              primary: true,
              autofocus: true,
              onPressed: _start,
            ),
        ],
      ],
    ),
  );

  Widget _content() {
    if (_path case final path?) {
      return Text(path, style: inter(14, color: Palco.secondary));
    }
    if (_working) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          LinearProgressIndicator(
            value: _done,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            color: Palco.turquoise,
            backgroundColor: Palco.veil(.06),
          ),
          if (_what == _What.video)
            Text(_left, style: inter(13, color: Palco.secondary)),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        ChoiceRow(
          tr.exportWhat,
          options: [
            (_What.video, tr.video),
            (_What.voiceAndMusic, tr.voiceAndMusic),
            (_What.voiceOnly, tr.voiceOnly),
          ],
          value: _what,
          onChanged: (v) => setState(() => _what = v),
        ),
        if (_what == _What.video) ...[
          ChoiceRow(
            tr.exportFormat,
            options: const [(1080, 'MP4 1920 x 1080'), (720, 'MP4 1280 x 720')],
            value: _height,
            onChanged: (v) => setState(() => _height = v),
          ),
          ChoiceRow(
            tr.videoFps,
            hint: tr.videoFpsHint,
            options: const [(60, '60'), (30, '30')],
            value: _fps,
            onChanged: (v) => setState(() => _fps = v),
          ),
        ] else
          ChoiceRow(
            tr.exportFormat,
            options: const [(true, 'MP3 320 kbps'), (false, 'WAV 16 bits')],
            value: _mp3,
            onChanged: (v) => setState(() => _mp3 = v),
          ),
        Text(
          _failed ?? (_what == _What.video ? tr.videoHint : tr.exportHint),
          style: inter(
            13,
            color: _failed == null ? Palco.secondary : Palco.amber,
          ),
        ),
      ],
    );
  }
}
