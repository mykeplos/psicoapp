import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:psicoapp/core/content/content.dart';
import 'package:psicoapp/core/content/models.dart';
import 'package:psicoapp/features/quiz/quiz_engine.dart';
import 'package:psicoapp/features/quiz/quiz_session.dart';

/// Responde [item] correctamente, como lo haría una persona.
void answerCorrectly(QuizItem item) {
  final q = item.question;
  switch (item.type) {
    case QuestionType.multipleChoice ||
        QuestionType.clinicalCase ||
        QuestionType.fillBlank ||
        QuestionType.who:
      item.selected = q.answer as int;
    case QuestionType.trueFalse:
      item.trueFalse = q.answer as bool;
    case QuestionType.multiSelect:
      (q.answer as List<dynamic>).cast<int>().forEach(item.toggleMulti);
    case QuestionType.order:
      for (var i = 0; i < q.items.length; i++) {
        item.pick(i);
      }
    case QuestionType.match:
      for (var i = 0; i < q.pairs.length; i++) {
        item
          ..tapLeft(i)
          ..tapRight(i);
      }
    case QuestionType.classify:
      for (final (i, it) in q.classifyItems.indexed) {
        item.classified[i] = it.category;
      }
  }
}

/// Responde [item] de forma incorrecta.
void answerWrongly(QuizItem item) {
  final q = item.question;
  switch (item.type) {
    case QuestionType.multipleChoice ||
        QuestionType.clinicalCase ||
        QuestionType.fillBlank ||
        QuestionType.who:
      item.selected = ((q.answer as int) + 1) % q.options.length;
    case QuestionType.trueFalse:
      item.trueFalse = !(q.answer as bool);
    case QuestionType.multiSelect:
      final good = (q.answer as List<dynamic>).cast<int>();
      final wrong = List.generate(
        q.options.length,
        (i) => i,
      ).firstWhere((i) => !good.contains(i));
      item.toggleMulti(wrong);
    case QuestionType.order:
      for (var i = q.items.length - 1; i >= 0; i--) {
        item.pick(i);
      }
    case QuestionType.match:
      final n = q.pairs.length;
      for (var i = 0; i < n; i++) {
        item
          ..tapLeft(i)
          ..tapRight((i + 1) % n);
      }
    case QuestionType.classify:
      for (final (i, it) in q.classifyItems.indexed) {
        item.classified[i] = (it.category + 1) % q.categories.length;
      }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Content content;
  setUpAll(() async => content = await Content.load(rootBundle));

  List<Question> allQuestions() =>
      content.quizzes.values.expand((q) => q).toList();

  test('cada pregunta acepta la respuesta correcta', () {
    for (final q in allQuestions()) {
      final item = QuizItem(q, random: Random(1));
      expect(item.isReady, isFalse, reason: q.question);
      answerCorrectly(item);
      expect(item.isReady, isTrue, reason: q.question);
      expect(item.isCorrect, isTrue, reason: q.question);
    }
  });

  test('cada pregunta rechaza una respuesta incorrecta', () {
    for (final q in allQuestions()) {
      final item = QuizItem(q, random: Random(2));
      answerWrongly(item);
      expect(item.isReady, isTrue, reason: q.question);
      expect(item.isCorrect, isFalse, reason: q.question);
    }
  });

  test('ordenar nunca parte con los pasos ya en orden', () {
    for (final q in allQuestions().where((q) => q.type == QuestionType.order)) {
      for (var seed = 0; seed < 20; seed++) {
        final pool = QuizItem(q, random: Random(seed)).orderPool;
        expect(
          pool,
          isNot(orderedEquals(List.generate(pool.length, (i) => i))),
        );
      }
    }
  });

  test('unir: tocar una definición sin concepto activo suelta la pareja', () {
    final q = allQuestions().firstWhere((q) => q.type == QuestionType.match);
    final item = QuizItem(q)
      ..tapLeft(0)
      ..tapRight(1);
    expect(item.pairs, {0: 1});
    expect(item.tapRight(1), isTrue);
    expect(item.pairs, isEmpty);
    expect(item.tapRight(2), isFalse);
  });

  test('el quiz final trae 8 preguntas de tipos variados', () {
    final module = content.module('ec');
    final session = QuizSession.finalExam(content, module, random: Random(3));
    expect(session.items, hasLength(8));
    final types = session.items.map((i) => i.type).toSet();
    expect(types.length, greaterThanOrEqualTo(7));
  });

  test('el repaso fácil trae preguntas fáciles y dos de nivel medio', () {
    final module = content.module('tcc');
    final session = QuizSession.review(
      content,
      module,
      Difficulty.easy,
      random: Random(4),
    );
    expect(session.items, hasLength(7));
    final levels = session.items.map((i) => i.question.difficulty).toList();
    expect(levels.where((l) => l == 2), hasLength(2));
    expect(levels.where((l) => l == 1), hasLength(5));
  });

  test('la pista oculta una alternativa incorrecta', () {
    final q = allQuestions().firstWhere(
      (q) => q.type == QuestionType.multipleChoice,
    );
    final item = QuizItem(q)..giveHint(Random(5));
    expect(item.hidden, hasLength(1));
    expect(item.hidden.single, isNot(q.answer));
    item.giveHint(Random(6));
    expect(item.hidden, hasLength(1), reason: 'solo una pista por pregunta');
  });

  test('la sesión calcula la nota al terminar', () {
    final module = content.module('ec');
    final session = QuizSession.finalExam(content, module, random: Random(7));
    for (var i = 0; i < session.items.length; i++) {
      i.isEven
          ? answerCorrectly(session.current)
          : answerWrongly(session.current);
      session
        ..check()
        ..next();
    }
    expect(session.isFinished, isTrue);
    expect(session.correctCount, 4);
    expect(session.score, 50);
  });
}
