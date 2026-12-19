import 'dart:math';

/// Draws each skill once per round and avoids repeating questions across rounds.
/// Two questions are considered identical when they have the same [text].
List<Q> generatePracticeSeries<T, Q>({
  required Random random,
  required int count,
  required Iterable<T> skills,
  required Q Function(T skill, int index) generate,
  required String Function(Q question) text,
}) {
  final List<T> round = skills.toList();
  if (round.isEmpty) {
    throw ArgumentError.value(skills, 'skills', 'Select at least one skill.');
  }
  final Set<String> seen = {};
  final List<Q> questions = [];
  for (int i = 0; i < count; i++) {
    if (i % round.length == 0) {
      round.shuffle(random);
    }
    final T skill = round[i % round.length];
    Q question = generate(skill, i);
    // Keep generation bounded even if a small pool is exhausted.
    for (int attempt = 0; attempt < 30 && seen.contains(text(question)); attempt++) {
      question = generate(skill, i);
    }
    seen.add(text(question));
    questions.add(question);
  }
  return questions;
}
