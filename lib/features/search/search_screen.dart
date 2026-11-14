import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../../core/widgets/common.dart';
import '../authors/author_portrait.dart';
import '../authors/author_screen.dart';
import '../modules/lesson_screen.dart';
import '../modules/module_card.dart';
import '../modules/module_screen.dart';
import '../modules/reference_card.dart';
import 'search.dart';

/// Abre el buscador global.
Future<void> openSearch(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SearchScreen()));

/// Botón de lupa para los encabezados.
class SearchButton extends StatelessWidget {
  const SearchButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton.outlined(
    tooltip: 'Buscar en la app',
    onPressed: () => openSearch(context),
    icon: const Icon(Icons.search_rounded),
  );
}

/// Buscador global: conceptos, autores, módulos, lecciones y bibliografía.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final results = searchContent(content, _query);

    Widget header(String title, int count) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(title, style: text.titleMedium)),
          Text('$count', style: text.bodySmall),
        ],
      ),
    );

    void push(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            autofocus: true,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Buscar conceptos, autores, módulos…',
              filled: true,
              fillColor: c.surface,
              isDense: true,
              prefixIcon: const Icon(Icons.search_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: c.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: c.line),
              ),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          if (normalize(_query.trim()).length < 2)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Escribe al menos dos letras: un concepto, un autor, un ramo '
                'o un tema.',
                style: text.bodyMedium?.copyWith(color: c.muted),
              ),
            )
          else if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                spacing: 6,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: c.soft,
                    child: Icon(Icons.search_off_rounded, color: c.softInk),
                  ),
                  Text('Sin resultados', style: text.titleSmall),
                  Text('Prueba con otra palabra.', style: text.bodySmall),
                ],
              ),
            )
          else ...[
            if (results.concepts.isNotEmpty) ...[
              header('Conceptos', results.concepts.length),
              for (final (:categoryId, :concept) in results.concepts) ...[
                _ConceptTile(
                  categoryId: categoryId,
                  term: concept.term,
                  definition: concept.definition,
                ),
                const SizedBox(height: 8),
              ],
            ],
            if (results.authors.isNotEmpty) ...[
              header('Autores', results.authors.length),
              for (final a in results.authors) ...[
                _Tile(
                  leading: AuthorPortrait(author: a, size: 40),
                  title: a.name,
                  subtitle: '${content.school(a.schoolId).name} · ${a.years}',
                  onTap: () => push(AuthorScreen(authorId: a.id)),
                ),
                const SizedBox(height: 8),
              ],
            ],
            if (results.modules.isNotEmpty) ...[
              header('Módulos', results.modules.length),
              for (final m in results.modules) ...[
                ModuleCard(
                  module: m,
                  onTap: () => push(ModuleScreen(moduleId: m.id)),
                ),
                const SizedBox(height: 8),
              ],
            ],
            if (results.lessons.isNotEmpty) ...[
              header('Lecciones', results.lessons.length),
              for (final (:module, :lesson) in results.lessons) ...[
                _Tile(
                  leading: _CodeBadge(
                    code: module.code,
                    color: content.category(module.categoryId).color,
                  ),
                  title: lesson.title,
                  subtitle: '${module.title} · ${lesson.minutes} min',
                  onTap: () => push(
                    LessonScreen(moduleId: module.id, lessonId: lesson.id),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
            if (results.references.isNotEmpty) ...[
              header('Bibliografía', results.references.length),
              for (final r in results.references) ...[
                ReferenceCard(r, compact: true),
                const SizedBox(height: 8),
              ],
            ],
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            spacing: 12,
            children: [
              leading,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: c.muted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _CodeBadge extends StatelessWidget {
  const _CodeBadge({required this.code, required this.color});

  final String code;
  final String color;

  @override
  Widget build(BuildContext context) {
    final accent = AccentColors.of(context, color);
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        code,
        style: TextStyle(
          fontFamily: 'Sora',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: accent.foreground,
        ),
      ),
    );
  }
}

class _ConceptTile extends StatelessWidget {
  const _ConceptTile({
    required this.categoryId,
    required this.term,
    required this.definition,
  });

  final String categoryId;
  final String term;
  final String definition;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final category = ContentScope.of(context).category(categoryId);
    final accent = AccentColors.of(context, category.color);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Row(
            spacing: 6,
            children: [
              Expanded(
                child: Text(
                  term,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Tag(
                category.name,
                background: accent.background,
                foreground: accent.foreground,
              ),
            ],
          ),
          Text(definition, style: const TextStyle(fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }
}
