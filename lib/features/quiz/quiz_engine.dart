// Motor de quizzes: elección de preguntas, estado de cada respuesta,
// corrección y pistas. Es Dart puro (sin widgets) para poder probarlo
// con pruebas unitarias.

import 'dart:math';

import '../../core/content/models.dart';

/// Nota mínima para aprobar el quiz final de un módulo.
const passScore = 70;

/// Intentos permitidos para el quiz final de un módulo.
const maxFinalAttempts = 2;

/// Dificultad elegida para un repaso.
enum Difficulty {
  easy('Fácil', [
    1,
  ], 'Preguntas básicas, con una pista disponible en cada una.'),
  medium('Medio', [2], 'Aplicación de conceptos, casos y clasificaciones.'),
  hard('Difícil', [3], 'Casos complejos, ordenamientos y parejas, sin pistas.'),
  mixed('Mixto', [1, 2, 3], 'Un poco de todo.');

  const Difficulty(this.label, this.levels, this.description);

  final String label;
  final List<int> levels;
  final String description;

  /// Solo el nivel fácil ofrece pistas.
  bool get allowsHints => this == easy;
}

/// Tipo de quiz.
enum QuizKind {
  /// Quiz final de un módulo: 8 preguntas, cuenta para aprobar.
  finalExam,

  /// Repaso libre de un módulo según dificultad.
  review,

  /// Quiz del día: mezcla de los módulos que la persona ya empezó.
  daily,

  /// Quiz de autores: preguntas generadas desde las fichas.
  authors,

  /// Repaso de las preguntas que se respondieron mal.
  mistakes,

  /// Práctica por área: unir conceptos con su definición (3 rondas).
  areaPairs,

  /// Práctica por área: 10 afirmaciones de verdadero o falso.
  areaTrueFalse,
}

/// Clave para reconocer una pregunta (para la lista de errores).
String questionKey(Question q) =>
    '${q.question}|${q.clinicalCase ?? ''}|${q.type.code}';

/// Una pregunta junto al módulo de donde viene.
typedef SourcedQuestion = ({Question question, String? moduleId});

/// Elige [n] preguntas al azar intentando que haya tipos distintos
/// (como `varied` del prototipo).
List<SourcedQuestion> pickVaried(
  List<SourcedQuestion> pool,
  int n,
  Random random,
) {
  final all = [...pool]..shuffle(random);
  final out = <SourcedQuestion>[];
  final seenTypes = <QuestionType>{};
  for (final q in all) {
    if (out.length >= n) break;
    if (seenTypes.contains(q.question.type) && seenTypes.length < 7) continue;
    seenTypes.add(q.question.type);
    out.add(q);
  }
  for (final q in all) {
    if (out.length >= n) break;
    if (!out.contains(q)) out.add(q);
  }
  return out;
}

/// Elige [n] preguntas según la [difficulty] (como `byLevel` del prototipo).
///
/// - Fácil: n−2 preguntas fáciles y 2 de nivel medio.
/// - Si no alcanzan las del nivel exacto, completa con niveles vecinos.
List<SourcedQuestion> pickByDifficulty(
  List<SourcedQuestion> pool,
  Difficulty difficulty,
  int n,
  Random random,
) {
  final levels = difficulty.levels;
  final exact = pool
      .where((q) => levels.contains(q.question.difficulty))
      .toList();

  if (difficulty == Difficulty.easy) {
    final mid = pool.where((q) => q.question.difficulty == 2).toList();
    return [...pickVaried(exact, n - 2, random), ...pickVaried(mid, 2, random)]
      ..shuffle(random);
  }
  if (exact.length >= n) return pickVaried(exact, n, random);

  final near = pool
      .where(
        (q) =>
            !exact.contains(q) &&
            (q.question.difficulty - levels.first).abs() == 1,
      )
      .toList();
  return [
    ...pickVaried(exact, exact.length, random),
    ...pickVaried(near, n - exact.length, random),
  ].take(n).toList();
}

/// Estado de la respuesta a una pregunta mientras se contesta.
///
/// Guarda lo que eligió la persona según el tipo de pregunta:
/// - `mc`, `case`, `fill`: [selected]
/// - `tf`: [trueFalse]
/// - `multi`: [multi]
/// - `order`: [orderPool] (orden en que se muestran) y [picked]
/// - `match`: [rightOrder] (orden de la columna derecha), [pairs] y
///   [activeLeft] (concepto tocado esperando pareja)
/// - `classify`: [classified] (ítem → categoría)
class QuizItem {
  QuizItem(this.question, {this.moduleId, Random? random})
    : orderPool = _shuffledIndexes(
        question.items.length,
        random,
        avoidSorted: true,
      ),
      rightOrder = _shuffledIndexes(question.pairs.length, random);

  final Question question;
  final String? moduleId;

  int? selected;
  bool? trueFalse;
  final Set<int> multi = {};
  final List<int> orderPool;
  final List<int> picked = [];
  final List<int> rightOrder;
  final Map<int, int> pairs = {};
  int? activeLeft;
  final Map<int, int> classified = {};

  /// Opciones ocultas por una pista.
  final Set<int> hidden = {};
  bool hinted = false;

