import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/model/stats.dart';

/// The grades provider.
final gradeListProvider = AsyncNotifierProvider.autoDispose<GradeListNotifier, List<Grade>>(GradeListNotifier.new);

/// The grades notifier.
class GradeListNotifier extends AsyncNotifier<List<Grade>> {
  @override
  FutureOr<List<Grade>> build() => _getGrades();

  /// Refreshes the grades.
  Future<void> refreshGrades() async {
    List<Grade> grades = await _getGrades();
    state = AsyncData(grades);
  }

  /// Queries the grades.
  Future<List<Grade>> _getGrades() async {
    http.Response response = await http.get(Uri.parse(kApiUrl));
    if (response.statusCode != 200) {
      return [];
    }
    List gradesUrls = jsonDecode(response.body);
    List<Grade> grades = [];
    for (String gradeUrl in gradesUrls) {
      response = await http.get(Uri.parse(kApiUrl + gradeUrl));
      if (response.statusCode != 200) {
        continue;
      }
      grades.add(Grade.fromJson(jsonDecode(response.body)));
    }
    return grades;
  }
}

/// The current grade provider.
final currentGradeProvider = AsyncNotifierProvider<CurrentGradeNotifier, Grade?>(CurrentGradeNotifier.new);

/// The current grade notifier.
class CurrentGradeNotifier extends AsyncNotifier<Grade?> {
  @override
  FutureOr<Grade?> build() async {
    File gradeFile = await Grade._getGradeFile();
    if (!gradeFile.existsSync()) {
      return null;
    }
    Map<String, dynamic> jsonGrade = jsonDecode(gradeFile.readAsStringSync());
    return Grade.fromJson(jsonGrade);
  }

  /// Refreshes the current grade.
  Future<void> refreshGrade() async {
    Grade? grade = await future;
    if (grade != null) {
      changeGrade(grade);
    }
  }

  /// Changes the current grade.
  Future<void> changeGrade(Grade grade) async {
    List<Chapter> chapters = await grade.queryChapters();
    File gradeFile = await Grade._getGradeFile();
    gradeFile.writeAsStringSync(jsonEncode(grade.toJson()));
    File chapterListFile = await Chapter.getChapterListFile();
    chapterListFile.writeAsStringSync(jsonEncode(chapters));

    List<ChapterQuestion> questions = [];
    for (Chapter chapter in chapters) {
      questions.addAll(await chapter.queryQuestions());
    }
    await ref.read(questionDatabaseProvider).updateQuestions(questions);
    await ref.read(statsProvider.notifier).onQuestionsSynchronized();
    state = AsyncData(grade);
  }
}

/// Represents a school grade.
class Grade {
  /// The grade id.
  final String id;

  /// The grade name.
  final String name;

  /// The grade short name.
  final String short;

  /// The chapters URL.
  final List<String> _chapters;

  /// Creates a new grade instance.
  const Grade({
    required this.id,
    required this.name,
    required this.short,
    required List<String> chapters,
  }) : _chapters = chapters;

  /// Creates a new grade instance.
  Grade.fromJson(Map<String, dynamic> json)
    : this(
        id: json['id'],
        name: json['name'],
        short: json['short'],
        chapters: json['chapters'].cast<String>(),
      );

  /// Converts the grade to a JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'short': short,
    'chapters': _chapters,
  };

  @override
  int get hashCode => Object.hash(id, name, short, _chapters);

  @override
  bool operator ==(Object other) {
    if (other is! Grade) {
      return super == other;
    }
    return identical(this, other) || (id == other.id && name == other.name && short == other.short && listEquals(_chapters, other._chapters));
  }

  /// Returns the number of chapters.
  int get chapterCount => _chapters.length;

  /// Queries the chapters of the grade.
  Future<List<Chapter>> queryChapters() async {
    List<Chapter> chapters = [];
    for (String chapterUrl in _chapters) {
      http.Response response = await http.get(Uri.parse(kApiUrl + chapterUrl));
      if (response.statusCode != 200) {
        continue;
      }
      chapters.add(Chapter.fromJson(this, jsonDecode(response.body)));
    }
    return chapters;
  }

  /// Returns the link to the grade on mes-cours-de-maths.fr.
  Uri get mesCoursDeMathsLink => Uri.https('mes-cours-de-maths.fr', '/cours/$id/');

  /// Returns the grade data folder.
  static Future<Directory> getGradeDataFolder({bool create = true}) async {
    Directory directory = await getApplicationSupportDirectory();
    directory = Directory(path.join(directory.path, 'grade'));
    if (create && !directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    return directory;
  }

  /// Returns the grade file.
  static Future<File> _getGradeFile() async {
    Directory directory = await getGradeDataFolder();
    return File(path.join(directory.path, 'grade.json'));
  }
}
