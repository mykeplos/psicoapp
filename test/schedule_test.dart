import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:psicoapp/features/progress/progress_store.dart';
import 'package:psicoapp/features/schedule/career.dart';
import 'package:psicoapp/features/schedule/career_screen.dart';
import 'package:psicoapp/features/schedule/schedule_screen.dart';

import 'helpers.dart';

/// Miércoles 18 de noviembre de 2026, 10:15.
DateTime wednesday() => DateTime(2026, 11, 18, 10, 15);

Career sampleCareer({ProgressStore? store}) {
  final career = Career(store: store, clock: wednesday);
  for (final (id, course, day, start, end, room) in [
    ('a', 'Psicopatología II', 3, '08:30', '10:00', 'B-201'),
    ('b', 'Psicopatología II', 3, '10:10', '11:40', 'B-201'),
    ('c', 'Psicología Social', 3, '14:00', '15:30', ''),
    ('d', 'Ética Profesional', 1, '09:00', '10:30', 'A-1'),
  ]) {
    career.saveClass(
      ClassBlock(
        id: id,
        course: course,
        day: day,
        start: start,
        end: end,
        room: room,
      ),
    );
  }
  return career;
}

void main() {
  test('horas y duraciones', () {
    expect(toMinutes('08:30'), 510);
    expect(fromMinutes(510), '08:30');
    expect(formatDuration(45), '45 min');
    expect(formatDuration(95), '1 h 35 min');
    expect(formatDuration(120), '2 h');
  });

  test('adivina el módulo por el nombre del ramo', () {
    expect(guessModule('Psicopatología II'), 'pb');
    expect(guessModule('Psicología Organizacional'), 'or');
    expect(guessModule('Terapia Familiar Sistémica'), 'si');
    expect(guessModule('Ética y deontología'), 'et');
    expect(guessModule('Inglés I'), isNull);
  });

  test('une clases seguidas del mismo ramo y sala', () {
    final career = sampleCareer();
    final blocks = career.blocksOn(3);
    expect(blocks, hasLength(2));
    expect(blocks.first.start, '08:30');
    expect(blocks.first.end, '11:40');
    expect(blocks.first.ids, ['a', 'b']);
    expect(career.weeklyMinutes, 90 * 4);
  });

  test('clase actual y siguiente', () {
    final (:current, :next) = sampleCareer().nowNext();
    expect(current?.course, 'Psicopatología II');
    expect(next?.course, 'Psicología Social');
  });

  test('lee una malla pegada como texto', () {
    const text = '''
Malla Psicología
1er semestre
Introducción a la Psicología
Biología del Comportamiento
2do Semestre
Psicología del Desarrollo I
Semestre 3
Psicopatología I
x
''';
    final found = parseCurriculumText(text);
    expect(found.map((c) => (c.name, c.semester)), [
      ('Malla Psicología', null),
      ('Introducción a la Psicología', 1),
      ('Biología del Comportamiento', 1),
      ('Psicología del Desarrollo I', 2),
      ('Psicopatología I', 3),
    ]);

    final career = Career();
    expect(career.addCourses(found), 5);
    expect(career.addCourses(found), 0, reason: 'no repite ramos');
  });

  test('módulos del semestre según ramos y clases', () {
    final career = sampleCareer()
      ..setInfo(university: 'U. de Chile', semester: 3)
      ..addCourses([(name: 'Evaluación Psicológica', semester: 3)]);
    expect(career.semesterModuleIds, containsAll(['ev', 'pb', 'so', 'et']));
  });

  test('la carrera se guarda y se vuelve a leer', () async {
    final store = MemoryProgressStore();
    sampleCareer(store: store).setInfo(university: 'UdeC', semester: 4);
    final again = await Career.load(store);
    expect(again.university, 'UdeC');
    expect(again.semester, 4);
    expect(again.classes, hasLength(4));
  });

  testWidgets('horario vacío invita a agregar clases', (tester) async {
    await pumpPsicoApp(tester);
    await openTab(tester, 'Horario');
    expect(find.text('Aún no tienes horario'), findsOneWidget);
    expect(find.text('Agregar clase'), findsOneWidget);
  });

  testWidgets('vista día y semana del horario', (tester) async {
    await pumpPsicoApp(tester, career: sampleCareer());
    await openTab(tester, 'Horario');

    expect(find.text('AHORA'), findsOneWidget);
    expect(find.text('Miércoles · Hoy'), findsOneWidget);
    expect(find.text('08:30–15:30'), findsOneWidget, reason: 'rango del día');
    expect(find.text('11:40'), findsOneWidget, reason: 'bloques unidos');
    expect(find.textContaining('Libre · '), findsOneWidget);

    await tester.tap(find.text('Lun'));
    await tester.pumpAndSettle();
    expect(find.text('Ética Profesional'), findsOneWidget);

    await tester.tap(find.text('Semana'));
    await tester.pumpAndSettle();
    expect(find.byType(WeekGrid), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tocar una clase muestra su módulo', (tester) async {
    await pumpPsicoApp(tester, career: sampleCareer());
    await openTab(tester, 'Horario');

    await tester.tap(find.text('Psicología Social').last);
    await tester.pumpAndSettle();
    expect(find.text('Ver módulo'), findsOneWidget);
    expect(find.text('Repasar'), findsOneWidget);
    expect(find.text('BLOQUES DE ESTA CLASE'), findsOneWidget);
  });

  testWidgets('mi carrera: pegar texto agrega ramos', (tester) async {
    final career = Career(clock: wednesday);
    await pumpPsicoApp(tester, career: career);
    await openTab(tester, 'Horario');
    await tester.tap(find.byTooltip('Mi carrera'));
    await tester.pumpAndSettle();
    expect(find.byType(CareerScreen), findsOneWidget);

    await tester.tap(find.text('Pegar texto'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      '1er semestre\nPsicopatología I\nEntrevista Clínica',
    );
    await tester.tap(find.text('Agregar ramos'));
    await tester.pumpAndSettle();

    expect(career.courses, hasLength(2));
    expect(find.text('Psicopatología I'), findsOneWidget);
    expect(find.text('Módulos para tus ramos'), findsOneWidget);
    expect(find.text('Psicopatología básica'), findsOneWidget);
  });
}
