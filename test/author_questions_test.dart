import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:psicoapp/core/content/content.dart';
import 'package:psicoapp/core/content/models.dart';
import 'package:psicoapp/features/authors/author_questions.dart';
import 'package:psicoapp/features/quiz/quiz_engine.dart';
import 'package:psicoapp/features/quiz/quiz_session.dart';

import 'helpers.dart';
import 'quiz_engine_test.dart' show answerCorrectly, answerWrongly;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Content content;
  setUpAll(() async => content = await Content.load(rootBundle));

  test('600 preguntas generadas: válidas y con una respuesta correcta', () {
    final ids = {for (final a in content.authors) a.id};
    for (var seed = 0; seed < 200; seed++) {
      final gen = AuthorQuestionGenerator(content, random: Random(seed));
      for (final level in [1, 2, 3]) {
        final q = gen.generate(content.authors, level);
        final where = 'semilla $seed, nivel $level: ${q.question}';
        expect(q.difficulty, level, reason: where);
        expect(q.explanation, isNotEmpty, reason: where);

        if (q.type == QuestionType.who) {
          expect(q.options, hasLength(4), reason: where);
          expect(q.options.every(ids.contains), isTrue, reason: where);
          expect(q.options.toSet(), hasLength(4), reason: where);
        }
        if (q.type == QuestionType.multipleChoice) {
          expect(q.options.length, greaterThanOrEqualTo(2), reason: where);
          expect(q.answer as int, greaterThanOrEqualTo(0), reason: where);
        }
        if (q.type == QuestionType.order) {
          expect(q.items, hasLength(5), reason: where);
        }

        final right = QuizItem(q, random: Random(seed));
        answerCorrectly(right);
        expect(right.isCorrect, isTrue, reason: where);

        final wrong = QuizItem(q, random: Random(seed));
        answerWrongly(wrong);
        expect(wrong.isCorrect, isFalse, reason: where);

        // Se puede guardar en la lista de errores y leer igual.
        expect(Question.fromJson(q.toJson()).toJson(), q.toJson());
      }
    }
  });

  test('el quiz de autores trae 8 preguntas distintas', () {
    final session = QuizSession.authors(
      content,
      Difficulty.mixed,
      random: Random(1),
    );
    expect(session.items, hasLength(8));
    expect(session.items.map((i) => i.question.question).toSet(), hasLength(8));
  });

  test('el quiz del día mezcla 5 de módulos y 2 de autores', () {
    final session = QuizSession.daily(
      content,
      const [],
      Difficulty.medium,
      random: Random(2),
    );
    expect(session.items, hasLength(7));
    expect(session.items.where((i) => i.moduleId == null), hasLength(2));
  });

  testWidgets('desde Autores se abre el quiz de autores', (tester) async {
    await pumpPsicoApp(tester);
    await openTab(tester, 'Autores');

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mixto'));
    await tester.pumpAndSettle();

    expect(find.text('Quiz de autores'), findsOneWidget);
    expect(find.text('PREGUNTA 1 DE 8'), findsOneWidget);
  });
}
