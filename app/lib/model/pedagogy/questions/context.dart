import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/number.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:revise_tes_maths_questions/expression.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// Represents a question context.
/// Allows to parse various texts to know how to render them.
abstract class QuestionContext<T> {
  /// The question instance.
  final ChapterQuestion question;

  /// The question parsed text.
  final String parsedText;

  /// Creates a new question context instance.
  const QuestionContext({
    required this.question,
    required this.parsedText,
  });

  /// The worked solution, when available.
  String? get explanation => null;

  /// Verifies if the answer is correct.
  bool verify(T userAnswer);

  /// Whether the [answer] is complete enough to be submitted.
  bool canSubmit(T answer) => true;
}

/// A question answered by typing a text.
mixin TypedAnswerContext on QuestionContext<String> {
  /// The expected answer, as shown in the correction.
  String get expectedAnswer;

  /// Whether only a decimal number is accepted.
  bool get decimalOnly;

  /// Whether the answer is a number, typed on the math keyboard. Only student questions may expect words.
  bool get isNumeric => decimalOnly || ExactNumber.tryParse(expectedAnswer) != null;

  @override
  bool canSubmit(String answer) => isNumeric ? ExactNumber.tryParse(answer, decimalOnly: decimalOnly) != null : answer.trim().isNotEmpty;

  @override
  bool verify(String userAnswer) {
    final ExactNumber? target = ExactNumber.tryParse(expectedAnswer, decimalOnly: decimalOnly);
    if (target == null) {
      // Phone keyboards often capitalize the first letter. The rest of the spelling is the one given by the author.
      return !decimalOnly && userAnswer.trim().toLowerCase() == expectedAnswer.trim().toLowerCase();
    }
    return target == ExactNumber.tryParse(userAnswer, decimalOnly: decimalOnly);
  }
}

/// Renders a field with the values of one draw, or verbatim for student questions.
typedef QuestionRenderer = String Function(String text);

/// Represents a chapter question context, with the values drawn for this presentation.
sealed class ChapterQuestionContext<T> extends QuestionContext<T> {
  /// Renders the fields of this question.
  final QuestionRenderer render;

  /// Draws the variables of a [question], with the given values of its [parameters], and prepares it for display.
  factory ChapterQuestionContext(ChapterQuestion question, {Random? random, Map<String, Object?> parameters = const {}}) =>
      ChapterQuestionContext._render(question, question.template.draw(random: random, values: parameters).render);

  /// Creates a new chapter question context instance.
  ChapterQuestionContext._(ChapterQuestion question, this.render) : super(question: question, parsedText: render(question.text));

  /// Student questions may contain LaTeX groups such as `{{x+1}}`. Keep them literal.
  factory ChapterQuestionContext.custom(ChapterQuestion question) => ChapterQuestionContext._render(question, (text) => text);

  factory ChapterQuestionContext._render(ChapterQuestion question, QuestionRenderer render) => switch (question) {
    ChoiceQuestion() => ChoiceQuestionContext._(question, render),
    AssociationQuestion() => AssociationQuestionContext._(question, render),
    InputQuestion() => InputQuestionContext._(question, render),
    YesNoQuestion() => YesNoQuestionContext._(question, render),
    ExpressionQuestion() => ExpressionQuestionContext._(question, render),
    FieldsQuestion() => FieldsQuestionContext._(question, render),
    OrderQuestion() => OrderQuestionContext._(question, render),
  } as ChapterQuestionContext<T>;

  /// Reuses the values drawn for this particular question.
  @override
  late final String? explanation = question.explanation == null ? null : render(question.explanation!);
}

/// Represents a choice question context.
class ChoiceQuestionContext extends ChapterQuestionContext<Set<int>> {
  /// The parsed choices, in the order shown to the student.
  final List<String> parsedChoices;

  /// The indices of the correct choices in [parsedChoices].
  final SplayTreeSet<int> targetChoices;

  /// Creates a new choice question context instance.
  ChoiceQuestionContext._(ChoiceQuestion question, QuestionRenderer render) : this._shuffled(question, render, [for (final String choice in question.choices) render(choice)]);

