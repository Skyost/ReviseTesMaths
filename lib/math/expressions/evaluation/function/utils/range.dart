import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the range function.
class RangeFunction extends EvaluableFunction {
  /// Creates a range function instance.
  const RangeFunction()
      : super(
          identifier: 'range',
        );

  @override
  Object? evaluate(List<Object?> arguments) {
    if (arguments.isEmpty || arguments.first is! num) {
      throw ArgumentError('This function takes at least one argument of type number.');
    }
    if (arguments.length >= 4) {
      throw ArgumentError('This function takes at most three arguments.');
    }

    num start = arguments.first as num;
    num stop;
    num step = 1;
    if (arguments.length >= 2) {
      if (arguments[1] is! num) {
        throw ArgumentError('The second argument must be of type number.');
      }
      stop = arguments[1] as num;
      if (arguments.length >= 3) {
        if (arguments[2] is! num) {
          throw ArgumentError('The third argument must be of type number.');
        }
        if (arguments[2] == 0) {
          throw ArgumentError('The third argument cannot be equal to zero.');
        }
        step = arguments[2] as num;
      }
    } else {
      stop = start;
      start = 0;
    }

    List<num> result = [];
    if (step > 0) {
      for (num i = start; i < stop; i += step) {
        result.add(i);
      }
    } else {
      for (num i = start; i > stop; i += step) {
        result.add(i);
      }
    }

    return result;
  }
}
