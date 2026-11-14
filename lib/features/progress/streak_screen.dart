import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../quiz/quiz_screen.dart';
import '../quiz/quiz_session.dart';
import 'heatmap.dart';
import 'progress.dart';
import 'streak.dart';

/// Abre el quiz del día (pregunta la dificultad primero).
Future<void> startDailyQuiz(BuildContext context) async {
  final difficulty = await showDifficultySheet(context, 'Quiz del día');
  if (difficulty == null || !context.mounted) return;
  final content = ContentScope.of(context);
  final progress = ProgressScope.of(context);
  final started = content.modules.where(progress.isStarted).toList();
  await QuizScreen.open(
    context,
    QuizSession.daily(content, started, difficulty),
    again: () => QuizSession.daily(content, started, difficulty),
  );
}

/// Ícono de llama de la racha: encendida si hoy ya hubo actividad.
class StreakFlame extends StatelessWidget {
  const StreakFlame({super.key, required this.on, this.size = 48});

  final bool on;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: on ? c.amberSoft : c.track,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(
        Icons.local_fire_department_rounded,
        size: size * 0.55,
        color: on ? const Color(0xFFE8912D) : c.muted,
      ),
    );
  }
}

String daysLabel(int n) => '$n ${n == 1 ? 'día' : 'días'}';

/// Nombre de cada tipo de actividad para la lista de recientes.
String activityLabel(Activity a, String? moduleTitle) => switch (a.kind) {
  'finalExam' => _withModule('Quiz final', moduleTitle),
  'review' => _withModule('Repaso', moduleTitle),
  'daily' => 'Quiz del día',
  'authors' => 'Quiz de autores',
  'mistakes' => 'Repaso de errores',
  'areaPairs' => 'Términos pareados',
  'areaTrueFalse' => 'Verdadero o falso',
  'cards' => 'Tarjetas',
  _ => 'Práctica',
};

String _withModule(String label, String? title) =>
    title == null ? label : '$label · $title';

/// Pantalla de constancia: racha, estadísticas, calendario y recientes.
class StreakScreen extends StatelessWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final streak = progress.currentStreak;
    final counts = progress.activityByDay;
    final avg = progress.averageScore;
    final recent = progress.activities.reversed.take(12).toList();
    const weeks = 22;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Constancia',
          style: text.titleSmall?.copyWith(fontSize: 15),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: c.hero,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              spacing: 16,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.local_fire_department_rounded,
                    size: 36,
                    color: Color(0xFFFFD08A),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      const Text(
                        'RACHA SOSTENIDA',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        daysLabel(streak),
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        progress.activeToday
                            ? 'Hoy ya sumaste un día.'
                            : 'Hoy aún no has hecho ningún quiz.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 10,
            children: [
              StatTile(value: '${progress.bestStreak}', label: 'Mejor racha'),
              StatTile(
                value: '${progress.activities.length}',
                label: 'Actividades',
              ),
              StatTile(value: avg == null ? '–' : '$avg %', label: 'Promedio'),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      Text('Actividad', style: text.titleSmall),
                      Text(
                        '${counts.length} días activos',
                        style: text.bodySmall?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                  ActivityHeatmap(
                    counts: counts,
                    today: progress.now(),
                    weeks: weeks,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text('Cómo funciona', style: text.titleSmall),
                  Text(
                    'Tu racha suma un día por cada día en que terminas al '
                    'menos un quiz, una práctica o un mazo de tarjetas. Si pasa '
                    'un día completo sin hacer ninguno, vuelve a cero. Cada '
                    'actividad extra oscurece el cuadro de ese día: 1, 2, 3–4 '
                    'y 5 o más.',
                    style: text.bodySmall?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Últimas actividades', style: text.titleMedium),
          const SizedBox(height: 10),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                spacing: 6,
                children: [
                  StreakFlame(on: false, size: 56),
                  Text('Todavía no hay actividades', style: text.titleSmall),
                  Text(
                    'Haz el quiz del día para empezar.',
                    style: text.bodySmall,
                  ),
                ],
              ),
            )
          else
            for (final a in recent) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    SizedBox(
                      width: 48,
                      child: Text(
                        '${a.at.day}/${a.at.month}\n'
                        '${a.at.hour.toString().padLeft(2, '0')}:'
                        '${a.at.minute.toString().padLeft(2, '0')}',
                        style: text.bodySmall?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        activityLabel(
                          a,
                          a.moduleId == null
                              ? null
                              : content.module(a.moduleId!).title,
                        ),
                        style: text.titleSmall,
                      ),
                    ),
                    if (a.score != null)
                      Text(
                        '${a.score} %',
                        style: text.labelLarge?.copyWith(
                          color: a.score! >= 70 ? c.ok : c.muted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: FilledButton.icon(
            onPressed: () => startDailyQuiz(context),
            icon: const Icon(Icons.bolt_rounded),
            label: const Text('Quiz del día'),
          ),
        ),
      ),
    );
  }
}

/// Estadística pequeña: número grande y etiqueta.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(label, style: TextStyle(fontSize: 12, color: c.muted)),
          ],
        ),
      ),
    );
  }
}
