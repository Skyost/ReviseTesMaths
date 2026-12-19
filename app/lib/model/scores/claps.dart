part of 'score.dart';

/// The clap score provider.
final clapScoreProvider = AsyncNotifierProvider<ClapScore, ClapScoreData>(ClapScore.new);

/// A score incremented every time the user answers a question correctly.
class ClapScore extends Score<ClapScoreData> {
  /// The emoji.
  static const String emoji = '👏';

  /// The preferences key.
  static const String key = 'scores.claps';

  @override
  FutureOr<ClapScoreData> build() async {
    final Grade? grade = ref.watch(currentGradeProvider).value;
    if (grade == null) {
      return const ClapScoreData(value: -1);
    }
    final Map<String, dynamic> data = await _readData();
    return ClapScoreData(
      value: data[Score.valueKey] as int? ?? 0,
      gradeId: grade.id,
    );
  }

  @override
  Future<void> onQuestionsFinished(int goodAnswersCount) async {
    final ClapScoreData data = await future;
    if (data.gradeId == null) {
      return;
    }
    final int value = data.value + goodAnswersCount;
    await _save(ClapScoreData(value: value, gradeId: data.gradeId), {Score.valueKey: value});
  }

  @override
  String get _key => key;
}

/// Allows to know the current [gradeId] for claps.
class ClapScoreData extends ScoreData {
  /// The grade identifier of the score.
  final String? gradeId;

  /// Creates a new clap score data instance.
  const ClapScoreData({
    this.gradeId,
    required super.value,
  });

  @override
  String get emoji => ClapScore.emoji;

  @override
  List<Object?> get props => [value, gradeId];
}
