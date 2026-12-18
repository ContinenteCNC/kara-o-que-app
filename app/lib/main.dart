import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'home.dart';
import 'online.dart';
import 'src/rust/api/settings.dart';
import 'src/rust/frb_generated.dart';
import 'texts.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> main() async {
  await RustLib.init();
  var fullScreen = false;
  try {
    final start = await startup();
    setLanguage(start.language);
    fullScreen = start.fullScreen;
  } catch (_) {
    // As telas mostram o problema; aqui só falta o idioma.
    setLanguage(null);
  }
  runApp(const KaraOQueApp());
  // Sem internet o programa segue igual; a conta só volta quando der.
  unawaited(Online.instance.start());
  if (fullScreen) {
    // Só depois de a janela aparecer.
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    unawaited(setFullScreen(on_: true));
  }
}

class KaraOQueApp extends StatelessWidget {
  const KaraOQueApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Kara-o-que?',
    debugShowCheckedModeBanner: false,
    theme: palcoTheme(),
    builder: (_, child) => StageScale(child: child!),
    home: const Home(),
  );
}
