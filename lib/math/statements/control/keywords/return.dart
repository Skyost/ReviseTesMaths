import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';
import 'package:revise_tes_maths/math/statements/statement.dart';

/// A statement that returns a value.
class ReturnStatement extends Statement {
  /// The return keyword.
  static const String keyword = 'return';

  /// The value to return.
  final Expression? value;

  /// Creates a new return statement instance.
  const ReturnStatement({
    required this.value,
  });

  @override
  ReturnResult run(EvaluationContext evaluationContext) => ReturnResult(
    value: value?.evaluate(evaluationContext),
  );

  @override
  String toString() => value == null ? '$keyword;' : '$keyword $value;';
}

/// A result of a return statement.
class ReturnResult extends RunResult {
  /// The value to return.
  final Object? value;

  /// Creates a new return result instance.
  const ReturnResult({
    required this.value,
  });
}
