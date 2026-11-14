import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/accent_colors.dart';
import '../../app/theme/app_colors.dart';
import '../../core/content/models.dart';
import '../../core/widgets/common.dart';
import '../progress/progress.dart';

/// Mazo de tarjetas: la persona gira cada tarjeta y dice si la sabía.
///
/// Las que no sabía se repiten al final en otra ronda, hasta saberlas todas.
class FlashcardDeck extends ChangeNotifier {
  FlashcardDeck(List<Concept> cards)
    : _cards = [...cards],
      total = cards.length;

  /// Mazo de 12 tarjetas al azar de un área.
  factory FlashcardDeck.fromPractice(AreaPractice practice, {Random? random}) =>
      FlashcardDeck(([...practice.pairs]..shuffle(random)).take(12).toList());

  List<Concept> _cards;
  final List<Concept> _again = [];

  /// Tarjetas del mazo original.
  final int total;
  int _index = 0;
  int _round = 1;
  int _known = 0;
  bool _flipped = false;

  List<Concept> get cards => _cards;
  int get index => _index;
  int get round => _round;
  bool get flipped => _flipped;
  Concept get current => _cards[_index];
  bool get isDone => _index >= _cards.length;

  /// Tarjetas que sabía a la primera.
  int get knownFirstTime => _known;

  void flip() {
    _flipped = !_flipped;
    notifyListeners();
  }

  void answer({required bool knew}) {
    if (isDone) return;
    if (_round == 1 && knew) _known++;
    if (!knew) _again.add(current);
    _index++;
    _flipped = false;
    if (isDone && _again.isNotEmpty) {
      _cards = [..._again]..shuffle();
      _again.clear();
      _index = 0;
      _round++;
    }
    notifyListeners();
  }
}

/// Pantalla de tarjetas de memoria de un área.
class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({
    super.key,
    required this.category,
    required this.practice,
  });

  final ModuleCategory category;
  final AreaPractice practice;

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  late FlashcardDeck _deck;
  double _dragX = 0;

  @override
  void initState() {
    super.initState();
    _newDeck();
  }

  void _newDeck() {
    _deck = FlashcardDeck.fromPractice(widget.practice)
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _deck.dispose();
    super.dispose();
  }

  void _answer(bool knew) {
    _dragX = 0;
    _deck.answer(knew: knew);
    if (_deck.isDone) {
      ProgressScope.of(context).recordActivity(
        kind: 'cards',
        score: (_deck.knownFirstTime * 100 / _deck.total).round(),
        count: _deck.total,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final accent = AccentColors.of(context, widget.category.color);

    if (_deck.isDone) {
      final pct = (_deck.knownFirstTime * 100 / _deck.total).round();
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 14,
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: c.amberSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lightbulb_rounded,
                      size: 52,
                      color: c.amberInk,
                    ),
                  ),
                  Text('¡Mazo terminado!', style: text.headlineSmall),
                  Text(
                    'Sabías ${_deck.knownFirstTime} de ${_deck.total} a la '
                    'primera ($pct %)',
                    textAlign: TextAlign.center,
                    style: text.titleMedium?.copyWith(color: c.muted),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Text(
                      'Las que no sabías las repasaste al final, hasta '
                      'saberlas todas.',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: _BottomButtons(
          leftLabel: 'Volver',
          onLeft: () => Navigator.of(context).pop(),
          rightLabel: 'Otro mazo',
          onRight: () => setState(() {
            _deck.dispose();
            _newDeck();
          }),
        ),
      );
    }

    final card = _deck.current;
    final dir = _dragX > 40
        ? c.ok
        : _dragX < -40
        ? c.danger
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Salir',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          'Tarjetas · ${widget.category.name}',
          style: text.titleSmall?.copyWith(fontSize: 15),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            spacing: 4,
            children: [
              for (var i = 0; i < _deck.cards.length; i++)
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < _deck.index
                          ? c.ok
                          : i == _deck.index
                          ? c.soft2
                          : c.track,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_deck.round > 1 ? 'REPASO · ' : ''}TARJETA '
                  '${_deck.index + 1} DE ${_deck.cards.length}',
                  style: text.labelMedium?.copyWith(letterSpacing: 0.7),
                ),
              ),
              Tag(
                'Toca para girar',
                background: accent.background,
                foreground: accent.foreground,
              ),
            ],
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: _deck.flip,
            onHorizontalDragUpdate: (d) => setState(() => _dragX += d.delta.dx),
            onHorizontalDragEnd: (_) {
              if (_dragX.abs() > 90) {
                _answer(_dragX > 0);
              } else {
                setState(() => _dragX = 0);
              }
            },
            child: Transform.translate(
              offset: Offset(_dragX, 0),
              child: Transform.rotate(
                angle: _dragX / 900,
                child: _FlipCard(
                  key: ValueKey('${_deck.round}-${_deck.index}'),
                  flipped: _deck.flipped,
                  outline: dir,
                  front: _CardFace(
                    eyebrow: 'Concepto',
                    title: card.term,
                    hint: 'Toca para ver la definición',
                    background: accent.background,
                    foreground: accent.foreground,
                    big: true,
                  ),
                  back: _CardFace(
                    eyebrow: 'Definición',
                    title: card.definition,
                    hint: card.term,
                    background: c.surface,
                    foreground: c.ink,
                    border: accent.foreground,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Desliza la tarjeta a la derecha si la sabías y a la izquierda '
            'si no.',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ],
      ),
      bottomNavigationBar: _BottomButtons(
        leftLabel: 'No la sabía',
        leftIcon: Icons.close_rounded,
        leftColor: c.danger,
        onLeft: () => _answer(false),
        rightLabel: 'La sabía',
        rightIcon: Icons.check_rounded,
        onRight: () => _answer(true),
      ),
    );
  }
}

