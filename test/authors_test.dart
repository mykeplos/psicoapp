import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:psicoapp/features/authors/author_portrait.dart';
import 'package:psicoapp/features/authors/author_screen.dart';
import 'package:psicoapp/features/authors/authors_screen.dart';

import 'helpers.dart';

void main() {
  test('iniciales y nombre APA', () {
    expect(initialsOf('Sigmund Freud'), 'SF');
    expect(initialsOf('Anna Freud'), 'AF');
    expect(initialsOf('Platón'), 'P');
    expect(apaName('Carl Rogers'), 'Rogers, C.');
    expect(apaName('Aaron T. Beck'), 'Beck, A. T.');
  });

  testWidgets('buscar y filtrar autores', (tester) async {
    await pumpPsicoApp(tester);
    final all = testContent.authors;

    expect(filterAuthors(all), hasLength(all.length));
    final byConcept = filterAuthors(all, query: 'inconsciente');
    expect(byConcept.map((a) => a.id), contains('freud'));
    final psico = filterAuthors(all, schoolId: 'psicoanalisis');
    expect(psico.every((a) => a.schoolId == 'psicoanalisis'), isTrue);
    final years = psico.map((a) => a.birthYear).toList();
    expect(years, [...years]..sort(), reason: 'ordenados por nacimiento');
  });

  testWidgets('cada ficha de autor se dibuja sin errores', (tester) async {
    await pumpPsicoApp(tester, size: const Size(393, 873));
    for (final author in testContent.authors) {
      await tester.pumpWidget(wrapWithApp(AuthorScreen(authorId: author.id)));
      await tester.pump();
      expect(find.text(author.name), findsWidgets, reason: author.id);
      expect(tester.takeException(), isNull, reason: author.id);
    }
  });

  testWidgets('la ficha muestra infobox, conceptos y obras', (tester) async {
    await pumpPsicoApp(tester, size: const Size(393, 4000));
    await openTab(tester, 'Autores');

    await tester.enterText(find.byType(TextField), 'Freud');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sigmund Freud'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthorScreen), findsOneWidget);
    expect(find.text('Ficha de autor'), findsOneWidget);
    expect(find.text('Austria'), findsOneWidget);
    expect(find.text('Idea central'), findsOneWidget);
    expect(find.text('Dato curioso'), findsOneWidget);
    expect(find.text('La interpretación de los sueños'), findsOneWidget);
    expect(find.text('Relacionado con'), findsOneWidget);
  });

  testWidgets('el mapa de escuelas muestra las 12 escuelas', (tester) async {
    await pumpPsicoApp(tester, size: const Size(393, 12000));
    await openTab(tester, 'Autores');

    await tester.tap(find.text('Mapa de escuelas'));
    await tester.pumpAndSettle();

    expect(find.text('Psicología'), findsOneWidget);
    for (final s in testContent.schools) {
      expect(find.text(s.name), findsOneWidget, reason: s.id);
    }
    expect(
      find.byType(AuthorPortrait),
      findsNWidgets(testContent.authors.length),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('la figura del día abre su ficha', (tester) async {
    await pumpPsicoApp(tester, size: const Size(393, 2000));
    await tester.tap(find.text('FIGURA DEL DÍA'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthorScreen), findsOneWidget);
  });
}
