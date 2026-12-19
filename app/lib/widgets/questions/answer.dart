import 'package:equatable/equatable.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';

/// Represents an answer.
class Answer<T> extends Equatable {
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
  static Answer<Object?> empty(QuestionContext<Object?> context) => switch (context) {
    ChoiceQuestionContext() => const Answer<Set<int>>(object: {}),
    AssociationQuestionContext() => const Answer<Map<int, int>>(object: {}),
    YesNoQuestionContext() => const Answer<bool?>(object: null),
    FieldsQuestionContext(:final expectedAnswers) => Answer<List<String>>(object: List.filled(expectedAnswers.length, '')),
    OrderQuestionContext(:final parsedItems) => Answer<List<int>>(object: List.generate(parsedItems.length, (index) => index)),
    _ => const Answer<String>(object: ''),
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
  List<Object?> get props => [object, isCorrect];
}

/// Allows to get the correct answers count.
extension CorrectAnswers on List<Answer<Object?>> {
  /// Returns the correct answers count.
  int get correctAnswers => where((answer) => answer.isCorrect).length;
}
