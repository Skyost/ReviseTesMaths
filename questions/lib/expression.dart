/// The mathematical expressions typed on the math keyboard, such as `3x+12`,
/// `(x+1)(x-2)`, `2√3` or `3/4`. Answers are compared by evaluating both
/// expressions, then their form is checked so that copying the prompt or
/// leaving a calculation unfinished is not accepted.
library;

import 'dart:math' as math;

/// Marks the caret in a field being edited. It is only used for display.
const String kCaret = '‸';

/// The form required by an answer.
enum ExpressionForm {
  /// Any equivalent expression, as simple as the expected one.
  simplified,

  /// A sum of reduced terms, without parentheses, as in `x^2+3x+2`.
  developed,

  /// A product with a factor that is a sum, as in `(x+1)(x+2)`.
  factored,
}

/// Thrown when a text is not a valid expression.
class ExpressionException extends FormatException {
  /// Creates a new expression exception instance.
  const ExpressionException(super.message);
}

/// A node of a parsed expression.
sealed class Expression {
  const Expression();

  /// Reads an answer. Throws an [ExpressionException] when it is incomplete.
  static Expression parse(String text) => _Parser(text, lenient: false).parse();

  /// Reads a field being edited, completing missing parentheses and operands.
  /// Returns `null` when the text cannot be displayed as a formula.
  static Expression? tryParseDraft(String text) {
    try {
      return _Parser(text, lenient: true).parse();
    } on ExpressionException {
      return null;
    }
  }

  /// Returns the value of this expression for the given values of its variables.
  double evaluate(Map<String, double> values);

  /// Writes this expression in TeX. The [caret] is written in place of [kCaret].
  String toTex({String caret = ''});

  /// The variables used in this expression.
  Set<String> get variables => {
    for (final Expression child in children) ...child.variables,
  };

  /// The direct children of this node.
  List<Expression> get children => const [];

  /// The number of numbers, variables and operations, used to compare how simple two answers are.
  int get complexity => children.fold(1, (sum, child) => sum + child.complexity);

  /// Removes the parentheses around this expression.
  Expression get _bare {
    Expression node = this;
    while (node is GroupExpression) {
      node = node.content;
    }
    return node;
  }
}

/// A decimal number, such as `12` or `3,5`.
class NumberExpression extends Expression {
  /// The digits, with a point as decimal separator.
  final String digits;

  /// The position of the caret between two [digits], when this number is being edited.
  final int? caretOffset;

  /// Creates a new number expression instance.
  const NumberExpression(this.digits, {this.caretOffset});

  /// Whether this number is an integer.
  bool get isInteger => !digits.contains('.');

  @override
  double evaluate(Map<String, double> values) => double.parse(digits);

  @override
  String toTex({String caret = ''}) {
    String write(String digits) => digits.replaceAll('.', '{,}');
    final int? offset = caretOffset;
    return offset == null ? write(digits) : '${write(digits.substring(0, offset))}$caret${write(digits.substring(offset))}';
  }
}

/// A variable, such as `x`.
class VariableExpression extends Expression {
  /// The variable name, a single letter.
  final String name;

  /// Creates a new variable expression instance.
  const VariableExpression(this.name);

  @override
  Set<String> get variables => {name};

  @override
  double evaluate(Map<String, double> values) => values[name] ?? double.nan;

  @override
  String toTex({String caret = ''}) => name;
}

/// A sum of terms, each of them added or subtracted.
class SumExpression extends Expression {
  /// The terms.
  final List<Expression> terms;

  /// Whether each term is subtracted.
  final List<bool> subtracted;

  /// Creates a new sum expression instance.
  const SumExpression(this.terms, this.subtracted);

  @override
  List<Expression> get children => terms;

  /// A leading sign counts like a subtraction, so that `-6 + 9a` is as simple as `9a - 6`.
  @override
  int get complexity => super.complexity - 1 + terms.length - 1 - (terms.first is NegationExpression ? 1 : 0);

