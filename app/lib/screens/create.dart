import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api/create.dart';
import '../src/rust/api/prepare.dart' show inbox;
import '../src/rust/api/recordings.dart' show revealFile;
import '../src/rust/api/settings.dart' show pickAudioFile;
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'add_songs.dart' show confirmPrepare, prepLeft, prepStepText;
import 'create_song.dart';
import 'criteria.dart';
import 'uvr_setup.dart';

/// O que está sendo feito numa música, com porcentagem e tempo restante.
String createRowText(CreateRow r) {
  final step = switch (r.step) {
    null => problemText(r.error!).$1,
    CreateStep.queued => tr.crQueued,
    CreateStep.preparing => prepStepText(r.prep!),
    CreateStep.alignerModel || CreateStep.orderModel => tr.crModel,
    CreateStep.opening => tr.crOpening,
    CreateStep.language => tr.crLanguage,
    CreateStep.listening => tr.crListening,
    CreateStep.aligning => tr.crAligning,
    CreateStep.pitch => tr.crPitch,
    CreateStep.notes => tr.crNotes,
  };
  return [
    step,
    if (r.done case final d?) percent(d),
    if (r.secondsLeft case final l?) prepLeft(l),
  ].join(' · ');
}

/// 1,26 GB ou 337 MB
String bytesText(BigInt bytes) {
  final mb = bytes.toDouble() / 1e6;
  return mb >= 1000 ? '${decimal(mb / 1000, 2)} GB' : '${mb.round()} MB';
}

/// Criar músicas a partir do áudio e da letra: a lista das que foram feitas aqui.
class CreateScreen extends StatefulWidget {
  const CreateScreen({
    super.key,
    required this.english,
    required this.onEdit,
    required this.onSing,
    required this.onBack,
  });

  /// Nome da pasta de entrada, como em Adicionar músicas.
  final bool english;
  final void Function(CreateSong) onEdit;

  /// Abre o `.txt` em Cantar.
  final void Function(String txt) onSing;
  final VoidCallback onBack;

  /// A última música aberta, para voltar a ela depois do editor.
  static String? _last;
  static void forget() => _last = null;

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

enum _Page { list, form, criteria, old }

class _CreateScreenState extends State<CreateScreen> {
  _Page _page = _Page.list;
  CreateHome? _home;
  Object? _error;
  List<CreateRow> _rows = const [];
  late final Timer _watch;

  @override
  void initState() {
    super.initState();
    _load();
    _watch = Timer.periodic(const Duration(milliseconds: 250), (_) => _look());
    uvrInstalled.addListener(_load);
  }

  @override
  void dispose() {
    _watch.cancel();
    uvrInstalled.removeListener(_load);
    super.dispose();
  }

  void _look() {
    final before = {for (final r in _rows) r.dir: r.step};
    final now = createStatus();
    if (now.isEmpty && before.isEmpty) return;
    setState(() => _rows = now);
    final here = {for (final r in now) r.dir: r.step};
    // Alguma terminou ou falhou.
    final ended = before.entries.any(
      (b) => b.value != null && here[b.key] == null,
    );
    if (ended) _load();
  }

