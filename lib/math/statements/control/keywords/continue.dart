import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/statements/statement.dart';

/// A statement that continues the current loop.
class ContinueStatement extends Statement {
  /// The continue keyword.
  static const String keyword = 'continue';

  @override
  ContinueResult run(EvaluationContext evaluationContext) => ContinueResult();

  @override
  String toString() => '$keyword;';
}

/// A result of a continue statement.
class ContinueResult extends RunResult {
  /// Creates a new continue result instance.
  const ContinueResult();
}
