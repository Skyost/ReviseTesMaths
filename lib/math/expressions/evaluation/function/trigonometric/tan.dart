import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the tangent function.
class TanFunction extends EvaluableFunction {
  /// Creates a tangent function instance.
  const TanFunction()
      : super(
          identifier: 'tan',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return math.tan(arguments.first as num);
  }
}
