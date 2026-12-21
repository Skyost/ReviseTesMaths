/// Evaluates the variable data of a question, shared by the compiler and the app.
library;

import 'dart:math';

import 'package:scriny/scriny.dart';

/// Reports a template that cannot be evaluated.
class QuestionTemplateException implements Exception {
  /// The reason, including the faulty expression.
  final String message;

  /// Creates a new question template exception instance.
  const QuestionTemplateException(this.message);

  @override
  String toString() => 'QuestionTemplateException: $message';
}

/// The parameters, the variables of a question and the conditions they must satisfy.
///
/// Parameters are chosen by the app, such as the size of the numbers of a mental calculation.
/// Variables are evaluated in order, so each one can use the parameters and the previous variables.
/// The draw starts over until every condition holds.
class QuestionTemplate {
  /// The maximum number of draws before giving up on the conditions.
  static const int kMaximumAttempts = 1000;

  /// Matches a value to insert, such as `{{a + 1}}`.
  static final RegExp mustache = RegExp(r'{{(.*?)}}');

  /// A template without variable data.
  static const QuestionTemplate empty = QuestionTemplate();

  /// The parameter names and their allowed values. The first value is the default one.
  final Map<String, List<Object?>> parameters;

  /// The variable names and their expressions, in evaluation order.
  /// A value that is not a string is used as is.
  final Map<String, Object?> variables;

  /// Boolean expressions that every draw must satisfy.
  final List<String> conditions;

  /// Creates a new question template instance.
  const QuestionTemplate({
    this.parameters = const {},
    this.variables = const {},
    this.conditions = const [],
  });

  /// Reads the `variables` and `conditions` fields of a question.
  factory QuestionTemplate.fromJson(Map<String, Object?> json) {
    final Object parameters = json['parameters'] ?? const {};
    final Object variables = json['variables'] ?? const {};
    final Object conditions = json['conditions'] ?? const [];
    if (parameters is! Map<Object?, Object?> || variables is! Map<Object?, Object?> || conditions is! List<Object?>) {
      throw const QuestionTemplateException(
        'Expected maps of parameters and variables, and a list of conditions.',
      );
    }
    return QuestionTemplate(
      parameters: {
        for (final entry in parameters.entries)
          entry.key.toString(): switch (entry.value) {
            List<Object?> values when values.isNotEmpty => List.of(values),
            _ => throw QuestionTemplateException(
              'The parameter ${entry.key} needs a nonempty list of values.',
            ),
          },
      },
      variables: {
        for (final entry in variables.entries) entry.key.toString(): entry.value,
      },
      conditions: [
        for (final condition in conditions) condition.toString(),
      ],
    );
  }

  /// Converts the template to the fields of a question.
  Map<String, Object> toJson() => {
    if (parameters.isNotEmpty) 'parameters': parameters,
    if (variables.isNotEmpty) 'variables': variables,
    if (conditions.isNotEmpty) 'conditions': conditions,
  };

  /// Whether the question has no variable data.
  bool get isEmpty => parameters.isEmpty && variables.isEmpty && conditions.isEmpty;

  /// Every combination of parameter values, to check a template.
  Iterable<Map<String, Object?>> get parameterCombinations sync* {
    final List<MapEntry<String, List<Object?>>> entries = parameters.entries.toList();
    Iterable<Map<String, Object?>> combine(int index) sync* {
      if (index == entries.length) {
        yield {};
        return;
      }
      for (final Object? value in entries[index].value) {
        for (final Map<String, Object?> rest in combine(index + 1)) {
          yield {entries[index].key: value, ...rest};
        }
      }
    }

    yield* combine(0);
  }

  /// Whether a text contains values to insert.
  static bool hasMustaches(String text) => mustache.hasMatch(text);

  /// Draws a value for each variable, with the given [values] of the parameters.
  /// A parameter without value takes its default value.
  QuestionDraw draw({Random? random, Map<String, Object?> values = const {}}) {
    random ??= Random();
    for (final String name in values.keys) {
      if (!(parameters[name]?.contains(values[name]) ?? false)) {
        throw QuestionTemplateException(
          'Unexpected value ${values[name]} for the parameter $name.',
        );
      }
    }
    for (int attempt = 0; attempt < kMaximumAttempts; attempt++) {
      final QuestionDraw draw = QuestionDraw._(random);
      for (final MapEntry<String, List<Object?>> parameter in parameters.entries) {
        draw._set(
          parameter.key,
          values.containsKey(parameter.key) ? values[parameter.key] : parameter.value.first,
        );
      }
      for (final MapEntry<String, Object?> variable in variables.entries) {
        final Object? value = variable.value;
        draw._set(variable.key, value is String ? draw.evaluate(value) : value);
      }
      if (conditions.every((condition) => draw.evaluate(condition) == true)) {
        return draw;
      }
    }
    throw QuestionTemplateException(
      'No draw satisfies the conditions ${conditions.join(', ')}.',
    );
  }
}

