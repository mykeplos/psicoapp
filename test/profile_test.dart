import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:psicoapp/features/profile/settings.dart';
import 'package:psicoapp/features/progress/progress.dart';
import 'package:psicoapp/features/progress/progress_store.dart';

import 'helpers.dart';

void main() {
  test('nombre, inicial y tema se guardan', () async {
    final store = MemoryProgressStore();
    Settings(store: store)
      ..name = '  María José Pérez '
      ..themeMode = ThemeMode.dark;

    final again = await Settings.load(store);
    expect(again.name, 'María José Pérez');
    expect(again.firstName, 'María');
    expect(again.initial, 'M');
    expect(again.themeMode, ThemeMode.dark);
    expect(Settings().initial, '?');
  });

  testWidgets('el perfil muestra los números de avance', (tester) async {
    final progress = Progress()
      ..completeLesson('ec-1')
      ..completeLesson('ec-2')
      ..recordActivity(kind: 'review', score: 80);
    await pumpPsicoApp(tester, progress: progress);
    await openTab(tester, 'Perfil');

    expect(find.text('Escribe tu nombre'), findsOneWidget);
    expect(find.text('Lecciones completadas'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('80 %'), findsOneWidget);
    expect(find.text('1 día'), findsNWidgets(2), reason: 'racha y mejor racha');
  });

  testWidgets('escribir el nombre cambia el saludo del inicio', (tester) async {
    final settings = Settings();
    await pumpPsicoApp(tester, settings: settings);
    expect(find.text('Hola 👋'), findsOneWidget);

    await openTab(tester, 'Perfil');
    await tester.tap(find.byTooltip('Editar nombre'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Camila Rojas');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(settings.name, 'Camila Rojas');
    expect(find.text('Camila Rojas'), findsOneWidget);

    await openTab(tester, 'Inicio');
    expect(find.text('Hola, Camila'), findsOneWidget);
  });

  testWidgets('el tema oscuro se aplica a toda la app', (tester) async {
    final settings = Settings();
    await pumpPsicoApp(tester, settings: settings);
    await openTab(tester, 'Perfil');

    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();

    expect(settings.themeMode, ThemeMode.dark);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text('Perfil').first)).brightness,
      Brightness.dark,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('reiniciar progreso pide confirmación y borra el avance', (
    tester,
  ) async {
    final progress = Progress()..completeLesson('ec-1');
    await pumpPsicoApp(tester, progress: progress);
    await openTab(tester, 'Perfil');

    await tester.tap(find.text('Reiniciar progreso'));
    await tester.pumpAndSettle();
    expect(find.text('¿Reiniciar progreso?'), findsOneWidget);

    await tester.tap(find.text('Reiniciar'));
    await tester.pumpAndSettle();
    expect(progress.completedLessonCount, 0);
  });
}
