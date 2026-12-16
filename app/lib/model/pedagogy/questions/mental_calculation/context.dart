import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/practice.dart';

/// Represents a mental calculation question context.
class MentalCalculationQuestionContext extends NumericQuestionContext {
  /// Creates a new context for the given [question].
  MentalCalculationQuestionContext(MentalCalculationQuestion question)
    : super(
        question: question,
        parsedText: '\$${question.text}\$',
        evaluatedAnswer: question.result,
        explanation: question.explanation,
      );

  @override
  MentalCalculationQuestion get question => super.question as MentalCalculationQuestion;
}
