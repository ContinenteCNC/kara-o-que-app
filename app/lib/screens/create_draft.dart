import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show TextEditingController;

import '../src/rust/api/create.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';

/// A música nova que está sendo preenchida. Vive fora da tela: sair dela e voltar continua de onde parou, e uma busca já
/// começada termina mesmo com a pessoa em outro lugar.
class SongDraft extends ChangeNotifier {
  SongDraft() {
    for (final c in _fields) {
      c.addListener(notifyListeners);
    }
  }

  static SongDraft now = SongDraft();

  final link = TextEditingController();
  final title = TextEditingController();
  final artist = TextEditingController();
  final lyrics = TextEditingController();
  late final _fields = [link, title, artist, lyrics];

  String? music;
  String? vocals;
  String? instrumental;

  /// `null` = descobrir pela letra ou pela voz.
  String? language;

  /// Pedido do dono: sempre ligado, tenha a letra vindo da internet ou não.
  bool order = true;
  double? seconds;
  FoundLyrics? _found;

  /// O que está sendo feito.
  String? busy;
  String? message;

  /// A busca não achou a letra: a tela pede para colar.
  bool notFound = false;

  bool get empty =>
      _fields.every((c) => c.text.isEmpty) && music == null && vocals == null;

  void change(VoidCallback what) {
    what();
    notifyListeners();
  }

  Future<void> work(String what, Future<void> Function() job) async {
    if (busy != null) return;
    change(() {
      busy = what;
      message = null;
    });
    try {
      await job();
    } catch (e) {
      final (title, detail) = problemText(e);
      message = [?message, '$title. $detail'].join(' ');
    }
    change(() => busy = null);
  }

  /// Título e artista do vídeo e, em seguida, a letra.
  Future<void> read() => work(tr.crReading, () async {
    final v = await readVideo(link: link.text);
    title.text = v.title;
    artist.text = v.artist;
    seconds = v.seconds;
    message = tr.crRead(v.videoTitle, clock(v.seconds));
    // A letra colada à mão fica; a que veio de outra busca, não.
    final pasted = lyrics.text.trim().isNotEmpty && lyrics.text != _found?.text;
    if (pasted || v.title.trim().isEmpty || v.artist.trim().isEmpty) return;
    lyrics.clear();
    await _search();
  });

  Future<void> search() => work(tr.crSearching, _search);

  Future<void> _search() async {
    change(() {
      busy = tr.crSearching;
      notFound = false;
    });
    final found = await findLyrics(
      artist: artist.text,
      title: title.text,
      seconds: seconds,
    );
    if (found == null) {
      notFound = true;
      return;
    }
    _found = found;
    lyrics.text = found.text;
    message = [
      ?message,
      tr.crFoundLyrics('${found.artist} - ${found.title}', found.album),
      if (seconds != null && !found.sameLength)
        tr.crOtherLength(clock(found.seconds), clock(seconds!)),
    ].join(' ');
  }

  /// A pasta da música criada, ou `null` se não deu.
  Future<String?> create() async {
    String? dir;
    await work(tr.crCreating, () async {
      final video = link.text.trim();
      // Letra mexida à mão já não é a do site.
      final from = _found?.text == lyrics.text ? _found : null;
      dir = await createSong(
        new_: NewSong(
          title: title.text,
          artist: artist.text,
          language: language,
          lyrics: lyrics.text,
          checkOrder: order,
          video: video.isEmpty ? null : video,
          music: music,
          vocals: vocals,
          instrumental: instrumental,
          lyricsArtist: from?.artist,
          lyricsTitle: from?.title,
        ),
      );
    });
    return dir;
  }
}