/// Tarjeta que gira en 3D entre dos caras.
class _FlipCard extends StatelessWidget {
  const _FlipCard({
    super.key,
    required this.flipped,
    required this.front,
    required this.back,
    this.outline,
  });

  final bool flipped;
  final Widget front;
  final Widget back;
  final Color? outline;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: flipped ? pi : 0),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, angle, _) {
        final showBack = angle > pi / 2;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          child: Container(
            height: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              border: outline != null
                  ? Border.all(color: outline!, width: 3)
                  : null,
            ),
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(pi),
                    child: back,
                  )
                : front,
          ),
        );
      },
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    required this.eyebrow,
    required this.title,
    required this.hint,
    required this.background,
    required this.foreground,
    this.border,
    this.big = false,
  });

  final String eyebrow;
  final String title;
  final String hint;
  final Color background;
  final Color foreground;
  final Color? border;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(26),
        border: border != null ? Border.all(color: border!, width: 2) : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F0B5A8C),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 14,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: foreground,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: big
                    ? TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: foreground,
                      )
                    : TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        height: 1.45,
                        color: foreground,
                      ),
              ),
            ),
          ),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: foreground.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomButtons extends StatelessWidget {
  const _BottomButtons({
    required this.leftLabel,
    required this.onLeft,
    required this.rightLabel,
    required this.onRight,
    this.leftIcon,
    this.rightIcon,
    this.leftColor,
  });

  final String leftLabel;
  final VoidCallback onLeft;
  final String rightLabel;
  final VoidCallback onRight;
  final IconData? leftIcon;
  final IconData? rightIcon;
  final Color? leftColor;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return DecoratedBox(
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
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: leftColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: onLeft,
                  icon: leftIcon != null ? Icon(leftIcon) : null,
                  label: Text(leftLabel),
                ),
              ),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onRight,
                  icon: rightIcon != null ? Icon(rightIcon) : null,
                  label: Text(rightLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
