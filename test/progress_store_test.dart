import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:psicoapp/core/content/content.dart';
import 'package:psicoapp/core/content/models.dart';
import 'package:psicoapp/features/progress/progress.dart';
import 'package:psicoapp/features/progress/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Content content;
  setUpAll(() async => content = await Content.load(rootBundle));

  test('cada pregunta se guarda y se lee igual (toJson/fromJson)', () {
    for (final q in content.quizzes.values.expand((q) => q)) {
      final copy = Question.fromJson(q.toJson());
      expect(copy.toJson(), q.toJson(), reason: q.question);
      expect(copy.type, q.type);
      expect(copy.answer, q.answer);
    }
  });

  test('el progreso sobrevive a cerrar y abrir la app', () async {
    final store = MemoryProgressStore();
    final module = content.module('ec');
    final wrong = content.quizFor('ec').first;
    final day = DateTime(2026, 11, 14, 10, 30);

    final before = await Progress.load(store, clock: () => day);
    before
      ..completeLesson('ec-1')
      ..completeLesson('ec-2')
      ..recordFinalQuiz(module, 50)
      ..recordAnswer(wrong, 'ec', false)
      ..recordActivity(kind: 'review', moduleId: 'ec', score: 80, count: 7);

    // "Cerrar" la app: se crea un Progress nuevo desde lo guardado.
    final after = await Progress.load(store);
    expect(after.isLessonDone('ec-1'), isTrue);
    expect(after.isLessonDone('ec-2'), isTrue);
    expect(after.isLessonDone('ec-3'), isFalse);
    expect(after.finalQuiz(module), (attempts: 1, bestScore: 50));
    expect(after.mistakes.single.question.question, wrong.question);
    expect(after.mistakes.single.moduleId, 'ec');
    final activity = after.activities.single;
    expect(activity.at, day);
    expect(activity.kind, 'review');
    expect(activity.score, 80);
  });

  test('cada cambio se guarda', () async {
    final store = MemoryProgressStore();
    final progress = Progress(store: store)..completeLesson('ec-1');
    expect(store.saves, 1);
    progress.completeLesson('ec-1');
    expect(store.saves, 1, reason: 'repetir no cambia nada');
  });

  test('reiniciar borra todo', () async {
    final store = MemoryProgressStore();
    final progress = Progress(store: store)..completeLesson('ec-1');
    await progress.reset();
    expect(progress.isLessonDone('ec-1'), isFalse);
    expect(store.data, isNull);
  });

  test('guarda como máximo 2000 actividades', () {
    final progress = Progress();
    for (var i = 0; i < Progress.maxActivities + 5; i++) {
      progress.recordActivity(kind: 'review', score: i);
    }
    expect(progress.activities, hasLength(Progress.maxActivities));
    expect(progress.activities.first.score, 5);
  });

  group('en el teléfono (shared_preferences)', () {
    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
    });

    test('guarda y lee', () async {
      final store = DeviceProgressStore();
      final progress = await Progress.load(store);
      progress.completeLesson('tcc-1');
      await Future<void>.delayed(Duration.zero);

      final again = await Progress.load(DeviceProgressStore());
      expect(again.isLessonDone('tcc-1'), isTrue);
    });

    test('si lo guardado está dañado, parte de cero', () async {
      await SharedPreferencesAsync().setString(
        DeviceProgressStore.key,
        '{esto no es json',
      );
      final progress = await Progress.load(DeviceProgressStore());
      expect(progress.completedLessonCount, 0);
    });
  });
}
