import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../../core/content/models.dart';
import '../authors/author_portrait.dart';
import 'quiz_engine.dart';

/// Cuerpo de una pregunta según su tipo.
///
/// [checked] indica que ya se corrigió: se bloquean los toques y se pintan
/// las respuestas correctas (verde) e incorrectas (rojo).
class QuestionBody extends StatelessWidget {
  const QuestionBody({
    super.key,
    required this.item,
    required this.checked,
    required this.onChanged,
  });

  final QuizItem item;
  final bool checked;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    void update(VoidCallback change) {
      if (checked) return;
      change();
      onChanged();
    }

    return switch (item.type) {
      QuestionType.multipleChoice || QuestionType.clinicalCase => _Choices(
        item: item,
        checked: checked,
        onTap: (i) => update(() => item.selected = i),
      ),
      QuestionType.trueFalse => _TrueFalse(
        item: item,
        checked: checked,
        onTap: (v) => update(() => item.trueFalse = v),
      ),
      QuestionType.multiSelect => _Choices(
        item: item,
        checked: checked,
        multi: true,
        onTap: (i) => update(() => item.toggleMulti(i)),
      ),
      QuestionType.fillBlank => _FillBlank(
        item: item,
        checked: checked,
        onTap: (i) => update(() => item.selected = i),
      ),
      QuestionType.order => _Order(
        item: item,
        checked: checked,
        onPick: (i) => update(() => item.pick(i)),
        onUnpick: (pos) => update(() => item.unpickAt(pos)),
      ),
      QuestionType.match => _Match(
        item: item,
        checked: checked,
        onLeft: (i) => update(() => item.tapLeft(i)),
        onRight: (i) => update(() {
          if (!item.tapRight(i)) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text(
                    'Primero toca un concepto de la columna izquierda.',
                  ),
                ),
              );
          }
        }),
      ),
      QuestionType.who => _Who(
        item: item,
        checked: checked,
        onTap: (i) => update(() => item.selected = i),
      ),
      QuestionType.classify => _Classify(
        item: item,
        checked: checked,
        onTap: (i, cat) => update(() => item.classified[i] = cat),
      ),
    };
  }
}

/// Estado visual de una opción.
enum _Mark { none, selected, correct, wrong }

/// Caja de opción con borde y colores según su estado.
class _OptionBox extends StatelessWidget {
  const _OptionBox({
    required this.mark,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  static const double radius = 16;

  final _Mark mark;
  final VoidCallback? onTap;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final (bg, border, width) = switch (mark) {
      _Mark.none => (c.surface, c.line, 1.0),
      _Mark.selected => (c.surface, c.primary, 1.6),
      _Mark.correct => (c.okSoft, c.ok, 1.6),
      _Mark.wrong => (c.dangerSoft, c.danger, 1.6),
    };
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: border, width: width),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Círculo con letra (A, B, C...) o check.
class _Bullet extends StatelessWidget {
  const _Bullet({required this.mark, this.letter, this.square = false});

  final _Mark mark;
  final String? letter;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final (bg, fg) = switch (mark) {
      _Mark.none => (c.track, c.muted),
      _Mark.selected => (c.primary, c.onPrimary),
      _Mark.correct => (c.ok, Colors.white),
      _Mark.wrong => (c.danger, Colors.white),
    };
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(square ? 8 : 15),
      ),
      child: letter != null
          ? Text(
              letter!,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: fg,
              ),
            )
          : mark == _Mark.none
          ? null
          : Icon(Icons.check_rounded, size: 18, color: fg),
    );
  }
}

/// Alternativas (una o varias correctas). Incluye el caso clínico.
class _Choices extends StatelessWidget {
  const _Choices({
    required this.item,
    required this.checked,
    required this.onTap,
    this.multi = false,
  });