  /// Shuffles the [parsedChoices] and finds the correct ones.
  ChoiceQuestionContext._shuffled(ChoiceQuestion super.question, super.render, this.parsedChoices) : targetChoices = _targets(question.answers, parsedChoices.shuffleWithPermutation()), super._();

  /// Returns the new indices of the [answers], numbered from 1 in the question.
  static SplayTreeSet<int> _targets(Set<int> answers, Map<int, int> permutation) => SplayTreeSet.of({
    for (final int answer in answers) permutation[answer - 1]!,
  });

  @override
  ChoiceQuestion get question => super.question as ChoiceQuestion;

  @override
  bool canSubmit(Set<int> answer) => answer.isNotEmpty;

  @override
  bool verify(Set<int> userAnswer) => setEquals(targetChoices, SplayTreeSet.of(userAnswer));
}

/// Represents an association question context.
class AssociationQuestionContext extends ChapterQuestionContext<Map<int, int>> {
  /// The parsed questions.
  final List<String> parsedQuestions;

  /// The parsed answers.
  final List<String> parsedAnswers;

  /// The target associations.
  final SplayTreeMap<int, int> targetAssociations;

  /// Creates a new association question context instance.
  AssociationQuestionContext._(AssociationQuestion question, QuestionRenderer render)
    : this._shuffled(
        question,
        render,
        [for (final String prompt in question.associations.keys) render(prompt)],
        [for (final String answer in question.associations.values) render(answer)],
      );

  /// Shuffles both columns and keeps track of the pairs.
  AssociationQuestionContext._shuffled(AssociationQuestion super.question, super.render, this.parsedQuestions, this.parsedAnswers)
    : targetAssociations = _targets(parsedQuestions.shuffleWithPermutation(), parsedAnswers.shuffleWithPermutation()),
      super._();

  /// Pairs the new positions of the prompts and of their answers.
  static SplayTreeMap<int, int> _targets(Map<int, int> questions, Map<int, int> answers) => SplayTreeMap.of({
    for (int i = 0; i < questions.length; i++) questions[i]!: answers[i]!,
  });

  @override
  AssociationQuestion get question => super.question as AssociationQuestion;

  @override
  bool canSubmit(Map<int, int> answer) => answer.length == parsedQuestions.length;

  @override
  bool verify(Map<int, int> userAnswer) => mapEquals(targetAssociations, SplayTreeMap.of(userAnswer));
}

/// Represents an input question context.
class InputQuestionContext extends ChapterQuestionContext<String> with TypedAnswerContext {
  /// The parsed answer.
  final String parsedAnswer;

  /// Creates a new input question context instance.
  InputQuestionContext._(InputQuestion super.question, super.render) : parsedAnswer = render(question.answer), super._();

  @override
  InputQuestion get question => super.question as InputQuestion;

  @override
  String get expectedAnswer => parsedAnswer;

  @override
  bool get decimalOnly => question.decimalOnly;
}

/// Represents a yes no question context.
class YesNoQuestionContext extends ChapterQuestionContext<bool> {
  /// The target answer.
  final bool targetAnswer;

  /// Creates a new yes no question context instance.
  YesNoQuestionContext._(YesNoQuestion super.question, super.render) : targetAnswer = render(question.answer) == 'true', super._();

  @override
  YesNoQuestion get question => super.question as YesNoQuestion;

  @override
  bool verify(bool userAnswer) => targetAnswer == userAnswer;
}

/// Reads a complete answer typed on the math keyboard, or returns `null`.
Expression? _tryParse(String answer) {
  try {
    return Expression.parse(answer);
  } on ExpressionException {
    return null;
  }
}

/// Represents an expression question context.
class ExpressionQuestionContext extends ChapterQuestionContext<String> {
  /// The expected expression, as written on the math keyboard.
  final String parsedAnswer;

  /// The expected expression.
  late final Expression expected = Expression.parse(parsedAnswer);

  /// Creates a new expression question context instance.
  ExpressionQuestionContext._(ExpressionQuestion super.question, super.render) : parsedAnswer = render(question.answer), super._();

  @override
  ExpressionQuestion get question => super.question as ExpressionQuestion;

