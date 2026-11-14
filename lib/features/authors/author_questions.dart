// Preguntas generadas automáticamente a partir de las fichas de autores
// (igual que `genAuthorQ` del prototipo).

import 'dart:math';

import '../../core/content/content.dart';
import '../../core/content/models.dart';
import '../quiz/quiz_engine.dart';

/// Genera preguntas sobre autores. Cada nivel tiene sus propios tipos:
///
/// - 1 (fácil): V/F de escuela, V/F de concepto, escuela, origen.
/// - 2 (medio): quién desarrolló un concepto, quién escribió una obra,
///   década de nacimiento, concepto a partir de su definición, obra.
/// - 3 (difícil): línea de tiempo, unir autor y concepto, quién (entre
///   autores de la misma escuela), dato curioso.
class AuthorQuestionGenerator {
  AuthorQuestionGenerator(this.content, {Random? random})
    : random = random ?? Random();

  final Content content;
  final Random random;

  List<Author> get _all => content.authors;

  T _one<T>(List<T> list) => list[random.nextInt(list.length)];

  List<T> _pick<T>(Iterable<T> list, int n) =>
      (list.toList()..shuffle(random)).take(n).toList();

  /// [n] autores distintos de [a], de la misma escuela si [sameSchool].
  List<Author> _others(Author a, int n, {bool sameSchool = false}) => _pick(
    _all.where(
      (x) =>
          x.id != a.id &&
          (sameSchool ? x.schoolId == a.schoolId : x.schoolId != a.schoolId),
    ),
    n,
  );

  /// Distractores difíciles: de la misma escuela y, si faltan, de otras.
  List<Author> _hardOthers(Author a, int n) {
    final same = _others(a, n, sameSchool: true);
    return same.length >= n ? same : [...same, ..._others(a, n - same.length)];
  }

  String _schoolName(Author a) => content.school(a.schoolId).name;

