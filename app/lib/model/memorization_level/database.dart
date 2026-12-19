import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';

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

/// Reads and saves when each chapter should be revised.
@DriftAccessor(tables: [MemorizationLevelTable])
class MemorizationLevelDao extends DatabaseAccessor<AppDatabase> with _$MemorizationLevelDaoMixin {
  /// Creates a new memorization level accessor instance.
  MemorizationLevelDao(super.attachedDatabase);

  /// Watches all memorization levels.
  Stream<List<MemorizationLevel>> watchMemorizationLevels(String gradeId) => _queryMemorizationLevels(gradeId).watch();

  /// Lists all memorization levels.
  Future<List<MemorizationLevel>> listMemorizationLevels(String gradeId) => _queryMemorizationLevels(gradeId).get();

  /// Queries all memorization levels.
  Selectable<MemorizationLevel> _queryMemorizationLevels(String gradeId) {
    final SimpleSelectStatement<$MemorizationLevelTableTable, DriftMemorizationLevel> query = select(memorizationLevelTable)..where((memorizationLevel) => memorizationLevel.gradeId.equals(gradeId));
    return query.map((memorizationLevel) => memorizationLevel.asMemorizationLevel);
  }

  /// Replaces all the dates of a series at once, so reminders are rescheduled only once.
  Future<void> updateMemorizationLevels(List<MemorizationLevel> levels) => batch((batch) {
    batch.insertAll(
      memorizationLevelTable,
      [for (final MemorizationLevel level in levels) level.asDriftMemorizationLevel],
      mode: InsertMode.insertOrReplace,
    );
  });
}

/// The memorization level accessor provider.
final memorizationLevelDaoProvider = Provider<MemorizationLevelDao>((ref) => ref.watch(appDatabaseProvider).memorizationLevelDao);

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