  /// The letters of the expected answer, shown on the keyboard.
  List<String> get variables => expected.variables.toList()..sort();

  @override
  bool canSubmit(String answer) => _tryParse(answer) != null;

  @override
  bool verify(String userAnswer) => switch (_tryParse(userAnswer)) {
    Expression answer => expected.accepts(answer, form: question.form),
    null => false,
  };

  /// Explains why an answer equal to the expected one is still rejected.
  String? hint(String userAnswer) {
    final Expression? answer = _tryParse(userAnswer);
    if (answer == null || !expected.isEquivalentTo(answer) || verify(userAnswer)) {
      return null;
    }
    return switch (question.form) {
      ExpressionForm.developed => 'Ta réponse est égale à celle attendue, mais elle n\'est pas développée et réduite.',
      ExpressionForm.factored => 'Ta réponse est égale à celle attendue, mais elle n\'est pas factorisée.',
      ExpressionForm.simplified => 'Ta réponse est égale à celle attendue, mais elle peut encore être simplifiée.',
    };
  }
}

/// Represents a fields question context.
class FieldsQuestionContext extends ChapterQuestionContext<List<String>> {
  /// The rendered rows, each cell split into texts and gaps.
  final List<List<List<FieldSegment>>> parsedRows;

  /// The expected answers of the gaps, in reading order.
  final List<String> expectedAnswers;

  /// Creates a new fields question context instance.
  FieldsQuestionContext._(FieldsQuestion question, QuestionRenderer render)
    : this._split(question, render, [
        for (final List<String> row in question.rows) [for (final String cell in row) FieldsQuestion.split(render(cell))],
      ]);

  /// Lists the gaps of the [parsedRows].
  FieldsQuestionContext._split(FieldsQuestion super.question, super.render, this.parsedRows)
    : expectedAnswers = [
        for (final List<List<FieldSegment>> row in parsedRows)
          for (final List<FieldSegment> cell in row)
            for (final FieldSegment segment in cell) ?segment.answer,
      ],
      super._();

  @override
  FieldsQuestion get question => super.question as FieldsQuestion;

  /// The letters of the expected answers, shown on the keyboard.
  List<String> get variables => {for (final String answer in expectedAnswers) ...Expression.parse(answer).variables}.toList()..sort();

  /// Whether the gap at [index] is filled correctly.
  bool isCorrect(List<String> answers, int index) => switch (_tryParse(answers[index])) {
    Expression answer => Expression.parse(expectedAnswers[index]).accepts(answer),
    null => false,
  };

  @override
  bool canSubmit(List<String> answer) => answer.length == expectedAnswers.length && answer.every((value) => _tryParse(value) != null);

  @override
  bool verify(List<String> userAnswer) => userAnswer.length == expectedAnswers.length && [for (int i = 0; i < expectedAnswers.length; i++) isCorrect(userAnswer, i)].every((correct) => correct);
}

/// Represents an order question context.
class OrderQuestionContext extends ChapterQuestionContext<List<int>> {
  /// The items, in the order first shown to the student.
  final List<String> parsedItems;

  /// The items, in the expected order.
  final List<String> expectedItems;

  /// The sign shown between two consecutive items, if any.
  final String? separator;

  /// Creates a new order question context instance.
  OrderQuestionContext._(OrderQuestion question, QuestionRenderer render) : this._items(question, render, [for (final String item in question.items) render(item)]);

  /// Shuffles the [expectedItems], so that they are not already in order.
  OrderQuestionContext._items(OrderQuestion super.question, super.render, this.expectedItems)
    : parsedItems = _shuffle(expectedItems),
      separator = question.separator == null ? null : render(question.separator!),
      super._();

  /// Returns the [items] in another order.
  static List<String> _shuffle(List<String> items) {
    final List<String> result = [...items];
    while (listEquals(result, items)) {
      result.shuffle();
    }
    return result;
  }

  @override
  OrderQuestion get question => super.question as OrderQuestion;

  /// Returns the items in the given [order].
  List<String> itemsIn(List<int> order) => [for (final int index in order) parsedItems[index]];

  @override
  bool verify(List<int> userAnswer) => listEquals(itemsIn(userAnswer), expectedItems);
}
