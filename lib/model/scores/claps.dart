part of 'score.dart';

/// The clap score provider.
final clapScoreProvider = AsyncNotifierProvider<ClapScore, ClapScoreData>(ClapScore.new);

/// A score incremented every time the user answers a question correctly.
class ClapScore extends Score<ClapScoreData> {
  /// The emoji.
  static const String kEmoji = '👏';

  /// The value JSON key.
  static const String _kValueKey = 'value';

  @override
  FutureOr<ClapScoreData> build() async {
    Grade? grade = await ref.watch(currentGradeProvider.future);
    if (grade == null) {
      return ClapScoreData(
        value: -1,
      );
    }
    Map<String, dynamic> data = await _readData();
    int? value = data[_kValueKey];
    return ClapScoreData(
      value: value ?? 0,
      gradeId: grade.id,
    );
  }

  @override
  Future<void> onQuestionsFinished(int goodAnswersCount) async {
    ClapScoreData data = await future;
    if (data.gradeId == null) {
      return;
    }
    ClapScoreData newData = data + goodAnswersCount;
    await _writeData({_kValueKey: newData.value});
    state = AsyncData(newData);
  }

  @override
  String get _name => 'claps';
}

/// Allows to know the current [grade] for claps.
class ClapScoreData extends ScoreData {
  /// The grade identifier of the score.
  final String? gradeId;

  /// Creates a new clap score data instance.
  const ClapScoreData({
    this.gradeId,
    required super.value,
    super.emoji = ClapScore.kEmoji,
  });

  @override
  ClapScoreData operator +(int other) => copyWith(
    value: value + other,
  );

  @override
  ClapScoreData copyWith({
    int? value,
    String? emoji,
    String? gradeId,
  }) => ClapScoreData(
    value: value ?? this.value,
    emoji: emoji ?? this.emoji,
    gradeId: gradeId ?? this.gradeId,
  );

  @override
  bool operator ==(Object other) {
    if (other is! ClapScoreData) {
      return super == other;
    }
    return identical(this, other) || (value == other.value && emoji == other.emoji && gradeId == other.gradeId);
  }

  @override
  int get hashCode => Object.hash(value, emoji, gradeId);
}
