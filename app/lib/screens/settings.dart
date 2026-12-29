import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../online.dart';
import '../src/rust/api.dart';
import '../src/rust/api/library.dart';
import '../src/rust/api/online.dart'
    show Sharing, autoVoice, setAutoVoice, sharing;
import '../src/rust/api/prepare.dart';
import '../src/rust/api/recordings.dart';
import '../src/rust/api/settings.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'momentum.dart';
import 'account.dart';
import 'online.dart';
import 'share.dart' show askAutoVoice;
import 'singers.dart' show newUser;
import 'uvr_setup.dart';

enum _Category {
  audio(Icons.headphones_outlined),
  microphone(Icons.mic_none_rounded),
  voice(Icons.graphic_eq_rounded),
  volumes(Icons.volume_up_outlined),
  recordings(Icons.album_outlined),
  songs(Icons.library_music_outlined),
  look(Icons.palette_outlined),
  online(Icons.cloud_outlined),
  singers(Icons.people_outline_rounded);

  const _Category(this.icon);

  final IconData icon;

  String get label => switch (this) {
    audio => tr.catAudio,
    microphone => tr.catMicrophone,
    voice => tr.catVoice,
    volumes => tr.catVolumes,
    recordings => tr.catRecordings,
    songs => tr.catSongs,
    look => tr.catLook,
    online => tr.catOnline,
    singers => tr.catSingers,
  };
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onBack,
    required this.onSingerRemoved,
    required this.devicesChanged,
  });

  final VoidCallback onBack;
  final void Function(int id) onSingerRemoved;

  /// Muda quando um dispositivo é ligado ou desligado.
  final BigInt devicesChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();

  /// Os testes começam sempre na primeira categoria.
  @visibleForTesting
  static void forgetCategory() => _SettingsScreenState._last = _Category.audio;

  /// A próxima abertura mostra Placar mundial (link do aviso de envio automático).
  static void startAtOnline() => _SettingsScreenState._last = _Category.online;
}

class _SettingsScreenState extends State<SettingsScreen> {
  static _Category _last = _Category.audio;

  _Category _category = _last;
  SettingsView? _s;
  Devices? _devices;
  List<Singer> _singers = const [];
  VoiceSettings? _voice;
  Object? _error;
  final _nav = [for (final _ in _Category.values) FocusNode()];
  bool _onNav = true;

  /// Modelos de separação do UVR: lidos só ao abrir a categoria Músicas, porque demora.
  List<SeparationModel>? _models;
  bool _readingModels = false;

  /// Microfone aberto para o medidor e a calibração.
  MicTest? _mic;
  Object? _micError;
  int _micId = 0;

  /// O microfone anterior ainda fechando: no exclusivo e no ASIO, o próximo só abre depois.
  Future<void> _closing = Future.value();

  bool _opening = false;

  /// Vê se um driver ASIO foi instalado ou se o dispositivo parou, e tenta de novo o modo que não abriu.
  /// Só nos modos diretos.
  Timer? _watch;

  /// Ouvindo o microfone no fone, em Áudio, Microfone e detecção ou Voz e efeitos. Desliga ao trocar de
  /// categoria.
  bool _listening = false;

  /// Cantor ligado à conta online, se houver.

  @override
  void initState() {
    super.initState();
    _load();
    _openMic();
    Online.instance.accounts.addListener(_onlineChanged);
    unawaited(Online.instance.refreshEmails());
    uvrInstalled.addListener(_uvrChanged);
    Online.instance.pending.addListener(_onlineChanged);
  }

  Future<void> _uvrChanged() async {
    if (!mounted) return;
    await _load();
    await _readModels();
  }

  void _onlineChanged() {
    if (mounted) _load();
  }

  @override
  void didUpdateWidget(SettingsScreen old) {
    super.didUpdateWidget(old);
    if (old.devicesChanged != widget.devicesChanged) {
      _load();
      _openMic();
    }
  }

