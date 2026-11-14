import '../../core/content/content.dart';
import '../../core/content/models.dart';

/// Texto en minúsculas y sin tildes, para buscar "psicologia" y encontrar
/// "Psicología".
String normalize(String s) {
  const from = 'áàäâéèëêíìïîóòöôúùüûñ';
  const to = 'aaaaeeeeiiiioooouuuun';
  final lower = s.toLowerCase();
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    out.write(i >= 0 ? to[i] : ch);
  }
  return out.toString();
}

/// Resultados de una búsqueda, agrupados por tipo.
class SearchResults {
  const SearchResults({
    this.concepts = const [],
    this.authors = const [],
    this.modules = const [],
    this.lessons = const [],
    this.references = const [],
  });

  /// Términos de la práctica por área, con el id del área.
  final List<({String categoryId, Concept concept})> concepts;
  final List<Author> authors;
  final List<Module> modules;
  final List<({Module module, Lesson lesson})> lessons;
  final List<Reference> references;

  bool get isEmpty =>
      concepts.isEmpty &&
      authors.isEmpty &&
      modules.isEmpty &&
      lessons.isEmpty &&
      references.isEmpty;

  int get total =>
      concepts.length +
      authors.length +
      modules.length +
      lessons.length +
      references.length;
}

/// Busca [query] en todo el contenido. Necesita al menos 2 letras.
SearchResults searchContent(Content content, String query) {
  final q = normalize(query.trim());
  if (q.length < 2) return const SearchResults();
  bool has(String? s) => s != null && normalize(s).contains(q);

  return SearchResults(
    concepts: [
      for (final entry in content.practice.entries)
        for (final c in entry.value.pairs)
          if (has(c.term) || has(c.definition))
            (categoryId: entry.key, concept: c),
    ].take(8).toList(),
    authors: content.authors
        .where(
          (a) =>
              has(a.name) || has(a.idea) || a.concepts.any((c) => has(c.term)),
        )
        .take(8)
        .toList(),
    modules: content.modules
        .where((m) => has(m.title) || has(m.description))
        .toList(),
    lessons: [
      for (final m in content.modules)
        for (final l in m.lessons)
          if (has(l.title) || has(l.summary) || l.keyPoints.any(has))
            (module: m, lesson: l),
    ].take(10).toList(),
    references: content.references.values
        .where((r) => has(r.title) || has(r.author))
        .take(8)
        .toList(),
  );
}