  /// Una pregunta de nivel [level] sobre un autor de [pool].
  Question generate(List<Author> pool, int level) {
    final a = _one(pool);
    final kinds = switch (level) {
      1 => ['tfschool', 'mcschool', 'tffact', 'mcorigin'],
      2 => ['whoconcept', 'whowork', 'mcyear', 'defconcept', 'mcwork'],
      _ => ['timeline', 'match', 'whohard', 'whofun'],
    };

    switch (_one(kinds)) {
      case 'tfschool':
        final truthy = random.nextBool();
        final school = truthy
            ? content.school(a.schoolId)
            : _one(content.schools.where((s) => s.id != a.schoolId).toList());
        return Question(
          type: QuestionType.trueFalse,
          difficulty: 1,
          question: '${a.name} se asocia a la escuela «${school.name}».',
          answer: truthy,
          explanation:
              '${a.name} forma parte de la escuela «${_schoolName(a)}».',
        );
      case 'tffact':
        final truthy = random.nextBool();
        final concept = truthy
            ? a.concepts.first.term
            : _one(_all.where((x) => x.schoolId != a.schoolId).toList())
                  .concepts
                  .first
                  .term;
        return Question(
          type: QuestionType.trueFalse,
          difficulty: 1,
          question: 'El concepto «$concept» proviene de la obra de ${a.name}.',
          answer: truthy,
          explanation:
              'Conceptos clave de ${a.name}: '
              '${a.concepts.map((c) => c.term).join(', ')}.',
        );
      case 'mcschool':
        final options = [
          content.school(a.schoolId),
          ..._pick(content.schools.where((s) => s.id != a.schoolId), 3),
        ]..shuffle(random);
        return Question(
          type: QuestionType.multipleChoice,
          difficulty: 1,
          question: '¿Con qué escuela se asocia a ${a.name}?',
          options: [for (final s in options) s.name],
          answer: options.indexWhere((s) => s.id == a.schoolId),
          explanation: a.idea,
        );
      case 'mcorigin':
        final others = {for (final x in _all) x.nationality}.where(
          (n) =>
              n != a.nationality &&
              !n.contains(a.nationality) &&
              !a.nationality.contains(n),
        );
        final options = [a.nationality, ..._pick(others, 3)]..shuffle(random);
        return Question(
          type: QuestionType.multipleChoice,
          difficulty: 1,
          question: '¿Cuál es el origen de ${a.name}?',
          options: options,
          answer: options.indexOf(a.nationality),
          explanation: 'Origen de ${a.name}: ${a.nationality}.',
        );
      case 'defconcept':
        final c = _one(a.concepts);
        final options = [
          c.term,
          for (final x in _pick(_all.where((x) => x.id != a.id), 3))
            x.concepts.first.term,
        ]..shuffle(random);
        return Question(
          type: QuestionType.multipleChoice,
          difficulty: 2,
          question:
              '¿Qué concepto corresponde a esta definición? «${c.definition}»',
          options: options,
          answer: options.indexOf(c.term),
          explanation: '«${c.term}» es un concepto de ${a.name}.',
        );
      case 'mcwork':
        final w = _one(a.works);
        final options = [
          w.title,
          for (final x in _others(a, 3)) x.works.first.title,
        ]..shuffle(random);
        return Question(
          type: QuestionType.multipleChoice,
          difficulty: 2,
          question: '¿Cuál de estas obras escribió ${a.name}?',
          options: options,
          answer: options.indexOf(w.title),
          explanation: '${a.name} publicó «${w.title}» en ${w.year}.',
        );
      case 'mcyear':
        final decade = a.birthYear ~/ 10 * 10;
        final decades = [decade, decade - 20, decade + 20, decade + 40]
          ..shuffle(random);
        return Question(
          type: QuestionType.multipleChoice,
          difficulty: 2,
          question: '¿En qué década nació ${a.name}?',
          options: [for (final d in decades) 'En la década de $d'],
          answer: decades.indexOf(decade),
          explanation: '${a.name} nació en ${a.birthYear}.',
        );
      case 'whoconcept' || 'whohard':
        final hard = level >= 3;
        final c = _one(a.concepts);
        final options = [a, ...(hard ? _hardOthers(a, 3) : _others(a, 3))]
          ..shuffle(random);
        return Question(
          type: QuestionType.who,
          difficulty: hard ? 3 : 2,
          question: '¿Quién desarrolló el concepto «${c.term}»?',
          hint: hard ? null : c.definition,
          options: [for (final x in options) x.id],
          answer: options.indexOf(a),
          explanation: 'Es ${a.name}. ${a.idea}',
        );
      case 'whowork':
        final w = _one(a.works);
        final options = [a, ..._others(a, 3)]..shuffle(random);
        return Question(
          type: QuestionType.who,
          difficulty: 2,
          question: '¿Quién escribió «${w.title}» (${w.year})?',
          options: [for (final x in options) x.id],
          answer: options.indexOf(a),
          explanation:
              'La escribió ${a.name}, de la escuela «${_schoolName(a)}».',
        );
      case 'whofun':
        final options = [a, ..._hardOthers(a, 3)]..shuffle(random);
        final lastName = a.name.split(' ').last;
        return Question(
          type: QuestionType.who,
          difficulty: 3,
          question: '¿A quién corresponde este dato curioso?',
          hint: (a.funFact ?? a.idea).replaceAll(lastName, '___'),
          options: [for (final x in options) x.id],
          answer: options.indexOf(a),
          explanation: a.funFact ?? a.idea,
        );
      case 'timeline':
        final set = <Author>[];
        for (final x in _pick(_all, _all.length)) {
          if (set.length == 5) break;
          if (set.every((y) => (y.birthYear - x.birthYear).abs() >= 3)) {
            set.add(x);
          }
        }
        set.sort((p, q) => p.birthYear.compareTo(q.birthYear));
        return Question(
          type: QuestionType.order,
          difficulty: 3,
          question:
              'Línea de tiempo: ordena por año de nacimiento, de quien nació '
              'antes a quien nació después.',
          items: [for (final x in set) x.name],
          explanation:
              'Orden de nacimiento: '
              '${set.map((x) => '${x.name} (${x.birthYear})').join(' → ')}.',
        );
      default: // match
        final set = [a, ..._hardOthers(a, 3)];
        Concept conceptOf(Author x) =>
            x.concepts.length > 1 ? x.concepts[1] : x.concepts.first;
        return Question(
          type: QuestionType.match,
          difficulty: 3,
          question: 'Une cada autor o autora con uno de sus conceptos.',
          pairs: [
            for (final x in set) (left: x.name, right: conceptOf(x).term),
          ],
          explanation:
              '${set.map((x) => '${x.name}: ${conceptOf(x).term}').join('; ')}.',
        );
    }
  }

  /// [n] preguntas distintas según la [difficulty].
  List<Question> questions(int n, Difficulty difficulty) {
    final out = <Question>[];
    for (var guard = 0; out.length < n && guard < 80; guard++) {
      final q = generate(_all, _one(difficulty.levels));
      if (!out.any((x) => x.question == q.question)) out.add(q);
    }
    return out;
  }
}
