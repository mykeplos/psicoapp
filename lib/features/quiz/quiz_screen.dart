import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/content_scope.dart';
import '../../core/widgets/common.dart';
import '../progress/progress.dart';
import 'question_views.dart';
import 'quiz_engine.dart';
import 'quiz_session.dart';

/// Pantalla de un quiz: una pregunta a la vez, comprobación con
/// retroalimentación y, al final, el resultado.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.session, this.again});

  final QuizSession session;

  /// Crea otro quiz del mismo tipo (botón "Hacer otro" del resultado).
  final QuizSession Function()? again;

  /// Abre un quiz en una pantalla nueva.
  static Future<void> open(
    BuildContext context,
    QuizSession session, {
    QuizSession Function()? again,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => QuizScreen(session: session, again: again),
    ),
  );

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  QuizSession get session => widget.session;
  bool _recorded = false;
  final _scroll = ScrollController();
  int _shownIndex = 0;
  bool _shownChecked = false;

  @override
  void initState() {
    super.initState();
    session.addListener(_onChange);
  }

  @override
  void dispose() {
    session.removeListener(_onChange);
    _scroll.dispose();
    super.dispose();
  }

  /// Al comprobar, baja hasta la explicación; al pasar de pregunta,
  /// vuelve arriba.
  void _autoScroll() {
    if (session.index != _shownIndex) {
      _shownIndex = session.index;
      _shownChecked = false;
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } else if (session.checked && !_shownChecked) {
      _shownChecked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients) return;
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _onChange() {
    _autoScroll();
    if (session.isFinished && !_recorded) {
      _recorded = true;
      final moduleId = session.moduleId;
      final progress = ProgressScope.of(context);
      if (session.kind == QuizKind.finalExam && moduleId != null) {
        final module = ContentScope.of(context).module(moduleId);
        progress.recordFinalQuiz(module, session.score);
      }
      progress.recordActivity(
        kind: session.kind.name,
        moduleId: moduleId,
        score: session.score,
        count: session.items.length,
      );
    }
    setState(() {});
  }

  Future<void> _confirmExit() async {
    final started = session.index > 0 || session.checked;
    if (!started) {
      Navigator.of(context).pop();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Salir del quiz?'),
        content: const Text(
          'Este intento no se guardará: no contará para tu racha ni '
          'descontará intentos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Seguir'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  /// Corrige y anota el resultado en la lista de errores.
  void _check() {
    final item = session.current;
    session.check();
    ProgressScope.of(context)
        .recordAnswer(item.question, item.moduleId, item.isCorrect);
  }

  @override
  Widget build(BuildContext context) {
    if (session.isFinished) {
      return _ResultView(session: session, again: widget.again);
    }

    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final item = session.current;
    final checked = session.checked;
    final heading = headingFor(item.question);
    final diff = difficultyTag(item.question.difficulty);
    final diffAccent = AccentColors.of(context, diff.color);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Salir del quiz',
            icon: const Icon(Icons.close_rounded),
            onPressed: _confirmExit,
          ),
          centerTitle: true,
          title: Text(
            session.title,
            style: text.titleSmall?.copyWith(fontSize: 15),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: ListView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            _ProgressDots(session: session),
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    'PREGUNTA ${session.index + 1} DE ${session.items.length}',
                    style: text.labelMedium?.copyWith(letterSpacing: 0.7),
                  ),
                ),
                Tag(
                  typeLabel(item.type),
                  background: c.soft,
                  foreground: c.softInk,
                ),
                Tag(
                  diff.label,
                  background: diffAccent.background,
                  foreground: diffAccent.foreground,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (heading != null) ...[
              Text(heading, style: questionTextStyle(context)),
              const SizedBox(height: 16),
            ],
            QuestionBody(
              key: ObjectKey(item),
              item: item,
              checked: checked,
              onChanged: session.changed,
            ),
            if (checked) ...[
              const SizedBox(height: 16),
              _Feedback(
                correct: session.results.last,
                explanation: item.question.explanation,
              ),
            ],
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(top: BorderSide(color: c.line)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                spacing: 10,
                children: [
                  if (session.canHint)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: session.hint,
                      icon: const Icon(Icons.lightbulb_outline_rounded),
                      label: const Text('Pista'),
                    ),
                  Expanded(
                    child: FilledButton(
                      onPressed: checked
                          ? session.next
                          : item.isReady
                          ? _check
                          : null,
                      child: Text(
                        checked
                            ? (session.isLast ? 'Ver resultado' : 'Siguiente')
                            : 'Comprobar',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra de puntos: verde (bien), rojo (mal), celeste (actual).
class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.session});

  final QuizSession session;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final results = session.results;
    return Row(
      spacing: 4,
      children: [
        for (var i = 0; i < session.items.length; i++)
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: i < results.length
                    ? (results[i] ? c.ok : c.danger)
                    : i == session.index
                    ? c.soft2
                    : c.track,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
      ],
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.correct, required this.explanation});

  final bool correct;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: correct ? c.okSoft : c.dangerSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            correct ? '¡Correcto!' : 'Esta vez no',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: correct ? c.ok : c.danger,
            ),
          ),
          if (explanation.isNotEmpty)
            Text(explanation, style: TextStyle(color: c.ink, height: 1.45)),
        ],
      ),
    );
  }
}