  @override
  void dispose() {
    Online.instance.accounts.removeListener(_onlineChanged);
    uvrInstalled.removeListener(_uvrChanged);
    Online.instance.pending.removeListener(_onlineChanged);
    for (final n in _nav) {
      n.dispose();
    }
    _micId++;
    _watch?.cancel();
    _closeMic();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final (s, devs, people, voice, auto) = await (
        settings(),
        devices(),
        singers(),
        voiceSettings(),
        autoVoice(),
      ).wait;
      final kept = {
        for (final a in Online.instance.accounts.value)
          a.id: await sharing(account: a.id),
      };
      if (!mounted) return;
      setState(() {
        _kept = kept;
        _s = s;
        _devices = devs;
        _singers = people.all;
        _voice = voice;
        _auto = auto;
      });
      _watchSound();
      _readModels();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _closeMic() {
    final mic = _mic;
    _mic = null;
    if (mic != null) _closing = mic.close().whenComplete(mic.dispose);
  }

  void _watchSound() {
    _watch?.cancel();
    _watch = null;
    if (_s?.soundMode == SoundMode.shared) return;
    _watch = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (_opening) return;
      if (_soundFailed != null || (_mic?.lost() ?? false)) return _openMic();
      if (_category != _Category.audio) return;
      final now = await asioDrivers();
      if (mounted && now.length != _s?.asioDrivers.length) {
        await _load();
        if (_s?.soundMode == SoundMode.asio) await _openMic();
      }
    });
  }

  double _micLevel() => _mic?.levelDb() ?? -120;

  /// O microfone só fica aberto nas categorias que o usam.
  Future<void> _openMic() async {
    final id = ++_micId;
    _closeMic();
    if (_category != _Category.audio &&
        _category != _Category.microphone &&
        _category != _Category.voice) {
      _micError = null;
      return;
    }
    _opening = true;
    try {
      await _closing;
      if (!mounted || id != _micId) return;
      final mic = await MicTest.open();
      if (!mounted || id != _micId) {
        await mic.close();
        return mic.dispose();
      }
      setState(() {
        _mic = mic;
        _micError = null;
      });
      _applyListen();
    } catch (e) {
      if (mounted && id == _micId) setState(() => _micError = e);
    } finally {
      if (id == _micId) _opening = false;
    }
  }

  Future<void> _do(Future<void> change, {bool reopenMic = false}) async {
    try {
      await change;
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
    if (!mounted) return;
    await _load();
    if (reopenMic && mounted) await _openMic();
  }

  /// Voz no fone como está escolhido: em Voz e efeitos, com os efeitos salvos.
  void _applyListen() =>
      _mic?.listen(on_: _listening, effects: _category == _Category.voice);

  void _setListening(bool on) {
    setState(() => _listening = on);
    _applyListen();
  }

  Future<void> _number(Number which, double value) =>
      _do(setNumber(which: which, value: value));
  void _switch(Toggle which, bool on) => _do(setSwitch(which: which, on_: on));
  Future<void> _choice(Choice which, String? value, {bool reopenMic = false}) =>
      _do(
        setChoice(which: which, value: value),
        reopenMic: reopenMic,
      );

  void _select(_Category c) {
    if (c == _category) return;
    setState(() {
      _last = _category = c;
      _listening = false;
    });
    _openMic();
    _readModels();
  }

  Future<void> _readModels() async {
    if (_category != _Category.songs || _models != null || _readingModels) {
      return;
    }
    if (_s?.uvr == null) return;
    _readingModels = true;
    try {
      final models = await separationModels();
      if (mounted) setState(() => _models = models);
    } catch (_) {
      // Sem a lista, a linha mostra só o aviso.
    }
    _readingModels = false;
  }

  Widget _modelRow() {
    final models = _models;
    if (models == null) {
      return SettingRow(
        tr.separationModel,
        hint: tr.loadingModels,
        child: const SizedBox(),
      );
    }
    String id(SeparationModel m) => '${m.vr ? 'vr' : 'mdx'}|${m.name}';
    final chosen = models.where((m) => m.chosen).firstOrNull ?? models.first;
    return ChoiceRow<String>(
      tr.separationModel,
      hint: tr.separationModelHint,
      width: 420,
      options: [
        for (final (i, m) in models.indexed)
          (id(m), i == 0 ? tr.defaultModel(m.name) : m.name),
      ],
      value: id(chosen),
      onChanged: (v) async {
        final m = models.firstWhere((m) => id(m) == v);
        await _do(chooseModel(vr: m.vr, name: m.name));
        if (!mounted) return;
        setState(() {
          _models = [
            for (final x in models)
              SeparationModel(vr: x.vr, name: x.name, chosen: id(x) == v),
          ];
        });
      },
    );
  }

  void _escape() {
    if (_onNav) return widget.onBack();
    _nav[_category.index].requestFocus();
  }

  Future<void> _calibrate() async {
    final mic = _mic;
    if (mic == null) return;
    final done = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CalibrationDialog(mic),
    );
    if (done ?? false) await _load();
  }

  Future<void> _pick(Choice which, String title, String from) async {
    final path = await pickFolder(title: title, from: from);
    if (path != null) await _choice(which, path);
  }

  Future<void> _addFolder() async {
    final from = _s!.songFolders.firstOrNull;
    final path = await pickFolder(title: tr.songFolders, from: from);
    if (path != null) await _do(addSongFolder(path: path));
  }

  Future<void> _removeFolder(String path) async {
    if (_s!.songFolders.length == 1) return tell(context, tr.lastFolder);
    final yes = await confirm(
      context,
      title: tr.removeFolder,
      detail: tr.removeFolderDetail(path),
      yes: tr.remove,
    );
    if (yes) await _do(removeSongFolder(path: path));
  }

  Future<void> _removeSinger(Singer s) async {
    final yes = await confirm(
      context,
      title: tr.removeSinger(s.name),
      detail: s.online == null ? tr.removeSingerDetail : tr.removeAccountDetail,
      yes: tr.onlineSignOut,
    );
    if (!yes) return;
    if (accountOf(s) case final a?) await Online.instance.signOut(a.id);
    await _do(removeSinger(id: s.id));
    widget.onSingerRemoved(s.id);
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      final (title, detail) = problemText(error);
      return Notice(title, detail: detail);
    }
    final s = _s;
    if (s == null) return const SizedBox.expand();
    SingleActivator on(LogicalKeyboardKey key) =>
        SingleActivator(key, includeRepeats: false);
    return CallbackShortcuts(
      bindings: {
        on(LogicalKeyboardKey.escape): _escape,
        if (_canCalibrate) on(LogicalKeyboardKey.keyC): _calibrate,
      },
      child: StagePage(
        keys: [
          ('↑ ↓', _onNav ? tr.keyCategory : tr.keySetting),
          if (_onNav)
            ('→', tr.keySettings)
          else ...[
            ('← →', tr.keyAdjust),
            if (_category == _Category.songs || _category == _Category.singers)
              ('Delete', tr.keyRemove),
          ],
          if (_canCalibrate) ('C', tr.keyCalibrate),
          ('Esc', _onNav ? tr.keyBack : tr.keyCategories),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.sectionSettings, style: sora(36, FontWeight.w800)),
            const SizedBox(height: 18),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  SizedBox(width: 250, child: _categories()),
                  Expanded(
                    child: FocusTraversalGroup(
                      child: ListView(
                        key: ValueKey(_category),
                        children: [
                          for (final row in _rows(s))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: row,
                            ),
                        ],
                      ),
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

  Widget _categories() => Focus(
    canRequestFocus: false,
    onFocusChange: (on) => setState(() => _onNav = on),
    child: ListView(
      children: [for (final c in _Category.values) _categoryItem(c)],
    ),
  );

  Widget _categoryItem(_Category c) {
    final on = c == _category;
    return Focus(
      focusNode: _nav[c.index],
      autofocus: on,
      onFocusChange: (focused) {
        if (focused) _select(c);
      },
      onKeyEvent: (_, e) {
        if (e is KeyUpEvent) return KeyEventResult.ignored;
        final count = _Category.values.length;
        switch (e.logicalKey) {
          case LogicalKeyboardKey.arrowDown:
            _nav[(c.index + 1) % count].requestFocus();
          case LogicalKeyboardKey.arrowUp:
            _nav[(c.index - 1) % count].requestFocus();
          case LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.enter:
            // As outras categorias não são paradas do Tab: o próximo é o primeiro ajuste.
            _nav[c.index].nextFocus();
          default:
            return KeyEventResult.ignored;
        }
        return KeyEventResult.handled;
      },
      skipTraversal: !on,
      child: GestureDetector(
        onTap: () => _nav[c.index].requestFocus(),
        child: Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: on ? Palco.raised : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: on && _onNav ? Palco.coral : Colors.transparent,
              width: 2,
            ),
          ),
          child: Row(
            spacing: 12,
            children: [
              Icon(c.icon, size: 20, color: on ? Palco.coral : Palco.secondary),
              Expanded(
                child: Text(
                  c.label,
                  style: inter(
                    14,
                    weight: FontWeight.w600,
                    color: on ? Palco.text : Palco.secondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _rows(SettingsView s) => switch (_category) {
    _Category.audio => _audio(s),
    _Category.microphone => _microphone(s),
    _Category.voice => [
      _MicLevel(_micLevel, gate: s.gateDb, error: _micError),
      _listenRow(tr.listenWithFx, tr.listenWithFxHint),
      ...voiceRows(_voice!, (v) async {
        setState(() => _voice = v);
        await _do(saveVoiceSettings(settings: v));
        _applyListen();
      }),
      SwitchRow(
        tr.liveMonitor,
        hint: tr.liveMonitorHint,
        value: s.monitor,
        onChanged: (on) => _switch(Toggle.monitor, on),
      ),
      if (s.monitor || _listening) _monitorVolume(s),
    ],
    _Category.volumes => _volumes(s),
    _Category.recordings => _recordings(s),
    _Category.songs => _songs(s),
    _Category.look => _look(s),
    _Category.online => onlineRows(
      context,
      auto: _auto,
      onAuto: _setAuto,
      remembered: _kept,
      changed: _load,
    ),
    _Category.singers => [
      if (_singers.isEmpty) Notice(tr.noSingers),
      for (final p in _singers)
        if (p.guest) _singerRow(p),
      for (final p in _singers)
        if (!p.guest) _singerRow(p),
      // A tela "Quem vai cantar?" só aparece com uma música aberta: aqui dá para entrar sem ela.
      Align(
        alignment: Alignment.centerLeft,
        child: StageButton(
          tr.newSinger,
          icon: Icons.add_rounded,
          onPressed: () async {
            await newUser(context, _singers);
            await _load();
          },
        ),
      ),
    ],
  };

  /// O envio automático, com a voz, de todas as contas.
  bool _auto = false;

  /// O que cada conta mandou lembrar ao enviar pelo resultado.
  Map<String, Sharing> _kept = const {};

  Future<void> _setAuto(bool on) async {
    if (on && !await askAutoVoice(context)) return;
    await _do(setAutoVoice(on_: on));
    // Sem gravação a nota não vai.
    if (on) await _do(setSwitch(which: Toggle.record, on_: true));
    await _load();
  }

  /// Um usuário por linha. Conta: editar e sair; sem conta: entrar e sair; o convidado não sai.
  Widget _singerRow(Singer p) {
    final online = Online.instance.available;
    final account = accountOf(p);
    final hint = [
      if (p.guest) tr.guestHint,
      if (account != null) account.email,
      if (p.online != null && account == null) tr.onlineNoLogin,
      tr.sessions(p.sessions),
    ].join(' · ');
    if (p.guest) return ActionsRow(p.name, hint: hint, actions: const []);
    return ActionsRow(
      p.name,
      hint: hint,
      actions: [
        if (account != null)
          (
            tr.accountEdit,
            () async {
              await editAccount(context, p);
              await _load();
            },
            false,
          )
        else if (online)
          (
            p.online == null ? tr.userSignIn : tr.userSignInAgain,
            () => _signIn(p),
            false,
          ),
        (tr.onlineSignOut, () => _removeSinger(p), true),
      ],
    );
  }

  Future<void> _signIn(Singer p) async {
    await signInAndLink(context, to: p, users: _singers);
    await _load();
  }

  /// Padrão do sistema, os ligados agora e o escolhido, mesmo desligado.
  Widget _device(
    Choice which,
    String label,
    List<String> all,
    String? chosen, {
    String? hint,
  }) {
    // O nome guardado pode ser só uma parte do nome do dispositivo.
    final part = chosen?.toLowerCase();
    final found = part == null
        ? null
        : all.where((d) => d.toLowerCase().contains(part)).firstOrNull;
    final missing = chosen != null && found == null;
    return ChoiceRow<String?>(
      label,
      hint: missing ? tr.deviceOff : hint,
      hintColor: missing ? Palco.amber : null,
      width: 420,
      options: [
        (null, tr.systemDefault),
        for (final d in all) (d, d),
        if (missing) (chosen, chosen),
      ],
      value: found ?? chosen,
      onChanged: (v) => _choice(which, v, reopenMic: true),
    );
  }

  Widget _delay(SettingsView s) => NumberRow(
    tr.delay,
    hint: s.calibratedAt == null
        ? tr.delayHint
        : tr.delayMeasured(when(s.calibratedAt!)),
    value: s.delayMs,
    min: 0,
    max: 300,
    // Nos outros modos o atraso todo é de uns 10 ms.
    step: s.soundMode == SoundMode.shared ? 5 : 1,
    show: (v) => '${v.round()} ms',
    onChanged: (v) => _number(Number.delayMs, v),
  );

  bool get _canCalibrate => _mic != null && _category != _Category.voice;

  /// O que fazer quando o modo de som não abriu.
  String? get _soundFailed => switch (_micError) {
    final AppError e when e.problem == Problem.soundMode => problemText(e).$2,
    _ => null,
  };

  /// Ouvir o microfone no fone, só enquanto esta categoria estiver aberta.
  Widget _listenRow(String label, String hint) =>
      SwitchRow(label, hint: hint, value: _listening, onChanged: _setListening);

  /// O mesmo volume vale para o retorno ao cantar e para ouvir aqui.
  Widget _monitorVolume(SettingsView s) => NumberRow(
    tr.liveMonitorVolume,
    value: s.monitorDb,
    min: -20,
    max: 20,
    step: 1,
    show: (v) => '${signed(v.round())} dB',
    onChanged: (v) async {
      await _number(Number.monitorDb, v);
      _applyListen();
    },
  );

  Widget _calibration() => ActionRow(
    tr.calibrate,
    hint: tr.calibrateHint,
    action: tr.start,
    onPressed: _mic == null ? null : _calibrate,
  );

  /// Modo de som, e o que cada modo pede.
  List<Widget> _sound(SettingsView s) {
    final asio = s.soundMode == SoundMode.asio;
    final none = asio && s.asioDrivers.isEmpty;
    final failed = none ? null : _soundFailed;
    return [
      ChoiceRow<SoundMode>(
        tr.soundMode,
        hint: switch (s.soundMode) {
          SoundMode.shared => tr.soundSharedHint,
          SoundMode.exclusive => tr.soundExclusiveHint,
          SoundMode.asio => tr.soundAsioHint,
        },
        options: [
          (SoundMode.shared, tr.soundShared),
          (SoundMode.exclusive, tr.soundExclusive),
          (SoundMode.asio, tr.soundAsio),
        ],
        value: s.soundMode,
        onChanged: (v) => _do(setSoundMode(which: v), reopenMic: true),
      ),
      if (none)
        ActionRow(
          tr.asioMissing,
          hint: tr.asioMissingHint,
          action: tr.asioDownload,
          onPressed: () => openSite(which: Site.asio4All),
        )
      else ...[
        if (failed != null)
          ActionRow(
            tr.errSoundMode,
            hint: failed,
            action: tr.soundRetry,
            onPressed: _openMic,
          ),
        if (s.soundBlocks.isNotEmpty)
          ChoiceRow<double>(
            tr.soundBlock,
            hint: tr.soundBlockHint,
            options: [
              for (final b in s.soundBlocks)
                (b, asio ? tr.soundSamples('${b.round()}') : '${b.round()} ms'),
            ],
            value: s.soundBlock,
            wrap: false,
            onChanged: (v) => _do(setSoundBlock(value: v), reopenMic: true),
          ),
        if (asio) ...[
          if (s.asioDrivers.length > 1)
            ChoiceRow<String?>(
              tr.asioDriver,
              width: 420,
              options: [for (final d in s.asioDrivers) (d, d)],
              value: s.asioDrivers.contains(s.asioDriver)
                  ? s.asioDriver
                  : s.asioDrivers.first,
              onChanged: (v) => _choice(Choice.asioDriver, v, reopenMic: true),
            ),
          ActionRow(
            tr.asioPanel,
            hint: tr.asioPanelHint,
            action: tr.asioPanelOpen,
            onPressed: () async {
              if (!await asioPanel() && mounted) {
                tell(context, tr.asioPanelFailed);
              }
            },
          ),
        ],
      ],
    ];
  }

  List<Widget> _audio(SettingsView s) => [
    _MicLevel(_micLevel, gate: s.gateDb, error: _micError),
    _listenRow(tr.listenMic, tr.listenMicHint),
    if (_listening) _monitorVolume(s),
    ..._sound(s),
    // No ASIO, quem escolhe o microfone é o driver.
    if (s.soundMode != SoundMode.asio)
      _device(
        Choice.microphone,
        tr.microphone,
        _devices!.microphones,
        s.microphone,
      ),
    _device(
      Choice.output,
      tr.output,
      _devices!.outputs,
      s.output,
      hint: s.soundMode == SoundMode.asio ? tr.outputPlaybackOnly : null,
    ),
    _delay(s),
    _calibration(),
    SwitchRow(
      tr.sameVolume,
      hint: tr.sameVolumeHint,
      value: s.sameVolume,
      onChanged: (on) => _switch(Toggle.sameVolume, on),
    ),
  ];

  List<Widget> _microphone(SettingsView s) => [
    _MicLevel(_micLevel, gate: s.gateDb, error: _micError),
    _listenRow(tr.listenMic, tr.listenMicHint),
    if (_listening) _monitorVolume(s),
    NumberRow(
      tr.sensitivity,
      hint: tr.sensitivityHint,
      value: s.gateDb,
      min: -70,
      max: -20,
      step: 5,
      show: (v) => '${signed(v.round())} dB',
      onChanged: (v) => _number(Number.gateDb, v),
    ),
    _delay(s),
    _calibration(),
    SwitchRow(
      tr.anyOctave,
      hint: tr.anyOctaveHint,
      value: s.anyOctave,
      onChanged: (on) => _switch(Toggle.anyOctave, on),
    ),
  ];

  List<Widget> _volumes(SettingsView s) {
    Widget volume(String label, Number which, double value) => NumberRow(
      label,
      value: value,
      min: 0,
      max: 1,
      step: .2,
      show: (v) => v == 0 ? tr.muted : percent(v),
      onChanged: (v) => _number(which, v),
    );
    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 0, 0),
      child: Text(
        text,
        style: inter(12, weight: FontWeight.w600, color: Palco.secondary),
      ),
    );
    return [
      title(tr.whenSinging),
      volume(tr.music, Number.singMusic, s.singMusic),
      volume(tr.originalVoice, Number.singVocal, s.singVocal),
      SwitchRow(
        tr.showOriginal,
        hint: tr.showOriginalHint,
        value: s.showOriginal,
        onChanged: (on) => _switch(Toggle.showOriginal, on),
      ),
      SwitchRow(
        tr.showMomentum,
        hint: tr.showMomentumHint,
        value: s.showMomentum,
        onChanged: (on) => _switch(Toggle.showMomentum, on),
      ),
      if (s.showMomentum) ...[
        ChoiceRow<Difficulty>(
          tr.difficulty,
          hint: tr.difficultyHint,
          options: [for (final d in Difficulty.values) (d, difficultyName(d))],
          value: s.difficulty,
          wrap: false,
          onChanged: (v) => _do(setDifficulty(which: v)),
        ),
        ChoiceRow<double>(
          tr.gaugeSize,
          hint: tr.gaugeSizeHint,
          options: [
            (.7, tr.gaugeSmall),
            (1, tr.gaugeMedium),
            (1.4, tr.gaugeLarge),
          ],
          value: s.gaugeScale,
          wrap: false,
          onChanged: (v) => _number(Number.gaugeScale, v),
        ),
      ],
      SwitchRow(
        tr.greenHits,
        hint: tr.greenHitsHint,
        value: s.greenHits,
        onChanged: (on) => _switch(Toggle.greenHits, on),
      ),
      NumberRow(
        tr.curveGap,
        hint: tr.curveGapHint,
        value: s.curveGap,
        min: 0,
        max: .5,
        step: .05,
        show: (v) => '${decimal(v, 2)} s',
        onChanged: (v) => _number(Number.curveGap, v),
      ),
      title(tr.whenListening),
      volume(tr.yourVoice, Number.playbackVoice, s.playbackVoice),
      volume(tr.music, Number.playbackMusic, s.playbackMusic),
      volume(tr.originalVoice, Number.playbackVocal, s.playbackVocal),
    ];
  }

  List<Widget> _recordings(SettingsView s) => [
    SwitchRow(
      tr.recordByDefault,
      hint: tr.recordByDefaultHint,
      value: s.record,
      onChanged: (on) => _switch(Toggle.record, on),
    ),
    NumberRow(
      tr.spaceLimit,
      hint: tr.spaceLimitHint(points(s.usedMb.round())),
      value: s.maxMb,
      min: 500,
      max: 20000,
      step: 500,
      show: (v) => '${points(v.round())} MB',
      onChanged: (v) => _number(Number.maxMb, v),
    ),
    ActionRow(
      tr.recordingsFolder,
      hint: s.recordingsFolder,
      action: tr.change,
      onPressed: () => _pick(
        Choice.recordingsFolder,
        tr.recordingsFolder,
        s.recordingsFolder,
      ),
    ),
    ActionRow(
      tr.exportFolder,
      hint: s.exportFolder,
      action: tr.change,
      onPressed: () =>
          _pick(Choice.exportFolder, tr.exportFolder, s.exportFolder),
    ),
  ];

  List<Widget> _songs(SettingsView s) => [
    for (final f in s.songFolders)
      ActionRow(
        tr.songFolder,
        hint: f,
        action: tr.remove,
        deletes: true,
        onPressed: () => _removeFolder(f),
      ),
    ActionRow(
      tr.addFolder,
      hint: tr.addFolderHint,
      action: tr.choose,
      onPressed: _addFolder,
    ),
    if (s.uvr case final uvr?)
      SettingRow(
        'Ultimate Vocal Remover',
        hint: uvr,
        child: Text(
          tr.installed,
          style: inter(13, weight: FontWeight.w600, color: Palco.good),
        ),
      )
    else
      SettingRow(
        'Ultimate Vocal Remover',
        hint: '${tr.notInstalled}. ${tr.uvrMissing}',
        hintColor: Palco.amber,
        onEnter: () => installUvr(context),
        child: const UvrButton(),
      ),
    if (s.uvr != null) _modelRow(),
    SwitchRow(
      tr.usdbAutoPrepare,
      hint: tr.usdbAutoPrepareHint,
      value: s.usdbAutoPrepare,
      onChanged: (on) => _switch(Toggle.usdbAutoPrepare, on),
    ),
    NumberRow(
      tr.youtubeParallel,
      hint: tr.youtubeParallelHint,
      value: s.youtubeParallel,
      min: 1,
      max: 10,
      step: 1,
      show: (v) => '${v.round()}',
      onChanged: (v) => _number(Number.youtubeParallel, v),
    ),
    _youtubeRow(s),
    if (s.youtubeCookies == 'file')
      ActionRow(
        tr.cookiesFile,
        hint: s.cookiesFile ?? tr.cookiesFileHint,
        action: tr.choose,
        onPressed: _pickCookies,
      ),
  ];

  /// Nomes próprios dos navegadores, pelo nome que o yt-dlp usa.
  static const _browserNames = {
    'firefox': 'Firefox',
    'chrome': 'Chrome',
    'edge': 'Edge',
    'brave': 'Brave',
    'opera': 'Opera',
    'vivaldi': 'Vivaldi',
    'chromium': 'Chromium',
  };

  /// A opção que a caixa mostra enquanto a confirmação ou a janela de arquivo estão abertas.
  ({String? value})? _cookiesShown;

  Widget _youtubeRow(SettingsView s) {
    final browsers = cookieBrowsers();
    final value = _cookiesShown?.value ?? s.youtubeCookies;
    // Os parecidos com o Chrome guardam os cookies cifrados para o próprio navegador.
    final blocked = value != null && value != 'file' && value != 'firefox';
    return ChoiceRow<String?>(
      tr.youtubeAccount,
      hint: blocked ? tr.youtubeChromiumHint : tr.youtubeAccountHint,
      hintColor: blocked ? Palco.amber : null,
      options: [
        (null, tr.youtubeAccountOff),
        for (final b in browsers) (b, _browserNames[b] ?? b),
        ('file', tr.youtubeAccountFile),
      ],
      value: value,
      wrap: false,
      onChanged: _setCookies,
    );
  }

  Future<void> _setCookies(String? v) async {
    final s = _s!;
    if (v == s.youtubeCookies) return;
    // A caixa já mostra a escolha enquanto pergunta; desistir volta à anterior.
    setState(() => _cookiesShown = (value: v));
    try {
      if (s.youtubeCookies == null && v != null) {
        final yes = await confirm(
          context,
          title: tr.youtubeWarnTitle,
          detail: tr.youtubeWarnText,
          yes: tr.useAccount,
        );
        if (!yes || !mounted) return;
      }
      if (v == 'file' && s.cookiesFile == null) {
        final path = await pickCookiesFile(title: tr.cookiesFile);
        if (path == null || !mounted) return;
        await setChoice(which: Choice.cookiesFile, value: path);
      }
      await _choice(Choice.youtubeCookies, v);
    } finally {
      if (mounted) setState(() => _cookiesShown = null);
    }
  }

  Future<void> _pickCookies() async {
    final path = await pickCookiesFile(
      title: tr.cookiesFile,
      from: _s!.cookiesFile,
    );
    if (path != null) await _choice(Choice.cookiesFile, path);
  }

  List<Widget> _look(SettingsView s) {
    final language = switch (s.language) {
      null => null,
      final l => languageOf(l),
    };
    return [
      ChoiceRow<String?>(
        tr.language,
        options: [(null, tr.systemLanguage), ...languages],
        value: language,
        onChanged: (v) async {
          await _choice(Choice.language, v);
          setLanguage(v);
        },
      ),
      SwitchRow(
        tr.fullScreen,
        hint: tr.fullScreenHint,
        value: s.fullScreen,
        onChanged: (on) async {
          await _do(setSwitch(which: Toggle.fullScreen, on_: on));
          await setFullScreen(on_: on);
        },
      ),
      SettingRow(
        tr.version,
        child: Text(s.version, style: inter(14, color: Palco.secondary)),
      ),
      ActionRow(
        tr.support,
        hint: tr.supportHint,
        action: 'Ko-fi',
        onPressed: () => openSite(which: Site.koFi),
      ),
    ];
  }
}

/// Volume do microfone agora, com a marca do mínimo para haver voz.
class _MicLevel extends StatefulWidget {
  const _MicLevel(this.level, {required this.gate, required this.error});

  /// Volume agora (dB). Uma função, porque o microfone pode ser reaberto entre dois quadros.
  final double Function() level;
  final double gate;
  final Object? error;

  @override
  State<_MicLevel> createState() => _MicLevelState();
}

class _MicLevelState extends State<_MicLevel> {
  static const _floor = -80.0;
  late final Timer _timer;
  double _db = -120;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      final db = widget.level();
      if (db != _db) setState(() => _db = db);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double at(double db) => ((db - _floor) / -_floor).clamp(0, 1);
    final error = widget.error;
    final heard = _db > widget.gate;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            error != null
                ? problemText(error).$1
                : (heard ? tr.micHeard : tr.micQuiet),
            style: inter(
              13,
              weight: FontWeight.w600,
              color: error != null
                  ? Palco.amber
                  : (heard ? Palco.good : Palco.secondary),
            ),
          ),
          SizedBox(
            height: 16,
            child: LayoutBuilder(
              builder: (_, box) => Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: Palco.veil(.06),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  Container(
                    height: 10,
                    width: box.maxWidth * at(_db),
                    decoration: BoxDecoration(
                      color: heard ? Palco.good : Palco.note,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  Positioned(
                    left: box.maxWidth * at(widget.gate) - 1,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 2, color: Palco.amber),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mede o atraso de ida e volta, com o fone encostado no microfone.
class CalibrationDialog extends StatefulWidget {
  const CalibrationDialog(this.mic, {super.key});

  final MicTest mic;

  /// Duração do teste (s).
  static const seconds = 13.6;

  @override
  State<CalibrationDialog> createState() => _CalibrationDialogState();
}

class _CalibrationDialogState extends State<CalibrationDialog> {
  Timer? _timer;
  double _done = 0;
  Calibration? _result;
  String? _failed;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final clock = Stopwatch()..start();
    setState(() {
      _result = null;
      _failed = null;
      _done = 0;
      _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
        final at = clock.elapsedMilliseconds / 1000 / CalibrationDialog.seconds;
        setState(() => _done = at.clamp(0, 1).toDouble());
      });
    });
    try {
      _result = await widget.mic.calibrate();
    } catch (e) {
      final (title, detail) = problemText(e);
      _failed = '$title. $detail';
    }
    if (!mounted) return;
    setState(() {
      _timer!.cancel();
      _timer = null;
    });
  }

  Future<void> _use() async {
    try {
      await useCalibration(ms: _result!.ms);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _failed = problemText(e).$1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final working = _timer != null;
    final r = _result;
    final good = r != null && r.steady;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(
          LogicalKeyboardKey.escape,
          includeRepeats: false,
        ): () {
          if (!working) Navigator.pop(context);
        },
      },
      child: PopScope(
        canPop: !working,
        child: AlertDialog(
          backgroundColor: Palco.surface,
          title: Text(tr.calibrate, style: sora(24, FontWeight.w800)),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                if (working) ...[
                  Text(tr.calibrating, style: inter(15)),
                  LinearProgressIndicator(
                    value: _done,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(5),
                    color: Palco.turquoise,
                    backgroundColor: Palco.veil(.06),
                  ),
                ] else if (r != null) ...[
                  Text(
                    '${r.ms.round()} ms',
                    style: sora(
                      44,
                      FontWeight.w800,
                      color: good ? Palco.good : Palco.amber,
                    ),
                  ),
                  Text(
                    good
                        ? tr.calibrated('${r.heard}', '${r.played}')
                        : tr.calibrationShaky('${r.heard}', '${r.played}'),
                    style: inter(15, color: Palco.secondary),
                  ),
                ] else
                  Text(
                    tr.calibrateSteps,
                    style: inter(15, color: Palco.secondary),
                  ),
                if (_failed != null)
                  Text(_failed!, style: inter(14, color: Palco.amber)),
              ],
            ),
          ),
          actions: working
              ? null
              : [
                  StageButton(
                    tr.cancel,
                    onPressed: () => Navigator.pop(context),
                  ),
                  StageButton(
                    r == null && _failed == null ? tr.start : tr.repeat,
                    primary: !good,
                    autofocus: !good,
                    onPressed: _start,
                  ),
                  if (good)
                    StageButton(
                      tr.useThis,
                      primary: true,
                      autofocus: true,
                      onPressed: _use,
                    ),
                ],
        ),
      ),
    );
  }
}