  @override
  double evaluate(Map<String, double> values) {
    double result = 0;
    for (int i = 0; i < terms.length; i++) {
      final double value = terms[i].evaluate(values);
      result += subtracted[i] ? -value : value;
    }
    return result;
  }

  @override
  String toTex({String caret = ''}) {
    final StringBuffer buffer = StringBuffer(terms.first.toTex(caret: caret));
    for (int i = 1; i < terms.length; i++) {
      buffer.write(subtracted[i] ? '-' : '+');
      buffer.write(terms[i].toTex(caret: caret));
    }
    return buffer.toString();
  }
}

/// The opposite of an expression, as in `-x`.
class NegationExpression extends Expression {
  /// The negated expression.
  final Expression operand;

  /// Creates a new negation expression instance.
  const NegationExpression(this.operand);

  @override
  List<Expression> get children => [operand];

  @override
  double evaluate(Map<String, double> values) => -operand.evaluate(values);

  @override
  String toTex({String caret = ''}) => '-${operand.toTex(caret: caret)}';
}

/// A product, written with or without multiplication signs.
class ProductExpression extends Expression {
  /// The factors.
  final List<Expression> factors;

  /// Whether a multiplication sign precedes each factor, after the first one.
  final List<bool> explicit;

  /// Creates a new product expression instance.
  const ProductExpression(this.factors, this.explicit);

  @override
  List<Expression> get children => factors;

  @override
  int get complexity => super.complexity - 1 + factors.length - 1;

  @override
  double evaluate(Map<String, double> values) => factors.fold(1, (result, factor) => result * factor.evaluate(values));

  @override
  String toTex({String caret = ''}) {
    final StringBuffer buffer = StringBuffer(factors.first.toTex(caret: caret));
    for (int i = 1; i < factors.length; i++) {
      final String factor = factors[i].toTex(caret: caret);
      // Keep a sign before a number, as in 2 × 3, which would otherwise read 23.
      final bool needsSign = explicit[i] || _startsWithNumber(factors[i]);
      buffer.write(needsSign ? r'\times ' : '');
      buffer.write(factor);
    }
    return buffer.toString();
  }
}

/// A quotient, written as a fraction.
class QuotientExpression extends Expression {
  /// The numerator.
  final Expression numerator;

  /// The denominator.
  final Expression denominator;

  /// Creates a new quotient expression instance.
  const QuotientExpression(this.numerator, this.denominator);

  @override
  List<Expression> get children => [numerator, denominator];

  /// Whether this quotient is a fraction of two integers, such as `3/4`.
  bool get isFraction => _integer(numerator) != null && _integer(denominator) != null;

  @override
  int get complexity => isFraction ? 1 : super.complexity;

  @override
  double evaluate(Map<String, double> values) => numerator.evaluate(values) / denominator.evaluate(values);

  @override
  String toTex({String caret = ''}) => '\\frac{${numerator._bare.toTex(caret: caret)}}{${denominator._bare.toTex(caret: caret)}}';
}

/// A power, as in `x^2`.
class PowerExpression extends Expression {
  /// The base.
  final Expression base;

  /// The exponent.
  final Expression exponent;

  /// Creates a new power expression instance.
  const PowerExpression(this.base, this.exponent);

  @override
  List<Expression> get children => [base, exponent];

  @override
  double evaluate(Map<String, double> values) => math.pow(base.evaluate(values), exponent.evaluate(values)).toDouble();

  @override
  String toTex({String caret = ''}) {
    // A group is already braced.
    final String base = this.base is GroupExpression ? this.base.toTex(caret: caret) : '{${this.base.toTex(caret: caret)}}';
    return '$base^{${exponent._bare.toTex(caret: caret)}}';
  }
}

/// A square root.
class SquareRootExpression extends Expression {
  /// The radicand.
  final Expression radicand;

  /// Creates a new square root expression instance.
  const SquareRootExpression(this.radicand);

  @override
  List<Expression> get children => [radicand];

  @override
  double evaluate(Map<String, double> values) => math.sqrt(radicand.evaluate(values));

