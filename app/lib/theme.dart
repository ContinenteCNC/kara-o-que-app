import 'package:material_ui/material_ui.dart';

/// Cores do tema Palco.
abstract final class Palco {
  static const background = Color(0xFF0E1424);
  static const surface = Color(0xFF161E33);
  static const panel = Color(0xB8161E33);
  static const raised = Color(0xFF1F2944);
  static const text = Color(0xFFF4F1EA);
  static const secondary = Color(0xFF9AA3B8);
  static const dim = Color(0xFF6E7891);
  static const coral = Color(0xFFFF6B4A);
  static const amber = Color(0xFFFFB547);
  static const turquoise = Color(0xFF2EC4B6);
  static const good = Color(0xFF4ADE80);
  static const bad = Color(0xFFF43F5E);
  static const note = Color(0xFF5B6A8C);
  static const avatars = [
    coral,
    amber,
    turquoise,
    Color(0xFFA78BFA),
    Color(0xFF60A5FA),
  ];

  /// Branco quase transparente, para linhas e fundos de botão.
  static Color veil(double opacity) => Colors.white.withValues(alpha: opacity);
}

TextStyle sora(double size, FontWeight weight, {Color? color}) => TextStyle(
  fontFamily: 'Sora',
  fontSize: size,
  fontWeight: weight,
  letterSpacing: size >= 26 ? -size * .01 : 0,
  color: color,
);

TextStyle inter(
  double size, {
  FontWeight weight = FontWeight.w500,
  Color? color,
}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  fontWeight: weight,
  letterSpacing: 0,
  color: color,
);

ThemeData palcoTheme() => ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'Inter',
  scaffoldBackgroundColor: Palco.background,
  colorScheme: const ColorScheme.dark(
    primary: Palco.coral,
    onPrimary: Palco.background,
    surface: Palco.surface,
    onSurface: Palco.text,
    error: Palco.bad,
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: Palco.raised,
    contentTextStyle: inter(14, color: Palco.text),
    behavior: SnackBarBehavior.floating,
  ),
);

/// 8940 -> 8.940
String points(int value) {
  final digits = '$value';
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return out.toString();
}

/// 222 s -> 3:42
String clock(double seconds) {
  final s = seconds.isFinite && seconds > 0 ? seconds.floor() : 0;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

String percent(double fraction) => '${(fraction * 100).round()}%';
