import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import 'streak.dart';

/// Calendario de constancia: una columna por semana, una fila por día
/// (lunes arriba). Mientras más actividades, más oscuro el cuadro.
class ActivityHeatmap extends StatelessWidget {
  const ActivityHeatmap({
    super.key,
    required this.counts,
    required this.today,
    this.weeks = 17,
  });

  final Map<DateTime, int> counts;
  final DateTime today;
  final int weeks;

  static List<Color> levels(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return dark
        ? const [
            Color(0xFF1B2F3F),
            Color(0xFF1B4A66),
            Color(0xFF23739F),
            Color(0xFF3FA0DB),
            Color(0xFF9ED8F7),
          ]
        : const [
            Color(0xFFE6F0F7),
            Color(0xFFBFE6FA),
            Color(0xFF7CCBF2),
            Color(0xFF2A93D5),
            Color(0xFF0B5A8C),
          ];
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final colors = levels(context);
    final todayDay = dayOf(today);
    final first = weekStart(todayDay);
    final start = DateTime(
      first.year,
      first.month,
      first.day - 7 * (weeks - 1),
    );
    final total = counts.entries
        .where((e) => !e.key.isBefore(start))
        .fold(0, (sum, e) => sum + e.value);
    final labelStyle = TextStyle(fontSize: 10, color: c.muted);

    // Etiqueta de mes en la semana donde empieza el mes.
    String? monthLabel(int w) {
      final monday = DateTime(start.year, start.month, start.day + 7 * w);
      if (w == 0) return monthNames[monday.month - 1].substring(0, 3);
      for (var i = 0; i < 7; i++) {
        final d = DateTime(monday.year, monday.month, monday.day + i);
        if (d.day == 1) return monthNames[d.month - 1].substring(0, 3);
      }
      return null;
    }

    return Semantics(
      label: 'Constancia: $total actividades en las últimas $weeks semanas',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            LayoutBuilder(
              builder: (context, box) {
                const dayLabelWidth = 14.0, gap = 3.0;
                final cell =
                    (box.maxWidth - dayLabelWidth - gap * weeks) / weeks;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: dayLabelWidth,
                      child: Column(
                        children: [
                          const SizedBox(height: 14),
                          for (final (i, l) in [
                            'L',
                            '',
                            'X',
                            '',
                            'V',
                            '',
                            '',
                          ].indexed)
                            Container(
                              height: cell,
                              margin: EdgeInsets.only(top: i == 0 ? 0 : gap),
                              alignment: Alignment.centerLeft,
                              child: Text(l, style: labelStyle),
                            ),
                        ],
                      ),
                    ),
                    for (var w = 0; w < weeks; w++)
                      Padding(
                        padding: const EdgeInsets.only(left: gap),
                        child: SizedBox(
                          width: cell,
                          child: Column(
                            children: [
                              SizedBox(
                                height: 14,
                                child: OverflowBox(
                                  maxWidth: 40,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    monthLabel(w) ?? '',
                                    style: labelStyle,
                                  ),
                                ),
                              ),
                              for (var d = 0; d < 7; d++)
                                Builder(
                                  builder: (context) {
                                    final day = DateTime(
                                      start.year,
                                      start.month,
                                      start.day + 7 * w + d,
                                    );
                                    final future = day.isAfter(todayDay);
                                    final level = heatLevel(counts[day] ?? 0);
                                    return Container(
                                      width: cell,
                                      height: cell,
                                      margin: EdgeInsets.only(
                                        top: d == 0 ? 0 : gap,
                                      ),
                                      decoration: BoxDecoration(
                                        color: future
                                            ? Colors.transparent
                                            : colors[level],
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 4,
              children: [
                Text('Menos', style: labelStyle),
                for (final color in colors)
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                Text('Más', style: labelStyle),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