  final QuizItem item;
  final bool checked;
  final bool multi;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final q = item.question;
    final answer = q.answer;
    final good = answer is List ? answer.cast<int>() : [answer as int];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (q.clinicalCase != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AccentColors.of(context, 'indigo').background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  color: AccentColors.of(context, 'indigo').foreground,
                ),
                Expanded(
                  child: Text(
                    q.clinicalCase!,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.45,
                      color: AccentColors.of(context, 'indigo').foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(q.question, style: _questionStyle(text)),
        ],
        for (var i = 0; i < q.options.length; i++)
          if (checked || !item.hidden.contains(i))
            Builder(
              builder: (context) {
                final chosen = multi
                    ? item.multi.contains(i)
                    : item.selected == i;
                final mark = checked
                    ? (good.contains(i)
                          ? _Mark.correct
                          : chosen
                          ? _Mark.wrong
                          : _Mark.none)
                    : chosen
                    ? _Mark.selected
                    : _Mark.none;
                return _OptionBox(
                  mark: mark,
                  onTap: checked ? null : () => onTap(i),
                  child: Row(
                    spacing: 12,
                    children: [
                      _Bullet(
                        mark: mark,
                        letter: multi ? null : 'ABCDEFG'[i],
                        square: multi,
                      ),
                      Expanded(
                        child: Text(
                          q.options[i],
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                            color: c.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      ],
    );
  }
}

class _TrueFalse extends StatelessWidget {
  const _TrueFalse({
    required this.item,
    required this.checked,
    required this.onTap,
  });

  final QuizItem item;
  final bool checked;
  final ValueChanged<bool> onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    Widget button(bool value, String label, IconData icon) {
      final chosen = item.trueFalse == value;
      final mark = checked
          ? (value == item.question.answer
                ? _Mark.correct
                : chosen
                ? _Mark.wrong
                : _Mark.none)
          : chosen
          ? _Mark.selected
          : _Mark.none;
      return Expanded(
        child: _OptionBox(
          mark: mark,
          onTap: checked ? null : () => onTap(value),
          child: SizedBox(
            height: 100,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                Icon(icon, size: 30, color: c.ink),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      spacing: 10,
      children: [
        button(true, 'Verdadero', Icons.check_rounded),
        button(false, 'Falso', Icons.close_rounded),
      ],
    );
  }
}

class _FillBlank extends StatelessWidget {
  const _FillBlank({
    required this.item,
    required this.checked,
    required this.onTap,
  });

  final QuizItem item;
  final bool checked;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final q = item.question;
    final parts = q.question.split('___');
    final word = item.selected != null ? q.options[item.selected!] : null;
    final correct = item.isCorrect;
    final blankColor = checked
        ? (correct ? c.ok : c.danger)
        : word != null
        ? c.primary
        : c.soft2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text.rich(
            TextSpan(
              style: TextStyle(fontSize: 18, height: 2, color: c.ink),
              children: [
                TextSpan(text: parts.first),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 96),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: checked
                          ? (correct ? c.okSoft : c.dangerSoft)
                          : null,
                      border: Border(
                        bottom: BorderSide(color: blankColor, width: 2.5),
                      ),
                    ),
                    child: Text(
                      word ?? ' ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: checked
                            ? (correct ? c.ok : c.danger)
                            : c.primary,
                      ),
                    ),
                  ),
                ),
                if (parts.length > 1) TextSpan(text: parts[1]),
              ],
            ),
          ),
        ),
        if (checked && !correct)
          Text.rich(
            TextSpan(
              style: TextStyle(fontSize: 13, color: c.muted),
              children: [
                const TextSpan(text: 'Respuesta correcta: '),
                TextSpan(
                  text: q.options[q.answer as int],
                  style: TextStyle(fontWeight: FontWeight.w700, color: c.ok),
                ),
              ],
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < q.options.length; i++)
              if (checked || !item.hidden.contains(i))
                _WordChip(
                  label: q.options[i],
                  selected: item.selected == i,
                  onTap: checked ? null : () => onTap(i),
                ),
          ],
        ),
      ],
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({required this.label, required this.selected, this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Material(
      color: selected ? c.primary : c.surface,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? c.primary : c.line),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? c.onPrimary : c.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _Order extends StatelessWidget {
  const _Order({
    required this.item,
    required this.checked,
    required this.onPick,
    required this.onUnpick,
  });

  final QuizItem item;
  final bool checked;
  final ValueChanged<int> onPick;
  final ValueChanged<int> onUnpick;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final items = item.question.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (var pos = 0; pos < items.length; pos++)
          if (pos < item.picked.length)
            _OptionBox(
              mark: checked
                  ? (item.picked[pos] == pos ? _Mark.correct : _Mark.wrong)
                  : _Mark.selected,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: checked ? null : () => onUnpick(pos),
              child: Row(
                spacing: 10,
                children: [
                  _NumberDot(pos + 1),
                  Expanded(
                    child: Text(
                      items[item.picked[pos]],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ),
                  if (!checked)
                    Icon(Icons.close_rounded, size: 16, color: c.muted),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.line, width: 1.5),
              ),
              child: Row(
                spacing: 10,
                children: [
                  _NumberDot(pos + 1),
                  Text(
                    'Toca un paso de abajo',
                    style: TextStyle(fontSize: 13, color: c.muted),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 6),
        if (!checked)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in item.orderPool)
                if (!item.picked.contains(i))
                  _PoolChip(label: items[i], onTap: () => onPick(i)),
            ],
          )
        else if (!item.isCorrect)
          _Solution(
            title: 'Orden correcto',
            lines: [for (final (i, t) in items.indexed) '${i + 1}. $t'],
          ),
      ],
    );
  }
}

