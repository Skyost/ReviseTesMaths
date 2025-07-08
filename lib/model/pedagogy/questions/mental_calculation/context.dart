import 'dart:async';

import 'package:flutter_js/flutter_js.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';

/// Represents a mental calculation question context.
class MentalCalculationQuestionContext extends QuestionContext<String> {
  /// The evaluated answer.
  final String evaluatedAnswer;

  /// Creates a new mental calculation question context instance.
  const MentalCalculationQuestionContext._({
    required MentalCalculationQuestion super.question,
    required super.jsRuntime,
    required super.parsedText,
    required this.evaluatedAnswer,
  });

  /// Creates a new question context instance from a given [question].
  factory MentalCalculationQuestionContext(MentalCalculationQuestion question) {
    JavascriptRuntime jsRuntime = getJavascriptRuntime();
    String evaluatedAnswer = jsRuntime.evaluate(question.expression.js).stringResult;
    return MentalCalculationQuestionContext._(
      question: question,
      jsRuntime: jsRuntime,
      parsedText: ParseResult.parse(jsRuntime, '\$${question.text}\$'),
      evaluatedAnswer: evaluatedAnswer,
    );
  }

  @override
  MentalCalculationQuestion get question => super.question as MentalCalculationQuestion;

  @override
  FutureOr<bool> verify(String userAnswer) => jsRuntime.evaluate(question.expression.js).stringResult == evaluatedAnswer; // TODO: check if a number has been entered
}
