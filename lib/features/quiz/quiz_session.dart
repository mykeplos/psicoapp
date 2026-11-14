import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/content/content.dart';
import '../../core/content/models.dart';
import '../authors/author_questions.dart';
import 'quiz_engine.dart';

/// Un quiz en curso: lista de preguntas, pregunta actual y resultados.
class QuizSession extends ChangeNotifier {
  QuizSession({
    required this.kind,
    required this.title,
    required this.items,
    required this.difficulty,
    this.moduleId,
    Random? random,
  }) : random = random ?? Random();

  /// Quiz final de un módulo: 8 preguntas variadas de todo el banco.
  factory QuizSession.finalExam(
    Content content,
    Module module, {
    Random? random,
  }) {
    final r = random ?? Random();
    final pool = [
      for (final q in content.quizFor(module.id))
        (question: q, moduleId: module.id),
    ];
    return QuizSession(
      kind: QuizKind.finalExam,
      title: 'Quiz final · ${module.title}',
      moduleId: module.id,
      difficulty: Difficulty.mixed,
      random: r,
      items: [
        for (final q in pickVaried(pool, 8, r))
          QuizItem(q.question, moduleId: q.moduleId, random: r),
      ],
    );
  }

  /// Repaso de un módulo: 7 preguntas según la dificultad.
  factory QuizSession.review(
    Content content,
    Module module,
    Difficulty difficulty, {
    Random? random,
  }) {
    final r = random ?? Random();
    final pool = [
      for (final q in content.quizFor(module.id))
        (question: q, moduleId: module.id),
    ];
    return QuizSession(
      kind: QuizKind.review,
      title: 'Repaso · ${module.title}',
      moduleId: module.id,
      difficulty: difficulty,
      random: r,
      items: [
        for (final q in pickByDifficulty(pool, difficulty, 7, r))
          QuizItem(q.question, moduleId: q.moduleId, random: r),
      ],
    );
  }

  /// Quiz del día: 5 preguntas de los módulos ya empezados (o de todos si
  /// todavía no empieza ninguno) y 2 de autores, según la dificultad.
  factory QuizSession.daily(
    Content content,
    List<Module> startedModules,
    Difficulty difficulty, {
    Random? random,
  }) {
    final r = random ?? Random();
    final modules = startedModules.isEmpty ? content.modules : startedModules;
    final pool = [
      for (final m in modules)
        for (final q in content.quizFor(m.id)) (question: q, moduleId: m.id),
    ];
    return QuizSession(
      kind: QuizKind.daily,
      title: 'Quiz del día',
      difficulty: difficulty,
      random: r,
      items: [
        for (final q in pickByDifficulty(pool, difficulty, 5, r))
          QuizItem(q.question, moduleId: q.moduleId, random: r),
        for (final q in AuthorQuestionGenerator(
          content,
          random: r,
        ).questions(2, difficulty))
          QuizItem(q, random: r),
      ]..shuffle(r),
    );
  }

  /// Quiz de autores: 8 preguntas generadas desde las fichas.
  factory QuizSession.authors(
    Content content,
    Difficulty difficulty, {
    Random? random,
  }) {
    final r = random ?? Random();
    return QuizSession(
      kind: QuizKind.authors,
      title: 'Quiz de autores',
      difficulty: difficulty,
      random: r,
      items: [
        for (final q in AuthorQuestionGenerator(
          content,
          random: r,
        ).questions(8, difficulty))
          QuizItem(q, random: r),
      ],
    );
  }

  /// Repaso de errores: hasta 8 preguntas que se respondieron mal.
  factory QuizSession.mistakes(
    List<SourcedQuestion> mistakes, {
    Random? random,
  }) {
    final r = random ?? Random();
    final list = [...mistakes]..shuffle(r);
    return QuizSession(
      kind: QuizKind.mistakes,
      title: 'Repasar mis errores',
      difficulty: Difficulty.mixed,
      random: r,
      items: [
        for (final q in list.take(8))
          QuizItem(q.question, moduleId: q.moduleId, random: r),
      ],
    );
  }

