import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tema visual de la app, basado en el prototipo.
///
/// - Títulos con Sora, texto con Plus Jakarta Sans.
/// - Tarjetas y botones con bordes muy redondeados.
abstract final class AppTheme {
  static const displayFont = 'Sora';
  static const bodyFont = 'PlusJakartaSans';

  static ThemeData light() => _build(AppColors.light, Brightness.light);
  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.soft,
      onPrimaryContainer: c.softInk,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      secondaryContainer: c.soft,
      onSecondaryContainer: c.softInk,
      error: c.danger,
      onError: brightness == Brightness.dark ? c.background : Colors.white,
      errorContainer: c.dangerSoft,
      onErrorContainer: c.danger,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.muted,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.surfaceAlt,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surface,
      surfaceContainerHighest: c.track,
      outline: c.line,
      outlineVariant: c.line,
    );

    final text = _textTheme(c);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      fontFamily: bodyFont,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.soft,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? c.primary : c.muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: bodyFont,
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
            color: states.contains(WidgetState.selected) ? c.primary : c.muted,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1),
    );
  }

  static TextTheme _textTheme(AppColors c) {
    TextStyle display(double size, FontWeight weight) => TextStyle(
      fontFamily: displayFont,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: -0.02 * size,
      color: c.ink,
    );
    TextStyle body(double size, FontWeight weight, {Color? color}) => TextStyle(
      fontFamily: bodyFont,
      fontSize: size,
      fontWeight: weight,
      color: color ?? c.ink,
    );

    return TextTheme(
      displaySmall: display(32, FontWeight.w700),
      headlineMedium: display(28, FontWeight.w700),
      headlineSmall: display(26, FontWeight.w700),
      titleLarge: display(20, FontWeight.w600),
      titleMedium: body(16, FontWeight.w700),
      titleSmall: body(14, FontWeight.w700),
      bodyLarge: body(16, FontWeight.w400),
      bodyMedium: body(15, FontWeight.w400),
      bodySmall: body(13, FontWeight.w500, color: c.muted),
      labelLarge: body(14, FontWeight.w700),
      labelMedium: body(12, FontWeight.w700, color: c.muted),
      labelSmall: body(11, FontWeight.w700, color: c.muted),
    );
  }
}
