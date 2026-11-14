import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../../core/widgets/common.dart';
import 'agenda_view.dart';
import 'career.dart';
import 'career_screen.dart';
import 'schedule_widgets.dart';

enum _View { day, week, agenda }

/// Horario semanal: clase actual o siguiente, vista por día y por semana.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  _View _view = _View.day;
  int? _day;

  @override
  Widget build(BuildContext context) {
    final career = CareerScope.of(context);
    final text = Theme.of(context).textTheme;
    final today = career.now().weekday;
    final days = [
      1,
      2,
      3,
      4,
      5,
      for (final d in [6, 7])
        if (career.classes.any((c) => c.day == d)) d,
    ];
    final day = _day ?? (days.contains(today) ? today : 1);

    final header = Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text('Horario', style: text.headlineSmall),
              Text(
                '${career.semester}.º semestre · '
                '${career.classes.length} '
                '${career.classes.length == 1 ? 'bloque' : 'bloques'} · '
                '${formatDuration(career.weeklyMinutes)} a la semana',
                style: text.bodySmall,
              ),
            ],
          ),
        ),
        IconButton.outlined(
          tooltip: 'Mi carrera',
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const CareerScreen())),
          icon: const Icon(Icons.school_outlined),
        ),
        IconButton.filled(
          tooltip: 'Agregar clase',
          onPressed: () => showClassSheet(context),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          header,
          const SizedBox(height: 18),
          if (career.classes.isNotEmpty) ...[
            const _NowCard(),
            const SizedBox(height: 14),
          ],
          SegmentedButton<_View>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: _View.day, label: Text('Día')),
              ButtonSegment(value: _View.week, label: Text('Semana')),
              ButtonSegment(value: _View.agenda, label: Text('Agenda')),
            ],
            selected: {_view},
            onSelectionChanged: (s) => setState(() => _view = s.first),
          ),
          const SizedBox(height: 14),
          if (_view == _View.agenda)
            const AgendaView()
          else if (career.classes.isEmpty)
            const _EmptySchedule()
          else if (_view == _View.day)
            ..._dayView(context, days, day, today)
          else
            WeekGrid(days: days),
        ],
      ),
    );
  }

  List<Widget> _dayView(
    BuildContext context,
    List<int> days,
    int day,
    int today,
  ) {
    final career = CareerScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final blocks = career.blocksOn(day);
    final current = career.nowNext().current;

    final list = <Widget>[];
    int? prevEnd;
    for (final b in blocks) {
      if (prevEnd != null && b.startMinutes - prevEnd >= 20) {
        list.add(_FreeGap(minutes: b.startMinutes - prevEnd));
      }
      list.add(
        _SlotCard(
          block: b,
          isNow: day == today && current?.ids.first == b.ids.first,
        ),
      );
      prevEnd = b.endMinutes;
    }

    return [
      Row(
        spacing: 6,
        children: [
          for (final d in days)
            Expanded(
              child: _DayChip(
                label: dayShortNames[d],
                detail: switch (career.blocksOn(d).length) {
                  0 => 'libre',
                  1 => '1 clase',
                  final n => '$n clases',
                },
                selected: d == day,
                today: d == today,
                onTap: () => setState(() => _day = d),
              ),
            ),
        ],
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: Text(
              '${dayNames[day]}${day == today ? ' · Hoy' : ''}',
              style: text.titleMedium,
            ),
          ),
          if (blocks.isNotEmpty)
            Text(
              '${blocks.first.start}–${blocks.last.end}',
              style: text.bodySmall,
            ),
        ],
      ),
      const SizedBox(height: 10),
      if (blocks.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            spacing: 6,
            children: [
              Icon(
                Icons.sentiment_satisfied_alt_rounded,
                size: 36,
                color: c.softInk,
              ),
              Text('Día libre', style: text.titleSmall),
              Text('No tienes clases este día.', style: text.bodySmall),
            ],
          ),
        )
      else
        for (final w in list) ...[w, const SizedBox(height: 8)],
    ];
  }
}

