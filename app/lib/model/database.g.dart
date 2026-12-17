// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $GradeTableTable extends GradeTable with TableInfo<$GradeTableTable, DriftGrade> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GradeTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Map<String, dynamic>>($GradeTableTable.$converterdata);
  @override
  List<GeneratedColumn> get $columns => [id, data];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grade_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DriftGrade> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DriftGrade map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DriftGrade(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      data: $GradeTableTable.$converterdata.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data'],
        )!,
      ),
    );
  }

  @override
  $GradeTableTable createAlias(String alias) {
    return $GradeTableTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, dynamic>, String> $converterdata = const JsonMapConverter();
}

class DriftGrade extends DataClass implements Insertable<DriftGrade> {
  /// There is only one offline grade at a time.
  final int id;

  /// The grade metadata, in the format of the question bank.
  final Map<String, dynamic> data;
  const DriftGrade({required this.id, required this.data});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['data'] = Variable<String>(
        $GradeTableTable.$converterdata.toSql(data),
      );
    }
    return map;
  }

  GradeTableCompanion toCompanion(bool nullToAbsent) {
    return GradeTableCompanion(id: Value(id), data: Value(data));
  }

  factory DriftGrade.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DriftGrade(
      id: serializer.fromJson<int>(json['id']),
      data: serializer.fromJson<Map<String, dynamic>>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'data': serializer.toJson<Map<String, dynamic>>(data),
    };
  }

  DriftGrade copyWith({int? id, Map<String, dynamic>? data}) => DriftGrade(id: id ?? this.id, data: data ?? this.data);
  DriftGrade copyWithCompanion(GradeTableCompanion data) {
    return DriftGrade(
      id: data.id.present ? data.id.value : this.id,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DriftGrade(')
          ..write('id: $id, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, data);
  @override
  bool operator ==(Object other) => identical(this, other) || (other is DriftGrade && other.id == this.id && other.data == this.data);
}

class GradeTableCompanion extends UpdateCompanion<DriftGrade> {
  final Value<int> id;
  final Value<Map<String, dynamic>> data;
  const GradeTableCompanion({
    this.id = const Value.absent(),
    this.data = const Value.absent(),
  });
  GradeTableCompanion.insert({
    this.id = const Value.absent(),
    required Map<String, dynamic> data,
  }) : data = Value(data);
  static Insertable<DriftGrade> custom({
    Expression<int>? id,
    Expression<String>? data,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (data != null) 'data': data,
    });
  }

  GradeTableCompanion copyWith({
    Value<int>? id,
    Value<Map<String, dynamic>>? data,
  }) {
    return GradeTableCompanion(id: id ?? this.id, data: data ?? this.data);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(
        $GradeTableTable.$converterdata.toSql(data.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GradeTableCompanion(')
          ..write('id: $id, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }
}

class $ChapterTableTable extends ChapterTable with TableInfo<$ChapterTableTable, DriftChapter> {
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
      description: description == null && nullToAbsent ? const Value.absent() : Value(description),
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
      description: data.description.present ? data.description.value : this.description,
      questionCount: data.questionCount.present ? data.questionCount.value : this.questionCount,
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

class $QuestionTableTable extends QuestionTable with TableInfo<$QuestionTableTable, DriftQuestion> {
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
  late final GeneratedColumnWithTypeConverter<QuestionCategory, String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<QuestionCategory>($QuestionTableTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> data = GeneratedColumn<String>(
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

  static JsonTypeConverter2<QuestionCategory, String, String> $convertercategory = const EnumNameConverter<QuestionCategory>(
    QuestionCategory.values,
  );
  static TypeConverter<Map<String, dynamic>, String> $converterdata = const JsonMapConverter();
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
  bool operator ==(Object other) => identical(this, other) || (other is DriftQuestion && other.chapterId == this.chapterId && other.category == this.category && other.data == this.data);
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

class $MemorizationLevelTableTable extends MemorizationLevelTable with TableInfo<$MemorizationLevelTableTable, DriftMemorizationLevel> {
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
  static const VerificationMeta _newRevisionDueDateMeta = const VerificationMeta('newRevisionDueDate');
  @override
  late final GeneratedColumn<DateTime> newRevisionDueDate = GeneratedColumn<DateTime>(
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

class DriftMemorizationLevel extends DataClass implements Insertable<DriftMemorizationLevel> {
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
      newRevisionDueDate: data.newRevisionDueDate.present ? data.newRevisionDueDate.value : this.newRevisionDueDate,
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
  bool operator ==(Object other) => identical(this, other) || (other is DriftMemorizationLevel && other.gradeId == this.gradeId && other.chapterId == this.chapterId && other.newRevisionDueDate == this.newRevisionDueDate);
}

class MemorizationLevelTableCompanion extends UpdateCompanion<DriftMemorizationLevel> {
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
      if (newRevisionDueDate != null) 'new_revision_due_date': newRevisionDueDate,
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

class $CustomDeckTableTable extends CustomDeckTable with TableInfo<$CustomDeckTableTable, DriftCustomDeck> {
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

  DriftCustomDeck copyWith({int? id, String? name, DateTime? createdAt}) => DriftCustomDeck(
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
  bool operator ==(Object other) => identical(this, other) || (other is DriftCustomDeck && other.id == this.id && other.name == this.name && other.createdAt == this.createdAt);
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

class $CustomQuestionTableTable extends CustomQuestionTable with TableInfo<$CustomQuestionTableTable, DriftCustomQuestion> {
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
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> data =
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

  static TypeConverter<Map<String, dynamic>, String> $converterdata = const JsonMapConverter();
}

class DriftCustomQuestion extends DataClass implements Insertable<DriftCustomQuestion> {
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
  bool operator ==(Object other) => identical(this, other) || (other is DriftCustomQuestion && other.id == this.id && other.deckId == this.deckId && other.data == this.data && other.createdAt == this.createdAt);
}

class CustomQuestionTableCompanion extends UpdateCompanion<DriftCustomQuestion> {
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $GradeTableTable gradeTable = $GradeTableTable(this);
  late final $ChapterTableTable chapterTable = $ChapterTableTable(this);
  late final $QuestionTableTable questionTable = $QuestionTableTable(this);
  late final $MemorizationLevelTableTable memorizationLevelTable = $MemorizationLevelTableTable(this);
  late final $CustomDeckTableTable customDeckTable = $CustomDeckTableTable(
    this,
  );
  late final $CustomQuestionTableTable customQuestionTable = $CustomQuestionTableTable(this);
  late final QuestionDao questionDao = QuestionDao(this as AppDatabase);
  late final MemorizationLevelDao memorizationLevelDao = MemorizationLevelDao(
    this as AppDatabase,
  );
  late final CustomQuestionDao customQuestionDao = CustomQuestionDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    gradeTable,
    chapterTable,
    questionTable,
    memorizationLevelTable,
    customDeckTable,
    customQuestionTable,
  ];
}

typedef $$GradeTableTableCreateCompanionBuilder = GradeTableCompanion Function({
  Value<int> id,
  required Map<String, dynamic> data,
});
typedef $$GradeTableTableUpdateCompanionBuilder = GradeTableCompanion Function({
  Value<int> id,
  Value<Map<String, dynamic>> data,
});

class $$GradeTableTableFilterComposer extends Composer<_$AppDatabase, $GradeTableTable> {
  $$GradeTableTableFilterComposer({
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

  ColumnWithTypeConverterFilters<Map<String, dynamic>, Map<String, dynamic>, String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$GradeTableTableOrderingComposer extends Composer<_$AppDatabase, $GradeTableTable> {
  $$GradeTableTableOrderingComposer({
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

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GradeTableTableAnnotationComposer extends Composer<_$AppDatabase, $GradeTableTable> {
  $$GradeTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get data => $composableBuilder(column: $table.data, builder: (column) => column);
}

class $$GradeTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GradeTableTable,
          DriftGrade,
          $$GradeTableTableFilterComposer,
          $$GradeTableTableOrderingComposer,
          $$GradeTableTableAnnotationComposer,
          $$GradeTableTableCreateCompanionBuilder,
          $$GradeTableTableUpdateCompanionBuilder,
          (
            DriftGrade,
            BaseReferences<_$AppDatabase, $GradeTableTable, DriftGrade>,
          ),
          DriftGrade,
          PrefetchHooks Function()
        > {
  $$GradeTableTableTableManager(_$AppDatabase db, $GradeTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$GradeTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$GradeTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$GradeTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<Map<String, dynamic>> data = const Value.absent(),
          }) => GradeTableCompanion(id: id, data: data),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required Map<String, dynamic> data,
          }) => GradeTableCompanion.insert(id: id, data: data),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GradeTableTable, DriftGrade>(table),
                  BaseReferences<_$AppDatabase, $GradeTableTable, DriftGrade>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GradeTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GradeTableTable,
      DriftGrade,
      $$GradeTableTableFilterComposer,
      $$GradeTableTableOrderingComposer,
      $$GradeTableTableAnnotationComposer,
      $$GradeTableTableCreateCompanionBuilder,
      $$GradeTableTableUpdateCompanionBuilder,
      (DriftGrade, BaseReferences<_$AppDatabase, $GradeTableTable, DriftGrade>),
      DriftGrade,
      PrefetchHooks Function()
    >;
typedef $$ChapterTableTableCreateCompanionBuilder = ChapterTableCompanion Function({
  required String gradeId,
  required String id,
  required String name,
  required int icon,
  Value<String?> description,
  required int questionCount,
  required int position,
  Value<int> rowid,
});
typedef $$ChapterTableTableUpdateCompanionBuilder = ChapterTableCompanion Function({
  Value<String> gradeId,
  Value<String> id,
  Value<String> name,
  Value<int> icon,
  Value<String?> description,
  Value<int> questionCount,
  Value<int> position,
  Value<int> rowid,
});

class $$ChapterTableTableFilterComposer extends Composer<_$AppDatabase, $ChapterTableTable> {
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

class $$ChapterTableTableOrderingComposer extends Composer<_$AppDatabase, $ChapterTableTable> {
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

class $$ChapterTableTableAnnotationComposer extends Composer<_$AppDatabase, $ChapterTableTable> {
  $$ChapterTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gradeId => $composableBuilder(column: $table.gradeId, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get icon => $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position => $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$ChapterTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChapterTableTable,
          DriftChapter,
          $$ChapterTableTableFilterComposer,
          $$ChapterTableTableOrderingComposer,
          $$ChapterTableTableAnnotationComposer,
          $$ChapterTableTableCreateCompanionBuilder,
          $$ChapterTableTableUpdateCompanionBuilder,
          (
            DriftChapter,
            BaseReferences<_$AppDatabase, $ChapterTableTable, DriftChapter>,
          ),
          DriftChapter,
          PrefetchHooks Function()
        > {
  $$ChapterTableTableTableManager(_$AppDatabase db, $ChapterTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ChapterTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ChapterTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ChapterTableTableAnnotationComposer($db: db, $table: table),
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
                  BaseReferences<_$AppDatabase, $ChapterTableTable, DriftChapter>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChapterTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChapterTableTable,
      DriftChapter,
      $$ChapterTableTableFilterComposer,
      $$ChapterTableTableOrderingComposer,
      $$ChapterTableTableAnnotationComposer,
      $$ChapterTableTableCreateCompanionBuilder,
      $$ChapterTableTableUpdateCompanionBuilder,
      (
        DriftChapter,
        BaseReferences<_$AppDatabase, $ChapterTableTable, DriftChapter>,
      ),
      DriftChapter,
      PrefetchHooks Function()
    >;
typedef $$QuestionTableTableCreateCompanionBuilder = QuestionTableCompanion Function({
  required String chapterId,
  required QuestionCategory category,
  required Map<String, dynamic> data,
  Value<int> rowid,
});
typedef $$QuestionTableTableUpdateCompanionBuilder = QuestionTableCompanion Function({
  Value<String> chapterId,
  Value<QuestionCategory> category,
  Value<Map<String, dynamic>> data,
  Value<int> rowid,
});

class $$QuestionTableTableFilterComposer extends Composer<_$AppDatabase, $QuestionTableTable> {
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

  ColumnWithTypeConverterFilters<QuestionCategory, QuestionCategory, String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Map<String, dynamic>, Map<String, dynamic>, String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$QuestionTableTableOrderingComposer extends Composer<_$AppDatabase, $QuestionTableTable> {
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

class $$QuestionTableTableAnnotationComposer extends Composer<_$AppDatabase, $QuestionTableTable> {
  $$QuestionTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chapterId => $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<QuestionCategory, String> get category => $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get data => $composableBuilder(column: $table.data, builder: (column) => column);
}

class $$QuestionTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionTableTable,
          DriftQuestion,
          $$QuestionTableTableFilterComposer,
          $$QuestionTableTableOrderingComposer,
          $$QuestionTableTableAnnotationComposer,
          $$QuestionTableTableCreateCompanionBuilder,
          $$QuestionTableTableUpdateCompanionBuilder,
          (
            DriftQuestion,
            BaseReferences<_$AppDatabase, $QuestionTableTable, DriftQuestion>,
          ),
          DriftQuestion,
          PrefetchHooks Function()
        > {
  $$QuestionTableTableTableManager(_$AppDatabase db, $QuestionTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$QuestionTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$QuestionTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$QuestionTableTableAnnotationComposer($db: db, $table: table),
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
                  BaseReferences<_$AppDatabase, $QuestionTableTable, DriftQuestion>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuestionTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionTableTable,
      DriftQuestion,
      $$QuestionTableTableFilterComposer,
      $$QuestionTableTableOrderingComposer,
      $$QuestionTableTableAnnotationComposer,
      $$QuestionTableTableCreateCompanionBuilder,
      $$QuestionTableTableUpdateCompanionBuilder,
      (
        DriftQuestion,
        BaseReferences<_$AppDatabase, $QuestionTableTable, DriftQuestion>,
      ),
      DriftQuestion,
      PrefetchHooks Function()
    >;
typedef $$MemorizationLevelTableTableCreateCompanionBuilder = MemorizationLevelTableCompanion Function({
  required String gradeId,
  required String chapterId,
  required DateTime newRevisionDueDate,
  Value<int> rowid,
});
typedef $$MemorizationLevelTableTableUpdateCompanionBuilder = MemorizationLevelTableCompanion Function({
  Value<String> gradeId,
  Value<String> chapterId,
  Value<DateTime> newRevisionDueDate,
  Value<int> rowid,
});

class $$MemorizationLevelTableTableFilterComposer extends Composer<_$AppDatabase, $MemorizationLevelTableTable> {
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

class $$MemorizationLevelTableTableOrderingComposer extends Composer<_$AppDatabase, $MemorizationLevelTableTable> {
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

class $$MemorizationLevelTableTableAnnotationComposer extends Composer<_$AppDatabase, $MemorizationLevelTableTable> {
  $$MemorizationLevelTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gradeId => $composableBuilder(column: $table.gradeId, builder: (column) => column);

  GeneratedColumn<String> get chapterId => $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<DateTime> get newRevisionDueDate => $composableBuilder(
    column: $table.newRevisionDueDate,
    builder: (column) => column,
  );
}

class $$MemorizationLevelTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemorizationLevelTableTable,
          DriftMemorizationLevel,
          $$MemorizationLevelTableTableFilterComposer,
          $$MemorizationLevelTableTableOrderingComposer,
          $$MemorizationLevelTableTableAnnotationComposer,
          $$MemorizationLevelTableTableCreateCompanionBuilder,
          $$MemorizationLevelTableTableUpdateCompanionBuilder,
          (
            DriftMemorizationLevel,
            BaseReferences<_$AppDatabase, $MemorizationLevelTableTable, DriftMemorizationLevel>,
          ),
          DriftMemorizationLevel,
          PrefetchHooks Function()
        > {
  $$MemorizationLevelTableTableTableManager(
    _$AppDatabase db,
    $MemorizationLevelTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MemorizationLevelTableTableFilterComposer(
            $db: db,
            $table: table,
          ),
          createOrderingComposer: () => $$MemorizationLevelTableTableOrderingComposer(
            $db: db,
            $table: table,
          ),
          createComputedFieldComposer: () => $$MemorizationLevelTableTableAnnotationComposer(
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
                  e.readTable<$MemorizationLevelTableTable, DriftMemorizationLevel>(table),
                  BaseReferences<_$AppDatabase, $MemorizationLevelTableTable, DriftMemorizationLevel>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemorizationLevelTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemorizationLevelTableTable,
      DriftMemorizationLevel,
      $$MemorizationLevelTableTableFilterComposer,
      $$MemorizationLevelTableTableOrderingComposer,
      $$MemorizationLevelTableTableAnnotationComposer,
      $$MemorizationLevelTableTableCreateCompanionBuilder,
      $$MemorizationLevelTableTableUpdateCompanionBuilder,
      (
        DriftMemorizationLevel,
        BaseReferences<_$AppDatabase, $MemorizationLevelTableTable, DriftMemorizationLevel>,
      ),
      DriftMemorizationLevel,
      PrefetchHooks Function()
    >;
typedef $$CustomDeckTableTableCreateCompanionBuilder = CustomDeckTableCompanion Function({
  Value<int> id,
  required String name,
  Value<DateTime> createdAt,
});
typedef $$CustomDeckTableTableUpdateCompanionBuilder = CustomDeckTableCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<DateTime> createdAt,
});

class $$CustomDeckTableTableFilterComposer extends Composer<_$AppDatabase, $CustomDeckTableTable> {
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

class $$CustomDeckTableTableOrderingComposer extends Composer<_$AppDatabase, $CustomDeckTableTable> {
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

class $$CustomDeckTableTableAnnotationComposer extends Composer<_$AppDatabase, $CustomDeckTableTable> {
  $$CustomDeckTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CustomDeckTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomDeckTableTable,
          DriftCustomDeck,
          $$CustomDeckTableTableFilterComposer,
          $$CustomDeckTableTableOrderingComposer,
          $$CustomDeckTableTableAnnotationComposer,
          $$CustomDeckTableTableCreateCompanionBuilder,
          $$CustomDeckTableTableUpdateCompanionBuilder,
          (
            DriftCustomDeck,
            BaseReferences<_$AppDatabase, $CustomDeckTableTable, DriftCustomDeck>,
          ),
          DriftCustomDeck,
          PrefetchHooks Function()
        > {
  $$CustomDeckTableTableTableManager(
    _$AppDatabase db,
    $CustomDeckTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CustomDeckTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CustomDeckTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CustomDeckTableTableAnnotationComposer($db: db, $table: table),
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
                  BaseReferences<_$AppDatabase, $CustomDeckTableTable, DriftCustomDeck>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomDeckTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomDeckTableTable,
      DriftCustomDeck,
      $$CustomDeckTableTableFilterComposer,
      $$CustomDeckTableTableOrderingComposer,
      $$CustomDeckTableTableAnnotationComposer,
      $$CustomDeckTableTableCreateCompanionBuilder,
      $$CustomDeckTableTableUpdateCompanionBuilder,
      (
        DriftCustomDeck,
        BaseReferences<_$AppDatabase, $CustomDeckTableTable, DriftCustomDeck>,
      ),
      DriftCustomDeck,
      PrefetchHooks Function()
    >;
typedef $$CustomQuestionTableTableCreateCompanionBuilder = CustomQuestionTableCompanion Function({
  Value<int> id,
  required int deckId,
  required Map<String, dynamic> data,
  Value<DateTime> createdAt,
});
typedef $$CustomQuestionTableTableUpdateCompanionBuilder = CustomQuestionTableCompanion Function({
  Value<int> id,
  Value<int> deckId,
  Value<Map<String, dynamic>> data,
  Value<DateTime> createdAt,
});

class $$CustomQuestionTableTableFilterComposer extends Composer<_$AppDatabase, $CustomQuestionTableTable> {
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

  ColumnWithTypeConverterFilters<Map<String, dynamic>, Map<String, dynamic>, String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomQuestionTableTableOrderingComposer extends Composer<_$AppDatabase, $CustomQuestionTableTable> {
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

class $$CustomQuestionTableTableAnnotationComposer extends Composer<_$AppDatabase, $CustomQuestionTableTable> {
  $$CustomQuestionTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get deckId => $composableBuilder(column: $table.deckId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get data => $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CustomQuestionTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomQuestionTableTable,
          DriftCustomQuestion,
          $$CustomQuestionTableTableFilterComposer,
          $$CustomQuestionTableTableOrderingComposer,
          $$CustomQuestionTableTableAnnotationComposer,
          $$CustomQuestionTableTableCreateCompanionBuilder,
          $$CustomQuestionTableTableUpdateCompanionBuilder,
          (
            DriftCustomQuestion,
            BaseReferences<_$AppDatabase, $CustomQuestionTableTable, DriftCustomQuestion>,
          ),
          DriftCustomQuestion,
          PrefetchHooks Function()
        > {
  $$CustomQuestionTableTableTableManager(
    _$AppDatabase db,
    $CustomQuestionTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CustomQuestionTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CustomQuestionTableTableOrderingComposer(
            $db: db,
            $table: table,
          ),
          createComputedFieldComposer: () => $$CustomQuestionTableTableAnnotationComposer(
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
                  BaseReferences<_$AppDatabase, $CustomQuestionTableTable, DriftCustomQuestion>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomQuestionTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomQuestionTableTable,
      DriftCustomQuestion,
      $$CustomQuestionTableTableFilterComposer,
      $$CustomQuestionTableTableOrderingComposer,
      $$CustomQuestionTableTableAnnotationComposer,
      $$CustomQuestionTableTableCreateCompanionBuilder,
      $$CustomQuestionTableTableUpdateCompanionBuilder,
      (
        DriftCustomQuestion,
        BaseReferences<_$AppDatabase, $CustomQuestionTableTable, DriftCustomQuestion>,
      ),
      DriftCustomQuestion,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$GradeTableTableTableManager get gradeTable => $$GradeTableTableTableManager(_db, _db.gradeTable);
  $$ChapterTableTableTableManager get chapterTable => $$ChapterTableTableTableManager(_db, _db.chapterTable);
  $$QuestionTableTableTableManager get questionTable => $$QuestionTableTableTableManager(_db, _db.questionTable);
  $$MemorizationLevelTableTableTableManager get memorizationLevelTable => $$MemorizationLevelTableTableTableManager(
    _db,
    _db.memorizationLevelTable,
  );
  $$CustomDeckTableTableTableManager get customDeckTable => $$CustomDeckTableTableTableManager(_db, _db.customDeckTable);
  $$CustomQuestionTableTableTableManager get customQuestionTable => $$CustomQuestionTableTableTableManager(_db, _db.customQuestionTable);
}
