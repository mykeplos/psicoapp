import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Etiqueta redondeada pequeña (ej. "Clínica", "Básico").
class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.background, this.foreground});

  final String label;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background ?? c.track,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: foreground ?? c.ink2,
        ),
      ),
    );
  }
}

/// Barra de progreso delgada y redondeada.
class ProgressLine extends StatelessWidget {
  const ProgressLine(this.value, {super.key, this.color, this.height = 6});

  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value,
        minHeight: height,
        backgroundColor: c.track,
        color: color ?? c.primary,
      ),
    );
  }
}

/// Anillo de progreso con el porcentaje al centro.
class ProgressRing extends StatelessWidget {
  const ProgressRing(this.value, {super.key, this.size = 74});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: value,
                strokeWidth: 7,
                strokeCap: StrokeCap.round,
                backgroundColor: c.track,
                color: value >= 1 ? c.ok : c.primary,
              ),
              Center(
                child: Text(
                  '${(value * 100).round()}%',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontFamily: 'Sora',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Formatea minutos como "45 min" o "1 h 18 min".
String formatMinutes(int minutes) {
  if (minutes < 60) return '$minutes min';
  final h = minutes ~/ 60, m = minutes % 60;
  return m == 0 ? '$h h' : '$h h $m min';
}
