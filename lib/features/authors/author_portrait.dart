import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../core/content/content_scope.dart';
import '../../core/content/models.dart';

/// Iniciales de un nombre: primera letra del primer y del último nombre.
String initialsOf(String name) {
  final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  return (parts.first[0] + (parts.length > 1 ? parts.last[0] : ''))
      .toUpperCase();
}

/// Retrato ilustrado de un autor: silueta suave con sus iniciales, en el
/// color de su escuela (no usamos fotos reales).
class AuthorPortrait extends StatelessWidget {
  const AuthorPortrait({super.key, required this.author, this.size = 56});

  final Author author;
  final double size;

  @override
  Widget build(BuildContext context) {
    final school = ContentScope.of(context).school(author.schoolId);
    final accent = AccentColors.of(context, school.color);

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: accent.background,
          shape: BoxShape.circle,
        ),
        child: CustomPaint(
          painter: _SilhouettePainter(
            accent.foreground.withValues(alpha: 0.16),
          ),
          child: Center(
            child: Text(
              initialsOf(author.name),
              style: TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                fontSize: size * 0.34,
                letterSpacing: 0.5,
                color: accent.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cabeza y hombros, como el retrato del prototipo.
class _SilhouettePainter extends CustomPainter {
  _SilhouettePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 40;
    final paint = Paint()..color = color;
    canvas.drawCircle(Offset(20 * s, 15 * s), 7 * s, paint);
    final body = Path()
      ..moveTo(6 * s, 40 * s)
      ..cubicTo(7.5 * s, 32 * s, 13 * s, 27.5 * s, 20 * s, 27.5 * s)
      ..cubicTo(27 * s, 27.5 * s, 32.5 * s, 32 * s, 34 * s, 40 * s)
      ..close();
    canvas.drawPath(body, paint);
  }

  @override
  bool shouldRepaint(_SilhouettePainter old) => old.color != color;
}
