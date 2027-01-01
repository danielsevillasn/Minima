// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ContainersTable extends Containers
    with TableInfo<$ContainersTable, ContainerItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContainersTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ContainerType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ContainerType>($ContainersTable.$convertertype);
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('folder'),
  );
  static const VerificationMeta _phaseOrTermMeta = const VerificationMeta(
    'phaseOrTerm',
  );
  @override
  late final GeneratedColumn<String> phaseOrTerm = GeneratedColumn<String>(
    'phase_or_term',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> targetDate =
      GeneratedColumn<String>(
        'target_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ContainersTable.$convertertargetDaten);
  static const VerificationMeta _notesMdMeta = const VerificationMeta(
    'notesMd',
  );
  @override
  late final GeneratedColumn<String> notesMd = GeneratedColumn<String>(
    'notes_md',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    iconKey,
    phaseOrTerm,
    targetDate,
    notesMd,
    archived,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'containers';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContainerItem> instance, {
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
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('phase_or_term')) {
      context.handle(
        _phaseOrTermMeta,
        phaseOrTerm.isAcceptableOrUnknown(
          data['phase_or_term']!,
          _phaseOrTermMeta,
        ),
      );
    }
    if (data.containsKey('notes_md')) {
      context.handle(
        _notesMdMeta,
        notesMd.isAcceptableOrUnknown(data['notes_md']!, _notesMdMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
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
  ContainerItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContainerItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $ContainersTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      phaseOrTerm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase_or_term'],
      ),
      targetDate: $ContainersTable.$convertertargetDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}target_date'],
        ),
      ),
      notesMd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes_md'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ContainersTable createAlias(String alias) {
    return $ContainersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ContainerType, String, String> $convertertype =
      const EnumNameConverter<ContainerType>(ContainerType.values);
  static TypeConverter<DateTime, String> $convertertargetDate =
      const DateOnlyConverter();
  static TypeConverter<DateTime?, String?> $convertertargetDaten =
      NullAwareTypeConverter.wrap($convertertargetDate);
}

class ContainerItem extends DataClass implements Insertable<ContainerItem> {
  final int id;
  final String name;
  final ContainerType type;
  final String iconKey;
  final String? phaseOrTerm;
  final DateTime? targetDate;
  final String notesMd;
  final bool archived;
  final DateTime createdAt;
  const ContainerItem({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    this.phaseOrTerm,
    this.targetDate,
    required this.notesMd,
    required this.archived,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<String>(
        $ContainersTable.$convertertype.toSql(type),
      );
    }
    map['icon_key'] = Variable<String>(iconKey);
    if (!nullToAbsent || phaseOrTerm != null) {
      map['phase_or_term'] = Variable<String>(phaseOrTerm);
    }
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(
        $ContainersTable.$convertertargetDaten.toSql(targetDate),
      );
    }
    map['notes_md'] = Variable<String>(notesMd);
    map['archived'] = Variable<bool>(archived);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ContainersCompanion toCompanion(bool nullToAbsent) {
    return ContainersCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      iconKey: Value(iconKey),
      phaseOrTerm: phaseOrTerm == null && nullToAbsent
          ? const Value.absent()
          : Value(phaseOrTerm),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      notesMd: Value(notesMd),
      archived: Value(archived),
      createdAt: Value(createdAt),
    );
  }

  factory ContainerItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContainerItem(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: $ContainersTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      phaseOrTerm: serializer.fromJson<String?>(json['phaseOrTerm']),
      targetDate: serializer.fromJson<DateTime?>(json['targetDate']),
      notesMd: serializer.fromJson<String>(json['notesMd']),
      archived: serializer.fromJson<bool>(json['archived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(
        $ContainersTable.$convertertype.toJson(type),
      ),
      'iconKey': serializer.toJson<String>(iconKey),
      'phaseOrTerm': serializer.toJson<String?>(phaseOrTerm),
      'targetDate': serializer.toJson<DateTime?>(targetDate),
      'notesMd': serializer.toJson<String>(notesMd),
      'archived': serializer.toJson<bool>(archived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ContainerItem copyWith({
    int? id,
    String? name,
    ContainerType? type,
    String? iconKey,
    Value<String?> phaseOrTerm = const Value.absent(),
    Value<DateTime?> targetDate = const Value.absent(),
    String? notesMd,
    bool? archived,
    DateTime? createdAt,
  }) => ContainerItem(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    iconKey: iconKey ?? this.iconKey,
    phaseOrTerm: phaseOrTerm.present ? phaseOrTerm.value : this.phaseOrTerm,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    notesMd: notesMd ?? this.notesMd,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
  );
  ContainerItem copyWithCompanion(ContainersCompanion data) {
    return ContainerItem(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      phaseOrTerm: data.phaseOrTerm.present
          ? data.phaseOrTerm.value
          : this.phaseOrTerm,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      notesMd: data.notesMd.present ? data.notesMd.value : this.notesMd,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContainerItem(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('iconKey: $iconKey, ')
          ..write('phaseOrTerm: $phaseOrTerm, ')
          ..write('targetDate: $targetDate, ')
          ..write('notesMd: $notesMd, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    iconKey,
    phaseOrTerm,
    targetDate,
    notesMd,
    archived,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContainerItem &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.iconKey == this.iconKey &&
          other.phaseOrTerm == this.phaseOrTerm &&
          other.targetDate == this.targetDate &&
          other.notesMd == this.notesMd &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt);
}

class ContainersCompanion extends UpdateCompanion<ContainerItem> {
  final Value<int> id;
  final Value<String> name;
  final Value<ContainerType> type;
  final Value<String> iconKey;
  final Value<String?> phaseOrTerm;
  final Value<DateTime?> targetDate;
  final Value<String> notesMd;
  final Value<bool> archived;
  final Value<DateTime> createdAt;
  const ContainersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.phaseOrTerm = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.notesMd = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ContainersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required ContainerType type,
    this.iconKey = const Value.absent(),
    this.phaseOrTerm = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.notesMd = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       type = Value(type);
  static Insertable<ContainerItem> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? iconKey,
    Expression<String>? phaseOrTerm,
    Expression<String>? targetDate,
    Expression<String>? notesMd,
    Expression<bool>? archived,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (iconKey != null) 'icon_key': iconKey,
      if (phaseOrTerm != null) 'phase_or_term': phaseOrTerm,
      if (targetDate != null) 'target_date': targetDate,
      if (notesMd != null) 'notes_md': notesMd,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ContainersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<ContainerType>? type,
    Value<String>? iconKey,
    Value<String?>? phaseOrTerm,
    Value<DateTime?>? targetDate,
    Value<String>? notesMd,
    Value<bool>? archived,
    Value<DateTime>? createdAt,
  }) {
    return ContainersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconKey: iconKey ?? this.iconKey,
      phaseOrTerm: phaseOrTerm ?? this.phaseOrTerm,
      targetDate: targetDate ?? this.targetDate,
      notesMd: notesMd ?? this.notesMd,
      archived: archived ?? this.archived,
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
    if (type.present) {
      map['type'] = Variable<String>(
        $ContainersTable.$convertertype.toSql(type.value),
      );
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (phaseOrTerm.present) {
      map['phase_or_term'] = Variable<String>(phaseOrTerm.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(
        $ContainersTable.$convertertargetDaten.toSql(targetDate.value),
      );
    }
    if (notesMd.present) {
      map['notes_md'] = Variable<String>(notesMd.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContainersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('iconKey: $iconKey, ')
          ..write('phaseOrTerm: $phaseOrTerm, ')
          ..write('targetDate: $targetDate, ')
          ..write('notesMd: $notesMd, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, Task> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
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
  static const VerificationMeta _importanceMeta = const VerificationMeta(
    'importance',
  );
  @override
  late final GeneratedColumn<int> importance = GeneratedColumn<int>(
    'importance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  @override
  late final GeneratedColumnWithTypeConverter<KanbanStatus, String>
  kanbanStatus = GeneratedColumn<String>(
    'kanban_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('todo'),
  ).withConverter<KanbanStatus>($TasksTable.$converterkanbanStatus);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> scheduledDate =
      GeneratedColumn<String>(
        'scheduled_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TasksTable.$converterscheduledDaten);
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _containerIdMeta = const VerificationMeta(
    'containerId',
  );
  @override
  late final GeneratedColumn<int> containerId = GeneratedColumn<int>(
    'container_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES containers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('task'),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [
    id,
    title,
    description,
    importance,
    kanbanStatus,
    scheduledDate,
    dueAt,
    containerId,
    iconKey,
    completedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Task> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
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
    if (data.containsKey('importance')) {
      context.handle(
        _importanceMeta,
        importance.isAcceptableOrUnknown(data['importance']!, _importanceMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('container_id')) {
      context.handle(
        _containerIdMeta,
        containerId.isAcceptableOrUnknown(
          data['container_id']!,
          _containerIdMeta,
        ),
      );
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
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
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      importance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}importance'],
      )!,
      kanbanStatus: $TasksTable.$converterkanbanStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kanban_status'],
        )!,
      ),
      scheduledDate: $TasksTable.$converterscheduledDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}scheduled_date'],
        ),
      ),
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      ),
      containerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}container_id'],
      ),
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }

  static TypeConverter<KanbanStatus, String> $converterkanbanStatus =
      const KanbanStatusConverter();
  static TypeConverter<DateTime, String> $converterscheduledDate =
      const DateOnlyConverter();
  static TypeConverter<DateTime?, String?> $converterscheduledDaten =
      NullAwareTypeConverter.wrap($converterscheduledDate);
}

class Task extends DataClass implements Insertable<Task> {
  final int id;
  final String title;
  final String? description;
  final int importance;
  final KanbanStatus kanbanStatus;
  final DateTime? scheduledDate;
  final DateTime? dueAt;
  final int? containerId;
  final String iconKey;
  final DateTime? completedAt;
  final DateTime createdAt;
  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.importance,
    required this.kanbanStatus,
    this.scheduledDate,
    this.dueAt,
    this.containerId,
    required this.iconKey,
    this.completedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['importance'] = Variable<int>(importance);
    {
      map['kanban_status'] = Variable<String>(
        $TasksTable.$converterkanbanStatus.toSql(kanbanStatus),
      );
    }
    if (!nullToAbsent || scheduledDate != null) {
      map['scheduled_date'] = Variable<String>(
        $TasksTable.$converterscheduledDaten.toSql(scheduledDate),
      );
    }
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<DateTime>(dueAt);
    }
    if (!nullToAbsent || containerId != null) {
      map['container_id'] = Variable<int>(containerId);
    }
    map['icon_key'] = Variable<String>(iconKey);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      importance: Value(importance),
      kanbanStatus: Value(kanbanStatus),
      scheduledDate: scheduledDate == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledDate),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      containerId: containerId == null && nullToAbsent
          ? const Value.absent()
          : Value(containerId),
      iconKey: Value(iconKey),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      createdAt: Value(createdAt),
    );
  }

  factory Task.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      importance: serializer.fromJson<int>(json['importance']),
      kanbanStatus: serializer.fromJson<KanbanStatus>(json['kanbanStatus']),
      scheduledDate: serializer.fromJson<DateTime?>(json['scheduledDate']),
      dueAt: serializer.fromJson<DateTime?>(json['dueAt']),
      containerId: serializer.fromJson<int?>(json['containerId']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'importance': serializer.toJson<int>(importance),
      'kanbanStatus': serializer.toJson<KanbanStatus>(kanbanStatus),
      'scheduledDate': serializer.toJson<DateTime?>(scheduledDate),
      'dueAt': serializer.toJson<DateTime?>(dueAt),
      'containerId': serializer.toJson<int?>(containerId),
      'iconKey': serializer.toJson<String>(iconKey),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Task copyWith({
    int? id,
    String? title,
    Value<String?> description = const Value.absent(),
    int? importance,
    KanbanStatus? kanbanStatus,
    Value<DateTime?> scheduledDate = const Value.absent(),
    Value<DateTime?> dueAt = const Value.absent(),
    Value<int?> containerId = const Value.absent(),
    String? iconKey,
    Value<DateTime?> completedAt = const Value.absent(),
    DateTime? createdAt,
  }) => Task(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    importance: importance ?? this.importance,
    kanbanStatus: kanbanStatus ?? this.kanbanStatus,
    scheduledDate: scheduledDate.present
        ? scheduledDate.value
        : this.scheduledDate,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    containerId: containerId.present ? containerId.value : this.containerId,
    iconKey: iconKey ?? this.iconKey,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      importance: data.importance.present
          ? data.importance.value
          : this.importance,
      kanbanStatus: data.kanbanStatus.present
          ? data.kanbanStatus.value
          : this.kanbanStatus,
      scheduledDate: data.scheduledDate.present
          ? data.scheduledDate.value
          : this.scheduledDate,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      containerId: data.containerId.present
          ? data.containerId.value
          : this.containerId,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('importance: $importance, ')
          ..write('kanbanStatus: $kanbanStatus, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('dueAt: $dueAt, ')
          ..write('containerId: $containerId, ')
          ..write('iconKey: $iconKey, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    importance,
    kanbanStatus,
    scheduledDate,
    dueAt,
    containerId,
    iconKey,
    completedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Task &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.importance == this.importance &&
          other.kanbanStatus == this.kanbanStatus &&
          other.scheduledDate == this.scheduledDate &&
          other.dueAt == this.dueAt &&
          other.containerId == this.containerId &&
          other.iconKey == this.iconKey &&
          other.completedAt == this.completedAt &&
          other.createdAt == this.createdAt);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> description;
  final Value<int> importance;
  final Value<KanbanStatus> kanbanStatus;
  final Value<DateTime?> scheduledDate;
  final Value<DateTime?> dueAt;
  final Value<int?> containerId;
  final Value<String> iconKey;
  final Value<DateTime?> completedAt;
  final Value<DateTime> createdAt;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.importance = const Value.absent(),
    this.kanbanStatus = const Value.absent(),
    this.scheduledDate = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.containerId = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TasksCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.importance = const Value.absent(),
    this.kanbanStatus = const Value.absent(),
    this.scheduledDate = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.containerId = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title);
  static Insertable<Task> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<int>? importance,
    Expression<String>? kanbanStatus,
    Expression<String>? scheduledDate,
    Expression<DateTime>? dueAt,
    Expression<int>? containerId,
    Expression<String>? iconKey,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (importance != null) 'importance': importance,
      if (kanbanStatus != null) 'kanban_status': kanbanStatus,
      if (scheduledDate != null) 'scheduled_date': scheduledDate,
      if (dueAt != null) 'due_at': dueAt,
      if (containerId != null) 'container_id': containerId,
      if (iconKey != null) 'icon_key': iconKey,
      if (completedAt != null) 'completed_at': completedAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TasksCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String?>? description,
    Value<int>? importance,
    Value<KanbanStatus>? kanbanStatus,
    Value<DateTime?>? scheduledDate,
    Value<DateTime?>? dueAt,
    Value<int?>? containerId,
    Value<String>? iconKey,
    Value<DateTime?>? completedAt,
    Value<DateTime>? createdAt,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      importance: importance ?? this.importance,
      kanbanStatus: kanbanStatus ?? this.kanbanStatus,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      dueAt: dueAt ?? this.dueAt,
      containerId: containerId ?? this.containerId,
      iconKey: iconKey ?? this.iconKey,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (importance.present) {
      map['importance'] = Variable<int>(importance.value);
    }
    if (kanbanStatus.present) {
      map['kanban_status'] = Variable<String>(
        $TasksTable.$converterkanbanStatus.toSql(kanbanStatus.value),
      );
    }
    if (scheduledDate.present) {
      map['scheduled_date'] = Variable<String>(
        $TasksTable.$converterscheduledDaten.toSql(scheduledDate.value),
      );
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (containerId.present) {
      map['container_id'] = Variable<int>(containerId.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('importance: $importance, ')
          ..write('kanbanStatus: $kanbanStatus, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('dueAt: $dueAt, ')
          ..write('containerId: $containerId, ')
          ..write('iconKey: $iconKey, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $HabitsTable extends Habits with TableInfo<$HabitsTable, Habit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('check'),
  );
  static const VerificationMeta _frequencyMaskMeta = const VerificationMeta(
    'frequencyMask',
  );
  @override
  late final GeneratedColumn<int> frequencyMask = GeneratedColumn<int>(
    'frequency_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(127),
  );
  static const VerificationMeta _targetCountMeta = const VerificationMeta(
    'targetCount',
  );
  @override
  late final GeneratedColumn<int> targetCount = GeneratedColumn<int>(
    'target_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<HabitTrackingMode, String>
  trackingMode = GeneratedColumn<String>(
    'tracking_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('count'),
  ).withConverter<HabitTrackingMode>($HabitsTable.$convertertrackingMode);
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  List<GeneratedColumn> get $columns => [
    id,
    title,
    iconKey,
    frequencyMask,
    targetCount,
    trackingMode,
    active,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Habit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('frequency_mask')) {
      context.handle(
        _frequencyMaskMeta,
        frequencyMask.isAcceptableOrUnknown(
          data['frequency_mask']!,
          _frequencyMaskMeta,
        ),
      );
    }
    if (data.containsKey('target_count')) {
      context.handle(
        _targetCountMeta,
        targetCount.isAcceptableOrUnknown(
          data['target_count']!,
          _targetCountMeta,
        ),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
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
  Habit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Habit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      frequencyMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frequency_mask'],
      )!,
      targetCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_count'],
      )!,
      trackingMode: $HabitsTable.$convertertrackingMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tracking_mode'],
        )!,
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $HabitsTable createAlias(String alias) {
    return $HabitsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<HabitTrackingMode, String, String>
  $convertertrackingMode = const EnumNameConverter<HabitTrackingMode>(
    HabitTrackingMode.values,
  );
}

class Habit extends DataClass implements Insertable<Habit> {
  final int id;
  final String title;
  final String iconKey;
  final int frequencyMask;
  final int targetCount;
  final HabitTrackingMode trackingMode;
  final bool active;
  final DateTime createdAt;
  const Habit({
    required this.id,
    required this.title,
    required this.iconKey,
    required this.frequencyMask,
    required this.targetCount,
    required this.trackingMode,
    required this.active,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['icon_key'] = Variable<String>(iconKey);
    map['frequency_mask'] = Variable<int>(frequencyMask);
    map['target_count'] = Variable<int>(targetCount);
    {
      map['tracking_mode'] = Variable<String>(
        $HabitsTable.$convertertrackingMode.toSql(trackingMode),
      );
    }
    map['active'] = Variable<bool>(active);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HabitsCompanion toCompanion(bool nullToAbsent) {
    return HabitsCompanion(
      id: Value(id),
      title: Value(title),
      iconKey: Value(iconKey),
      frequencyMask: Value(frequencyMask),
      targetCount: Value(targetCount),
      trackingMode: Value(trackingMode),
      active: Value(active),
      createdAt: Value(createdAt),
    );
  }

  factory Habit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Habit(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      frequencyMask: serializer.fromJson<int>(json['frequencyMask']),
      targetCount: serializer.fromJson<int>(json['targetCount']),
      trackingMode: $HabitsTable.$convertertrackingMode.fromJson(
        serializer.fromJson<String>(json['trackingMode']),
      ),
      active: serializer.fromJson<bool>(json['active']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'iconKey': serializer.toJson<String>(iconKey),
      'frequencyMask': serializer.toJson<int>(frequencyMask),
      'targetCount': serializer.toJson<int>(targetCount),
      'trackingMode': serializer.toJson<String>(
        $HabitsTable.$convertertrackingMode.toJson(trackingMode),
      ),
      'active': serializer.toJson<bool>(active),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Habit copyWith({
    int? id,
    String? title,
    String? iconKey,
    int? frequencyMask,
    int? targetCount,
    HabitTrackingMode? trackingMode,
    bool? active,
    DateTime? createdAt,
  }) => Habit(
    id: id ?? this.id,
    title: title ?? this.title,
    iconKey: iconKey ?? this.iconKey,
    frequencyMask: frequencyMask ?? this.frequencyMask,
    targetCount: targetCount ?? this.targetCount,
    trackingMode: trackingMode ?? this.trackingMode,
    active: active ?? this.active,
    createdAt: createdAt ?? this.createdAt,
  );
  Habit copyWithCompanion(HabitsCompanion data) {
    return Habit(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      frequencyMask: data.frequencyMask.present
          ? data.frequencyMask.value
          : this.frequencyMask,
      targetCount: data.targetCount.present
          ? data.targetCount.value
          : this.targetCount,
      trackingMode: data.trackingMode.present
          ? data.trackingMode.value
          : this.trackingMode,
      active: data.active.present ? data.active.value : this.active,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Habit(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('iconKey: $iconKey, ')
          ..write('frequencyMask: $frequencyMask, ')
          ..write('targetCount: $targetCount, ')
          ..write('trackingMode: $trackingMode, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    iconKey,
    frequencyMask,
    targetCount,
    trackingMode,
    active,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Habit &&
          other.id == this.id &&
          other.title == this.title &&
          other.iconKey == this.iconKey &&
          other.frequencyMask == this.frequencyMask &&
          other.targetCount == this.targetCount &&
          other.trackingMode == this.trackingMode &&
          other.active == this.active &&
          other.createdAt == this.createdAt);
}

class HabitsCompanion extends UpdateCompanion<Habit> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> iconKey;
  final Value<int> frequencyMask;
  final Value<int> targetCount;
  final Value<HabitTrackingMode> trackingMode;
  final Value<bool> active;
  final Value<DateTime> createdAt;
  const HabitsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.frequencyMask = const Value.absent(),
    this.targetCount = const Value.absent(),
    this.trackingMode = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  HabitsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.iconKey = const Value.absent(),
    this.frequencyMask = const Value.absent(),
    this.targetCount = const Value.absent(),
    this.trackingMode = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title);
  static Insertable<Habit> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? iconKey,
    Expression<int>? frequencyMask,
    Expression<int>? targetCount,
    Expression<String>? trackingMode,
    Expression<bool>? active,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (iconKey != null) 'icon_key': iconKey,
      if (frequencyMask != null) 'frequency_mask': frequencyMask,
      if (targetCount != null) 'target_count': targetCount,
      if (trackingMode != null) 'tracking_mode': trackingMode,
      if (active != null) 'active': active,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  HabitsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? iconKey,
    Value<int>? frequencyMask,
    Value<int>? targetCount,
    Value<HabitTrackingMode>? trackingMode,
    Value<bool>? active,
    Value<DateTime>? createdAt,
  }) {
    return HabitsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      iconKey: iconKey ?? this.iconKey,
      frequencyMask: frequencyMask ?? this.frequencyMask,
      targetCount: targetCount ?? this.targetCount,
      trackingMode: trackingMode ?? this.trackingMode,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (frequencyMask.present) {
      map['frequency_mask'] = Variable<int>(frequencyMask.value);
    }
    if (targetCount.present) {
      map['target_count'] = Variable<int>(targetCount.value);
    }
    if (trackingMode.present) {
      map['tracking_mode'] = Variable<String>(
        $HabitsTable.$convertertrackingMode.toSql(trackingMode.value),
      );
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('iconKey: $iconKey, ')
          ..write('frequencyMask: $frequencyMask, ')
          ..write('targetCount: $targetCount, ')
          ..write('trackingMode: $trackingMode, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $HabitLogsTable extends HabitLogs
    with TableInfo<$HabitLogsTable, HabitLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<int> habitId = GeneratedColumn<int>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES habits (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> logDate =
      GeneratedColumn<String>(
        'log_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($HabitLogsTable.$converterlogDate);
  static const VerificationMeta _completedCountMeta = const VerificationMeta(
    'completedCount',
  );
  @override
  late final GeneratedColumn<int> completedCount = GeneratedColumn<int>(
    'completed_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _elapsedSecondsMeta = const VerificationMeta(
    'elapsedSeconds',
  );
  @override
  late final GeneratedColumn<int> elapsedSeconds = GeneratedColumn<int>(
    'elapsed_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    habitId,
    logDate,
    completedCount,
    elapsedSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('completed_count')) {
      context.handle(
        _completedCountMeta,
        completedCount.isAcceptableOrUnknown(
          data['completed_count']!,
          _completedCountMeta,
        ),
      );
    }
    if (data.containsKey('elapsed_seconds')) {
      context.handle(
        _elapsedSecondsMeta,
        elapsedSeconds.isAcceptableOrUnknown(
          data['elapsed_seconds']!,
          _elapsedSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {habitId, logDate},
  ];
  @override
  HabitLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}habit_id'],
      )!,
      logDate: $HabitLogsTable.$converterlogDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}log_date'],
        )!,
      ),
      completedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_count'],
      )!,
      elapsedSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_seconds'],
      )!,
    );
  }

  @override
  $HabitLogsTable createAlias(String alias) {
    return $HabitLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterlogDate =
      const DateOnlyConverter();
}

class HabitLog extends DataClass implements Insertable<HabitLog> {
  final int id;
  final int habitId;
  final DateTime logDate;
  final int completedCount;
  final int elapsedSeconds;
  const HabitLog({
    required this.id,
    required this.habitId,
    required this.logDate,
    required this.completedCount,
    required this.elapsedSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['habit_id'] = Variable<int>(habitId);
    {
      map['log_date'] = Variable<String>(
        $HabitLogsTable.$converterlogDate.toSql(logDate),
      );
    }
    map['completed_count'] = Variable<int>(completedCount);
    map['elapsed_seconds'] = Variable<int>(elapsedSeconds);
    return map;
  }

  HabitLogsCompanion toCompanion(bool nullToAbsent) {
    return HabitLogsCompanion(
      id: Value(id),
      habitId: Value(habitId),
      logDate: Value(logDate),
      completedCount: Value(completedCount),
      elapsedSeconds: Value(elapsedSeconds),
    );
  }

  factory HabitLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitLog(
      id: serializer.fromJson<int>(json['id']),
      habitId: serializer.fromJson<int>(json['habitId']),
      logDate: serializer.fromJson<DateTime>(json['logDate']),
      completedCount: serializer.fromJson<int>(json['completedCount']),
      elapsedSeconds: serializer.fromJson<int>(json['elapsedSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'habitId': serializer.toJson<int>(habitId),
      'logDate': serializer.toJson<DateTime>(logDate),
      'completedCount': serializer.toJson<int>(completedCount),
      'elapsedSeconds': serializer.toJson<int>(elapsedSeconds),
    };
  }

  HabitLog copyWith({
    int? id,
    int? habitId,
    DateTime? logDate,
    int? completedCount,
    int? elapsedSeconds,
  }) => HabitLog(
    id: id ?? this.id,
    habitId: habitId ?? this.habitId,
    logDate: logDate ?? this.logDate,
    completedCount: completedCount ?? this.completedCount,
    elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
  );
  HabitLog copyWithCompanion(HabitLogsCompanion data) {
    return HabitLog(
      id: data.id.present ? data.id.value : this.id,
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      completedCount: data.completedCount.present
          ? data.completedCount.value
          : this.completedCount,
      elapsedSeconds: data.elapsedSeconds.present
          ? data.elapsedSeconds.value
          : this.elapsedSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitLog(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('logDate: $logDate, ')
          ..write('completedCount: $completedCount, ')
          ..write('elapsedSeconds: $elapsedSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, habitId, logDate, completedCount, elapsedSeconds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitLog &&
          other.id == this.id &&
          other.habitId == this.habitId &&
          other.logDate == this.logDate &&
          other.completedCount == this.completedCount &&
          other.elapsedSeconds == this.elapsedSeconds);
}

class HabitLogsCompanion extends UpdateCompanion<HabitLog> {
  final Value<int> id;
  final Value<int> habitId;
  final Value<DateTime> logDate;
  final Value<int> completedCount;
  final Value<int> elapsedSeconds;
  const HabitLogsCompanion({
    this.id = const Value.absent(),
    this.habitId = const Value.absent(),
    this.logDate = const Value.absent(),
    this.completedCount = const Value.absent(),
    this.elapsedSeconds = const Value.absent(),
  });
  HabitLogsCompanion.insert({
    this.id = const Value.absent(),
    required int habitId,
    required DateTime logDate,
    this.completedCount = const Value.absent(),
    this.elapsedSeconds = const Value.absent(),
  }) : habitId = Value(habitId),
       logDate = Value(logDate);
  static Insertable<HabitLog> custom({
    Expression<int>? id,
    Expression<int>? habitId,
    Expression<String>? logDate,
    Expression<int>? completedCount,
    Expression<int>? elapsedSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (habitId != null) 'habit_id': habitId,
      if (logDate != null) 'log_date': logDate,
      if (completedCount != null) 'completed_count': completedCount,
      if (elapsedSeconds != null) 'elapsed_seconds': elapsedSeconds,
    });
  }

  HabitLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? habitId,
    Value<DateTime>? logDate,
    Value<int>? completedCount,
    Value<int>? elapsedSeconds,
  }) {
    return HabitLogsCompanion(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      logDate: logDate ?? this.logDate,
      completedCount: completedCount ?? this.completedCount,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (habitId.present) {
      map['habit_id'] = Variable<int>(habitId.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<String>(
        $HabitLogsTable.$converterlogDate.toSql(logDate.value),
      );
    }
    if (completedCount.present) {
      map['completed_count'] = Variable<int>(completedCount.value);
    }
    if (elapsedSeconds.present) {
      map['elapsed_seconds'] = Variable<int>(elapsedSeconds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitLogsCompanion(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('logDate: $logDate, ')
          ..write('completedCount: $completedCount, ')
          ..write('elapsedSeconds: $elapsedSeconds')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _morningReminderEnabledMeta =
      const VerificationMeta('morningReminderEnabled');
  @override
  late final GeneratedColumn<bool> morningReminderEnabled =
      GeneratedColumn<bool>(
        'morning_reminder_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("morning_reminder_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _morningReminderHourMeta =
      const VerificationMeta('morningReminderHour');
  @override
  late final GeneratedColumn<int> morningReminderHour = GeneratedColumn<int>(
    'morning_reminder_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8),
  );
  static const VerificationMeta _morningReminderMinuteMeta =
      const VerificationMeta('morningReminderMinute');
  @override
  late final GeneratedColumn<int> morningReminderMinute = GeneratedColumn<int>(
    'morning_reminder_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _streakThresholdMeta = const VerificationMeta(
    'streakThreshold',
  );
  @override
  late final GeneratedColumn<double> streakThreshold = GeneratedColumn<double>(
    'streak_threshold',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.8),
  );
  static const VerificationMeta _activeTimerHabitIdMeta =
      const VerificationMeta('activeTimerHabitId');
  @override
  late final GeneratedColumn<int> activeTimerHabitId = GeneratedColumn<int>(
    'active_timer_habit_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeTimerStartedAtMeta =
      const VerificationMeta('activeTimerStartedAt');
  @override
  late final GeneratedColumn<DateTime> activeTimerStartedAt =
      GeneratedColumn<DateTime>(
        'active_timer_started_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    morningReminderEnabled,
    morningReminderHour,
    morningReminderMinute,
    streakThreshold,
    activeTimerHabitId,
    activeTimerStartedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('morning_reminder_enabled')) {
      context.handle(
        _morningReminderEnabledMeta,
        morningReminderEnabled.isAcceptableOrUnknown(
          data['morning_reminder_enabled']!,
          _morningReminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('morning_reminder_hour')) {
      context.handle(
        _morningReminderHourMeta,
        morningReminderHour.isAcceptableOrUnknown(
          data['morning_reminder_hour']!,
          _morningReminderHourMeta,
        ),
      );
    }
    if (data.containsKey('morning_reminder_minute')) {
      context.handle(
        _morningReminderMinuteMeta,
        morningReminderMinute.isAcceptableOrUnknown(
          data['morning_reminder_minute']!,
          _morningReminderMinuteMeta,
        ),
      );
    }
    if (data.containsKey('streak_threshold')) {
      context.handle(
        _streakThresholdMeta,
        streakThreshold.isAcceptableOrUnknown(
          data['streak_threshold']!,
          _streakThresholdMeta,
        ),
      );
    }
    if (data.containsKey('active_timer_habit_id')) {
      context.handle(
        _activeTimerHabitIdMeta,
        activeTimerHabitId.isAcceptableOrUnknown(
          data['active_timer_habit_id']!,
          _activeTimerHabitIdMeta,
        ),
      );
    }
    if (data.containsKey('active_timer_started_at')) {
      context.handle(
        _activeTimerStartedAtMeta,
        activeTimerStartedAt.isAcceptableOrUnknown(
          data['active_timer_started_at']!,
          _activeTimerStartedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      morningReminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}morning_reminder_enabled'],
      )!,
      morningReminderHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}morning_reminder_hour'],
      )!,
      morningReminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}morning_reminder_minute'],
      )!,
      streakThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}streak_threshold'],
      )!,
      activeTimerHabitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_timer_habit_id'],
      ),
      activeTimerStartedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}active_timer_started_at'],
      ),
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final bool morningReminderEnabled;
  final int morningReminderHour;
  final int morningReminderMinute;
  final double streakThreshold;
  final int? activeTimerHabitId;
  final DateTime? activeTimerStartedAt;
  const AppSetting({
    required this.id,
    required this.morningReminderEnabled,
    required this.morningReminderHour,
    required this.morningReminderMinute,
    required this.streakThreshold,
    this.activeTimerHabitId,
    this.activeTimerStartedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['morning_reminder_enabled'] = Variable<bool>(morningReminderEnabled);
    map['morning_reminder_hour'] = Variable<int>(morningReminderHour);
    map['morning_reminder_minute'] = Variable<int>(morningReminderMinute);
    map['streak_threshold'] = Variable<double>(streakThreshold);
    if (!nullToAbsent || activeTimerHabitId != null) {
      map['active_timer_habit_id'] = Variable<int>(activeTimerHabitId);
    }
    if (!nullToAbsent || activeTimerStartedAt != null) {
      map['active_timer_started_at'] = Variable<DateTime>(activeTimerStartedAt);
    }
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      morningReminderEnabled: Value(morningReminderEnabled),
      morningReminderHour: Value(morningReminderHour),
      morningReminderMinute: Value(morningReminderMinute),
      streakThreshold: Value(streakThreshold),
      activeTimerHabitId: activeTimerHabitId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeTimerHabitId),
      activeTimerStartedAt: activeTimerStartedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(activeTimerStartedAt),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      morningReminderEnabled: serializer.fromJson<bool>(
        json['morningReminderEnabled'],
      ),
      morningReminderHour: serializer.fromJson<int>(
        json['morningReminderHour'],
      ),
      morningReminderMinute: serializer.fromJson<int>(
        json['morningReminderMinute'],
      ),
      streakThreshold: serializer.fromJson<double>(json['streakThreshold']),
      activeTimerHabitId: serializer.fromJson<int?>(json['activeTimerHabitId']),
      activeTimerStartedAt: serializer.fromJson<DateTime?>(
        json['activeTimerStartedAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'morningReminderEnabled': serializer.toJson<bool>(morningReminderEnabled),
      'morningReminderHour': serializer.toJson<int>(morningReminderHour),
      'morningReminderMinute': serializer.toJson<int>(morningReminderMinute),
      'streakThreshold': serializer.toJson<double>(streakThreshold),
      'activeTimerHabitId': serializer.toJson<int?>(activeTimerHabitId),
      'activeTimerStartedAt': serializer.toJson<DateTime?>(
        activeTimerStartedAt,
      ),
    };
  }

  AppSetting copyWith({
    int? id,
    bool? morningReminderEnabled,
    int? morningReminderHour,
    int? morningReminderMinute,
    double? streakThreshold,
    Value<int?> activeTimerHabitId = const Value.absent(),
    Value<DateTime?> activeTimerStartedAt = const Value.absent(),
  }) => AppSetting(
    id: id ?? this.id,
    morningReminderEnabled:
        morningReminderEnabled ?? this.morningReminderEnabled,
    morningReminderHour: morningReminderHour ?? this.morningReminderHour,
    morningReminderMinute: morningReminderMinute ?? this.morningReminderMinute,
    streakThreshold: streakThreshold ?? this.streakThreshold,
    activeTimerHabitId: activeTimerHabitId.present
        ? activeTimerHabitId.value
        : this.activeTimerHabitId,
    activeTimerStartedAt: activeTimerStartedAt.present
        ? activeTimerStartedAt.value
        : this.activeTimerStartedAt,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      morningReminderEnabled: data.morningReminderEnabled.present
          ? data.morningReminderEnabled.value
          : this.morningReminderEnabled,
      morningReminderHour: data.morningReminderHour.present
          ? data.morningReminderHour.value
          : this.morningReminderHour,
      morningReminderMinute: data.morningReminderMinute.present
          ? data.morningReminderMinute.value
          : this.morningReminderMinute,
      streakThreshold: data.streakThreshold.present
          ? data.streakThreshold.value
          : this.streakThreshold,
      activeTimerHabitId: data.activeTimerHabitId.present
          ? data.activeTimerHabitId.value
          : this.activeTimerHabitId,
      activeTimerStartedAt: data.activeTimerStartedAt.present
          ? data.activeTimerStartedAt.value
          : this.activeTimerStartedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('morningReminderEnabled: $morningReminderEnabled, ')
          ..write('morningReminderHour: $morningReminderHour, ')
          ..write('morningReminderMinute: $morningReminderMinute, ')
          ..write('streakThreshold: $streakThreshold, ')
          ..write('activeTimerHabitId: $activeTimerHabitId, ')
          ..write('activeTimerStartedAt: $activeTimerStartedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    morningReminderEnabled,
    morningReminderHour,
    morningReminderMinute,
    streakThreshold,
    activeTimerHabitId,
    activeTimerStartedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.morningReminderEnabled == this.morningReminderEnabled &&
          other.morningReminderHour == this.morningReminderHour &&
          other.morningReminderMinute == this.morningReminderMinute &&
          other.streakThreshold == this.streakThreshold &&
          other.activeTimerHabitId == this.activeTimerHabitId &&
          other.activeTimerStartedAt == this.activeTimerStartedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<bool> morningReminderEnabled;
  final Value<int> morningReminderHour;
  final Value<int> morningReminderMinute;
  final Value<double> streakThreshold;
  final Value<int?> activeTimerHabitId;
  final Value<DateTime?> activeTimerStartedAt;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.morningReminderEnabled = const Value.absent(),
    this.morningReminderHour = const Value.absent(),
    this.morningReminderMinute = const Value.absent(),
    this.streakThreshold = const Value.absent(),
    this.activeTimerHabitId = const Value.absent(),
    this.activeTimerStartedAt = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.morningReminderEnabled = const Value.absent(),
    this.morningReminderHour = const Value.absent(),
    this.morningReminderMinute = const Value.absent(),
    this.streakThreshold = const Value.absent(),
    this.activeTimerHabitId = const Value.absent(),
    this.activeTimerStartedAt = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<bool>? morningReminderEnabled,
    Expression<int>? morningReminderHour,
    Expression<int>? morningReminderMinute,
    Expression<double>? streakThreshold,
    Expression<int>? activeTimerHabitId,
    Expression<DateTime>? activeTimerStartedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (morningReminderEnabled != null)
        'morning_reminder_enabled': morningReminderEnabled,
      if (morningReminderHour != null)
        'morning_reminder_hour': morningReminderHour,
      if (morningReminderMinute != null)
        'morning_reminder_minute': morningReminderMinute,
      if (streakThreshold != null) 'streak_threshold': streakThreshold,
      if (activeTimerHabitId != null)
        'active_timer_habit_id': activeTimerHabitId,
      if (activeTimerStartedAt != null)
        'active_timer_started_at': activeTimerStartedAt,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<bool>? morningReminderEnabled,
    Value<int>? morningReminderHour,
    Value<int>? morningReminderMinute,
    Value<double>? streakThreshold,
    Value<int?>? activeTimerHabitId,
    Value<DateTime?>? activeTimerStartedAt,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      morningReminderEnabled:
          morningReminderEnabled ?? this.morningReminderEnabled,
      morningReminderHour: morningReminderHour ?? this.morningReminderHour,
      morningReminderMinute:
          morningReminderMinute ?? this.morningReminderMinute,
      streakThreshold: streakThreshold ?? this.streakThreshold,
      activeTimerHabitId: activeTimerHabitId ?? this.activeTimerHabitId,
      activeTimerStartedAt: activeTimerStartedAt ?? this.activeTimerStartedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (morningReminderEnabled.present) {
      map['morning_reminder_enabled'] = Variable<bool>(
        morningReminderEnabled.value,
      );
    }
    if (morningReminderHour.present) {
      map['morning_reminder_hour'] = Variable<int>(morningReminderHour.value);
    }
    if (morningReminderMinute.present) {
      map['morning_reminder_minute'] = Variable<int>(
        morningReminderMinute.value,
      );
    }
    if (streakThreshold.present) {
      map['streak_threshold'] = Variable<double>(streakThreshold.value);
    }
    if (activeTimerHabitId.present) {
      map['active_timer_habit_id'] = Variable<int>(activeTimerHabitId.value);
    }
    if (activeTimerStartedAt.present) {
      map['active_timer_started_at'] = Variable<DateTime>(
        activeTimerStartedAt.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('morningReminderEnabled: $morningReminderEnabled, ')
          ..write('morningReminderHour: $morningReminderHour, ')
          ..write('morningReminderMinute: $morningReminderMinute, ')
          ..write('streakThreshold: $streakThreshold, ')
          ..write('activeTimerHabitId: $activeTimerHabitId, ')
          ..write('activeTimerStartedAt: $activeTimerStartedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ContainersTable containers = $ContainersTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $HabitsTable habits = $HabitsTable(this);
  late final $HabitLogsTable habitLogs = $HabitLogsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    containers,
    tasks,
    habits,
    habitLogs,
    appSettings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'containers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tasks', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'habits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('habit_logs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ContainersTableCreateCompanionBuilder = ContainersCompanion Function({
  Value<int> id,
  required String name,
  required ContainerType type,
  Value<String> iconKey,
  Value<String?> phaseOrTerm,
  Value<DateTime?> targetDate,
  Value<String> notesMd,
  Value<bool> archived,
  Value<DateTime> createdAt,
});
typedef $$ContainersTableUpdateCompanionBuilder = ContainersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<ContainerType> type,
  Value<String> iconKey,
  Value<String?> phaseOrTerm,
  Value<DateTime?> targetDate,
  Value<String> notesMd,
  Value<bool> archived,
  Value<DateTime> createdAt,
});

final class $$ContainersTableReferences
    extends BaseReferences<_$AppDatabase, $ContainersTable, ContainerItem> {
  $$ContainersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TasksTable, List<Task>> _tasksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tasks,
    aliasName: 'containers__id__tasks__container_id',
  );

  $$TasksTableProcessedTableManager get tasksRefs {
    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.containerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ContainersTableFilterComposer
    extends Composer<_$AppDatabase, $ContainersTable> {
  $$ContainersTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ContainerType, ContainerType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phaseOrTerm => $composableBuilder(
    column: $table.phaseOrTerm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get targetDate =>
      $composableBuilder(
        column: $table.targetDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get notesMd => $composableBuilder(
    column: $table.notesMd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tasksRefs(
    Expression<bool> Function($$TasksTableFilterComposer f) f,
  ) {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.containerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContainersTableOrderingComposer
    extends Composer<_$AppDatabase, $ContainersTable> {
  $$ContainersTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phaseOrTerm => $composableBuilder(
    column: $table.phaseOrTerm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notesMd => $composableBuilder(
    column: $table.notesMd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContainersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContainersTable> {
  $$ContainersTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<ContainerType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get phaseOrTerm => $composableBuilder(
    column: $table.phaseOrTerm,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, String> get targetDate =>
      $composableBuilder(
        column: $table.targetDate,
        builder: (column) => column,
      );

  GeneratedColumn<String> get notesMd =>
      $composableBuilder(column: $table.notesMd, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> tasksRefs<T extends Object>(
    Expression<T> Function($$TasksTableAnnotationComposer a) f,
  ) {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.containerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContainersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContainersTable,
          ContainerItem,
          $$ContainersTableFilterComposer,
          $$ContainersTableOrderingComposer,
          $$ContainersTableAnnotationComposer,
          $$ContainersTableCreateCompanionBuilder,
          $$ContainersTableUpdateCompanionBuilder,
          (ContainerItem, $$ContainersTableReferences),
          ContainerItem,
          PrefetchHooks Function({bool tasksRefs})
        > {
  $$ContainersTableTableManager(_$AppDatabase db, $ContainersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContainersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContainersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContainersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<ContainerType> type = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String?> phaseOrTerm = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<String> notesMd = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ContainersCompanion(
                id: id,
                name: name,
                type: type,
                iconKey: iconKey,
                phaseOrTerm: phaseOrTerm,
                targetDate: targetDate,
                notesMd: notesMd,
                archived: archived,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required ContainerType type,
                Value<String> iconKey = const Value.absent(),
                Value<String?> phaseOrTerm = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<String> notesMd = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ContainersCompanion.insert(
                id: id,
                name: name,
                type: type,
                iconKey: iconKey,
                phaseOrTerm: phaseOrTerm,
                targetDate: targetDate,
                notesMd: notesMd,
                archived: archived,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContainersTable, ContainerItem>(table),
                  $$ContainersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tasksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (tasksRefs) db.tasks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tasksRefs)
                    await $_getPrefetchedDataByColumns<
                      ContainerItem,
                      $ContainersTable,
                      Task,
                      $TasksTable
                    >(
                      currentTable: table,
                      referencedTable: $$ContainersTableReferences
                          ._tasksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ContainersTableReferences(db, table, p0).tasksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'container_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ContainersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContainersTable,
      ContainerItem,
      $$ContainersTableFilterComposer,
      $$ContainersTableOrderingComposer,
      $$ContainersTableAnnotationComposer,
      $$ContainersTableCreateCompanionBuilder,
      $$ContainersTableUpdateCompanionBuilder,
      (ContainerItem, $$ContainersTableReferences),
      ContainerItem,
      PrefetchHooks Function({bool tasksRefs})
    >;
typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  Value<int> id,
  required String title,
  Value<String?> description,
  Value<int> importance,
  Value<KanbanStatus> kanbanStatus,
  Value<DateTime?> scheduledDate,
  Value<DateTime?> dueAt,
  Value<int?> containerId,
  Value<String> iconKey,
  Value<DateTime?> completedAt,
  Value<DateTime> createdAt,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String?> description,
  Value<int> importance,
  Value<KanbanStatus> kanbanStatus,
  Value<DateTime?> scheduledDate,
  Value<DateTime?> dueAt,
  Value<int?> containerId,
  Value<String> iconKey,
  Value<DateTime?> completedAt,
  Value<DateTime> createdAt,
});

final class $$TasksTableReferences
    extends BaseReferences<_$AppDatabase, $TasksTable, Task> {
  $$TasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContainersTable _containerIdTable(_$AppDatabase db) =>
      db.containers.createAlias('tasks__container_id__containers__id');

  $$ContainersTableProcessedTableManager? get containerId {
    final $_column = $_itemColumn<int>('container_id');
    if ($_column == null) return null;
    final manager = $$ContainersTableTableManager(
      $_db,
      $_db.containers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_containerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TasksTableFilterComposer extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<KanbanStatus, KanbanStatus, String>
  get kanbanStatus => $composableBuilder(
    column: $table.kanbanStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String>
  get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ContainersTableFilterComposer get containerId {
    final $$ContainersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableFilterComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasksTableOrderingComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kanbanStatus => $composableBuilder(
    column: $table.kanbanStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContainersTableOrderingComposer get containerId {
    final $$ContainersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableOrderingComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<KanbanStatus, String> get kanbanStatus =>
      $composableBuilder(
        column: $table.kanbanStatus,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, String> get scheduledDate =>
      $composableBuilder(
        column: $table.scheduledDate,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ContainersTableAnnotationComposer get containerId {
    final $$ContainersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableAnnotationComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasksTable,
          Task,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (Task, $$TasksTableReferences),
          Task,
          PrefetchHooks Function({bool containerId})
        > {
  $$TasksTableTableManager(_$AppDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> importance = const Value.absent(),
                Value<KanbanStatus> kanbanStatus = const Value.absent(),
                Value<DateTime?> scheduledDate = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<int?> containerId = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                title: title,
                description: description,
                importance: importance,
                kanbanStatus: kanbanStatus,
                scheduledDate: scheduledDate,
                dueAt: dueAt,
                containerId: containerId,
                iconKey: iconKey,
                completedAt: completedAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String?> description = const Value.absent(),
                Value<int> importance = const Value.absent(),
                Value<KanbanStatus> kanbanStatus = const Value.absent(),
                Value<DateTime?> scheduledDate = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<int?> containerId = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                title: title,
                description: description,
                importance: importance,
                kanbanStatus: kanbanStatus,
                scheduledDate: scheduledDate,
                dueAt: dueAt,
                containerId: containerId,
                iconKey: iconKey,
                completedAt: completedAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, Task>(table),
                  $$TasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({containerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (containerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.containerId,
                        referencedTable: $$TasksTableReferences
                            ._containerIdTable(db),
                        referencedColumn: $$TasksTableReferences
                            ._containerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasksTable,
      Task,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (Task, $$TasksTableReferences),
      Task,
      PrefetchHooks Function({bool containerId})
    >;
typedef $$HabitsTableCreateCompanionBuilder = HabitsCompanion Function({
  Value<int> id,
  required String title,
  Value<String> iconKey,
  Value<int> frequencyMask,
  Value<int> targetCount,
  Value<HabitTrackingMode> trackingMode,
  Value<bool> active,
  Value<DateTime> createdAt,
});
typedef $$HabitsTableUpdateCompanionBuilder = HabitsCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String> iconKey,
  Value<int> frequencyMask,
  Value<int> targetCount,
  Value<HabitTrackingMode> trackingMode,
  Value<bool> active,
  Value<DateTime> createdAt,
});

final class $$HabitsTableReferences
    extends BaseReferences<_$AppDatabase, $HabitsTable, Habit> {
  $$HabitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$HabitLogsTable, List<HabitLog>>
  _habitLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.habitLogs,
    aliasName: 'habits__id__habit_logs__habit_id',
  );

  $$HabitLogsTableProcessedTableManager get habitLogsRefs {
    final manager = $$HabitLogsTableTableManager(
      $_db,
      $_db.habitLogs,
    ).filter((f) => f.habitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_habitLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HabitsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frequencyMask => $composableBuilder(
    column: $table.frequencyMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<HabitTrackingMode, HabitTrackingMode, String>
  get trackingMode => $composableBuilder(
    column: $table.trackingMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> habitLogsRefs(
    Expression<bool> Function($$HabitLogsTableFilterComposer f) f,
  ) {
    final $$HabitLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.habitLogs,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitLogsTableFilterComposer(
            $db: $db,
            $table: $db.habitLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HabitsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frequencyMask => $composableBuilder(
    column: $table.frequencyMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackingMode => $composableBuilder(
    column: $table.trackingMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get frequencyMask => $composableBuilder(
    column: $table.frequencyMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<HabitTrackingMode, String>
  get trackingMode => $composableBuilder(
    column: $table.trackingMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> habitLogsRefs<T extends Object>(
    Expression<T> Function($$HabitLogsTableAnnotationComposer a) f,
  ) {
    final $$HabitLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.habitLogs,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.habitLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HabitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitsTable,
          Habit,
          $$HabitsTableFilterComposer,
          $$HabitsTableOrderingComposer,
          $$HabitsTableAnnotationComposer,
          $$HabitsTableCreateCompanionBuilder,
          $$HabitsTableUpdateCompanionBuilder,
          (Habit, $$HabitsTableReferences),
          Habit,
          PrefetchHooks Function({bool habitLogsRefs})
        > {
  $$HabitsTableTableManager(_$AppDatabase db, $HabitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<int> frequencyMask = const Value.absent(),
                Value<int> targetCount = const Value.absent(),
                Value<HabitTrackingMode> trackingMode = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => HabitsCompanion(
                id: id,
                title: title,
                iconKey: iconKey,
                frequencyMask: frequencyMask,
                targetCount: targetCount,
                trackingMode: trackingMode,
                active: active,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String> iconKey = const Value.absent(),
                Value<int> frequencyMask = const Value.absent(),
                Value<int> targetCount = const Value.absent(),
                Value<HabitTrackingMode> trackingMode = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => HabitsCompanion.insert(
                id: id,
                title: title,
                iconKey: iconKey,
                frequencyMask: frequencyMask,
                targetCount: targetCount,
                trackingMode: trackingMode,
                active: active,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HabitsTable, Habit>(table),
                  $$HabitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({habitLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (habitLogsRefs) db.habitLogs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (habitLogsRefs)
                    await $_getPrefetchedDataByColumns<
                      Habit,
                      $HabitsTable,
                      HabitLog,
                      $HabitLogsTable
                    >(
                      currentTable: table,
                      referencedTable: $$HabitsTableReferences
                          ._habitLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$HabitsTableReferences(db, table, p0).habitLogsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'habit_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$HabitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitsTable,
      Habit,
      $$HabitsTableFilterComposer,
      $$HabitsTableOrderingComposer,
      $$HabitsTableAnnotationComposer,
      $$HabitsTableCreateCompanionBuilder,
      $$HabitsTableUpdateCompanionBuilder,
      (Habit, $$HabitsTableReferences),
      Habit,
      PrefetchHooks Function({bool habitLogsRefs})
    >;
typedef $$HabitLogsTableCreateCompanionBuilder = HabitLogsCompanion Function({
  Value<int> id,
  required int habitId,
  required DateTime logDate,
  Value<int> completedCount,
  Value<int> elapsedSeconds,
});
typedef $$HabitLogsTableUpdateCompanionBuilder = HabitLogsCompanion Function({
  Value<int> id,
  Value<int> habitId,
  Value<DateTime> logDate,
  Value<int> completedCount,
  Value<int> elapsedSeconds,
});

final class $$HabitLogsTableReferences
    extends BaseReferences<_$AppDatabase, $HabitLogsTable, HabitLog> {
  $$HabitLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $HabitsTable _habitIdTable(_$AppDatabase db) =>
      db.habits.createAlias('habit_logs__habit_id__habits__id');

  $$HabitsTableProcessedTableManager get habitId {
    final $_column = $_itemColumn<int>('habit_id')!;

    final manager = $$HabitsTableTableManager(
      $_db,
      $_db.habits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_habitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HabitLogsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitLogsTable> {
  $$HabitLogsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get logDate =>
      $composableBuilder(
        column: $table.logDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get completedCount => $composableBuilder(
    column: $table.completedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedSeconds => $composableBuilder(
    column: $table.elapsedSeconds,
    builder: (column) => ColumnFilters(column),
  );

  $$HabitsTableFilterComposer get habitId {
    final $$HabitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableFilterComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitLogsTable> {
  $$HabitLogsTableOrderingComposer({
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

  ColumnOrderings<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedCount => $composableBuilder(
    column: $table.completedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedSeconds => $composableBuilder(
    column: $table.elapsedSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  $$HabitsTableOrderingComposer get habitId {
    final $$HabitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableOrderingComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitLogsTable> {
  $$HabitLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<int> get completedCount => $composableBuilder(
    column: $table.completedCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get elapsedSeconds => $composableBuilder(
    column: $table.elapsedSeconds,
    builder: (column) => column,
  );

  $$HabitsTableAnnotationComposer get habitId {
    final $$HabitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableAnnotationComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitLogsTable,
          HabitLog,
          $$HabitLogsTableFilterComposer,
          $$HabitLogsTableOrderingComposer,
          $$HabitLogsTableAnnotationComposer,
          $$HabitLogsTableCreateCompanionBuilder,
          $$HabitLogsTableUpdateCompanionBuilder,
          (HabitLog, $$HabitLogsTableReferences),
          HabitLog,
          PrefetchHooks Function({bool habitId})
        > {
  $$HabitLogsTableTableManager(_$AppDatabase db, $HabitLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> habitId = const Value.absent(),
                Value<DateTime> logDate = const Value.absent(),
                Value<int> completedCount = const Value.absent(),
                Value<int> elapsedSeconds = const Value.absent(),
              }) => HabitLogsCompanion(
                id: id,
                habitId: habitId,
                logDate: logDate,
                completedCount: completedCount,
                elapsedSeconds: elapsedSeconds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int habitId,
                required DateTime logDate,
                Value<int> completedCount = const Value.absent(),
                Value<int> elapsedSeconds = const Value.absent(),
              }) => HabitLogsCompanion.insert(
                id: id,
                habitId: habitId,
                logDate: logDate,
                completedCount: completedCount,
                elapsedSeconds: elapsedSeconds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HabitLogsTable, HabitLog>(table),
                  $$HabitLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({habitId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (habitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.habitId,
                        referencedTable: $$HabitLogsTableReferences
                            ._habitIdTable(db),
                        referencedColumn: $$HabitLogsTableReferences
                            ._habitIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HabitLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitLogsTable,
      HabitLog,
      $$HabitLogsTableFilterComposer,
      $$HabitLogsTableOrderingComposer,
      $$HabitLogsTableAnnotationComposer,
      $$HabitLogsTableCreateCompanionBuilder,
      $$HabitLogsTableUpdateCompanionBuilder,
      (HabitLog, $$HabitLogsTableReferences),
      HabitLog,
      PrefetchHooks Function({bool habitId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<bool> morningReminderEnabled,
      Value<int> morningReminderHour,
      Value<int> morningReminderMinute,
      Value<double> streakThreshold,
      Value<int?> activeTimerHabitId,
      Value<DateTime?> activeTimerStartedAt,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<bool> morningReminderEnabled,
      Value<int> morningReminderHour,
      Value<int> morningReminderMinute,
      Value<double> streakThreshold,
      Value<int?> activeTimerHabitId,
      Value<DateTime?> activeTimerStartedAt,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<bool> get morningReminderEnabled => $composableBuilder(
    column: $table.morningReminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get morningReminderHour => $composableBuilder(
    column: $table.morningReminderHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get morningReminderMinute => $composableBuilder(
    column: $table.morningReminderMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get streakThreshold => $composableBuilder(
    column: $table.streakThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeTimerHabitId => $composableBuilder(
    column: $table.activeTimerHabitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get activeTimerStartedAt => $composableBuilder(
    column: $table.activeTimerStartedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<bool> get morningReminderEnabled => $composableBuilder(
    column: $table.morningReminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get morningReminderHour => $composableBuilder(
    column: $table.morningReminderHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get morningReminderMinute => $composableBuilder(
    column: $table.morningReminderMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get streakThreshold => $composableBuilder(
    column: $table.streakThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeTimerHabitId => $composableBuilder(
    column: $table.activeTimerHabitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get activeTimerStartedAt => $composableBuilder(
    column: $table.activeTimerStartedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get morningReminderEnabled => $composableBuilder(
    column: $table.morningReminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get morningReminderHour => $composableBuilder(
    column: $table.morningReminderHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get morningReminderMinute => $composableBuilder(
    column: $table.morningReminderMinute,
    builder: (column) => column,
  );

  GeneratedColumn<double> get streakThreshold => $composableBuilder(
    column: $table.streakThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeTimerHabitId => $composableBuilder(
    column: $table.activeTimerHabitId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get activeTimerStartedAt => $composableBuilder(
    column: $table.activeTimerStartedAt,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> morningReminderEnabled = const Value.absent(),
                Value<int> morningReminderHour = const Value.absent(),
                Value<int> morningReminderMinute = const Value.absent(),
                Value<double> streakThreshold = const Value.absent(),
                Value<int?> activeTimerHabitId = const Value.absent(),
                Value<DateTime?> activeTimerStartedAt = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                morningReminderEnabled: morningReminderEnabled,
                morningReminderHour: morningReminderHour,
                morningReminderMinute: morningReminderMinute,
                streakThreshold: streakThreshold,
                activeTimerHabitId: activeTimerHabitId,
                activeTimerStartedAt: activeTimerStartedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> morningReminderEnabled = const Value.absent(),
                Value<int> morningReminderHour = const Value.absent(),
                Value<int> morningReminderMinute = const Value.absent(),
                Value<double> streakThreshold = const Value.absent(),
                Value<int?> activeTimerHabitId = const Value.absent(),
                Value<DateTime?> activeTimerStartedAt = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                morningReminderEnabled: morningReminderEnabled,
                morningReminderHour: morningReminderHour,
                morningReminderMinute: morningReminderMinute,
                streakThreshold: streakThreshold,
                activeTimerHabitId: activeTimerHabitId,
                activeTimerStartedAt: activeTimerStartedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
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

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ContainersTableTableManager get containers =>
      $$ContainersTableTableManager(_db, _db.containers);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$HabitsTableTableManager get habits =>
      $$HabitsTableTableManager(_db, _db.habits);
  $$HabitLogsTableTableManager get habitLogs =>
      $$HabitLogsTableTableManager(_db, _db.habitLogs);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
