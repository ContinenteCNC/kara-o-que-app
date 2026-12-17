import 'package:material_ui/material_ui.dart';

import 'src/rust/api.dart';
import 'theme.dart';

/// Desenha a tela no tamanho do protótipo e amplia ou reduz para a janela: na TV a letra cresce junto.
class StageScale extends StatelessWidget {
  const StageScale({super.key, required this.child});

  final Widget child;

  static const _design = Size(1280, 760);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.biggest.isEmpty) return const SizedBox();
      final w = box.maxWidth / _design.width;
      final h = box.maxHeight / _design.height;
      final size = box.biggest / (w < h ? w : h);
      return FittedBox(
        fit: BoxFit.fill,
        child: SizedBox.fromSize(
          size: size,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(size: size),
            child: child,
          ),
        ),
      );
    },
  );
}

/// Fundo com as luzes do palco.
class Glow extends StatelessWidget {
  const Glow({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: const Alignment(.7, -1.2),
        radius: 1.1,
        colors: [Palco.coral.withValues(alpha: .10), Colors.transparent],
        stops: const [0, .7],
      ),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-.8, 1.2),
          radius: .9,
          colors: [Palco.amber.withValues(alpha: .06), Colors.transparent],
          stops: const [0, .7],
        ),
      ),
      child: child,
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Palco.panel,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Palco.veil(.07)),
    ),
    child: child,
  );
}

/// Contorno coral em volta do que está com o foco do teclado.
class FocusRing extends StatelessWidget {
  const FocusRing({
    super.key,
    required this.on,
    required this.radius,
    required this.child,
  });

  final bool on;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: on ? _RingPainter(radius) : null,
    child: child,
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.radius);

  final double radius;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      (Offset.zero & size).inflate(4.5),
      Radius.circular(radius + 4.5),
    ),
    Paint()
      ..color = Palco.coral
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3,
  );

  @override
  bool shouldRepaint(_RingPainter old) => old.radius != radius;
}

/// Texto com a letra do atalho sublinhada.
class Mnemonic extends StatelessWidget {
  const Mnemonic(this.label, {super.key, this.letter, this.style});

  final String label;
  final String? letter;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final at = letter == null ? -1 : label.indexOf(letter!);
    if (at < 0) return Text(label, style: style);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: label.substring(0, at)),
          TextSpan(
            text: letter,
            style: const TextStyle(decoration: TextDecoration.underline),
          ),
          TextSpan(text: label.substring(at + 1)),
        ],
      ),
    );
  }
}

class StageButton extends StatefulWidget {
  const StageButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.letter,
    this.primary = false,
    this.autofocus = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Letra do atalho, sublinhada no rótulo.
  final String? letter;
  final bool primary;
  final bool autofocus;

  @override
  State<StageButton> createState() => _StageButtonState();
}

class _StageButtonState extends State<StageButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.primary ? Palco.background : Palco.text;
    return Opacity(
      opacity: widget.onPressed == null ? .45 : 1,
      child: FocusRing(
        on: _focused,
        radius: 14,
        child: Material(
          color: widget.primary ? Palco.coral : Palco.veil(.04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: widget.primary
                ? BorderSide.none
                : BorderSide(color: Palco.veil(.14)),
          ),
          child: InkWell(
            autofocus: widget.autofocus,
            borderRadius: BorderRadius.circular(14),
            onTap: widget.onPressed,
            onFocusChange: (on) => setState(() => _focused = on),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 20, color: color),
                    const SizedBox(width: 8),
                  ],
                  Mnemonic(
                    widget.label,
                    letter: widget.letter,
                    style: inter(15, weight: FontWeight.w700, color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, required this.id, this.size = 72});

  final String name;
  final int id;
  final double size;

  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    final first = words.first.characters;
    final text = words.length > 1
        ? '${first.first}${words.last.characters.first}'
        : first.take(2).toString();
    return text.toUpperCase();
  }

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: Palco.avatars[id % Palco.avatars.length],
    child: Text(
      initials(name),
      style: sora(size / 3, FontWeight.w800, color: Palco.background),
    ),
  );
}

/// Barrinhas com o volume do microfone.
class LevelBars extends StatelessWidget {
  const LevelBars(this.levelDb, {super.key});

  final double levelDb;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Nível do microfone',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 2,
      children: [
        // O volume mínimo padrão para haver voz é -50 dB.
        for (final (i, db) in const [-50, -40, -30, -20].indexed)
          Container(
            width: 4,
            height: 6.0 + 4 * i,
            decoration: BoxDecoration(
              color: levelDb > db ? Palco.good : Palco.veil(.15),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
      ],
    ),
  );
}

