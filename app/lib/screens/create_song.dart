import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api/create.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'create.dart';
import 'criteria.dart';
import 'song_player.dart';

/// Contorno discreto dos campos de texto.
final softBorder = OutlineInputBorder(
  borderRadius: BorderRadius.circular(8),
  borderSide: BorderSide(color: Palco.veil(.16)),
);

/// Letra em várias linhas, uma frase em cada.
class LyricsField extends StatelessWidget {
  const LyricsField(
    this.controller, {
    super.key,
    this.hint,
    this.onChanged,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String? hint;
  final VoidCallback? onChanged;
  final bool readOnly;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    readOnly: readOnly,
    expands: true,
    maxLines: null,
    textAlignVertical: TextAlignVertical.top,
    style: inter(14, color: readOnly ? Palco.secondary : Palco.text),
    onChanged: onChanged == null ? null : (_) => onChanged!(),
    decoration: InputDecoration(
      hintText: hint,
      hintMaxLines: 8,
      hintStyle: inter(14, color: Palco.dim),
      filled: true,
      fillColor: Palco.surface,
      border: softBorder,
      enabledBorder: softBorder,
    ),
  );
}

/// Uma música criada aqui: o andamento, a letra a conferir, ou o que dá para fazer com ela pronta.
class CreatedSongScreen extends StatefulWidget {
  const CreatedSongScreen({
    super.key,
    required this.dir,
    required this.row,
    required this.onEdit,
    required this.onSing,
    required this.onStarted,
    required this.onBack,
  });

  final String dir;

  /// O andamento ou a falha; `null` = parada.
  final CreateRow? row;
  final void Function(CreateSong) onEdit;
  final void Function(String txt) onSing;

  /// Algo entrou na fila: o andamento já pode ser lido.
  final VoidCallback onStarted;
  final VoidCallback onBack;

  /// A última música lida e a letra que ficou pela metade, para voltar de onde parou.
  static CreateSong? _seen;
  static _Unsaved? _unsaved;
  static void forget() {
    _seen = null;
    _unsaved = null;
  }

  @override
  State<CreatedSongScreen> createState() => _CreatedSongScreenState();
}

/// Letra e idioma mexidos e ainda não usados. Só valem enquanto a música for a mesma de antes.
typedef _Unsaved = ({
  CreateSong of,
  String lyrics,
  String written,
  String? language,
  bool changing,
});

class _CreatedSongScreenState extends State<CreatedSongScreen> {
  CreateSong? _song;
  Object? _error;
  final _lyrics = TextEditingController();
  final _written = TextEditingController();
  String? _language;

  /// Mudando a letra ou o idioma de uma já pronta.
  bool _changing = false;

  /// O último andamento, na tela até a música que terminou ser lida de novo.
  CreateRow? _ended;

  @override
  void initState() {
    super.initState();
    final seen = CreatedSongScreen._seen;
    // Parada, ela pode ter terminado nesse meio tempo: só a leitura diz.
    if (seen?.dir == widget.dir && widget.row?.step != null) _song = seen;
    _load();
  }

  @override
  void didUpdateWidget(CreatedSongScreen old) {
    super.didUpdateWidget(old);
    final (was, now) = (old.row?.step, widget.row?.step);
    if (was == null || now != null) return;
    if (widget.row == null) _ended = old.row;
    _load();
  }

  @override
  void dispose() {
    _keep();
    _lyrics.dispose();
    _written.dispose();
    super.dispose();
  }

  void _keep() {
    final s = _song;
    if (s == null || widget.row?.step != null || _ended != null) return;
    final touched =
        _changing ||
        _lyrics.text != s.lyrics ||
        _written.text != s.written ||
        _language != s.language;
    if (!touched) return;
    CreatedSongScreen._unsaved = (
      of: s,
      lyrics: _lyrics.text,
      written: _written.text,
      language: _language,
      changing: _changing,
    );
  }

  void _fill(CreateSong s) {
    _changing = false;
    _lyrics.text = s.lyrics;
    _written.text = s.written;
    _language = s.language;
  }

