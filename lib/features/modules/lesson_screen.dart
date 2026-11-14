import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../../core/widgets/common.dart';
import '../progress/progress.dart';
import 'reference_card.dart';

/// Una lección: resumen, puntos clave, referencias y botón para completarla.
class LessonScreen extends StatelessWidget {
  const LessonScreen({
    super.key,
    required this.moduleId,
    required this.lessonId,
  });

  final String moduleId;
  final String lessonId;

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final progress = ProgressScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    final module = content.module(moduleId);
    final index = module.lessons.indexWhere((l) => l.id == lessonId);
    final lesson = module.lessons[index];
    final done = progress.isLessonDone(lesson.id);
    final hasNext = index + 1 < module.lessons.length;
    final total = module.lessons.length;

    void goNext() {
      if (hasNext) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => LessonScreen(
              moduleId: moduleId,
              lessonId: module.lessons[index + 1].id,
            ),
          ),
        );
      } else {
        Navigator.of(context).pop();
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Cerrar lección',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          module.title,
          style: text.titleSmall?.copyWith(fontSize: 15),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          ProgressLine((index + (done ? 1 : 0)) / total),
          const SizedBox(height: 18),
          Text(
            'LECCIÓN ${index + 1} DE $total · ${lesson.minutes} MIN',
            style: text.labelMedium?.copyWith(letterSpacing: 0.7),
          ),
          const SizedBox(height: 8),
          Text(lesson.title, style: text.headlineSmall),
          const SizedBox(height: 16),
          Text(lesson.summary, style: text.bodyLarge?.copyWith(height: 1.6)),
          const SizedBox(height: 22),
          Text('Puntos clave', style: text.titleMedium),
          const SizedBox(height: 10),
          for (final (i, point) in lesson.keyPoints.indexed) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: c.soft,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.softInk,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      point,
                      style: text.bodyMedium?.copyWith(height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (lesson.referenceIds.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Para profundizar', style: text.titleMedium),
            const SizedBox(height: 10),
            for (final id in lesson.referenceIds) ...[
              ReferenceCard(content.reference(id), compact: true),
              const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.amberSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Icon(Icons.lightbulb_outline_rounded, color: c.amberInk),
                Expanded(
                  child: Text(
                    'Consejo: explica estos puntos en voz alta, con tus '
                    'propias palabras, antes de marcar la lección como '
                    'completada.',
                    style: TextStyle(
                      color: c.amberInk,
                      height: 1.45,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: done
                ? FilledButton(
                    onPressed: goNext,
                    child: Text(
                      hasNext ? 'Siguiente lección' : 'Volver al módulo',
                    ),
                  )
                : FilledButton.icon(
                    onPressed: () => progress.completeLesson(lesson.id),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Marcar como completada'),
                  ),
          ),
        ),
      ),
    );
  }
}
