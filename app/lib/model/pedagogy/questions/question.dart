import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';

/// Represents a question.
abstract class Question {
  /// The question text.
  final String text;

  /// Creates a new question instance.
  const Question({
    required this.text,
  });
}

/// Represents a question with a custom script to verify the answer.
mixin HasVerifyScript on Question {
  /// The custom script to verify the answer.
  String? get verifyScript => null;

  /// Whether the answer should be verified with [verifyWithScript].
  bool get shouldVerifyWithScript => verifyScript != null;
}

/// A vector figure downloaded with the question and available offline.
class QuestionFigure {
  /// The compiled vector graphic encoded in Base64.
  final String data;

  /// A textual description of the information shown in the figure.
  final String description;

  /// Creates a new question figure instance.
  const QuestionFigure({
    required this.data,
    required this.description,
  });

  /// Reads the optional figure from the API or local database.
  static QuestionFigure? fromJson(Map<String, dynamic>? json) => json == null
      ? null
      : QuestionFigure(
          data: json['data'],
          description: json['description'],
        );

  /// Converts the figure to a JSON map.
  Map<String, String> toJson() => {
    'data': data,
    'description': description,
  };
}

/// A question attached to a chapter.
sealed class ChapterQuestion extends Question with HasVerifyScript {
  /// The maximum question version.
  static const int _kMaximumQuestionVersion = 3;

  /// The chapter id.
  final String chapterId;

  /// The optional figure accompanying the prompt.
  final QuestionFigure? figure;

  /// A worked solution, shown only during the review.
  final String? explanation;

  /// The question category.
  final QuestionCategory category;

  @override
  final String? verifyScript;

  /// Creates a new chapter question instance.
  const ChapterQuestion({
    required this.chapterId,
    this.category = QuestionCategory.normal,
    required super.text,
    this.verifyScript,
    this.explanation,
    this.figure,
  }) : super();

  /// Creates a new chapter question instance from a given JSON map.
  static ChapterQuestion? fromJson(
    Chapter chapter,
    Map<String, dynamic> json,
  ) {
    if ((json['version'] ?? 1) > _kMaximumQuestionVersion) {
      return null;
    }
    return switch (json['type']) {
      ChoiceQuestion.type => ChoiceQuestion.fromJson(chapter, json),
      AssociationQuestion.type => AssociationQuestion.fromJson(chapter, json),
      InputQuestion.type => InputQuestion.fromJson(chapter, json),
      YesNoQuestion.type => YesNoQuestion.fromJson(chapter, json),
      _ => null,
    };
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

  /// Whether to insert the selected choice into a gap in the question.
  final bool fillBlank;

  /// The choices.
  final List<String> choices;

  /// The correct answers.
  final Set<int>? answers;

  /// Creates a new choice question instance.
  const ChoiceQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.verifyScript,
    super.explanation,
    super.figure,
    required this.choices,
    this.fillBlank = false,
    this.answers,
  });

  /// Creates a new choice question instance from a given JSON map.
  ChoiceQuestion.fromJson(
    Chapter chapter,
    Map<String, dynamic> json,
  ) : this(
        chapterId: chapter.id,
        category: QuestionCategory.values.firstWhere(
          (element) => element.name == json['category'],
          orElse: () => QuestionCategory.normal,
        ),
        text: json['text'],
        verifyScript: json['verifyScript'],
        explanation: json['explanation'],
        figure: QuestionFigure.fromJson(json['figure']),
        choices: json['choices'].cast<String>(),
        fillBlank: json['fillBlank'] ?? false,
        answers: json['answers'] is List ? Set.from(json['answers'].cast<int>()) : null,
      );

  @override
  String get questionType => type;

  @override
  Map<String, dynamic> toJson() => {
    'type': questionType,
    'chapterId': chapterId,
    'category': category.name,
    'text': text,
    'verifyScript': verifyScript,
    if (explanation != null) 'explanation': explanation,
    if (figure != null) 'figure': figure!.toJson(),
    'choices': choices,
    if (fillBlank) 'fillBlank': true,
    'answers': answers?.toList(),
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
    super.explanation,
    super.figure,
    required this.associations,
  });

  /// Creates a new association question instance from a given JSON map.
  AssociationQuestion.fromJson(
    Chapter chapter,
    Map<String, dynamic> json,
  ) : this(
        chapterId: chapter.id,
        category: QuestionCategory.values.firstWhere(
          (element) => element.name == json['category'],
          orElse: () => QuestionCategory.normal,
        ),
        text: json['text'],
        verifyScript: json['verifyScript'],
        explanation: json['explanation'],
        figure: QuestionFigure.fromJson(json['figure']),
        associations: json['associations'].cast<String, String>(),
      );

  @override
  String get questionType => type;

  @override
  Map<String, dynamic> toJson() => {
    'type': questionType,
    'chapterId': chapterId,
    'category': category.name,
    'text': text,
    'verifyScript': verifyScript,
    if (explanation != null) 'explanation': explanation,
    if (figure != null) 'figure': figure!.toJson(),
    'associations': associations,
  };
}

