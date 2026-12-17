import 'dart:io';

import 'package:flutter/widgets.dart';

import 'l10n/texts.dart';

/// Textos no idioma atual. Quem mostra texto o tempo todo escuta este objeto.
final texts = ValueNotifier<Texts>(lookupTexts(const Locale('pt')));

/// Atalho: `tr.save`.
Texts get tr => texts.value;

/// `null` = o idioma do sistema; o que não for português mostra inglês.
void setLanguage(String? code) {
  final wanted = (code ?? Platform.localeName).toLowerCase();
  texts.value = lookupTexts(Locale(wanted.startsWith('pt') ? 'pt' : 'en'));
}
