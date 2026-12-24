import 'dart:async';
import 'dart:collection';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/recordings.dart';
import '../src/rust/api/stage.dart';
import '../theme.dart';
import 'momentum.dart';
import 'song_view.dart';
import 'stage_painters.dart';

/// O que aparece num vídeo exportado: a tela de ouvir, sem botões nem teclas, com a nota subindo.
class VideoStage extends StatelessWidget {
  const VideoStage(this.view, this.frame, {super.key, this.original});

  final PlaybackView view;
  final ValueListenable<Frame> frame;

  /// Curva da voz original; `null` = escondida.
  final OriginalVoice? original;

  @override
  Widget build(BuildContext context) {
    final song = view.song;
    return ColoredBox(
      color: Palco.background,
      child: Column(
        children: [
          SizedBox(height: 84, child: _header(song)),
          Expanded(
            flex: 43,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    painter: NotesPainter(
                      song,
                      frame,
                      original: original,
                      greenHits: song.greenHits,
                    ),
                  ),
                ),
                if (song.showMomentum)
                  Positioned(right: 24, top: 8, child: Gauges(song, frame)),
              ],
            ),
          ),
          Expanded(
            flex: 17,
            child: RepaintBoundary(child: Lyrics(song, frame, atEnd: '')),
          ),
          SizedBox(
            height: 74,
            child: SongBar(song, frame, voice: Palco.text, onSeek: (_) {}),
          ),
        ],
      ),
    );
  }

  Widget _header(SongView song) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32),
    child: Row(
      spacing: 18,
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                song.title,
                style: sora(22, FontWeight.w700, color: Palco.text),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                [song.artist, ?view.singer].join(' · '),
                style: inter(15, color: Palco.secondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (view.points != null)
          Watch(
            frame,
            (f) => f.points,
            (p) => Text(
              points(p),
              style: sora(38, FontWeight.w800, color: Palco.text),
            ),
          ),
      ],
    ),
  );
}

/// Desenha [VideoStage] fora da tela, um instante de cada vez.
class VideoRenderer {
  VideoRenderer(
    PlaybackView view,
    Frame first, {
    OriginalVoice? original,
    required this._scale,
  }) : _frame = ValueNotifier(first) {
    _pipeline.rootNode = _root;
    _root.prepareInitialFrame();
    _element = _adapter(VideoStage(view, _frame, original: original))
        .attachToRenderTree(_owner);
  }

  /// O desenho é feito neste tamanho e ampliado, como a janela do programa.
  static const design = Size(1280, 720);

  final ValueNotifier<Frame> _frame;
  final double _scale;
  final _boundary = RenderRepaintBoundary();
  final _pipeline = PipelineOwner();
  final _owner = BuildOwner(focusManager: FocusManager());
  late final _root = RenderView(
    view: WidgetsBinding.instance.platformDispatcher.views.first,
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(design),
      physicalConstraints: BoxConstraints.tight(design),
    ),
    child: _boundary,
  );
  late final RenderObjectToWidgetElement<RenderBox> _element;

  RenderObjectToWidgetAdapter<RenderBox> _adapter(Widget child) =>
      RenderObjectToWidgetAdapter(
        container: _boundary,
        child: MediaQuery(
          data: const MediaQueryData(size: design),
          child: Directionality(textDirection: TextDirection.ltr, child: child),
        ),
      );

  void _flush() {
    _owner.buildScope(_element);
    _pipeline
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
    _owner.finalizeTree();
  }

  /// O desenho é feito na hora; os bytes (RGBA) chegam depois, e dá para pedir outros enquanto isso.
  Future<Uint8List> shoot(Frame f) async {
    _frame.value = f;
    _flush();
    final image = await _boundary.toImage(pixelRatio: _scale);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } finally {
      image.dispose();
    }
  }

  void dispose() {
    _adapter(const SizedBox()).attachToRenderTree(_owner, _element);
    _flush();
    _pipeline.rootNode = null;
    _frame.dispose();
  }
}

/// Quantas imagens ficam a caminho ao mesmo tempo: a placa de vídeo demora a devolver cada uma.
const _ahead = 4;

/// De quantas em quantas imagens a janela minimizada é obrigada a desenhar.
const _breathe = 30;

/// Desenha e entrega todas as imagens de `video`, e devolve o caminho do arquivo. `progress` recebe de 0 a 1;
/// `cancelled` é perguntado a cada imagem, e aí a resposta é `null`.
Future<String?> renderVideo(
  Playback playback,
  PlaybackView view,
  VideoExport video, {
  OriginalVoice? original,
  required int height,
  required int fps,
  required void Function(double) progress,
  required bool Function() cancelled,
}) async {
  final total = video.frames();
  Frame at(int i) => playback.videoScene(
    t: i / fps,
    before: NotesPainter.before,
    after: NotesPainter.after,
  );
  final renderer = VideoRenderer(
    view,
    at(0),
    original: original,
    scale: height / VideoRenderer.design.height,
  );
  final coming = Queue<Future<Uint8List>>();
  Future<void> adding = Future.value();
  try {
    for (var i = 0; i < total || coming.isNotEmpty; i++) {
      if (cancelled()) {
        await video.cancel();
        return null;
      }
      // Minimizada, a janela não desenha, e a memória das imagens já entregues só é liberada quando ela desenha.
      final scheduler = SchedulerBinding.instance;
      if (i % _breathe == 0 && !scheduler.framesEnabled) {
        scheduler.scheduleForcedFrame();
      }
      if (i < total) coming.add(renderer.shoot(at(i))..ignore());
      if (coming.length < _ahead && i < total) continue;
      final rgba = await coming.removeFirst();
      // Na ordem: a anterior já tem de ter entrado.
      await adding;
      adding = video.add(rgba: rgba)..ignore();
      progress((i + 1) / (total + _ahead));
    }
    await adding;
    return await video.finish();
  } catch (_) {
    await video.cancel();
    rethrow;
  } finally {
    renderer.dispose();
  }
}
