import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../rows.dart';
import '../src/rust/api/create.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'create.dart';
import 'criteria.dart';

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
    required this.onBack,
  });

  final String dir;

  /// O andamento ou a falha; `null` = parada.
  final CreateRow? row;
  final void Function(CreateSong) onEdit;
  final void Function(String txt) onSing;
  final VoidCallback onBack;

  @override
  State<CreatedSongScreen> createState() => _CreatedSongScreenState();
}

class _CreatedSongScreenState extends State<CreatedSongScreen> {
  CreateSong? _song;
  Object? _error;
  final _lyrics = TextEditingController();
  final _written = TextEditingController();
  String? _language;

  /// Mudando a letra ou o idioma de uma já pronta.
  bool _changing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(CreatedSongScreen old) {
    super.didUpdateWidget(old);
    final (was, now) = (old.row?.step, widget.row?.step);
    if (was != null && now == null) _load();
  }

  @override
  void dispose() {
    _lyrics.dispose();
    _written.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final s = await createdSong(dir: widget.dir);
      if (!mounted) return;
      setState(() {
        _song = s;
        _error = null;
        _changing = false;
        _lyrics.text = s.lyrics;
        _written.text = s.written;
        _language = s.language;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _try(Future<void> Function() job) async {
    try {
      await job();
      if (mounted) setState(() => _changing = false);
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
    final row = widget.row;
    final running = row?.step != null;
    final back = _changing && !running
        ? () => setState(() => _changing = false)
        : widget.onBack;
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): back},
      child: StagePage(
        keys: [('Esc', tr.keyBack)],
        child: Focus(
          autofocus: true,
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
