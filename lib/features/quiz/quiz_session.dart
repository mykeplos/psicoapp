import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/content/content.dart';
import '../../core/content/models.dart';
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

  /// Nota de 0 a 100.
  int get score =>
      items.isEmpty ? 0 : (correctCount * 100 / items.length).round();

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
