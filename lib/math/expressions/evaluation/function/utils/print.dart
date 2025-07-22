import 'dart:io';

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the print function.
class PrintFunction extends EvaluableFunction {
  /// Creates a print function instance.
  const PrintFunction()
      : super(
          identifier: 'print',
        );

  @override
  Object? evaluate(List<Object?> arguments) {
    for (Object? argument in arguments) {
      stdout.writeln(argument);
    }
    return null;
  }
}
