import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter_js/flutter_js.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/utils.dart';

/// Represents a question context.
/// Allows to parse various texts to know how to render them.
abstract class QuestionContext<T> {
  /// The question instance.
  final Question question;

  /// The JS runtime.
  final JavascriptRuntime jsRuntime;

  /// The parsed question text.
  final ParseResult parsedText;

  /// Creates a new question context instance.
  const QuestionContext({
    required this.question,
    required this.jsRuntime,
    required this.parsedText,
  });

  /// Verifies if the answer is correct.
  FutureOr<bool> verify(T answer);
}

/// Represents a chapter question context.
sealed class ChapterQuestionContext<T> extends QuestionContext<T> {
  /// Creates a new chapter question context instance.
  const ChapterQuestionContext._({
    required ChapterQuestion super.question,
    required super.jsRuntime,
    required super.parsedText,
  });

  /// Creates a new chapter question context instance from a given [question].
  factory ChapterQuestionContext(ChapterQuestion question) {
    JavascriptRuntime jsRuntime = getJavascriptRuntime();
    jsRuntime.evaluate('''
      let mustaches = [];
      function randint(min, max, mustaches?) {
        return Math.floor(Math.random() * (max - min + 1)) + min;
      }
    ''');
    ParseResult parsedText = ParseResult.parse(jsRuntime, question.text);
    for (int i = 0; i < parsedText.mustaches.length; i++) {
      jsRuntime.evaluate('mustaches[$i] = ${parsedText.mustaches[i]};');
    }
    return switch (question) {
      ChoiceQuestion() => ChoiceQuestionContext._fromQuestion(question, jsRuntime, parsedText),
      AssociationQuestion() => AssociationQuestionContext._fromQuestion(question, jsRuntime, parsedText),
      InputQuestion() => InputQuestionContext._fromQuestion(question, jsRuntime, parsedText),
    }
    as ChapterQuestionContext<T>;
  }

  @override
  ChapterQuestion get question => super.question as ChapterQuestion;

  /// Verifies the answer with the [verifyScript].
  Future<bool> _verifyWithScript(T answer) async {
    jsRuntime.evaluate('let answer = $answer;');
    return jsRuntime.evaluate(question.verifyScript ?? 'false').stringResult == 'true';
  }
}

/// Represents a choice question context.
class ChoiceQuestionContext extends ChapterQuestionContext<Set<int>> {
  /// The parsed choices.
  final List<ParseResult> parsedChoices;

  /// The target choices.
  final SplayTreeSet<int> targetChoices;

  /// Creates a new choice question context instance.
  ChoiceQuestionContext._({
    required ChoiceQuestion super.question,
    required super.jsRuntime,
    required super.parsedText,
    required this.parsedChoices,
    required Set<int> targetChoices,
  }) : targetChoices = SplayTreeSet.of(targetChoices),
       super._();

  /// Creates a new choice question context instance from a given [question].
  factory ChoiceQuestionContext._fromQuestion(
    ChoiceQuestion question,
    JavascriptRuntime jsRuntime,
    ParseResult parsedText,
  ) {
    List<ParseResult> parsedChoices = [
      for (String choice in question.choices) ParseResult.parse(jsRuntime, choice),
    ];
    Map<int, int> permutation = parsedChoices.shuffleWithPermutation();

    return ChoiceQuestionContext._(
      question: question,
      jsRuntime: jsRuntime,
      parsedText: parsedText,
      parsedChoices: parsedChoices,
      targetChoices: {
        for (int answer in question.answers) permutation[answer - 1]!,
      },
    );
  }

  @override
  ChoiceQuestion get question => super.question as ChoiceQuestion;

  @override
  FutureOr<bool> verify(Set<int> answer) async {
    if (question.shouldVerifyWithScript) {
      return await _verifyWithScript(answer);
    }
    return setEquals(targetChoices, SplayTreeSet.of(answer));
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
    required super.jsRuntime,
    required super.parsedText,
    required this.parsedQuestions,
    required this.parsedAnswers,
    required Map<int, int> targetAssociations,
  }) : targetAssociations = SplayTreeMap.of(targetAssociations),
       super._();

  /// Creates a new association question context instance from a given [question].
  factory AssociationQuestionContext._fromQuestion(
    AssociationQuestion question,
    JavascriptRuntime jsRuntime,
    ParseResult parsedText,
  ) {
    List<ParseResult> parsedQuestions = [
      for (String question in question.associations.keys) ParseResult.parse(jsRuntime, question),
    ];
    Map<int, int> questionsPermutation = parsedQuestions.shuffleWithPermutation();

    List<ParseResult> parsedAnswers = [
      for (String answer in question.associations.values) ParseResult.parse(jsRuntime, answer),
    ];
    Map<int, int> answersPermutation = parsedAnswers.shuffleWithPermutation();

    return AssociationQuestionContext._(
      question: question,
      jsRuntime: jsRuntime,
      parsedText: parsedText,
      parsedQuestions: parsedQuestions,
      parsedAnswers: parsedAnswers,
      targetAssociations: {
        for (int i = 0; i < parsedQuestions.length; i++) questionsPermutation[i]!: answersPermutation[i]!,
      },
    );
  }

  @override
  AssociationQuestion get question => super.question as AssociationQuestion;

  @override
  FutureOr<bool> verify(Map<int, int> answer) async {
    if (question.shouldVerifyWithScript) {
      return await _verifyWithScript(answer);
    }
    return mapEquals(targetAssociations, SplayTreeMap.of(answer));
  }
}

/// Represents an input question context.
class InputQuestionContext extends ChapterQuestionContext<String> {
  /// The parsed answer.
  final ParseResult parsedAnswer;

  /// Creates a new input question context instance.
  const InputQuestionContext._({
    required InputQuestion super.question,
    required super.jsRuntime,
    required super.parsedText,
    required this.parsedAnswer,
  }) : super._();

  /// Creates a new input question context instance from a given [question].
  factory InputQuestionContext._fromQuestion(
    InputQuestion question,
    JavascriptRuntime jsRuntime,
    ParseResult parsedText,
  ) {
    ParseResult parsedAnswer = ParseResult.parse(jsRuntime, question.answer);
    return InputQuestionContext._(
      question: question,
      jsRuntime: jsRuntime,
      parsedText: parsedText,
      parsedAnswer: parsedAnswer,
    );
  }

  @override
  InputQuestion get question => super.question as InputQuestion;

  @override
  FutureOr<bool> verify(String answer) async {
    if (question.shouldVerifyWithScript) {
      return await _verifyWithScript(answer);
    }
    return parsedAnswer.unwrappedString == jsRuntime.evaluate(answer).stringResult;
  }
}

/// Represents a parsed result.
/// Holds the parsed nodes and the mustaches content.
class ParseResult {
  /// The unwrapped string.
  final String unwrappedString;

  /// The mustaches content.
  final List<dynamic> mustaches;

  /// Creates a new parse result instance.
  const ParseResult._({
    required this.unwrappedString,
    required this.mustaches,
  });

  /// Creates a new parse result instance from a given [string].
  factory ParseResult.parse(JavascriptRuntime jsRuntime, String string) {
    List<dynamic> mustaches = [];
    String processMustaches(String input) {
      RegExp regex = RegExp(r'{{(.*?)}}');
      return input.replaceAllMapped(regex, (match) {
        String? expr = match.group(1)!;
        String result = jsRuntime.evaluate(expr).stringResult;
        mustaches.add(num.tryParse(result) ?? result);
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
