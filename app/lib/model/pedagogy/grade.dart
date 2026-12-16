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
    http.Response response = await http.get(Uri.parse('$kApiUrl/index.json'));
    if (response.statusCode != 200) {
      return [];
    }
    List gradesUrls = jsonDecode(utf8.decode(response.bodyBytes));
    List<Grade> grades = [];
    for (String gradeUrl in gradesUrls) {
      response = await http.get(Uri.parse('$kApiUrl$gradeUrl/index.json'));
      if (response.statusCode != 200) {
        continue;
      }
      grades.add(Grade.fromJson(jsonDecode(utf8.decode(response.bodyBytes))));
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
      await changeGrade(grade);
    }
  }

  /// Changes the current grade.
  Future<void> changeGrade(Grade grade) async {
    // Refresh the chapter list too, even when the previous selection was
    // saved before new chapters were published.
    http.Response response = await http.get(Uri.parse('$kApiUrl/${grade.id}/bundle.json'));
    if (response.statusCode != 200) {
      throw HttpException('Impossible de télécharger les questions (${response.statusCode}).');
    }
    GradeBundle bundle = GradeBundle.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    if (grade.id != bundle.grade.id) {
      throw const FormatException('Classe inattendue.');
    }
    File gradeFile = await Grade._getGradeFile();
    File chapterListFile = await Chapter.getChapterListFile();
    await ref.read(questionDatabaseProvider).updateQuestions(bundle.questions);
    gradeFile.writeAsStringSync(jsonEncode(bundle.grade));
    chapterListFile.writeAsStringSync(jsonEncode(bundle.chapters));
    state = AsyncData(bundle.grade);
    await ref.read(statsProvider.notifier).onQuestionsSynchronized();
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
    required this._chapters,
  });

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

/// A complete download. Check the chapter and question lists before replacing
/// the offline data, and keep the original URLs in the saved metadata.
class GradeBundle {
  /// The updated grade metadata.
  final Grade grade;

  /// The chapters in the order used in the course.
  final List<Chapter> chapters;

  /// The questions supported by this version of the application.
  final List<ChapterQuestion> questions;

  /// Creates a new grade bundle instance.
  const GradeBundle._(this.grade, this.chapters, this.questions);

  /// Reads a grade bundle and checks its contents against the chapter and question URLs.
  factory GradeBundle.fromJson(Map<String, dynamic> json) {
    Grade grade = Grade.fromJson(json);
    List<Chapter> chapters = [];
    List<ChapterQuestion> questions = [];
    List content = json['content'];
    if (content.isEmpty || content.length != grade.chapterCount) {
      throw const FormatException('Liste de chapitres incomplète.');
    }
    for (Map<String, dynamic> data in content) {
      Chapter chapter = Chapter.fromJson(grade, data);
      List items = data['content'];
      if (grade._chapters[chapters.length] != '/${grade.id}/${chapter.id}' || items.isEmpty || items.length != chapter.questionCount) {
        throw FormatException('Chapitre incomplet ou inattendu (${chapter.id}).');
      }
      chapters.add(chapter);
      for (Map<String, dynamic> item in items) {
        ChapterQuestion? question = ChapterQuestion.fromJson(chapter, item);
        if (question != null) {
          questions.add(question);
        }
      }
    }
    return GradeBundle._(grade, chapters, questions);
  }
}
