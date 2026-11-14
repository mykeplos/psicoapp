import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../progress/progress.dart';
import '../quiz/practice_cards.dart';
import '../search/search_screen.dart';
import 'module_card.dart';
import 'module_screen.dart';

/// Lista de módulos con filtro por área y resumen de avance.
class ModulesScreen extends StatefulWidget {
  const ModulesScreen({super.key});

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  /// Id de la categoría elegida, o `null` para "Todos".
  String? _category;

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final progress = ProgressScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    final modules = content.modules
        .where((m) => _category == null || m.categoryId == _category)
        .toList();
    final doneCount = content.modules.where(progress.isCompleted).length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(
            children: [
              Expanded(child: Text('Módulos', style: text.headlineSmall)),
              const SearchButton(),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '${content.categories.length} áreas · '
            '${content.modules.length} módulos',
            style: text.bodySmall,
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                spacing: 10,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Tu progreso', style: text.titleSmall),
                      ),
                      Text(
                        '$doneCount de ${content.modules.length} completados',
                        style: text.labelLarge?.copyWith(
                          fontSize: 13,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    spacing: 5,
                    children: [
                      for (final m in content.modules)
                        Expanded(
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: progress.isCompleted(m)
                                  ? c.ok
                                  : progress.isStarted(m)
                                  ? c.soft2
                                  : c.track,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const AreaPracticeCard(),
          if (progress.mistakes.isNotEmpty) ...[
            const SizedBox(height: 14),
            const MistakesCard(),
          ],
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              spacing: 8,
              children: [
                _FilterChip(
                  label: 'Todos',
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
                for (final cat in content.categories)
                  _FilterChip(
                    label: cat.name,
                    selected: _category == cat.id,
                    accent: AccentColors.of(context, cat.color).foreground,
                    onTap: () => setState(() => _category = cat.id),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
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
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.accent,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final color = accent ?? c.primary;
    return Material(
      color: selected ? color : c.surface,
      shape: StadiumBorder(side: BorderSide(color: selected ? color : c.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: 38,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? c.surface : c.ink,
            ),
          ),
        ),
      ),
    );
  }
}
