import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'src/rust/api/recordings.dart';
import 'texts.dart';
import 'theme.dart';
import 'widgets.dart';

/// Um ajuste: nome, explicação e controle. Com o foco nele, ← → ajustam e Enter aciona.
class SettingRow extends StatefulWidget {
  const SettingRow(
    this.label, {
    super.key,
    this.hint,
    this.hintColor,
    required this.child,
    this.onStep,
    this.onEnter,
    this.onDelete,
    this.autofocus = false,
  });

  final String label;
  final String? hint;
  final Color? hintColor;
  final Widget child;

  /// -1 ou 1.
  final void Function(int)? onStep;

  /// Sem isto, Enter ajusta para a frente.
  final VoidCallback? onEnter;
  final VoidCallback? onDelete;
  final bool autofocus;

  @override
  State<SettingRow> createState() => _SettingRowState();
}

class _SettingRowState extends State<SettingRow> {
  bool _focused = false;

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final step = widget.onStep;
    final enter = widget.onEnter ?? (step == null ? null : () => step(1));
    final (action, repeats) = switch (e.logicalKey) {
      LogicalKeyboardKey.arrowLeft when step != null => (() => step(-1), true),
      LogicalKeyboardKey.arrowRight when step != null => (() => step(1), true),
      LogicalKeyboardKey.enter || LogicalKeyboardKey.space => (enter, false),
      LogicalKeyboardKey.delete => (widget.onDelete, false),
      _ => (null, false),
    };
    if (action == null) return KeyEventResult.ignored;
    if (repeats || e is KeyDownEvent) action();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    autofocus: widget.autofocus,
    onKeyEvent: _key,
    onFocusChange: (on) {
      setState(() => _focused = on);
      if (on) Scrollable.ensureVisible(context, alignment: .5);
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: _focused ? Palco.raised : Palco.veil(.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _focused ? Palco.coral : Colors.transparent,
          width: 2,
        ),
      ),
      child: Row(
        spacing: 20,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  widget.label,
                  style: inter(14, weight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.hint != null)
                  Text(
                    widget.hint!,
                    style: inter(
                      12,
                      color: widget.hintColor ?? Palco.secondary,
                    ),
                  ),
              ],
            ),
          ),
          // O foco é da linha inteira; o mouse usa o controle direto.
          ExcludeFocus(child: widget.child),
        ],
      ),
    ),
  );
}

/// Ajuste numérico: barra para o mouse, ← → de passo em passo.
class NumberRow extends StatefulWidget {
  const NumberRow(
    this.label, {
    super.key,
    this.hint,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.show,
    required this.onChanged,
    this.width = 260,
    this.autofocus = false,
  });

  final String label;
  final String? hint;
  final double value;
  final double min;
  final double max;
  final double step;
  final String Function(double) show;
  final void Function(double) onChanged;
  final double width;
  final bool autofocus;

  @override
  State<NumberRow> createState() => _NumberRowState();
}

class _NumberRowState extends State<NumberRow> {
  /// Valor enquanto o mouse arrasta: só vale ao soltar.
  double? _drag;

  void _step(int by) {
    // Um valor entre dois passos vai para o vizinho.
    final at = widget.value / widget.step;
    final to = by > 0 ? (at + 1e-6).floor() + 1 : (at - 1e-6).ceil() - 1;
    widget.onChanged((to * widget.step).clamp(widget.min, widget.max));
  }

