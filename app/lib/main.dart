import 'package:material_ui/material_ui.dart';

import 'src/rust/api/app.dart';
import 'src/rust/frb_generated.dart';

Future<void> main() async {
  await RustLib.init();
  runApp(KaraOQueApp(version: coreVersion()));
}

class KaraOQueApp extends StatelessWidget {
  const KaraOQueApp({super.key, required this.version});

  /// Versão do núcleo em Rust.
  final String version;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kara-o-que?',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF0E1424),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Kara-o-que?',
                style: TextStyle(
                  color: Color(0xFFFF6B4A),
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Rust $version',
                style: const TextStyle(color: Color(0xFFF4F1EA), fontSize: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
