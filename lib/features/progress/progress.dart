import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/content/models.dart';
import '../quiz/quiz_engine.dart';

/// Resultado acumulado del quiz final de un módulo.
typedef FinalQuizRecord = ({int attempts, int bestScore});

/// Avance del estudiante: lecciones completadas y quizzes finales.
///
/// Por ahora vive solo en memoria (se pierde al cerrar la app). El guardado
/// en el teléfono llega en la Etapa 3 (issue #16).
class Progress extends ChangeNotifier {
  Progress({Set<String>? completedLessons})
    : _completed = {...?completedLessons};

  final Set<String> _completed;
  final Map<String, FinalQuizRecord> _finalQuizzes = {};

  /// Preguntas respondidas mal, por clave. Se conserva el orden de
  /// llegada y como máximo [maxMistakes].
  final Map<String, SourcedQuestion> _mistakes = {};
  static const maxMistakes = 80;

  // --- Errores ---

  List<SourcedQuestion> get mistakes => List.unmodifiable(_mistakes.values);

  /// Anota el resultado de una pregunta: si se respondió mal entra a la
  /// lista de errores; si se respondió bien, sale.
  void recordAnswer(Question question, String? moduleId, bool correct) {
    final key = questionKey(question);
    final had = _mistakes.remove(key) != null;
    if (!correct) {
      _mistakes[key] = (question: question, moduleId: moduleId);
      while (_mistakes.length > maxMistakes) {
        _mistakes.remove(_mistakes.keys.first);
      }
    }
    if (had || !correct) notifyListeners();
  }

  // --- Quiz final ---

  FinalQuizRecord? finalQuiz(Module module) => _finalQuizzes[module.id];

  int attemptsLeft(Module module) =>
      maxFinalAttempts - (finalQuiz(module)?.attempts ?? 0);

  bool passedFinal(Module module) =>
      (finalQuiz(module)?.bestScore ?? -1) >= passScore;

  /// Lecciones completas y quiz final aprobado.
  bool isCompleted(Module module) =>
      allLessonsDone(module) && passedFinal(module);

  /// Se puede rendir el quiz final: lecciones listas, no aprobado aún y
  /// quedan intentos.
  bool canTakeFinal(Module module) =>
      allLessonsDone(module) &&
      !passedFinal(module) &&
      attemptsLeft(module) > 0;

  void recordFinalQuiz(Module module, int score) {
    final prev = finalQuiz(module);
    _finalQuizzes[module.id] = (
      attempts: (prev?.attempts ?? 0) + 1,
      bestScore: max(score, prev?.bestScore ?? 0),
    );
    notifyListeners();
  }

  // --- Lecciones ---

  bool isLessonDone(String lessonId) => _completed.contains(lessonId);

  void completeLesson(String lessonId) {
    if (_completed.add(lessonId)) notifyListeners();
  }

  /// Lecciones completadas de [module].
  int doneCount(Module module) =>
      module.lessons.where((l) => isLessonDone(l.id)).length;

  /// Fracción de lecciones completadas de [module], de 0 a 1.
  double moduleProgress(Module module) =>
      module.lessons.isEmpty ? 0 : doneCount(module) / module.lessons.length;

  bool isStarted(Module module) => doneCount(module) > 0;

  bool allLessonsDone(Module module) =>
      doneCount(module) == module.lessons.length;

  /// Primera lección no completada, o `null` si están todas.
  Lesson? nextLesson(Module module) {
    for (final l in module.lessons) {
      if (!isLessonDone(l.id)) return l;
    }
    return null;
  }
}

/// Hace disponible el [Progress] y redibuja quien lo usa cuando cambia.
class ProgressScope extends InheritedNotifier<Progress> {
  const ProgressScope({
    super.key,
    required Progress progress,
    required super.child,
  }) : super(notifier: progress);

  static Progress of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ProgressScope>();
    assert(scope != null, 'No hay un ProgressScope sobre este widget.');
    return scope!.notifier!;
  }
}
