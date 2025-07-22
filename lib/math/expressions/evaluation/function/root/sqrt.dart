import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the squared root function.
class SqrtFunction extends EvaluableFunction {
  /// Creates a squared root function instance.
  const SqrtFunction()
      : super(
          identifier: 'sqrt',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return math.sqrt(arguments.first as num);
  }
}
