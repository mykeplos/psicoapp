import 'package:flutter_test/flutter_test.dart';
import 'package:psicoapp/features/home/home_screen.dart';
import 'package:psicoapp/features/progress/progress.dart';
import 'package:psicoapp/features/progress/progress_store.dart';
import 'package:psicoapp/features/progress/streak.dart';
import 'package:psicoapp/features/progress/streak_screen.dart';

import 'helpers.dart';

/// Progreso con actividades en los días indicados (días antes de "hoy").
Future<Progress> progressWith(List<int> daysAgo, {DateTime? today}) async {
  final now = today ?? DateTime(2026, 11, 14, 20);
  final data = {
    'activities': [
      for (final d in daysAgo)
        {
          'at': DateTime(
            now.year,
            now.month,
            now.day - d,
            10,
          ).toIso8601String(),
          'kind': 'review',
          'score': 80,
        },
    ],
  };
  return Progress.load(MemoryProgressStore(data), clock: () => now);
}

void main() {
  group('racha', () {
    test('sin actividad es 0', () async {
      final p = await progressWith([]);
      expect(p.currentStreak, 0);
      expect(p.bestStreak, 0);
      expect(p.activeToday, isFalse);
    });

    test('cuenta días seguidos hasta hoy', () async {
      final p = await progressWith([0, 1, 2, 2, 5]);
      expect(p.currentStreak, 3);
      expect(p.activeToday, isTrue);
    });

    test('si hoy aún no hay actividad, la racha de ayer sigue viva', () async {
      final p = await progressWith([1, 2]);
      expect(p.currentStreak, 2);
      expect(p.activeToday, isFalse);
    });

    test('un día completo sin actividad la corta', () async {
      final p = await progressWith([2, 3, 4]);
      expect(p.currentStreak, 0);
      expect(p.bestStreak, 3);
    });

    test('funciona al cruzar un cambio de mes', () async {
      final p = await progressWith([0, 1, 2], today: DateTime(2026, 12, 1, 9));
      expect(p.currentStreak, 3);
    });

    test('la intensidad del calendario sigue la escala 1, 2, 3–4, 5+', () {
      expect([0, 1, 2, 3, 4, 5, 9].map(heatLevel), [0, 1, 2, 3, 3, 4, 4]);
    });

    test('al terminar una actividad se enciende el día', () {
      final p = Progress(clock: () => DateTime(2026, 11, 14, 9));
      expect(p.activeToday, isFalse);
      p.recordActivity(kind: 'cards', score: 50, count: 12);
      expect(p.activeToday, isTrue);
      expect(p.currentStreak, 1);
      expect(p.averageScore, 50);
    });
  });

  test('fecha larga en español', () {
    expect(longDate(DateTime(2026, 11, 14)), 'sábado 14 de noviembre');
  });

  group('inicio', () {
    testWidgets('muestra continuar, racha y quiz del día', (tester) async {
      final progress = await tester.runAsync(() => progressWith([0, 1]));
      await pumpPsicoApp(tester, progress: progress);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('EMPIEZA AQUÍ'), findsOneWidget);
      expect(find.text('Entrevista clínica inicial'), findsOneWidget);
      expect(find.text('2 días'), findsOneWidget);
      expect(find.text('Quiz del día'), findsOneWidget);
      expect(find.text('FIGURA DEL DÍA'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('después de una lección, propone continuar', (tester) async {
      final progress = Progress()..completeLesson('tcc-1');
      await pumpPsicoApp(tester, progress: progress);

      expect(find.text('CONTINÚA DONDE QUEDASTE'), findsOneWidget);
      expect(
        find.text('Lección 2 · Pensamientos automáticos y distorsiones'),
        findsOneWidget,
      );
    });

    testWidgets('la racha abre la pantalla de constancia', (tester) async {
      final progress = await tester.runAsync(() => progressWith([0, 1, 2]));
      await pumpPsicoApp(tester, progress: progress);

      await tester.tap(find.text('RACHA SOSTENIDA'));
      await tester.pumpAndSettle();
      expect(find.byType(StreakScreen), findsOneWidget);
      expect(find.text('3 días'), findsOneWidget);
      expect(find.text('Hoy ya sumaste un día.'), findsOneWidget);
      expect(find.text('Repaso'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('el quiz del día pide dificultad y trae 7 preguntas', (
      tester,
    ) async {
      await pumpPsicoApp(tester);
      await tester.tap(find.text('Quiz del día'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mixto'));
      await tester.pumpAndSettle();
      expect(find.text('PREGUNTA 1 DE 7'), findsOneWidget);
    });
  });
}
