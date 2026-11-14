import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:psicoapp/core/content/models.dart';
import 'package:psicoapp/features/authors/author_questions.dart';
import 'package:psicoapp/features/quiz/quiz_engine.dart';
import 'package:psicoapp/features/quiz/quiz_screen.dart';
import 'package:psicoapp/features/quiz/quiz_session.dart';

import 'helpers.dart';
import 'quiz_engine_test.dart' show answerCorrectly, answerWrongly;

void main() {
  for (final type in QuestionType.values) {
    for (final correct in [true, false]) {
      testWidgets('dibuja y corrige "${type.label}" '
          '(${correct ? 'bien' : 'mal'}) en un teléfono', (tester) async {
        await pumpPsicoApp(tester, size: const Size(393, 873));
        final content = testContent;
        // La pregunta más larga de ese tipo, para probar el peor caso.
        final question =
            content.quizzes.values
                .expand((q) => q)
                .where((q) => q.type == type)
                .toList()
              ..sort(
                (a, b) => (b.question.length + b.items.length * 40).compareTo(
                  a.question.length + a.items.length * 40,
                ),
              );
        // Las preguntas "¿Quién fue?" no están en el contenido: se generan.
        if (type == QuestionType.who) {
          final gen = AuthorQuestionGenerator(content, random: Random(3));
          while (question.isEmpty) {
            final q = gen.generate(content.authors, 2);
            if (q.type == QuestionType.who) question.add(q);
          }
        }
        final item = QuizItem(question.first);
        final session = QuizSession(
          kind: QuizKind.review,
          title: 'Prueba',
          difficulty: Difficulty.easy,
          items: [item],
        );

        QuizScreen.open(tester.element(find.byType(NavigationBar)), session);
        await tester.pumpAndSettle();

        correct ? answerCorrectly(item) : answerWrongly(item);
        session.changed();
        await tester.pump();
        session.check();
        await tester.pumpAndSettle();

        expect(find.text(correct ? '¡Correcto!' : 'Esta vez no'), findsOne);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('responder, comprobar, ver explicación y resultado', (
    tester,
  ) async {
    await pumpPsicoApp(tester);

    final session = QuizSession(
      kind: QuizKind.review,
      title: 'Prueba',
      difficulty: Difficulty.medium,
      items: [
        QuizItem(
          const Question(
            type: QuestionType.trueFalse,
            difficulty: 1,
            question: 'La TCC usa tareas entre sesiones.',
            explanation: 'Son centrales en la TCC.',
            answer: true,
          ),
        ),
        QuizItem(
          const Question(
            type: QuestionType.multipleChoice,
            difficulty: 2,
            question: '¿Quién creó la TREC?',
            explanation: 'Albert Ellis la desarrolló en los años 50.',
            options: ['Aaron Beck', 'Albert Ellis', 'Carl Rogers'],
            answer: 1,
          ),
        ),
      ],
    );

    final context = tester.element(find.byType(NavigationBar));
    QuizScreen.open(context, session);
    await tester.pumpAndSettle();

    expect(find.text('PREGUNTA 1 DE 2'), findsOneWidget);
    final check = find.widgetWithText(FilledButton, 'Comprobar');
    expect(tester.widget<FilledButton>(check).onPressed, isNull);

    await tester.tap(find.text('Verdadero'));
    await tester.pump();
    await tester.tap(check);
    await tester.pump();
    expect(find.text('¡Correcto!'), findsOneWidget);
    expect(find.text('Son centrales en la TCC.'), findsOneWidget);

    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('PREGUNTA 2 DE 2'), findsOneWidget);

    await tester.tap(find.text('Carl Rogers'));
    await tester.pump();
    await tester.tap(find.text('Comprobar'));
    await tester.pump();
    expect(find.text('Esta vez no'), findsOneWidget);

    await tester.tap(find.text('Ver resultado'));
    await tester.pumpAndSettle();
    expect(find.text('50 % · 1 de 2 correctas'), findsOneWidget);
    expect(find.text('Sigue practicando'), findsOneWidget);
  });
}
