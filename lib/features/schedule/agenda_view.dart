import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../progress/streak.dart';
import 'career.dart';
import 'schedule_widgets.dart';

/// "jueves 19 nov" para listas cortas.
String shortDate(DateTime d) =>
    '${weekdayNames[d.weekday - 1]} ${d.day} '
    '${monthNames[d.month - 1].substring(0, 3)}';

String hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Cuántos días faltan: "Hoy", "Mañana", "En 5 días".
String daysUntil(DateTime from, DateTime to) {
  final a = DateTime(from.year, from.month, from.day);
  final b = DateTime(to.year, to.month, to.day);
  final n = b.difference(a).inHours ~/ 24;
  return switch (n) {
    0 => 'Hoy',
    1 => 'Mañana',
    _ => 'En $n días',
  };
}

/// Agenda: próximas evaluaciones, semana con días marcados y actividades
/// del día elegido.
class AgendaView extends StatefulWidget {
  const AgendaView({super.key});

  @override
  State<AgendaView> createState() => _AgendaViewState();
}

class _AgendaViewState extends State<AgendaView> {
  DateTime? _week;
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final career = CareerScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final today = dayOf(career.now());
    final week = _week ?? weekStart(today);
    final selected = _selected ?? today;
    final days = [
      for (var i = 0; i < 7; i++) DateTime(week.year, week.month, week.day + i),
    ];
    final events = career.eventsOn(selected);
    final upcoming = career.upcomingEvaluations();