class _EmptySchedule extends StatelessWidget {
  const _EmptySchedule();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        spacing: 8,
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: c.soft,
            child: Icon(Icons.calendar_month_rounded, color: c.softInk),
          ),
          Text('Aún no tienes horario', style: text.titleMedium),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              'Agrega tus clases con el botón + o completa tus ramos en '
              'Mi carrera.',
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(height: 1.45),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const CareerScreen()),
                ),
                child: const Text('Mi carrera'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () => showClassSheet(context),
                child: const Text('Agregar clase'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Ahora" o "Siguiente clase" de hoy.
class _NowCard extends StatelessWidget {
  const _NowCard();

  @override
  Widget build(BuildContext context) {
    final career = CareerScope.of(context);
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final (:current, :next) = career.nowNext();
    final block = current ?? next;
    if (block == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text('HOY', style: Theme.of(context).textTheme.labelMedium),
            const Text(
              'No te quedan clases por hoy.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    }

    final t = career.now();
    final m = t.hour * 60 + t.minute;
    final left = current != null
        ? block.endMinutes - m
        : block.startMinutes - m;
    final accent = courseAccent(context, career, block.course);
    final moduleId = career.moduleForClass(block.course);

    return Material(
      color: accent.background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => showClassDetail(context, block),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      current != null ? 'AHORA' : 'SIGUIENTE CLASE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: accent.foreground,
                      ),
                    ),
                  ),
                  Tag(
                    current != null
                        ? 'Termina en ${formatDuration(left)}'
                        : 'En ${formatDuration(left)}',
                    background: c.surface,
                    foreground: accent.foreground,
                  ),
                ],
              ),
              Text(
                block.course,
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                  color: accent.foreground,
                ),
              ),
              Text(
                '${block.start}–${block.end}'
                '${block.room.isEmpty ? '' : ' · ${block.room}'}',
                style: TextStyle(fontSize: 14, color: accent.foreground),
              ),
              if (moduleId != null)
                Tag(
                  'Módulo: ${content.module(moduleId).title}',
                  background: c.surface,
                  foreground: accent.foreground,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.detail,
    required this.selected,
    required this.today,
    required this.onTap,
  });

  final String label;
  final String detail;
  final bool selected;
  final bool today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Material(
      color: selected ? c.primary : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: today && !selected
            ? BorderSide(color: c.soft2, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
          child: Column(
            spacing: 2,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? c.onPrimary : c.ink,
                ),
              ),
              FittedBox(
                child: Text(
                  detail,
                  style: TextStyle(
                    fontSize: 10,
                    color: selected ? c.onPrimary : c.muted,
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

class _FreeGap extends StatelessWidget {
  const _FreeGap({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    Widget line() => Expanded(child: Divider(color: c.line, thickness: 1.5));
    return Row(
      spacing: 8,
      children: [
        line(),
        Text(
          'Libre · ${formatDuration(minutes)}',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: c.muted,
          ),
        ),
        line(),
      ],
    );
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({required this.block, required this.isNow});

  final MergedBlock block;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final career = CareerScope.of(context);
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final accent = courseAccent(context, career, block.course);
    final moduleId = career.moduleForClass(block.course);
    final module = moduleId == null ? null : content.module(moduleId);

    return Material(
      color: accent.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: isNow
            ? BorderSide(color: c.primary, width: 2.5)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showClassDetail(context, block),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Container(
                  width: 62,
                  padding: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: accent.foreground, width: 2),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        block.start,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: accent.foreground,
                        ),
                      ),
                      Text(
                        block.end,
                        style: TextStyle(
                          fontSize: 13,
                          color: accent.foreground.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        block.course,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          color: accent.foreground,
                        ),
                      ),
                      Text(
                        '${block.room.isEmpty ? '' : '${block.room} · '}'
                        '${formatDuration(block.minutes)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: accent.foreground.withValues(alpha: 0.9),
                        ),
                      ),
                      if (module != null)
                        Tag(
                          '${module.code} · '
                          '${content.category(module.categoryId).name}',
                          background: c.surface,
                          foreground: accent.foreground,
                        ),
                    ],
                  ),
                ),
                if (isNow)
                  Align(
                    alignment: Alignment.topRight,
                    child: Tag(
                      'Ahora',
                      background: c.primary,
                      foreground: c.onPrimary,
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

/// Grilla semanal: una columna por día y una fila por hora.
class WeekGrid extends StatelessWidget {
  const WeekGrid({super.key, required this.days});

  final List<int> days;

  static const _pxPerMinute = 1.05;

  @override
  Widget build(BuildContext context) {
    final career = CareerScope.of(context);
    final c = AppColors.of(context);
    final classes = career.classes;
    final minStart = classes
        .map((x) => x.startMinutes)
        .reduce((a, b) => a < b ? a : b);
    final maxEnd = classes
        .map((x) => x.endMinutes)
        .reduce((a, b) => a > b ? a : b);
    final from = minStart ~/ 60 * 60;
    final to = (maxEnd + 59) ~/ 60 * 60;
    final height = (to - from) * _pxPerMinute;
    final t = career.now();
    final nowMinutes = t.hour * 60 + t.minute;
    const hoursWidth = 38.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 12, 8, 14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: hoursWidth),
              for (final d in days)
                Expanded(
                  child: Text(
                    dayShortNames[d],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: d == t.weekday ? c.primary : c.ink,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var h = from; h <= to; h += 60) ...[
                  Positioned(
                    left: hoursWidth,
                    right: 0,
                    top: (h - from) * _pxPerMinute,
                    child: Container(height: 1, color: c.track),
                  ),
                  Positioned(
                    left: 0,
                    width: hoursWidth - 4,
                    top: (h - from) * _pxPerMinute - 7,
                    child: Text(
                      fromMinutes(h),
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 10, color: c.muted),
                    ),
                  ),
                ],
                Positioned.fill(
                  left: hoursWidth,
                  child: Row(
                    spacing: 4,
                    children: [
                      for (final d in days)
                        Expanded(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              for (final b in career.blocksOn(d))
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: (b.startMinutes - from) * _pxPerMinute,
                                  height: b.minutes * _pxPerMinute - 2,
                                  child: _WeekBlock(block: b),
                                ),
                              if (d == t.weekday &&
                                  nowMinutes >= from &&
                                  nowMinutes <= to)
                                Positioned(
                                  left: -3,
                                  right: -3,
                                  top: (nowMinutes - from) * _pxPerMinute,
                                  child: Container(height: 2, color: c.danger),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekBlock extends StatelessWidget {
  const _WeekBlock({required this.block});

  final MergedBlock block;

  /// Abrevia palabras largas para que el nombre quepa en la grilla.
  static String shortName(String name) {
    const words = {
      'psicología': 'Psic.',
      'metodología': 'Metod.',
      'investigación': 'Inv.',
      'evaluación': 'Eval.',
      'organizacional': 'Organiz.',
      'educacional': 'Educ.',
      'comunitaria': 'Comunit.',
      'profesional': 'Prof.',
    };
    const skip = {'de', 'del', 'la', 'el', 'con', 'y', 'en'};
    return name
        .split(RegExp(r'\s+'))
        .where((w) => !skip.contains(w.toLowerCase()))
        .map((w) => words[w.toLowerCase()] ?? w)
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final career = CareerScope.of(context);
    final accent = courseAccent(context, career, block.course);
    return Semantics(
      label:
          '${block.course}, ${dayNames[block.day]} '
          '${block.start} a ${block.end}',
      button: true,
      child: Material(
        color: accent.background,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showClassDetail(context, block),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Flexible(
                  child: Text(
                    shortName(block.course),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      color: accent.foreground,
                    ),
                  ),
                ),
                if (block.minutes >= 60)
                  Text(
                    block.start,
                    style: TextStyle(fontSize: 10, color: accent.foreground),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
