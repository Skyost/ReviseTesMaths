// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ChapterTableTable extends ChapterTable
    with TableInfo<$ChapterTableTable, DriftChapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChapterTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<int> icon = GeneratedColumn<int>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionCountMeta = const VerificationMeta(
    'questionCount',
  );
  @override
  late final GeneratedColumn<int> questionCount = GeneratedColumn<int>(
    'question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    gradeId,
    id,
    name,
    icon,
    description,
    questionCount,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DriftChapter> instance, {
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
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('question_count')) {
      context.handle(
        _questionCountMeta,
        questionCount.isAcceptableOrUnknown(
          data['question_count']!,
          _questionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCountMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gradeId, id};
  @override
  DriftChapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DriftChapter(
      gradeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      questionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_count'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $ChapterTableTable createAlias(String alias) {
    return $ChapterTableTable(attachedDatabase, alias);
  }
}

class DriftChapter extends DataClass implements Insertable<DriftChapter> {
  /// Maps to [Chapter.gradeId].
  final String gradeId;

  /// Maps to [Chapter.id].
  final String id;

  /// Maps to [Chapter.name].
  final String name;

  /// Maps to [Chapter.iconCodePoint].
  final int icon;

  /// Maps to [Chapter.description].
  final String? description;

  /// Maps to [Chapter.questionCount].
  final int questionCount;

  /// The position of the chapter in the course.
  final int position;
  const DriftChapter({
    required this.gradeId,
    required this.id,
    required this.name,
    required this.icon,
    this.description,
    required this.questionCount,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['grade_id'] = Variable<String>(gradeId);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<int>(icon);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['question_count'] = Variable<int>(questionCount);
    map['position'] = Variable<int>(position);
    return map;
  }

  ChapterTableCompanion toCompanion(bool nullToAbsent) {
    return ChapterTableCompanion(
      gradeId: Value(gradeId),
      id: Value(id),
      name: Value(name),
      icon: Value(icon),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      questionCount: Value(questionCount),
      position: Value(position),
    );
  }

  factory DriftChapter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DriftChapter(
      gradeId: serializer.fromJson<String>(json['gradeId']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<int>(json['icon']),
      description: serializer.fromJson<String?>(json['description']),
      questionCount: serializer.fromJson<int>(json['questionCount']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gradeId': serializer.toJson<String>(gradeId),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<int>(icon),
      'description': serializer.toJson<String?>(description),
      'questionCount': serializer.toJson<int>(questionCount),
      'position': serializer.toJson<int>(position),
    };
  }

  DriftChapter copyWith({
    String? gradeId,
    String? id,
    String? name,
    int? icon,
    Value<String?> description = const Value.absent(),
    int? questionCount,
    int? position,
  }) => DriftChapter(
    gradeId: gradeId ?? this.gradeId,
    id: id ?? this.id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    description: description.present ? description.value : this.description,
    questionCount: questionCount ?? this.questionCount,
    position: position ?? this.position,
  );
  DriftChapter copyWithCompanion(ChapterTableCompanion data) {
    return DriftChapter(
      gradeId: data.gradeId.present ? data.gradeId.value : this.gradeId,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      description: data.description.present
          ? data.description.value
          : this.description,
      questionCount: data.questionCount.present
          ? data.questionCount.value
          : this.questionCount,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DriftChapter(')
          ..write('gradeId: $gradeId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('description: $description, ')
          ..write('questionCount: $questionCount, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    gradeId,
    id,
    name,
    icon,
    description,
    questionCount,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DriftChapter &&
          other.gradeId == this.gradeId &&
          other.id == this.id &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.description == this.description &&
          other.questionCount == this.questionCount &&
          other.position == this.position);
}

class ChapterTableCompanion extends UpdateCompanion<DriftChapter> {
  final Value<String> gradeId;
  final Value<String> id;
  final Value<String> name;
  final Value<int> icon;
  final Value<String?> description;
  final Value<int> questionCount;
  final Value<int> position;
  final Value<int> rowid;
  const ChapterTableCompanion({
    this.gradeId = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.description = const Value.absent(),
    this.questionCount = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChapterTableCompanion.insert({
    required String gradeId,
    required String id,
    required String name,
    required int icon,
    this.description = const Value.absent(),
    required int questionCount,
    required int position,
    this.rowid = const Value.absent(),
  }) : gradeId = Value(gradeId),
       id = Value(id),
       name = Value(name),
       icon = Value(icon),
       questionCount = Value(questionCount),
       position = Value(position);
  static Insertable<DriftChapter> custom({
    Expression<String>? gradeId,
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? icon,
    Expression<String>? description,
    Expression<int>? questionCount,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gradeId != null) 'grade_id': gradeId,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (description != null) 'description': description,
      if (questionCount != null) 'question_count': questionCount,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChapterTableCompanion copyWith({
    Value<String>? gradeId,
    Value<String>? id,
    Value<String>? name,
    Value<int>? icon,
    Value<String?>? description,
    Value<int>? questionCount,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return ChapterTableCompanion(
      gradeId: gradeId ?? this.gradeId,
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      description: description ?? this.description,
      questionCount: questionCount ?? this.questionCount,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gradeId.present) {
      map['grade_id'] = Variable<String>(gradeId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<int>(icon.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (questionCount.present) {
      map['question_count'] = Variable<int>(questionCount.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapterTableCompanion(')
          ..write('gradeId: $gradeId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('description: $description, ')
          ..write('questionCount: $questionCount, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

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
  @override
  late final GeneratedColumnWithTypeConverter<QuestionCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<QuestionCategory>($QuestionTableTable.$convertercategory);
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
  List<GeneratedColumn> get $columns => [chapterId, category, data];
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
      category: $QuestionTableTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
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
      const JsonMapConverter();
}

class DriftQuestion extends DataClass implements Insertable<DriftQuestion> {
  /// Maps to [ChapterQuestion.chapterId].
  final String chapterId;

  /// Maps to [ChapterQuestion.category], to filter the questions.
  final QuestionCategory category;

  /// The question, in the format of the question bank.
  final Map<String, dynamic> data;
  const DriftQuestion({
    required this.chapterId,
    required this.category,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chapter_id'] = Variable<String>(chapterId);
    {
      map['category'] = Variable<String>(
        $QuestionTableTable.$convertercategory.toSql(category),
      );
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
      category: Value(category),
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
      category: $QuestionTableTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      data: serializer.fromJson<Map<String, dynamic>>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chapterId': serializer.toJson<String>(chapterId),
      'category': serializer.toJson<String>(
        $QuestionTableTable.$convertercategory.toJson(category),
      ),
      'data': serializer.toJson<Map<String, dynamic>>(data),
    };
  }

  DriftQuestion copyWith({
    String? chapterId,
    QuestionCategory? category,
    Map<String, dynamic>? data,
  }) => DriftQuestion(
    chapterId: chapterId ?? this.chapterId,
    category: category ?? this.category,
    data: data ?? this.data,
  );
  DriftQuestion copyWithCompanion(QuestionTableCompanion data) {
    return DriftQuestion(
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      category: data.category.present ? data.category.value : this.category,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DriftQuestion(')
          ..write('chapterId: $chapterId, ')
          ..write('category: $category, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(chapterId, category, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DriftQuestion &&
          other.chapterId == this.chapterId &&
          other.category == this.category &&
          other.data == this.data);
}

class QuestionTableCompanion extends UpdateCompanion<DriftQuestion> {
  final Value<String> chapterId;
  final Value<QuestionCategory> category;
  final Value<Map<String, dynamic>> data;
  final Value<int> rowid;
  const QuestionTableCompanion({
    this.chapterId = const Value.absent(),
    this.category = const Value.absent(),
    this.data = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionTableCompanion.insert({
    required String chapterId,
    required QuestionCategory category,
    required Map<String, dynamic> data,
    this.rowid = const Value.absent(),
  }) : chapterId = Value(chapterId),
       category = Value(category),
       data = Value(data);
  static Insertable<DriftQuestion> custom({
    Expression<String>? chapterId,
    Expression<String>? category,
    Expression<String>? data,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chapterId != null) 'chapter_id': chapterId,
      if (category != null) 'category': category,
      if (data != null) 'data': data,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionTableCompanion copyWith({
    Value<String>? chapterId,
    Value<QuestionCategory>? category,
    Value<Map<String, dynamic>>? data,
    Value<int>? rowid,
  }) {
    return QuestionTableCompanion(
      chapterId: chapterId ?? this.chapterId,
      category: category ?? this.category,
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
    if (category.present) {
      map['category'] = Variable<String>(
        $QuestionTableTable.$convertercategory.toSql(category.value),
      );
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
          ..write('category: $category, ')
          ..write('data: $data, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$QuestionDatabase extends GeneratedDatabase {
  _$QuestionDatabase(QueryExecutor e) : super(e);
  $QuestionDatabaseManager get managers => $QuestionDatabaseManager(this);
  late final $ChapterTableTable chapterTable = $ChapterTableTable(this);
  late final $QuestionTableTable questionTable = $QuestionTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    chapterTable,
    questionTable,
  ];
}

typedef $$ChapterTableTableCreateCompanionBuilder =
    ChapterTableCompanion Function({
      required String gradeId,
      required String id,
      required String name,
      required int icon,
      Value<String?> description,
      required int questionCount,
      required int position,
      Value<int> rowid,
    });
typedef $$ChapterTableTableUpdateCompanionBuilder =
    ChapterTableCompanion Function({
      Value<String> gradeId,
      Value<String> id,
      Value<String> name,
      Value<int> icon,
      Value<String?> description,
      Value<int> questionCount,
      Value<int> position,
      Value<int> rowid,
    });

class $$ChapterTableTableFilterComposer
    extends Composer<_$QuestionDatabase, $ChapterTableTable> {
  $$ChapterTableTableFilterComposer({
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

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChapterTableTableOrderingComposer
    extends Composer<_$QuestionDatabase, $ChapterTableTable> {
  $$ChapterTableTableOrderingComposer({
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

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChapterTableTableAnnotationComposer
    extends Composer<_$QuestionDatabase, $ChapterTableTable> {
  $$ChapterTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gradeId =>
      $composableBuilder(column: $table.gradeId, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$ChapterTableTableTableManager
    extends
        RootTableManager<
          _$QuestionDatabase,
          $ChapterTableTable,
          DriftChapter,
          $$ChapterTableTableFilterComposer,
          $$ChapterTableTableOrderingComposer,
          $$ChapterTableTableAnnotationComposer,
          $$ChapterTableTableCreateCompanionBuilder,
          $$ChapterTableTableUpdateCompanionBuilder,
          (
            DriftChapter,
            BaseReferences<
              _$QuestionDatabase,
              $ChapterTableTable,
              DriftChapter
            >,
          ),
          DriftChapter,
          PrefetchHooks Function()
        > {
  $$ChapterTableTableTableManager(
    _$QuestionDatabase db,
    $ChapterTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChapterTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChapterTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChapterTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> gradeId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> icon = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> questionCount = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChapterTableCompanion(
                gradeId: gradeId,
                id: id,
                name: name,
                icon: icon,
                description: description,
                questionCount: questionCount,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gradeId,
                required String id,
                required String name,
                required int icon,
                Value<String?> description = const Value.absent(),
                required int questionCount,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => ChapterTableCompanion.insert(
                gradeId: gradeId,
                id: id,
                name: name,
                icon: icon,
                description: description,
                questionCount: questionCount,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChapterTableTable, DriftChapter>(table),
                  BaseReferences<
                    _$QuestionDatabase,
                    $ChapterTableTable,
                    DriftChapter
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChapterTableTableProcessedTableManager =
    ProcessedTableManager<
      _$QuestionDatabase,
      $ChapterTableTable,
      DriftChapter,
      $$ChapterTableTableFilterComposer,
      $$ChapterTableTableOrderingComposer,
      $$ChapterTableTableAnnotationComposer,
      $$ChapterTableTableCreateCompanionBuilder,
      $$ChapterTableTableUpdateCompanionBuilder,
      (
        DriftChapter,
        BaseReferences<_$QuestionDatabase, $ChapterTableTable, DriftChapter>,
      ),
      DriftChapter,
      PrefetchHooks Function()
    >;
typedef $$QuestionTableTableCreateCompanionBuilder =
    QuestionTableCompanion Function({
      required String chapterId,
      required QuestionCategory category,
      required Map<String, dynamic> data,
      Value<int> rowid,
    });
typedef $$QuestionTableTableUpdateCompanionBuilder =
    QuestionTableCompanion Function({
      Value<String> chapterId,
      Value<QuestionCategory> category,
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

  ColumnWithTypeConverterFilters<QuestionCategory, QuestionCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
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

  GeneratedColumnWithTypeConverter<QuestionCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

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
                Value<QuestionCategory> category = const Value.absent(),
                Value<Map<String, dynamic>> data = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionTableCompanion(
                chapterId: chapterId,
                category: category,
                data: data,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String chapterId,
                required QuestionCategory category,
                required Map<String, dynamic> data,
                Value<int> rowid = const Value.absent(),
              }) => QuestionTableCompanion.insert(
                chapterId: chapterId,
                category: category,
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
  $$ChapterTableTableTableManager get chapterTable =>
      $$ChapterTableTableTableManager(_db, _db.chapterTable);
  $$QuestionTableTableTableManager get questionTable =>
      $$QuestionTableTableTableManager(_db, _db.questionTable);
}
