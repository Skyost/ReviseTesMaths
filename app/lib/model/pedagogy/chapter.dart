import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:revise_tes_maths/model/pedagogy/grade.dart';

/// The chapters provider.
final chapterListProvider = AsyncNotifierProvider<ChapterListNotifier, List<Chapter>>(ChapterListNotifier.new);

/// The chapters notifier.
class ChapterListNotifier extends AsyncNotifier<List<Chapter>> {
  @override
  FutureOr<List<Chapter>> build() async {
    Grade? grade = ref.watch(currentGradeProvider).value;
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
    required this._questions,
  });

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

  /// Returns the number of questions in this chapter.
  int get questionCount => _questions.length;

  /// Returns the chapter list file.
  static Future<File> getChapterListFile() async {
    Directory directory = await Grade.getGradeDataFolder();
    return File(path.join(directory.path, 'chapters.json'));
  }
}