  /// Práctica de un área: 3 rondas de 5 parejas concepto–definición.
  factory QuizSession.areaPairs(
    AreaPractice practice,
    String areaName, {
    Random? random,
  }) {
    final r = random ?? Random();
    final pairs = ([...practice.pairs]..shuffle(r)).take(15).toList();
    final rounds = [
      for (var i = 0; i < pairs.length; i += 5)
        pairs.sublist(i, min(i + 5, pairs.length)),
    ];
    return QuizSession(
      kind: QuizKind.areaPairs,
      title: 'Términos pareados · $areaName',
      difficulty: Difficulty.medium,
      random: r,
      items: [
        for (final (i, round) in rounds.indexed)
          QuizItem(
            Question(
              type: QuestionType.match,
              difficulty: 2,
              question:
                  'Ronda ${i + 1} de ${rounds.length}: une cada concepto '
                  'con su definición.',
              explanation:
                  'Repasa las parejas que te costaron: aparecerán en otras '
                  'rondas.',
              pairs: [
                for (final p in round) (left: p.term, right: p.definition),
              ],
            ),
            random: r,
          ),
      ],
    );
  }

  /// Práctica de un área: 10 afirmaciones de verdadero o falso.
  factory QuizSession.areaTrueFalse(
    AreaPractice practice,
    String areaName, {
    Random? random,
  }) {
    final r = random ?? Random();
    final list = ([...practice.trueFalse]..shuffle(r)).take(10);
    return QuizSession(
      kind: QuizKind.areaTrueFalse,
      title: 'Verdadero o falso · $areaName',
      difficulty: Difficulty.easy,
      random: r,
      items: [
        for (final t in list)
          QuizItem(
            Question(
              type: QuestionType.trueFalse,
              difficulty: 1,
              question: t.statement,
              explanation: t.explanation,
              answer: t.answer,
            ),
            random: r,
          ),
      ],
    );
  }

  final QuizKind kind;
  final String title;
  final String? moduleId;
  final Difficulty difficulty;
  final List<QuizItem> items;
  final Random random;

  int _index = 0;
  bool _checked = false;
  final List<bool> _results = [];

  int get index => _index;
  bool get checked => _checked;
  QuizItem get current => items[_index];
  bool get isLast => _index == items.length - 1;
  bool get isFinished => _results.length == items.length && _finished;
  bool _finished = false;

  /// Resultado de cada pregunta ya comprobada (`true` = correcta).
  List<bool> get results => List.unmodifiable(_results);
  int get correctCount => _results.where((ok) => ok).length;

  /// En términos pareados se cuenta cada pareja, no cada ronda.
  ({int correct, int total}) get pairTotals => (
    correct: items.fold(0, (sum, i) => sum + i.correctPairs),
    total: items.fold(0, (sum, i) => sum + i.question.pairs.length),
  );

  /// Nota de 0 a 100.
  int get score {
    if (kind == QuizKind.areaPairs) {
      final t = pairTotals;
      return t.total == 0 ? 0 : (t.correct * 100 / t.total).round();
    }
    return items.isEmpty ? 0 : (correctCount * 100 / items.length).round();
  }

  bool get canHint =>
      difficulty.allowsHints &&
      !_checked &&
      current.type != QuestionType.trueFalse &&
      !current.hinted;

  /// Llama esto después de modificar la respuesta actual.
  void changed() => notifyListeners();

  void hint() {
    if (!canHint) return;
    current.giveHint(random);
    notifyListeners();
  }

  /// Corrige la pregunta actual.
  void check() {
    if (_checked || !current.isReady) return;
    _checked = true;
    _results.add(current.isCorrect);
    notifyListeners();
  }

  /// Pasa a la siguiente pregunta o termina el quiz.
  void next() {
    if (!_checked) return;
    if (isLast) {
      _finished = true;
    } else {
      _index++;
      _checked = false;
    }
    notifyListeners();
  }
}
