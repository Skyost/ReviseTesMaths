import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the random integer function.
class RandIntFunction extends EvaluableFunction {
  /// Creates a random integer function instance.
  const RandIntFunction()
      : super(
          identifier: 'randint',
        );

  @override
  Object? evaluate(List<Object?> arguments) {
    if (arguments.length >= 4) {
      throw ArgumentError('This function takes at most three arguments.');
    }
    math.Random random = math.Random();
    if (arguments.isEmpty) {
      return random.nextBool() ? 1 : 0;
    }

    if (arguments.first is! num) {
      throw ArgumentError('The first argument must be of type number.');
    }

    num min = arguments.first as num;
    num max;
    List excludes = [];
    if (arguments.length >= 2) {
      if (arguments[1] is! num) {
        throw ArgumentError('The second argument must be of type number.');
      }
      max = arguments[1] as num;
      if (arguments.length >= 3) {
        if (arguments[2] is! List) {
          throw ArgumentError('The third argument must be of type list.');
        }
        excludes = arguments[2] as List;
      }
    } else {
      max = min;
      min = 0;
    }

    List<num> possibles = [];
    for (num i = min; i <= max; i++) {
      if (!excludes.contains(i)) {
        possibles.add(i);
      }
    }

    if (possibles.isNotEmpty) {
      int index = (random.nextDouble() * possibles.length).floor();
      return possibles[index];
    } else {
      return min + (random.nextDouble() * (max - min + 1)).floor();
    }
  }
}
