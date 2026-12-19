import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/preferences.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'claps.dart';
part 'flames.dart';

/// A score, that allows to measure the progress of the user.
sealed class Score<T extends ScoreData> extends AsyncNotifier<T> {
  /// Updates the score at the end of a series with [goodAnswersCount] correct answers.
  Future<void> onQuestionsFinished(int goodAnswersCount);

  /// The JSON key of the value, shared by all scores.
  static const String valueKey = 'value';

  /// The preferences key of the score.
  String get _key;

  /// Returns the score data.
  Future<Map<String, dynamic>> _readData() async {
    final SharedPreferencesWithCache preferences = await ref.watch(sharedPreferencesProvider.future);
    return preferences.getJson(_key) ?? {};
  }

  /// Updates the state, then saves the score data.
  Future<void> _save(T score, Map<String, dynamic> data) async {
    state = AsyncData(score);
    final SharedPreferencesWithCache preferences = await ref.read(sharedPreferencesProvider.future);
    await preferences.setJson(_key, data);
  }
}

/// Represents the score data, with the value and the emoji.
sealed class ScoreData extends Equatable {
  /// The value of the score.
  final int value;

  /// Creates a new score data instance.
  const ScoreData({
    required this.value,
  });

  /// The emoji of the score.
  String get emoji;

  @override
  List<Object?> get props => [value];

  @override
  String toString() => '$value $emoji';
}
