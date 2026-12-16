import 'dart:async';
import 'dart:math';

import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:scriny/scriny.dart';

/// Represents a numerical exercise independent of chapter memorization.
class NumericQuestionContext extends QuestionContext<String> {
  /// A signed number with optional thousands separators and decimal part.
  static final RegExp _number = RegExp(r'^[+-]?(?:\d+|\d{1,3}(?:[ \u00a0\u202f]\d{3})+)(?:[.,]\d+)?$');

  /// The accepted thousands separators.
  static final RegExp _separators = RegExp(r'[ \u00a0\u202f]');

  /// The expected answer.
  final num evaluatedAnswer;

  @override
  final String? explanation;

  /// Creates a new numerical question context.
  NumericQuestionContext({
    required super.question,
    required this.evaluatedAnswer,
    this.explanation,
    String? parsedText,
  }) : super(
         parsedText: parsedText ?? question.text,
         evaluationContext: EvaluationContext(),
       );

  /// Returns the expected answer using French decimal notation.
  String get formattedAnswer => decimalText(evaluatedAnswer);

  /// Accepts numerical results only, without evaluating the student's input.
  static num? parseAnswer(String answer) {
    String text = answer.trim().replaceAll('−', '-');
    if (!_number.hasMatch(text)) {
      return null;
    }
    num? value = num.tryParse(text.replaceAll(_separators, '').replaceAll(',', '.'));
    return value != null && value.isFinite ? value : null;
  }

  @override
  FutureOr<bool> verify(String userAnswer) => parseAnswer(userAnswer) == evaluatedAnswer;
}

/// Formats a terminating decimal without unnecessary trailing zeroes.
String decimalText(num value) => value == value.truncate() ? value.truncate().toString() : value.toString().replaceAll('.', ',');

/// Draws each skill once per round and avoids repeating questions across rounds.
List<Q> generatePracticeSeries<T, Q extends Question>({
  required Random random,
  required int count,
  required Iterable<T> skills,
  required Q Function(T skill, int index) generate,
}) {
  List<T> round = skills.toList();
  if (round.isEmpty) {
    throw ArgumentError.value(skills, 'skills', 'Select at least one skill.');
  }
  Set<String> seen = {};
  List<Q> questions = [];
  for (int i = 0; i < count; i++) {
    if (i % round.length == 0) {
      round.shuffle(random);
    }
    T skill = round[i % round.length];
    Q question = generate(skill, i);
    // Keep generation bounded even if a small pool is exhausted.
    for (int attempt = 0; attempt < 30 && seen.contains(question.text); attempt++) {
      question = generate(skill, i);
    }
    seen.add(question.text);
    questions.add(question);
  }
  return questions;
}
