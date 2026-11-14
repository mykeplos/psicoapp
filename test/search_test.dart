import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:psicoapp/features/authors/author_screen.dart';
import 'package:psicoapp/features/search/search.dart';
import 'package:psicoapp/features/search/search_screen.dart';

import 'helpers.dart';

void main() {
  test('normaliza tildes y mayúsculas', () {
    expect(normalize('Psicología Clínica'), 'psicologia clinica');
    expect(normalize('ÑANDÚ'), 'nandu');
  });

  testWidgets('busca en conceptos, autores, módulos, lecciones y libros', (
    tester,
  ) async {
    await pumpPsicoApp(tester);
    final content = testContent;

    expect(searchContent(content, 'a').isEmpty, isTrue, reason: '2 letras');

    final freud = searchContent(content, 'freud');
    expect(freud.authors.map((a) => a.id), containsAll(['freud', 'annafreud']));

    final sinTilde = searchContent(content, 'entrevista clinica');
    expect(sinTilde.modules.map((m) => m.id), contains('ec'));

    final encuadre = searchContent(content, 'encuadre');
    expect(encuadre.concepts, isNotEmpty);
    expect(encuadre.lessons.map((l) => l.lesson.id), contains('ec-1'));

    final morrison = searchContent(content, 'morrison');
    expect(morrison.references.map((r) => r.id), contains('morrison'));

    expect(searchContent(content, 'xyzxyz').isEmpty, isTrue);
  });

  testWidgets('el buscador se abre desde el inicio y abre resultados', (
    tester,
  ) async {
    await pumpPsicoApp(tester);
    await tester.tap(find.byTooltip('Buscar en la app').first);
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.textContaining('al menos dos letras'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'vygotsky');
    await tester.pumpAndSettle();
    expect(find.text('Autores'), findsOneWidget);

    await tester.tap(find.text('Lev Vygotsky').first);
    await tester.pumpAndSettle();
    expect(find.byType(AuthorScreen), findsOneWidget);
  });

  testWidgets('sin resultados', (tester) async {
    await pumpPsicoApp(tester);
    openSearch(tester.element(find.byType(NavigationBar)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'qwerty');
    await tester.pumpAndSettle();
    expect(find.text('Sin resultados'), findsOneWidget);
  });
}
