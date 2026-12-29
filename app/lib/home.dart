import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'online.dart';
import 'rows.dart';
import 'screens/add_choice.dart';
import 'screens/add_songs.dart';
import 'screens/before.dart';
import 'screens/create.dart';
import 'screens/editor.dart';
import 'screens/evolution.dart';
import 'screens/usdb.dart' show queueNow;
import 'screens/library.dart';
import 'screens/playback.dart';
import 'screens/recordings.dart';
import 'screens/result.dart';
import 'screens/scores.dart';
import 'screens/settings.dart';
import 'screens/share.dart';
import 'screens/sing.dart';
import 'screens/singers.dart';
import 'screens/update.dart';
import 'screens/uvr_setup.dart';
import 'src/rust/api/create.dart';
import 'src/rust/api/library.dart';
import 'src/rust/api/online.dart'
    show UploadStatus, autoVoice, sharing, uploadStatus;
import 'src/rust/api/prepare.dart';
import 'src/rust/api/recordings.dart' show Playback;
import 'src/rust/api/app.dart';
import 'src/rust/api/settings.dart';
import 'src/rust/api/stage.dart';
import 'src/rust/api/update.dart';
import 'src/rust/api/usdb_queue.dart';
import 'texts.dart';
import 'theme.dart';
import 'widgets.dart';

enum Section {
  library(Icons.mic_rounded),
  recordings(Icons.album_outlined),
  scores(Icons.emoji_events_outlined),
  settings(Icons.settings_outlined);

  const Section(this.icon);

  final IconData icon;

  String get label => switch (this) {
    // No menu, o que se faz ali; dentro da tela o título continua "Músicas" (pedido do dono, 0.31.0).
    library => tr.sectionSing,
    recordings => tr.sectionRecordings,
    scores => tr.sectionScores,
    settings => tr.sectionSettings,
  };
}

/// As telas de Adicionar músicas, dentro de Cantar (pedido do dono, 0.35.1).
enum _Adding { choose, ready, create }

/// Uma música aberta para cantar.
class OpenSong {
  OpenSong(this.card);

  final SongCard card;

  /// Escolhido por último, logo antes de cantar: só existe depois de "Quem vai cantar?".
  late Singer singer;

  /// Na tela "Quem vai cantar?", com a música e o tom já prontos.
  bool choosing = false;
  Stage? stage;
  SongView? view;
  Object? error;

  /// Escolhas da tela "Antes de cantar", mantidas em "Cantar de novo".
  bool record = false;
  double music = 1;
  double vocal = 0;

  /// Retorno da voz na caixa: o que está valendo agora (null = ainda o da música aberta).
  bool? monitor;
  double monitorDb = 0;

  /// Tom escolhido e tom em que a música está carregada (semitons).
  int tone = 0;
  int loadedTone = 0;

  /// Andamento escolhido e andamento em que a música está carregada (% do original).
  int speed = 100;
  int loadedSpeed = 100;
  bool preparing = false;

  bool singing = false;
  Outcome? outcome;
  bool saved = false;

  /// A sessão guardada e o pé em que ela está no ranking online.
  int? session;
  UploadStatus upload = UploadStatus.notEligible;

  /// A nota igual ou maior que a pessoa já tem no placar mundial nesta música: esta não entraria.
  int? better;

  /// O `.txt` a oferecer junto com a nota (`txtToOffer`), pedido assim que o resultado aparece.
  Future<String?>? offer;

  /// "Salvar e enviar" vai sem perguntar nada da voz.
  bool noAsk = false;
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Section _section = Section.library;

  /// Quem cantou por último: já vem escolhido na próxima música.
  Singer? _singer;
  OpenSong? _open;

  /// Gravação aberta: a deste PC (o `.json` dela) ou a sessão de outra pessoa.
  Future<Playback> Function()? _playing;
  bool _playingShared = false;

  /// Uma música criada aqui, aberta no editor de notas.
  ({String? dir, String? txt, String title})? _editing;

  /// Em Adicionar músicas; `null` = na lista de Cantar.
  _Adding? _adding;

