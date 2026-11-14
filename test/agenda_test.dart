import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:psicoapp/features/progress/progress_store.dart';
import 'package:psicoapp/features/schedule/agenda_view.dart';
import 'package:psicoapp/features/schedule/career.dart';

import 'helpers.dart';

/// Miércoles 18 de noviembre de 2026, 10:15.
DateTime wednesday() => DateTime(2026, 11, 18, 10, 15);

Career careerWithEvents({ProgressStore? store}) {
  final career = Career(store: store, clock: wednesday);
  for (final (id, type, title, start) in [
    ('1', EventType.exam, 'Prueba 1 Psicopatología', DateTime(2026, 11, 20, 9)),
    ('2', EventType.study, 'Repasar TCC', DateTime(2026, 11, 18, 18)),
    ('3', EventType.deliverable, 'Informe de caso', DateTime(2026, 11, 18, 23)),
    ('4', EventType.exam, 'Examen final', DateTime(2026, 12, 20, 9)),
    ('5', EventType.exam, 'Prueba pasada', DateTime(2026, 11, 10, 9)),
  ]) {
    career.saveEvent(
      AgendaEvent(id: id, type: type, title: title, start: start),
    );
  }
  return career;
}

void main() {
  test('actividades de un día, ordenadas por hora', () {
    final career = careerWithEvents();
    final today = career.eventsOn(DateTime(2026, 11, 18));
    expect(today.map((e) => e.title), ['Repasar TCC', 'Informe de caso']);
    expect(career.hasEventsOn(DateTime(2026, 11, 19)), isFalse);
  });

  test('próximas evaluaciones: solo pruebas y entregas de 14 días', () {
    final upcoming = careerWithEvents().upcomingEvaluations();
    expect(upcoming.map((e) => e.title), [
      'Informe de caso',
      'Prueba 1 Psicopatología',
    ]);
  });

  test('días que faltan', () {
    final now = wednesday();
    expect(daysUntil(now, DateTime(2026, 11, 18, 23)), 'Hoy');
    expect(daysUntil(now, DateTime(2026, 11, 19, 8)), 'Mañana');
    expect(daysUntil(now, DateTime(2026, 11, 25)), 'En 7 días');
  });

  test('la agenda se guarda y se vuelve a leer', () async {
    final store = MemoryProgressStore();
    careerWithEvents(store: store);
    final again = await Career.load(store);
    expect(again.events, hasLength(5));
    expect(again.events.first.type, EventType.exam);
    expect(again.events.first.start, DateTime(2026, 11, 20, 9));
  });

  testWidgets('la agenda muestra la semana y las actividades del día', (
    tester,
  ) async {
    await pumpPsicoApp(tester, career: careerWithEvents());
    await openTab(tester, 'Horario');
    await tester.tap(find.text('Agenda'));
    await tester.pumpAndSettle();

    expect(find.text('Próximas evaluaciones'), findsOneWidget);
    expect(find.text('Miércoles 18 · Hoy'), findsOneWidget);
    expect(find.text('2 actividades'), findsOneWidget);
    expect(find.text('Repasar TCC'), findsOneWidget);

    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(find.text('Prueba 1 Psicopatología'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('agregar una actividad desde la agenda', (tester) async {
    final career = Career(clock: wednesday);
    await pumpPsicoApp(tester, career: career);
    await openTab(tester, 'Horario');
    await tester.tap(find.text('Agenda'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agregar actividad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrega'));
    await tester.enterText(find.byType(TextField).first, 'Ensayo de ética');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(career.events.single.title, 'Ensayo de ética');
    expect(career.events.single.type, EventType.deliverable);
    expect(career.events.single.start, DateTime(2026, 11, 18, 9));
    expect(find.text('Ensayo de ética'), findsWidgets);
  });

  testWidgets('el inicio muestra las evaluaciones cercanas', (tester) async {
    await pumpPsicoApp(tester, career: careerWithEvents());
    expect(find.text('HOY'), findsOneWidget);
    expect(find.text('Informe de caso'), findsOneWidget);
    expect(find.text('Prueba 1 Psicopatología'), findsOneWidget);
    expect(find.text('En 2 días'), findsOneWidget);
  });
}
