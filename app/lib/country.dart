import 'dart:io';

import 'package:country_flags/country_flags.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'countries.dart';
import 'texts.dart';
import 'theme.dart';
import 'widgets.dart';

/// Nome do país no idioma das telas.
String countryName(String code) =>
    (countryNames[tr.localeName] ?? countryNames['en']!)[code] ?? code;

/// O país do sistema ("pt_BR" = BR), para começar a escolha; `null` se não deu para saber.
String? systemCountry() {
  final parts = Platform.localeName.split(RegExp('[-_.@]'));
  for (final p in parts.skip(1)) {
    final code = p.toUpperCase();
    if (countryCodes.contains(code)) return code;
  }
  return null;
}

/// Bandeira de [code], com o nome do país ao passar o mouse; nada se não há país. As bandeiras são
/// imagens: o Windows não desenha bandeiras como emoji.
class Flag extends StatelessWidget {
  const Flag(this.code, {super.key, this.height = 13});

  final String? code;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = code;
    if (c == null || !countryCodes.contains(c)) return const SizedBox.shrink();
    return Tooltip(
      message: countryName(c),
      child: CountryFlag.fromCountryCode(
        c,
        theme: ImageTheme(
          height: height,
          width: height * 4 / 3,
          shape: const RoundedRectangle(2),
        ),
      ),
    );
  }
}

/// Sem acento e em minúsculas, para buscar e ordenar.
String _plain(String s) {
  const from = 'áàâãäåçéèêëíìîïñóòôõöúùûüýÿ';
  const to = 'aaaaaaceeeeiiiinooooouuuuyy';
  final out = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    final i = from.indexOf(ch);
    out.write(i < 0 ? ch : to[i]);
  }
  return out.toString();
}

/// Escolher o país (ou nenhum). Devolve `null` se a pessoa desistiu; `(code: null)` = sem país.
Future<({String? code})?> pickCountry(BuildContext context, String? current) =>
    showDialog<({String? code})>(
      context: context,
      builder: (_) => _CountryPicker(current),
    );

class _CountryPicker extends StatefulWidget {
  const _CountryPicker(this.current);

  final String? current;

  @override
  State<_CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<_CountryPicker> {
  final _search = TextEditingController();
  late final List<(String, String)> _all = [
    for (final c in countryCodes) (c, countryName(c)),
  ]..sort((a, b) => _plain(a.$2).compareTo(_plain(b.$2)));

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<(String, String)> get _shown {
    final q = _plain(_search.text.trim());
    if (q.isEmpty) return _all;
    return [
      for (final c in _all)
        if (_plain(c.$2).contains(q) || c.$1.toLowerCase() == q) c,
    ];
  }

  Widget _item(String? code, String name) => ListTile(
    dense: true,
    selected: code == widget.current,
    selectedTileColor: Palco.raised,
    leading: SizedBox(
      width: 24,
      child: code == null
          ? const Icon(Icons.block_rounded, size: 18, color: Palco.secondary)
          : Flag(code, height: 16),
    ),
    title: Text(name, style: inter(14)),
    onTap: () => Navigator.pop(context, (code: code)),
  );

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.pop(context),
      },
      child: AlertDialog(
        backgroundColor: Palco.surface,
        title: Text(tr.country, style: sora(22, FontWeight.w700)),
        content: SizedBox(
          width: 420,
          height: 440,
          child: Column(
            spacing: 10,
            children: [
              TextField(
                controller: _search,
                autofocus: true,
                decoration: InputDecoration(labelText: tr.countrySearch),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) {
                  if (shown.length == 1) {
                    Navigator.pop(context, (code: shown.first.$1));
                  }
                },
              ),
              Expanded(
                child: ListView(
                  children: [
                    if (_search.text.trim().isEmpty)
                      _item(null, tr.countryNone),
                    for (final (code, name) in shown) _item(code, name),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}