  Future<void> _load() async {
    try {
      final s = await createdSong(dir: widget.dir);
      if (!mounted) return;
      setState(() {
        _song = CreatedSongScreen._seen = s;
        _error = null;
        _ended = null;
        _fill(s);
        final u = CreatedSongScreen._unsaved;
        if (u == null || u.of.dir != s.dir) return;
        CreatedSongScreen._unsaved = null;
        final same =
            u.of.stage == s.stage &&
            u.of.lyrics == s.lyrics &&
            u.of.written == s.written;
        if (!same || widget.row?.step != null) return;
        _changing = u.changing;
        _lyrics.text = u.lyrics;
        _written.text = u.written;
        _language = u.language;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _ended = null;
        });
      }
    }
  }

  Future<void> _try(Future<void> Function() job) async {
    try {
      await job();
      if (!mounted) return;
      setState(() => _changing = false);
      widget.onStarted();
    } catch (e) {
      final (title, detail) = problemText(e);
      if (mounted) tell(context, '$title. $detail');
    }
  }

  /// Faz as notas com a letra da tela.
  Future<void> _analyse() => _try(
    () =>
        analyseSong(dir: widget.dir, lyrics: _lyrics.text, language: _language),
  );

  Future<void> _again() => _try(() => analyseSong(dir: widget.dir));

  Future<void> _listen() async {
    final s = _song!;
    // A letra proposta de novo troca tudo: as correções à mão ficam só guardadas.
    if (s.stage == CreateStage.ready) {
      final yes = await confirm(
        context,
        title: tr.crListen,
        detail: s.corrected ? tr.crListenCorrected : tr.crListenWhat,
        yes: tr.crListen,
      );
      if (!yes) return;
    }
    await _try(
      () => listenSong(
        dir: widget.dir,
        written: _written.text == s.written ? null : _written.text,
      ),
    );
  }

  Future<void> _separate() => _try(() => separateSong(dir: widget.dir));

