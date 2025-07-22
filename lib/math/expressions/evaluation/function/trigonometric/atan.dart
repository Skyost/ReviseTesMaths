import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the arc tangent function.
class ATanFunction extends EvaluableFunction {
  /// Creates a arc tangent function instance.
  const ATanFunction()
      : super(
          identifier: 'atan',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return math.atan(arguments.first as num);
  }
}
