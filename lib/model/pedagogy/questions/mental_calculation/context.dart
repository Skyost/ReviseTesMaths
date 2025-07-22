import 'dart:async';

import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/parser.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';

/// Represents a mental calculation question context.
class MentalCalculationQuestionContext extends QuestionContext<String> {
  /// The evaluated answer.
  final Object? evaluatedAnswer;

  /// Creates a new mental calculation question context instance.
  const MentalCalculationQuestionContext._({
    required MentalCalculationQuestion super.question,
    required super.evaluationContext,
    required super.parsedText,
    required this.evaluatedAnswer,
  });

  /// Creates a new question context instance from a given [question].
  factory MentalCalculationQuestionContext(MentalCalculationQuestion question) {
    EvaluationContext evaluationContext = EvaluationContext();
    Object? evaluatedAnswer = question.expression.evaluate(evaluationContext);
    return MentalCalculationQuestionContext._(
      question: question,
      evaluationContext: evaluationContext,
      parsedText: ParseResult.parse(evaluationContext, '\$${question.text}\$'),
      evaluatedAnswer: evaluatedAnswer,
    );
  }

  @override
  MentalCalculationQuestion get question => super.question as MentalCalculationQuestion;

  @override
  FutureOr<bool> verify(String userAnswer) => MathParser.tryParseAndEvaluate(userAnswer) == evaluatedAnswer; // TODO: check if a number has been entered
}
