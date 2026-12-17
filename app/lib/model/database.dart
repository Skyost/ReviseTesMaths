import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/custom_questions/database.dart';
import 'package:revise_tes_maths/model/memorization_level/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/utils/database.dart';

part 'database.g.dart';

/// The local database of the app. Each feature reads and writes its own tables through an accessor.
@DriftDatabase(
  tables: [GradeTable, ChapterTable, QuestionTable, MemorizationLevelTable, CustomDeckTable, CustomQuestionTable],
  daos: [QuestionDao, MemorizationLevelDao, CustomQuestionDao],
)
class AppDatabase extends _$AppDatabase {
  /// The database file name.
  static const String _kDbFileName = 'revise_tes_maths';

  /// Creates a new database instance.
  AppDatabase({QueryExecutor? executor}) : super(executor ?? openDatabase(_kDbFileName));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(gradeTable);
      }
    },
  );
}

/// The database provider.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  AppDatabase database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
