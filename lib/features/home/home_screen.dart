import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../../core/content/models.dart';
import '../../core/widgets/common.dart';
import '../authors/author_portrait.dart';
import '../authors/author_screen.dart';
import '../modules/lesson_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/settings.dart';
import '../modules/module_screen.dart';
import '../progress/heatmap.dart';
import '../progress/progress.dart';
import '../progress/streak.dart';
import '../progress/streak_screen.dart';
import '../quiz/practice_cards.dart';
import '../schedule/agenda_view.dart';
import '../search/search_screen.dart';
import '../schedule/career.dart';

/// Pantalla de inicio: continuar, racha, errores, números, figura del día
/// y módulos recomendados.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Módulo y lección para continuar: primero uno empezado, si no, el
  /// primero con lecciones pendientes.
  static (Module, Lesson)? continueTarget(
    List<Module> modules,
    Progress progress,
  ) {
    for (final m in modules) {
      final l = progress.nextLesson(m);
      if (l != null && progress.isStarted(m)) return (m, l);
    }
    for (final m in modules) {
      final l = progress.nextLesson(m);
      if (l != null) return (m, l);
    }
    return null;
  }

  /// Autor del día: cambia cada día y es el mismo durante todo el día.
  static Author authorOfDay(List<Author> authors, DateTime today) {
    final key = today.year * 10000 + today.month * 100 + today.day;
    return authors[key % authors.length];
  }

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final progress = ProgressScope.of(context);
    final settings = SettingsScope.of(context);
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final today = progress.now();
    final target = continueTarget(content.modules, progress);
    final doneModules = content.modules.where(progress.isCompleted).length;
    final finals = [
      for (final m in content.modules)
        if (progress.finalQuiz(m) case final r?) r.bestScore,
    ];
    final avgFinal = finals.isEmpty
        ? null
        : (finals.reduce((a, b) => a + b) / finals.length).round();
    final recommended = content.modules
        .where((m) => !progress.isStarted(m) && m != target?.$1)
        .take(2)
        .toList();

    void openModule(Module m) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ModuleScreen(moduleId: m.id)),
    );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_capitalize(longDate(today)), style: text.bodySmall),
                    Text(
                      settings.name.isEmpty
                          ? 'Hola 👋'
                          : 'Hola, ${settings.firstName}',
                      style: text.headlineSmall,
                    ),
                    if (settings.name.isEmpty)
                      GestureDetector(
                        onTap: () => ProfileScreen.editName(context),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            '¿Cómo te llamas? Toca para escribir tu nombre',
                            style: text.bodySmall?.copyWith(
                              color: c.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SearchButton(),
              _StreakPill(
                streak: progress.currentStreak,
                on: progress.activeToday,
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (target case (final module, final lesson))
            _ContinueCard(module: module, lesson: lesson)
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.okSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                spacing: 12,
                children: [
                  Icon(Icons.emoji_events_rounded, size: 30, color: c.ok),
                  Expanded(
                    child: Text(
                      'Terminaste todas las lecciones. Revisa los quizzes '
                      'pendientes en Módulos.',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: c.ok,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const _TodayCard(),
          const SizedBox(height: 14),
          const _StreakCard(),
          if (progress.mistakes.isNotEmpty) ...[
            const SizedBox(height: 14),
            const MistakesCard(),
          ],
          const SizedBox(height: 14),
          IntrinsicHeight(
            child: Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatTile(
                  value: '$doneModules/${content.modules.length}',
                  label: 'Módulos listos',
                ),
                StatTile(
                  value: '${progress.completedLessonCount}',
                  label: 'Lecciones vistas',
                ),
                StatTile(
                  value: avgFinal == null ? '–' : '$avgFinal %',
                  label: 'Prom. quizzes',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Builder(
            builder: (context) {
              final author = authorOfDay(content.authors, today);
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => openAuthor(context, author.id),
                  child: _AuthorOfDayCard(author: author),
                ),
              );
            },
          ),
          if (recommended.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text('Recomendado para ti', style: text.titleMedium),
            const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  for (final m in recommended)
                    Expanded(
                      child: _RecommendedCard(
                        module: m,
                        onTap: () => openModule(m),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.streak, required this.on});

  final int streak;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Semantics(
      label: 'Racha: ${daysLabel(streak)}',
      button: true,
      child: Material(
        color: on ? c.amberSoft : c.track,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const StreakScreen())),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 18,
                  color: on ? const Color(0xFFE8912D) : c.muted,
                ),
                Text(
                  '$streak',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: on ? c.amberInk : c.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.module, required this.lesson});

  final Module module;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final c = AppColors.of(context);
    final started = progress.isStarted(module);
    final value = progress.moduleProgress(module);
    const white = Colors.white;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.hero,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            top: -60,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text(
                  (started ? 'Continúa donde quedaste' : 'Empieza aquí')
                      .toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: Colors.white70,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      module.title,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: white,
                      ),
                    ),
                    Text(
                      'Lección ${module.lessons.indexOf(lesson) + 1} · '
                      '${lesson.title}',
                      style: const TextStyle(fontSize: 13, color: white),
                    ),
                  ],
                ),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: value,
                          minHeight: 6,
                          color: white,
                          backgroundColor: white.withValues(alpha: 0.28),
                        ),
                      ),
                    ),
                    Text(
                      '${(value * 100).round()} %',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: white,
                      ),
                    ),
                  ],
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: white,
                    foregroundColor: const Color(0xFF0B6FB0),
                    minimumSize: const Size.fromHeight(46),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => LessonScreen(
                        moduleId: module.id,
                        lessonId: lesson.id,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(started ? 'Continuar lección' : 'Comenzar'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard();

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final streak = progress.currentStreak;
    final today = progress.activeToday;
    final message = streak == 0
        ? 'Haz tu primer quiz para iniciar tu racha.'
        : today
        ? '¡Racha asegurada por hoy! Cada quiz extra suma a tu constancia.'
        : 'Haz un quiz hoy para mantener tu racha de ${daysLabel(streak)}.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const StreakScreen()),
              ),
              child: Row(
                spacing: 12,
                children: [
                  StreakFlame(on: today),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text('RACHA SOSTENIDA', style: text.labelMedium),
                        Text(
                          daysLabel(streak),
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.muted),
                ],
              ),
            ),
            ActivityHeatmap(
              counts: progress.activityByDay,
              today: progress.now(),
            ),
            Text(message, style: text.bodySmall),
            FilledButton.icon(
              onPressed: () => startDailyQuiz(context),
              icon: const Icon(Icons.bolt_rounded),
              label: const Text('Quiz del día'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthorOfDayCard extends StatelessWidget {
  const _AuthorOfDayCard({required this.author});

  final Author author;

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final school = content.school(author.schoolId);
    final accent = AccentColors.of(context, school.color);
    final concept = author.concepts.isEmpty ? null : author.concepts.first;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          AuthorPortrait(author: author, size: 52),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text('FIGURA DEL DÍA', style: text.labelMedium),
                Text(
                  author.name,
                  style: text.titleMedium?.copyWith(fontSize: 15),
                ),
                Text(
                  author.years,
                  style: text.bodySmall?.copyWith(fontSize: 12),
                ),
                if (concept != null)
                  Text(
                    '${concept.term}: ${concept.definition}',
                    style: TextStyle(fontSize: 13, height: 1.4, color: c.ink2),
                  ),
                const SizedBox(height: 2),
                Tag(
                  school.name,
                  background: accent.background,
                  foreground: accent.foreground,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendedCard extends StatelessWidget {
  const _RecommendedCard({required this.module, required this.onTap});

  final Module module;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final category = content.category(module.categoryId);
    final accent = AccentColors.of(context, category.color);

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  module.code,
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accent.foreground,
                  ),
                ),
              ),
              Text(
                module.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              Text(
                '${module.lessons.length} lecciones · ${category.name}',
                style: TextStyle(fontSize: 12, color: c.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hoy: clase actual o siguiente y evaluaciones de los próximos 7 días.
/// No se muestra si no hay nada que contar.
class _TodayCard extends StatelessWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context) {
    final career = CareerScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final (:current, :next) = career.nowNext();
    final block = current ?? next;
    final evaluations = career.upcomingEvaluations(days: 7).take(2).toList();
    if (block == null && evaluations.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text('HOY', style: text.labelMedium),
              if (block != null)
                Row(
                  spacing: 12,
                  children: [
                    Icon(Icons.class_rounded, color: c.primary),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            current != null ? 'Ahora' : 'Siguiente clase',
                            style: text.bodySmall?.copyWith(fontSize: 12),
                          ),
                          Text(block.course, style: text.titleSmall),
                        ],
                      ),
                    ),
                    Text(
                      '${block.start}–${block.end}',
                      style: text.labelLarge?.copyWith(color: c.primary),
                    ),
                  ],
                ),
              for (final e in evaluations)
                Row(
                  spacing: 12,
                  children: [
                    Icon(
                      e.type == EventType.exam
                          ? Icons.edit_note_rounded
                          : Icons.assignment_turned_in_rounded,
                      color: AccentColors.of(context, e.type.color).foreground,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            e.type.label,
                            style: text.bodySmall?.copyWith(fontSize: 12),
                          ),
                          Text(e.title, style: text.titleSmall),
                        ],
                      ),
                    ),
                    Text(
                      daysUntil(career.now(), e.start),
                      style: text.labelLarge?.copyWith(color: c.primary),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
