import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/custom_questions/database.dart';
import 'package:revise_tes_maths/model/legacy_storage.dart';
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

  /// The files used before the databases were unified.
  final LegacyStorage? _legacyStorage;

  /// Creates a new database instance.
  AppDatabase({QueryExecutor? executor, this._legacyStorage}) : super(executor ?? openDatabase(_kDbFileName));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      if ((details.versionBefore ?? 0) < 3) {
        await _legacyStorage?.importDatabases(this);
      }
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(gradeTable);
      }
    },
  );
}

/// The database provider.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  AppDatabase database = AppDatabase(legacyStorage: ref.watch(legacyStorageProvider));
  ref.onDispose(database.close);
  return database;
});
