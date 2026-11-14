import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:psicoapp/app/app.dart';
import 'package:psicoapp/app/shell.dart';

void main() {
  testWidgets('el menú inferior muestra las 5 pestañas', (tester) async {
    await tester.pumpWidget(const PsicoApp());

    final nav = find.byType(NavigationBar);
    expect(nav, findsOneWidget);
    for (final tab in appTabs) {
      expect(
        find.descendant(of: nav, matching: find.text(tab.label)),
        findsOneWidget,
      );
    }
  });

  testWidgets('tocar una pestaña cambia de pantalla', (tester) async {
    await tester.pumpWidget(const PsicoApp());

    NavigationBar navBar() => tester.widget(find.byType(NavigationBar));
    expect(navBar().selectedIndex, 0);

    final nav = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: nav, matching: find.text('Módulos')));
    await tester.pumpAndSettle();
    expect(navBar().selectedIndex, 1);
    expect(
      find.text('Los 10 módulos con sus lecciones y quizzes.'),
      findsOneWidget,
    );

    await tester.tap(find.descendant(of: nav, matching: find.text('Perfil')));
    await tester.pumpAndSettle();
    expect(navBar().selectedIndex, 4);
  });

  testWidgets('la app tiene tema claro y oscuro', (tester) async {
    await tester.pumpWidget(const PsicoApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.light);
    expect(app.darkTheme?.brightness, Brightness.dark);
    expect(app.theme?.colorScheme.primary, const Color(0xFF0B6FB0));
  });
}