  @override
  Widget build(BuildContext context) {
    final value = (_drag ?? widget.value).clamp(widget.min, widget.max);
    return SettingRow(
      widget.label,
      hint: widget.hint,
      onStep: _step,
      onEnter: () {},
      autofocus: widget.autofocus,
      child: SizedBox(
        width: widget.width,
        child: Row(
          children: [
            Expanded(
              child: Slider(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                value: value.toDouble(),
                min: widget.min,
                max: widget.max,
                divisions: ((widget.max - widget.min) / widget.step).round(),
                onChanged: (v) => setState(() => _drag = v),
                onChangeEnd: (v) {
                  _drag = null;
                  widget.onChanged(v);
                },
              ),
            ),
            SizedBox(
              width: 76,
              child: Text(
                widget.show(value.toDouble()),
                textAlign: TextAlign.right,
                style: inter(14, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SwitchRow extends StatelessWidget {
  const SwitchRow(
    this.label, {
    super.key,
    this.hint,
    required this.value,
    required this.onChanged,
    this.autofocus = false,
  });

  final String label;
  final String? hint;
  final bool value;
  final void Function(bool) onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => SettingRow(
    label,
    hint: hint,
    autofocus: autofocus,
    onStep: (by) {
      if ((by > 0) != value) onChanged(by > 0);
    },
    onEnter: () => onChanged(!value),
    child: Switch(
      value: value,
      activeTrackColor: Palco.coral,
      onChanged: onChanged,
    ),
  );
}

/// Uma opção entre várias, com setas dos lados.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow(
    this.label, {
    super.key,
    this.hint,
    this.hintColor,
    required this.options,
    required this.value,
    required this.onChanged,
    this.onEnter,
    this.width = 260,
    this.autofocus = false,
    this.wrap = true,
  });

  final String label;
  final String? hint;
  final Color? hintColor;

  /// Falso: para na primeira e na última opção em vez de dar a volta.
  final bool wrap;

  /// Sem isto, Enter vai para a próxima opção.
  final VoidCallback? onEnter;
  final List<(T, String)> options;
  final T value;
  final void Function(T) onChanged;
  final double width;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final at = options.indexWhere((o) => o.$1 == value);
    void step(int by) {
      final next = at < 0
          ? 0
          : wrap
          ? (at + by) % options.length
          : (at + by).clamp(0, options.length - 1);
      if (next != at) onChanged(options[next].$1);
    }

    bool can(int by) =>
        wrap || at < 0 || (at + by >= 0 && at + by < options.length);
    Widget arrow(IconData icon, int by) => IconButton(
      icon: Icon(icon, color: can(by) ? Palco.secondary : Palco.veil(.2)),
      onPressed: can(by) ? () => step(by) : null,
    );
    return SettingRow(
      label,
      hint: hint,
      hintColor: hintColor,
      onStep: step,
      onEnter: onEnter,
      autofocus: autofocus,
      child: SizedBox(
        width: width,
        child: Row(
          children: [
            arrow(Icons.chevron_left_rounded, -1),
            Expanded(
              child: Text(
                at < 0 ? '' : options[at].$2,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: inter(13, weight: FontWeight.w600),
              ),
            ),
            arrow(Icons.chevron_right_rounded, 1),
          ],
        ),
      ),
    );
  }
}

/// Uma ação, com o botão à direita.
class ActionRow extends StatelessWidget {
  const ActionRow(
    this.label, {
    super.key,
    this.hint,
    required this.action,
    required this.onPressed,
    this.deletes = false,
    this.autofocus = false,
  });

  final String label;
  final String? hint;
  final String action;
  final VoidCallback? onPressed;

  /// Só responde à tecla Delete e ao botão, não ao Enter.
  final bool deletes;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => SettingRow(
    label,
    hint: hint,
    autofocus: autofocus,
    onEnter: deletes ? null : onPressed,
    onDelete: deletes ? onPressed : null,
    child: TextButton(
      onPressed: onPressed,
      child: Text(
        action,
        style: inter(
          14,
          weight: FontWeight.w600,
          color: onPressed == null
              ? Palco.dim
              : (deletes ? Palco.bad : Palco.coral),
        ),
      ),
    ),
  );
}

/// Uma linha com vários botões. Enter faz o primeiro que não apaga; Delete, o que apaga.
class ActionsRow extends StatelessWidget {
  const ActionsRow(this.label, {super.key, this.hint, required this.actions});

  final String label;
  final String? hint;

  /// (texto, ação, apaga).
  final List<(String, VoidCallback?, bool)> actions;

  @override
  Widget build(BuildContext context) => SettingRow(
    label,
    hint: hint,
    onEnter: actions.where((a) => !a.$3).firstOrNull?.$2,
    onDelete: actions.where((a) => a.$3).firstOrNull?.$2,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (final (text, onPressed, deletes) in actions)
          TextButton(
            onPressed: onPressed,
            child: Text(
              text,
              style: inter(
                14,
                weight: FontWeight.w600,
                color: onPressed == null
                    ? Palco.dim
                    : (deletes ? Palco.bad : Palco.coral),
              ),
            ),
          ),
      ],
    ),
  );
}

extension VoiceCopy on VoiceSettings {
  VoiceSettings copyWith({
    bool? enabled,
    int? gain,
    int? reverb,
    Room? room,
    int? compression,
    int? low,
    int? mid,
    int? high,
    bool? lowCut,
  }) => VoiceSettings(
    enabled: enabled ?? this.enabled,
    gain: gain ?? this.gain,
    reverb: reverb ?? this.reverb,
    room: room ?? this.room,
    compression: compression ?? this.compression,
    low: low ?? this.low,
    mid: mid ?? this.mid,
    high: high ?? this.high,
    lowCut: lowCut ?? this.lowCut,
  );
}

/// Ajustes da voz gravada: os mesmos nas Configurações e na reprodução.
List<Widget> voiceRows(
  VoiceSettings v,
  void Function(VoiceSettings) onChanged, {
  double width = 260,
}) {
  Widget db(String label, int value, VoiceSettings Function(int) set) =>
      NumberRow(
        label,
        value: value.toDouble(),
        min: -12,
        max: 12,
        step: 1,
        width: width,
        show: (v) => '${signed(v.round())} dB',
        onChanged: (v) => onChanged(set(v.round())),
      );
  Widget amount(
    String label,
    String hint,
    int value,
    VoiceSettings Function(int) set,
  ) => NumberRow(
    label,
    hint: hint,
    value: value.toDouble(),
    min: 0,
    max: 100,
    step: 5,
    width: width,
    show: (v) => '${v.round()}%',
    onChanged: (v) => onChanged(set(v.round())),
  );
  return [
    SwitchRow(
      tr.voiceEffects,
      hint: tr.voiceEffectsHint,
      value: v.enabled,
      autofocus: true,
      onChanged: (on) => onChanged(v.copyWith(enabled: on)),
    ),
    NumberRow(
      tr.voiceGain,
      hint: tr.voiceGainHint,
      value: v.gain.toDouble(),
      min: 0,
      max: 24,
      step: 1,
      width: width,
      show: (v) => '${signed(v.round())} dB',
      onChanged: (g) => onChanged(v.copyWith(gain: g.round())),
    ),
    amount(tr.reverb, tr.reverbHint, v.reverb, (n) => v.copyWith(reverb: n)),
    ChoiceRow(
      tr.room,
      options: [
        (Room.small, tr.roomSmall),
        (Room.stage, tr.roomStage),
        (Room.church, tr.roomChurch),
      ],
      value: v.room,
      width: width,
      onChanged: (r) => onChanged(v.copyWith(room: r)),
    ),
    amount(
      tr.compression,
      tr.compressionHint,
      v.compression,
      (n) => v.copyWith(compression: n),
    ),
    db(tr.low, v.low, (n) => v.copyWith(low: n)),
    db(tr.mid, v.mid, (n) => v.copyWith(mid: n)),
    db(tr.high, v.high, (n) => v.copyWith(high: n)),
    SwitchRow(
      tr.lowCut,
      hint: tr.lowCutHint,
      value: v.lowCut,
      onChanged: (on) => onChanged(v.copyWith(lowCut: on)),
    ),
  ];
}

/// Lista com uma linha escolhida: ↑ ↓ dão a volta, Enter ou clique abre.
class StageList extends StatefulWidget {
  const StageList({
    super.key,
    required this.count,
    required this.selected,
    required this.onSelect,
    required this.onOpen,
    required this.row,
    this.rowHeight = 60,
  });

  final int count;
  final int selected;
  final void Function(int) onSelect;
  final void Function(int) onOpen;
  final Widget Function(int) row;
  final double rowHeight;

  @override
  State<StageList> createState() => _StageListState();
}

class _StageListState extends State<StageList> {
  static const _page = 6;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(StageList old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected || old.count != widget.count) _reveal();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!_scroll.hasClients) return;
    final view = _scroll.position;
    final top = widget.selected * widget.rowHeight;
    final low = top + widget.rowHeight - view.viewportDimension;
    final to = view.pixels.clamp(low < 0 ? 0.0 : low, top);
    view.jumpTo(to.clamp(0, view.maxScrollExtent).toDouble());
  });

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent || widget.count == 0) return KeyEventResult.ignored;
    final at = widget.selected, last = widget.count - 1;
    final to = switch (e.logicalKey) {
      LogicalKeyboardKey.arrowDown => (at + 1) % widget.count,
      LogicalKeyboardKey.arrowUp => (at - 1) % widget.count,
      LogicalKeyboardKey.pageDown => (at + _page).clamp(0, last),
      LogicalKeyboardKey.pageUp => (at - _page).clamp(0, last),
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => last,
      _ => null,
    };
    if (to != null) {
      widget.onSelect(to);
      return KeyEventResult.handled;
    }
    if (e.logicalKey != LogicalKeyboardKey.enter) return KeyEventResult.ignored;
    if (e is KeyDownEvent) widget.onOpen(at);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    autofocus: true,
    onKeyEvent: _key,
    child: ListView.builder(
      controller: _scroll,
      itemExtent: widget.rowHeight,
      itemCount: widget.count,
      itemBuilder: (_, i) {
        final on = i == widget.selected;
        return Material(
          color: on ? Palco.raised : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            canRequestFocus: false,
            onTap: () {
              widget.onSelect(i);
              widget.onOpen(i);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    width: 3,
                    color: on ? Palco.coral : Colors.transparent,
                  ),
                ),
              ),
              child: widget.row(i),
            ),
          ),
        );
      },
    ),
  );
}

