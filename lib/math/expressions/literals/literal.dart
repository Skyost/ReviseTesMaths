import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';

/// An expression that represents a literal value.
class Literal<T extends Object?> extends Expression {
  /// The value of the literal.
  final T value;

  /// Creates a new literal instance.
  const Literal({
    required this.value,
  });

  @override
  T evaluate(EvaluationContext evaluationContext) => value;

  @override
  String toString() => '$value';
}