/// Represents a question that allows to enter an answer.
class InputQuestion extends ChapterQuestion {
  /// The input question type.
  static const String type = 'input';

  /// The answer.
  final String? answer;

  /// Whether the exercise specifically requires decimal notation.
  final bool decimalOnly;

  /// Creates a new input question instance.
  const InputQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.verifyScript,
    super.explanation,
    super.figure,
    this.answer,
    this.decimalOnly = false,
  });

  /// Creates a new input question instance from a given JSON map.
  InputQuestion.fromJson(
    Chapter chapter,
    Map<String, dynamic> json,
  ) : this(
        chapterId: chapter.id,
        category: QuestionCategory.values.firstWhere(
          (element) => element.name == json['category'],
          orElse: () => QuestionCategory.normal,
        ),
        text: json['text'],
        verifyScript: json['verifyScript'],
        explanation: json['explanation'],
        figure: QuestionFigure.fromJson(json['figure']),
        answer: json['answer']?.toString(),
        decimalOnly: json['decimalOnly'] ?? false,
      );

  @override
  String get questionType => type;

  @override
  Map<String, dynamic> toJson() => {
    'type': questionType,
    'chapterId': chapterId,
    'category': category.name,
    'text': text,
    'verifyScript': verifyScript,
    if (explanation != null) 'explanation': explanation,
    if (figure != null) 'figure': figure!.toJson(),
    'answer': answer,
    if (decimalOnly) 'decimalOnly': true,
  };
}

/// Represents a question that allows to answer with a yes or no.
class YesNoQuestion extends ChapterQuestion {
  /// The yes no question type.
  static const String type = 'yesNo';

  /// The answer.
  final String? answer;

  /// Creates a new yes no question instance.
  const YesNoQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.verifyScript,
    super.explanation,
    super.figure,
    this.answer,
  });

  /// Creates a new yes no question instance from a given JSON map.
  YesNoQuestion.fromJson(
    Chapter chapter,
    Map<String, dynamic> json,
  ) : this(
        chapterId: chapter.id,
        category: QuestionCategory.values.firstWhere(
          (element) => element.name == json['category'],
          orElse: () => QuestionCategory.normal,
        ),
        text: json['text'],
        verifyScript: json['verifyScript'],
        explanation: json['explanation'],
        figure: QuestionFigure.fromJson(json['figure']),
        answer: json['answer']?.toString(),
      );

  @override
  String get questionType => type;

  @override
  Map<String, dynamic> toJson() => {
    'type': questionType,
    'chapterId': chapterId,
    'category': category.name,
    'text': text,
    'verifyScript': verifyScript,
    if (explanation != null) 'explanation': explanation,
    if (figure != null) 'figure': figure!.toJson(),
    'answer': answer,
  };
}
