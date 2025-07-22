import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the arc cosine function.
class ACosFunction extends EvaluableFunction {
  /// Creates a arc cosine function instance.
  const ACosFunction()
      : super(
          identifier: 'acos',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return math.acos(arguments.first as num);
  }
}
