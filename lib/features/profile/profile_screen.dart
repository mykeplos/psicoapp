import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../../core/widgets/common.dart';
import '../progress/progress.dart';
import '../progress/streak.dart';
import '../progress/streak_screen.dart';
import '../schedule/career.dart';
import '../schedule/career_screen.dart';
import '../schedule/schedule_widgets.dart';
import 'settings.dart';

/// Perfil: nombre, números de avance, carrera, tema y reiniciar progreso.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);
    final progress = ProgressScope.of(context);
    final career = CareerScope.of(context);
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final avg = progress.averageScore;
    final rows = [
      ('Racha sostenida', daysLabel(progress.currentStreak)),
      ('Mejor racha', daysLabel(progress.bestStreak)),
      ('Actividades realizadas', '${progress.activities.length}'),
      ('Lecciones completadas', '${progress.completedLessonCount}'),
      (
        'Módulos completados',
        '${content.modules.where(progress.isCompleted).length} de '
            '${content.modules.length}',
      ),
      ('Promedio de quizzes', avg == null ? 'Sin quizzes' : '$avg %'),
    ];

    Widget navTile(IconData icon, String title, String subtitle, Widget page) =>
        ListTile(
          leading: Icon(icon, color: c.primary),
          title: Text(title, style: text.titleSmall),
          subtitle: Text(subtitle, style: text.bodySmall),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => page)),
        );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text('Perfil', style: text.headlineSmall),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
              child: Row(
                spacing: 14,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: c.soft2,
                    child: Text(
                      settings.initial,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: c.softInk,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          settings.name.isEmpty
                              ? 'Escribe tu nombre'
                              : settings.name,
                          style: text.titleMedium?.copyWith(fontSize: 17),
                        ),
                        Tag(
                          'Estudiante',
                          background: c.soft,
                          foreground: c.softInk,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Editar nombre',
                    icon: const Icon(Icons.edit_rounded),
                    onPressed: () => editName(context),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  for (final (i, (label, value)) in rows.indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        border: i < rows.length - 1
                            ? Border(bottom: BorderSide(color: c.track))
                            : null,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label,
                              style: TextStyle(fontSize: 14, color: c.muted),
                            ),
                          ),
                          Text(
                            value,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                navTile(
                  Icons.school_outlined,
                  'Mi carrera',
                  career.university.isEmpty
                      ? '${career.semester}.º semestre · '
                            '${career.courses.length} ramos'
                      : '${career.university} · ${career.semester}.º semestre',
                  const CareerScreen(),
                ),
                Divider(height: 1, color: c.line),
                navTile(
                  Icons.local_fire_department_outlined,
                  'Constancia',
                  'Racha, calendario y últimas actividades',
                  const StreakScreen(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Apariencia', style: text.titleMedium),
          const SizedBox(height: 10),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('Automático')),
              ButtonSegment(value: ThemeMode.light, label: Text('Claro')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Oscuro')),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => settings.themeMode = s.first,
          ),
          const SizedBox(height: 6),
          Text(
            'Automático sigue el modo del teléfono.',
            style: text.bodySmall?.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 18),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Icon(Icons.restart_alt_rounded, color: c.danger),
              title: Text(
                'Reiniciar progreso',
                style: TextStyle(fontWeight: FontWeight.w600, color: c.danger),
              ),
              subtitle: Text(
                'Borra lecciones, quizzes, errores y racha',
                style: text.bodySmall,
              ),
              onTap: () => _confirmReset(context),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'PsicoAPP · versión 1.0 · Tus datos se guardan solo en este '
            'teléfono.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }

  /// Formulario para escribir o cambiar el nombre.
  static Future<void> editName(BuildContext context) {
    final settings = SettingsScope.of(context);
    final controller = TextEditingController(text: settings.name);
    return showFormSheet<void>(
      context,
      title: 'Tu nombre',
      children: [
        TextField(
          controller: controller,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: fieldDecoration(context, 'Nombre'),
        ),
        Builder(
          builder: (context) => FilledButton(
            onPressed: () {
              settings.name = controller.text;
              Navigator.of(context).pop();
            },
            child: const Text('Guardar'),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final progress = ProgressScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Reiniciar progreso?'),
        content: const Text(
          'Se borrarán tus lecciones completadas, intentos de quiz, errores '
          'y racha. Tu nombre, tu carrera y tu agenda se mantienen. Esto no '
          'se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reiniciar'),
          ),
        ],
      ),
    );
    if (ok == true) await progress.reset();
  }
}
