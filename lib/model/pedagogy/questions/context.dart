import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/variable.dart';
import 'package:revise_tes_maths/math/parser.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/utils.dart';

/// Represents a question context.
/// Allows to parse various texts to know how to render them.
abstract class QuestionContext<T> {
  /// The question instance.
  final Question question;

  /// The evaluation context.
  final EvaluationContext evaluationContext;

  /// The parsed question text.
  final ParseResult parsedText;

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
    ParseResult parsedText = ParseResult.parse(evaluationContext, question.text, mustachesVariableIdentifier: 'mustaches');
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

  /// Verifies the answer with the [verifyScript].
  Future<bool> _verifyWithScript(T userAnswer) async {
    try {
      if (question.verifyScript == null) {
        return false;
      }
      Object? result = MathParser.tryParseAndEvaluate(question.verifyScript!, evaluationContext: evaluationContext);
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
  final List<ParseResult> parsedChoices;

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
    ParseResult parsedText,
  ) {
    List<ParseResult> parsedChoices = [
      for (String choice in question.choices) ParseResult.parse(evaluationContext, choice),
    ];
    Map<int, int> permutation = parsedChoices.shuffleWithPermutation();
    SplayTreeSet<int>? targetChoices = question.answers == null
        ? null
        : SplayTreeSet.of({
            for (int answer in question.answers!) permutation[answer - 1]!,
          });

    evaluationContext.addVariable(
      Variable(
        identifier: 'targetChoices',
        value: targetChoices?.toList(),
      ),
    );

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
  final List<ParseResult> parsedQuestions;

  /// The parsed answers.
  final List<ParseResult> parsedAnswers;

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
    ParseResult parsedText,
  ) {
    List<ParseResult> parsedQuestions = [
      for (String question in question.associations.keys) ParseResult.parse(evaluationContext, question),
    ];
    Map<int, int> questionsPermutation = parsedQuestions.shuffleWithPermutation();

    List<ParseResult> parsedAnswers = [
      for (String answer in question.associations.values) ParseResult.parse(evaluationContext, answer),
    ];
    Map<int, int> answersPermutation = parsedAnswers.shuffleWithPermutation();

    SplayTreeMap<int, int> targetAssociations = SplayTreeMap.of({
      for (int i = 0; i < parsedQuestions.length; i++) questionsPermutation[i]!: answersPermutation[i]!,
    });

    evaluationContext.addVariable(
      Variable(
        identifier: 'targetAssociations',
        value: targetAssociations,
      ),
    );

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
  final ParseResult? parsedAnswer;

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
    ParseResult parsedText,
  ) {
    ParseResult? parsedAnswer = question.answer == null ? null : ParseResult.parse(evaluationContext, question.answer!);
    evaluationContext.addVariable(
      Variable(
        identifier: 'parsedAnswer',
        value: parsedAnswer?.unwrappedString,
      ),
    );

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
    return parsedAnswer?.unwrappedString ==
        MathParser.tryParseAndEvaluate(
          userAnswer,
          evaluationContext: evaluationContext,
        )?.toString();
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
    ParseResult parsedText,
  ) {
    ParseResult? parsedAnswer = question.answer == null ? null : ParseResult.parse(evaluationContext, question.answer!);
    bool targetAnswer = parsedAnswer?.unwrappedString == 'true';
    evaluationContext.addVariable(
      Variable(
        identifier: 'targetAnswer',
        value: targetAnswer,
      ),
    );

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

/// Represents a parsed result.
/// Holds the parsed nodes and the mustaches content.
class ParseResult {
  /// The unwrapped string.
  final String unwrappedString;

  /// The mustaches content.
  final List mustaches;

  /// Creates a new parse result instance.
  const ParseResult._({
    required this.unwrappedString,
    required this.mustaches,
  });

  /// Creates a new parse result instance from a given [string].
  factory ParseResult.parse(EvaluationContext evaluationContext, String string, { String? mustachesVariableIdentifier }) {
    List mustaches = [];
    if (mustachesVariableIdentifier != null) {
      evaluationContext.addVariable(
        Variable(
          identifier: mustachesVariableIdentifier,
          value: mustaches,
        ),
      );
    }

    String processMustaches(String input) {
      RegExp regex = RegExp(r'{{(.*?)}}');
      return input.replaceAllMapped(regex, (match) {
        String? expression = match.group(1)!;
        Object? result = MathParser.tryParseAndEvaluate(expression, evaluationContext: evaluationContext);
        mustaches.add(result);
        return result.toString();
      });
    }

    String unwrappedString = processMustaches(string);
    return ParseResult._(
      unwrappedString: unwrappedString,
      mustaches: mustaches,
    );
  }

  @override
  String toString() => unwrappedString;
}
