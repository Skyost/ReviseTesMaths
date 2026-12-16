import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/utils/database.dart';

part 'database.g.dart';

/// Allows to save a [MemorizationLevel].
@DataClassName('DriftMemorizationLevel')
class MemorizationLevelTable extends Table {
  /// Maps to [MemorizationLevel.gradeId].
  TextColumn get gradeId => text()();

  /// Maps to [MemorizationLevel.chapterId].
  TextColumn get chapterId => text()();

  /// Maps to [MemorizationLevel.newRevisionDueDate].
  DateTimeColumn get newRevisionDueDate => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {gradeId, chapterId};
}

@DriftDatabase(tables: [MemorizationLevelTable])
class MemorizationLevelDatabase extends _$MemorizationLevelDatabase {
  /// The database file name.
  static const String _kDbFileName = 'memorization';

  /// Creates a new Drift storage instance.
  MemorizationLevelDatabase({QueryExecutor? executor}) : super(executor ?? SqliteUtils.openConnection(_kDbFileName));

  @override
  int get schemaVersion => 1;

  /// Watches all memorization levels.
  Stream<List<MemorizationLevel>> watchMemorizationLevels(String gradeId) => _queryMemorizationLevels(gradeId).watch();

  /// Lists all memorization levels.
  Future<List<MemorizationLevel>> listMemorizationLevels(String gradeId) => _queryMemorizationLevels(gradeId).get();

  /// Queries all memorization levels.
  Selectable<MemorizationLevel> _queryMemorizationLevels(String gradeId) {
    SimpleSelectStatement<$MemorizationLevelTableTable, DriftMemorizationLevel> query = select(memorizationLevelTable)..where((memorizationLevel) => memorizationLevel.gradeId.equals(gradeId));
    return query.map((memorizationLevel) => memorizationLevel.asMemorizationLevel);
  }

  /// Updates the memorization level.
  Future<void> updateMemorizationLevel(MemorizationLevel level) async => await into(memorizationLevelTable).insert(
    level.asDriftMemorizationLevel,
    mode: InsertMode.insertOrReplace,
  );
}

/// The memorization level database provider.
final memorizationLevelDatabaseProvider = Provider<MemorizationLevelDatabase>((ref) {
  MemorizationLevelDatabase storage = MemorizationLevelDatabase();
  ref.onDispose(storage.close);
  return storage;
});

/// Contains some useful methods from the generated [DriftMemorizationLevel] class.
extension _ReviseTesMaths on DriftMemorizationLevel {
  /// Converts this instance to a [MemorizationLevel].
  MemorizationLevel get asMemorizationLevel => MemorizationLevel(
    gradeId: gradeId,
    chapterId: chapterId,
    newRevisionDueDate: newRevisionDueDate,
  );
}

/// Contains some useful methods to use [Question] with Drift.
extension _Drift on MemorizationLevel {
  /// Converts this instance to a Drift generated [DriftMemorizationLevel].
  DriftMemorizationLevel get asDriftMemorizationLevel => DriftMemorizationLevel(
    gradeId: gradeId,
    chapterId: chapterId,
    newRevisionDueDate: newRevisionDueDate,
  );
}
