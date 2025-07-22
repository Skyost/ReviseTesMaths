import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the natural logarithm function.
class LogFunction extends EvaluableFunction {
  /// Creates a natural logarithm function instance.
  const LogFunction()
      : super(
          identifier: 'log',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return math.log(arguments.first as num);
  }
}
