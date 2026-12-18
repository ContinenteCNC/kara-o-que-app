import 'dart:io';

import 'package:flutter/widgets.dart';

import 'l10n/texts.dart';

/// Textos no idioma atual. Quem mostra texto o tempo todo escuta este objeto.
final texts = ValueNotifier<Texts>(lookupTexts(const Locale('pt')));

/// Atalho: `tr.save`.
Texts get tr => texts.value;

/// Os idiomas da tela, com o nome em cada um. A ordem é a da lista em Configurações.
const languages = [
  ('pt', 'Português'),
  ('en', 'English'),
  ('es', 'Español'),
  ('fr', 'Français'),
  ('de', 'Deutsch'),
  ('it', 'Italiano'),
  ('nl', 'Nederlands'),
  ('pl', 'Polski'),
  ('ru', 'Русский'),
  ('uk', 'Українська'),
];

/// O idioma que temos para um código ("pt_BR", "de-AT"...); o que não temos mostra inglês.
String languageOf(String code) {
  final short = code.toLowerCase().split(RegExp('[-_.]')).first;
  return languages.any((l) => l.$1 == short) ? short : 'en';
}

/// `null` = o idioma do sistema.
void setLanguage(String? code) {
  texts.value = lookupTexts(Locale(languageOf(code ?? Platform.localeName)));
}
