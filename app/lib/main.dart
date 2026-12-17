import 'package:material_ui/material_ui.dart';

import 'home.dart';
import 'src/rust/frb_generated.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> main() async {
  await RustLib.init();
  runApp(const KaraOQueApp());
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
