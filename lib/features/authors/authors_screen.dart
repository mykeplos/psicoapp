import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../../core/content/models.dart';
import '../../core/widgets/common.dart';
import '../quiz/quiz_screen.dart';
import '../quiz/quiz_session.dart';
import 'author_portrait.dart';
import 'author_screen.dart';

enum _View { cards, map }

/// Abre el quiz de autores (pregunta la dificultad primero).
Future<void> startAuthorsQuiz(BuildContext context) async {
  final difficulty = await showDifficultySheet(context, 'Quiz de autores');
  if (difficulty == null || !context.mounted) return;
  final content = ContentScope.of(context);
  await QuizScreen.open(
    context,
    QuizSession.authors(content, difficulty),
    again: () => QuizSession.authors(content, difficulty),
  );
}

/// Autores: fichas con buscador y filtro por escuela, o mapa de escuelas.
class AuthorsScreen extends StatefulWidget {
  const AuthorsScreen({super.key});

  @override
  State<AuthorsScreen> createState() => _AuthorsScreenState();
}

/// Autores que coinciden con la búsqueda (nombre, idea o conceptos) y la
/// escuela elegida, ordenados por año de nacimiento.
List<Author> filterAuthors(
  List<Author> authors, {
  String query = '',
  String? schoolId,
}) {
  final q = query.trim().toLowerCase();
  return authors
      .where((a) => schoolId == null || a.schoolId == schoolId)
      .where(
        (a) =>
            q.isEmpty ||
            [
              a.name,
              a.idea,
              ...a.concepts.map((c) => c.term),
            ].join(' ').toLowerCase().contains(q),
      )
      .toList()
    ..sort((a, b) => a.birthYear.compareTo(b.birthYear));
}

class _AuthorsScreenState extends State<AuthorsScreen> {
  _View _view = _View.cards;
  String? _school;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final text = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text('Autores', style: text.headlineSmall),
                    Text(
                      '${content.authors.length} autores · '
                      '${content.schools.length} escuelas',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () => startAuthorsQuiz(context),
                icon: const Icon(Icons.bolt_rounded, size: 18),
                label: const Text('Quiz'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedButton<_View>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: _View.cards, label: Text('Fichas')),
              ButtonSegment(value: _View.map, label: Text('Mapa de escuelas')),
            ],
            selected: {_view},
            onSelectionChanged: (s) => setState(() => _view = s.first),
          ),
          const SizedBox(height: 16),
          if (_view == _View.cards) ..._cards(context) else const SchoolsMap(),
        ],
      ),
    );
  }

  List<Widget> _cards(BuildContext context) {
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final list = filterAuthors(
      content.authors,
      query: _query,
      schoolId: _school,
    );

    return [
      TextField(
        decoration: InputDecoration(
          hintText: 'Buscar autor, teoría o concepto',
          prefixIcon: const Icon(Icons.search_rounded),
          filled: true,
          fillColor: c.surface,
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
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Todas'),
              selected: _school == null,
              showCheckmark: false,
              onSelected: (_) => setState(() => _school = null),
            ),
            for (final s in content.schools)
              ChoiceChip(
                label: Text(s.name),
                selected: _school == s.id,
                showCheckmark: false,
                onSelected: (_) => setState(() => _school = s.id),
              ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      if (list.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 30),
          child: Column(
            spacing: 4,
            children: [
              Text(
                'Sin resultados',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                'Prueba con otro término.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        )
      else
        for (var i = 0; i < list.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Expanded(child: _AuthorCard(author: list[i])),
                  Expanded(
                    child: i + 1 < list.length
                        ? _AuthorCard(author: list[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
    ];
  }
}

class _AuthorCard extends StatelessWidget {
  const _AuthorCard({required this.author});

  final Author author;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final school = ContentScope.of(context).school(author.schoolId);
    final accent = AccentColors.of(context, school.color);

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => openAuthor(context, author.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
          child: Column(
            spacing: 6,
            children: [
              AuthorPortrait(author: author, size: 64),
              Text(
                author.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              Text(
                author.years,
                style: TextStyle(fontSize: 12, color: c.muted),
              ),
              const Spacer(),
              Tag(
                school.name,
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

/// Mapa de escuelas: árbol "Psicología" → escuelas → autores, ordenados
/// por año de nacimiento.
class SchoolsMap extends StatelessWidget {
  const SchoolsMap({super.key});

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          'Escuelas y autores ordenados por año de nacimiento. Toca un autor '
          'para ver su ficha.',
          style: text.bodySmall?.copyWith(height: 1.45),
        ),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            decoration: BoxDecoration(
              color: c.primary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Psicología',
              style: TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                color: c.onPrimary,
              ),
            ),
          ),
        ),
        for (final school in content.schools)
          _SchoolBranch(
            school: school,
            authors:
                content.authors.where((a) => a.schoolId == school.id).toList()
                  ..sort((a, b) => a.birthYear.compareTo(b.birthYear)),
          ),
      ],
    );
  }
}

class _SchoolBranch extends StatelessWidget {
  const _SchoolBranch({required this.school, required this.authors});

  final School school;
  final List<Author> authors;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final accent = AccentColors.of(context, school.color);

    return Container(
      margin: const EdgeInsets.only(left: 10),
      padding: const EdgeInsets.only(left: 14),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: c.line, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: accent.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    school.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: accent.foreground,
                    ),
                  ),
                ),
                Text(
                  '${authors.length}',
                  style: TextStyle(fontSize: 12, color: accent.foreground),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.only(left: 12),
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: c.line, width: 2)),
            ),
            child: Column(
              spacing: 6,
              children: [
                for (final a in authors)
                  Material(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => openAuthor(context, a.id),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          spacing: 10,
                          children: [
                            AuthorPortrait(author: a, size: 32),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 1,
                                children: [
                                  Text(
                                    a.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${a.years} · ${a.concepts.first.term}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: c.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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
