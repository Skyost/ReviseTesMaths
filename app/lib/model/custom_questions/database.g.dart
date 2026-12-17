// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CustomDeckTableTable extends CustomDeckTable
    with TableInfo<$CustomDeckTableTable, DriftCustomDeck> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomDeckTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_deck_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DriftCustomDeck> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DriftCustomDeck map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DriftCustomDeck(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CustomDeckTableTable createAlias(String alias) {
    return $CustomDeckTableTable(attachedDatabase, alias);
  }
}

class DriftCustomDeck extends DataClass implements Insertable<DriftCustomDeck> {
  /// Maps to [CustomDeck.id].
  final int id;

  /// Maps to [CustomDeck.name].
  final String name;

  /// The creation date, used to keep a stable order.
  final DateTime createdAt;
  const DriftCustomDeck({
    required this.id,
    required this.name,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CustomDeckTableCompanion toCompanion(bool nullToAbsent) {
    return CustomDeckTableCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory DriftCustomDeck.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DriftCustomDeck(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DriftCustomDeck copyWith({int? id, String? name, DateTime? createdAt}) =>
      DriftCustomDeck(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
      );
  DriftCustomDeck copyWithCompanion(CustomDeckTableCompanion data) {
    return DriftCustomDeck(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DriftCustomDeck(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DriftCustomDeck &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class CustomDeckTableCompanion extends UpdateCompanion<DriftCustomDeck> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  const CustomDeckTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CustomDeckTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<DriftCustomDeck> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CustomDeckTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
  }) {
    return CustomDeckTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomDeckTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CustomQuestionTableTable extends CustomQuestionTable
    with TableInfo<$CustomQuestionTableTable, DriftCustomQuestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomQuestionTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<int> deckId = GeneratedColumn<int>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  data =
      GeneratedColumn<String>(
        'data',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Map<String, dynamic>>(
        $CustomQuestionTableTable.$converterdata,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, deckId, data, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_question_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DriftCustomQuestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DriftCustomQuestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DriftCustomQuestion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deck_id'],
      )!,
      data: $CustomQuestionTableTable.$converterdata.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CustomQuestionTableTable createAlias(String alias) {
    return $CustomQuestionTableTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, dynamic>, String> $converterdata =
      const JsonMapConverter();
}

class DriftCustomQuestion extends DataClass
    implements Insertable<DriftCustomQuestion> {
  /// Maps to [CustomQuestion.id].
  final int id;

  /// Maps to [CustomQuestion.deckId].
  final int deckId;

  /// The question, stored in the same JSON format as the downloaded questions.
  final Map<String, dynamic> data;

  /// The creation date, used to keep the order chosen by the student.
  final DateTime createdAt;
  const DriftCustomQuestion({
    required this.id,
    required this.deckId,
    required this.data,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['deck_id'] = Variable<int>(deckId);
    {
      map['data'] = Variable<String>(
        $CustomQuestionTableTable.$converterdata.toSql(data),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CustomQuestionTableCompanion toCompanion(bool nullToAbsent) {
    return CustomQuestionTableCompanion(
      id: Value(id),
      deckId: Value(deckId),
      data: Value(data),
      createdAt: Value(createdAt),
    );
  }

  factory DriftCustomQuestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DriftCustomQuestion(
      id: serializer.fromJson<int>(json['id']),
      deckId: serializer.fromJson<int>(json['deckId']),
      data: serializer.fromJson<Map<String, dynamic>>(json['data']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deckId': serializer.toJson<int>(deckId),
      'data': serializer.toJson<Map<String, dynamic>>(data),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DriftCustomQuestion copyWith({
    int? id,
    int? deckId,
    Map<String, dynamic>? data,
    DateTime? createdAt,
  }) => DriftCustomQuestion(
    id: id ?? this.id,
    deckId: deckId ?? this.deckId,
    data: data ?? this.data,
    createdAt: createdAt ?? this.createdAt,
  );
  DriftCustomQuestion copyWithCompanion(CustomQuestionTableCompanion data) {
    return DriftCustomQuestion(
      id: data.id.present ? data.id.value : this.id,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      data: data.data.present ? data.data.value : this.data,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DriftCustomQuestion(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('data: $data, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deckId, data, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DriftCustomQuestion &&
          other.id == this.id &&
          other.deckId == this.deckId &&
          other.data == this.data &&
          other.createdAt == this.createdAt);
}

class CustomQuestionTableCompanion
    extends UpdateCompanion<DriftCustomQuestion> {
  final Value<int> id;
  final Value<int> deckId;
  final Value<Map<String, dynamic>> data;
  final Value<DateTime> createdAt;
  const CustomQuestionTableCompanion({
    this.id = const Value.absent(),
    this.deckId = const Value.absent(),
    this.data = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CustomQuestionTableCompanion.insert({
    this.id = const Value.absent(),
    required int deckId,
    required Map<String, dynamic> data,
    this.createdAt = const Value.absent(),
  }) : deckId = Value(deckId),
       data = Value(data);
  static Insertable<DriftCustomQuestion> custom({
    Expression<int>? id,
    Expression<int>? deckId,
    Expression<String>? data,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deckId != null) 'deck_id': deckId,
      if (data != null) 'data': data,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CustomQuestionTableCompanion copyWith({
    Value<int>? id,
    Value<int>? deckId,
    Value<Map<String, dynamic>>? data,
    Value<DateTime>? createdAt,
  }) {
    return CustomQuestionTableCompanion(
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<int>(deckId.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(
        $CustomQuestionTableTable.$converterdata.toSql(data.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomQuestionTableCompanion(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('data: $data, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$CustomQuestionDatabase extends GeneratedDatabase {
  _$CustomQuestionDatabase(QueryExecutor e) : super(e);
  $CustomQuestionDatabaseManager get managers =>
      $CustomQuestionDatabaseManager(this);
  late final $CustomDeckTableTable customDeckTable = $CustomDeckTableTable(
    this,
  );
  late final $CustomQuestionTableTable customQuestionTable =
      $CustomQuestionTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    customDeckTable,
    customQuestionTable,
  ];
}

typedef $$CustomDeckTableTableCreateCompanionBuilder =
    CustomDeckTableCompanion Function({
      Value<int> id,
      required String name,
      Value<DateTime> createdAt,
    });
typedef $$CustomDeckTableTableUpdateCompanionBuilder =
    CustomDeckTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime> createdAt,
    });

class $$CustomDeckTableTableFilterComposer
    extends Composer<_$CustomQuestionDatabase, $CustomDeckTableTable> {
  $$CustomDeckTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomDeckTableTableOrderingComposer
    extends Composer<_$CustomQuestionDatabase, $CustomDeckTableTable> {
  $$CustomDeckTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomDeckTableTableAnnotationComposer
    extends Composer<_$CustomQuestionDatabase, $CustomDeckTableTable> {
  $$CustomDeckTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CustomDeckTableTableTableManager
    extends
        RootTableManager<
          _$CustomQuestionDatabase,
          $CustomDeckTableTable,
          DriftCustomDeck,
          $$CustomDeckTableTableFilterComposer,
          $$CustomDeckTableTableOrderingComposer,
          $$CustomDeckTableTableAnnotationComposer,
          $$CustomDeckTableTableCreateCompanionBuilder,
          $$CustomDeckTableTableUpdateCompanionBuilder,
          (
            DriftCustomDeck,
            BaseReferences<
              _$CustomQuestionDatabase,
              $CustomDeckTableTable,
              DriftCustomDeck
            >,
          ),
          DriftCustomDeck,
          PrefetchHooks Function()
        > {
  $$CustomDeckTableTableTableManager(
    _$CustomQuestionDatabase db,
    $CustomDeckTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomDeckTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomDeckTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomDeckTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CustomDeckTableCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<DateTime> createdAt = const Value.absent(),
              }) => CustomDeckTableCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomDeckTableTable, DriftCustomDeck>(table),
                  BaseReferences<
                    _$CustomQuestionDatabase,
                    $CustomDeckTableTable,
                    DriftCustomDeck
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomDeckTableTableProcessedTableManager =
    ProcessedTableManager<
      _$CustomQuestionDatabase,
      $CustomDeckTableTable,
      DriftCustomDeck,
      $$CustomDeckTableTableFilterComposer,
      $$CustomDeckTableTableOrderingComposer,
      $$CustomDeckTableTableAnnotationComposer,
      $$CustomDeckTableTableCreateCompanionBuilder,
      $$CustomDeckTableTableUpdateCompanionBuilder,
      (
        DriftCustomDeck,
        BaseReferences<
          _$CustomQuestionDatabase,
          $CustomDeckTableTable,
          DriftCustomDeck
        >,
      ),
      DriftCustomDeck,
      PrefetchHooks Function()
    >;
typedef $$CustomQuestionTableTableCreateCompanionBuilder =
    CustomQuestionTableCompanion Function({
      Value<int> id,
      required int deckId,
      required Map<String, dynamic> data,
      Value<DateTime> createdAt,
    });
typedef $$CustomQuestionTableTableUpdateCompanionBuilder =
    CustomQuestionTableCompanion Function({
      Value<int> id,
      Value<int> deckId,
      Value<Map<String, dynamic>> data,
      Value<DateTime> createdAt,
    });

class $$CustomQuestionTableTableFilterComposer
    extends Composer<_$CustomQuestionDatabase, $CustomQuestionTableTable> {
  $$CustomQuestionTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deckId => $composableBuilder(
    column: $table.deckId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>,
    Map<String, dynamic>,
    String
  >
  get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomQuestionTableTableOrderingComposer
    extends Composer<_$CustomQuestionDatabase, $CustomQuestionTableTable> {
  $$CustomQuestionTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deckId => $composableBuilder(
    column: $table.deckId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomQuestionTableTableAnnotationComposer
    extends Composer<_$CustomQuestionDatabase, $CustomQuestionTableTable> {
  $$CustomQuestionTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get deckId =>
      $composableBuilder(column: $table.deckId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CustomQuestionTableTableTableManager
    extends
        RootTableManager<
          _$CustomQuestionDatabase,
          $CustomQuestionTableTable,
          DriftCustomQuestion,
          $$CustomQuestionTableTableFilterComposer,
          $$CustomQuestionTableTableOrderingComposer,
          $$CustomQuestionTableTableAnnotationComposer,
          $$CustomQuestionTableTableCreateCompanionBuilder,
          $$CustomQuestionTableTableUpdateCompanionBuilder,
          (
            DriftCustomQuestion,
            BaseReferences<
              _$CustomQuestionDatabase,
              $CustomQuestionTableTable,
              DriftCustomQuestion
            >,
          ),
          DriftCustomQuestion,
          PrefetchHooks Function()
        > {
  $$CustomQuestionTableTableTableManager(
    _$CustomQuestionDatabase db,
    $CustomQuestionTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomQuestionTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomQuestionTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CustomQuestionTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> deckId = const Value.absent(),
                Value<Map<String, dynamic>> data = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CustomQuestionTableCompanion(
                id: id,
                deckId: deckId,
                data: data,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int deckId,
                required Map<String, dynamic> data,
                Value<DateTime> createdAt = const Value.absent(),
              }) => CustomQuestionTableCompanion.insert(
                id: id,
                deckId: deckId,
                data: data,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomQuestionTableTable, DriftCustomQuestion>(
                    table,
                  ),
                  BaseReferences<
                    _$CustomQuestionDatabase,
                    $CustomQuestionTableTable,
                    DriftCustomQuestion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomQuestionTableTableProcessedTableManager =
    ProcessedTableManager<
      _$CustomQuestionDatabase,
      $CustomQuestionTableTable,
      DriftCustomQuestion,
      $$CustomQuestionTableTableFilterComposer,
      $$CustomQuestionTableTableOrderingComposer,
      $$CustomQuestionTableTableAnnotationComposer,
      $$CustomQuestionTableTableCreateCompanionBuilder,
      $$CustomQuestionTableTableUpdateCompanionBuilder,
      (
        DriftCustomQuestion,
        BaseReferences<
          _$CustomQuestionDatabase,
          $CustomQuestionTableTable,
          DriftCustomQuestion
        >,
      ),
      DriftCustomQuestion,
      PrefetchHooks Function()
    >;

class $CustomQuestionDatabaseManager {
  final _$CustomQuestionDatabase _db;
  $CustomQuestionDatabaseManager(this._db);
  $$CustomDeckTableTableTableManager get customDeckTable =>
      $$CustomDeckTableTableTableManager(_db, _db.customDeckTable);
  $$CustomQuestionTableTableTableManager get customQuestionTable =>
      $$CustomQuestionTableTableTableManager(_db, _db.customQuestionTable);
}
