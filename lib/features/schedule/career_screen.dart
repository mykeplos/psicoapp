import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../modules/module_card.dart';
import '../modules/module_screen.dart';
import 'career.dart';
import 'schedule_widgets.dart';

/// Mi carrera: universidad, semestre, malla (a mano o pegando texto) y
/// módulos recomendados para los ramos del semestre.
class CareerScreen extends StatelessWidget {
  const CareerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final career = CareerScope.of(context);
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final semesterCourses = career.semesterCourses;
    final bySemester = <int?, List<Course>>{};
    for (final course in career.courses) {
      bySemester.putIfAbsent(course.semester, () => []).add(course);
    }
    final semesters = bySemester.keys.toList()
      ..sort((a, b) => (a ?? 99).compareTo(b ?? 99));
    final modules = [
      for (final id in career.semesterModuleIds) content.module(id),
    ];

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Mi carrera',
          style: text.titleSmall?.copyWith(fontSize: 15),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
              title: Text(
                career.university.isEmpty
                    ? 'Universidad sin indicar'
                    : career.university,
                style: text.titleMedium,
              ),
              subtitle: Text('${career.semester}.º semestre'),
              trailing: IconButton(
                tooltip: 'Editar universidad y semestre',
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => _editInfo(context),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: _BigButton(
                  icon: Icons.add_rounded,
                  title: 'Agregar ramo',
                  subtitle: 'uno por uno',
                  onTap: () => showCourseSheet(context),
                ),
              ),
              Expanded(
                child: _BigButton(
                  icon: Icons.content_paste_rounded,
                  title: 'Pegar texto',
                  subtitle: 'copiado de un PDF o una web',
                  onTap: () => _pasteText(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Ramos del ${career.semester}.º semestre',
            style: text.titleMedium,
          ),
          const SizedBox(height: 8),
          if (semesterCourses.isEmpty)
            Text(
              'No hay ramos marcados en este semestre.',
              style: text.bodySmall,
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final course in semesterCourses) _CourseChip(course),
              ],
            ),
          if (career.courses.length > semesterCourses.length) ...[
            const SizedBox(height: 10),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                title: Text(
                  'Malla completa · ${career.courses.length} ramos',
                  style: text.titleSmall?.copyWith(color: c.primary),
                ),
                shape: const Border(),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final s in semesters) ...[
                    const SizedBox(height: 8),
                    Text(
                      s == null ? 'SIN SEMESTRE' : '$s.º SEMESTRE',
                      style: text.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final course in bySemester[s]!)
                          _CourseChip(course),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (modules.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text('Módulos para tus ramos', style: text.titleMedium),
            const SizedBox(height: 10),
            for (final m in modules) ...[
              ModuleCard(
                module: m,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ModuleScreen(moduleId: m.id),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
          if (!career.isEmpty) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: c.danger),
                onPressed: () => _confirmClear(context),
                child: const Text('Borrar malla y horario'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _editInfo(BuildContext context) {
    final career = CareerScope.of(context);
    final university = TextEditingController(text: career.university);
    var semester = career.semester;
    return showFormSheet<void>(
      context,
      title: 'Mi carrera',
      children: [
        TextField(
          controller: university,
          maxLength: 80,
          textCapitalization: TextCapitalization.words,
          decoration: fieldDecoration(context, 'Universidad (opcional)'),
        ),
        StatefulBuilder(
          builder: (context, setState) => DropdownButtonFormField<int>(
            initialValue: semester,
            decoration: fieldDecoration(context, 'Semestre actual'),
            items: [
              for (var s = 1; s <= 12; s++)
                DropdownMenuItem(value: s, child: Text('$s.º semestre')),
            ],
            onChanged: (v) => setState(() => semester = v ?? 1),
          ),
        ),
        Builder(
          builder: (context) => FilledButton(
            onPressed: () {
              career.setInfo(university: university.text, semester: semester);
              Navigator.of(context).pop();
            },
            child: const Text('Guardar'),
          ),
        ),
      ],
    );
  }

  Future<void> _pasteText(BuildContext context) {
    final career = CareerScope.of(context);
    final input = TextEditingController();
    return showFormSheet<void>(
      context,
      title: 'Pegar malla',
      children: [
        Text(
          'Copia tu malla desde un PDF o la web de tu universidad y pégala '
          'aquí. Las líneas como "3er semestre" o "Semestre 3" marcan el '
          'semestre; las demás se agregan como ramos.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45),
        ),
        TextField(
          controller: input,
          minLines: 6,
          maxLines: 12,
          decoration: fieldDecoration(context, 'Texto de la malla'),
        ),
        Builder(
          builder: (context) => FilledButton(
            onPressed: () {
              final found = parseCurriculumText(input.text);
              final added = career.addCourses(found);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    added == 0
                        ? 'No encontré ramos nuevos en el texto.'
                        : 'Agregué $added ${added == 1 ? 'ramo' : 'ramos'}. '
                              'Revisa que estén bien.',
                  ),
                ),
              );
            },
            child: const Text('Agregar ramos'),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final career = CareerScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar malla y horario?'),
        content: const Text(
          'Se borrarán todos tus ramos y clases. Esto no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (ok == true) career.clear();
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            spacing: 4,
            children: [
              Icon(icon, color: c.primary),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: c.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseChip extends StatelessWidget {
  const _CourseChip(this.course);

  final Course course;

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final moduleId = course.relatedModule;
    final accent = moduleId == null
        ? null
        : AccentColors.of(
            context,
            content.category(content.module(moduleId).categoryId).color,
          );
    return Material(
      color: accent?.background ?? c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: accent == null ? BorderSide(color: c.line) : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showCourseSheet(context, existing: course),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            course.name,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: accent?.foreground ?? c.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Formulario para agregar o editar un ramo.
Future<void> showCourseSheet(BuildContext context, {Course? existing}) {
  final career = CareerScope.of(context);
  final content = ContentScope.of(context);
  final name = TextEditingController(text: existing?.name);
  var semester = existing?.semester ?? career.semester;
  var moduleId = existing?.moduleId;
  String? error;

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
                    existing == null ? 'Nuevo ramo' : 'Editar ramo',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextField(
                    controller: name,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: fieldDecoration(context, 'Nombre del ramo')
                        .copyWith(
                          hintText: 'Ej: Psicopatología II',
                          errorText: error,
                        ),
                  ),
                  DropdownButtonFormField<int>(
                    initialValue: semester,
                    decoration: fieldDecoration(context, 'Semestre'),
                    items: [
                      for (var s = 1; s <= 12; s++)
                        DropdownMenuItem(value: s, child: Text('$s.º')),
                    ],
                    onChanged: (v) => setState(() => semester = v ?? semester),
                  ),
                  DropdownButtonFormField<String?>(
                    initialValue: moduleId,
                    isExpanded: true,
                    decoration: fieldDecoration(context, 'Módulo relacionado'),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Automático (según el nombre)'),
                      ),
                      for (final m in content.modules)
                        DropdownMenuItem(
                          value: m.id,
                          child: Text(m.title, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => moduleId = v),
                  ),
                  if (existing != null)
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.danger,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () {
                        career.deleteCourse(existing.id);
                        Navigator.of(context).pop();
                      },
                      child: const Text('Eliminar ramo'),
                    ),
                  FilledButton(
                    onPressed: () {
                      final value = name.text.trim();
                      if (value.isEmpty) {
                        setState(() => error = 'Escribe el nombre del ramo.');
                        return;
                      }
                      career.saveCourse(
                        Course(
                          id: existing?.id ?? career.newId('c'),
                          name: value,
                          semester: semester,
                          moduleId: moduleId,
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
