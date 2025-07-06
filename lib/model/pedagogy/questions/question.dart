import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';

/// Represents a question.
abstract class Question {
  /// The question text.
  final String text;

  /// The custom script to verify the answer.
  final String? verifyScript;

  /// Creates a new question instance.
  const Question({
    required this.text,
    this.verifyScript,
  });
}

/// A question attached to a chapter.
sealed class ChapterQuestion extends Question {
  /// The chapter id.
  final String chapterId;

  /// The question category.
  final QuestionCategory category;

  /// Creates a new chapter question instance.
  const ChapterQuestion._({
    required this.chapterId,
    this.category = QuestionCategory.normal,
    required super.text,
    super.verifyScript,
  }) : super();

  /// Creates a new chapter question instance from a given JSON map.
  static ChapterQuestion? fromJson(Chapter chapter, Map<String, dynamic> json) {
    QuestionCategory category = QuestionCategory.values.firstWhere((element) => element.name == json['category'], orElse: () => QuestionCategory.normal);
    switch (json['type']) {
      case ChoiceQuestion.type:
        return ChoiceQuestion(
          chapterId: chapter.id,
          category: category,
          text: json['text'],
          verifyScript: json['verifyScript'],
          choices: json['choices'].cast<String>(),
          answers: Set.from(json['answers'].cast<int>()),
        );
      case AssociationQuestion.type:
        return AssociationQuestion(
          chapterId: chapter.id,
          category: category,
          text: json['text'],
          verifyScript: json['verifyScript'],
          associations: json['associations'],
        );
      case InputQuestion.type:
        return InputQuestion(
          chapterId: chapter.id,
          category: category,
          text: json['text'],
          verifyScript: json['verifyScript'],
          answer: json['answer'],
        );
    }
    return null;
  }

  /// Returns the question type.
  String get questionType;

  /// Converts the question to a JSON map.
  Map<String, dynamic> toJson();
}

/// Represents a question with one or more choices.
class ChoiceQuestion extends ChapterQuestion {
  /// The choice question type.
  static const String type = 'choice';

  /// The choices.
  final List<String> choices;

  /// The correct answers.
  final Set<int> answers;

  /// Creates a new choice question instance.
  const ChoiceQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.verifyScript,
    required this.choices,
    required this.answers,
  }) : super._();

  @override
  String get questionType => type;

  @override
  Map<String, dynamic> toJson() => {
    'type': questionType,
    'chapterId': chapterId,
    'category': category.name,
    'text': text,
    'verifyScript': verifyScript,
    'choices': choices,
    'answers': answers.toList(),
  };
}

/// Represents a question that allows to have multiple answers that map to each others.
class AssociationQuestion extends ChapterQuestion {
  /// The association question type.
  static const String type = 'association';

  /// The associations.
  final Map<String, String> associations;

  /// Creates a new association question instance.
  const AssociationQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.verifyScript,
    required this.associations,
  }) : super._();

  @override
  String get questionType => type;

  @override
  Map<String, dynamic> toJson() => {
    'type': questionType,
    'chapterId': chapterId,
    'category': category.name,
    'text': text,
    'verifyScript': verifyScript,
    'associations': associations,
  };
}

/// Represents a question that allows to enter an answer.
class InputQuestion extends ChapterQuestion {
  /// The input question type.
  static const String type = 'input';

  /// The answer.
  final String answer;

  /// Creates a new input question instance.
  const InputQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.verifyScript,
    required this.answer,
  }) : super._();

  @override
  String get questionType => type;

  @override
  Map<String, dynamic> toJson() => {
    'type': questionType,
    'chapterId': chapterId,
    'category': category.name,
    'text': text,
    'verifyScript': verifyScript,
    'answer': answer,
  };
}
