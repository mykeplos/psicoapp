// Modelos del contenido de la app (lo que viene en assets/data/*.json).
//
// Son clases inmutables y simples: cada una sabe leerse desde el JSON con
// un constructor `fromJson`.

typedef Json = Map<String, dynamic>;

List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<String>();

/// Área de la psicología (clínica, organizacional, etc.).
class ModuleCategory {
  const ModuleCategory({
    required this.id,
    required this.name,
    required this.color,
  });

  factory ModuleCategory.fromJson(Json json) => ModuleCategory(
    id: json['id'] as String,
    name: json['name'] as String,
    color: json['color'] as String,
  );

  final String id;
  final String name;

  /// Nombre del color de acento (ver `AccentColors`).
  final String color;
}

/// Nivel de dificultad de un módulo.
class Level {
  const Level({required this.id, required this.name});

  factory Level.fromJson(Json json) =>
      Level(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;
}

/// Referencia bibliográfica.
class Reference {
  const Reference({
    required this.id,
    required this.author,
    required this.year,
    required this.title,
    required this.source,
    required this.kind,
  });

  factory Reference.fromJson(String id, Json json) => Reference(
    id: id,
    author: json['author'] as String,
    year: json['year'] as String,
    title: json['title'] as String,
    source: json['source'] as String,
    kind: json['kind'] as String,
  );

  final String id;
  final String author;
  final String year;
  final String title;
  final String source;

  /// Tipo: "Manual", "Artículo clásico", "Libro"...
  final String kind;

  /// Formato APA simple: "Autor (año). Título. Fuente."
  String get apa => '$author ($year). $title. $source.';
}

/// Una lección dentro de un módulo.
class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.minutes,
    required this.summary,
    required this.keyPoints,
    required this.referenceIds,
  });

  factory Lesson.fromJson(Json json) => Lesson(
    id: json['id'] as String,
    title: json['title'] as String,
    minutes: json['minutes'] as int,
    summary: json['summary'] as String,
    keyPoints: _strings(json['keyPoints']),
    referenceIds: _strings(json['references']),
  );

  final String id;
  final String title;
  final int minutes;
  final String summary;
  final List<String> keyPoints;
  final List<String> referenceIds;
}

/// Un módulo de estudio (por ejemplo "Entrevista clínica inicial").
class Module {
  const Module({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.levelId,
    required this.lessons,
    required this.referenceIds,
    required this.authorIds,
  });

  factory Module.fromJson(Json json) => Module(
    id: json['id'] as String,
    code: json['code'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    categoryId: json['category'] as String,
    levelId: json['level'] as String,
    lessons: (json['lessons'] as List<dynamic>)
        .map((l) => Lesson.fromJson(l as Json))
        .toList(growable: false),
    referenceIds: _strings(json['references']),
    authorIds: _strings(json['authors']),
  );

  final String id;
  final String code;
  final String title;
  final String description;
  final String categoryId;
  final String levelId;
  final List<Lesson> lessons;
  final List<String> referenceIds;
  final List<String> authorIds;

  /// Duración total estimada de las lecciones, en minutos.
  int get totalMinutes => lessons.fold(0, (sum, l) => sum + l.minutes);
}

/// Tipos de pregunta del prototipo.
enum QuestionType {
  multipleChoice('mc', 'Alternativas'),
  trueFalse('tf', 'Verdadero o falso'),
  multiSelect('multi', 'Selección múltiple'),
  fillBlank('fill', 'Completar'),
  order('order', 'Ordenar'),
  match('match', 'Unir'),
  classify('classify', 'Clasificar'),
  clinicalCase('case', 'Caso clínico'),

  /// Elegir al autor o autora entre retratos (preguntas de autores).
  who('who', '¿Quién fue?');

  const QuestionType(this.code, this.label);

  final String code;
  final String label;

  static QuestionType fromCode(String code) => values.firstWhere(
    (t) => t.code == code,
    orElse: () => throw FormatException('Tipo de pregunta desconocido: $code'),
  );
}

/// Pregunta de un quiz. Según el [type] usa unos campos u otros:
///
/// - `mc`, `case`, `fill`: [options] y [answer] (índice correcto).
/// - `tf`: [answer] es `true` o `false`.
/// - `multi`: [options] y [answer] (lista de índices correctos).
/// - `order`: [items] en el orden correcto.
/// - `match`: [pairs] (izquierda, derecha).
/// - `classify`: [categories] y [classifyItems] (texto, índice de categoría).
class Question {
  const Question({
    required this.type,
    required this.difficulty,
    required this.question,
    required this.explanation,
    this.clinicalCase,
    this.hint,
    this.options = const [],
    this.answer,
    this.items = const [],
    this.pairs = const [],
    this.categories = const [],
    this.classifyItems = const [],
  });

