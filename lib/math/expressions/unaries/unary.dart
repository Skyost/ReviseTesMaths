import 'package:revise_tes_maths/math/expressions/expression.dart';

/// An unary expression that takes one operand and one operator.
abstract class UnaryExpression extends Expression {
  /// The operator of the expression.
  final String operator;

  /// The operand of the expression.
  final Expression operand;

  /// Creates a new unary expression instance.
  const UnaryExpression({
    required this.operator,
    required this.operand,
  });

  @override
  String toString() => '$operator$operand';
}
