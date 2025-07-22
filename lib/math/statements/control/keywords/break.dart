import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/statements/statement.dart';

/// A statement that breaks the current loop.
class BreakStatement extends Statement {
  /// The break keyword.
  static const String keyword = 'break';

  @override
  BreakResult run(EvaluationContext evaluationContext) => BreakResult();

  @override
  String toString() => '$keyword;';
}

/// A result of a break statement.
class BreakResult extends RunResult {
  /// Creates a new break result instance.
  const BreakResult();
}
