import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../../core/content/models.dart';
import '../../core/widgets/common.dart';
import '../progress/progress.dart';
import '../quiz/quiz_engine.dart';
import '../quiz/quiz_screen.dart';
import '../quiz/quiz_session.dart';
import 'lesson_screen.dart';
import 'reference_card.dart';

enum _ModuleTab { lessons, references, evaluation }

/// Detalle de un módulo: encabezado con avance y pestañas
/// Lecciones / Bibliografía / Evaluación.
class ModuleScreen extends StatefulWidget {
  const ModuleScreen({super.key, required this.moduleId});

  final String moduleId;

  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  _ModuleTab _tab = _ModuleTab.lessons;

  void _openLesson(Module module, Lesson lesson) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(moduleId: module.id, lessonId: lesson.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final progress = ProgressScope.of(context);
    final c = AppColors.of(context);
    final module = content.module(widget.moduleId);
    final next = progress.nextLesson(module);

    final Widget body = switch (_tab) {
      _ModuleTab.lessons => _LessonList(
        module: module,
        onOpen: (l) => _openLesson(module, l),
      ),
      _ModuleTab.references => Column(
        spacing: 8,
        children: [
          for (final id in module.referenceIds)
            ReferenceCard(content.reference(id)),
        ],
      ),
      _ModuleTab.evaluation => _EvaluationInfo(module: module),
    };

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(module: module),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                SegmentedButton<_ModuleTab>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: _ModuleTab.lessons,
                      label: Text('Lecciones'),
                    ),
                    ButtonSegment(
                      value: _ModuleTab.references,
                      label: Text('Bibliografía'),
                    ),
                    ButtonSegment(
                      value: _ModuleTab.evaluation,
                      label: Text('Evaluación'),
                    ),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (s) => setState(() => _tab = s.first),
                ),
                body,
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomAction(
        caption: next == null
            ? 'Lecciones completas'
            : progress.isStarted(module)
            ? 'Siguiente'
            : 'Primera lección',
        title: next != null
            ? 'Lección ${module.lessons.indexOf(next) + 1} · '
                  '${next.minutes} min'
            : progress.canTakeFinal(module)
            ? 'Quiz final'
            : progress.isCompleted(module)
            ? 'Módulo completado'
            : 'Repasar desde el inicio',
        label: next != null
            ? (progress.isStarted(module) ? 'Continuar' : 'Comenzar')
            : progress.canTakeFinal(module)
            ? 'Rendir quiz'
            : 'Repasar',
        onPressed: next == null && progress.canTakeFinal(module)
            ? () => QuizScreen.open(
                context,
                QuizSession.finalExam(content, module),
                again: () => QuizSession.finalExam(content, module),
              )
            : () => _openLesson(module, next ?? module.lessons.first),
        background: c.surface,
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.module});

  final Module module;

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final progress = ProgressScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final category = content.category(module.categoryId);

    return Container(
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -50,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(color: c.soft2, shape: BoxShape.circle),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  IconButton.filled(
                    tooltip: 'Volver',
                    style: IconButton.styleFrom(
                      backgroundColor: c.surface,
                      foregroundColor: c.ink,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Row(
                    spacing: 16,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [
                            Wrap(
                              spacing: 6,
                              children: [
                                Tag(
                                  category.name,
                                  background: c.surface,
                                  foreground: c.softInk,
                                ),
                                Tag(
                                  content.level(module.levelId).name,
                                  background: c.surface,
                                  foreground: c.softInk,
                                ),
                              ],
                            ),
                            Text(
                              module.title,
                              style: text.headlineSmall?.copyWith(
                                fontSize: 24,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              '${module.lessons.length} lecciones · '
                              '${formatMinutes(module.totalMinutes)}',
                              style: text.bodySmall?.copyWith(color: c.ink2),
                            ),
                          ],
                        ),
                      ),
                      ProgressRing(progress.moduleProgress(module)),
                    ],
                  ),
                  Text(
                    module.description,
                    style: text.bodyMedium?.copyWith(
                      fontSize: 14,
                      height: 1.45,
                      color: c.ink2,
                    ),
                  ),
                  if (module.authorIds.isNotEmpty)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      child: Row(
                        spacing: 8,
                        children: [
                          for (final id in module.authorIds)
                            _AuthorChip(author: content.author(id)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthorChip extends StatelessWidget {
  const _AuthorChip({required this.author});

  final Author author;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final school = ContentScope.of(context).school(author.schoolId);
    final accent = AccentColors.of(context, school.color);
    final initials = author.name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0])
        .take(2)
        .join();

    return Container(
      height: 36,
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        spacing: 8,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: accent.background,
            child: Text(
              initials,
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: accent.foreground,
              ),
            ),
          ),
          Text(
            author.name,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _LessonList extends StatelessWidget {
  const _LessonList({required this.module, required this.onOpen});

  final Module module;
  final ValueChanged<Lesson> onOpen;

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final next = progress.nextLesson(module);

    return Column(
      spacing: 8,
      children: [
        for (final (i, lesson) in module.lessons.indexed)
          Builder(
            builder: (context) {
              final done = progress.isLessonDone(lesson.id);
              final current = next?.id == lesson.id;
              final (bg, fg, icon) = done
                  ? (c.okSoft, c.ok, Icons.check_rounded)
                  : current
                  ? (c.primary, c.onPrimary, Icons.play_arrow_rounded)
                  : (c.track, c.muted, Icons.circle_outlined);

              return Material(
                color: c.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: current
                      ? BorderSide(color: c.primary, width: 1.5)
                      : BorderSide.none,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onOpen(lesson),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      spacing: 12,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: bg,
                          child: Icon(icon, size: 18, color: fg),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                '${i + 1}. ${lesson.title}',
                                style: text.titleSmall,
                              ),
                              Text(
                                '${lesson.minutes} min'
                                '${done
                                    ? ' · Completada'
                                    : current
                                    ? ' · Siguiente'
                                    : ''}',
                                style: text.bodySmall?.copyWith(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _EvaluationInfo extends StatelessWidget {
  const _EvaluationInfo({required this.module});

  final Module module;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final content = ContentScope.of(context);
    final progress = ProgressScope.of(context);
    final quiz = content.quizFor(module.id);
    final types = {for (final q in quiz) q.type};
    final record = progress.finalQuiz(module);
    final left = progress.attemptsLeft(module);

    final (status, statusBg, statusFg) = progress.passedFinal(module)
        ? ('Aprobado · ${record!.bestScore} %', c.okSoft, c.ok)
        : !progress.allLessonsDone(module)
        ? ('Bloqueado', c.track, c.ink2)
        : left <= 0
        ? ('Sin intentos · ${record?.bestScore ?? 0} %', c.dangerSoft, c.danger)
        : ('Disponible', c.soft, c.softInk);

    Future<void> startReview() async {
      final difficulty = await showDifficultySheet(
        context,
        'Repaso · ${module.title}',
      );
      if (difficulty == null || !context.mounted) return;
      await QuizScreen.open(
        context,
        QuizSession.review(content, module, difficulty),
        again: () => QuizSession.review(content, module, difficulty),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text('EVALUACIÓN DEL MÓDULO', style: text.labelMedium),
            Text('Quiz final · 8 preguntas', style: text.titleLarge),
            Text(
              'Se eligen al azar de un banco de ${quiz.length} preguntas. '
              'Se habilita al completar las ${module.lessons.length} '
              'lecciones. Necesitas $passScore % para aprobar y tienes '
              '$maxFinalAttempts intentos.',
              style: text.bodySmall?.copyWith(height: 1.45),
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in types)
                  Tag(t.label, background: c.soft, foreground: c.softInk),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Tag(status, background: statusBg, foreground: statusFg),
                Tag('Intentos restantes: ${left.clamp(0, maxFinalAttempts)}'),
              ],
            ),
            if (progress.canTakeFinal(module))
              FilledButton(
                onPressed: () => QuizScreen.open(
                  context,
                  QuizSession.finalExam(content, module),
                  again: () => QuizSession.finalExam(content, module),
                ),
                child: const Text('Comenzar quiz'),
              ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: startReview,
              icon: const Icon(Icons.bolt_rounded),
              label: const Text('Hacer un repaso'),
            ),
            Text(
              'El repaso no gasta intentos: puedes hacerlo cuando quieras.',
              style: text.bodySmall?.copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Barra inferior con texto a la izquierda y botón a la derecha.
class _BottomAction extends StatelessWidget {
  const _BottomAction({
    required this.caption,
    required this.title,
    required this.label,
    required this.onPressed,
    required this.background,
  });

  final String caption;
  final String title;
  final String label;
  final VoidCallback onPressed;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            spacing: 14,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2,
                  children: [
                    Text(
                      caption,
                      style: text.bodySmall?.copyWith(fontSize: 12),
                    ),
                    Text(title, style: text.titleSmall),
                  ],
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                ),
                onPressed: onPressed,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
