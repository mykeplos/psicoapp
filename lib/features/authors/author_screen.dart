import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content.dart';
import '../../core/content/content_scope.dart';
import '../../core/content/models.dart';
import '../modules/module_card.dart';
import '../modules/module_screen.dart';
import '../modules/reference_card.dart';
import 'author_portrait.dart';

/// Abre la ficha de un autor.
Future<void> openAuthor(BuildContext context, String authorId) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AuthorScreen(authorId: authorId)),
    );

/// Nombre en formato APA: "Sigmund Freud" → "Freud, S."
String apaName(String name) {
  final parts = name.split(' ').where((p) => p.isNotEmpty).toList();
  final last = parts.removeLast();
  return '$last, ${parts.map((p) => '${p[0]}.').join(' ')}';
}

String _plain(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[áà]'), 'a')
    .replaceAll(RegExp('[éè]'), 'e')
    .replaceAll(RegExp('[íì]'), 'i')
    .replaceAll(RegExp('[óò]'), 'o')
    .replaceAll(RegExp('[úùü]'), 'u')
    .replaceAll('ñ', 'n');

/// Referencias de la biblioteca escritas por [author] (por apellido).
List<Reference> referencesBy(Content content, Author author) {
  final last = _plain(author.name.split(' ').last);
  return content.references.values
      .where((r) => _plain(r.author).contains('$last,'))
      .toList();
}

const _areaNames = {
  'clinica': 'Clínica',
  'organizacional': 'Organizacional',
  'forense': 'Forense',
  'educacional': 'Educacional',
  'social': 'Social',
  'sistemica': 'Sistémica',
  'transversal': 'Transversal',
};

/// Ficha de un autor o autora.
class AuthorScreen extends StatelessWidget {
  const AuthorScreen({super.key, required this.authorId});

  final String authorId;

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final author = content.author(authorId);
    final school = content.school(author.schoolId);
    final accent = AccentColors.of(context, school.color);
    final modules = content.modules
        .where((m) => m.authorIds.contains(author.id))
        .toList();
    final readings = referencesBy(content, author);
    final keyWork = author.works.first;

    final rows = [
      ('Años', author.years),
      ('Origen', author.nationality),
      ('Escuela', school.name),
      ('Áreas', author.areas.map((a) => _areaNames[a] ?? a).join(', ')),
      ('Obra clave', '${keyWork.title} (${keyWork.year})'),
    ];

    Widget section(String title, Widget child, {String? trailing}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: text.titleMedium)),
            if (trailing != null)
              Text(trailing, style: text.bodySmall?.copyWith(fontSize: 12)),
          ],
        ),
        child,
      ],
    );

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Ficha de autor',
          style: text.titleSmall?.copyWith(fontSize: 15),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          // Ficha tipo "infobox".
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: c.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: accent.background,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  alignment: Alignment.center,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: c.surface, width: 4),
                    ),
                    child: AuthorPortrait(author: author, size: 104),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                  child: Column(
                    spacing: 4,
                    children: [
                      Text(
                        author.name,
                        textAlign: TextAlign.center,
                        style: text.headlineSmall?.copyWith(fontSize: 24),
                      ),
                      Text(school.name, style: text.bodySmall),
                    ],
                  ),
                ),
                for (final (label, value) in rows)
                  Container(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: c.track)),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 96,
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: c.muted,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            value,
                            style: const TextStyle(fontSize: 14, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          section(
            'Idea central',
            Text(author.idea, style: text.bodyMedium?.copyWith(height: 1.55)),
          ),
          const SizedBox(height: 18),
          section(
            'Biografía',
            Text(
              author.bio,
              style: text.bodyMedium?.copyWith(height: 1.6, color: c.ink2),
            ),
          ),
          if (author.funFact != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.amberSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Icon(
                        Icons.sentiment_satisfied_alt_rounded,
                        color: c.amberInk,
                      ),
                      Text(
                        'Dato curioso',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: c.amberInk,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    author.funFact!,
                    style: TextStyle(fontSize: 15, height: 1.5, color: c.ink),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          section(
            'Conceptos básicos',
            Column(
              spacing: 8,
              children: [
                for (final concept in author.concepts)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          concept.term,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: accent.foreground,
                          ),
                        ),
                        Text(
                          concept.definition,
                          style: const TextStyle(fontSize: 14, height: 1.45),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          section(
            'Bibliografía',
            trailing: '${author.works.length} obras',
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  for (final (i, work) in author.works.indexed)
                    Container(
                      decoration: BoxDecoration(
                        border: i < author.works.length - 1
                            ? Border(bottom: BorderSide(color: c.track))
                            : null,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        spacing: 10,
                        children: [
                          SizedBox(
                            width: 74,
                            child: Text(
                              work.year,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: accent.foreground,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              work.title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                                height: 1.35,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Copiar cita',
                            icon: Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: c.muted,
                            ),
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(
                                  text:
                                      '${apaName(author.name)} (${work.year}). '
                                      '${work.title}.',
                                ),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  const SnackBar(content: Text('Cita copiada')),
                                );
                            },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (author.relatedIds.isNotEmpty) ...[
            const SizedBox(height: 18),
            section(
              'Relacionado con',
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final id in author.relatedIds)
                    AuthorChip(author: content.author(id), replace: true),
                ],
              ),
            ),
          ],
          if (modules.isNotEmpty) ...[
            const SizedBox(height: 18),
            section(
              'Se estudia en',
              Column(
                spacing: 8,
                children: [
                  for (final m in modules)
                    ModuleCard(
                      module: m,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ModuleScreen(moduleId: m.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (readings.isNotEmpty) ...[
            const SizedBox(height: 18),
            section(
              'Lecturas en la biblioteca',
              Column(
                spacing: 8,
                children: [
                  for (final r in readings) ReferenceCard(r, compact: true),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'Ficha elaborada con fines de estudio. El retrato es una '
            'ilustración con sus iniciales.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// Píldora con retrato y nombre que abre la ficha del autor.
class AuthorChip extends StatelessWidget {
  const AuthorChip({super.key, required this.author, this.replace = false});

  final Author author;

  /// Reemplaza la ficha actual en vez de apilar otra (desde "Relacionado").
  final bool replace;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Material(
      color: c.surface,
      shape: StadiumBorder(side: BorderSide(color: c.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () {
          if (replace) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => AuthorScreen(authorId: author.id),
              ),
            );
          } else {
            openAuthor(context, author.id);
          }
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              AuthorPortrait(author: author, size: 28),
              Text(
                author.name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
