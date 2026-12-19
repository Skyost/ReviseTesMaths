import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths_questions/expression.dart';
import 'package:val_latex_flutter/val_latex_flutter.dart';

/// The text of a math field and its caret, edited with the [MathKeyboard].
/// Square roots and exponents open a group, so that the arrows can leave it.
class MathFieldController extends ChangeNotifier {
  /// Splits a text into the units removed by a single backspace.
  static final RegExp _token = RegExp(r'√\(|\^\(|[\s\S]');

  /// Opens a group that the next closing parenthesis ends.
  static const Set<String> _openers = {'(', '√(', '^('};

  /// Ends an operand, such as a digit or a closing parenthesis.
  static final RegExp _operandEnd = RegExp(r'^[\w),.²³]$');

  /// The tokens of the text.
  final List<String> _tokens;

  /// The caret position, as a number of tokens.
  int _caret;

  /// Creates a new math field controller, with the caret at the end of [text].
  MathFieldController([String text = '']) : _tokens = [for (final Match match in _token.allMatches(text)) match[0]!], _caret = 0 {
    _caret = _tokens.length;
  }

  /// The typed text.
  String get text => _tokens.join();

  /// Whether nothing has been typed.
  bool get isEmpty => _tokens.isEmpty;

  /// Whether the caret is after the last token.
  bool get isAtEnd => _caret == _tokens.length;

  /// Whether the token before the caret ends an operand, such as a digit or a closing parenthesis.
  bool get _followsOperand => _caret > 0 && _operandEnd.hasMatch(_tokens[_caret - 1]);

  /// Writes the field in TeX, with a caret of the given [caretColor] when the field is focused.
  String toTex({Color? caretColor}) {
    final List<String> tokens = [..._tokens];
    if (caretColor != null) {
      tokens.insert(_caret, kCaret);
    }
    final String hex = (caretColor ?? const Color(0xFF000000)).toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
    final String caret = '\\textcolor{#$hex}{\\rule[-0.2em]{0.09em}{1.1em}}';
    final Expression? expression = Expression.tryParseDraft(tokens.join());
    if (expression != null) {
      return expression.toTex(caret: caret);
    }
    // Show the text as typed until it can be read again, such as after a closing parenthesis too many.
    String escape(Iterable<String> tokens) => '\\text{${tokens.join().replaceAllMapped(RegExp(r'[{}\\$&%#_^~]'), (match) => '\\${match[0]}')}}';
    if (caretColor == null) {
      return escape(_tokens);
    }
    return '${escape(_tokens.take(_caret))}$caret${escape(_tokens.skip(_caret))}';
  }

  /// Inserts [tokens] and places the caret after the first [caretOffset] of them, or after all of them.
  void insert(List<String> tokens, {int? caretOffset}) {
    _tokens.insertAll(_caret, tokens);
    _caret += caretOffset ?? tokens.length;
    notifyListeners();
  }

  /// Inserts a fraction. The previous operand becomes its numerator, otherwise the numerator is empty.
  void insertFraction() => _followsOperand ? insert(['/', '(', ')'], caretOffset: 2) : insert(['(', ')', '/', '(', ')'], caretOffset: 1);

  /// Removes the token before the caret. Fractions, exponents and square roots have parentheses that the
  /// student does not see: they are skipped from the right, and removed with the structure from the left.
  void backspace() {
    if (_caret == 0) {
      return;
    }
    final int? opener = _openerOf(_caret - 1);
    if (opener != null && _isStructure(opener)) {
      _caret--;
      backspace();
      return;
    }
    final int removed = --_caret;
    final int? closer = _closerOf(removed);
    if (closer == null) {
      _tokens.removeAt(removed);
    } else if (_isStructure(removed)) {
      _removeStructure(removed, closer);
    } else {
      // Parentheses typed by the student are removed one at a time, unless they are empty.
      if (closer == removed + 1) {
        _tokens.removeAt(closer);
      }
      _tokens.removeAt(removed);
    }
    notifyListeners();
  }

  /// Removes the structure between [opener] and [closer], but keeps its content.
  void _removeStructure(int opener, int closer) {
    if (opener > 0 && _tokens[opener] == '(' && _tokens[opener - 1] == '/') {
      // From the denominator, also remove the bar and the parentheses of the numerator.
      final int? numerator = _openerOf(opener - 2);
      _tokens.removeAt(closer);
      _tokens.removeRange(opener - 1, opener + 1);
      _caret--;
      if (numerator != null && _isStart(numerator)) {
        _tokens
          ..removeAt(opener - 2)
          ..removeAt(numerator);
        _caret -= 2;
      }
      return;
    }
    if (_tokens[opener] == '(') {
      // From the numerator, also remove the bar and the parentheses of the denominator.
      final int? end = _closerOf(closer + 2);
      if (end != null) {
        _tokens
          ..removeAt(end)
          ..removeAt(closer + 2);
      }
      _tokens.removeAt(closer + 1);
    }
    _tokens
      ..removeAt(closer)
      ..removeAt(opener);
  }

  /// Whether the parentheses opened at [index] are displayed as an exponent, a square root or a part of a fraction.
  bool _isStructure(int index) {
    if (_tokens[index] != '(') {
      return true;
    }
    if (index > 0 && _tokens[index - 1] == '/') {
      return true;
    }
    final int? closer = _closerOf(index);
    return closer != null && closer + 1 < _tokens.length && _tokens[closer + 1] == '/' && _isStart(index);
  }

  /// Whether the group opened at [index] is a whole numerator, and not the last factor of a product.
  bool _isStart(int index) => _tokens[index] == '(' && (index == 0 || !_operandEnd.hasMatch(_tokens[index - 1]));

  /// Returns the index of the parenthesis closing the group opened at [index], if any.
  int? _closerOf(int index) {
    if (index >= _tokens.length || !_openers.contains(_tokens[index])) {
      return null;
    }
    int depth = 0;
    for (int i = index; i < _tokens.length; i++) {
      depth += _openers.contains(_tokens[i]) ? 1 : (_tokens[i] == ')' ? -1 : 0);
      if (depth == 0) {
        return i;
      }
    }
    return null;
  }

  /// Returns the index of the token opening the group closed at [index], if any.
  int? _openerOf(int index) {
    if (index < 0 || _tokens[index] != ')') {
      return null;
    }
    for (int i = index - 1; i >= 0; i--) {
      if (_closerOf(i) == index) {
        return i;
      }
    }
    return null;
  }

  /// Adds or removes the minus sign in front of the field, wherever the caret is.
  void toggleSign() {
    if (_tokens.firstOrNull == '-') {
      _tokens.removeAt(0);
      _caret = _caret == 0 ? 0 : _caret - 1;
    } else {
      _tokens.insert(0, '-');
      _caret++;
    }
    notifyListeners();
  }

  /// Moves the caret by one token. Returns whether it moved.
  bool move(int offset) {
    final int caret = _caret + offset;
    if (caret < 0 || caret > _tokens.length) {
      return false;
    }
    _caret = caret;
    notifyListeners();
    return true;
  }
}

/// A single-line formula for the keyboard, answer fields and their corrections.
class MathInputFormula extends StatelessWidget {
  /// The formula in TeX.
  final String tex;

