import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';

/// The chapters provider.
final chapterListProvider = AsyncNotifierProvider.autoDispose<ChapterListNotifier, List<Chapter>>(ChapterListNotifier.new);

/// The chapters notifier.
class ChapterListNotifier extends AsyncNotifier<List<Chapter>> {
  @override
  FutureOr<List<Chapter>> build() async {
    Grade? grade = await ref.watch(currentGradeProvider.future);
    if (grade == null) {
      return [];
    }
    File chapterListFile = await Chapter.getChapterListFile();
    if (!chapterListFile.existsSync()) {
      return [];
    }
    List jsonChapters = jsonDecode(chapterListFile.readAsStringSync());
    return [
      for (Map<String, dynamic> jsonChapter in jsonChapters) Chapter.fromJson(grade, jsonChapter),
    ];
  }
}

/// Represents a chapter.
class Chapter {
  /// The grade id.
  final String gradeId;

  /// The unique identifier of the chapter.
  final String id;

  /// The name of the chapter.
  final String name;

  /// The icon of the chapter.
  final int iconCodePoint;

  /// The questions of the chapter.
  final List<String> _questions;

  /// Creates a new chapter instance.
  const Chapter({
    required this.gradeId,
    required this.id,
    required this.name,
    required this.iconCodePoint,
    required List<String> questions,
  }) : _questions = questions;

  /// Creates a new grade instance.
  Chapter.fromJson(Grade grade, Map<String, dynamic> json)
    : this(
        gradeId: grade.id,
        id: json['id'],
        name: json['name'],
        iconCodePoint: json['icon'],
        questions: json['questions'].cast<String>(),
      );

  /// Converts the grade to a JSON map.
  Map<String, dynamic> toJson() => {
    'gradeId': gradeId,
    'id': id,
    'name': name,
    'icon': iconCodePoint,
    'questions': _questions,
  };

  @override
  int get hashCode => Object.hash(gradeId, id, name, iconCodePoint, _questions);

  @override
  bool operator ==(Object other) {
    if (other is! Chapter) {
      return super == other;
    }
    return identical(this, other) || (gradeId == other.gradeId && id == other.id && name == other.name && iconCodePoint == other.iconCodePoint && listEquals(_questions, other._questions));
  }

  /// Queries the questions of the chapter.
  Future<List<ChapterQuestion>> queryQuestions() async {
    List<ChapterQuestion> questions = [];
    for (String questionUrl in _questions) {
      http.Response response = await http.get(Uri.parse(kApiUrl + questionUrl));
      if (response.statusCode != 200) {
        continue;
      }
      ChapterQuestion? question = ChapterQuestion.fromJson(this, jsonDecode(response.body));
      if (question != null) {
        questions.add(question);
      }
    }
    return questions;
  }

  /// Returns the chapter list file.
  static Future<File> getChapterListFile() async {
    Directory directory = await Grade.getGradeDataFolder();
    return File(path.join(directory.path, 'chapters.json'));
  }
}