  /// A evolução das notas de uma música, por cima do Placar ou do resultado.
  Evolution? _evolution;
  bool _hearing = false;
  final _focus = FocusScopeNode();
  late final AppLifecycleListener _lifecycle;
  late final Timer _watch;
  BigInt _devicesSeen = BigInt.zero;
  Devices? _devices;
  bool _fullScreen = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      // De volta do navegador: os links da troca de email podem ter sido clicados.
      onResume: () => unawaited(Online.instance.refreshEmails()),
      onExitRequested: () async {
        final analysing = creating();
        if (analysing || (prepStatus()?.running ?? false)) {
          // Com o instalador da versão nova à vista não há o que perguntar: a fila continua na próxima abertura.
          final close =
              _leaving ||
              await confirm(
                context,
                title: tr.prepRunningExit,
                detail: analysing ? tr.crExitDo : tr.prepRunningExitDo,
                yes: tr.closeAnyway,
              );
          if (!close) return AppExitResponse.cancel;
          stopPreparing();
          stopAllCreating();
        }
        await EditorScreen.flush();
        await _leaveResult();
        // Fechar no meio perderia a gravação que ainda está sendo comprimida.
        await _saved;
        return AppExitResponse.exit;
      },
    );
    texts.addListener(_rebuild);
    HardwareKeyboard.instance.addHandler(_anywhere);
    _devicesSeen = devicesRevision();
    _watch = Timer.periodic(const Duration(seconds: 1), (_) {
      _checkDevices();
      _checkPreparing();
      _checkUvr();
      _checkUpdate();
      if (_scanning && ++_scanTick % 3 == 0) {
        usdbQueueScan(english: _english, take: true).ignore();
      }
    });
    _start();
  }

  @override
  void dispose() {
    texts.removeListener(_rebuild);
    HardwareKeyboard.instance.removeHandler(_anywhere);
    _watch.cancel();
    _lifecycle.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _tell(String text) => tell(context, text);

  /// Pasta de entrada "To download" em todo idioma que não é o português, como no 1.x.
  bool get _english => tr.localeName != 'pt';

  /// `.txt` postos à mão na pasta de entrada entram na fila sozinhos (com "Preparar músicas novas
  /// automaticamente"), depois da pergunta de quando o programa abre.
  bool _scanning = false;
  int _scanTick = 0;

  /// Ao abrir: muitos `.txt` esperando (mais de 5, como `ASK_ABOVE` no Rust) é pesado; pergunta uma vez.
  Future<void> _firstScan() async {
    try {
      final waiting = await usdbQueueNewCount(english: _english);
      var take = true;
      if (waiting > 5 && mounted) {
        take = await confirm(
          context,
          title: tr.autoManyTitle('$waiting'),
          detail: tr.autoManyText,
          yes: tr.autoManyYes,
        );
      }
      await usdbQueueScan(english: _english, take: take);
    } catch (_) {
      // Sem a pasta de músicas: a tela de adicionar músicas explica.
    }
    _scanning = true;
  }

  void _rebuild() => setState(() {});

  Future<void> _start() async {
    unawaited(_lookForUpdate());
    var remind = false;
    try {
      _devices = await devices();
      final start = await startup();
      _fullScreen = start.fullScreen;
      remind = start.uvrReminder;
      // O que ficou na fila do USDB da última vez continua sozinho.
      await usdbQueueResume(english: _english);
    } catch (_) {
      // Sem áudio ou sem dados: a tela que precisar deles explica.
    }
    await _firstScan();
    if (remind && mounted) await _uvrReminder();
    _started = true;
  }

  /// Os avisos de quando o programa abre já passaram.
  bool _started = false;

  /// A versão nova que o GitHub tem, e o andamento do download dela.
  NewVersion? _new;
  UvrSetupStatus? _update;
  bool _leaving = false;

  /// Sem internet não há aviso nenhum.
  Future<void> _lookForUpdate() async {
    try {
      final found = await checkUpdate();
      if (mounted) setState(() => _new = found);
    } catch (_) {}
  }

  /// Avisa uma vez por versão, só com a tela livre; depois fica a linha na barra lateral.
  void _checkUpdate() {
    final found = _new;
    if (!mounted || found == null) return;
    setState(() => _update = updateStatus());
    if (_update?.state == UvrSetupState.installing) {
      // O instalador está à vista e precisa trocar os arquivos deste programa.
      if (_leaving) return;
      _leaving = true;
      unawaited(closeProgram());
      return;
    }
    _leaving = false;
    final free =
        _started &&
        _open == null &&
        _playing == null &&
        _editing == null &&
        !_hearing &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    if (found.told || !free) return;
    _new = NewVersion(version: found.version, sizeMb: found.sizeMb, told: true);
    updateTold(version: found.version).ignore();
    unawaited(_offerUpdate());
  }

  Future<void> _offerUpdate() async {
    final open = _open;
    final found = _new;
    if (found == null || open != null && (open.singing || open.preparing)) {
      return;
    }
    await showUpdate(
      context,
      found,
      waitFor: _busyWith,
      beforeOpening: () async {
        await _leaveResult();
        await _saved;
      },
    );
  }

  /// O que não pode ser cortado pelo instalador da versão nova; `null` = nada.
  String? _busyWith() {
    if (prepStatus()?.running ?? false) return tr.updateWaitSongs;
    if (creating()) return tr.updateWaitCreate;
    return switch (uvrSetupStatus()?.state) {
      null || UvrSetupState.done || UvrSetupState.failed => null,
      _ => tr.updateWaitUvr,
    };
  }

  /// O instalador não conseguiu instalar o UVR: lembra uma vez a cada abertura, até ele aparecer.
  Future<void> _uvrReminder() async {
    var install = false;
    final forget = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Palco.surface,
        title: Text(tr.uvrReminderTitle, style: sora(22, FontWeight.w700)),
        content: SizedBox(
          width: 460,
          child: Text(
            tr.uvrReminderWhat,
            style: inter(15, color: Palco.secondary),
          ),
        ),
        actions: [
          StageButton(
            tr.dontRemind,
            onPressed: () => Navigator.pop(context, true),
          ),
          StageButton(
            tr.continueAction,
            onPressed: () => Navigator.pop(context, false),
          ),
          StageButton(
            tr.uvrInstall,
            primary: true,
            autofocus: true,
            icon: Icons.download_rounded,
            onPressed: () {
              install = true;
              Navigator.pop(context, false);
            },
          ),
        ],
      ),
    );
    if (install && mounted) await installUvr(context);
    if (forget ?? false) {
      try {
        await forgetUvrReminder();
      } catch (e) {
        if (mounted) _tell(problemText(e).$1);
      }
    }
  }

  /// F11 vale em qualquer tela, inclusive cantando.
  bool _anywhere(KeyEvent e) {
    if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.f11) {
      return false;
    }
    _fullScreen = !_fullScreen;
    unawaited(setFullScreen(on_: _fullScreen));
    unawaited(
      setSwitch(which: Toggle.fullScreen, on_: _fullScreen).catchError((_) {}),
    );
    return true;
  }

  /// O instalador do UVR, mostrado na barra lateral.
  UvrSetupStatus? _uvr;

  /// Abre o instalador do UVR quando ele chega e conta como terminou. Cantando, tudo espera.
  void _checkUvr() {
    final open = _open;
    if (!mounted || open != null && (open.singing || open.preparing)) return;
    final before = _uvr?.state;
    final now = uvrSetupStatus();
    if (now == null && _uvr == null) return;
    if (now?.state == UvrSetupState.ready) openUvrSetup();
    setState(() => _uvr = now);
    if (now == null || now.state == before) return;
    if (now.state == UvrSetupState.done) {
      uvrInstalled.value++;
      if (!uvrDialogOpen) _tell(tr.uvrDone);
      // A música aberta passa a aceitar outro tom.
      if (open != null && open.outcome == null) unawaited(_load(open));
    } else if (now.state == UvrSetupState.failed && !uvrDialogOpen) {
      final (title, detail) = problemText(now.error!);
      _tell('$title. $detail');
    }
  }

  bool _preparing = false;

  /// A fila do USDB (baixar e preparar), mostrada na barra lateral.
  UsdbQueue? _usdb;

  /// Músicas do USDB já avisadas como prontas.
  final _readyTold = <int>{};

  /// Avisa quando o preparo de músicas termina, em qualquer tela menos a de canto.
  void _checkPreparing() {
    _checkCreating();
    final status = prepStatus();
    final running = status?.running ?? false;
    final usdb = usdbQueue();
    final singing = _open?.singing ?? false;
    for (final i in usdb.items) {
      if (i.state != UsdbItemState.ready || !_readyTold.add(i.id)) continue;
      if (mounted && !singing) _tell(tr.usdbSingReadyTell(i.title));
    }
    if (mounted && (usdb.items.isNotEmpty || _usdb != null)) {
      setState(() => _usdb = usdb.items.isEmpty ? null : usdb);
    }
    if (_preparing && !running) songsChanged.value++;
    if (_preparing && !running && status != null && status.failure == null) {
      final open = _open;
      if (mounted && !(open?.singing ?? false)) {
        int count(PrepState s) => status.rows.where((r) => r.state == s).length;
        _tell(
          tr.prepFinished(
            '${count(PrepState.done)}',
            '${count(PrepState.failed)}',
          ),
        );
      }
    }
    _preparing = running;
  }

  /// O que a análise das músicas criadas está fazendo, mostrado na barra lateral.
  List<CreateRow> _creating = const [];

  /// Uma análise que terminou põe a música em Cantar ou pede para conferir a letra.
  void _checkCreating() {
    final now = createStatus();
    if (now.isEmpty && _creating.isEmpty) return;
    final here = {for (final r in now) r.dir: r.step};
    final ended = [
      for (final r in _creating)
        if (r.step != null && here[r.dir] == null) r.dir,
    ];
    if (!mounted) return;
    setState(() => _creating = now);
    if (ended.isEmpty) return;
    songsChanged.value++;
    final open = _open;
    if (open != null && open.singing || _adding == _Adding.create) return;
    _tell(tr.crEnded('${ended.length}'));
  }

  /// Uma música criada, aberta para cantar.
  Future<void> _singCreated(String txt) async {
    try {
      final songs = (await listSongs()).songs;
      final card = songs.where((s) => s.txt == txt).firstOrNull;
      if (card != null && mounted) await _pick(card);
    } catch (e) {
      if (mounted) _tell(problemText(e).$1);
    }
  }

  /// Avisa o que foi ligado ou desligado. Cantando, a tela de canto cuida disso.
  Future<void> _checkDevices() async {
    final now = devicesRevision();
    if (now == _devicesSeen) return;
    setState(() => _devicesSeen = now);
    final Devices after;
    try {
      after = await devices();
    } catch (_) {
      return;
    }
    final before = _devices;
    _devices = after;
    final open = _open;
    if (!mounted || (open?.singing ?? false)) return;
    if (before != null) {
      // O mesmo aparelho costuma ter microfone e saída.
      final had = {...before.microphones, ...before.outputs};
      final has = {...after.microphones, ...after.outputs};
      final news = [
        for (final d in has.difference(had)) tr.deviceOn(d),
        for (final d in had.difference(has)) tr.deviceGone(d),
      ];
      if (news.isNotEmpty) _tell(news.join('\n'));
    }
    if (open == null || open.outcome != null || open.preparing) return;
    final lost = open.stage?.frame(before: 0, after: 0).lost ?? false;
    if (lost || open.error != null || (open.view?.fallback ?? false)) {
      await _load(open);
    }
  }

  Future<void> _go(Section section) async {
    if (_open case final open? when open.singing || open.preparing) return;
    await _leaveResult();
    _closeSong();
    setState(() {
      _section = section;
      _adding = null;
      _playing = null;
      _evolution = null;
    });
  }

  void _add(_Adding page) => setState(() => _adding = page);

  void _edit(String dir, String artist, String title) {
    // Sendo refeita agora: as correções seriam em notas que vão mudar.
    if (createStatus().any((r) => r.dir == dir && r.step != null)) {
      _tell(tr.errSongBusy);
      return;
    }
    setState(() => _editing = (dir: dir, txt: null, title: '$artist - $title'));
  }

  /// O andamento na barra lateral leva à música que está sendo criada.
  Future<void> _seeCreating(String dir) async {
    CreateScreen.open(dir);
    await _go(Section.library);
    if (mounted && _open == null) _add(_Adding.create);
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

  /// Termina quando a última sessão estiver guardada.
  Future<void> _saved = Future.value();

  /// [auto]: com o envio automático ligado, a nota já entra na fila. `false` = falhou, e o motivo já foi mostrado.
  Future<bool> _save(
    OpenSong open, {
    required bool ranked,
    bool auto = true,
  }) async {
    if (open.saved) return true;
    final outcome = open.outcome;
    open.saved = true;
    try {
      final job = open.stage!.save(ranked: ranked, auto: auto);
      _saved = job.then((_) {}, onError: (_) {});
      // Comprimir a gravação leva alguns segundos; o resultado volta já com tudo no lugar.
      final saved = await whileSaving(context, tr.saving, job);
      // Já está cantando de novo: o que chegou é da sessão anterior.
      if (!identical(open.outcome, outcome)) return true;
      open
        ..session = saved.session
        ..upload = saved.upload;
      if (saved.removed > 0 && mounted) {
        _tell(tr.removedOld('${saved.removed}'));
      }
      // Envio automático ligado: a nota entrou na fila; tenta enviar já.
      if (saved.upload == UploadStatus.pending) unawaited(_refreshUpload(open));
    } catch (e) {
      final (title, detail) = problemText(e);
      if (mounted) _tell('$title. $detail');
      return false;
    } finally {
      if (mounted) setState(() {});
    }
    unawaited(_checkBetter(open));
    return true;
  }

  /// "Só salvar": guarda e volta às músicas. Com [section], vai para lá.
  Future<void> _justSave(
    OpenSong open, {
    bool ranked = true,
    Section section = Section.library,
  }) async {
    if (open.saved || !await _save(open, ranked: ranked, auto: false)) return;
    if (!mounted || _open != open || open.singing) return;
    _tell(open.outcome!.recorded ? tr.savedBoth : tr.savedScore);
    await _go(section);
  }

  bool _asking = false;

  /// "Salvar e enviar ao placar mundial": pergunta (se falta perguntar), guarda, volta às músicas e manda enquanto isso.
  Future<void> _saveAndSend(OpenSong open) async {
    final target = open.outcome?.target;
    if (target == null || open.saved || _asking) return;
    _asking = true;
    final Object plan;
    try {
      plan = await askShare(context, target, atResult: true, offer: open.offer);
    } catch (e) {
      if (mounted) _tell(problemText(e).$1);
      return;
    } finally {
      _asking = false;
    }
    if (!mounted || _open != open || open.saved) return;
    if (plan == Declined.onlySave) return _justSave(open);
    if (plan is! SendPlan) return;
    if (!await _save(open, ranked: true, auto: false)) return;
    final id = open.session;
    if (!mounted || _open != open) return;
    if (id == null || open.upload != UploadStatus.ready) {
      return _tell(uploadText(open.upload));
    }
    await _go(Section.library);
    if (mounted) await sendPlan(context, id, plan);
  }

  /// Quando o resultado aparece: a nota entraria no placar mundial? Vai perguntar algo?
  Future<void> _prepareToSend(OpenSong open) async {
    final outcome = open.outcome;
    final target = outcome?.target;
    if (target == null || outcome!.upload != UploadStatus.ready) return;
    open.offer = txtToOffer(target);
    bool here() => mounted && _open == open && open.outcome == outcome;
    try {
      final (known, always) = await (
        sharing(account: target.account),
        autoVoice(),
      ).wait;
      if (here()) setState(() => open.noAsk = known.voice || always);
    } catch (_) {}
    final better = await Online.instance.betterThan([target]);
    if (here() && !open.saved) {
      setState(() => open.better = better[target.session]);
    }
  }

  /// O botão de enviar fica cinza se a pessoa já tem nota igual ou maior no placar mundial.
  Future<void> _checkBetter(OpenSong open) async {
    final id = open.session;
    if (id == null || open.upload != UploadStatus.ready) return;
    final better = (await Online.instance.better([id]))[id];
    // Pode ter começado a cantar de novo enquanto o servidor respondia.
    if (mounted && open.session == id) setState(() => open.better = better);
  }

  Future<void> _refreshUpload(OpenSong open) async {
    await Online.instance.flush();
    final id = open.session;
    if (id == null) return;
    try {
      final status = await uploadStatus(session: id);
      if (mounted) setState(() => open.upload = status);
      await _checkBetter(open);
    } catch (_) {}
  }

  bool _sendingOnline = false;

  /// "Enviar ao placar mundial" no resultado. Deu certo (ou ficou na fila, sem internet): volta à Biblioteca (pedido
  /// do dono). Senão fica no resultado, com o motivo.
  Future<void> _sendOnline(OpenSong open) async {
    final id = open.session;
    if (id == null || _sendingOnline) return;
    _sendingOnline = true;
    final after = await sendOnline(
      context,
      id,
      open.upload,
      better: open.better,
    );
    _sendingOnline = false;
    final here = mounted && _open == open && !open.singing;
    if (after == UploadStatus.sent || after == UploadStatus.pending) {
      if (here) await _go(Section.library);
      return;
    }
    try {
      final status = await uploadStatus(session: id);
      if (mounted) setState(() => open.upload = status);
      await _checkBetter(open);
    } catch (_) {}
  }

  /// Ouve uma gravação deste PC; se falta a música, tenta trazê-la de volta antes.
  Future<void> _play(String json) async {
    if (_hearing) return;
    _hearing = true;
    final open = await openRecording(context, json, english: _english);
    _hearing = false;
    // Da evolução aberta no resultado também se ouve: a música fica em pausa por trás.
    if (open == null || !mounted || (_open != null && _evolution == null)) {
      return;
    }
    setState(() {
      _playing = open;
      _playingShared = false;
    });
  }

  /// Ouve a sessão de alguém do placar mundial.
  Future<void> _hear(int score) async {
    if (_hearing) return;
    _hearing = true;
    final open = await hearShared(context, score, english: _english);
    _hearing = false;
    if (open == null || !mounted || _open != null) return;
    setState(() {
      _playing = open;
      _playingShared = true;
    });
  }

  Future<void> _pick(SongCard card) async {
    _closeSong();
    final open = OpenSong(card);
    setState(() {
      _open = open;
      _section = Section.library;
      _adding = null;
    });
    await _load(open);
  }

  Future<void> _load(OpenSong open) async {
    final old = open.stage;
    final first = open.view == null;
    setState(() {
      open
        ..error = null
        ..stage = null
        ..view = null;
    });
    if (old != null) {
      await old.close();
      old.dispose();
    }
    try {
      // O tom lembrado é o de quem cantou por último; quem vai cantar é escolhido depois (`setSinger`).
      final singer = _singer?.id ?? (await singers()).last;
      final stage = await Stage.open(txt: open.card.txt, singer: singer);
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
          ..loadedTone = 0
          ..loadedSpeed = view.speed;
        // Reabrir por causa de um dispositivo mantém as escolhas.
        if (first) {
          open
            ..record = view.record
            ..music = view.musicVolume
            ..vocal = view.vocalVolume
            ..tone = view.canChangeTone ? view.tone : 0;
        }
      });
    } catch (e) {
      if (mounted && _open == open) setState(() => open.error = e);
    }
  }

  /// "Continuar" em Antes de cantar: prepara o tom e pergunta quem canta, para nada demorar depois da escolha.
  Future<void> _choose() async {
    final open = _open!;
    if (!await _prepareTone(open) || !mounted || _open != open) return;
    setState(() => open.choosing = true);
  }

  /// A última coisa antes do canto.
  Future<void> _singAs(Singer singer) async {
    final open = _open!;
    final stage = open.stage;
    if (stage == null || !open.choosing) return;
    try {
      await stage.setSinger(singer: singer.id);
    } catch (e) {
      if (mounted) _tell(problemText(e).$1);
      return;
    }
    // Um aparelho caiu enquanto isso: a música está reabrindo, e a escolha volta a aparecer depois.
    if (!mounted || _open != open || open.stage != stage || !open.choosing) {
      return;
    }
    _singer = open.singer = singer;
    open.choosing = false;
    await _singNow();
  }

  /// Deixa a música no tom e no andamento escolhidos; falso = não deu, foi cancelado ou ela ainda não abriu.
  Future<bool> _prepareTone(OpenSong open) async {
    if (open.preparing || open.view == null) return false;
    bool changed() =>
        open.tone != open.loadedTone || open.speed != open.loadedSpeed;
    if (changed()) {
      setState(() => open.preparing = true);
      try {
        await open.stage!.setTone(tone: open.tone, speed: open.speed);
        final view = await open.stage!.view();
        open
          ..view = view
          ..loadedTone = open.tone
          ..loadedSpeed = open.speed;
      } catch (e) {
        final (title, detail) = problemText(e);
        if (mounted) _tell('$title. $detail');
      }
      if (!mounted) return false;
      setState(() => open.preparing = false);
      if (changed()) return false;
    }
    return true;
  }

  Future<void> _singNow() async {
    final open = _open!;
    if (!await _prepareTone(open) || !mounted) return;
    open.stage!.setVolumes(music: open.music, vocal: open.vocal);
    open.stage!.sing(record: open.record);
    setState(() {
      open
        ..singing = true
        ..outcome = null
        ..saved = false
        ..session = null
        ..upload = UploadStatus.notEligible
        ..better = null
        ..offer = null
        ..noAsk = false;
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
          unawaited(_prepareToSend(open));
        } catch (e) {
          if (mounted) _tell(problemText(e).$1);
        }
      case SingEnd.save:
        // Incompleta: fica no histórico, mas nunca vale recorde.
        final jumps = open.stage!.frame(before: 0, after: 0).jumps;
        await _save(open, ranked: jumps == 0);
        if (mounted) _tell(tr.sessionSaved);
      case SingEnd.discard:
        await open.stage!.discard();
    }
    if (!mounted) return;
    setState(() => open.singing = false);
    if (end != SingEnd.result) await _go(Section.library);
  }

  /// A evolução a partir do resultado. Antes de salvar, a sessão que acabou de terminar aparece junto.
  void _evolveResult(OpenSong open, Outcome outcome) => setState(() {
    _evolution = Evolution(
      open.card,
      singer: open.singer.id,
      session: open.saved ? open.session : unsaved,
      now: open.saved ? null : pointOf(outcome, open.singer),
    );
  });

  Widget _page() {
    if (_playing case final open?) {
      return PlaybackScreen(
        open: open,
        shared: _playingShared,
        onBack: () => setState(() => _playing = null),
      );
    }
    if (_evolution case final evolution?) {
      return EvolutionScreen(
        key: ObjectKey(evolution),
        of: evolution,
        onOpen: _play,
        onBack: () => setState(() => _evolution = null),
      );
    }
    final open = _open;
    if (open != null) {
      if (open.outcome case final outcome?) {
        return ResultScreen(
          open: open,
          outcome: outcome,
          onSave: (ranked) => _justSave(open, ranked: ranked),
          onSaveAndSend: () => _saveAndSend(open),
          onSendOnline: () => _sendOnline(open),
          onSettings: () {
            SettingsScreen.startAtOnline();
            _justSave(open, section: Section.settings);
          },
          onDiscard: () async {
            open.saved = true;
            await open.stage!.discard();
            await _go(Section.library);
          },
          onAgain: () async {
            await _leaveResult();
            await _singNow();
          },
          onLibrary: () => _go(Section.library),
          // O convidado pode ser qualquer pessoa: não tem evolução.
          onEvolution: outcome.guest
              ? null
              : () => _evolveResult(open, outcome),
        );
      }
      // Reabrindo por causa de um aparelho, ou com o tom a refazer: quem mostra isso é a tela de antes.
      final ready =
          open.view != null &&
          open.tone == open.loadedTone &&
          open.speed == open.loadedSpeed;
      if (open.choosing && ready) {
        return SingersScreen(
          current: _singer,
          open: open,
          onPick: _singAs,
          onBack: () => setState(() => open.choosing = false),
        );
      }
      return BeforeScreen(
        open: open,
        onSing: _choose,
        onRetry: () => _load(open),
        onBack: () => _go(Section.library),
      );
    }
    void home() => _go(Section.library);
    if (_editing case final song?) {
      return EditorScreen(
        key: ValueKey(song.dir ?? song.txt),
        dir: song.dir,
        txt: song.txt,
        title: song.title,
        onBack: () => setState(() => _editing = null),
      );
    }
    return switch (_section) {
      // Cantar começa pela música: não há uma seção à parte para isso (pedido do dono, 0.27.1).
      Section.library => switch (_adding) {
        null => LibraryScreen(
          onPick: _pick,
          onAdd: () => _add(_Adding.choose),
          onEdit: (s) => s.created != null
              ? _edit(s.created!, s.artist, s.title)
              : setState(
                  () => _editing = (
                    dir: null,
                    txt: s.txt,
                    title: '${s.artist} - ${s.title}',
                  ),
                ),
        ),
        _Adding.choose => AddChoiceScreen(
          onReady: () => _add(_Adding.ready),
          onCreate: () => _add(_Adding.create),
          onBack: home,
        ),
        _Adding.ready => AddSongsScreen(onBack: () => _add(_Adding.choose)),
        _Adding.create => CreateScreen(
          english: _english,
          onEdit: (s) => _edit(s.dir, s.artist, s.title),
          onSing: _singCreated,
          onBack: () => _add(_Adding.choose),
        ),
      },
      Section.recordings => RecordingsScreen(
        singer: _singer?.name,
        onOpen: _play,
        onBack: home,
      ),
      Section.scores => ScoresScreen(
        onOpen: _play,
        onHear: _hear,
        onEvolution: (card) =>
            setState(() => _evolution = Evolution(card, singer: _singer?.id)),
        onBack: home,
      ),
      Section.settings => SettingsScreen(
        onBack: home,
        devicesChanged: _devicesSeen,
        onSingerRemoved: (id) {
          if (_singer?.id == id) setState(() => _singer = null);
        },
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    if (open != null && open.singing) {
      return SingScreen(open: open, onEnd: _finished);
    }
    if (_playing != null || _editing != null) return _page();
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
                current: open != null ? Section.library : _section,
                singer: _singer,
                onGo: _go,
                onCreating: _seeCreating,
                usdb: _usdb,
                creating: _creating,
                uvr: _uvr,
                update: switch (_new) {
                  final found? => (found.version, updateLine(_update)),
                  null => null,
                },
                onUpdate: _offerUpdate,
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
    required this.onCreating,
    this.usdb,
    this.creating = const [],
    this.uvr,
    this.update,
    this.onUpdate,
  });

  final Section current;
  final Singer? singer;
  final void Function(Section) onGo;
  final void Function(String dir) onCreating;
  final UsdbQueue? usdb;
  final List<CreateRow> creating;
  final UvrSetupStatus? uvr;

  /// A versão nova e o pé em que ela está.
  final (String, String)? update;
  final VoidCallback? onUpdate;

  /// Uma linha sobre a fila do USDB enquanto ela tem o que fazer; `null` = nada a mostrar.
  String? _usdbLine() {
    final q = usdb;
    if (q == null) return null;
    final left = q.items.where(
      (i) => switch (i.state) {
        UsdbItemState.waiting ||
        UsdbItemState.downloading ||
        UsdbItemState.waitingPrep ||
        UsdbItemState.preparing => true,
        _ => false,
      },
    );
    if (left.isEmpty) return null;
    if (q.paused || q.blocked != null) return tr.usdbQueuePaused;
    final what = queueNow(q, prepStatus());
    final more = left.length - (what == null ? 0 : 1);
    return [?what, if (more > 0) tr.usdbQueueMore('$more')].join('\n');
  }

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
        // Com vários avisos juntos, eles rolam: usuário, fechar e versão ficam sempre à vista.
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  if (update case (final version, final line))
                    InkWell(
                      canRequestFocus: false,
                      onTap: onUpdate,
                      child: _progress(tr.updateLine(version), line),
                    ),
                  if (uvrSetupLine(uvr) case final line?)
                    InkWell(
                      canRequestFocus: false,
                      // Com a janela do UVR aberta, o clique a traz para a frente.
                      onTap: () {
                        if (uvr?.state == UvrSetupState.installing &&
                            showUvrSetup()) {
                          return;
                        }
                        installUvr(context);
                      },
                      child: _progress(
                        tr.uvrLine,
                        uvr?.state == UvrSetupState.installing
                            ? '$line ${tr.uvrInstallingShow}'
                            : line,
                      ),
                    ),
                  if (creating.where((r) => r.step != null).firstOrNull
                      case final row?)
                    InkWell(
                      canRequestFocus: false,
                      onTap: () => onCreating(row.dir),
                      child: _progress(tr.sectionCreate, createRowText(row)),
                    ),
                  if (_usdbLine() case final line?)
                    _progress(tr.usdbQueueTitle, line),
                ],
              ),
            ),
          ),
        ),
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
                Text(
                  tr.currentSinger,
                  style: inter(12, color: Palco.secondary),
                ),
                Text(
                  singer!.name,
                  style: inter(14, weight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        // Em tela cheia não há o X da janela.
        _row(
          icon: Icons.power_settings_new_rounded,
          label: tr.closeProgram,
          onTap: () => unawaited(closeProgram()),
        ),
        // Versão sempre à vista, para saber o que está instalado; ao lado, o Ko-fi, só o ícone (pedido do dono).
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
          child: Row(
            spacing: 8,
            children: [
              Text(
                'v${coreVersion()}',
                style: inter(12, color: Palco.secondary),
              ),
              Tooltip(
                message: tr.support,
                child: InkWell(
                  key: const ValueKey('ko-fi'),
                  // Fora da navegação pelo teclado: discreto, só para o mouse.
                  canRequestFocus: false,
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => openSite(which: Site.koFi),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.coffee_rounded,
                      size: 15,
                      color: Palco.secondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _progress(String title, String line) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: Palco.veil(.03),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(title, style: inter(12, color: Palco.secondary)),
        Text(
          line,
          style: inter(13, color: Palco.turquoise),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );

  Widget _item(Section section, String keys) => _row(
    icon: section.icon,
    label: section.label,
    keys: keys,
    on: section == current,
    onTap: () => onGo(section),
  );

  Widget _row({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    String? keys,
    bool on = false,
  }) {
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
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            spacing: 10,
            children: [
              Icon(icon, size: 20, color: on ? Palco.coral : Palco.secondary),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: inter(
                    14,
                    weight: on ? FontWeight.w600 : FontWeight.w500,
                    color: on ? Palco.text : Palco.secondary,
                  ),
                ),
              ),
              if (keys != null) Text(keys, style: inter(12, color: Palco.dim)),
            ],
          ),
        ),
      ),
    );
  }
}
