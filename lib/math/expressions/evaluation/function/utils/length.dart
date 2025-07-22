import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the length function.
class LengthFunction extends EvaluableFunction {
  /// Creates a length function instance.
  const LengthFunction()
      : super(
          identifier: 'length',
        );

  @override
  Object? evaluate(List<Object?> arguments) {
    if (arguments.length != 1) {
      throw ArgumentError('This function takes one argument.');
    }
    if (arguments.first is List) {
      return (arguments.first as List).length;
    }
    if (arguments.first is Map) {
      return (arguments.first as Map).length;
    }
    return arguments.first.toString().length;
  }
}