  Future<void> _discard() async {
    final yes = await confirm(
      context,
      title: tr.crDiscard,
      detail: tr.crDiscardWhat,
      yes: tr.crDiscard,
    );
    if (!yes) return;
    await _try(() async {
      await discardSong(dir: widget.dir);
      _song = null;
      widget.onBack();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = _song;
    if (s == null) {
      final error = _error == null ? null : problemText(_error!);
      return Notice(
        error?.$1 ?? tr.searchingSongs,
        detail: error?.$2,
        busy: error == null,
        action: error == null
            ? null
            : StageButton(tr.back, onPressed: widget.onBack),
      );
    }
    final row = widget.row ?? _ended;
    final running = row?.step != null;
    final back = _changing && !running
        ? () => setState(() => _fill(s))
        : widget.onBack;
    return BackPage(
      onBack: back,
      child: StagePage(
        keys: [('Esc', tr.keyBack)],
        child: SizedBox.expand(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              Row(
                spacing: 10,
                children: [
                  IconButton(
                    tooltip: tr.back,
                    onPressed: back,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.title,
                          style: sora(28, FontWeight.w800),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          s.artist,
                          style: inter(15, color: Palco.secondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (row != null && !running) _failed(row),
              Expanded(
                child: running
                    ? _running(row!)
                    : (s.stage == CreateStage.lyrics || _changing)
                    ? _check(s)
                    : s.stage == CreateStage.ready
                    ? _ready(s)
                    : _new(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _failed(CreateRow row) {
    final (title, detail) = problemText(row.error!);
    return Text('$title. $detail', style: inter(14, color: Palco.bad));
  }

  Widget _running(CreateRow row) => Center(
    child: SizedBox(
      width: 520,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 18,
        children: [
          Text(
            createRowText(row),
            textAlign: TextAlign.center,
            style: sora(20, FontWeight.w700),
          ),
          LinearProgressIndicator(
            value: row.done,
            color: Palco.coral,
            backgroundColor: Palco.raised,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          if (row.step case CreateStep.orderModel || CreateStep.alignerModel)
            Text(
              row.step == CreateStep.orderModel
                  ? tr.crModelOnce
                  : tr.crModelOnceLang,
              textAlign: TextAlign.center,
              style: inter(14),
            ),
          Text(
            tr.crGoOn,
            textAlign: TextAlign.center,
            style: inter(14, color: Palco.secondary),
          ),
          StageButton(
            tr.crStop,
            onPressed: () => stopCreating(dir: widget.dir),
          ),
        ],
      ),
    ),
  );

  Widget _new() => Center(
    child: Wrap(
      spacing: 12,
      children: [
        StageButton(
          widget.row == null ? tr.crStart : tr.tryAgain,
          primary: true,
          autofocus: true,
          onPressed: _again,
        ),
        StageButton(
          tr.crChange,
          onPressed: () => setState(() => _changing = true),
        ),
        StageButton(tr.crListen, onPressed: _listen),
        StageButton(tr.crDiscard, onPressed: _discard),
      ],
    ),
  );

  /// A letra completa, ao lado da que a pessoa colou.
  Widget _check(CreateSong s) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Text(
        s.stage == CreateStage.lyrics ? tr.crCheckWhat : tr.crChangeWhat,
        style: inter(14, color: Palco.secondary),
      ),
      if (s.otherLanguage case final other?) _otherLanguage(other),
      SongPlayer(dir: s.dir),
      Expanded(
        child: Row(
          spacing: 20,
          children: [
            Expanded(child: _titled(tr.crFull, LyricsField(_lyrics))),
            Expanded(child: _titled(tr.crWritten, LyricsField(_written))),
          ],
        ),
      ),
      Row(
        spacing: 12,
        children: [
          SizedBox(
            width: 420,
            child: ChoiceRow<String?>(
              tr.crSongLanguage,
              width: 180,
              options: [
                if (_language == null) (null, tr.crLangAuto),
                ('pt', tr.crLangPt),
                ('en', tr.crLangEn),
              ],
              value: _language,
              onChanged: (l) => setState(() => _language = l),
            ),
          ),
          const Spacer(),
          StageButton(tr.crListen, onPressed: _listen),
          StageButton(tr.crMakeNotes, primary: true, onPressed: _analyse),
        ],
      ),
    ],
  );

  Widget _titled(String title, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      Text(title, style: inter(14, weight: FontWeight.w700)),
      Expanded(child: child),
    ],
  );

  Widget _otherLanguage(String code) => Text(
    tr.crOtherLanguage(switch (code) {
      'pt' => tr.crLangPt,
      'en' => tr.crLangEn,
      _ => code,
    }),
    style: inter(14, color: Palco.amber),
  );

  Widget _ready(CreateSong s) {
    final changes = _changes(s);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              StageButton(
                tr.crEdit,
                icon: Icons.edit_rounded,
                primary: true,
                autofocus: true,
                onPressed: () => widget.onEdit(s),
              ),
              StageButton(
                tr.sectionSing,
                icon: Icons.mic_rounded,
                onPressed: () => widget.onSing(s.txt),
              ),
              StageButton(
                tr.crChange,
                onPressed: () => setState(() => _changing = true),
              ),
              StageButton(tr.crFolder, onPressed: () => showFolder(s)),
            ],
          ),
          if (s.otherLanguage case final other?) _otherLanguage(other),
          if (s.kept case final kept? when kept > 0)
            Text(
              tr.crKept('$kept', '${s.dropped ?? 0}'),
              style: inter(14, color: Palco.secondary),
            ),
          if (s.lyricsFrom case final from?)
            Text(
              tr.crLyricsFrom(from),
              style: inter(14, color: Palco.secondary),
            ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Text(
                  changes.isEmpty ? tr.crUpToDate : tr.crOutdatedWhat,
                  style: inter(15, weight: FontWeight.w700),
                ),
                for (final c in changes)
                  Text(c, style: inter(13, color: Palco.secondary)),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    StageButton(tr.crAgain, onPressed: _again),
                    if (s.canSeparate)
                      StageButton(tr.crSeparate, onPressed: _separate),
                    StageButton(tr.crListen, onPressed: _listen),
                  ],
                ),
                Text(tr.crAgainWhat, style: inter(13, color: Palco.secondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<String> _changes(CreateSong s) {
    String line(Changed c) {
      final group = CriterionGroup.values.firstWhere(
        (g) => criterionText(g, c.key).name != c.key,
        orElse: () => CriterionGroup.order,
      );
      String value(double v) => criterionValue(group, c.key, v);
      return tr.crWas(
        criterionText(group, c.key).name,
        value(c.was),
        value(c.now),
      );
    }

    return [
      if ((s.oldModel, s.newModel) case (final was?, final now?))
        tr.crWas(tr.crModelName, was, now),
      if (s.newRules) tr.crRules,
      for (final c in [...s.changedLyrics, ...s.changedNotes]) line(c),
    ];
  }
}