  Future<void> _load() async {
    try {
      final home = await createHome();
      if (mounted) {
        setState(() {
          _home = home;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _show(_Page page) {
    setState(() => _page = page);
    _load();
  }

  void _open(String? dir) {
    setState(() {
      CreateScreen._last = dir;
      _page = _Page.list;
    });
    _load();
  }

  Future<void> _redo() async {
    try {
      final count = await redoOutdated();
      if (mounted) tell(context, tr.crRedoing('$count'));
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final home = _home;
    if (home == null) {
      final error = _error == null ? null : problemText(_error!);
      return Notice(
        error?.$1 ?? tr.searchingSongs,
        detail: error?.$2,
        busy: error == null,
      );
    }
    void list() => _show(_Page.list);
    switch (_page) {
      case _Page.form:
        return _Form(
          home: home,
          english: widget.english,
          onDone: _open,
          onBack: list,
        );
      case _Page.criteria:
        return CriteriaScreen(onBack: list);
      case _Page.old:
        return _OldSongs(onBack: list);
      case _Page.list:
    }
    if (CreateScreen._last case final dir?) {
      return CreatedSongScreen(
        key: ValueKey(dir),
        dir: dir,
        row: _rows.where((r) => r.dir == dir).firstOrNull,
        onEdit: widget.onEdit,
        onSing: widget.onSing,
        onBack: () => _open(null),
      );
    }
    final outdated = home.songs.where((s) => s.outdated).length;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onBack,
        const SingleActivator(LogicalKeyboardKey.keyN): () => _show(_Page.form),
      },
      child: StagePage(
        keys: [
          ('↑ ↓', tr.keyChoose),
          ('Enter', tr.keyOpen),
          ('N', tr.crNew),
          ('Esc', tr.keyBack),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr.sectionCreate,
                    style: sora(36, FontWeight.w800),
                  ),
                ),
                StageButton(
                  tr.crNew,
                  icon: Icons.add_rounded,
                  letter: 'N',
                  primary: true,
                  autofocus: home.songs.isEmpty,
                  onPressed: () => _show(_Page.form),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(tr.crIntro, style: inter(14, color: Palco.secondary)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                StageButton(
                  home.changedCriteria == 0
                      ? tr.criteria
                      : tr.crCriteriaChanged('${home.changedCriteria}'),
                  icon: Icons.tune_rounded,
                  onPressed: () => _show(_Page.criteria),
                ),
                if (home.oldSongs > 0)
                  StageButton(
                    tr.crOld('${home.oldSongs}'),
                    icon: Icons.drive_folder_upload_rounded,
                    onPressed: () => _show(_Page.old),
                  ),
                if (outdated > 0)
                  StageButton(
                    tr.crRedoAll('$outdated'),
                    icon: Icons.refresh_rounded,
                    onPressed: _redo,
                  ),
                if (!home.uvr) const UvrButton(primary: false),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: home.songs.isEmpty
                  ? Notice(tr.crEmpty, detail: tr.crEmptyDo)
                  : ListView.separated(
                      itemCount: home.songs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => _song(home.songs[i], i == 0),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _song(CreateCard s, bool first) {
    final row = _rows.where((r) => r.dir == s.dir).firstOrNull;
    final state = [
      if (row != null)
        createRowText(row)
      else ...[
        switch (s.stage) {
          CreateStage.new_ => tr.crStageNew,
          CreateStage.lyrics => tr.crStageLyrics,
          CreateStage.ready => tr.crStageReady,
        },
        if (s.corrected) tr.crCorrected,
        if (s.outdated) tr.crOutdated,
      ],
    ].join(' · ');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _open(s.dir),
      child: SettingRow(
        s.title,
        hint: '${s.artist}  ·  $state',
        hintColor: switch (row) {
          final r? when r.step == null => Palco.bad,
          _? => Palco.turquoise,
          null when s.stage == CreateStage.lyrics => Palco.amber,
          null => null,
        },
        autofocus: first,
        onEnter: () => _open(s.dir),
        child: TextButton(
          onPressed: () => _open(s.dir),
          child: Text(
            tr.crOpen,
            style: inter(14, weight: FontWeight.w600, color: Palco.coral),
          ),
        ),
      ),
    );
  }
}

/// Trazer as músicas do Kara-o-que Studio, o programa à parte de antes.
class _OldSongs extends StatefulWidget {
  const _OldSongs({required this.onBack});

  final VoidCallback onBack;

  @override
  State<_OldSongs> createState() => _OldSongsState();
}

class _OldSongsState extends State<_OldSongs> {
  List<OldSong> _songs = const [];

  /// (já vieram, no total) enquanto traz.
  (int, int)? _bringing;
  bool _stop = false;
  final _failed = <String, String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final songs = await oldSongs();
      if (mounted) setState(() => _songs = songs);
    } catch (e) {
      if (mounted) tell(context, problemText(e).$1);
    }
  }

  Future<void> _bring(List<OldSong> songs) async {
    if (_bringing != null) return;
    _stop = false;
    for (final (i, s) in songs.indexed) {
      if (!mounted || _stop) break;
      setState(() => _bringing = (i, songs.length));
      try {
        await bringOldSong(dir: s.dir);
        _failed.remove(s.dir);
      } catch (e) {
        _failed[s.dir] = problemText(e).$1;
      }
    }
    songsChanged.value++;
    if (!mounted) return;
    setState(() => _bringing = null);
    await _load();
  }

  @override
  void dispose() {
    _stop = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = _bringing;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onBack,
      },
      child: StagePage(
        keys: [('↑ ↓', tr.keyChoose), ('Esc', tr.keyBack)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.crOldTitle, style: sora(36, FontWeight.w800)),
            const SizedBox(height: 8),
            Text(tr.crOldWhat, style: inter(14, color: Palco.secondary)),
            const SizedBox(height: 16),
            Row(
              spacing: 16,
              children: [
                if (now == null)
                  StageButton(
                    tr.crOldAll('${_songs.length}'),
                    primary: true,
                    autofocus: true,
                    onPressed: _songs.isEmpty ? null : () => _bring(_songs),
                  )
                else ...[
                  StageButton(
                    tr.crStop,
                    autofocus: true,
                    onPressed: () => _stop = true,
                  ),
                  Text(
                    tr.crOldProgress('${now.$1 + 1}', '${now.$2}'),
                    style: inter(14, color: Palco.turquoise),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: _songs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final s = _songs[i];
                  return ActionRow(
                    s.title,
                    hint: [s.artist, ?_failed[s.dir]].join('  ·  '),
                    action: tr.crOldOne,
                    onPressed: now == null ? () => _bring([s]) : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Os dados de uma música nova.
class _Form extends StatefulWidget {
  const _Form({
    required this.home,
    required this.english,
    required this.onDone,
    required this.onBack,
  });

  final CreateHome home;
  final bool english;
  final void Function(String dir) onDone;
  final VoidCallback onBack;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _title = TextEditingController();
  final _artist = TextEditingController();
  final _link = TextEditingController();
  final _lyrics = TextEditingController();
  String? _music;
  String? _vocals;
  String? _instrumental;

  /// `null` = descobrir pela letra ou pela voz.
  String? _language;
  bool _order = false;
  double? _seconds;
  FoundLyrics? _found;
  String? _busy;
  String? _message;

  @override
  void dispose() {
    for (final c in [_title, _artist, _link, _lyrics]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _work(String what, Future<void> Function() job) async {
    if (_busy != null) return;
    setState(() {
      _busy = what;
      _message = null;
    });
    try {
      await job();
    } catch (e) {
      final (title, detail) = problemText(e);
      _message = '$title. $detail';
    }
    if (mounted) setState(() => _busy = null);
  }

  Future<void> _read() => _work(tr.crReading, () async {
    final v = await readVideo(link: _link.text);
    if (!mounted) return;
    _title.text = v.title;
    _artist.text = v.artist;
    _seconds = v.seconds;
    _message = tr.crRead(v.videoTitle, clock(v.seconds));
  });

  Future<void> _search() => _work(tr.crSearching, () async {
    final found = await findLyrics(
      artist: _artist.text,
      title: _title.text,
      seconds: _seconds,
    );
    if (!mounted) return;
    if (found == null) {
      _message = tr.crNoLyrics;
      return;
    }
    _found = found;
    _lyrics.text = found.text;
    // A letra de lá já é a completa, na ordem.
    _order = false;
    _message = [
      tr.crFoundLyrics('${found.artist} - ${found.title}', found.album),
      if (_seconds != null && !found.sameLength)
        tr.crOtherLength(clock(found.seconds), clock(_seconds!)),
    ].join(' ');
  });

  Future<void> _pick(String title, void Function(String) keep) async {
    final file = await pickAudioFile(title: title, from: _music ?? _vocals);
    if (file == null || !mounted) return;
    final seconds = await audioSeconds(file: file);
    if (!mounted) return;
    setState(() {
      keep(file);
      _seconds ??= seconds;
    });
  }

  Future<void> _create() async {
    final link = _link.text.trim();
    // Baixar ou separar: o mesmo aviso de Adicionar músicas.
    if (_vocals == null) {
      try {
        final now = await inbox(english: widget.english);
        if (!mounted || !await confirmPrepare(context, now)) return;
      } catch (e) {
        if (mounted) setState(() => _message = problemText(e).$1);
        return;
      }
    }
    String? dir;
    await _work(tr.crCreating, () async {
      // Letra mexida à mão já não é a do site.
      final from = _found?.text == _lyrics.text ? _found : null;
      dir = await createSong(
        new_: NewSong(
          title: _title.text,
          artist: _artist.text,
          language: _language,
          lyrics: _lyrics.text,
          checkOrder: _order,
          video: link.isEmpty ? null : link,
          music: _music,
          vocals: _vocals,
          instrumental: _instrumental,
          lyricsArtist: from?.artist,
          lyricsTitle: from?.title,
        ),
      );
    });
    if (dir != null && mounted) widget.onDone(dir!);
  }

  /// O que ainda vai ser baixado para esta música.
  BigInt _download() {
    final h = widget.home;
    final lang = _language ?? guessLanguage(lyrics: _lyrics.text);
    var bytes = lang == 'en' ? h.englishBytes : h.portugueseBytes;
    if (lang == null || _order) bytes += h.orderBytes;
    return bytes;
  }

  Widget _field(
    TextEditingController c,
    String label, {
    bool autofocus = false,
    VoidCallback? onEnter,
  }) => TextField(
    controller: c,
    autofocus: autofocus,
    style: inter(14),
    decoration: InputDecoration(
      labelText: label,
      isDense: true,
      border: softBorder,
      enabledBorder: softBorder,
    ),
    onChanged: (_) => setState(() {}),
    onSubmitted: onEnter == null ? null : (_) => onEnter(),
  );

  Widget _file(String label, String? file, void Function(String?) keep) => Row(
    spacing: 8,
    children: [
      _Button(onPressed: () => _pick(label, keep), child: Text(label)),
      if (file != null) ...[
        Expanded(
          child: Text(
            file.split(RegExp(r'[\\/]')).last,
            style: inter(13, color: Palco.secondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          tooltip: tr.crTakeOff,
          onPressed: () => setState(() => keep(null)),
          icon: const Icon(Icons.close_rounded, size: 18),
        ),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final free = _busy == null;
    final named =
        _title.text.trim().isNotEmpty && _artist.text.trim().isNotEmpty;
    final audio =
        _link.text.trim().isNotEmpty || _music != null || _vocals != null;
    final ready = named && audio && _lyrics.text.trim().isNotEmpty;
    final needsUvr = _vocals == null && !widget.home.uvr;
    final bytes = _download();
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onBack,
      },
      child: StagePage(
        keys: [('Tab', tr.crNextField), ('Esc', tr.keyBack)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.crNew, style: sora(32, FontWeight.w800)),
            const SizedBox(height: 14),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          Row(
                            spacing: 8,
                            children: [
                              Expanded(
                                child: _field(
                                  _link,
                                  tr.crLink,
                                  autofocus: true,
                                  onEnter: _read,
                                ),
                              ),
                              _Button(
                                onPressed: free && _link.text.trim().isNotEmpty
                                    ? _read
                                    : null,
                                child: Text(tr.crReadVideo),
                              ),
                            ],
                          ),
                          Text(
                            tr.crOrFiles,
                            style: inter(13, color: Palco.secondary),
                          ),
                          _file(tr.crMusicFile, _music, (f) => _music = f),
                          _file(tr.crVoiceFile, _vocals, (f) => _vocals = f),
                          if (_vocals != null)
                            _file(
                              tr.crBandFile,
                              _instrumental,
                              (f) => _instrumental = f,
                            ),
                          _field(_title, tr.crTitle),
                          _field(_artist, tr.crArtist),
                          ChoiceRow<String?>(
                            tr.crSongLanguage,
                            width: 200,
                            options: [
                              (null, tr.crLangAuto),
                              ('pt', tr.crLangPt),
                              ('en', tr.crLangEn),
                            ],
                            value: _language,
                            onChanged: (l) => setState(() => _language = l),
                          ),
                          SwitchRow(
                            tr.crOrder,
                            hint: tr.crOrderHint,
                            value: _order,
                            onChanged: (on) => setState(() => _order = on),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tr.crLyrics,
                                style: inter(15, weight: FontWeight.w700),
                              ),
                            ),
                            _Button(
                              onPressed: free && named ? _search : null,
                              child: Text(tr.crFindLyrics),
                            ),
                          ],
                        ),
                        Expanded(
                          child: LyricsField(
                            _lyrics,
                            hint: tr.crLyricsHint,
                            onChanged: () => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              spacing: 16,
              children: [
                Expanded(
                  child: Text(
                    _busy ??
                        _message ??
                        (needsUvr
                            ? tr.crNeedsUvr
                            : (bytes > BigInt.zero
                                  ? tr.crDownload(bytesText(bytes))
                                  : '')),
                    style: inter(
                      13,
                      color: _message == null ? Palco.secondary : Palco.amber,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (needsUvr) const UvrButton(primary: false),
                StageButton(
                  tr.crCreate,
                  primary: true,
                  onPressed: free && ready && !needsUvr ? _create : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Botão pequeno, ao lado de um campo.
class _Button extends StatelessWidget {
  const _Button({required this.onPressed, required this.child});

  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: Palco.text,
      backgroundColor: Palco.veil(.07),
      textStyle: inter(13, weight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      minimumSize: const Size(0, 40),
    ),
    child: child,
  );
}

/// Abre a pasta da música no Explorador.
void showFolder(CreateSong s) => revealFile(path: s.txt);