/// Título e artista, um em cima do outro, e o trecho da letra em que a busca achou a música, se foi só nela.
class SongName extends StatelessWidget {
  const SongName(this.title, this.artist, {super.key, this.found});

  final String title;
  final String artist;
  final String? found;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: inter(15, weight: FontWeight.w600, color: Palco.text),
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        artist,
        style: inter(13, color: Palco.secondary),
        overflow: TextOverflow.ellipsis,
      ),
      if (found case final found?)
        Text(
          found,
          maxLines: 1,
          style: inter(
            12,
            color: Palco.secondary,
          ).copyWith(fontStyle: FontStyle.italic, height: 1.2),
          overflow: TextOverflow.ellipsis,
        ),
    ],
  );
}

/// Etiquetas de escolha, com a atual em coral.
class Chips<T> extends StatelessWidget {
  const Chips(
    this.options, {
    super.key,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final void Function(T) onChanged;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: 10,
      children: [
        for (final (option, label) in options)
          Material(
            color: option == value ? Palco.coral : Palco.veil(.05),
            shape: StadiumBorder(
              side: option == value
                  ? BorderSide.none
                  : BorderSide(color: Palco.veil(.12)),
            ),
            child: InkWell(
              canRequestFocus: false,
              customBorder: const StadiumBorder(),
              onTap: () => onChanged(option),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                child: Text(
                  label,
                  style: inter(
                    13,
                    weight: FontWeight.w600,
                    color: option == value ? Palco.background : Palco.text,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Pergunta antes de apagar ou tirar algo. O "não" já vem marcado.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String detail,
  required String yes,
  String? no,
  bool yesFirst = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Palco.surface,
        title: Text(title, style: sora(22, FontWeight.w700)),
        content: SizedBox(
          width: 420,
          child: Text(detail, style: inter(15, color: Palco.secondary)),
        ),
        actions: [
          if (!yesFirst)
            StageButton(yes, onPressed: () => Navigator.pop(context, true)),
          StageButton(
            no ?? tr.cancel,
            primary: !yesFirst,
            autofocus: !yesFirst,
            onPressed: () => Navigator.pop(context, false),
          ),
          if (yesFirst)
            StageButton(
              yes,
              primary: true,
              autofocus: true,
              onPressed: () => Navigator.pop(context, true),
            ),
        ],
      ),
    ) ??
    false;
