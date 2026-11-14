import 'package:material_ui/material_ui.dart';

import '../../core/content/models.dart';

/// Avance del estudiante: qué lecciones completó.
///
/// Por ahora vive solo en memoria (se pierde al cerrar la app). El guardado
/// en el teléfono llega en la Etapa 3 (issue #16).
class Progress extends ChangeNotifier {
  Progress({Set<String>? completedLessons})
    : _completed = {...?completedLessons};

  final Set<String> _completed;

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
