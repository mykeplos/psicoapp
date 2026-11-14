import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../progress/progress.dart';
import 'flashcards_screen.dart';
import 'quiz_screen.dart';
import 'quiz_session.dart';

/// Tarjeta "Practica por área": elige un área y practica con términos
/// pareados, verdadero o falso, o tarjetas de memoria.
class AreaPracticeCard extends StatefulWidget {
  const AreaPracticeCard({super.key});

  @override
  State<AreaPracticeCard> createState() => _AreaPracticeCardState();
}

class _AreaPracticeCardState extends State<AreaPracticeCard> {
  String _area = 'clinica';

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final category = content.category(_area);
    final practice = content.practice[_area]!;
    final accent = AccentColors.of(context, category.color);

    Widget action(
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap,
    ) {
      return Expanded(
        child: Material(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 92),
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Icon(icon, size: 20, color: accent.foreground),
                  Text(title, style: text.titleSmall),
                  Text(subtitle, style: text.bodySmall?.copyWith(fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text('Practica por área', style: text.titleMedium),
            Text(
              'Términos pareados, verdadero o falso y tarjetas',
              style: text.bodySmall,
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                spacing: 8,
                children: [
                  for (final cat in content.categories)
                    ChoiceChip(
                      label: Text(cat.name),
                      selected: cat.id == _area,
                      showCheckmark: false,
                      selectedColor: AccentColors.of(
                        context,
                        cat.color,
                      ).foreground,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: cat.id == _area ? c.surface : c.ink,
                      ),
                      shape: StadiumBorder(side: BorderSide(color: c.line)),
                      backgroundColor: c.surface,
                      onSelected: (_) => setState(() => _area = cat.id),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accent.background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 2,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        category.name,
                        style: text.titleSmall?.copyWith(
                          color: accent.foreground,
                        ),
                      ),
                      Text(
                        '${practice.pairs.length} conceptos · '
                        '${practice.trueFalse.length} afirmaciones',
                        style: TextStyle(
                          fontSize: 12,
                          color: accent.foreground,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    spacing: 8,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      action(
                        Icons.link_rounded,
                        'Pareados',
                        'Une concepto y definición',
                        () => QuizScreen.open(
                          context,
                          QuizSession.areaPairs(practice, category.name),
                          again: () =>
                              QuizSession.areaPairs(practice, category.name),
                        ),
                      ),
                      action(
                        Icons.check_rounded,
                        'V o F',
                        '10 afirmaciones',
                        () => QuizScreen.open(
                          context,
                          QuizSession.areaTrueFalse(practice, category.name),
                          again: () => QuizSession.areaTrueFalse(
                            practice,
                            category.name,
                          ),
                        ),
                      ),
                      action(
                        Icons.style_rounded,
                        'Tarjetas',
                        'Gira y desliza',
                        () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FlashcardsScreen(
                              category: category,
                              practice: practice,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta "Repasar mis errores". No se muestra si no hay errores.
class MistakesCard extends StatelessWidget {
  const MistakesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final n = progress.mistakes.length;
    if (n == 0) return const SizedBox.shrink();
    final coral = AccentColors.of(context, 'coral');

    return Material(
      color: coral.background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => QuizScreen.open(
          context,
          QuizSession.mistakes(progress.mistakes),
          again: () => QuizSession.mistakes(progress.mistakes),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            spacing: 14,
            children: [
              Icon(Icons.replay_rounded, color: coral.foreground),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      'Repasar mis errores',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: coral.foreground,
                      ),
                    ),
                    Text(
                      '$n ${n == 1 ? 'pregunta pendiente' : 'preguntas pendientes'}. '
                      'Al responderlas bien, salen de la lista.',
                      style: TextStyle(fontSize: 13, color: coral.foreground),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: coral.foreground),
            ],
          ),
        ),
      ),
    );
  }
}
