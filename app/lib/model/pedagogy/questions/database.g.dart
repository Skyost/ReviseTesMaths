// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $QuestionTableTable extends QuestionTable
    with TableInfo<$QuestionTableTable, DriftQuestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<QuestionCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<QuestionCategory>($QuestionTableTable.$convertercategory);
  static const VerificationMeta _questionTextMeta = const VerificationMeta(
    'questionText',
  );
  @override
  late final GeneratedColumn<String> questionText = GeneratedColumn<String>(
    'question_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verifyScriptMeta = const VerificationMeta(
    'verifyScript',
  );
  @override
  late final GeneratedColumn<String> verifyScript = GeneratedColumn<String>(
    'verify_script',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Map<String, dynamic>>($QuestionTableTable.$converterdata);
  @override
  List<GeneratedColumn> get $columns => [
    chapterId,
    type,
    category,
    questionText,
    verifyScript,
    data,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DriftQuestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('question_text')) {
      context.handle(
        _questionTextMeta,
        questionText.isAcceptableOrUnknown(
          data['question_text']!,
          _questionTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionTextMeta);
    }
    if (data.containsKey('verify_script')) {
      context.handle(
        _verifyScriptMeta,
        verifyScript.isAcceptableOrUnknown(
          data['verify_script']!,
          _verifyScriptMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  DriftQuestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DriftQuestion(
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      category: $QuestionTableTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      questionText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_text'],
      )!,
      verifyScript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verify_script'],
      ),
      data: $QuestionTableTable.$converterdata.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data'],
        )!,
      ),
    );
  }

  @override
  $QuestionTableTable createAlias(String alias) {
    return $QuestionTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<QuestionCategory, String, String>
  $convertercategory = const EnumNameConverter<QuestionCategory>(
    QuestionCategory.values,
  );
  static TypeConverter<Map<String, dynamic>, String> $converterdata =
      _JsonMapTypeConverter();
}

class DriftQuestion extends DataClass implements Insertable<DriftQuestion> {
  /// Maps to [Question.chapterId].
  final String chapterId;

  /// Maps to [Question.type].
  final String type;

  /// Maps to [Question.category].
  final QuestionCategory category;

  /// Maps to [Question.text].
  final String questionText;

  /// Maps to [Question.verifyScript].
  final String? verifyScript;

  /// Contains additional data.
  final Map<String, dynamic> data;
  const DriftQuestion({
    required this.chapterId,
    required this.type,
    required this.category,
    required this.questionText,
    this.verifyScript,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chapter_id'] = Variable<String>(chapterId);
    map['type'] = Variable<String>(type);
    {
      map['category'] = Variable<String>(
        $QuestionTableTable.$convertercategory.toSql(category),
      );
    }
    map['question_text'] = Variable<String>(questionText);
    if (!nullToAbsent || verifyScript != null) {
      map['verify_script'] = Variable<String>(verifyScript);
    }
    {
      map['data'] = Variable<String>(
        $QuestionTableTable.$converterdata.toSql(data),
      );
    }
    return map;
  }

  QuestionTableCompanion toCompanion(bool nullToAbsent) {
    return QuestionTableCompanion(
      chapterId: Value(chapterId),
      type: Value(type),
      category: Value(category),
      questionText: Value(questionText),
      verifyScript: verifyScript == null && nullToAbsent
          ? const Value.absent()
          : Value(verifyScript),
      data: Value(data),
    );
  }

  factory DriftQuestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DriftQuestion(
      chapterId: serializer.fromJson<String>(json['chapterId']),
      type: serializer.fromJson<String>(json['type']),
      category: $QuestionTableTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      questionText: serializer.fromJson<String>(json['questionText']),
      verifyScript: serializer.fromJson<String?>(json['verifyScript']),
      data: serializer.fromJson<Map<String, dynamic>>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chapterId': serializer.toJson<String>(chapterId),
      'type': serializer.toJson<String>(type),
      'category': serializer.toJson<String>(
        $QuestionTableTable.$convertercategory.toJson(category),
      ),
      'questionText': serializer.toJson<String>(questionText),
      'verifyScript': serializer.toJson<String?>(verifyScript),
      'data': serializer.toJson<Map<String, dynamic>>(data),
    };
  }

