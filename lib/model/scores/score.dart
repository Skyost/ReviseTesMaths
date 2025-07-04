import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/utils/utils.dart';

part 'claps.dart';
part 'flames.dart';

/// A score, that allows to measure the progress of the user.
sealed class Score<T extends ScoreData> extends AsyncNotifier<T> {
  /// Builds the score according to the [goodAnswersCount].
  void onQuestionsFinished(int goodAnswersCount);

  /// Returns the name of the score.
  String get _name;

  /// Returns the score data folder.
  static Future<Directory> _getScoreDataFolder({bool create = true}) async {
    Directory directory = await getApplicationSupportDirectory();
    directory = Directory(path.join(directory.path, 'scores'));
    if (create && !directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    return directory;
  }

  /// Returns the score file.
  Future<File> _getScoreFile() async {
    Directory directory = await _getScoreDataFolder();
    return File(path.join(directory.path, '$_name.json'));
  }

  /// Returns the score data.
  Future<Map<String, dynamic>> _readData() async {
    File file = await _getScoreFile();
    if (!file.existsSync()) {
      return {};
    }
    return jsonDecode(file.readAsStringSync());
  }

  /// Saves the score data.
  Future<void> _writeData(Map<String, dynamic> data) async {
    File file = await _getScoreFile();
    file.writeAsStringSync(jsonEncode(data));
  }
}

/// Represents the score data, with the value and the emoji.
class ScoreData {
  /// The value of the score.
  final int value;

  /// The emoji of the score.
  final String emoji;

  /// Creates a new score data instance.
  const ScoreData({
    required this.value,
    required this.emoji,
  });

  /// Adds the given value [other] to the current [value].
  ScoreData operator +(int other) => ScoreData(
    value: value + other,
    emoji: emoji,
  );

  /// Returns a copy of this instance.
  ScoreData copyWith({
    int? value,
    String? emoji,
  }) => ScoreData(
    value: value ?? this.value,
    emoji: emoji ?? this.emoji,
  );

  @override
  bool operator ==(Object other) {
    if (other is! ScoreData) {
      return super == other;
    }
    return identical(this, other) || (value == other.value && emoji == other.emoji);
  }

  @override
  int get hashCode => Object.hash(value, emoji);

  @override
  String toString() => '$value $emoji';
}
