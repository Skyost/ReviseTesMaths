import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/exponential/exp.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/exponential/log.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/other/abs.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/other/ceil.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/other/floor.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/other/max.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/other/min.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/other/round.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/root/root.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/root/sqrt.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/trigonometric/acos.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/trigonometric/asin.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/trigonometric/atan.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/trigonometric/cos.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/trigonometric/sin.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/trigonometric/tan.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/utils/length.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/utils/print.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/utils/randint.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/utils/range.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/variable.dart';

/// Allows to hold variables and functions for evaluations.
class EvaluationContext {
  /// The default variables.
  static const List<Variable> _kDefaultVariables = [
    Variable(identifier: 'e', value: math.e),
    Variable(identifier: 'pi', value: math.pi),
  ];

  /// The default functions.
  static const List<EvaluableFunction> _kDefaultFunctions = [
    ExpFunction(),
    LogFunction(),
    SqrtFunction(),
    RootFunction(),
    AbsFunction(),
    CeilFunction(),
    FloorFunction(),
    RoundFunction(),
    MaxFunction(),
    MinFunction(),
    CosFunction(),
    SinFunction(),
    TanFunction(),
    ACosFunction(),
    ASinFunction(),
    ATanFunction(),
    PrintFunction(),
    LengthFunction(),
    RangeFunction(),
    RandIntFunction(),
  ];

  /// Evaluator variables.
  final Map<String, Variable> _variables;

  /// Evaluator functions.
  final Map<String, EvaluableFunction> _functions;

  /// Creates a new evaluation context instance.
  EvaluationContext({
    List<Variable> variables = _kDefaultVariables,
    List<EvaluableFunction> functions = _kDefaultFunctions,
  }) : this._(
         variables: variables.toMap(),
         functions: functions.toMap(),
       );

  /// Creates a new evaluation context instance.
  EvaluationContext._({
    required Map<String, Variable> variables,
    required Map<String, EvaluableFunction> functions,
  }) : _variables = variables,
       _functions = functions;

  /// Returns a variable.
  Variable? getVariable(String identifier) => _variables[identifier];

  /// Adds a new variable.
  void addVariable(Variable variable) => _variables[variable.identifier] = variable;

  /// Checks if the evaluator has the corresponding variable.
  bool hasVariable(String identifier) => _variables.containsKey(identifier);

  /// Removes a variable.
  void removeVariable(String identifier) => _variables.remove(identifier);

  /// Clears all variables.
  void clearVariables() => _variables.clear();

  /// Returns all variables.
  Iterable<Variable> getVariables() => _variables.values;

  /// Returns a function.
  EvaluableFunction? getFunction(String identifier) => _functions[identifier];

  /// Adds a new function.
  void addFunction(EvaluableFunction function) => _functions[function.identifier] = function;

  /// Checks if the evaluator has the corresponding function.
  bool hasFunction(String identifier) => _functions.containsKey(identifier);

  /// Removes a function.
  void removeFunction(String identifier) => _functions.remove(identifier);

  /// Clears all functions.
  void clearFunctions() => _functions.clear();

  /// Returns all functions.
  Iterable<EvaluableFunction> getFunctions() => _functions.values;

  /// Returns the variable count.
  int get variableCount => _variables.length;

  /// Returns the function count.
  int get functionCount => _functions.length;
}

/// Allows to create a map from a list of variables.
extension MapFromVariableList on List<Variable> {
  /// Creates a map from a list of variables.
  Map<String, Variable> toMap() => {
    for (Variable variable in this) variable.identifier: variable,
  };
}

/// Allows to create a map from a list of functions.
extension MapFromEvaluableFunctionList on List<EvaluableFunction> {
  /// Creates a map from a list of functions.
  Map<String, EvaluableFunction> toMap() => {
    for (EvaluableFunction function in this) function.identifier: function,
  };
}