  DriftQuestion copyWith({
    String? chapterId,
    String? type,
    QuestionCategory? category,
    String? questionText,
    Value<String?> verifyScript = const Value.absent(),
    Map<String, dynamic>? data,
  }) => DriftQuestion(
    chapterId: chapterId ?? this.chapterId,
    type: type ?? this.type,
    category: category ?? this.category,
    questionText: questionText ?? this.questionText,
    verifyScript: verifyScript.present ? verifyScript.value : this.verifyScript,
    data: data ?? this.data,
  );
  DriftQuestion copyWithCompanion(QuestionTableCompanion data) {
    return DriftQuestion(
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      type: data.type.present ? data.type.value : this.type,
      category: data.category.present ? data.category.value : this.category,
      questionText: data.questionText.present
          ? data.questionText.value
          : this.questionText,
      verifyScript: data.verifyScript.present
          ? data.verifyScript.value
          : this.verifyScript,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DriftQuestion(')
          ..write('chapterId: $chapterId, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('questionText: $questionText, ')
          ..write('verifyScript: $verifyScript, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(chapterId, type, category, questionText, verifyScript, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DriftQuestion &&
          other.chapterId == this.chapterId &&
          other.type == this.type &&
          other.category == this.category &&
          other.questionText == this.questionText &&
          other.verifyScript == this.verifyScript &&
          other.data == this.data);
}

class QuestionTableCompanion extends UpdateCompanion<DriftQuestion> {
  final Value<String> chapterId;
  final Value<String> type;
  final Value<QuestionCategory> category;
  final Value<String> questionText;
  final Value<String?> verifyScript;
  final Value<Map<String, dynamic>> data;
  final Value<int> rowid;
  const QuestionTableCompanion({
    this.chapterId = const Value.absent(),
    this.type = const Value.absent(),
    this.category = const Value.absent(),
    this.questionText = const Value.absent(),
    this.verifyScript = const Value.absent(),
    this.data = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionTableCompanion.insert({
    required String chapterId,
    required String type,
    required QuestionCategory category,
    required String questionText,
    this.verifyScript = const Value.absent(),
    required Map<String, dynamic> data,
    this.rowid = const Value.absent(),
  }) : chapterId = Value(chapterId),
       type = Value(type),
       category = Value(category),
       questionText = Value(questionText),
       data = Value(data);
  static Insertable<DriftQuestion> custom({
    Expression<String>? chapterId,
    Expression<String>? type,
    Expression<String>? category,
    Expression<String>? questionText,
    Expression<String>? verifyScript,
    Expression<String>? data,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chapterId != null) 'chapter_id': chapterId,
      if (type != null) 'type': type,
      if (category != null) 'category': category,
      if (questionText != null) 'question_text': questionText,
      if (verifyScript != null) 'verify_script': verifyScript,
      if (data != null) 'data': data,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionTableCompanion copyWith({
    Value<String>? chapterId,
    Value<String>? type,
    Value<QuestionCategory>? category,
    Value<String>? questionText,
    Value<String?>? verifyScript,
    Value<Map<String, dynamic>>? data,
    Value<int>? rowid,
  }) {
    return QuestionTableCompanion(
      chapterId: chapterId ?? this.chapterId,
      type: type ?? this.type,
      category: category ?? this.category,
      questionText: questionText ?? this.questionText,
      verifyScript: verifyScript ?? this.verifyScript,
      data: data ?? this.data,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $QuestionTableTable.$convertercategory.toSql(category.value),
      );
    }
    if (questionText.present) {
      map['question_text'] = Variable<String>(questionText.value);
    }
    if (verifyScript.present) {
      map['verify_script'] = Variable<String>(verifyScript.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(
        $QuestionTableTable.$converterdata.toSql(data.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionTableCompanion(')
          ..write('chapterId: $chapterId, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('questionText: $questionText, ')
          ..write('verifyScript: $verifyScript, ')
          ..write('data: $data, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$QuestionDatabase extends GeneratedDatabase {
  _$QuestionDatabase(QueryExecutor e) : super(e);
  $QuestionDatabaseManager get managers => $QuestionDatabaseManager(this);
  late final $QuestionTableTable questionTable = $QuestionTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [questionTable];
}

typedef $$QuestionTableTableCreateCompanionBuilder =
    QuestionTableCompanion Function({
      required String chapterId,
      required String type,
      required QuestionCategory category,
      required String questionText,
      Value<String?> verifyScript,
      required Map<String, dynamic> data,
      Value<int> rowid,
    });
typedef $$QuestionTableTableUpdateCompanionBuilder =
    QuestionTableCompanion Function({
      Value<String> chapterId,
      Value<String> type,
      Value<QuestionCategory> category,
      Value<String> questionText,
      Value<String?> verifyScript,
      Value<Map<String, dynamic>> data,
      Value<int> rowid,
    });

class $$QuestionTableTableFilterComposer
    extends Composer<_$QuestionDatabase, $QuestionTableTable> {
  $$QuestionTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<QuestionCategory, QuestionCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get questionText => $composableBuilder(
    column: $table.questionText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verifyScript => $composableBuilder(
    column: $table.verifyScript,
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
}

class $$QuestionTableTableOrderingComposer
    extends Composer<_$QuestionDatabase, $QuestionTableTable> {
  $$QuestionTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionText => $composableBuilder(
    column: $table.questionText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verifyScript => $composableBuilder(
    column: $table.verifyScript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuestionTableTableAnnotationComposer
    extends Composer<_$QuestionDatabase, $QuestionTableTable> {
  $$QuestionTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<QuestionCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get questionText => $composableBuilder(
    column: $table.questionText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verifyScript => $composableBuilder(
    column: $table.verifyScript,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);
}

class $$QuestionTableTableTableManager
    extends
        RootTableManager<
          _$QuestionDatabase,
          $QuestionTableTable,
          DriftQuestion,
          $$QuestionTableTableFilterComposer,
          $$QuestionTableTableOrderingComposer,
          $$QuestionTableTableAnnotationComposer,
          $$QuestionTableTableCreateCompanionBuilder,
          $$QuestionTableTableUpdateCompanionBuilder,
          (
            DriftQuestion,
            BaseReferences<
              _$QuestionDatabase,
              $QuestionTableTable,
              DriftQuestion
            >,
          ),
          DriftQuestion,
          PrefetchHooks Function()
        > {
  $$QuestionTableTableTableManager(
    _$QuestionDatabase db,
    $QuestionTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> chapterId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<QuestionCategory> category = const Value.absent(),
                Value<String> questionText = const Value.absent(),
                Value<String?> verifyScript = const Value.absent(),
                Value<Map<String, dynamic>> data = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionTableCompanion(
                chapterId: chapterId,
                type: type,
                category: category,
                questionText: questionText,
                verifyScript: verifyScript,
                data: data,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String chapterId,
                required String type,
                required QuestionCategory category,
                required String questionText,
                Value<String?> verifyScript = const Value.absent(),
                required Map<String, dynamic> data,
                Value<int> rowid = const Value.absent(),
              }) => QuestionTableCompanion.insert(
                chapterId: chapterId,
                type: type,
                category: category,
                questionText: questionText,
                verifyScript: verifyScript,
                data: data,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestionTableTable, DriftQuestion>(table),
                  BaseReferences<
                    _$QuestionDatabase,
                    $QuestionTableTable,
                    DriftQuestion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuestionTableTableProcessedTableManager =
    ProcessedTableManager<
      _$QuestionDatabase,
      $QuestionTableTable,
      DriftQuestion,
      $$QuestionTableTableFilterComposer,
      $$QuestionTableTableOrderingComposer,
      $$QuestionTableTableAnnotationComposer,
      $$QuestionTableTableCreateCompanionBuilder,
      $$QuestionTableTableUpdateCompanionBuilder,
      (
        DriftQuestion,
        BaseReferences<_$QuestionDatabase, $QuestionTableTable, DriftQuestion>,
      ),
      DriftQuestion,
      PrefetchHooks Function()
    >;

class $QuestionDatabaseManager {
  final _$QuestionDatabase _db;
  $QuestionDatabaseManager(this._db);
  $$QuestionTableTableTableManager get questionTable =>
      $$QuestionTableTableTableManager(_db, _db.questionTable);
}