/// The values drawn for one presentation of a question.
class QuestionDraw {
  /// Only the syntax tree is shared. Each draw uses its own values and random generator.
  static final Map<String, Expression> _expressions = {};
  static const int _maximumExpressions = 512;

  /// The evaluation context, with the functions and the variables of this draw.
  final EvaluationContext _context;

  /// Creates a new question draw instance.
  QuestionDraw._(Random random)
    : _context = EvaluationContext(
        functions: [
          ...EvaluationContext.defaultFunctions,
          ...FunctionGroups.mathematics,
          _RandomInteger(random),
          _Choice(random),
          _Shuffle(random),
          const _Sort(),
          const _Join(),
          const _Parenthesize(),
        ],
      );

  /// Creates a draw without variables, for questions with fixed data.
  factory QuestionDraw.fixed({Random? random}) => QuestionDraw._(random ?? Random());

  /// Returns the value of a variable.
  Object? operator [](String name) => _context.getIdentifierValue(name);

  /// Evaluates an [expression] with the values of this draw.
  Object? evaluate(String expression) {
    try {
      final Expression parsed = _expressions.putIfAbsent(
        expression,
        () => ScrinyParser.parseExpression(expression),
      );
      if (_expressions.length > _maximumExpressions) {
        _expressions.remove(_expressions.keys.first);
      }
      return normalize(parsed.evaluate(_context));
    } on QuestionTemplateException {
      rethrow;
    } catch (exception) {
      throw QuestionTemplateException(
        'Cannot evaluate "$expression" ($exception).',
      );
    }
  }

  /// Replaces each value to insert in a [text]. Inside a formula, decimals use `{,}` so that
  /// LaTeX does not add the space that follows a punctuation comma.
  String render(String text) => text.replaceAllMapped(QuestionTemplate.mustache, (match) {
    final bool inFormula = _countFormulaDelimiters(text.substring(0, match.start)).isOdd;
    return format(evaluate(match.group(1)!), inFormula: inFormula);
  });

  /// Sets a variable.
  void _set(String name, Object? value) {
    try {
      _context.setIdentifierValue(name, normalize(value));
    } on ArgumentError catch (error) {
      throw QuestionTemplateException(
        'Invalid variable $name (${error.message}).',
      );
    }
  }

  /// Rounds the binary representation error of decimals, so that `0.1 + 0.2` gives `0.3` and `8.95 * 10^5` gives `895000`,
  /// and converts whole numbers to integers.
  static Object? normalize(Object? value) {
    if (value is double && value.isFinite) {
      // A double holds 15 significant digits: the error lies beyond, however large the number.
      final double rounded = double.parse(double.parse(value.toStringAsPrecision(15)).toStringAsFixed(10));
      return rounded == rounded.truncateToDouble() && rounded.abs() < 1e15 ? rounded.toInt() : rounded;
    }
    if (value is List<Object?>) {
      return [for (final Object? item in value) normalize(item)];
    }
    return value;
  }

  /// Formats a value for the student, with a decimal comma.
  static String format(Object? input, {bool inFormula = false}) {
    if (input is _Parenthesized) {
      final String text = format(input.value, inFormula: inFormula);
      return input.value is num && (input.value as num) < 0 ? '($text)' : text;
    }
    final Object? value = normalize(input);
    if (value is double && value.isFinite) {
      final String digits = value.toStringAsFixed(10).replaceFirst(RegExp(r'\.?0+$'), '');
      return _group(
        digits,
        inFormula,
      ).replaceFirst('.', inFormula ? '{,}' : ',');
    }
    if (value is int) {
      return _group(value.toString(), inFormula);
    }
    if (value is List<Object?>) {
      return value.map((item) => format(item, inFormula: inFormula)).join(' ; ');
    }
    return value.toString();
  }

  /// Separates the thousands of the integer part of [digits] with a thin
  /// space inside formulas, as in `1\,200`.
  static String _group(String digits, bool inFormula) => inFormula
      ? digits.replaceAllMapped(
          RegExp(r'^(-?\d+)'),
          (match) => match[1]!.replaceAllMapped(
            RegExp(r'(\d)(?=(\d{3})+$)'),
            (digit) => '${digit[1]}\\,',
          ),
        )
      : digits;

