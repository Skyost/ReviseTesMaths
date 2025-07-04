part of 'score.dart';

/// The flame score provider.
final flameScoreProvider = AsyncNotifierProvider<FlameScore, FlameScoreData>(FlameScore.new);

/// A score incremented every consecutive day the user answers some questions.
/// Reset if not answered in 24 hours.
class FlameScore extends Score<FlameScoreData> {
  /// The emoji.
  static const String kEmoji = '🔥';

  /// The value JSON key.
  static const String _kValueKey = 'value';

  /// The last date JSON key.
  static const String _kLastDateKey = 'lastDate';

  @override
  FutureOr<FlameScoreData> build() async {
    Map<String, dynamic> data = await _readData();
    int? lastDateMillis = data[_kLastDateKey];
    DateTime? lastDate = lastDateMillis == null ? null : DateTime.fromMillisecondsSinceEpoch(lastDateMillis);
    int value = 0;
    if (DateTime.now().withoutTime().difference(lastDate ?? DateTime.now()).inDays <= 1 && data.containsKey(_kValueKey)) {
      value = data[_kValueKey];
    }
    return FlameScoreData(
      lastDate: lastDate,
      value: value,
    );
  }

  @override
  Future<void> onQuestionsFinished(int goodAnswersCount) async {
    FlameScoreData data = await future;
    Future<void> incrementCount() async {
      FlameScoreData newData = data + 1;
      await _writeData({
        _kValueKey: newData.value,
        if (newData.lastDate != null) _kLastDateKey: newData.lastDate!.millisecondsSinceEpoch,
      });
      state = AsyncData(newData);
    }

    if (data.value == 0) {
      await incrementCount();
    } else {
      Map<String, dynamic> data = await _readData();
      int? lastDateMillis = data[_kLastDateKey];
      DateTime lastDate = DateTime.fromMillisecondsSinceEpoch(lastDateMillis ?? 0);
      if (lastDate == DateTime.now().yesterday().withoutTime()) {
        await incrementCount();
      }
    }
  }

  @override
  String get _name => 'flames';
}

/// Allows to know the [lastDate] for flames.
class FlameScoreData extends ScoreData {
  /// The last revision date of the score.
  final DateTime? lastDate;

  /// Creates a new clap score data instance.
  const FlameScoreData({
    this.lastDate,
    required super.value,
    super.emoji = FlameScore.kEmoji,
  });

  @override
  FlameScoreData operator +(int other) => copyWith(
    value: value + other,
    lastDate: DateTime.now().withoutTime(),
  );

  @override
  FlameScoreData copyWith({
    int? value,
    String? emoji,
    DateTime? lastDate,
  }) => FlameScoreData(
    value: value ?? this.value,
    emoji: emoji ?? this.emoji,
    lastDate: lastDate ?? this.lastDate,
  );

  @override
  bool operator ==(Object other) {
    if (other is! FlameScoreData) {
      return super == other;
    }
    return identical(this, other) || (value == other.value && emoji == other.emoji && lastDate == other.lastDate);
  }

  @override
  int get hashCode => Object.hash(value, emoji, lastDate);
}
