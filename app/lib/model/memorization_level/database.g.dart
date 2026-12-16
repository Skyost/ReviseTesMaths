// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $MemorizationLevelTableTable extends MemorizationLevelTable
    with TableInfo<$MemorizationLevelTableTable, DriftMemorizationLevel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemorizationLevelTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gradeIdMeta = const VerificationMeta(
    'gradeId',
  );
  @override
  late final GeneratedColumn<String> gradeId = GeneratedColumn<String>(
    'grade_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newRevisionDueDateMeta =
      const VerificationMeta('newRevisionDueDate');
  @override
  late final GeneratedColumn<DateTime> newRevisionDueDate =
      GeneratedColumn<DateTime>(
        'new_revision_due_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    gradeId,
    chapterId,
    newRevisionDueDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memorization_level_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DriftMemorizationLevel> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('grade_id')) {
      context.handle(
        _gradeIdMeta,
        gradeId.isAcceptableOrUnknown(data['grade_id']!, _gradeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gradeIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('new_revision_due_date')) {
      context.handle(
        _newRevisionDueDateMeta,
        newRevisionDueDate.isAcceptableOrUnknown(
          data['new_revision_due_date']!,
          _newRevisionDueDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_newRevisionDueDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gradeId, chapterId};
  @override
  DriftMemorizationLevel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DriftMemorizationLevel(
      gradeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      newRevisionDueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}new_revision_due_date'],
      )!,
    );
  }

  @override
  $MemorizationLevelTableTable createAlias(String alias) {
    return $MemorizationLevelTableTable(attachedDatabase, alias);
  }
}

class DriftMemorizationLevel extends DataClass
    implements Insertable<DriftMemorizationLevel> {
  /// Maps to [MemorizationLevel.gradeId].
  final String gradeId;

  /// Maps to [MemorizationLevel.chapterId].
  final String chapterId;

  /// Maps to [MemorizationLevel.newRevisionDueDate].
  final DateTime newRevisionDueDate;
  const DriftMemorizationLevel({
    required this.gradeId,
    required this.chapterId,
    required this.newRevisionDueDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['grade_id'] = Variable<String>(gradeId);
    map['chapter_id'] = Variable<String>(chapterId);
    map['new_revision_due_date'] = Variable<DateTime>(newRevisionDueDate);
    return map;
  }

  MemorizationLevelTableCompanion toCompanion(bool nullToAbsent) {
    return MemorizationLevelTableCompanion(
      gradeId: Value(gradeId),
      chapterId: Value(chapterId),
      newRevisionDueDate: Value(newRevisionDueDate),
    );
  }

  factory DriftMemorizationLevel.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DriftMemorizationLevel(
      gradeId: serializer.fromJson<String>(json['gradeId']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      newRevisionDueDate: serializer.fromJson<DateTime>(
        json['newRevisionDueDate'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gradeId': serializer.toJson<String>(gradeId),
      'chapterId': serializer.toJson<String>(chapterId),
      'newRevisionDueDate': serializer.toJson<DateTime>(newRevisionDueDate),
    };
  }

  DriftMemorizationLevel copyWith({
    String? gradeId,
    String? chapterId,
    DateTime? newRevisionDueDate,
  }) => DriftMemorizationLevel(
    gradeId: gradeId ?? this.gradeId,
    chapterId: chapterId ?? this.chapterId,
    newRevisionDueDate: newRevisionDueDate ?? this.newRevisionDueDate,
  );
  DriftMemorizationLevel copyWithCompanion(
    MemorizationLevelTableCompanion data,
  ) {
    return DriftMemorizationLevel(
      gradeId: data.gradeId.present ? data.gradeId.value : this.gradeId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      newRevisionDueDate: data.newRevisionDueDate.present
          ? data.newRevisionDueDate.value
          : this.newRevisionDueDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DriftMemorizationLevel(')
          ..write('gradeId: $gradeId, ')
          ..write('chapterId: $chapterId, ')
          ..write('newRevisionDueDate: $newRevisionDueDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(gradeId, chapterId, newRevisionDueDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DriftMemorizationLevel &&
          other.gradeId == this.gradeId &&
          other.chapterId == this.chapterId &&
          other.newRevisionDueDate == this.newRevisionDueDate);
}

class MemorizationLevelTableCompanion
    extends UpdateCompanion<DriftMemorizationLevel> {
  final Value<String> gradeId;
  final Value<String> chapterId;
  final Value<DateTime> newRevisionDueDate;
  final Value<int> rowid;
  const MemorizationLevelTableCompanion({
    this.gradeId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.newRevisionDueDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemorizationLevelTableCompanion.insert({
    required String gradeId,
    required String chapterId,
    required DateTime newRevisionDueDate,
    this.rowid = const Value.absent(),
  }) : gradeId = Value(gradeId),
       chapterId = Value(chapterId),
       newRevisionDueDate = Value(newRevisionDueDate);
  static Insertable<DriftMemorizationLevel> custom({
    Expression<String>? gradeId,
    Expression<String>? chapterId,
    Expression<DateTime>? newRevisionDueDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gradeId != null) 'grade_id': gradeId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (newRevisionDueDate != null)
        'new_revision_due_date': newRevisionDueDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemorizationLevelTableCompanion copyWith({
    Value<String>? gradeId,
    Value<String>? chapterId,
    Value<DateTime>? newRevisionDueDate,
    Value<int>? rowid,
  }) {
    return MemorizationLevelTableCompanion(
      gradeId: gradeId ?? this.gradeId,
      chapterId: chapterId ?? this.chapterId,
      newRevisionDueDate: newRevisionDueDate ?? this.newRevisionDueDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gradeId.present) {
      map['grade_id'] = Variable<String>(gradeId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (newRevisionDueDate.present) {
      map['new_revision_due_date'] = Variable<DateTime>(
        newRevisionDueDate.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemorizationLevelTableCompanion(')
          ..write('gradeId: $gradeId, ')
          ..write('chapterId: $chapterId, ')
          ..write('newRevisionDueDate: $newRevisionDueDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$MemorizationLevelDatabase extends GeneratedDatabase {
  _$MemorizationLevelDatabase(QueryExecutor e) : super(e);
  $MemorizationLevelDatabaseManager get managers =>
      $MemorizationLevelDatabaseManager(this);
  late final $MemorizationLevelTableTable memorizationLevelTable =
      $MemorizationLevelTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [memorizationLevelTable];
}

typedef $$MemorizationLevelTableTableCreateCompanionBuilder =
    MemorizationLevelTableCompanion Function({
      required String gradeId,
      required String chapterId,
      required DateTime newRevisionDueDate,
      Value<int> rowid,
    });
typedef $$MemorizationLevelTableTableUpdateCompanionBuilder =
    MemorizationLevelTableCompanion Function({
      Value<String> gradeId,
      Value<String> chapterId,
      Value<DateTime> newRevisionDueDate,
      Value<int> rowid,
    });

class $$MemorizationLevelTableTableFilterComposer
    extends
        Composer<_$MemorizationLevelDatabase, $MemorizationLevelTableTable> {
  $$MemorizationLevelTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gradeId => $composableBuilder(
    column: $table.gradeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get newRevisionDueDate => $composableBuilder(
    column: $table.newRevisionDueDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemorizationLevelTableTableOrderingComposer
    extends
        Composer<_$MemorizationLevelDatabase, $MemorizationLevelTableTable> {
  $$MemorizationLevelTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gradeId => $composableBuilder(
    column: $table.gradeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get newRevisionDueDate => $composableBuilder(
    column: $table.newRevisionDueDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemorizationLevelTableTableAnnotationComposer
    extends
        Composer<_$MemorizationLevelDatabase, $MemorizationLevelTableTable> {
  $$MemorizationLevelTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gradeId =>
      $composableBuilder(column: $table.gradeId, builder: (column) => column);

  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<DateTime> get newRevisionDueDate => $composableBuilder(
    column: $table.newRevisionDueDate,
    builder: (column) => column,
  );
}

class $$MemorizationLevelTableTableTableManager
    extends
        RootTableManager<
          _$MemorizationLevelDatabase,
          $MemorizationLevelTableTable,
          DriftMemorizationLevel,
          $$MemorizationLevelTableTableFilterComposer,
          $$MemorizationLevelTableTableOrderingComposer,
          $$MemorizationLevelTableTableAnnotationComposer,
          $$MemorizationLevelTableTableCreateCompanionBuilder,
          $$MemorizationLevelTableTableUpdateCompanionBuilder,
          (
            DriftMemorizationLevel,
            BaseReferences<
              _$MemorizationLevelDatabase,
              $MemorizationLevelTableTable,
              DriftMemorizationLevel
            >,
          ),
          DriftMemorizationLevel,
          PrefetchHooks Function()
        > {
  $$MemorizationLevelTableTableTableManager(
    _$MemorizationLevelDatabase db,
    $MemorizationLevelTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemorizationLevelTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MemorizationLevelTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MemorizationLevelTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> gradeId = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<DateTime> newRevisionDueDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemorizationLevelTableCompanion(
                gradeId: gradeId,
                chapterId: chapterId,
                newRevisionDueDate: newRevisionDueDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gradeId,
                required String chapterId,
                required DateTime newRevisionDueDate,
                Value<int> rowid = const Value.absent(),
              }) => MemorizationLevelTableCompanion.insert(
                gradeId: gradeId,
                chapterId: chapterId,
                newRevisionDueDate: newRevisionDueDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MemorizationLevelTableTable,
                    DriftMemorizationLevel
                  >(table),
                  BaseReferences<
                    _$MemorizationLevelDatabase,
                    $MemorizationLevelTableTable,
                    DriftMemorizationLevel
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemorizationLevelTableTableProcessedTableManager =
    ProcessedTableManager<
      _$MemorizationLevelDatabase,
      $MemorizationLevelTableTable,
      DriftMemorizationLevel,
      $$MemorizationLevelTableTableFilterComposer,
      $$MemorizationLevelTableTableOrderingComposer,
      $$MemorizationLevelTableTableAnnotationComposer,
      $$MemorizationLevelTableTableCreateCompanionBuilder,
      $$MemorizationLevelTableTableUpdateCompanionBuilder,
      (
        DriftMemorizationLevel,
        BaseReferences<
          _$MemorizationLevelDatabase,
          $MemorizationLevelTableTable,
          DriftMemorizationLevel
        >,
      ),
      DriftMemorizationLevel,
      PrefetchHooks Function()
    >;

class $MemorizationLevelDatabaseManager {
  final _$MemorizationLevelDatabase _db;
  $MemorizationLevelDatabaseManager(this._db);
  $$MemorizationLevelTableTableTableManager get memorizationLevelTable =>
      $$MemorizationLevelTableTableTableManager(
        _db,
        _db.memorizationLevelTable,
      );
}
