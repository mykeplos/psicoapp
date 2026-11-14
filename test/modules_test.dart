import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:psicoapp/features/modules/lesson_screen.dart';
import 'package:psicoapp/features/modules/module_screen.dart';

import 'helpers.dart';

Future<void> openModulesTab(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Módulos'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('el filtro por área deja solo los módulos de esa área', (
    tester,
  ) async {
    await pumpPsicoApp(tester);
    await openModulesTab(tester);

    expect(find.text('Entrevista clínica inicial'), findsOneWidget);

    // La última coincidencia es el filtro de la lista (la primera está en
    // la práctica por área).
    await tester.ensureVisible(find.text('Forense').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forense').last);
    await tester.pumpAndSettle();

    expect(find.text('Psicología jurídica y forense'), findsOneWidget);
    expect(find.text('Entrevista clínica inicial'), findsNothing);
  });

  testWidgets('abrir un módulo muestra lecciones y bibliografía', (
    tester,
  ) async {
    await pumpPsicoApp(tester);
    await openModulesTab(tester);

    await tester.tap(find.text('Entrevista clínica inicial'));
    await tester.pumpAndSettle();

    expect(find.byType(ModuleScreen), findsOneWidget);
    expect(find.text('6 lecciones · 1 h 14 min'), findsOneWidget);
    expect(find.text('1. Encuadre y consentimiento informado'), findsOneWidget);

    await tester.tap(find.text('Bibliografía'));
    await tester.pumpAndSettle();
    expect(find.text('The first interview (4.ª ed.)'), findsOneWidget);
  });

  testWidgets('completar una lección actualiza el avance del módulo', (
    tester,
  ) async {
    final progress = await pumpPsicoApp(tester);
    await openModulesTab(tester);

    await tester.tap(find.text('Entrevista clínica inicial'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();

    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.text('Encuadre y consentimiento informado'), findsOneWidget);

    await tester.tap(find.text('Marcar como completada'));
    await tester.pumpAndSettle();
    expect(progress.isLessonDone('ec-1'), isTrue);

    await tester.tap(find.text('Siguiente lección'));
    await tester.pumpAndSettle();
    expect(find.text('Rapport y alianza terapéutica'), findsOneWidget);

    await tester.tap(find.byTooltip('Cerrar lección'));
    await tester.pumpAndSettle();
    expect(find.text('17%'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
  });
}
