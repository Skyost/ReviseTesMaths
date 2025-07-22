import 'package:revise_tes_maths/math/algorithm.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';
import 'package:revise_tes_maths/math/statements/statement.dart';

/// A statement that runs a list of statements if the condition is true.
class IfStatement extends Statement {
  /// The if keyword.
  static const String ifKeyword = 'if';

  /// The else keyword.
  static const String elseKeyword = 'else';

  /// The condition.
  final Expression condition;

  /// The list of statements to run if the condition is true.
  final List<Statement> thenBranch;

  /// The list of statements to run if the condition is false.
  final List<Statement>? elseBranch;

  /// Creates a new if statement instance.
  const IfStatement({
    required this.condition,
    this.thenBranch = const [],
    this.elseBranch,
  });

  @override
  RunResult? run(EvaluationContext evaluationContext) {
    Object? result = condition.evaluate(evaluationContext);
    if (result is! bool) {
      throw Exception('Condition must be a boolean.');
    }
    return result ? thenBranch.run(evaluationContext) : elseBranch?.run(evaluationContext);
  }

  @override
  String toString() {
    String result = '$ifKeyword ($condition) {';
    for (Statement statement in thenBranch) {
      result += '\n  $statement';
    }
    result += '\n}';
    if (elseBranch != null) {
      result += ' else {';
      for (Statement statement in elseBranch!) {
        result += '\n  $statement';
      }
      result += '\n}';
    }
    return result;
  }
}
