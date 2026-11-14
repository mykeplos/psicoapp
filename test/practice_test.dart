import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:psicoapp/core/content/models.dart';
import 'package:psicoapp/features/progress/progress.dart';
import 'package:psicoapp/features/quiz/flashcards_screen.dart';
import 'package:psicoapp/features/quiz/quiz_engine.dart';
import 'package:psicoapp/features/quiz/quiz_screen.dart';
import 'package:psicoapp/features/quiz/quiz_session.dart';

import 'helpers.dart';
import 'quiz_engine_test.dart' show answerCorrectly, answerWrongly;

void main() {
  group('lista de errores', () {
    const q1 = Question(
      type: QuestionType.trueFalse,
      difficulty: 1,
      question: 'Uno',
      explanation: '',
      answer: true,
    );
    const q2 = Question(
      type: QuestionType.trueFalse,
      difficulty: 1,
      question: 'Dos',
      explanation: '',
      answer: false,
    );

    test('una respuesta mala entra y una buena la saca', () {
      final p = Progress()
        ..recordAnswer(q1, 'ec', false)
        ..recordAnswer(q2, 'ec', false);
      expect(p.mistakes.map((m) => m.question.question), ['Uno', 'Dos']);

      p.recordAnswer(q1, 'ec', true);
      expect(p.mistakes.map((m) => m.question.question), ['Dos']);
    });

    test('no repite la misma pregunta y guarda como máximo 80', () {
      final p = Progress()
        ..recordAnswer(q1, null, false)
        ..recordAnswer(q1, null, false);
      expect(p.mistakes, hasLength(1));

      for (var i = 0; i < 100; i++) {
        p.recordAnswer(
          Question(
            type: QuestionType.trueFalse,
            difficulty: 1,
            question: 'P$i',
            explanation: '',
            answer: true,
          ),
          null,
          false,
        );
      }
      expect(p.mistakes, hasLength(Progress.maxMistakes));
      expect(p.mistakes.last.question.question, 'P99');
    });
  });

  testWidgets('practica por área: pareados en 3 rondas, nota por pareja', (
    tester,
  ) async {
    await pumpPsicoApp(tester);
    final practice = testContent.practice['clinica']!;
    final session = QuizSession.areaPairs(
      practice,
      'Clínica',
      random: Random(1),
    );

    expect(session.items, hasLength(3));
    expect(session.items.every((i) => i.question.pairs.length == 5), isTrue);

    answerCorrectly(session.current);
    session
      ..check()
      ..next();
    answerWrongly(session.current);
    session
      ..check()
      ..next();
    answerCorrectly(session.current);
    session
      ..check()
      ..next();

    expect(session.isFinished, isTrue);
    expect(session.pairTotals, (correct: 10, total: 15));
    expect(session.score, 67);
  });

  testWidgets('un error aparece en "Repasar mis errores" y se puede repasar', (
    tester,
  ) async {
    final progress = await pumpPsicoApp(tester);
    await openTab(tester, 'Módulos');
    expect(find.text('Repasar mis errores'), findsNothing);

    final q = testContent.quizFor('ec').first;
    progress.recordAnswer(q, 'ec', false);
    await tester.pumpAndSettle();

    expect(find.text('Repasar mis errores'), findsOneWidget);
    expect(find.textContaining('1 pregunta pendiente'), findsOneWidget);

    await tester.tap(find.text('Repasar mis errores'));
    await tester.pumpAndSettle();
    expect(find.byType(QuizScreen), findsOneWidget);
    expect(find.text('PREGUNTA 1 DE 1'), findsOneWidget);
  });

  testWidgets('verdadero o falso por área abre 10 afirmaciones', (
    tester,
  ) async {
    await pumpPsicoApp(tester);
    await openTab(tester, 'Módulos');

    await tester.tap(find.text('V o F'));
    await tester.pumpAndSettle();
    expect(find.text('PREGUNTA 1 DE 10'), findsOneWidget);
    expect(find.text('Verdadero o falso · Clínica'), findsOneWidget);
  });

  group('tarjetas de memoria', () {
    const cards = [
      Concept(term: 'A', definition: 'a'),
      Concept(term: 'B', definition: 'b'),
      Concept(term: 'C', definition: 'c'),
    ];

    test('las que no sabía se repiten hasta saberlas', () {
      final deck = FlashcardDeck(cards)
        ..answer(knew: true)
        ..answer(knew: false)
        ..answer(knew: true);
      expect(deck.isDone, isFalse);
      expect(deck.round, 2);
      expect(deck.cards.single.term, 'B');

      deck.answer(knew: true);
      expect(deck.isDone, isTrue);
      expect(deck.knownFirstTime, 2);
    });

    testWidgets('girar una tarjeta y terminar un mazo', (tester) async {
      await pumpPsicoApp(tester);
      await openTab(tester, 'Módulos');

      await tester.tap(find.text('Tarjetas'));
      await tester.pumpAndSettle();
      expect(find.byType(FlashcardsScreen), findsOneWidget);
      expect(find.text('TARJETA 1 DE 12'), findsOneWidget);
      expect(find.text('CONCEPTO'), findsOneWidget);

      await tester.tap(find.text('CONCEPTO'));
      await tester.pumpAndSettle();
      expect(find.text('DEFINICIÓN'), findsOneWidget);

      for (var i = 0; i < 12; i++) {
        await tester.tap(find.text('La sabía'));
        await tester.pumpAndSettle();
      }
      expect(find.text('¡Mazo terminado!'), findsOneWidget);
      expect(find.text('Sabías 12 de 12 a la primera (100 %)'), findsOne);
      expect(tester.takeException(), isNull);
    });
  });

  test('las prácticas por área usan el tipo de quiz correcto', () {
    final practice = AreaPractice(
      pairs: [
        for (var i = 0; i < 20; i++) Concept(term: 'T$i', definition: 'D$i'),
      ],
      trueFalse: [
        for (var i = 0; i < 12; i++)
          TrueFalse(statement: 'S$i', answer: i.isEven, explanation: ''),
      ],
    );
    expect(QuizSession.areaPairs(practice, 'X').kind, QuizKind.areaPairs);
    final tf = QuizSession.areaTrueFalse(practice, 'X');
    expect(tf.kind, QuizKind.areaTrueFalse);
    expect(tf.items, hasLength(10));
  });
}