  @override
  String toTex({String caret = ''}) => '\\sqrt{${radicand._bare.toTex(caret: caret)}}';
}

/// An expression between parentheses.
class GroupExpression extends Expression {
  /// The expression between the parentheses.
  final Expression content;

  /// Creates a new group expression instance.
  const GroupExpression(this.content);

  @override
  List<Expression> get children => [content];

  @override
  int get complexity => content.complexity;

  @override
  double evaluate(Map<String, double> values) => content.evaluate(values);

  /// The braces make the group an ordinary atom: TeX would otherwise set `x(x - 3)` as `x (x - 3)`.
  @override
  String toTex({String caret = ''}) => '{\\left(${content.toTex(caret: caret)}\\right)}';
}

/// A missing operand in a field being edited, or the caret where it will be typed.
class PlaceholderExpression extends Expression {
  /// Whether the caret is at this position.
  final bool hasCaret;

  /// Creates a new placeholder expression instance.
  const PlaceholderExpression({this.hasCaret = false});

  @override
  double evaluate(Map<String, double> values) => double.nan;

  @override
  String toTex({String caret = ''}) => hasCaret ? caret : r'\square';
}

/// The caret, before or after an expression.
class CaretExpression extends Expression {
  /// The expression next to the caret.
  final Expression operand;

  /// Whether the caret precedes the [operand].
  final bool before;

  /// Creates a new caret expression instance.
  const CaretExpression(this.operand, {required this.before});

  @override
  List<Expression> get children => [operand];

  @override
  int get complexity => operand.complexity;

  @override
  double evaluate(Map<String, double> values) => operand.evaluate(values);

  @override
  String toTex({String caret = ''}) => before ? '$caret${operand.toTex(caret: caret)}' : '${operand.toTex(caret: caret)}$caret';
}

/// Compares an answer with the expected one.
extension ExpressionAnswer on Expression {
  /// Whether [answer] is equal to this expected expression, in the given [form]
  /// and at least as simple.
  bool accepts(
    Expression answer, {
    ExpressionForm form = ExpressionForm.simplified,
  }) {
    if (!isEquivalentTo(answer) || !answer._hasReducedNumbers) {
      return false;
    }
    return switch (form) {
      ExpressionForm.simplified => answer.complexity <= complexity,
      ExpressionForm.developed => answer.isDeveloped,
      ExpressionForm.factored => answer.isFactored,
    };
  }

  /// Whether both expressions take the same values.
  bool isEquivalentTo(Expression other) {
    final List<String> names = {...variables, ...other.variables}.toList()..sort();
    int compared = 0;
    for (int sample = 0; sample < 12 && compared < 6; sample++) {
      final Map<String, double> values = {
        for (int i = 0; i < names.length; i++) names[i]: _samples[(sample + 5 * i) % _samples.length],
      };
      final double expected = evaluate(values);
      final double actual = other.evaluate(values);
      if (expected.isNaN || expected.isInfinite) {
        continue;
      }
      if (actual.isNaN || (actual - expected).abs() > 1e-9 * [1.0, expected.abs(), actual.abs()].reduce(math.max)) {
        return false;
      }
      compared++;
      if (names.isEmpty) {
        break;
      }
    }
    return compared > 0;
  }

  /// Whether this is a sum of reduced terms, without parentheses.
  bool get isDeveloped {
    final List<Expression> terms = switch (_bare) {
      SumExpression(:List<Expression> terms) => terms,
      Expression term => [term],
    };
    final Set<String> kinds = {};
    for (final Expression term in terms) {
      final String? kind = _monomialKind(term._bare);
      if (kind == null || !kinds.add(kind)) {
        return false;
      }
    }
    return true;
  }