    void moveWeek(int delta) => setState(() {
      _week = DateTime(week.year, week.month, week.day + 7 * delta);
      _selected = _week;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (upcoming.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text('Próximas evaluaciones', style: text.titleSmall),
                  for (final e in upcoming.take(4))
                    Row(
                      spacing: 10,
                      children: [
                        Tag(
                          e.type.label,
                          background: AccentColors.of(
                            context,
                            e.type.color,
                          ).background,
                          foreground: AccentColors.of(
                            context,
                            e.type.color,
                          ).foreground,
                        ),
                        Expanded(
                          child: Text(
                            e.title,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          daysUntil(career.now(), e.start),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.primary,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: Text(
                '${_capitalize(monthNames[week.month - 1])} ${week.year}',
                style: text.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Semana anterior',
              onPressed: () => moveWeek(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              tooltip: 'Ir a hoy',
              onPressed: () => setState(() {
                _week = null;
                _selected = null;
              }),
              icon: const Icon(Icons.today_rounded),
            ),
            IconButton(
              tooltip: 'Semana siguiente',
              onPressed: () => moveWeek(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        Row(
          spacing: 6,
          children: [
            for (final d in days)
              Expanded(
                child: _DayButton(
                  day: d,
                  selected: d == selected,
                  today: d == today,
                  marked: career.hasEventsOn(d),
                  onTap: () => setState(() => _selected = d),
                ),
              ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                '${_capitalize(weekdayNames[selected.weekday - 1])} '
                '${selected.day}${selected == today ? ' · Hoy' : ''}',
                style: text.titleMedium,
              ),
            ),
            Text(
              '${events.length} '
              '${events.length == 1 ? 'actividad' : 'actividades'}',
              style: text.bodySmall,
            ),
          ],
        ),
        if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              spacing: 6,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: c.soft,
                  child: Icon(Icons.event_rounded, color: c.softInk),
                ),
                Text('Día libre', style: text.titleSmall),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(
                    'Agrega pruebas, entregas o bloques de estudio con el '
                    'botón de abajo.',
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
                ),
              ],
            ),
          )
        else
          for (final e in events) _EventRow(event: e),
        FilledButton.icon(
          onPressed: () => showEventSheet(context, day: selected),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Agregar actividad'),
        ),
      ],
    );
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.day,
    required this.selected,
    required this.today,
    required this.marked,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool today;
  final bool marked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final fg = selected ? c.onPrimary : c.ink;
    return Semantics(
      label:
          '${weekdayNames[day.weekday - 1]} ${day.day}'
          '${marked ? ', con actividades' : ''}',
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.primary : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: today && !selected
              ? BorderSide(color: c.soft2, width: 1.5)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(
            height: 70,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 3,
              children: [
                Text(
                  dayShortNames[day.weekday].substring(0, 2),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: fg.withValues(alpha: 0.75),
                  ),
                ),
                Text(
                  '${day.day}',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: marked
                        ? (selected
                              ? c.onPrimary
                              : AccentColors.of(context, 'blue').foreground)
                        : Colors.transparent,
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

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event});

  final AgendaEvent event;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final accent = AccentColors.of(context, event.type.color);
    final details = [
      if (event.course != null) event.course!,
      if (event.detail.isNotEmpty) event.detail,
      formatDuration(event.minutes),
    ].join(' · ');

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showEventSheet(context, existing: event),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              SizedBox(
                width: 46,
                child: Text(
                  hhmm(event.start),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.muted,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      details,
                      style: TextStyle(fontSize: 12, color: c.muted),
                    ),
                  ],
                ),
              ),
              Tag(
                event.type.label,
                background: accent.background,
                foreground: accent.foreground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Formulario para agregar o editar una actividad de la agenda.
Future<void> showEventSheet(
  BuildContext context, {
  AgendaEvent? existing,
  DateTime? day,
}) {
  final career = CareerScope.of(context);
  final title = TextEditingController(text: existing?.title);
  final detail = TextEditingController(text: existing?.detail);
  var type = existing?.type ?? EventType.exam;
  var date = existing?.start ?? day ?? career.now();
  var time = existing == null
      ? const TimeOfDay(hour: 9, minute: 0)
      : TimeOfDay.fromDateTime(existing.start);
  var minutes = existing?.minutes ?? 60;
  var course = existing?.course;
  String? error;
  final courses = {
    for (final c in career.semesterCourses) c.name,
    for (final c in career.classes) c.course,
  }.toList();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.of(context).background,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final c = AppColors.of(context);
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: 14,
                children: [
                  Text(
                    existing == null ? 'Nueva actividad' : 'Editar actividad',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in EventType.values)
                        ChoiceChip(
                          label: Text(t.label),
                          selected: t == type,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => type = t),
                        ),
                    ],
                  ),
                  TextField(
                    controller: title,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: fieldDecoration(context, 'Título').copyWith(
                      hintText: 'Ej: Prueba 1 de Psicopatología',
                      errorText: error,
                    ),
                  ),
                  if (courses.isNotEmpty)
                    DropdownButtonFormField<String?>(
                      initialValue: courses.contains(course) ? course : null,
                      isExpanded: true,
                      decoration: fieldDecoration(context, 'Ramo (opcional)'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Ninguno'),
                        ),
                        for (final name in courses)
                          DropdownMenuItem(
                            value: name,
                            child: Text(name, overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      onChanged: (v) => setState(() => course = v),
                    ),
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                            backgroundColor: c.surface,
                          ),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: date,
                              firstDate: DateTime(date.year - 1),
                              lastDate: DateTime(date.year + 2),
                            );
                            if (picked != null) setState(() => date = picked);
                          },
                          icon: const Icon(Icons.calendar_today_rounded),
                          label: Text('${date.day}/${date.month}/${date.year}'),
                        ),
                      ),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                            backgroundColor: c.surface,
                          ),
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: time,
                            );
                            if (picked != null) setState(() => time = picked);
                          },
                          icon: const Icon(Icons.schedule_rounded),
                          label: Text(
                            fromMinutes(time.hour * 60 + time.minute),
                          ),
                        ),
                      ),
                    ],
                  ),
                  DropdownButtonFormField<int>(
                    initialValue: minutes,
                    decoration: fieldDecoration(context, 'Duración'),
                    items: [
                      for (final m in [15, 30, 45, 60, 90, 120, 180])
                        DropdownMenuItem(
                          value: m,
                          child: Text(formatDuration(m)),
                        ),
                    ],
                    onChanged: (v) => setState(() => minutes = v ?? 60),
                  ),
                  TextField(
                    controller: detail,
                    maxLength: 80,
                    decoration: fieldDecoration(
                      context,
                      'Detalle (opcional)',
                    ).copyWith(hintText: 'Sala, contenidos, enlace…'),
                  ),
                  if (existing != null)
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.danger,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () {
                        career.deleteEvent(existing.id);
                        Navigator.of(context).pop();
                      },
                      child: const Text('Eliminar actividad'),
                    ),
                  FilledButton(
                    onPressed: () {
                      final value = title.text.trim();
                      if (value.isEmpty) {
                        setState(() => error = 'Escribe un título.');
                        return;
                      }
                      career.saveEvent(
                        AgendaEvent(
                          id: existing?.id ?? career.newId('e'),
                          type: type,
                          title: value,
                          start: DateTime(
                            date.year,
                            date.month,
                            date.day,
                            time.hour,
                            time.minute,
                          ),
                          minutes: minutes,
                          detail: detail.text.trim(),
                          course: course,
                        ),
                      );
                      Navigator.of(context).pop();
                    },
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
