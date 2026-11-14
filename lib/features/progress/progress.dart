import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/content/models.dart' hide Json;
import '../quiz/quiz_engine.dart';
import 'progress_store.dart';

/// Resultado acumulado del quiz final de un módulo.
typedef FinalQuizRecord = ({int attempts, int bestScore});

/// Algo que la persona terminó: un quiz, un repaso, un mazo de tarjetas...
/// Con esto se calculan la racha y el calendario de constancia.
class Activity {
  const Activity({
    required this.at,
    required this.kind,
    this.moduleId,
    this.score,
    this.count,
  });

  factory Activity.fromJson(Json json) => Activity(
    at: DateTime.parse(json['at'] as String),
    kind: json['kind'] as String,
    moduleId: json['moduleId'] as String?,
    score: json['score'] as int?,
    count: json['count'] as int?,
  );

  final DateTime at;

  /// `final`, `review`, `mistakes`, `areaPairs`, `areaTrueFalse` o `cards`.
  final String kind;
  final String? moduleId;

  /// Nota de 0 a 100.
  final int? score;

  /// Cantidad de preguntas o tarjetas.
  final int? count;

  Json toJson() => {
    'at': at.toIso8601String(),
    'kind': kind,
    'moduleId': ?moduleId,
    'score': ?score,
    'count': ?count,
  };
}

/// Avance del estudiante: lecciones, quizzes finales, errores y actividad.
///
/// Cada cambio se guarda solo en el [store] (en el teléfono), así que el
/// avance se mantiene al cerrar y volver a abrir la app.
class Progress extends ChangeNotifier {
  Progress({ProgressStore? store, DateTime Function()? clock})
    : _store = store ?? MemoryProgressStore(),
      now = clock ?? DateTime.now;

  /// Lee lo guardado en [store]. Si no hay nada, parte de cero.
  static Future<Progress> load(
    ProgressStore store, {
    DateTime Function()? clock,
  }) async {
    final progress = Progress(store: store, clock: clock);
    final data = await store.load();
    if (data != null) progress._read(data);
    return progress;
  }

  final ProgressStore _store;

  /// Reloj (se puede reemplazar en las pruebas).
  final DateTime Function() now;

  static const maxMistakes = 80;
  static const maxActivities = 2000;

  final Set<String> _completed = {};
  final Map<String, FinalQuizRecord> _finalQuizzes = {};

  /// Preguntas respondidas mal, por clave, en orden de llegada.
  final Map<String, SourcedQuestion> _mistakes = {};
  final List<Activity> _activities = [];

  // --- Guardado ---

  @override
  void notifyListeners() {
    super.notifyListeners();
    _store.save(toJson());
  }

  /// Borra todo el avance (en memoria y en el teléfono).
  Future<void> reset() async {
    _completed.clear();
    _finalQuizzes.clear();
    _mistakes.clear();
    _activities.clear();
    super.notifyListeners();
    await _store.clear();
  }

  Json toJson() => {
    'version': 1,
    'completedLessons': _completed.toList(),
    'finalQuizzes': {
      for (final e in _finalQuizzes.entries)
        e.key: {'attempts': e.value.attempts, 'bestScore': e.value.bestScore},
    },
    'mistakes': [
      for (final m in _mistakes.values)
        {'moduleId': m.moduleId, 'question': m.question.toJson()},
    ],
    'activities': [for (final a in _activities) a.toJson()],
  };

  void _read(Json data) {
    _completed.addAll(
      (data['completedLessons'] as List<dynamic>? ?? const []).cast<String>(),
    );
    final finals = data['finalQuizzes'] as Json? ?? const {};
    for (final e in finals.entries) {
      final r = e.value as Json;
      _finalQuizzes[e.key] = (
        attempts: r['attempts'] as int,
        bestScore: r['bestScore'] as int,
      );
    }
    for (final m in data['mistakes'] as List<dynamic>? ?? const []) {
      final json = m as Json;
      final question = Question.fromJson(json['question'] as Json);
      _mistakes[questionKey(question)] = (
        question: question,
        moduleId: json['moduleId'] as String?,
      );
    }
    _activities.addAll([
      for (final a in data['activities'] as List<dynamic>? ?? const [])
        Activity.fromJson(a as Json),
    ]);
  }

  // --- Actividad ---

  List<Activity> get activities => List.unmodifiable(_activities);

  void recordActivity({
    required String kind,
    String? moduleId,
    int? score,
    int? count,
  }) {
    _activities.add(
      Activity(
        at: now(),
        kind: kind,
        moduleId: moduleId,
        score: score,
        count: count,
      ),
    );
    if (_activities.length > maxActivities) {
      _activities.removeRange(0, _activities.length - maxActivities);
    }
    notifyListeners();
  }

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

  int get completedLessonCount => _completed.length;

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
