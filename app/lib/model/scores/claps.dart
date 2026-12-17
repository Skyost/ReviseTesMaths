part of 'score.dart';

/// The clap score provider.
final clapScoreProvider = AsyncNotifierProvider<ClapScore, ClapScoreData>(ClapScore.new);

/// A score incremented every time the user answers a question correctly.
class ClapScore extends Score<ClapScoreData> {
  /// The emoji.
  static const String emoji = '👏';

  /// The value JSON key.
  static const String _valueKey = 'value';

  @override
  FutureOr<ClapScoreData> build() async {
    Grade? grade = ref.watch(currentGradeProvider).value;
    if (grade == null) {
      return const ClapScoreData(value: -1);
    }
    Map<String, dynamic> data = await _readData();
    return ClapScoreData(
      value: data[_valueKey] ?? 0,
      gradeId: grade.id,
    );
  }

  @override
  Future<void> onQuestionsFinished(int goodAnswersCount) async {
    ClapScoreData data = await future;
    if (data.gradeId == null) {
      return;
    }
    int value = data.value + goodAnswersCount;
    await _save(ClapScoreData(value: value, gradeId: data.gradeId), {_valueKey: value});
  }

  @override
  String get _name => 'claps';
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