  /// Whether this is a product with a factor that is a sum.
  bool get isFactored {
    Expression expression = _bare;
    if (expression is NegationExpression) {
      expression = expression.operand._bare;
    }
    bool isSum(Expression factor) => switch (factor._bare) {
      SumExpression() => true,
      PowerExpression(:Expression base) => base._bare is SumExpression,
      _ => false,
    };
    return switch (expression) {
      ProductExpression(:List<Expression> factors) => factors.any(isSum),
      PowerExpression() => isSum(expression),
      _ => false,
    };
  }

  /// Whether the fractions are irreducible and the square roots simplified.
  bool get _hasReducedNumbers {
    final Expression node = this;
    if (node case QuotientExpression(
      :final Expression numerator,
      :final Expression denominator,
    )) {
      final int? a = _integer(numerator);
      final int? b = _integer(denominator);
      if (a != null && b != null && (b <= 1 || _gcd(a.abs(), b) != 1)) {
        return false;
      }
    }
    if (node case SquareRootExpression(:final Expression radicand)) {
      final int? n = _integer(radicand);
      if (n != null && (n < 2 || _squareFactor(n))) {
        return false;
      }
    }
    return children.every((child) => child._hasReducedNumbers);
  }
}

/// Values given to the variables to compare two expressions.
const List<double> _samples = [
  0.37,
  1.91,
  -2.53,
  3.17,
  -0.71,
  2.29,
  -1.43,
  0.83,
  4.07,
  -3.61,
  1.37,
  -0.29,
];

/// Reads a node as an integer, including a negated one.
int? _integer(Expression node) => switch (node._bare) {
  NumberExpression(isInteger: true, :String digits) => int.tryParse(digits),
  NegationExpression(:Expression operand) => switch (_integer(operand)) {
    int value => -value,
    null => null,
  },
  _ => null,
};

/// Returns a key identifying the kind of a reduced monomial, such as `x^2` or `√3`,
/// or `null` when the term is not a reduced monomial.
String? _monomialKind(Expression term) {
  if (term is NegationExpression) {
    return _monomialKind(term.operand._bare);
  }
  final List<Expression> factors = switch (term) {
    ProductExpression(:List<Expression> factors) => [
      for (final Expression factor in factors) factor._bare,
    ],
    QuotientExpression(:Expression numerator, :Expression denominator) when _integer(denominator) != null => switch (numerator._bare) {
      ProductExpression(:List<Expression> factors) => [
        for (final Expression factor in factors) factor._bare,
      ],
      Expression numerator => [numerator],
    },
    _ => [term],
  };
  int coefficients = 0;
  String? radical;
  final Map<String, int> powers = {};
  for (final Expression factor in factors) {
    switch (factor) {
      case NumberExpression() || QuotientExpression(isFraction: true):
        coefficients++;
      case SquareRootExpression(:final Expression radicand) when _integer(radicand) != null:
        if (radical != null) {
          return null;
        }
        radical = '√${_integer(radicand)}';
      case VariableExpression(:final String name) when !powers.containsKey(name):
        powers[name] = 1;
      case PowerExpression(
            base: VariableExpression(:final String name),
            :final Expression exponent,
          )
          when !powers.containsKey(name) && (_integer(exponent) ?? 0) >= 2:
        powers[name] = _integer(exponent)!;
      default:
        return null;
    }
  }
  if (coefficients > 1) {
    return null;
  }
  final List<String> names = powers.keys.toList()..sort();
  return [
    for (final String name in names) '$name^${powers[name]}',
    ?radical,
  ].join('·');
}

/// Whether an expression is written starting with a number or a sign.
bool _startsWithNumber(Expression node) => switch (node) {
  NumberExpression() || NegationExpression() => true,
  PowerExpression(:Expression base) => _startsWithNumber(base),
  ProductExpression(:List<Expression> factors) => _startsWithNumber(
    factors.first,
  ),
  SumExpression(:List<Expression> terms) => _startsWithNumber(terms.first),
  CaretExpression(:Expression operand) => _startsWithNumber(operand),
  _ => false,
};

/// Whether [n] is divisible by a square greater than 1.
bool _squareFactor(int n) {
  for (int i = 2; i * i <= n; i++) {
    if (n % (i * i) == 0) {
      return true;
    }
  }
  return false;
}