class _NumberDot extends StatelessWidget {
  const _NumberDot(this.n);

  final int n;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return CircleAvatar(
      radius: 13,
      backgroundColor: c.soft,
      child: Text(
        '$n',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: c.softInk,
        ),
      ),
    );
  }
}

class _PoolChip extends StatelessWidget {
  const _PoolChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, height: 1.3),
          ),
        ),
      ),
    );
  }
}

class _Solution extends StatelessWidget {
  const _Solution({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          for (final l in lines) Text(l, style: const TextStyle(height: 1.45)),
        ],
      ),
    );
  }
}

class _Match extends StatelessWidget {
  const _Match({
    required this.item,
    required this.checked,
    required this.onLeft,
    required this.onRight,
  });

  final QuizItem item;
  final bool checked;
  final ValueChanged<int> onLeft;
  final ValueChanged<int> onRight;

  static const _pairColors = [
    'blue',
    'indigo',
    'amber',
    'green',
    'violet',
    'teal',
  ];

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final pairs = item.question.pairs;

    // Color de cada pareja según el orden en que se formó.
    final colorOfLeft = <int, Accent>{};
    for (final (k, left) in item.pairs.keys.indexed) {
      colorOfLeft[left] = AccentColors.of(
        context,
        _pairColors[k % _pairColors.length],
      );
    }
    final leftOfRight = {for (final e in item.pairs.entries) e.value: e.key};

    Widget tile({
      required String label,
      required Accent? accent,
      required _Mark mark,
      required bool active,
      required VoidCallback? onTap,
    }) {
      final (bg, border) = switch (mark) {
        _Mark.correct => (c.okSoft, c.ok),
        _Mark.wrong => (c.dangerSoft, c.danger),
        _ when accent != null => (accent.background, accent.background),
        _ => (c.surface, active ? c.primary : c.line),
      };
      return Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: border, width: active ? 2 : 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.3,
                color: accent != null && !checked ? accent.foreground : c.ink,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (!checked)
          Text(
            item.activeLeft != null
                ? 'Ahora toca su pareja en la columna derecha.'
                : 'Toca un concepto y luego su pareja.',
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  for (var i = 0; i < pairs.length; i++)
                    tile(
                      label: pairs[i].left,
                      accent: colorOfLeft[i],
                      active: item.activeLeft == i,
                      mark: checked
                          ? (item.pairs[i] == i ? _Mark.correct : _Mark.wrong)
                          : _Mark.none,
                      onTap: checked ? null : () => onLeft(i),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  for (final r in item.rightOrder)
                    tile(
                      label: pairs[r].right,
                      accent: leftOfRight[r] != null
                          ? colorOfLeft[leftOfRight[r]]
                          : null,
                      active: false,
                      mark: checked && leftOfRight[r] != null
                          ? (leftOfRight[r] == r ? _Mark.correct : _Mark.wrong)
                          : _Mark.none,
                      onTap: checked ? null : () => onRight(r),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (checked && !item.isCorrect)
          _Solution(
            title: 'Parejas correctas',
            lines: [for (final p in pairs) '${p.left}: ${p.right}'],
          ),
      ],
    );
  }
}

class _Classify extends StatelessWidget {
  const _Classify({
    required this.item,
    required this.checked,
    required this.onTap,
  });

