import 'package:material_ui/material_ui.dart';

/// Paleta tomada del prototipo "PsicoAPP Estudiantes".
///
/// Cada color tiene su versión clara y oscura, igual que las variables CSS
/// del prototipo (`--primary`, `--bg`, `--ink`, etc.).
class AppColors {
  const AppColors._({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.ink2,
    required this.muted,
    required this.line,
    required this.primary,
    required this.onPrimary,
    required this.soft,
    required this.softInk,
    required this.soft2,
    required this.track,
    required this.ok,
    required this.okSoft,
    required this.danger,
    required this.dangerSoft,
    required this.amberSoft,
    required this.amberInk,
    required this.hero,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color ink2;
  final Color muted;
  final Color line;
  final Color primary;
  final Color onPrimary;
  final Color soft;
  final Color softInk;
  final Color soft2;
  final Color track;
  final Color ok;
  final Color okSoft;
  final Color danger;
  final Color dangerSoft;
  final Color amberSoft;
  final Color amberInk;
  final Color hero;

  static const light = AppColors._(
    background: Color(0xFFF3F8FC),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF8FBFD),
    ink: Color(0xFF0F2233),
    ink2: Color(0xFF33526B),
    muted: Color(0xFF587089),
    line: Color(0xFFDCE8F2),
    primary: Color(0xFF0B6FB0),
    onPrimary: Color(0xFFFFFFFF),
    soft: Color(0xFFDDF1FC),
    softInk: Color(0xFF0B5A8C),
    soft2: Color(0xFFBFE6FA),
    track: Color(0xFFE6F0F7),
    ok: Color(0xFF1A9B72),
    okSoft: Color(0xFFD9F5EC),
    danger: Color(0xFFB3261E),
    dangerSoft: Color(0xFFFBE3E0),
    amberSoft: Color(0xFFFFF1D6),
    amberInk: Color(0xFF7A4B00),
    hero: Color(0xFF0B6FB0),
  );

  static const dark = AppColors._(
    background: Color(0xFF0A1620),
    surface: Color(0xFF12212D),
    surfaceAlt: Color(0xFF0F1C27),
    ink: Color(0xFFE6F0F7),
    ink2: Color(0xFFB4C8D8),
    muted: Color(0xFF93A9BD),
    line: Color(0xFF233A4C),
    primary: Color(0xFF5BB8F0),
    onPrimary: Color(0xFF06233A),
    soft: Color(0xFF123349),
    softInk: Color(0xFFA6DCF8),
    soft2: Color(0xFF1A4A66),
    track: Color(0xFF1E3344),
    ok: Color(0xFF3CC49A),
    okSoft: Color(0xFF0F3B30),
    danger: Color(0xFFFF8A80),
    dangerSoft: Color(0xFF43201D),
    amberSoft: Color(0xFF3D2E0E),
    amberInk: Color(0xFFF5CD7A),
    hero: Color(0xFF0F4F7D),
  );

  /// Colores del tema activo (claro u oscuro).
  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}