  /// The size and color of the formula.
  final TextStyle style;

  /// Uses smaller fractions in a line of text or a table cell.
  final bool compact;

  /// The raw input to show if the formula cannot be rendered while typing.
  final String? fallback;

  /// Renders [tex] on one line, using [fallback] for incomplete input.
  const MathInputFormula(this.tex, {super.key, required this.style, this.compact = false, this.fallback});

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: Math.tex(
      tex,
      displayMode: !compact,
      block: false,
      textStyle: style.apply(fontSizeFactor: 1.2),
      speechLanguage: .french,
      onError: fallback == null ? null : (_, _) => Text(fallback!, style: style),
    ),
  );
}

/// Displays a math field, rendered as a formula with its caret.
class MathField extends StatelessWidget {
  /// The field controller.
  final MathFieldController controller;

  /// Whether the keyboard edits this field.
  final bool focused;

  /// Called when the student taps the field.
  final VoidCallback? onTap;

  /// The color of the formula, used for the feedback.
  final Color? color;

  /// The text shown while the field is empty.
  final String hint;

  /// Whether the field fits in a line of text or a table cell.
  final bool compact;

  /// Creates a new math field.
  const MathField({
    super.key,
    required this.controller,
    this.focused = false,
    this.onTap,
    this.color,
    this.hint = 'Réponse',
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final FColors colors = context.theme.colors;
      final Widget content = controller.isEmpty && !focused
          ? Text(
              compact ? '?' : hint,
              style: context.theme.typography.body.md.copyWith(color: colors.mutedForeground),
            )
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: MathInputFormula(
                controller.toTex(caretColor: focused ? colors.primary : null),
                style: context.theme.typography.body.lg.copyWith(color: color ?? colors.foreground),
                compact: compact,
                fallback: controller.text,
              ),
            );
      return Semantics(
        excludeSemantics: true,
        textField: true,
        focused: focused,
        label: hint,
        value: controller.text,
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: BoxConstraints(minHeight: compact ? 40 : 64, minWidth: compact ? 52 : double.infinity),
            padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 14, vertical: compact ? 4 : 10),
            decoration: BoxDecoration(
              color: colors.card,
              border: Border.all(color: color ?? (focused ? colors.primary : colors.border), width: focused || color != null ? 2 : context.palette.side.width),
              borderRadius: context.theme.style.borderRadius.md,
            ),
            child: compact ? Center(widthFactor: 1, child: content) : Center(child: content),
          ),
        ),
      );
    },
  );
}