  /// Counts the unescaped `$` signs of a [text].
  static int _countFormulaDelimiters(String text) => RegExp(r'(?<!\\)\$').allMatches(text).length;
}

/// A function that draws values with the random generator of the draw.
abstract class _RandomFunction extends EvaluableFunction {
  /// The random generator of the draw.
  final Random random;

  /// Creates a new random function instance.
  const _RandomFunction(this.random, {required super.identifier});
}

/// `randint(min, max)` draws an integer between both bounds, inclusive.
/// `randint(min, max, [a, b])` also excludes the given values.
class _RandomInteger extends _RandomFunction {
  /// Creates a new random integer function instance.
  const _RandomInteger(super.random) : super(identifier: 'randint');

  @override
  int get minimumArguments => 2;

  @override
  int get maximumArguments => 3;

  @override
  int run(List<Object?> arguments) {
    if (arguments[0] is! int || arguments[1] is! int || (arguments.length == 3 && arguments[2] is! List<Object?>)) {
      throw ArgumentError('randint expects two integers and an optional list.');
    }
    final int min = arguments[0] as int;
    final int max = arguments[1] as int;
    final List<int> skipped = arguments.length == 3 ? (arguments[2] as List<Object?>).whereType<int>().where((n) => n >= min && n <= max).toSet().toList() : <int>[];
    skipped.sort();
    final int count = max - min + 1 - skipped.length;
    if (count <= 0) {
      throw ArgumentError('randint($min, $max) has no value left to draw.');
    }
    // Draw once from the remaining values, then skip the excluded integers in order.
    int value = min + random.nextInt(count);
    for (final int n in skipped) {
      if (value < n) {
        break;
      }
      value++;
    }
    return value;
  }
}

/// `choice(list)` returns a random element of a list.
class _Choice extends _RandomFunction {
  /// Creates a new choice function instance.
  const _Choice(super.random) : super(identifier: 'choice');

  @override
  int get minimumArguments => 1;

  @override
  int get maximumArguments => 1;

  @override
  Object? run(List<Object?> arguments) {
    if (arguments.first case final List<Object?> list when list.isNotEmpty) {
      return list[random.nextInt(list.length)];
    }
    throw ArgumentError('choice expects a nonempty list.');
  }
}

/// `shuffle(list)` returns a shuffled copy of a list.
class _Shuffle extends _RandomFunction {
  /// Creates a new shuffle function instance.
  const _Shuffle(super.random) : super(identifier: 'shuffle');

  @override
  int get minimumArguments => 1;

  @override
  int get maximumArguments => 1;

  @override
  List<Object?> run(List<Object?> arguments) {
    if (arguments.first case final List<Object?> list) {
      return List.of(list)..shuffle(random);
    }
    throw ArgumentError('shuffle expects a list.');
  }
}

/// `sort(list)` returns a sorted copy of a list of numbers.
class _Sort extends EvaluableFunction {
  /// Creates a new sort function instance.
  const _Sort() : super(identifier: 'sort');

  @override
  int get minimumArguments => 1;

  @override
  int get maximumArguments => 1;

  @override
  List<num> run(List<Object?> arguments) {
    if (arguments.first case final List<Object?> list when list.every((item) => item is num)) {
      return List<num>.of(list.cast<num>())..sort();
    }
    throw ArgumentError('sort expects a list of numbers.');
  }
}

/// `join(list, separator)` writes the elements of a list, separated by a text.
class _Join extends EvaluableFunction {
  /// Creates a new join function instance.
  const _Join() : super(identifier: 'join');

  @override
  int get minimumArguments => 2;

  @override
  int get maximumArguments => 2;

  @override
  String run(List<Object?> arguments) {
    if (arguments case [final List<Object?> list, final String separator]) {
      return list.map(QuestionDraw.format).join(separator);
    }
    throw ArgumentError('join expects a list and a text.');
  }
}

/// A number to write between parentheses when it is negative.
class _Parenthesized {
  /// The number.
  final Object? value;

  /// Creates a new parenthesized number instance.
  const _Parenthesized(this.value);
}

/// `paren(x)` writes a number between parentheses when it is negative, such as in `5 + (-3)`.
/// Use it only to display a number.
class _Parenthesize extends EvaluableFunction {
  /// Creates a new parenthesize function instance.
  const _Parenthesize() : super(identifier: 'paren');

  @override
  int get minimumArguments => 1;

  @override
  int get maximumArguments => 1;

  @override
  Object run(List<Object?> arguments) {
    if (arguments.first case final num number) {
      return _Parenthesized(QuestionDraw.normalize(number));
    }
    throw ArgumentError('paren expects a number.');
  }
}
