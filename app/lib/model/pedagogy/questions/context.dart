import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/number.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/utils.dart';

/// Represents a question context.
/// Allows to parse various texts to know how to render them.
abstract class QuestionContext<T> {
  /// The question instance.
  final Question question;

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
}

/// A question answered by typing a text.
mixin TypedAnswerContext on QuestionContext<String> {
  /// The expected answer, as shown in the correction.
  String get expectedAnswer;

  /// Whether only a decimal number is accepted. The app then shows a numeric keyboard.
  bool get decimalOnly;

  /// Whether the [answer] can be submitted.
  bool canSubmit(String answer) => decimalOnly ? ExactNumber.tryParse(answer, decimalOnly: true) != null : answer.trim().isNotEmpty;

  @override
  bool verify(String userAnswer) {
    ExactNumber? target = ExactNumber.tryParse(expectedAnswer, decimalOnly: decimalOnly);
    if (target == null) {
      // Text answers still use the spelling given by the author.
      return !decimalOnly && userAnswer.trim() == expectedAnswer.trim();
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

  /// Creates a new chapter question context instance.
  ChapterQuestionContext._(ChapterQuestion question, this.render) : super(question: question, parsedText: render(question.text));

  /// Draws the variables of a [question], with the given values of its [parameters], and prepares it for display.
  factory ChapterQuestionContext(ChapterQuestion question, {Random? random, Map<String, Object?> parameters = const {}}) {
    return ChapterQuestionContext._render(question, question.template.draw(random: random, values: parameters).render);
  }

  /// Student questions may contain LaTeX groups such as `{{x+1}}`. Keep them literal.
  factory ChapterQuestionContext.custom(ChapterQuestion question) => ChapterQuestionContext._render(question, (text) => text);

  factory ChapterQuestionContext._render(ChapterQuestion question, QuestionRenderer render) {
    return switch (question) {
      ChoiceQuestion() => ChoiceQuestionContext._(question, render),
      AssociationQuestion() => AssociationQuestionContext._(question, render),
      InputQuestion() => InputQuestionContext._(question, render),
      YesNoQuestion() => YesNoQuestionContext._(question, render),
    } as ChapterQuestionContext<T>;
  }

  @override
  ChapterQuestion get question => super.question as ChapterQuestion;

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
  ChoiceQuestionContext._(ChoiceQuestion question, QuestionRenderer render) : this._shuffled(question, render, [for (String choice in question.choices) render(choice)]);

  /// Shuffles the [parsedChoices] and finds the correct ones.
  ChoiceQuestionContext._shuffled(ChoiceQuestion super.question, super.render, this.parsedChoices) : targetChoices = _targets(question.answers, parsedChoices.shuffleWithPermutation()), super._();

  /// Returns the new indices of the [answers], numbered from 1 in the question.
  static SplayTreeSet<int> _targets(Set<int> answers, Map<int, int> permutation) => SplayTreeSet.of({
    for (int answer in answers) permutation[answer - 1]!,
  });

  @override
  ChoiceQuestion get question => super.question as ChoiceQuestion;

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
        [for (String prompt in question.associations.keys) render(prompt)],
        [for (String answer in question.associations.values) render(answer)],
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