/// The keys offered by a [MathKeyboard].
enum MathKeyboardLayout {
  /// A decimal number.
  decimal,

  /// A decimal number or a fraction.
  number,

  /// An expression, with powers, square roots and letters.
  expression,
}

/// A keyboard to type an answer. The keys of a physical keyboard work too.
class MathKeyboard extends StatefulWidget {
  /// The field being edited.
  final MathFieldController controller;

  /// The available keys.
  final MathKeyboardLayout layout;

  /// The letters of the expected answer, such as `x`. The keyboard shows none for numbers.
  final List<String> variables;

  /// Called when the caret moves past the end of the field, to edit the next one.
  final VoidCallback? onNext;

  /// Called when the caret moves before the start of the field, to edit the previous one.
  final VoidCallback? onPrevious;

  /// Creates a new math keyboard.
  const MathKeyboard({
    super.key,
    required this.controller,
    this.layout = MathKeyboardLayout.expression,
    this.variables = const [],
    this.onNext,
    this.onPrevious,
  });

  @override
  State<MathKeyboard> createState() => _MathKeyboardState();
}

/// Sends the pressed keys to the field.
class _MathKeyboardState extends State<MathKeyboard> {
  /// Receives the keys of a physical keyboard.
  final FocusNode focusNode = FocusNode(debugLabel: 'MathKeyboard', skipTraversal: true);

  /// The field being edited.
  MathFieldController get controller => widget.controller;

  /// The letters of the expected answer.
  List<String> get variables => widget.variables;

  /// Whether the answer is an expression, and not a single number.
  bool get isExpression => widget.layout == MathKeyboardLayout.expression;

  @override
  void initState() {
    super.initState();
    // The previous question may still hold the focus, in which case autofocus would be ignored.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  }

  /// Types a minus sign. A single number only needs one, in front of it.
  void minus() => isExpression ? controller.insert(['-']) : controller.toggleSign();

  /// Types an empty square root.
  void squareRoot() => controller.insert(['√(', ')'], caretOffset: 1);

  /// Types an empty exponent.
  void power() => controller.insert(['^(', ')'], caretOffset: 1);

  /// Types a square.
  void square() => controller.insert(['^(', '2', ')']);

  /// Moves the caret to the left, or to the previous field.
  void moveLeft() {
    if (!controller.move(-1)) {
      widget.onPrevious?.call();
    }
  }

  /// Moves the caret to the right, or to the next field.
  void moveRight() {
    if (!controller.move(1)) {
      widget.onNext?.call();
    }
  }

  /// Types the key of a physical keyboard, if the layout has it.
  KeyEventResult onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || HardwareKeyboard.instance.isControlPressed || HardwareKeyboard.instance.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final VoidCallback? action = switch (event.logicalKey) {
      LogicalKeyboardKey.backspace => controller.backspace,
      LogicalKeyboardKey.arrowLeft => moveLeft,
      LogicalKeyboardKey.arrowRight => moveRight,
      _ => _typedAction(event.character),
    };
    if (action == null) {
      return KeyEventResult.ignored;
    }
    action();
    return KeyEventResult.handled;
  }

