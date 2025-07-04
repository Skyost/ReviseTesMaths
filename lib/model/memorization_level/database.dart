import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/utils/database.dart';

part 'database.g.dart';

/// Allows to save a [MemorizationLevel].
@DataClassName('_DriftMemorizationLevel')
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
  MemorizationLevelDatabase() : super(SqliteUtils.openConnection(_kDbFileName));

  @override
  int get schemaVersion => 1;

  /// Lists all memorization levels.
  Future<List<MemorizationLevel>> listMemorizationLevels(String gradeId, {int? limit}) async {
    List<_DriftMemorizationLevel> list = await _listMemorizationLevels(gradeId, limit: limit);
    return [
      for (_DriftMemorizationLevel driftMemorizationLevel in list) driftMemorizationLevel.asMemorizationLevel,
    ];
  }

  /// List the Drift memorization levels.
  Future<List<_DriftMemorizationLevel>> _listMemorizationLevels(String gradeId, {int? limit}) async {
    SimpleSelectStatement<$MemorizationLevelTableTable, _DriftMemorizationLevel> query = select(memorizationLevelTable);
    query = query..where((memorizationLevel) => memorizationLevel.gradeId.equals(gradeId));
    if (limit != null) {
      query = query..limit(limit);
    }
    return await query.get();
  }

  /// Updates the memorization level.
  Future<void> _updateMemorizationLevel(MemorizationLevel level) async => await into(memorizationLevelTable).insert(
    level.asDriftMemorizationLevel,
    mode: InsertMode.insertOrReplace,
  );
}

/// The memorization level database provider.
final memorizationLevelDatabaseProvider = NotifierProvider.autoDispose<MemorizationLevelDatabaseNotifier, MemorizationLevelDatabase>(MemorizationLevelDatabaseNotifier.new);

/// The memorization level database notifier.
class MemorizationLevelDatabaseNotifier extends Notifier<MemorizationLevelDatabase> {
  @override
  MemorizationLevelDatabase build() {
    MemorizationLevelDatabase storage = MemorizationLevelDatabase();
    ref.onDispose(storage.close);
    ref.cacheFor(const Duration(seconds: 1));
    return storage;
  }

  /// Updates the memorization levels.
  Future<void> updateStoredMemorizationLevel(MemorizationLevel memorizationLevel) async {
    await state._updateMemorizationLevel(memorizationLevel);
    ref.invalidateSelf();
  }
}

/// Contains some useful methods from the generated [_DriftMemorizationLevel] class.
extension _ReviseTesMaths on _DriftMemorizationLevel {
  /// Converts this instance to a [MemorizationLevel].
  MemorizationLevel get asMemorizationLevel => MemorizationLevel(
    gradeId: gradeId,
    chapterId: chapterId,
    newRevisionDueDate: newRevisionDueDate,
  );
}

/// Contains some useful methods to use [Question] with Drift.
extension _Drift on MemorizationLevel {
  /// Converts this instance to a Drift generated [_DriftMemorizationLevel].
  _DriftMemorizationLevel get asDriftMemorizationLevel => _DriftMemorizationLevel(
    gradeId: gradeId,
    chapterId: chapterId,
    newRevisionDueDate: newRevisionDueDate,
  );
}