  factory Question.fromJson(Json json) {
    final type = QuestionType.fromCode(json['type'] as String);
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return Question(
      type: type,
      difficulty: json['difficulty'] as int? ?? 1,
      question: json['question'] as String,
      explanation: json['explanation'] as String? ?? '',
      clinicalCase: json['case'] as String?,
      hint: json['hint'] as String?,
      options: _strings(json['options']),
      answer: json['answer'],
      items: type == QuestionType.classify ? const [] : rawItems.cast<String>(),
      pairs: (json['pairs'] as List<dynamic>? ?? const [])
          .map((p) => (p as List<dynamic>).cast<String>())
          .map((p) => (left: p[0], right: p[1]))
          .toList(growable: false),
      categories: _strings(json['categories']),
      classifyItems: type == QuestionType.classify
          ? rawItems
                .map((i) => i as List<dynamic>)
                .map((i) => (text: i[0] as String, category: i[1] as int))
                .toList(growable: false)
          : const [],
    );
  }

  final QuestionType type;

  /// 1 = fácil, 2 = media, 3 = difícil.
  final int difficulty;
  final String question;
  final String explanation;
  final String? clinicalCase;

  /// Pista que se muestra bajo el enunciado (preguntas "¿Quién fue?").
  final String? hint;
  final List<String> options;

  /// `int`, `bool` o `List<int>` según el tipo.
  final Object? answer;
  final List<String> items;
  final List<({String left, String right})> pairs;
  final List<String> categories;
  final List<({String text, int category})> classifyItems;

  /// Mismo formato que assets/data/quizzes.json (para guardar errores).
  Json toJson() => {
    'type': type.code,
    'difficulty': difficulty,
    if (clinicalCase != null) 'case': clinicalCase,
    'hint': ?hint,
    'question': question,
    if (options.isNotEmpty) 'options': options,
    'answer': ?answer,
    if (type == QuestionType.classify)
      'items': [
        for (final i in classifyItems) [i.text, i.category],
      ]
    else if (items.isNotEmpty)
      'items': items,
    if (pairs.isNotEmpty)
      'pairs': [
        for (final p in pairs) [p.left, p.right],
      ],
    if (categories.isNotEmpty) 'categories': categories,
    'explanation': explanation,
  };
}

/// Término y su definición (conceptos de autores y práctica por área).
class Concept {
  const Concept({required this.term, required this.definition});

  factory Concept.fromJson(Json json) => Concept(
    term: json['term'] as String,
    definition: json['definition'] as String,
  );

  final String term;
  final String definition;
}

/// Escuela o corriente psicológica.
class School {
  const School({required this.id, required this.name, required this.color});

  factory School.fromJson(Json json) => School(
    id: json['id'] as String,
    name: json['name'] as String,
    color: json['color'] as String,
  );

  final String id;
  final String name;
  final String color;
}

/// Ficha de un autor o autora.
class Author {
  const Author({
    required this.id,
    required this.name,
    required this.years,
    required this.birthYear,
    required this.nationality,
    required this.schoolId,
    required this.areas,
    required this.idea,
    required this.concepts,
    required this.works,
    required this.relatedIds,
    required this.bio,
    this.funFact,
  });

  factory Author.fromJson(Json json) => Author(
    id: json['id'] as String,
    name: json['name'] as String,
    years: json['years'] as String,
    birthYear: json['birthYear'] as int,
    nationality: json['nationality'] as String,
    schoolId: json['school'] as String,
    areas: _strings(json['areas']),
    idea: json['idea'] as String,
    concepts: (json['concepts'] as List<dynamic>)
        .map((c) => Concept.fromJson(c as Json))
        .toList(growable: false),
    works: (json['works'] as List<dynamic>)
        .map((w) => w as Json)
        .map((w) => (title: w['title'] as String, year: w['year'] as String))
        .toList(growable: false),
    relatedIds: _strings(json['related']),
    bio: json['bio'] as String,
    funFact: json['funFact'] as String?,
  );

  final String id;
  final String name;
  final String years;
  final int birthYear;
  final String nationality;
  final String schoolId;
  final List<String> areas;
  final String idea;
  final List<Concept> concepts;
  final List<({String title, String year})> works;
  final List<String> relatedIds;
  final String bio;
  final String? funFact;
}

/// Afirmación de verdadero o falso para practicar por área.
class TrueFalse {
  const TrueFalse({
    required this.statement,
    required this.answer,
    required this.explanation,
  });

  factory TrueFalse.fromJson(Json json) => TrueFalse(
    statement: json['statement'] as String,
    answer: json['answer'] as bool,
    explanation: json['explanation'] as String,
  );

  final String statement;
  final bool answer;
  final String explanation;
}

/// Ejercicios libres de un área: términos pareados y verdadero o falso.
class AreaPractice {
  const AreaPractice({required this.pairs, required this.trueFalse});

  factory AreaPractice.fromJson(Json json) => AreaPractice(
    pairs: (json['pairs'] as List<dynamic>)
        .map((p) => Concept.fromJson(p as Json))
        .toList(growable: false),
    trueFalse: (json['trueFalse'] as List<dynamic>)
        .map((t) => TrueFalse.fromJson(t as Json))
        .toList(growable: false),
  );

  final List<Concept> pairs;
  final List<TrueFalse> trueFalse;
}
