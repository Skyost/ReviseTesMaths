part of 'score.dart';

/// The flame score provider.
final flameScoreProvider = AsyncNotifierProvider<FlameScore, FlameScoreData>(FlameScore.new);

/// A score incremented every consecutive day the user finishes a series.
/// Reset when a day is missed.
class FlameScore extends Score<FlameScoreData> {
  /// The emoji.
  static const String emoji = '🔥';

  /// The preferences key.
  static const String key = 'scores.flames';

  /// The last date JSON key.
  static const String lastDateKey = 'lastDate';

  @override
  FutureOr<FlameScoreData> build() async {
    final DateTime now = DateTime.now();
    final DateTime today = now.withoutTime();
    // The streak is broken at midnight if the student has not revised the day before.
    final Timer midnight = Timer(today.tomorrow().difference(now), ref.invalidateSelf);
    ref.onDispose(midnight.cancel);

    final Map<String, dynamic> data = await _readData();
    final lastDateMillis = data[lastDateKey] as int?;
    final DateTime? lastDate = lastDateMillis == null ? null : DateTime.fromMillisecondsSinceEpoch(lastDateMillis);
    final bool kept = lastDate != null && !lastDate.isBefore(today.yesterday());
    return FlameScoreData(
      lastDate: lastDate,
      value: kept ? data[Score.valueKey] as int? ?? 0 : 0,
    );
  }

  @override
  Future<void> onQuestionsFinished(int goodAnswersCount) async {
    final FlameScoreData data = await future;
    final DateTime today = DateTime.now().withoutTime();
    if (data.lastDate == today) {
      return;
    }
    final int value = data.value + 1;
    await _save(
      FlameScoreData(value: value, lastDate: today),
      {
        Score.valueKey: value,
        lastDateKey: today.millisecondsSinceEpoch,
      },
    );
  }

  @override
  String get _key => key;
}

/// Allows to know the [lastDate] for flames.
class FlameScoreData extends ScoreData {
  /// The last revision day.
  final DateTime? lastDate;

  /// Creates a new flame score data instance.
  const FlameScoreData({
    this.lastDate,
    required super.value,
  });

  @override
  String get emoji => FlameScore.emoji;

  @override
  List<Object?> get props => [value, lastDate];
}
