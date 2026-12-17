import 'dart:math';

import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/practice.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:revise_tes_maths_questions/template.dart';
import 'package:scriny/scriny.dart';

/// Generates mental calculation questions using the selected operations.
List<MentalCalculationQuestion> generateMentalCalculationQuestions(
  MentalCalculationQuestionListSettings settings, {
  Random? random,
}) {
  Random rng = random ?? Random();
  List<NumberSize> sizes = settings.numberSizes.toList();
  List<Operation> operations = settings.operations.toList();
  if (sizes.isEmpty) {
    throw ArgumentError.value(sizes, 'numberSizes', 'Select at least one size.');
  }

  /// Generates an operand sign.
  int sign() => settings.allowNegatives && rng.nextInt(4) == 0 ? -1 : 1;

  /// Prefers small factors, or multiples of ten when using larger numbers.
  int factor() {
    NumberSize size = sizes.contains(NumberSize.small) ? NumberSize.small : rng.randomElement(sizes);
    return sign() * (2 + rng.nextInt(9)) * size.inf;
  }

  /// Generates an integer of the given size.
  int integer(NumberSize size) => sign() * size.generateRandomNumber(rng);

  return generatePracticeSeries(
    random: rng,
    count: settings.count,
    skills: operations,
    generate: (operation, index) {
      NumberSize size = rng.randomElement(sizes);
      bool product = operation == Operation.multiply || operation == Operation.divide;
      bool chain = settings.allowChains && index % 5 == 4;
      bool decimal = settings.allowDecimals && !chain && index.isEven;

      // Keep the first operand in integer tenths until the expression is built.
      int units;
      if (decimal && product && size != NumberSize.small) {
        // For larger products, use halves of the form 20.5 or 300.5.
        units = sign() * ((1 + rng.nextInt(9)) * size.inf * 10 + 5);
      } else if (decimal) {
        units = sign() * ((size.inf + rng.nextInt(size.sup - size.inf)) * 10 + 1 + rng.nextInt(9));
      } else if (product && size != NumberSize.small) {
        units = sign() * (1 + rng.nextInt(10)) * size.inf;
      } else {
        units = integer(size);
      }
      int other = product ? factor() : integer(rng.randomElement(sizes));

      // For division, draw the quotient first. This avoids recurring decimals.
      int leftUnits = operation == Operation.divide ? units * other : units;
      NumberLiteral left = NumberLiteral(value: decimal ? leftUnits / 10 : leftUnits);
      NumberLiteral right = NumberLiteral(value: other);
      BinaryExpression expression = operation.expression(left, right, settings.allowNegatives);

      if (chain) {
        Operation outer = rng.randomElement(operations);
        num intermediate = expression.evaluate(EvaluationContext()) as num;
        // A zero sum or difference cannot be used as the divisor.
        if (outer == Operation.divide && intermediate == 0) {
          outer = operation;
        }
        if (outer == Operation.divide) {
          expression = DivisionExpression(
            left: NumberLiteral(value: intermediate.toInt() * factor()),
            right: expression,
          );
        } else {
          NumberLiteral extra = NumberLiteral(value: outer == Operation.multiply ? factor() : integer(rng.randomElement(sizes)));
          expression = rng.nextBool() ? outer.expression(extra, expression, settings.allowNegatives) : outer.expression(expression, extra, settings.allowNegatives);
        }
      }
      return MentalCalculationQuestion(
        expression: expression,
        tenths: decimal,
      );
    },
    text: (question) => question.text,
  );
}

/// Allows to build a calculation from an operation.
extension _OperationExpression on Operation {
  /// Orders the operands of a subtraction when negative answers are disabled.
  BinaryExpression expression(Expression left, Expression right, bool allowNegatives) {
    if (this == Operation.minus && !allowNegatives) {
      EvaluationContext context = EvaluationContext();
      if ((left.evaluate(context) as num) < (right.evaluate(context) as num)) {
        return SubtractionExpression(left: right, right: left);
      }
    }
    return switch (this) {
      Operation.plus => AdditionExpression(left: left, right: right),
      Operation.minus => SubtractionExpression(left: left, right: right),
      Operation.multiply => MultiplicationExpression(left: left, right: right),
      Operation.divide => DivisionExpression(left: left, right: right),
    };
  }
}

/// Represents a mental calculation question.
class MentalCalculationQuestion extends Question {
  /// The expression displayed to the student.
  final Expression expression;

  /// The result of the expression.
  final num result;

  /// Creates a new mental calculation question instance.
  MentalCalculationQuestion({
    required this.expression,
    bool tenths = false,
  }) : result = _evaluate(expression, tenths),
       super(text: expression.latex);

  /// Removes floating point noise from exercises drawn in integer tenths.
  static num _evaluate(Expression expression, bool tenths) {
    num value = expression.evaluate(EvaluationContext()) as num;
    return tenths ? (value * 10).round() / 10 : value;
  }

  /// Shows the two steps of a calculation or checks the result with the inverse operation.
  String? get explanation {
    if (expression is! BinaryExpression) {
      return null;
    }
    BinaryExpression binary = expression as BinaryExpression;
    Expression left = binary.left;
    Expression right = binary.right;
    Expression inner = left is BinaryExpression ? left : right;
    String answer = NumberLiteral(value: result).latex;
    if (inner is BinaryExpression) {
      num intermediate = inner.evaluate(EvaluationContext()) as num;
      String value = NumberLiteral(value: intermediate).latex;
      String a = left == inner ? value : left.latex;
      String b = right == inner ? value : right.latex;
      return 'On commence par les parenthèses. \$${inner.latex} = $value\$. Puis \$$a ${binary.latexOperator} $b = $answer\$.';
    }
    return switch (binary) {
      AdditionExpression() => 'Vérifie par la soustraction. \$$answer - ${right.latex} = ${left.latex}\$.',
      SubtractionExpression() => 'Vérifie par l’addition. \$$answer + ${right.latex} = ${left.latex}\$.',
      MultiplicationExpression() when right is NumberLiteral && right.value != 0 => 'Vérifie par la division. \$$answer \\div ${right.latex} = ${left.latex}\$.',
      DivisionExpression() => 'Vérifie par la multiplication. \$$answer \\times ${right.latex} = ${left.latex}\$.',
      _ => null,
    };
  }
}

/// Allows to get the LaTeX representation of a calculation.
extension _Latex on Expression {
  /// Preserves the order of operations, including nested divisions.
  String get latex {
    if (this case NumberLiteral(:final value)) {
      String text = QuestionDraw.format(value, inFormula: true);
      return value < 0 ? '($text)' : text;
    }
    BinaryExpression binary = this as BinaryExpression;
    String operand(Expression term) => term is BinaryExpression ? '(${term.latex})' : term.latex;
    return '${operand(binary.left)} ${binary.latexOperator} ${operand(binary.right)}';
  }
}

/// Allows to get the LaTeX representation of an operator.
extension _LatexOperator on BinaryExpression {
  /// The LaTeX operator.
  String get latexOperator => Operation.values.firstWhere((operation) => operation.jsSymbol == symbol).latexSymbol;
}
