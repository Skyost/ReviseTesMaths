import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the arc sine function.
class ASinFunction extends EvaluableFunction {
  /// Creates a arc sine function instance.
  const ASinFunction()
      : super(
          identifier: 'asin',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return math.asin(arguments.first as num);
  }
}
