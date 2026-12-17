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
import 'package:revise_tes_maths/model/pedagogy/questions/fluency.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/model/stats.dart';
import 'package:revise_tes_maths/utils/utils.dart';

/// Downloads a document from the questions API. Bound the wait when the
/// connection is lost during the initial grade selection or a refresh.
Future<T> _download<T>(String endpoint) async {
  http.Response response = await http.get(Uri.parse('$kApiUrl$endpoint')).timeout(const Duration(seconds: 20));
  if (response.statusCode != 200) {
    throw HttpException('Impossible de télécharger les données (${response.statusCode}).');
  }
  Object? data = jsonDecode(utf8.decode(response.bodyBytes));
  if (data is! T) {
    throw const FormatException('Données inattendues.');
  }
  return data;
}

/// The grades provider.
final gradeListProvider = AsyncNotifierProvider.autoDispose<GradeListNotifier, List<Grade>>(GradeListNotifier.new);

/// The grades notifier.
class GradeListNotifier extends AsyncNotifier<List<Grade>> {
  @override
  FutureOr<List<Grade>> build() => _getGrades();

  /// Refreshes the list and lets the picker offer a retry on failure.
  Future<void> refreshGrades() async {
    state = const AsyncLoading();
    AsyncValue<List<Grade>> result = await AsyncValue.guard(_getGrades);
    if (ref.mounted) {
      state = result;
    }
  }

  /// Fetches the grade summaries in parallel, keeping the course order.
  Future<List<Grade>> _getGrades() async {
    List urls = await _download<List>('/index.json');
    return Future.wait([
      for (String url in urls) _download<Map<String, dynamic>>('$url/index.json').then(Grade.fromJson),
    ]);
  }
}

/// The current grade provider.
final currentGradeProvider = AsyncNotifierProvider<CurrentGradeNotifier, Grade?>(CurrentGradeNotifier.new);

/// The current grade notifier.
class CurrentGradeNotifier extends AsyncNotifier<Grade?> {
  /// Identifies the latest request so a slow refresh cannot undo a grade change.
  int _request = 0;

  @override
  FutureOr<Grade?> build() async {
    File gradeFile = await Grade._getGradeFile();
    if (!gradeFile.existsSync()) {
      return null;
    }
    Map<String, dynamic> jsonGrade = jsonDecode(gradeFile.readAsStringSync());
    return Grade.fromJson(jsonGrade);
  }

  /// Refreshes the current grade without clearing the locally saved questions.
  Future<bool> refreshGrade() async {
    Grade? grade = await future;
    return grade != null && await changeGrade(grade);
  }

  /// Downloads and validates a complete grade, with the fluency exercises,
  /// before replacing the local copy.
  /// Returns false if the user needs to retry or has since picked another grade.
  Future<bool> changeGrade(Grade grade) async {
    int request = ++_request;
    try {
      // The local list may predate the publication of some chapters.
      var (bundle, fluency) = await (GradeBundle.download(grade.id), GradeBundle.download(kFluencyGradeId)).wait;
      File gradeFile = await Grade._getGradeFile();
      if (!ref.mounted || request != _request) {
        return false;
      }
      await ref
          .read(questionDatabaseProvider)
          .replaceContent(
            chapters: [...bundle.chapters, ...fluency.chapters],
            questions: [...bundle.questions, ...fluency.questions],
          );
      gradeFile.writeAsStringSync(jsonEncode(bundle.grade));
      state = AsyncData(bundle.grade);
      await ref.read(statsProvider.notifier).onQuestionsSynchronized();
      return true;
    } catch (error, stackTrace) {
      printException(error, stackTrace);
      return false;
    }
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

  /// Downloads a grade bundle.
  static Future<GradeBundle> download(String gradeId) async {
    GradeBundle bundle = GradeBundle.fromJson(await _download<Map<String, dynamic>>('/$gradeId/bundle.json'));
    if (bundle.grade.id != gradeId) {
      throw const FormatException('Classe inattendue.');
    }
    return bundle;
  }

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
      Chapter chapter = Chapter.fromJson(grade.id, data);
      List items = data['content'];
      if (grade._chapters[chapters.length] != '/${grade.id}/${chapter.id}' || items.isEmpty || items.length != chapter.questionCount) {
        throw FormatException('Chapitre incomplet ou inattendu (${chapter.id}).');
      }
      chapters.add(chapter);
      for (Map<String, dynamic> item in items) {
        ChapterQuestion? question = ChapterQuestion.fromJson(chapter.id, item);
        if (question != null) {
          questions.add(question);
        }
      }
    }
    return GradeBundle._(grade, chapters, questions);
  }
}
