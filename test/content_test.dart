import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:psicoapp/core/content/content.dart';
import 'package:psicoapp/core/content/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Content content;

  setUpAll(() async {
    content = await Content.load(rootBundle);
  });

  test('carga todo el contenido del prototipo', () {
    expect(content.modules, hasLength(11));
    expect(content.modules.expand((m) => m.lessons), hasLength(46));
    expect(content.quizzes.values.expand((q) => q), hasLength(275));
    expect(content.references, hasLength(76));
    expect(content.authors, hasLength(94));
    expect(content.schools, hasLength(12));
    expect(content.categories, hasLength(7));
    expect(content.practice.keys, hasLength(7));
  });

  test(
    'cada módulo apunta a categorías, niveles y referencias que existen',
    () {
      for (final m in content.modules) {
        expect(() => content.category(m.categoryId), returnsNormally);
        expect(() => content.level(m.levelId), returnsNormally);
        expect(m.lessons, isNotEmpty, reason: m.id);
        for (final id in [
          ...m.referenceIds,
          ...m.lessons.expand((l) => l.referenceIds),
        ]) {
          expect(content.references, contains(id), reason: '${m.id} → $id');
        }
        for (final id in m.authorIds) {
          expect(() => content.author(id), returnsNormally, reason: id);
        }
      }
    },
  );

  test(
    'cada autor apunta a una escuela y autores relacionados que existen',
    () {
      for (final a in content.authors) {
        expect(() => content.school(a.schoolId), returnsNormally, reason: a.id);
        for (final id in a.relatedIds) {
          expect(() => content.author(id), returnsNormally, reason: a.id);
        }
      }
    },
  );

  test('las respuestas de las preguntas son coherentes con su tipo', () {
    for (final entry in content.quizzes.entries) {
      for (final q in entry.value) {
        final where = '${entry.key}: ${q.question}';
        switch (q.type) {
          case QuestionType.multipleChoice ||
              QuestionType.clinicalCase ||
              QuestionType.fillBlank ||
              QuestionType.who:
            expect(q.answer, isA<int>(), reason: where);
            expect(q.answer as int, lessThan(q.options.length), reason: where);
          case QuestionType.trueFalse:
            expect(q.answer, isA<bool>(), reason: where);
          case QuestionType.multiSelect:
            final answers = (q.answer as List<dynamic>).cast<int>();
            expect(answers, isNotEmpty, reason: where);
            expect(answers.every((i) => i < q.options.length), isTrue);
          case QuestionType.order:
            expect(q.items.length, greaterThan(1), reason: where);
          case QuestionType.match:
            expect(q.pairs.length, greaterThan(1), reason: where);
          case QuestionType.classify:
            expect(q.categories, isNotEmpty, reason: where);
            expect(
              q.classifyItems.every((i) => i.category < q.categories.length),
              isTrue,
              reason: where,
            );
        }
      }
    }
  });

  test('formato APA de una referencia', () {
    final ref = content.reference('morrison');
    expect(
      ref.apa,
      'Morrison, J. (2014). The first interview (4.ª ed.). Guilford Press.',
    );
  });
}
