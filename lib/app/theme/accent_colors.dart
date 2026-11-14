import 'package:material_ui/material_ui.dart';

/// Par de colores de acento: fondo suave y color de texto/ícono.
typedef Accent = ({Color background, Color foreground});

/// Colores de acento del prototipo, usados por categorías y escuelas.
///
/// Los nombres ("blue", "rose", "teal"...) son los que aparecen en el campo
/// `color` de assets/data/categories.json y schools.json.
abstract final class AccentColors {
  static const Map<String, (int, int)> _light = {
    'blue': (0xFFDDF1FC, 0xFF0B5A8C),
    'rose': (0xFFFCE4EC, 0xFF8E2453),
    'teal': (0xFFD5F2EF, 0xFF0B6B66),
    'slate': (0xFFE5E9F0, 0xFF334155),
    'violet': (0xFFEEE5FF, 0xFF5B2DA8),
    'coral': (0xFFFFE4DA, 0xFF9A3412),
    'plum': (0xFFF6E0F3, 0xFF7A1F6E),
    'sand': (0xFFF3ECD9, 0xFF6B5418),
    'lime': (0xFFE8F5D0, 0xFF3F5D0B),
    'green': (0xFFD9F5EC, 0xFF0B6B4F),
    'indigo': (0xFFE6E9FF, 0xFF2B3A9E),
    'amber': (0xFFFFF1D6, 0xFF7A4B00),
    'gray': (0xFFE6F0F7, 0xFF33526B),
  };

  static const Map<String, (int, int)> _dark = {
    'blue': (0xFF123349, 0xFFA6DCF8),
    'rose': (0xFF44192B, 0xFFF7B6CE),
    'teal': (0xFF0E3B38, 0xFF8FE3DA),
    'slate': (0xFF243140, 0xFFCBD5E1),
    'violet': (0xFF2E2150, 0xFFD4C2FF),
    'coral': (0xFF45231A, 0xFFFDBA9E),
    'plum': (0xFF3F1B3A, 0xFFF1B7E7),
    'sand': (0xFF3A3120, 0xFFEBD9A6),
    'lime': (0xFF28361A, 0xFFC9EA92),
    'green': (0xFF0F3B30, 0xFF8EE6C6),
    'indigo': (0xFF232A5A, 0xFFC3CAFF),
    'amber': (0xFF3D2E0E, 0xFFF5CD7A),
    'gray': (0xFF1E3344, 0xFFB4C8D8),
  };

  /// Colores para [name] según el tema activo. Si el nombre no existe,
  /// usa "gray".
  static Accent of(BuildContext context, String name) {
    final table = Theme.of(context).brightness == Brightness.dark
        ? _dark
        : _light;
    final (bg, fg) = table[name] ?? table['gray']!;
    return (background: Color(bg), foreground: Color(fg));
  }
}