/// Returns the greatest common divisor of [a] and [b].
int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

/// The kinds of tokens.
enum _TokenType {
  number,
  variable,
  plus,
  minus,
  times,
  divide,
  power,
  open,
  close,
  root,
  caret,
}

/// A token of an expression.
typedef _Token = ({_TokenType type, String text});

/// Reads expressions with the usual priorities and implicit multiplications.
class _Parser {
  /// The tokens.
  final List<_Token> tokens;

  /// Whether to complete a field being edited.
  final bool lenient;

  /// The current token index.
  int index = 0;

  /// Creates a new parser instance.
  _Parser(String text, {required this.lenient}) : tokens = _tokenize(text);

  /// Reads the whole text.
  Expression parse() {
    if (tokens.isEmpty) {
      if (lenient) {
        return const PlaceholderExpression();
      }
      throw const ExpressionException('Empty expression');
    }
    final Expression result = _sum();
    if (index < tokens.length) {
      throw ExpressionException('Unexpected ${tokens[index].text}');
    }
    return result;
  }

  /// The current token type.
  _TokenType? get _type => index < tokens.length ? tokens[index].type : null;

  /// Whether the token at [position] starts an operand.
  bool _startsOperand(int position) =>
      position < tokens.length &&
      switch (tokens[position].type) {
        _TokenType.number || _TokenType.variable || _TokenType.open || _TokenType.root => true,
        _TokenType.caret => _startsOperand(position + 1),
        _ => false,
      };

  /// Reads a sum.
  Expression _sum() {
    final List<Expression> terms = [_signed()];
    final List<bool> subtracted = [false];
    while (_type == _TokenType.plus || _type == _TokenType.minus) {
      subtracted.add(tokens[index++].type == _TokenType.minus);
      terms.add(_signed());
    }
    return terms.length == 1 ? terms.single : SumExpression(terms, subtracted);
  }

  /// Reads a term, with an optional sign.
  Expression _signed() {
    if (_type == _TokenType.minus) {
      index++;
      return NegationExpression(_signed());
    }
    if (_type == _TokenType.plus) {
      index++;
      return _signed();
    }
    return _product();
  }

  /// Reads a product or a quotient.
  Expression _product() {
    final Expression result = _power();
    List<Expression> factors = [result];
    List<bool> explicit = [false];
    while (true) {
      if (_type == _TokenType.times) {
        index++;
        factors.add(_type == _TokenType.minus ? _signed() : _power());
        explicit.add(true);
      } else if (_type == _TokenType.divide) {
        index++;
        final Expression numerator = factors.length == 1 ? factors.single : ProductExpression(factors, explicit);
        factors = [
          _hoist(
            _type == _TokenType.minus ? _signed() : _power(),
            (denominator) => QuotientExpression(numerator, denominator),
          ),
        ];
        explicit = [false];
      } else if (_startsOperand(index)) {
        factors.add(_power());
        explicit.add(false);
      } else {
        break;
      }
    }
    return factors.length == 1 ? factors.single : ProductExpression(factors, explicit);
  }

  /// Reads a power.
  Expression _power() {
    Expression result = _primary();
    while (_type == _TokenType.power) {
      index++;
      final bool negative = _type == _TokenType.minus;
      if (negative) {
        index++;
      }
      final Expression base = result;
      result = _hoist(
        _primary(),
        (exponent) => PowerExpression(
          base,
          negative ? NegationExpression(exponent) : exponent,
        ),
      );
    }
    return result;
  }