  final QuizItem item;
  final bool checked;
  final void Function(int item, int category) onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final q = item.question;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (i, entry) in q.classifyItems.indexed)
          Builder(
            builder: (context) {
              final ok = item.classified[i] == entry.category;
              final mark = checked
                  ? (ok ? _Mark.correct : _Mark.wrong)
                  : _Mark.none;
              return _OptionBox(
                mark: mark,
                onTap: null,
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Text(
                      entry.text,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    Row(
                      spacing: 6,
                      children: [
                        for (final (k, cat) in q.categories.indexed)
                          Expanded(
                            child: _CategoryButton(
                              label: cat,
                              selected: item.classified[i] == k,
                              onTap: checked ? null : () => onTap(i, k),
                            ),
                          ),
                      ],
                    ),
                    if (checked && !ok)
                      Text(
                        'Correcto: ${q.categories[entry.category]}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: c.ok,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({
    required this.label,
    required this.selected,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Material(
      color: selected ? c.primary : c.track,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? c.onPrimary : c.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// "¿Quién fue?": cuatro retratos para elegir al autor o autora.
class _Who extends StatelessWidget {
  const _Who({required this.item, required this.checked, required this.onTap});

  final QuizItem item;
  final bool checked;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final content = ContentScope.of(context);
    final c = AppColors.of(context);
    final q = item.question;
    final ids = q.options;

    Widget option(int i) {
      final author = content.author(ids[i]);
      final chosen = item.selected == i;
      final mark = checked
          ? (i == q.answer
                ? _Mark.correct
                : chosen
                ? _Mark.wrong
                : _Mark.none)
          : chosen
          ? _Mark.selected
          : _Mark.none;
      return _OptionBox(
        mark: mark,
        onTap: checked ? null : () => onTap(i),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          spacing: 8,
          children: [
            AuthorPortrait(author: author, size: 56),
            Text(
              author.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
            Text(author.years, style: TextStyle(fontSize: 11, color: c.muted)),
          ],
        ),
      );
    }

    final visible = [
      for (var i = 0; i < ids.length; i++)
        if (checked || !item.hidden.contains(i)) i,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (q.hint != null && q.hint!.isNotEmpty)
          Text(
            q.hint!,
            style: TextStyle(fontSize: 14, height: 1.45, color: c.muted),
          ),
        for (var r = 0; r < visible.length; r += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Expanded(child: option(visible[r])),
                Expanded(
                  child: r + 1 < visible.length
                      ? option(visible[r + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

TextStyle? _questionStyle(TextTheme text) =>
    text.titleLarge?.copyWith(fontSize: 20, height: 1.3);

/// Estilo del enunciado, compartido con la pantalla del quiz.
TextStyle? questionTextStyle(BuildContext context) =>
    _questionStyle(Theme.of(context).textTheme);

/// Título que se muestra arriba del cuerpo según el tipo de pregunta.
/// El caso clínico muestra su enunciado dentro del cuerpo.
String? headingFor(Question q) => switch (q.type) {
  QuestionType.clinicalCase => null,
  QuestionType.fillBlank => 'Completa la frase',
  _ => q.question,
};

/// Etiqueta corta del tipo, como en el prototipo.
String typeLabel(QuestionType t) => switch (t) {
  QuestionType.multipleChoice => 'Elige una',
  QuestionType.clinicalCase => 'Caso clínico',
  QuestionType.trueFalse => 'Verdadero o falso',
  QuestionType.multiSelect => 'Marca todas las correctas',
  QuestionType.order => 'Ordena',
  QuestionType.match => 'Une las parejas',
  QuestionType.fillBlank => 'Completa la frase',
  QuestionType.classify => 'Clasifica',
  QuestionType.who => '¿Quién fue?',
};

/// Colores de la etiqueta de dificultad (1 fácil, 2 medio, 3 difícil).
({String label, String color}) difficultyTag(int level) => switch (level) {
  1 => (label: Difficulty.easy.label, color: 'green'),
  3 => (label: Difficulty.hard.label, color: 'coral'),
  _ => (label: Difficulty.medium.label, color: 'amber'),
};
