import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the root function.
class RootFunction extends EvaluableFunction {
  /// Creates a root function instance.
  const RootFunction()
      : super(
          identifier: 'root',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 2 || arguments.first is! num || arguments[1] is! num) {
      throw ArgumentError('This function takes two arguments of type number.');
    }

    return math.pow(arguments.first as num, 1 / (arguments[1] as num));
  }
}
