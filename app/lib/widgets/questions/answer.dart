import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/context.dart';

/// Represents an answer.
class Answer<T> {
  /// The answer object.
  final T object;

  /// Whether the answer is correct.
  final bool isCorrect;

  /// Creates a new answer instance.
  const Answer({
    required this.object,
    this.isCorrect = false,
  });

  /// Creates an empty answer instance.
  static Answer empty(QuestionContext context) => switch (context) {
    ChoiceQuestionContext() => const Answer<Set<int>>(object: {}),
    AssociationQuestionContext() => const Answer<Map<int, int>>(object: {}),
    YesNoQuestionContext() => const Answer<bool?>(object: null),
    InputQuestionContext() || MentalCalculationQuestionContext() || _ => const Answer<String>(object: ''),
  };

  /// Copies this instance with the given parameters.
  Answer<T> copyWith({
    T? object,
    bool? isCorrect,
  }) => Answer(
    object: object ?? this.object,
    isCorrect: isCorrect ?? this.isCorrect,
  );

  @override
  bool operator ==(Object other) {
    if (other is! Answer) {
      return super == other;
    }
    return identical(this, other) || (object == other.object && isCorrect == other.isCorrect);
  }

  @override
  int get hashCode => Object.hash(object, isCorrect);
}

/// Allows to get the correct answers count.
extension CorrectAnswers on List<Answer> {
  /// Returns the correct answers count.
  int get correctAnswers => where((answer) => answer.isCorrect).length;
}
