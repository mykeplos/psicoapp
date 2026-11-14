import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../../core/content/models.dart';
import '../../core/widgets/common.dart';
import '../progress/progress.dart';

/// Fila de la lista de módulos: código, título, datos y avance.
class ModuleCard extends StatelessWidget {
  const ModuleCard({super.key, required this.module, required this.onTap});

  final Module module;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final progress = ProgressScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    final category = content.category(module.categoryId);
    final accent = AccentColors.of(context, category.color);
    final value = progress.moduleProgress(module);
    final done = progress.isCompleted(module);

    final (status, statusColor) = done
        ? ('Completado', c.ok)
        : progress.allLessonsDone(module)
        ? ('Falta quiz', c.amberInk)
        : !progress.isStarted(module)
        ? ('Nuevo', AccentColors.of(context, 'indigo').foreground)
        : ('${(value * 100).round()} %', c.muted);

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            spacing: 14,
            children: [
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: done ? c.okSoft : accent.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: done
                    ? Icon(Icons.check_rounded, color: c.ok)
                    : Text(
                        module.code,
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: accent.foreground,
                        ),
                      ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 5,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Expanded(
                          child: Text(
                            module.title,
                            style: text.titleMedium?.copyWith(
                              fontSize: 15,
                              height: 1.25,
                            ),
                          ),
                        ),
                        Text(
                          status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${category.name} · ${module.lessons.length} lecciones'
                      ' · ${content.level(module.levelId).name}',
                      style: text.bodySmall?.copyWith(fontSize: 12),
                    ),
                    ProgressLine(value, color: done ? c.ok : null),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