  QuestionType get type => question.type;

  static List<int> _shuffledIndexes(
    int n,
    Random? random, {
    bool avoidSorted = false,
  }) {
    final list = List.generate(n, (i) => i)..shuffle(random);
    var sorted = true;
    for (var i = 0; i < n; i++) {
      if (list[i] != i) sorted = false;
    }
    if (avoidSorted && sorted && n > 1) return list.reversed.toList();
    return list;
  }

  /// `true` cuando ya se puede apretar "Comprobar".
  bool get isReady => switch (type) {
    QuestionType.multipleChoice ||
    QuestionType.clinicalCase ||
    QuestionType.fillBlank ||
    QuestionType.who => selected != null,
    QuestionType.trueFalse => trueFalse != null,
    QuestionType.multiSelect => multi.isNotEmpty,
    QuestionType.order => picked.length == question.items.length,
    QuestionType.match => pairs.length == question.pairs.length,
    QuestionType.classify => classified.length == question.classifyItems.length,
  };

  /// `true` si la respuesta es correcta.
  bool get isCorrect {
    final answer = question.answer;
    return switch (type) {
      QuestionType.multipleChoice ||
      QuestionType.clinicalCase ||
      QuestionType.fillBlank ||
      QuestionType.who => selected == answer,
      QuestionType.trueFalse => trueFalse == answer,
      QuestionType.multiSelect => _sameSet(
        multi,
        (answer as List<dynamic>).cast<int>(),
      ),
      QuestionType.order => _isIdentity(picked, question.items.length),
      QuestionType.match => List.generate(
        question.pairs.length,
        (i) => pairs[i] == i,
      ).every((ok) => ok),
      QuestionType.classify => question.classifyItems.indexed.every(
        (e) => classified[e.$1] == e.$2.category,
      ),
    };
  }

  /// Cuántas parejas están bien unidas (para los quizzes de pareados).
  int get correctPairs => List.generate(
    question.pairs.length,
    (i) => pairs[i] == i,
  ).where((ok) => ok).length;

  static bool _sameSet(Set<int> a, List<int> b) =>
      a.length == b.length && b.every(a.contains);

  static bool _isIdentity(List<int> list, int n) {
    if (list.length != n) return false;
    for (var i = 0; i < n; i++) {
      if (list[i] != i) return false;
    }
    return true;
  }

  // --- Acciones de la persona ---

  void toggleMulti(int i) => multi.contains(i) ? multi.remove(i) : multi.add(i);

  void pick(int itemIndex) {
    if (!picked.contains(itemIndex)) picked.add(itemIndex);
  }

  void unpickAt(int position) => picked.removeAt(position);

  /// Toca un concepto de la columna izquierda. Si ya tenía pareja, la
  /// suelta y queda activo para elegir otra.
  void tapLeft(int left) {
    if (pairs.containsKey(left)) {
      pairs.remove(left);
      activeLeft = left;
    } else {
      activeLeft = activeLeft == left ? null : left;
    }
  }

  /// Toca una definición de la columna derecha. Devuelve `false` si no
  /// había un concepto activo ni pareja que soltar.
  bool tapRight(int right) {
    final active = activeLeft;
    if (active == null) {
      final owner = pairs.entries
          .where((e) => e.value == right)
          .map((e) => e.key)
          .firstOrNull;
      if (owner == null) return false;
      pairs.remove(owner);
      return true;
    }
    pairs.removeWhere((_, r) => r == right);
    pairs[active] = right;
    activeLeft = null;
    return true;
  }

  /// Pista (solo en dificultad fácil): oculta una opción incorrecta, o
  /// deja bien el primer paso / pareja / ítem que esté mal.
  void giveHint(Random random) {
    if (hinted) return;
    hinted = true;
    switch (type) {
      case QuestionType.multipleChoice ||
          QuestionType.clinicalCase ||
          QuestionType.fillBlank ||
          QuestionType.who ||
          QuestionType.multiSelect:
        final answer = question.answer;
        final good = answer is List ? answer.cast<int>() : [answer as int];
        final wrong = [
          for (var i = 0; i < question.options.length; i++)
            if (!good.contains(i) &&
                i != selected &&
                !multi.contains(i) &&
                !hidden.contains(i))
              i,
        ];
        if (wrong.isNotEmpty) hidden.add(wrong[random.nextInt(wrong.length)]);
      case QuestionType.order:
        var k = 0;
        while (k < picked.length && picked[k] == k) {
          k++;
        }
        picked
          ..clear()
          ..addAll(List.generate(min(k + 1, question.items.length), (i) => i));
      case QuestionType.match:
        for (var i = 0; i < question.pairs.length; i++) {
          if (pairs[i] != i) {
            pairs.removeWhere((_, r) => r == i);
            pairs[i] = i;
            activeLeft = null;
            break;
          }
        }
      case QuestionType.classify:
        for (final (i, item) in question.classifyItems.indexed) {
          if (classified[i] != item.category) {
            classified[i] = item.category;
            break;
          }
        }
      case QuestionType.trueFalse:
        break;
    }
  }
}