/// Passos até começar a cantar.
class Steps extends StatelessWidget {
  const Steps(this.current, {super.key});

  final int current;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      for (final (i, label) in const [
        'Quem vai cantar',
        'Música',
        'Antes de cantar',
      ].indexed) ...[
        if (i > 0) Container(width: 28, height: 1, color: Palco.veil(.18)),
        CircleAvatar(
          radius: 11,
          backgroundColor: i + 1 == current ? Palco.coral : Palco.raised,
          child: Text(
            '${i + 1}',
            style: inter(
              12,
              weight: FontWeight.w700,
              color: switch (i + 1 - current) {
                0 => Palco.background,
                < 0 => Palco.text,
                _ => Palco.secondary,
              },
            ),
          ),
        ),
        Text(
          label,
          style: inter(
            13,
            weight: FontWeight.w600,
            color: switch (i + 1 - current) {
              0 => Palco.coral,
              < 0 => Palco.text,
              _ => Palco.secondary,
            },
          ),
        ),
      ],
    ],
  );
}

/// Conteúdo de uma seção, com as teclas no rodapé.
class StagePage extends StatelessWidget {
  const StagePage({super.key, required this.child, required this.keys});

  final Widget child;

  /// Tecla e o que ela faz.
  final List<(String, String)> keys;

  @override
  Widget build(BuildContext context) => Glow(
    child: Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(44, 36, 44, 20),
            child: child,
          ),
        ),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 44),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: Palco.veil(.06))),
          ),
          child: KeyHints(keys),
        ),
      ],
    ),
  );
}

class KeyHints extends StatelessWidget {
  const KeyHints(this.keys, {super.key});

  final List<(String, String)> keys;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 22,
    children: [
      for (final (key, action) in keys)
        Row(
          spacing: 6,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: Palco.raised,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Palco.veil(.12)),
              ),
              child: Text(
                key,
                style: inter(11, weight: FontWeight.w600, color: Palco.text),
              ),
            ),
            Text(action, style: inter(12, color: Palco.secondary)),
          ],
        ),
    ],
  );
}

/// Aviso no meio da tela: carregando, vazio ou erro.
class Notice extends StatelessWidget {
  const Notice(
    this.title, {
    super.key,
    this.detail,
    this.busy = false,
    this.action,
  });

  final String title;
  final String? detail;
  final bool busy;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          if (busy) const CircularProgressIndicator(color: Palco.coral),
          Text(
            title,
            textAlign: TextAlign.center,
            style: sora(22, FontWeight.w700, color: Palco.text),
          ),
          if (detail != null)
            Text(
              detail!,
              textAlign: TextAlign.center,
              style: inter(15, color: Palco.secondary),
            ),
          ?action,
        ],
      ),
    ),
  );
}

/// O que aconteceu e o que fazer.
(String, String) problemText(Object error) {
  if (error is! AppError) return ('Algo deu errado', '$error');
  final detail = error.detail;
  return switch (error.problem) {
    Problem.noMicrophone => (
      'Nenhum microfone encontrado',
      'Ligue o microfone e tente de novo.',
    ),
    Problem.noOutput => (
      'Nenhuma saída de som encontrada',
      'Ligue o fone ou a caixa de som e tente de novo.',
    ),
    Problem.audioDevice => (
      'O microfone ou a saída de som não abriu',
      'Feche outros programas que possam estar usando o áudio e tente de novo. ($detail)',
    ),
    Problem.brokenSong => (
      'Não consegui ler o arquivo desta música',
      detail == null
          ? 'O .txt dela não abriu ou não está no formato do UltraStar.'
          : 'Há um erro na linha $detail do .txt dela.',
    ),
    Problem.musicMissing => (
      'O áudio desta música não está na pasta',
      'O .txt indica um arquivo que não existe ao lado dele.',
    ),
    Problem.musicUnreadable => (
      'Não consegui abrir o áudio desta música',
      'O arquivo pode estar corrompido ou num formato que não conheço. ($detail)',
    ),
    Problem.emptyName => ('Falta o nome', 'Digite um nome para o cantor.'),
    Problem.newerDatabase => (
      'Seus dados são de uma versão mais nova',
      'Atualize o Kara-o-que? para abrir.',
    ),
    Problem.nothingToImport => (
      'Não achei os dados do Karaokê 1.x',
      'O programa antigo não deixou dados neste computador.',
    ),
    Problem.storage => (
      'Não consegui guardar ou ler os dados',
      'Confira o espaço livre no disco. ($detail)',
    ),
  };
}
