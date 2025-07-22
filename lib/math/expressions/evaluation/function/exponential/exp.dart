import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the exponential function.
class ExpFunction extends EvaluableFunction {
  /// Creates an exponential function instance.
  const ExpFunction()
      : super(
          identifier: 'exp',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return math.exp(arguments.first as num);
  }
}