/// Resultado al terminar el quiz.
class _ResultView extends StatelessWidget {
  const _ResultView({required this.session, this.again});

  final QuizSession session;
  final QuizSession Function()? again;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final passed = session.score >= passScore;
    final progress = ProgressScope.of(context);
    final module = session.moduleId == null
        ? null
        : ContentScope.of(context).module(session.moduleId!);
    final left = module == null ? 0 : progress.attemptsLeft(module);
    final pendingMistakes = progress.mistakes.length;

    final verdict = switch (session.kind) {
      QuizKind.finalExam => passed ? '¡Aprobaste!' : 'Casi lo logras',
      _ => passed ? '¡Bien hecho!' : 'Sigue practicando',
    };
    final summary = session.kind == QuizKind.areaPairs
        ? '${session.score} % · ${session.pairTotals.correct} de '
              '${session.pairTotals.total} parejas correctas'
        : '${session.score} % · ${session.correctCount} de '
              '${session.items.length} correctas';
    final detail = switch (session.kind) {
      QuizKind.finalExam when passed =>
        'Completaste el módulo «${module?.title ?? ''}».',
      QuizKind.finalExam when left > 0 =>
        'Repasa las lecciones y vuelve a intentarlo. Te '
            '${left == 1 ? 'queda 1 intento' : 'quedan $left intentos'}.',
      QuizKind.finalExam => 'Ya no te quedan intentos.',
      QuizKind.mistakes =>
        pendingMistakes == 0
            ? '¡Ya no te quedan errores pendientes!'
            : 'Las que respondiste bien salieron de tu lista. Te quedan '
                  '$pendingMistakes '
                  '${pendingMistakes == 1 ? 'pregunta' : 'preguntas'}.',
      _ => 'Puedes hacer otro cuando quieras: cada práctica suma.',
    };
    final canRepeat =
        again != null &&
        (session.kind != QuizKind.mistakes || pendingMistakes > 0) &&
        (session.kind != QuizKind.finalExam ||
            (module != null && progress.canTakeFinal(module)));

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              spacing: 14,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: passed ? c.okSoft : c.amberSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    passed ? Icons.emoji_events_rounded : Icons.replay_rounded,
                    size: 52,
                    color: passed ? c.ok : c.amberInk,
                  ),
                ),
                Text(verdict, style: text.headlineSmall),
                Text(
                  summary,
                  textAlign: TextAlign.center,
                  style: text.titleMedium?.copyWith(color: c.muted),
                ),
                if (session.kind == QuizKind.review)
                  Tag('Nivel ${session.difficulty.label.toLowerCase()}'),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(height: 1.45),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: canRepeat
                    ? OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Volver'),
                      )
                    : FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Volver'),
                      ),
              ),
              if (canRepeat)
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            QuizScreen(session: again!(), again: again),
                      ),
                    ),
                    child: const Text('Hacer otro'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hoja inferior para elegir la dificultad de un repaso.
Future<Difficulty?> showDifficultySheet(BuildContext context, String title) {
  return showModalBottomSheet<Difficulty>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.of(context).background,
    builder: (context) {
      final c = AppColors.of(context);
      final text = Theme.of(context).textTheme;
      const colors = {
        Difficulty.easy: 'green',
        Difficulty.medium: 'amber',
        Difficulty.hard: 'coral',
        Difficulty.mixed: 'blue',
      };
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(title.toUpperCase(), style: text.labelMedium),
              Text('Elige la dificultad', style: text.titleLarge),
              const SizedBox(height: 6),
              for (final d in Difficulty.values)
                Material(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.of(context).pop(d),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        spacing: 14,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AccentColors.of(
                                context,
                                colors[d]!,
                              ).background,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              d == Difficulty.mixed
                                  ? '★'
                                  : '●' * d.levels.first,
                              style: TextStyle(
                                color: AccentColors.of(
                                  context,
                                  colors[d]!,
                                ).foreground,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 2,
                              children: [
                                Text(d.label, style: text.titleMedium),
                                Text(d.description, style: text.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
