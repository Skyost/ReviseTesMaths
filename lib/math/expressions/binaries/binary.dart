import 'package:revise_tes_maths/math/expressions/expression.dart';

/// Represents a binary expression with two operands and an operator.
abstract class BinaryExpression extends Expression {
  /// The left operand.
  final Expression left;

  /// The operator.
  final String operator;

  /// The right operand.
  final Expression right;

  /// Creates a new binary expression instance.
  const BinaryExpression({
    required this.left,
    required this.operator,
    required this.right,
  });

  @override
  String toString() => '$left $operator $right';
}