  /// Reads a number, a variable, a group or a square root.
  Expression _primary() {
    final _Token? token = index < tokens.length ? tokens[index] : null;
    switch (token?.type) {
      case _TokenType.caret:
        index++;
        if (_startsOperand(index)) {
          return CaretExpression(_primary(), before: true);
        }
        return const PlaceholderExpression(hasCaret: true);
      case _TokenType.number:
        index++;
        final int offset = token!.text.indexOf(kCaret);
        return offset == -1
            ? _afterCaret(NumberExpression(token.text))
            : NumberExpression(
                token.text.replaceAll(kCaret, ''),
                caretOffset: offset,
              );
      case _TokenType.variable:
        index++;
        return _afterCaret(VariableExpression(token!.text));
      case _TokenType.root:
        index++;
        return _hoist(_primary(), SquareRootExpression.new);
      case _TokenType.open:
        index++;
        final Expression content = _type == _TokenType.close ? (lenient ? const PlaceholderExpression() : throw const ExpressionException('Empty parentheses')) : _sum();
        if (_type == _TokenType.close) {
          index++;
        } else if (!lenient) {
          throw const ExpressionException('Missing closing parenthesis');
        }
        return _afterCaret(GroupExpression(content));
      default:
        if (lenient) {
          return const PlaceholderExpression();
        }
        throw ExpressionException(
          token == null ? 'Missing operand' : 'Unexpected ${token.text}',
        );
    }
  }

  /// Attaches a caret that follows an operand, when no operand follows it.
  Expression _afterCaret(Expression operand) {
    if (_type == _TokenType.caret && !_startsOperand(index + 1)) {
      index++;
      return CaretExpression(operand, before: false);
    }
    return operand;
  }

  /// Builds an expression from its last [argument]. When the caret follows the
  /// parentheses of this argument, it is shown after the whole expression.
  static Expression _hoist(
    Expression argument,
    Expression Function(Expression argument) build,
  ) {
    if (argument case CaretExpression(
      before: false,
      :final GroupExpression operand,
    )) {
      return CaretExpression(build(operand), before: false);
    }
    return build(argument);
  }

  /// Splits a text into tokens.
  static List<_Token> _tokenize(String text) {
    final List<_Token> tokens = [];
    int i = 0;
    while (i < text.length) {
      final String char = text[i];
      if (RegExp(r'\d').hasMatch(char) || ((char == ',' || char == '.') && i + 1 < text.length && RegExp(r'\d').hasMatch(text[i + 1]))) {
        // Accept a decimal comma or point, and spaces between groups of digits.
        // A caret between two digits belongs to the number.
        final int caret = text.indexOf(kCaret, i);
        final Match match = RegExp(r'\d*(?:[ \u00a0\u202f]\d{3})*(?:[.,]\d+)?').matchAsPrefix(text.replaceFirst(kCaret, '', i), i)!;
        final bool hasCaret = caret != -1 && caret < match.end;
        final String digits = text.substring(i, match.end + (hasCaret ? 1 : 0)).replaceAll(RegExp(r'[ \u00a0\u202f]'), '').replaceAll(',', '.');
        tokens.add((
          type: _TokenType.number,
          text: digits.startsWith('.') ? '0$digits' : digits,
        ));
        i = match.end + (hasCaret ? 1 : 0);
        continue;
      }
      if (text.startsWith('sqrt', i)) {
        tokens.add((type: _TokenType.root, text: '√'));
        i += 4;
        continue;
      }
      final _TokenType? type = switch (char) {
        '+' => _TokenType.plus,
        '-' || '−' => _TokenType.minus,
        '*' || '×' || '·' => _TokenType.times,
        '/' || '÷' || ':' => _TokenType.divide,
        '^' => _TokenType.power,
        '(' => _TokenType.open,
        ')' => _TokenType.close,
        '√' => _TokenType.root,
        kCaret => _TokenType.caret,
        _ when RegExp(r'[a-zA-Z]').hasMatch(char) => _TokenType.variable,
        _ => null,
      };
      if (type != null) {
        tokens.add((type: type, text: char));
      } else if (char == '²' || char == '³') {
        tokens
          ..add((type: _TokenType.power, text: '^'))
          ..add((type: _TokenType.number, text: char == '²' ? '2' : '3'));
      } else if (!RegExp(r'\s').hasMatch(char)) {
        throw ExpressionException('Unexpected $char');
      }
      i++;
    }
    return tokens;
  }
}
