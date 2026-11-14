import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../modules/module_screen.dart';
import '../quiz/quiz_screen.dart';
import '../quiz/quiz_session.dart';
import 'career.dart';

const _courseColors = [
  'blue',
  'green',
  'violet',
  'amber',
  'rose',
  'teal',
  'coral',
  'indigo',
  'plum',
  'lime',
  'sand',
];

/// Color de un ramo: cada ramo del horario tiene un color distinto y
/// siempre el mismo.
Accent courseAccent(BuildContext context, Career career, String course) {
  final names = {
    for (final c in career.classes) c.course.toLowerCase(),
  }.toList()..sort();
  var i = names.indexOf(course.toLowerCase());
  if (i < 0) {
    i = course.codeUnits.fold(0, (h, c) => (h * 31 + c) & 0x7fffffff);
  }
  return AccentColors.of(context, _courseColors[i % _courseColors.length]);
}

/// Hoja inferior estándar con título y contenido desplazable.
Future<T?> showFormSheet<T>(
  BuildContext context, {
  required String title,
  required List<Widget> children,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.of(context).background,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 14,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

/// Campo de texto con el estilo de la app.
InputDecoration fieldDecoration(BuildContext context, String label) {
  final c = AppColors.of(context);
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: label,
    filled: true,
    fillColor: c.surface,
    border: border(c.line),
    enabledBorder: border(c.line),
    focusedBorder: border(c.primary, 1.5),
  );
}

/// Formulario para agregar o editar una clase del horario.
Future<void> showClassSheet(BuildContext context, {ClassBlock? existing}) {
  final career = CareerScope.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.of(context).background,
    builder: (_) => CareerScope(
      career: career,
      child: _ClassForm(existing: existing),
    ),
  );
}

class _ClassForm extends StatefulWidget {
  const _ClassForm({this.existing});

  final ClassBlock? existing;

  @override
  State<_ClassForm> createState() => _ClassFormState();
}

class _ClassFormState extends State<_ClassForm> {
  late final _name = TextEditingController(text: widget.existing?.course);
  late final _room = TextEditingController(text: widget.existing?.room);
  late int _day = widget.existing?.day ?? 1;
  late String _start = widget.existing?.start ?? '08:30';
  late String _end = widget.existing?.end ?? '10:00';
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _room.dispose();
    super.dispose();
  }

  Future<void> _pickTime(bool start) async {
    final current = toMinutes(start ? _start : _end);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
      helpText: start ? 'Hora de inicio' : 'Hora de término',
    );
    if (picked == null) return;
    setState(() {
      final value = fromMinutes(picked.hour * 60 + picked.minute);
      start ? _start = value : _end = value;
    });
  }

  void _save() {
    final career = CareerScope.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Escribe el nombre del ramo.');
      return;
    }
    if (toMinutes(_end) <= toMinutes(_start)) {
      setState(
        () => _error = 'La hora de término debe ser después del inicio.',
      );
      return;
    }
    career.saveClass(
      ClassBlock(
        id: widget.existing?.id ?? career.newId('h'),
        course: name,
        day: _day,
        start: _start,
        end: _end,
        room: _room.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final career = CareerScope.of(context);
    final c = AppColors.of(context);
    final suggestions = {
      for (final x in career.courses) x.name,
      for (final x in career.classes) x.course,
    }.toList();

    Widget timeButton(String label, String value, bool start) => Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => _pickTime(start),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: c.muted)),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 14,
            children: [
              Text(
                widget.existing == null ? 'Nueva clase' : 'Editar clase',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextField(
                controller: _name,
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                decoration: fieldDecoration(
                  context,
                  'Ramo',
                ).copyWith(hintText: 'Ej: Psicopatología II'),
              ),
              if (suggestions.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final name in suggestions.take(8))
                      ActionChip(
                        label: Text(name),
                        onPressed: () => setState(() => _name.text = name),
                      ),
                  ],
                ),
              DropdownButtonFormField<int>(
                initialValue: _day,
                decoration: fieldDecoration(context, 'Día'),
                items: [
                  for (var d = 1; d <= 7; d++)
                    DropdownMenuItem(value: d, child: Text(dayNames[d])),
                ],
                onChanged: (v) => setState(() => _day = v ?? 1),
              ),
              Row(
                spacing: 10,
                children: [
                  timeButton('Inicio', _start, true),
                  timeButton('Término', _end, false),
                ],
              ),
              TextField(
                controller: _room,
                maxLength: 40,
                decoration: fieldDecoration(context, 'Sala (opcional)'),
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(
                    color: c.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (widget.existing != null)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.danger,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () {
                    career.deleteClass(widget.existing!.id);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Eliminar clase'),
                ),
              FilledButton(onPressed: _save, child: const Text('Guardar')),
            ],
          ),
        ),
      ),
    );
  }
}

/// Detalle de un bloque del horario: datos, módulo relacionado y edición.
Future<void> showClassDetail(BuildContext context, MergedBlock block) {
  final career = CareerScope.of(context);
  final content = ContentScope.of(context);
  final accent = courseAccent(context, career, block.course);
  final moduleId = career.moduleForClass(block.course);
  final module = moduleId == null ? null : content.module(moduleId);

  return showFormSheet<void>(
    context,
    title: dayNames[block.day],
    children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: accent.background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              block.course,
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: accent.foreground,
              ),
            ),
            Text(
              '${block.start}–${block.end} · ${formatDuration(block.minutes)}'
              '${block.room.isEmpty ? '' : ' · ${block.room}'}',
              style: TextStyle(fontSize: 14, color: accent.foreground),
            ),
          ],
        ),
      ),
      if (module != null)
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ModuleScreen(moduleId: module.id),
                    ),
                  );
                },
                child: const Text('Ver módulo'),
              ),
            ),
            Expanded(
              child: FilledButton.icon(
                onPressed: () async {
                  Navigator.of(context).pop();
                  final difficulty = await showDifficultySheet(
                    context,
                    'Repaso · ${module.title}',
                  );
                  if (difficulty == null || !context.mounted) return;
                  await QuizScreen.open(
                    context,
                    QuizSession.review(content, module, difficulty),
                    again: () =>
                        QuizSession.review(content, module, difficulty),
                  );
                },
                icon: const Icon(Icons.bolt_rounded),
                label: const Text('Repasar'),
              ),
            ),
          ],
        )
      else
        Text(
          'Este ramo no está conectado a un módulo. Puedes conectarlo '
          'desde Mi carrera.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      Text(
        'BLOQUES DE ESTA CLASE',
        style: Theme.of(context).textTheme.labelMedium,
      ),
      for (final id in block.ids)
        if (career.classById(id) case final c?)
          ListTile(
            tileColor: AppColors.of(context).surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            leading: const Icon(Icons.edit_rounded),
            title: Text(
              '${c.start}–${c.end}${c.room.isEmpty ? '' : ' · ${c.room}'}',
            ),
            onTap: () {
              Navigator.of(context).pop();
              showClassSheet(context, existing: c);
            },
          ),
    ],
  );
}
