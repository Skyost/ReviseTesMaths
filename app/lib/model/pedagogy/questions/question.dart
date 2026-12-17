import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths_questions/template.dart';

/// Represents a question.
abstract class Question {
  /// The question text.
  final String text;

  /// Creates a new question instance.
  const Question({
    required this.text,
  });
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

/// A question attached to a chapter, written in the format of the question bank.
sealed class ChapterQuestion extends Question {
  /// The maximum question version supported by the app.
  static const int _kMaximumQuestionVersion = 4;

  /// The chapter id.
  final String chapterId;

  /// The optional figure accompanying the prompt.
  final QuestionFigure? figure;

  /// A worked solution, shown only during the review.
  final String? explanation;

  /// The question category.
  final QuestionCategory category;

  /// The variable data, drawn each time the question is shown.
  final QuestionTemplate template;

  /// Creates a new chapter question instance.
  const ChapterQuestion({
    required this.chapterId,
    this.category = QuestionCategory.normal,
    required super.text,
    this.explanation,
    this.figure,
    this.template = QuestionTemplate.empty,
  });

  /// Reads the fields shared by all question types.
  ChapterQuestion._fromJson(this.chapterId, Map<String, dynamic> json)
    : category = QuestionCategory.values.asNameMap()[json['category']] ?? QuestionCategory.normal,
      explanation = json['explanation'],
      figure = QuestionFigure.fromJson(json['figure']),
      template = QuestionTemplate.fromJson(json),
      super(text: json['text']);

  /// Reads a question of the given chapter. Returns `null` for a question
  /// that this version of the app cannot display.
  static ChapterQuestion? fromJson(String chapterId, Map<String, dynamic> json) {
    if ((json['version'] ?? 1) > _kMaximumQuestionVersion) {
      return null;
    }
    return switch (json['type']) {
      ChoiceQuestion.type => ChoiceQuestion.fromJson(chapterId, json),
      AssociationQuestion.type => AssociationQuestion.fromJson(chapterId, json),
      InputQuestion.type => InputQuestion.fromJson(chapterId, json),
      YesNoQuestion.type => YesNoQuestion.fromJson(chapterId, json),
      _ => null,
    };
  }

  /// Returns the question type.
  String get questionType;

  /// Converts the question to the format of the question bank.
  Map<String, dynamic> toJson() => {
    'type': questionType,
    'category': category.name,
    ...template.toJson(),
    'text': text,
    if (explanation != null) 'explanation': explanation,
    if (figure != null) 'figure': figure!.toJson(),
    ..._answerJson,
  };

  /// The fields specific to the question type.
  Map<String, dynamic> get _answerJson;
}

/// Represents a question with one or more choices.
class ChoiceQuestion extends ChapterQuestion {
  /// The choice question type.
  static const String type = 'choice';

  /// Whether to insert the selected choice into a gap in the question.
  final bool fillBlank;

  /// The choices.
  final List<String> choices;

  /// The correct answers, numbered from 1.
  final Set<int> answers;

  /// Creates a new choice question instance.
  const ChoiceQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.explanation,
    super.figure,
    super.template,
    required this.choices,
    this.fillBlank = false,
    required this.answers,
  });

  /// Creates a new choice question instance from a given JSON map.
  ChoiceQuestion.fromJson(super.chapterId, super.json) : choices = json['choices'].cast<String>(), fillBlank = json['fillBlank'] ?? false, answers = Set.of(json['answers'].cast<int>()), super._fromJson();

  @override
  String get questionType => type;

  @override
  Map<String, dynamic> get _answerJson => {
    'choices': choices,
    if (fillBlank) 'fillBlank': true,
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
    super.explanation,
    super.figure,
    super.template,
    required this.associations,
  });

  /// Creates a new association question instance from a given JSON map.
  AssociationQuestion.fromJson(super.chapterId, super.json) : associations = json['associations'].cast<String, String>(), super._fromJson();

  @override
  String get questionType => type;

  @override
  Map<String, dynamic> get _answerJson => {'associations': associations};
}

/// Represents a question that allows to enter an answer.
class InputQuestion extends ChapterQuestion {
  /// The input question type.
  static const String type = 'input';

  /// The answer.
  final String answer;

  /// Whether the exercise specifically requires decimal notation.
  final bool decimalOnly;

  /// Creates a new input question instance.
  const InputQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.explanation,
    super.figure,
    super.template,
    required this.answer,
    this.decimalOnly = false,
  });

  /// Creates a new input question instance from a given JSON map.
  InputQuestion.fromJson(super.chapterId, super.json) : answer = json['answer'].toString(), decimalOnly = json['decimalOnly'] ?? false, super._fromJson();

  @override
  String get questionType => type;

  @override
  Map<String, dynamic> get _answerJson => {
    'answer': answer,
    if (decimalOnly) 'decimalOnly': true,
  };
}

/// Represents a question that allows to answer with a yes or no.
class YesNoQuestion extends ChapterQuestion {
  /// The yes no question type.
  static const String type = 'yesNo';

  /// The answer, `true`, `false` or a value to evaluate such as `{{a > b}}`.
  final String answer;

  /// Creates a new yes no question instance.
  const YesNoQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.explanation,
    super.figure,
    super.template,
    required this.answer,
  });

  /// Creates a new yes no question instance from a given JSON map.
  YesNoQuestion.fromJson(super.chapterId, super.json) : answer = json['answer'].toString(), super._fromJson();

  @override
  String get questionType => type;

  @override
  Map<String, dynamic> get _answerJson => {'answer': answer};
}
