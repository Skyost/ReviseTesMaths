import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Only the installed app has legacy files. Tests and screenshots use isolated stores.
final legacyStorageProvider = Provider<LegacyStorage?>((ref) => null);

/// Imports the files used before the app switched to a single database.
/// The original files are kept intact.
class LegacyStorage {
  /// The application support directory.
  final Future<Directory> Function() _directory;

  /// Creates a new legacy storage instance.
  const LegacyStorage(this._directory);

  /// Copies the scores and statistics without overwriting more recent values.
  Future<void> importPreferences(SharedPreferencesWithCache preferences) async {
    const key = 'legacyPreferencesImported';
    if (preferences.getBool(key) == true) {
      return;
    }
    Directory directory = await _directory();
    const files = {'stats': 'stats.json', 'scores.claps': 'scores/claps.json', 'scores.flames': 'scores/flames.json'};
    for (final entry in files.entries) {
      if (preferences.containsKey(entry.key)) {
        continue;
      }
      try {
        File file = File(path.join(directory.path, entry.value));
        if (await file.exists()) {
          String contents = await file.readAsString();
          if (jsonDecode(contents) is Map<String, dynamic>) {
            await preferences.setString(entry.key, contents);
          }
        }
      } catch (error, stackTrace) {
        printException(error, stackTrace);
      }
    }
    await preferences.setBool(key, true);
  }

  /// Each source has its own transaction so a broken cache cannot prevent
  /// recovery of the student's questions or revision dates.
  Future<void> importDatabases(AppDatabase database) async {
    Directory directory = await _directory();
    Future<void> importDatabase(String name, Future<void> Function() copy) async {
      String filename = kDebugMode ? '${name}_debug.sqlite' : '$name.sqlite';
      File file = File(path.join(directory.path, 'databases', filename));
      try {
        if (!await file.exists()) {
          return;
        }
        await database.customStatement('ATTACH DATABASE ? AS legacy', [file.path]);
        try {
          await database.transaction(copy);
        } finally {
          await database.customStatement('DETACH DATABASE legacy');
        }
      } catch (error, stackTrace) {
        printException(error, stackTrace);
      }
    }

    await importDatabase('custom_questions', () async {
      // Decks may have been created in both databases with the same id.
      final row = await database.customSelect('SELECT COALESCE(MAX(id), 0) AS last_id FROM custom_deck_table').getSingle();
      int offset = row.read<int>('last_id');
      await database.customStatement(
        'INSERT INTO custom_deck_table (id, name, created_at) SELECT id + ?, name, created_at FROM legacy.custom_deck_table',
        [offset],
      );
      await database.customStatement(
        'INSERT INTO custom_question_table (deck_id, data, created_at) SELECT deck_id + ?, data, created_at FROM legacy.custom_question_table ORDER BY id',
        [offset],
      );
    });
    await importDatabase(
      'memorization',
      () => database.customStatement(
        'INSERT OR IGNORE INTO memorization_level_table (grade_id, chapter_id, new_revision_due_date) '
        'SELECT grade_id, chapter_id, new_revision_due_date FROM legacy.memorization_level_table',
      ),
    );
    if (await (database.select(database.chapterTable)..limit(1)).getSingleOrNull() == null) {
      await importDatabase('questions', () => _importQuestions(database, directory));
    }
  }

  /// The first offline format kept chapters in JSON and stored each prompt
  /// separately from the answer. Later versions used the current two tables.
  Future<void> _importQuestions(AppDatabase database, Directory directory) async {
    File gradeFile = File(path.join(directory.path, 'grade', 'grade.json'));
    if (!await gradeFile.exists()) {
      return;
    }
    Grade grade = Grade.fromJson(jsonDecode(await gradeFile.readAsString()));
    final chapterTable = await database.customSelect("SELECT name FROM legacy.sqlite_master WHERE type = 'table' AND name = 'chapter_table'").getSingleOrNull();
    if (chapterTable != null) {
      await database.customStatement('INSERT INTO chapter_table SELECT * FROM legacy.chapter_table');
      await database.customStatement('INSERT INTO question_table SELECT * FROM legacy.question_table');
      if (await database.questionDao.importGrade(grade) == null) {
        throw const FormatException('Les chapitres ne correspondent pas à la classe enregistrée.');
      }
      return;
    }

    File chaptersFile = File(path.join(directory.path, 'grade', 'chapters.json'));
    List chapters = jsonDecode(await chaptersFile.readAsString());
    List<ChapterQuestion> questions = [];
    // Old scripts and positional placeholders need a fresh synchronization.
    final rows = await database.customSelect("SELECT * FROM legacy.question_table WHERE verify_script IS NULL AND question_text NOT LIKE '%{{%' AND data NOT LIKE '%{{%'").get();
    for (final row in rows) {
      Map<String, dynamic> data = jsonDecode(row.read<String>('data'));
      ChapterQuestion? question = ChapterQuestion.fromJson(row.read<String>('chapter_id'), {
        ...data,
        'type': row.read<String>('type'),
        'category': row.read<String>('category'),
        'text': row.read<String>('question_text'),
      });
      if (question != null) {
        questions.add(question);
      }
    }
    if (questions.isNotEmpty && chapters.isNotEmpty) {
      await database.questionDao.replaceContent(
        grade: grade,
        chapters: [for (final chapter in chapters) Chapter.fromJson(grade.id, chapter)],
        questions: questions,
      );
    }
  }
}
