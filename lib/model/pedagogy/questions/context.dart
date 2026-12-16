import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:scriny/scriny.dart';

/// Represents a question context.
/// Allows to parse various texts to know how to render them.
abstract class QuestionContext<T> {
  /// The question instance.
  final Question question;

  /// The evaluation context.
  final EvaluationContext evaluationContext;

  /// The question parsed text.
  final String parsedText;

  /// Creates a new question context instance.
  const QuestionContext({
    required this.question,
    required this.evaluationContext,
    required this.parsedText,
  });

  /// Verifies if the answer is correct.
  FutureOr<bool> verify(T userAnswer);
}

/// Represents a chapter question context.
sealed class ChapterQuestionContext<T> extends QuestionContext<T> {
  /// Creates a new chapter question context instance.
  const ChapterQuestionContext._({
    required ChapterQuestion super.question,
    required super.evaluationContext,
    required super.parsedText,
  });

  /// Creates a new chapter question context instance from a given [question].
  factory ChapterQuestionContext(ChapterQuestion question) {
    EvaluationContext evaluationContext = EvaluationContext();
    String parsedText = _parseString(evaluationContext, question.text, mustachesVariableIdentifier: 'mustaches');
    return switch (question) {
          ChoiceQuestion() => ChoiceQuestionContext._fromQuestion(question, evaluationContext, parsedText),
          AssociationQuestion() => AssociationQuestionContext._fromQuestion(question, evaluationContext, parsedText),
          InputQuestion() => InputQuestionContext._fromQuestion(question, evaluationContext, parsedText),
          YesNoQuestion() => YesNoQuestionContext._fromQuestion(question, evaluationContext, parsedText),
        }
        as ChapterQuestionContext<T>;
  }

  @override
  ChapterQuestion get question => super.question as ChapterQuestion;

  /// Parses a [string], evaluates the mustaches and returns the unwrapped string.
  static String _parseString(EvaluationContext evaluationContext, String string, {String? mustachesVariableIdentifier}) {
    List mustaches = [];
    if (mustachesVariableIdentifier != null) {
      evaluationContext.setIdentifierValue(mustachesVariableIdentifier, mustaches);
    }

    String processMustaches(String input) {
      RegExp regex = RegExp(r'{{(.*?)}}');
      return input.replaceAllMapped(regex, (match) {
        String? expression = match.group(1)!;
        Object? result = ScrinyParser.tryParseProgram(expression, evaluationContext: evaluationContext)?.run();
        mustaches.add(result);
        if (mustachesVariableIdentifier != null) {
          evaluationContext.setIdentifierValue(mustachesVariableIdentifier, mustaches);
        }
        return result.toString();
      });
    }

    String unwrappedString = processMustaches(string);
    return unwrappedString;
  }

  /// Verifies the answer with the [verifyScript].
  Future<bool> _verifyWithScript(T userAnswer) async {
    try {
      if (question.verifyScript == null) {
        return false;
      }
      Object? result = ScrinyParser.tryParseProgram(question.verifyScript!, evaluationContext: evaluationContext)?.run();
      return result == true;
    } catch (ex, stacktrace) {
      printException(ex, stacktrace);
      return false;
    }
  }
}

/// Represents a choice question context.
class ChoiceQuestionContext extends ChapterQuestionContext<Set<int>> {
  /// The parsed choices.
  final List<String> parsedChoices;

  /// The target choices.
  final SplayTreeSet<int>? targetChoices;

  /// Creates a new choice question context instance.
  ChoiceQuestionContext._({
    required ChoiceQuestion super.question,
    required super.evaluationContext,
    required super.parsedText,
    required this.parsedChoices,
    this.targetChoices,
  }) : super._();

  /// Creates a new choice question context instance from a given [question].
  factory ChoiceQuestionContext._fromQuestion(
    ChoiceQuestion question,
    EvaluationContext evaluationContext,
    String parsedText,
  ) {
    List<String> parsedChoices = [
      for (String choice in question.choices) ChapterQuestionContext._parseString(evaluationContext, choice),
    ];
    Map<int, int> permutation = parsedChoices.shuffleWithPermutation();
    SplayTreeSet<int>? targetChoices = question.answers == null
        ? null
        : SplayTreeSet.of({
            for (int answer in question.answers!) permutation[answer - 1]!,
          });

    evaluationContext.setIdentifierValue('targetChoices', targetChoices?.toList());

    return ChoiceQuestionContext._(
      question: question,
      evaluationContext: evaluationContext,
      parsedText: parsedText,
      parsedChoices: parsedChoices,
      targetChoices: targetChoices,
    );
  }

  @override
  ChoiceQuestion get question => super.question as ChoiceQuestion;