  /// The action of a typed [character], if any.
  VoidCallback? _typedAction(String? character) => switch (character) {
    null || '' => null,
    ',' || '.' => () => controller.insert([',']),
    '-' || '−' => minus,
    '/' when widget.layout != MathKeyboardLayout.decimal => controller.insertFraction,
    '*' || '×' when isExpression => () => controller.insert(['×']),
    '+' || '(' || ')' when isExpression => () => controller.insert([character]),
    '^' when isExpression => power,
    '²' when isExpression => square,
    '√' when isExpression => squareRoot,
    _ when RegExp(r'^[0-9]$').hasMatch(character) || variables.contains(character) => () => controller.insert([character]),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final bool modern = context.palette.modern;
    final bool compact = modern && MediaQuery.sizeOf(context).height < 640;
    final Color operatorColor = modern ? context.theme.colors.primary : context.theme.colors.foreground;
    Widget formula(String tex) => MathInputFormula(
      tex,
      style: context.theme.typography.body.lg.copyWith(color: operatorColor),
    );
    Widget text(String label, {bool digit = false}) => Text(
      label,
      style: context.theme.typography.body.xl.copyWith(fontWeight: FontWeight.w600, color: digit ? context.theme.colors.foreground : operatorColor),
    );
    Widget key(Widget label, VoidCallback onPress, {required String semantics, FButtonVariant? variant, int flex = 1}) => Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: SizedBox(
          height: compact ? 41 : 46,
          child: FButton.raw(
            variant: variant ?? (modern ? .secondary : .outline),
            semanticsLabel: semantics,
            onPress: () {
              HapticFeedback.selectionClick();
              onPress();
            },
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Center(
                child: FittedBox(fit: BoxFit.scaleDown, child: label),
              ),
            ),
          ),
        ),
      ),
    );
    Widget digit(String value) => key(text(value, digit: true), () => controller.insert([value]), semantics: value, variant: .outline, flex: value == '0' && isExpression && variables.isEmpty ? 2 : 1);
    Widget comma() => key(text(',', digit: true), () => controller.insert([',']), semantics: 'Virgule', variant: .outline);
    Widget delete() => key(const Icon(FLucideIcons.delete), controller.backspace, semantics: 'Effacer', variant: .ghost);
    Widget minusKey() => key(text('−'), minus, semantics: 'Moins');
    Widget fraction() => key(formula(r'\frac{\square}{\square}'), controller.insertFraction, semantics: 'Fraction');
    Widget left() => key(const Icon(FLucideIcons.chevronLeft), moveLeft, semantics: 'Vers la gauche', variant: .ghost);
    Widget right() => key(const Icon(FLucideIcons.chevronRight), moveRight, semantics: 'Vers la droite', variant: .ghost);
    Widget variable(String name) => key(formula(name), () => controller.insert([name]), semantics: name);
    final List<List<Widget>> rows = switch (widget.layout) {
      MathKeyboardLayout.decimal => [
        [
          for (final String value in ['7', '8', '9']) digit(value),
          delete(),
        ],
        [
          for (final String value in ['4', '5', '6']) digit(value),
          minusKey(),
        ],
        [
          for (final String value in ['1', '2', '3']) digit(value),
          comma(),
        ],
        [digit('0')],
      ],
      MathKeyboardLayout.number => [
        [
          for (final String value in ['7', '8', '9']) digit(value),
          delete(),
        ],
        [
          for (final String value in ['4', '5', '6']) digit(value),
          minusKey(),
        ],
        [
          for (final String value in ['1', '2', '3']) digit(value),
          fraction(),
        ],
        [digit('0'), comma(), left(), right()],
      ],
      MathKeyboardLayout.expression => [
        [
          for (final String value in ['7', '8', '9']) digit(value),
          key(text('('), () => controller.insert(['(']), semantics: 'Parenthèse ouvrante'),
          key(text(')'), () => controller.insert([')']), semantics: 'Parenthèse fermante'),
          delete(),
        ],
        [
          for (final String value in ['4', '5', '6']) digit(value),
          key(text('×'), () => controller.insert(['×']), semantics: 'Multiplier'),
          fraction(),
          if (variables.length > 1) variable(variables[1]) else key(formula(r'\square^2'), square, semantics: 'Au carré'),
        ],
        [
          for (final String value in ['1', '2', '3']) digit(value),
          minusKey(),
          key(formula(r'\sqrt{\square}'), squareRoot, semantics: 'Racine carrée'),
          key(formula(r'\square^{\square}'), power, semantics: 'Puissance'),
        ],
        [
          digit('0'),
          comma(),
          if (variables.isNotEmpty) variable(variables.first),
          key(text('+'), () => controller.insert(['+']), semantics: 'Plus'),
          left(),
          right(),
        ],
      ],
    };
    return Focus(
      focusNode: focusNode,
      includeSemantics: false,
      onKeyEvent: onKeyEvent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: modern ? null : context.theme.colors.muted,
          borderRadius: context.theme.style.borderRadius.lg,
        ),
        child: Padding(
          padding: modern ? EdgeInsets.zero : const EdgeInsets.all(5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [for (final List<Widget> row in rows) Row(children: row)],
          ),
        ),
      ),
    );
  }
}
