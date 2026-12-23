// Exporta o vídeo de uma gravação sem passar pelas telas, para medir o tempo:
//
// KOQ_DATA=PASTA flutter run --release -d windows -t tool/export_video.dart --dart-define=JSON=GRAVACAO.json
//   [--dart-define=HEIGHT=720] [--dart-define=FPS=30]
//
// O resultado vai para `export-video.txt` em KOQ_DATA; o vídeo, para a pasta das exportações do config.json de lá.
import 'dart:async';
import 'dart:io';

import 'package:kara_o_que/screens/video_stage.dart';
import 'package:kara_o_que/src/rust/api/recordings.dart';
import 'package:kara_o_que/src/rust/frb_generated.dart';
import 'package:kara_o_que/texts.dart';
import 'package:kara_o_que/theme.dart';
import 'package:kara_o_que/widgets.dart';
import 'package:material_ui/material_ui.dart';

const _json = String.fromEnvironment('JSON');
const _height = int.fromEnvironment('HEIGHT', defaultValue: 1080);
const _fps = int.fromEnvironment('FPS', defaultValue: 60);

Future<void> main() async {
  await RustLib.init();
  setLanguage('pt');
  final shown = ValueNotifier('...');
  runApp(
    MaterialApp(
      theme: palcoTheme(),
      home: Scaffold(
        body: Center(
          child: ValueListenableBuilder(
            valueListenable: shown,
            builder: (_, text, _) => Text(text),
          ),
        ),
      ),
    ),
  );
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  String result;
  try {
    result = await _export((p) => shown.value = percent(p));
  } catch (e) {
    result = 'ERRO ${problemText(e)}';
  }
  File('${Platform.environment['KOQ_DATA']}/export-video.txt')
      .writeAsStringSync(result);
  exit(0);
}

Future<String> _export(void Function(double) progress) async {
  final playback = await Playback.open(json: _json);
  final view = await playback.view();
  final original = await playback.original();
  final clock = Stopwatch()..start();
  final video = await playback.exportVideo(
    width: _height * 16 ~/ 9,
    height: _height,
    fps: _fps,
    suffix: tr.fileVideo,
  );
  final (sound, frames) = (clock.elapsedMilliseconds, video.frames());
  final path = await renderVideo(
    playback,
    view,
    video,
    original: original,
    height: _height,
    fps: _fps,
    progress: progress,
    cancelled: () => false,
  );
  final drawing = (clock.elapsedMilliseconds - sound) / 1000;
  await playback.close();
  return '$path\nsom: ${sound / 1000} s\nimagens: $frames em $drawing s '
      '(${(frames / drawing).toStringAsFixed(1)} por segundo)\n'
      'arquivo: ${File(path!).lengthSync() / 1e6} MB\n';
}