  @override
  FutureOr<bool> verify(Set<int> userAnswer) async {
    if (question.shouldVerifyWithScript) {
      return await _verifyWithScript(userAnswer);
    }
    return setEquals(targetChoices, SplayTreeSet.of(userAnswer));
  }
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
  AssociationQuestionContext._({
    required AssociationQuestion super.question,
    required super.evaluationContext,
    required super.parsedText,
    required this.parsedQuestions,
    required this.parsedAnswers,
    required this.targetAssociations,
  }) : super._();

  /// Creates a new association question context instance from a given [question].
  factory AssociationQuestionContext._fromQuestion(
    AssociationQuestion question,
    EvaluationContext evaluationContext,
    String parsedText,
  ) {
    List<String> parsedQuestions = [
      for (String question in question.associations.keys) ChapterQuestionContext._parseString(evaluationContext, question),
    ];
    Map<int, int> questionsPermutation = parsedQuestions.shuffleWithPermutation();

    List<String> parsedAnswers = [
      for (String answer in question.associations.values) ChapterQuestionContext._parseString(evaluationContext, answer),
    ];
    Map<int, int> answersPermutation = parsedAnswers.shuffleWithPermutation();

    SplayTreeMap<int, int> targetAssociations = SplayTreeMap.of({
      for (int i = 0; i < parsedQuestions.length; i++) questionsPermutation[i]!: answersPermutation[i]!,
    });

    evaluationContext.setIdentifierValue('targetAssociations', targetAssociations);

    return AssociationQuestionContext._(
      question: question,
      evaluationContext: evaluationContext,
      parsedText: parsedText,
      parsedQuestions: parsedQuestions,
      parsedAnswers: parsedAnswers,
      targetAssociations: targetAssociations,
    );
  }

  @override
  AssociationQuestion get question => super.question as AssociationQuestion;

  @override
  FutureOr<bool> verify(Map<int, int> userAnswer) async {
    if (question.shouldVerifyWithScript) {
      return await _verifyWithScript(userAnswer);
    }
    return mapEquals(targetAssociations, SplayTreeMap.of(userAnswer));
  }
}

/// Represents an input question context.
class InputQuestionContext extends ChapterQuestionContext<String> {
  /// The parsed answer.
  final String? parsedAnswer;

  /// Creates a new input question context instance.
  const InputQuestionContext._({
    required InputQuestion super.question,
    required super.evaluationContext,
    required super.parsedText,
    this.parsedAnswer,
  }) : super._();

  /// Creates a new input question context instance from a given [question].
  factory InputQuestionContext._fromQuestion(
    InputQuestion question,
    EvaluationContext evaluationContext,
    String parsedText,
  ) {
    String? parsedAnswer = question.answer == null ? null : ChapterQuestionContext._parseString(evaluationContext, question.answer!);
    evaluationContext.setIdentifierValue('parsedAnswer', parsedAnswer);

    return InputQuestionContext._(
      question: question,
      evaluationContext: evaluationContext,
      parsedText: parsedText,
      parsedAnswer: parsedAnswer,
    );
  }

  @override
  InputQuestion get question => super.question as InputQuestion;

  @override
  FutureOr<bool> verify(String userAnswer) async {
    if (question.shouldVerifyWithScript) {
      return await _verifyWithScript(userAnswer);
    }
    String parsedUserAnswer = ScrinyParser.tryParseProgram(userAnswer, evaluationContext: evaluationContext)?.run()?.toString() ?? userAnswer;
    return parsedAnswer == parsedUserAnswer;
  }
}

/// Represents a yes no question context.
class YesNoQuestionContext extends ChapterQuestionContext<bool> {
  /// The target answer.
  final bool? targetAnswer;

  /// Creates a new yes no question context instance.
  const YesNoQuestionContext._({
    required YesNoQuestion super.question,
    required super.evaluationContext,
    required super.parsedText,
    this.targetAnswer,
  }) : super._();

  /// Creates a new yes no question context instance from a given [question].
  factory YesNoQuestionContext._fromQuestion(
    YesNoQuestion question,
    EvaluationContext evaluationContext,
    String parsedText,
  ) {
    String? parsedAnswer = question.answer == null ? null : ChapterQuestionContext._parseString(evaluationContext, question.answer!);
    bool targetAnswer = parsedAnswer == 'true';
    evaluationContext.setIdentifierValue('targetAnswer', targetAnswer);

    return YesNoQuestionContext._(
      question: question,
      evaluationContext: evaluationContext,
      parsedText: parsedText,
      targetAnswer: targetAnswer,
    );
  }

  @override
  YesNoQuestion get question => super.question as YesNoQuestion;

  @override
  FutureOr<bool> verify(bool userAnswer) async {
    if (question.shouldVerifyWithScript) {
      return await _verifyWithScript(userAnswer);
    }
    bool targetAnswerResult = targetAnswer == true;
    return targetAnswerResult == userAnswer;
  }
}
