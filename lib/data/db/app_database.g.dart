// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PlayerCharactersTable extends PlayerCharacters
    with TableInfo<$PlayerCharactersTable, PlayerCharacter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerCharactersTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 30,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarIdMeta = const VerificationMeta(
    'avatarId',
  );
  @override
  late final GeneratedColumn<int> avatarId = GeneratedColumn<int>(
    'avatar_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, avatarId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'characters';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerCharacter> instance, {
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
    if (data.containsKey('avatar_id')) {
      context.handle(
        _avatarIdMeta,
        avatarId.isAcceptableOrUnknown(data['avatar_id']!, _avatarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_avatarIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerCharacter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerCharacter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      avatarId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avatar_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlayerCharactersTable createAlias(String alias) {
    return $PlayerCharactersTable(attachedDatabase, alias);
  }
}

class PlayerCharacter extends DataClass implements Insertable<PlayerCharacter> {
  final int id;
  final String name;
  final int avatarId;
  final DateTime createdAt;
  const PlayerCharacter({
    required this.id,
    required this.name,
    required this.avatarId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['avatar_id'] = Variable<int>(avatarId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlayerCharactersCompanion toCompanion(bool nullToAbsent) {
    return PlayerCharactersCompanion(
      id: Value(id),
      name: Value(name),
      avatarId: Value(avatarId),
      createdAt: Value(createdAt),
    );
  }

  factory PlayerCharacter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerCharacter(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      avatarId: serializer.fromJson<int>(json['avatarId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'avatarId': serializer.toJson<int>(avatarId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PlayerCharacter copyWith({
    int? id,
    String? name,
    int? avatarId,
    DateTime? createdAt,
  }) => PlayerCharacter(
    id: id ?? this.id,
    name: name ?? this.name,
    avatarId: avatarId ?? this.avatarId,
    createdAt: createdAt ?? this.createdAt,
  );
  PlayerCharacter copyWithCompanion(PlayerCharactersCompanion data) {
    return PlayerCharacter(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      avatarId: data.avatarId.present ? data.avatarId.value : this.avatarId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerCharacter(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatarId: $avatarId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, avatarId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerCharacter &&
          other.id == this.id &&
          other.name == this.name &&
          other.avatarId == this.avatarId &&
          other.createdAt == this.createdAt);
}

class PlayerCharactersCompanion extends UpdateCompanion<PlayerCharacter> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> avatarId;
  final Value<DateTime> createdAt;
  const PlayerCharactersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatarId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PlayerCharactersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int avatarId,
    required DateTime createdAt,
  }) : name = Value(name),
       avatarId = Value(avatarId),
       createdAt = Value(createdAt);
  static Insertable<PlayerCharacter> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? avatarId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (avatarId != null) 'avatar_id': avatarId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PlayerCharactersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? avatarId,
    Value<DateTime>? createdAt,
  }) {
    return PlayerCharactersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarId: avatarId ?? this.avatarId,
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
    if (avatarId.present) {
      map['avatar_id'] = Variable<int>(avatarId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerCharactersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatarId: $avatarId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $StatsTable extends Stats with TableInfo<$StatsTable, Stat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _statKeyMeta = const VerificationMeta(
    'statKey',
  );
  @override
  late final GeneratedColumn<String> statKey = GeneratedColumn<String>(
    'stat_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalXpMeta = const VerificationMeta(
    'totalXp',
  );
  @override
  late final GeneratedColumn<int> totalXp = GeneratedColumn<int>(
    'total_xp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [statKey, totalXp, level];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<Stat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('stat_key')) {
      context.handle(
        _statKeyMeta,
        statKey.isAcceptableOrUnknown(data['stat_key']!, _statKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_statKeyMeta);
    }
    if (data.containsKey('total_xp')) {
      context.handle(
        _totalXpMeta,
        totalXp.isAcceptableOrUnknown(data['total_xp']!, _totalXpMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {statKey};
  @override
  Stat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Stat(
      statKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stat_key'],
      )!,
      totalXp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_xp'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
    );
  }

  @override
  $StatsTable createAlias(String alias) {
    return $StatsTable(attachedDatabase, alias);
  }
}

class Stat extends DataClass implements Insertable<Stat> {
  final String statKey;
  final int totalXp;
  final int level;
  const Stat({
    required this.statKey,
    required this.totalXp,
    required this.level,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['stat_key'] = Variable<String>(statKey);
    map['total_xp'] = Variable<int>(totalXp);
    map['level'] = Variable<int>(level);
    return map;
  }

  StatsCompanion toCompanion(bool nullToAbsent) {
    return StatsCompanion(
      statKey: Value(statKey),
      totalXp: Value(totalXp),
      level: Value(level),
    );
  }

  factory Stat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Stat(
      statKey: serializer.fromJson<String>(json['statKey']),
      totalXp: serializer.fromJson<int>(json['totalXp']),
      level: serializer.fromJson<int>(json['level']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'statKey': serializer.toJson<String>(statKey),
      'totalXp': serializer.toJson<int>(totalXp),
      'level': serializer.toJson<int>(level),
    };
  }

  Stat copyWith({String? statKey, int? totalXp, int? level}) => Stat(
    statKey: statKey ?? this.statKey,
    totalXp: totalXp ?? this.totalXp,
    level: level ?? this.level,
  );
  Stat copyWithCompanion(StatsCompanion data) {
    return Stat(
      statKey: data.statKey.present ? data.statKey.value : this.statKey,
      totalXp: data.totalXp.present ? data.totalXp.value : this.totalXp,
      level: data.level.present ? data.level.value : this.level,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Stat(')
          ..write('statKey: $statKey, ')
          ..write('totalXp: $totalXp, ')
          ..write('level: $level')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(statKey, totalXp, level);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Stat &&
          other.statKey == this.statKey &&
          other.totalXp == this.totalXp &&
          other.level == this.level);
}

class StatsCompanion extends UpdateCompanion<Stat> {
  final Value<String> statKey;
  final Value<int> totalXp;
  final Value<int> level;
  final Value<int> rowid;
  const StatsCompanion({
    this.statKey = const Value.absent(),
    this.totalXp = const Value.absent(),
    this.level = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StatsCompanion.insert({
    required String statKey,
    this.totalXp = const Value.absent(),
    this.level = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : statKey = Value(statKey);
  static Insertable<Stat> custom({
    Expression<String>? statKey,
    Expression<int>? totalXp,
    Expression<int>? level,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (statKey != null) 'stat_key': statKey,
      if (totalXp != null) 'total_xp': totalXp,
      if (level != null) 'level': level,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StatsCompanion copyWith({
    Value<String>? statKey,
    Value<int>? totalXp,
    Value<int>? level,
    Value<int>? rowid,
  }) {
    return StatsCompanion(
      statKey: statKey ?? this.statKey,
      totalXp: totalXp ?? this.totalXp,
      level: level ?? this.level,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (statKey.present) {
      map['stat_key'] = Variable<String>(statKey.value);
    }
    if (totalXp.present) {
      map['total_xp'] = Variable<int>(totalXp.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StatsCompanion(')
          ..write('statKey: $statKey, ')
          ..write('totalXp: $totalXp, ')
          ..write('level: $level, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $XpEventsTable extends XpEvents with TableInfo<$XpEventsTable, XpEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $XpEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _statKeyMeta = const VerificationMeta(
    'statKey',
  );
  @override
  late final GeneratedColumn<String> statKey = GeneratedColumn<String>(
    'stat_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stats (stat_key)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredOnMeta = const VerificationMeta(
    'occurredOn',
  );
  @override
  late final GeneratedColumn<String> occurredOn = GeneratedColumn<String>(
    'occurred_on',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    statKey,
    amount,
    sourceType,
    sourceId,
    occurredOn,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'xp_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<XpEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('stat_key')) {
      context.handle(
        _statKeyMeta,
        statKey.isAcceptableOrUnknown(data['stat_key']!, _statKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_statKeyMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('occurred_on')) {
      context.handle(
        _occurredOnMeta,
        occurredOn.isAcceptableOrUnknown(data['occurred_on']!, _occurredOnMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredOnMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  XpEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return XpEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      statKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stat_key'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      ),
      occurredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_on'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $XpEventsTable createAlias(String alias) {
    return $XpEventsTable(attachedDatabase, alias);
  }
}

class XpEvent extends DataClass implements Insertable<XpEvent> {
  final int id;
  final String statKey;
  final int amount;

  /// activity | quest | achievement | finance | streak
  final String sourceType;
  final int? sourceId;

  /// Tanggal lokal format `yyyy-MM-dd` (dipakai untuk daily cap & streak).
  final String occurredOn;
  final DateTime createdAt;
  const XpEvent({
    required this.id,
    required this.statKey,
    required this.amount,
    required this.sourceType,
    this.sourceId,
    required this.occurredOn,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['stat_key'] = Variable<String>(statKey);
    map['amount'] = Variable<int>(amount);
    map['source_type'] = Variable<String>(sourceType);
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<int>(sourceId);
    }
    map['occurred_on'] = Variable<String>(occurredOn);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  XpEventsCompanion toCompanion(bool nullToAbsent) {
    return XpEventsCompanion(
      id: Value(id),
      statKey: Value(statKey),
      amount: Value(amount),
      sourceType: Value(sourceType),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      occurredOn: Value(occurredOn),
      createdAt: Value(createdAt),
    );
  }

  factory XpEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return XpEvent(
      id: serializer.fromJson<int>(json['id']),
      statKey: serializer.fromJson<String>(json['statKey']),
      amount: serializer.fromJson<int>(json['amount']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceId: serializer.fromJson<int?>(json['sourceId']),
      occurredOn: serializer.fromJson<String>(json['occurredOn']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'statKey': serializer.toJson<String>(statKey),
      'amount': serializer.toJson<int>(amount),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceId': serializer.toJson<int?>(sourceId),
      'occurredOn': serializer.toJson<String>(occurredOn),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  XpEvent copyWith({
    int? id,
    String? statKey,
    int? amount,
    String? sourceType,
    Value<int?> sourceId = const Value.absent(),
    String? occurredOn,
    DateTime? createdAt,
  }) => XpEvent(
    id: id ?? this.id,
    statKey: statKey ?? this.statKey,
    amount: amount ?? this.amount,
    sourceType: sourceType ?? this.sourceType,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    occurredOn: occurredOn ?? this.occurredOn,
    createdAt: createdAt ?? this.createdAt,
  );
  XpEvent copyWithCompanion(XpEventsCompanion data) {
    return XpEvent(
      id: data.id.present ? data.id.value : this.id,
      statKey: data.statKey.present ? data.statKey.value : this.statKey,
      amount: data.amount.present ? data.amount.value : this.amount,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      occurredOn: data.occurredOn.present
          ? data.occurredOn.value
          : this.occurredOn,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('XpEvent(')
          ..write('id: $id, ')
          ..write('statKey: $statKey, ')
          ..write('amount: $amount, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    statKey,
    amount,
    sourceType,
    sourceId,
    occurredOn,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is XpEvent &&
          other.id == this.id &&
          other.statKey == this.statKey &&
          other.amount == this.amount &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.occurredOn == this.occurredOn &&
          other.createdAt == this.createdAt);
}

class XpEventsCompanion extends UpdateCompanion<XpEvent> {
  final Value<int> id;
  final Value<String> statKey;
  final Value<int> amount;
  final Value<String> sourceType;
  final Value<int?> sourceId;
  final Value<String> occurredOn;
  final Value<DateTime> createdAt;
  const XpEventsCompanion({
    this.id = const Value.absent(),
    this.statKey = const Value.absent(),
    this.amount = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.occurredOn = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  XpEventsCompanion.insert({
    this.id = const Value.absent(),
    required String statKey,
    required int amount,
    required String sourceType,
    this.sourceId = const Value.absent(),
    required String occurredOn,
    required DateTime createdAt,
  }) : statKey = Value(statKey),
       amount = Value(amount),
       sourceType = Value(sourceType),
       occurredOn = Value(occurredOn),
       createdAt = Value(createdAt);
  static Insertable<XpEvent> custom({
    Expression<int>? id,
    Expression<String>? statKey,
    Expression<int>? amount,
    Expression<String>? sourceType,
    Expression<int>? sourceId,
    Expression<String>? occurredOn,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (statKey != null) 'stat_key': statKey,
      if (amount != null) 'amount': amount,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (occurredOn != null) 'occurred_on': occurredOn,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  XpEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? statKey,
    Value<int>? amount,
    Value<String>? sourceType,
    Value<int?>? sourceId,
    Value<String>? occurredOn,
    Value<DateTime>? createdAt,
  }) {
    return XpEventsCompanion(
      id: id ?? this.id,
      statKey: statKey ?? this.statKey,
      amount: amount ?? this.amount,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      occurredOn: occurredOn ?? this.occurredOn,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (statKey.present) {
      map['stat_key'] = Variable<String>(statKey.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (occurredOn.present) {
      map['occurred_on'] = Variable<String>(occurredOn.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('XpEventsCompanion(')
          ..write('id: $id, ')
          ..write('statKey: $statKey, ')
          ..write('amount: $amount, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ActivityCategoriesTable extends ActivityCategories
    with TableInfo<$ActivityCategoriesTable, ActivityCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityCategoriesTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statKeyMeta = const VerificationMeta(
    'statKey',
  );
  @override
  late final GeneratedColumn<String> statKey = GeneratedColumn<String>(
    'stat_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stats (stat_key)',
    ),
  );
  static const VerificationMeta _xpRateMeta = const VerificationMeta('xpRate');
  @override
  late final GeneratedColumn<double> xpRate = GeneratedColumn<double>(
    'xp_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    statKey,
    xpRate,
    icon,
    isCustom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityCategoryRow> instance, {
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
    if (data.containsKey('stat_key')) {
      context.handle(
        _statKeyMeta,
        statKey.isAcceptableOrUnknown(data['stat_key']!, _statKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_statKeyMeta);
    }
    if (data.containsKey('xp_rate')) {
      context.handle(
        _xpRateMeta,
        xpRate.isAcceptableOrUnknown(data['xp_rate']!, _xpRateMeta),
      );
    } else if (isInserting) {
      context.missing(_xpRateMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityCategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      statKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stat_key'],
      )!,
      xpRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}xp_rate'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
    );
  }

  @override
  $ActivityCategoriesTable createAlias(String alias) {
    return $ActivityCategoriesTable(attachedDatabase, alias);
  }
}

class ActivityCategoryRow extends DataClass
    implements Insertable<ActivityCategoryRow> {
  final int id;
  final String name;
  final String statKey;
  final double xpRate;
  final String icon;
  final bool isCustom;
  const ActivityCategoryRow({
    required this.id,
    required this.name,
    required this.statKey,
    required this.xpRate,
    required this.icon,
    required this.isCustom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['stat_key'] = Variable<String>(statKey);
    map['xp_rate'] = Variable<double>(xpRate);
    map['icon'] = Variable<String>(icon);
    map['is_custom'] = Variable<bool>(isCustom);
    return map;
  }

  ActivityCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ActivityCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      statKey: Value(statKey),
      xpRate: Value(xpRate),
      icon: Value(icon),
      isCustom: Value(isCustom),
    );
  }

  factory ActivityCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityCategoryRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      statKey: serializer.fromJson<String>(json['statKey']),
      xpRate: serializer.fromJson<double>(json['xpRate']),
      icon: serializer.fromJson<String>(json['icon']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'statKey': serializer.toJson<String>(statKey),
      'xpRate': serializer.toJson<double>(xpRate),
      'icon': serializer.toJson<String>(icon),
      'isCustom': serializer.toJson<bool>(isCustom),
    };
  }

  ActivityCategoryRow copyWith({
    int? id,
    String? name,
    String? statKey,
    double? xpRate,
    String? icon,
    bool? isCustom,
  }) => ActivityCategoryRow(
    id: id ?? this.id,
    name: name ?? this.name,
    statKey: statKey ?? this.statKey,
    xpRate: xpRate ?? this.xpRate,
    icon: icon ?? this.icon,
    isCustom: isCustom ?? this.isCustom,
  );
  ActivityCategoryRow copyWithCompanion(ActivityCategoriesCompanion data) {
    return ActivityCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      statKey: data.statKey.present ? data.statKey.value : this.statKey,
      xpRate: data.xpRate.present ? data.xpRate.value : this.xpRate,
      icon: data.icon.present ? data.icon.value : this.icon,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityCategoryRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('statKey: $statKey, ')
          ..write('xpRate: $xpRate, ')
          ..write('icon: $icon, ')
          ..write('isCustom: $isCustom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, statKey, xpRate, icon, isCustom);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityCategoryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.statKey == this.statKey &&
          other.xpRate == this.xpRate &&
          other.icon == this.icon &&
          other.isCustom == this.isCustom);
}

class ActivityCategoriesCompanion extends UpdateCompanion<ActivityCategoryRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> statKey;
  final Value<double> xpRate;
  final Value<String> icon;
  final Value<bool> isCustom;
  const ActivityCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.statKey = const Value.absent(),
    this.xpRate = const Value.absent(),
    this.icon = const Value.absent(),
    this.isCustom = const Value.absent(),
  });
  ActivityCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String statKey,
    required double xpRate,
    required String icon,
    this.isCustom = const Value.absent(),
  }) : name = Value(name),
       statKey = Value(statKey),
       xpRate = Value(xpRate),
       icon = Value(icon);
  static Insertable<ActivityCategoryRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? statKey,
    Expression<double>? xpRate,
    Expression<String>? icon,
    Expression<bool>? isCustom,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (statKey != null) 'stat_key': statKey,
      if (xpRate != null) 'xp_rate': xpRate,
      if (icon != null) 'icon': icon,
      if (isCustom != null) 'is_custom': isCustom,
    });
  }

  ActivityCategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? statKey,
    Value<double>? xpRate,
    Value<String>? icon,
    Value<bool>? isCustom,
  }) {
    return ActivityCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      statKey: statKey ?? this.statKey,
      xpRate: xpRate ?? this.xpRate,
      icon: icon ?? this.icon,
      isCustom: isCustom ?? this.isCustom,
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
    if (statKey.present) {
      map['stat_key'] = Variable<String>(statKey.value);
    }
    if (xpRate.present) {
      map['xp_rate'] = Variable<double>(xpRate.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('statKey: $statKey, ')
          ..write('xpRate: $xpRate, ')
          ..write('icon: $icon, ')
          ..write('isCustom: $isCustom')
          ..write(')'))
        .toString();
  }
}

class $ActivityLogsTable extends ActivityLogs
    with TableInfo<$ActivityLogsTable, ActivityLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES activity_categories (id)',
    ),
  );
  static const VerificationMeta _durationMinMeta = const VerificationMeta(
    'durationMin',
  );
  @override
  late final GeneratedColumn<int> durationMin = GeneratedColumn<int>(
    'duration_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<DateTime> loggedAt = GeneratedColumn<DateTime>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xpEarnedMeta = const VerificationMeta(
    'xpEarned',
  );
  @override
  late final GeneratedColumn<int> xpEarned = GeneratedColumn<int>(
    'xp_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    durationMin,
    difficulty,
    note,
    loggedAt,
    createdAt,
    xpEarned,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('duration_min')) {
      context.handle(
        _durationMinMeta,
        durationMin.isAcceptableOrUnknown(
          data['duration_min']!,
          _durationMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('xp_earned')) {
      context.handle(
        _xpEarnedMeta,
        xpEarned.isAcceptableOrUnknown(data['xp_earned']!, _xpEarnedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      durationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_min'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}logged_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      xpEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp_earned'],
      )!,
    );
  }

  @override
  $ActivityLogsTable createAlias(String alias) {
    return $ActivityLogsTable(attachedDatabase, alias);
  }
}

class ActivityLogRow extends DataClass implements Insertable<ActivityLogRow> {
  final int id;
  final int categoryId;
  final int durationMin;

  /// easy | normal | hard
  final String difficulty;
  final String? note;

  /// Instan UTC waktu aktivitas terjadi.
  final DateTime loggedAt;
  final DateTime createdAt;

  /// XP yang benar-benar dikreditkan saat log dibuat (setelah daily cap).
  final int xpEarned;
  const ActivityLogRow({
    required this.id,
    required this.categoryId,
    required this.durationMin,
    required this.difficulty,
    this.note,
    required this.loggedAt,
    required this.createdAt,
    required this.xpEarned,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_id'] = Variable<int>(categoryId);
    map['duration_min'] = Variable<int>(durationMin);
    map['difficulty'] = Variable<String>(difficulty);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['logged_at'] = Variable<DateTime>(loggedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['xp_earned'] = Variable<int>(xpEarned);
    return map;
  }

  ActivityLogsCompanion toCompanion(bool nullToAbsent) {
    return ActivityLogsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      durationMin: Value(durationMin),
      difficulty: Value(difficulty),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      loggedAt: Value(loggedAt),
      createdAt: Value(createdAt),
      xpEarned: Value(xpEarned),
    );
  }

  factory ActivityLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityLogRow(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      durationMin: serializer.fromJson<int>(json['durationMin']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      note: serializer.fromJson<String?>(json['note']),
      loggedAt: serializer.fromJson<DateTime>(json['loggedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      xpEarned: serializer.fromJson<int>(json['xpEarned']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int>(categoryId),
      'durationMin': serializer.toJson<int>(durationMin),
      'difficulty': serializer.toJson<String>(difficulty),
      'note': serializer.toJson<String?>(note),
      'loggedAt': serializer.toJson<DateTime>(loggedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'xpEarned': serializer.toJson<int>(xpEarned),
    };
  }

  ActivityLogRow copyWith({
    int? id,
    int? categoryId,
    int? durationMin,
    String? difficulty,
    Value<String?> note = const Value.absent(),
    DateTime? loggedAt,
    DateTime? createdAt,
    int? xpEarned,
  }) => ActivityLogRow(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    durationMin: durationMin ?? this.durationMin,
    difficulty: difficulty ?? this.difficulty,
    note: note.present ? note.value : this.note,
    loggedAt: loggedAt ?? this.loggedAt,
    createdAt: createdAt ?? this.createdAt,
    xpEarned: xpEarned ?? this.xpEarned,
  );
  ActivityLogRow copyWithCompanion(ActivityLogsCompanion data) {
    return ActivityLogRow(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      durationMin: data.durationMin.present
          ? data.durationMin.value
          : this.durationMin,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      note: data.note.present ? data.note.value : this.note,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      xpEarned: data.xpEarned.present ? data.xpEarned.value : this.xpEarned,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogRow(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('durationMin: $durationMin, ')
          ..write('difficulty: $difficulty, ')
          ..write('note: $note, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('xpEarned: $xpEarned')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    categoryId,
    durationMin,
    difficulty,
    note,
    loggedAt,
    createdAt,
    xpEarned,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityLogRow &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.durationMin == this.durationMin &&
          other.difficulty == this.difficulty &&
          other.note == this.note &&
          other.loggedAt == this.loggedAt &&
          other.createdAt == this.createdAt &&
          other.xpEarned == this.xpEarned);
}

class ActivityLogsCompanion extends UpdateCompanion<ActivityLogRow> {
  final Value<int> id;
  final Value<int> categoryId;
  final Value<int> durationMin;
  final Value<String> difficulty;
  final Value<String?> note;
  final Value<DateTime> loggedAt;
  final Value<DateTime> createdAt;
  final Value<int> xpEarned;
  const ActivityLogsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.note = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.xpEarned = const Value.absent(),
  });
  ActivityLogsCompanion.insert({
    this.id = const Value.absent(),
    required int categoryId,
    required int durationMin,
    required String difficulty,
    this.note = const Value.absent(),
    required DateTime loggedAt,
    required DateTime createdAt,
    this.xpEarned = const Value.absent(),
  }) : categoryId = Value(categoryId),
       durationMin = Value(durationMin),
       difficulty = Value(difficulty),
       loggedAt = Value(loggedAt),
       createdAt = Value(createdAt);
  static Insertable<ActivityLogRow> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<int>? durationMin,
    Expression<String>? difficulty,
    Expression<String>? note,
    Expression<DateTime>? loggedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? xpEarned,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (durationMin != null) 'duration_min': durationMin,
      if (difficulty != null) 'difficulty': difficulty,
      if (note != null) 'note': note,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (xpEarned != null) 'xp_earned': xpEarned,
    });
  }

  ActivityLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? categoryId,
    Value<int>? durationMin,
    Value<String>? difficulty,
    Value<String?>? note,
    Value<DateTime>? loggedAt,
    Value<DateTime>? createdAt,
    Value<int>? xpEarned,
  }) {
    return ActivityLogsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      durationMin: durationMin ?? this.durationMin,
      difficulty: difficulty ?? this.difficulty,
      note: note ?? this.note,
      loggedAt: loggedAt ?? this.loggedAt,
      createdAt: createdAt ?? this.createdAt,
      xpEarned: xpEarned ?? this.xpEarned,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (durationMin.present) {
      map['duration_min'] = Variable<int>(durationMin.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<DateTime>(loggedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (xpEarned.present) {
      map['xp_earned'] = Variable<int>(xpEarned.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('durationMin: $durationMin, ')
          ..write('difficulty: $difficulty, ')
          ..write('note: $note, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('xpEarned: $xpEarned')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StreakStateTable extends StreakState
    with TableInfo<$StreakStateTable, StreakStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StreakStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currentDaysMeta = const VerificationMeta(
    'currentDays',
  );
  @override
  late final GeneratedColumn<int> currentDays = GeneratedColumn<int>(
    'current_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastRecordedDateMeta = const VerificationMeta(
    'lastRecordedDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastRecordedDate =
      GeneratedColumn<DateTime>(
        'last_recorded_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _unusedFreezesMeta = const VerificationMeta(
    'unusedFreezes',
  );
  @override
  late final GeneratedColumn<int> unusedFreezes = GeneratedColumn<int>(
    'unused_freezes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastFreezeWeekMeta = const VerificationMeta(
    'lastFreezeWeek',
  );
  @override
  late final GeneratedColumn<int> lastFreezeWeek = GeneratedColumn<int>(
    'last_freeze_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentDays,
    lastRecordedDate,
    unusedFreezes,
    lastFreezeWeek,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'streak_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<StreakStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('current_days')) {
      context.handle(
        _currentDaysMeta,
        currentDays.isAcceptableOrUnknown(
          data['current_days']!,
          _currentDaysMeta,
        ),
      );
    }
    if (data.containsKey('last_recorded_date')) {
      context.handle(
        _lastRecordedDateMeta,
        lastRecordedDate.isAcceptableOrUnknown(
          data['last_recorded_date']!,
          _lastRecordedDateMeta,
        ),
      );
    }
    if (data.containsKey('unused_freezes')) {
      context.handle(
        _unusedFreezesMeta,
        unusedFreezes.isAcceptableOrUnknown(
          data['unused_freezes']!,
          _unusedFreezesMeta,
        ),
      );
    }
    if (data.containsKey('last_freeze_week')) {
      context.handle(
        _lastFreezeWeekMeta,
        lastFreezeWeek.isAcceptableOrUnknown(
          data['last_freeze_week']!,
          _lastFreezeWeekMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  StreakStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StreakStateData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      currentDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_days'],
      )!,
      lastRecordedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_recorded_date'],
      ),
      unusedFreezes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unused_freezes'],
      )!,
      lastFreezeWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_freeze_week'],
      )!,
    );
  }

  @override
  $StreakStateTable createAlias(String alias) {
    return $StreakStateTable(attachedDatabase, alias);
  }
}

class StreakStateData extends DataClass implements Insertable<StreakStateData> {
  final int id;
  final int currentDays;

  /// Tanggal aktivitas terakhir (UTC).
  final DateTime? lastRecordedDate;
  final int unusedFreezes;
  final int lastFreezeWeek;
  const StreakStateData({
    required this.id,
    required this.currentDays,
    this.lastRecordedDate,
    required this.unusedFreezes,
    required this.lastFreezeWeek,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['current_days'] = Variable<int>(currentDays);
    if (!nullToAbsent || lastRecordedDate != null) {
      map['last_recorded_date'] = Variable<DateTime>(lastRecordedDate);
    }
    map['unused_freezes'] = Variable<int>(unusedFreezes);
    map['last_freeze_week'] = Variable<int>(lastFreezeWeek);
    return map;
  }

  StreakStateCompanion toCompanion(bool nullToAbsent) {
    return StreakStateCompanion(
      id: Value(id),
      currentDays: Value(currentDays),
      lastRecordedDate: lastRecordedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastRecordedDate),
      unusedFreezes: Value(unusedFreezes),
      lastFreezeWeek: Value(lastFreezeWeek),
    );
  }

  factory StreakStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StreakStateData(
      id: serializer.fromJson<int>(json['id']),
      currentDays: serializer.fromJson<int>(json['currentDays']),
      lastRecordedDate: serializer.fromJson<DateTime?>(
        json['lastRecordedDate'],
      ),
      unusedFreezes: serializer.fromJson<int>(json['unusedFreezes']),
      lastFreezeWeek: serializer.fromJson<int>(json['lastFreezeWeek']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'currentDays': serializer.toJson<int>(currentDays),
      'lastRecordedDate': serializer.toJson<DateTime?>(lastRecordedDate),
      'unusedFreezes': serializer.toJson<int>(unusedFreezes),
      'lastFreezeWeek': serializer.toJson<int>(lastFreezeWeek),
    };
  }

  StreakStateData copyWith({
    int? id,
    int? currentDays,
    Value<DateTime?> lastRecordedDate = const Value.absent(),
    int? unusedFreezes,
    int? lastFreezeWeek,
  }) => StreakStateData(
    id: id ?? this.id,
    currentDays: currentDays ?? this.currentDays,
    lastRecordedDate: lastRecordedDate.present
        ? lastRecordedDate.value
        : this.lastRecordedDate,
    unusedFreezes: unusedFreezes ?? this.unusedFreezes,
    lastFreezeWeek: lastFreezeWeek ?? this.lastFreezeWeek,
  );
  StreakStateData copyWithCompanion(StreakStateCompanion data) {
    return StreakStateData(
      id: data.id.present ? data.id.value : this.id,
      currentDays: data.currentDays.present
          ? data.currentDays.value
          : this.currentDays,
      lastRecordedDate: data.lastRecordedDate.present
          ? data.lastRecordedDate.value
          : this.lastRecordedDate,
      unusedFreezes: data.unusedFreezes.present
          ? data.unusedFreezes.value
          : this.unusedFreezes,
      lastFreezeWeek: data.lastFreezeWeek.present
          ? data.lastFreezeWeek.value
          : this.lastFreezeWeek,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StreakStateData(')
          ..write('id: $id, ')
          ..write('currentDays: $currentDays, ')
          ..write('lastRecordedDate: $lastRecordedDate, ')
          ..write('unusedFreezes: $unusedFreezes, ')
          ..write('lastFreezeWeek: $lastFreezeWeek')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    currentDays,
    lastRecordedDate,
    unusedFreezes,
    lastFreezeWeek,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StreakStateData &&
          other.id == this.id &&
          other.currentDays == this.currentDays &&
          other.lastRecordedDate == this.lastRecordedDate &&
          other.unusedFreezes == this.unusedFreezes &&
          other.lastFreezeWeek == this.lastFreezeWeek);
}

class StreakStateCompanion extends UpdateCompanion<StreakStateData> {
  final Value<int> id;
  final Value<int> currentDays;
  final Value<DateTime?> lastRecordedDate;
  final Value<int> unusedFreezes;
  final Value<int> lastFreezeWeek;
  final Value<int> rowid;
  const StreakStateCompanion({
    this.id = const Value.absent(),
    this.currentDays = const Value.absent(),
    this.lastRecordedDate = const Value.absent(),
    this.unusedFreezes = const Value.absent(),
    this.lastFreezeWeek = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StreakStateCompanion.insert({
    this.id = const Value.absent(),
    this.currentDays = const Value.absent(),
    this.lastRecordedDate = const Value.absent(),
    this.unusedFreezes = const Value.absent(),
    this.lastFreezeWeek = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<StreakStateData> custom({
    Expression<int>? id,
    Expression<int>? currentDays,
    Expression<DateTime>? lastRecordedDate,
    Expression<int>? unusedFreezes,
    Expression<int>? lastFreezeWeek,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentDays != null) 'current_days': currentDays,
      if (lastRecordedDate != null) 'last_recorded_date': lastRecordedDate,
      if (unusedFreezes != null) 'unused_freezes': unusedFreezes,
      if (lastFreezeWeek != null) 'last_freeze_week': lastFreezeWeek,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StreakStateCompanion copyWith({
    Value<int>? id,
    Value<int>? currentDays,
    Value<DateTime?>? lastRecordedDate,
    Value<int>? unusedFreezes,
    Value<int>? lastFreezeWeek,
    Value<int>? rowid,
  }) {
    return StreakStateCompanion(
      id: id ?? this.id,
      currentDays: currentDays ?? this.currentDays,
      lastRecordedDate: lastRecordedDate ?? this.lastRecordedDate,
      unusedFreezes: unusedFreezes ?? this.unusedFreezes,
      lastFreezeWeek: lastFreezeWeek ?? this.lastFreezeWeek,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (currentDays.present) {
      map['current_days'] = Variable<int>(currentDays.value);
    }
    if (lastRecordedDate.present) {
      map['last_recorded_date'] = Variable<DateTime>(lastRecordedDate.value);
    }
    if (unusedFreezes.present) {
      map['unused_freezes'] = Variable<int>(unusedFreezes.value);
    }
    if (lastFreezeWeek.present) {
      map['last_freeze_week'] = Variable<int>(lastFreezeWeek.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StreakStateCompanion(')
          ..write('id: $id, ')
          ..write('currentDays: $currentDays, ')
          ..write('lastRecordedDate: $lastRecordedDate, ')
          ..write('unusedFreezes: $unusedFreezes, ')
          ..write('lastFreezeWeek: $lastFreezeWeek, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestsTable extends Quests with TableInfo<$QuestsTable, QuestRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestsTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questTypeMeta = const VerificationMeta(
    'questType',
  );
  @override
  late final GeneratedColumn<String> questType = GeneratedColumn<String>(
    'quest_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statKeyMeta = const VerificationMeta(
    'statKey',
  );
  @override
  late final GeneratedColumn<String> statKey = GeneratedColumn<String>(
    'stat_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stats (stat_key)',
    ),
  );
  static const VerificationMeta _rewardXpMeta = const VerificationMeta(
    'rewardXp',
  );
  @override
  late final GeneratedColumn<int> rewardXp = GeneratedColumn<int>(
    'reward_xp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deadlineMeta = const VerificationMeta(
    'deadline',
  );
  @override
  late final GeneratedColumn<DateTime> deadline = GeneratedColumn<DateTime>(
    'deadline',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneOnMeta = const VerificationMeta('doneOn');
  @override
  late final GeneratedColumn<DateTime> doneOn = GeneratedColumn<DateTime>(
    'done_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    questType,
    statKey,
    rewardXp,
    deadline,
    doneOn,
    templateId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quests';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestRow> instance, {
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
    if (data.containsKey('quest_type')) {
      context.handle(
        _questTypeMeta,
        questType.isAcceptableOrUnknown(data['quest_type']!, _questTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_questTypeMeta);
    }
    if (data.containsKey('stat_key')) {
      context.handle(
        _statKeyMeta,
        statKey.isAcceptableOrUnknown(data['stat_key']!, _statKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_statKeyMeta);
    }
    if (data.containsKey('reward_xp')) {
      context.handle(
        _rewardXpMeta,
        rewardXp.isAcceptableOrUnknown(data['reward_xp']!, _rewardXpMeta),
      );
    } else if (isInserting) {
      context.missing(_rewardXpMeta);
    }
    if (data.containsKey('deadline')) {
      context.handle(
        _deadlineMeta,
        deadline.isAcceptableOrUnknown(data['deadline']!, _deadlineMeta),
      );
    }
    if (data.containsKey('done_on')) {
      context.handle(
        _doneOnMeta,
        doneOn.isAcceptableOrUnknown(data['done_on']!, _doneOnMeta),
      );
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      questType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quest_type'],
      )!,
      statKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stat_key'],
      )!,
      rewardXp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reward_xp'],
      )!,
      deadline: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deadline'],
      ),
      doneOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}done_on'],
      ),
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      ),
    );
  }

  @override
  $QuestsTable createAlias(String alias) {
    return $QuestsTable(attachedDatabase, alias);
  }
}

class QuestRow extends DataClass implements Insertable<QuestRow> {
  final int id;
  final String title;
  final String questType;
  final String statKey;
  final int rewardXp;

  /// Opsional — deadline maksimal (PRD F6-AC1/AC6).
  final DateTime? deadline;

  /// Tanggal terakhir diselesaikan (PRD F6-AC5; daily quest reset otomatis).
  final DateTime? doneOn;

  /// ID template bila dari default (AC2); null untuk manual.
  final String? templateId;
  const QuestRow({
    required this.id,
    required this.title,
    required this.questType,
    required this.statKey,
    required this.rewardXp,
    this.deadline,
    this.doneOn,
    this.templateId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['quest_type'] = Variable<String>(questType);
    map['stat_key'] = Variable<String>(statKey);
    map['reward_xp'] = Variable<int>(rewardXp);
    if (!nullToAbsent || deadline != null) {
      map['deadline'] = Variable<DateTime>(deadline);
    }
    if (!nullToAbsent || doneOn != null) {
      map['done_on'] = Variable<DateTime>(doneOn);
    }
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<String>(templateId);
    }
    return map;
  }

  QuestsCompanion toCompanion(bool nullToAbsent) {
    return QuestsCompanion(
      id: Value(id),
      title: Value(title),
      questType: Value(questType),
      statKey: Value(statKey),
      rewardXp: Value(rewardXp),
      deadline: deadline == null && nullToAbsent
          ? const Value.absent()
          : Value(deadline),
      doneOn: doneOn == null && nullToAbsent
          ? const Value.absent()
          : Value(doneOn),
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
    );
  }

  factory QuestRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      questType: serializer.fromJson<String>(json['questType']),
      statKey: serializer.fromJson<String>(json['statKey']),
      rewardXp: serializer.fromJson<int>(json['rewardXp']),
      deadline: serializer.fromJson<DateTime?>(json['deadline']),
      doneOn: serializer.fromJson<DateTime?>(json['doneOn']),
      templateId: serializer.fromJson<String?>(json['templateId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'questType': serializer.toJson<String>(questType),
      'statKey': serializer.toJson<String>(statKey),
      'rewardXp': serializer.toJson<int>(rewardXp),
      'deadline': serializer.toJson<DateTime?>(deadline),
      'doneOn': serializer.toJson<DateTime?>(doneOn),
      'templateId': serializer.toJson<String?>(templateId),
    };
  }

  QuestRow copyWith({
    int? id,
    String? title,
    String? questType,
    String? statKey,
    int? rewardXp,
    Value<DateTime?> deadline = const Value.absent(),
    Value<DateTime?> doneOn = const Value.absent(),
    Value<String?> templateId = const Value.absent(),
  }) => QuestRow(
    id: id ?? this.id,
    title: title ?? this.title,
    questType: questType ?? this.questType,
    statKey: statKey ?? this.statKey,
    rewardXp: rewardXp ?? this.rewardXp,
    deadline: deadline.present ? deadline.value : this.deadline,
    doneOn: doneOn.present ? doneOn.value : this.doneOn,
    templateId: templateId.present ? templateId.value : this.templateId,
  );
  QuestRow copyWithCompanion(QuestsCompanion data) {
    return QuestRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      questType: data.questType.present ? data.questType.value : this.questType,
      statKey: data.statKey.present ? data.statKey.value : this.statKey,
      rewardXp: data.rewardXp.present ? data.rewardXp.value : this.rewardXp,
      deadline: data.deadline.present ? data.deadline.value : this.deadline,
      doneOn: data.doneOn.present ? data.doneOn.value : this.doneOn,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('questType: $questType, ')
          ..write('statKey: $statKey, ')
          ..write('rewardXp: $rewardXp, ')
          ..write('deadline: $deadline, ')
          ..write('doneOn: $doneOn, ')
          ..write('templateId: $templateId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    questType,
    statKey,
    rewardXp,
    deadline,
    doneOn,
    templateId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.questType == this.questType &&
          other.statKey == this.statKey &&
          other.rewardXp == this.rewardXp &&
          other.deadline == this.deadline &&
          other.doneOn == this.doneOn &&
          other.templateId == this.templateId);
}

class QuestsCompanion extends UpdateCompanion<QuestRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> questType;
  final Value<String> statKey;
  final Value<int> rewardXp;
  final Value<DateTime?> deadline;
  final Value<DateTime?> doneOn;
  final Value<String?> templateId;
  const QuestsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.questType = const Value.absent(),
    this.statKey = const Value.absent(),
    this.rewardXp = const Value.absent(),
    this.deadline = const Value.absent(),
    this.doneOn = const Value.absent(),
    this.templateId = const Value.absent(),
  });
  QuestsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String questType,
    required String statKey,
    required int rewardXp,
    this.deadline = const Value.absent(),
    this.doneOn = const Value.absent(),
    this.templateId = const Value.absent(),
  }) : title = Value(title),
       questType = Value(questType),
       statKey = Value(statKey),
       rewardXp = Value(rewardXp);
  static Insertable<QuestRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? questType,
    Expression<String>? statKey,
    Expression<int>? rewardXp,
    Expression<DateTime>? deadline,
    Expression<DateTime>? doneOn,
    Expression<String>? templateId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (questType != null) 'quest_type': questType,
      if (statKey != null) 'stat_key': statKey,
      if (rewardXp != null) 'reward_xp': rewardXp,
      if (deadline != null) 'deadline': deadline,
      if (doneOn != null) 'done_on': doneOn,
      if (templateId != null) 'template_id': templateId,
    });
  }

  QuestsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? questType,
    Value<String>? statKey,
    Value<int>? rewardXp,
    Value<DateTime?>? deadline,
    Value<DateTime?>? doneOn,
    Value<String?>? templateId,
  }) {
    return QuestsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      questType: questType ?? this.questType,
      statKey: statKey ?? this.statKey,
      rewardXp: rewardXp ?? this.rewardXp,
      deadline: deadline ?? this.deadline,
      doneOn: doneOn ?? this.doneOn,
      templateId: templateId ?? this.templateId,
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
    if (questType.present) {
      map['quest_type'] = Variable<String>(questType.value);
    }
    if (statKey.present) {
      map['stat_key'] = Variable<String>(statKey.value);
    }
    if (rewardXp.present) {
      map['reward_xp'] = Variable<int>(rewardXp.value);
    }
    if (deadline.present) {
      map['deadline'] = Variable<DateTime>(deadline.value);
    }
    if (doneOn.present) {
      map['done_on'] = Variable<DateTime>(doneOn.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('questType: $questType, ')
          ..write('statKey: $statKey, ')
          ..write('rewardXp: $rewardXp, ')
          ..write('deadline: $deadline, ')
          ..write('doneOn: $doneOn, ')
          ..write('templateId: $templateId')
          ..write(')'))
        .toString();
  }
}

class $QuestStepsTable extends QuestSteps
    with TableInfo<$QuestStepsTable, QuestStepRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestStepsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _questIdMeta = const VerificationMeta(
    'questId',
  );
  @override
  late final GeneratedColumn<int> questId = GeneratedColumn<int>(
    'quest_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES quests (id)',
    ),
  );
  static const VerificationMeta _stepIndexMeta = const VerificationMeta(
    'stepIndex',
  );
  @override
  late final GeneratedColumn<int> stepIndex = GeneratedColumn<int>(
    'step_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, questId, stepIndex, title, done];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quest_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestStepRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('quest_id')) {
      context.handle(
        _questIdMeta,
        questId.isAcceptableOrUnknown(data['quest_id']!, _questIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questIdMeta);
    }
    if (data.containsKey('step_index')) {
      context.handle(
        _stepIndexMeta,
        stepIndex.isAcceptableOrUnknown(data['step_index']!, _stepIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_stepIndexMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestStepRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestStepRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      questId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quest_id'],
      )!,
      stepIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_index'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
    );
  }

  @override
  $QuestStepsTable createAlias(String alias) {
    return $QuestStepsTable(attachedDatabase, alias);
  }
}

class QuestStepRow extends DataClass implements Insertable<QuestStepRow> {
  final int id;
  final int questId;
  final int stepIndex;
  final String title;
  final bool done;
  const QuestStepRow({
    required this.id,
    required this.questId,
    required this.stepIndex,
    required this.title,
    required this.done,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['quest_id'] = Variable<int>(questId);
    map['step_index'] = Variable<int>(stepIndex);
    map['title'] = Variable<String>(title);
    map['done'] = Variable<bool>(done);
    return map;
  }

  QuestStepsCompanion toCompanion(bool nullToAbsent) {
    return QuestStepsCompanion(
      id: Value(id),
      questId: Value(questId),
      stepIndex: Value(stepIndex),
      title: Value(title),
      done: Value(done),
    );
  }

  factory QuestStepRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestStepRow(
      id: serializer.fromJson<int>(json['id']),
      questId: serializer.fromJson<int>(json['questId']),
      stepIndex: serializer.fromJson<int>(json['stepIndex']),
      title: serializer.fromJson<String>(json['title']),
      done: serializer.fromJson<bool>(json['done']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'questId': serializer.toJson<int>(questId),
      'stepIndex': serializer.toJson<int>(stepIndex),
      'title': serializer.toJson<String>(title),
      'done': serializer.toJson<bool>(done),
    };
  }

  QuestStepRow copyWith({
    int? id,
    int? questId,
    int? stepIndex,
    String? title,
    bool? done,
  }) => QuestStepRow(
    id: id ?? this.id,
    questId: questId ?? this.questId,
    stepIndex: stepIndex ?? this.stepIndex,
    title: title ?? this.title,
    done: done ?? this.done,
  );
  QuestStepRow copyWithCompanion(QuestStepsCompanion data) {
    return QuestStepRow(
      id: data.id.present ? data.id.value : this.id,
      questId: data.questId.present ? data.questId.value : this.questId,
      stepIndex: data.stepIndex.present ? data.stepIndex.value : this.stepIndex,
      title: data.title.present ? data.title.value : this.title,
      done: data.done.present ? data.done.value : this.done,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestStepRow(')
          ..write('id: $id, ')
          ..write('questId: $questId, ')
          ..write('stepIndex: $stepIndex, ')
          ..write('title: $title, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, questId, stepIndex, title, done);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestStepRow &&
          other.id == this.id &&
          other.questId == this.questId &&
          other.stepIndex == this.stepIndex &&
          other.title == this.title &&
          other.done == this.done);
}

class QuestStepsCompanion extends UpdateCompanion<QuestStepRow> {
  final Value<int> id;
  final Value<int> questId;
  final Value<int> stepIndex;
  final Value<String> title;
  final Value<bool> done;
  const QuestStepsCompanion({
    this.id = const Value.absent(),
    this.questId = const Value.absent(),
    this.stepIndex = const Value.absent(),
    this.title = const Value.absent(),
    this.done = const Value.absent(),
  });
  QuestStepsCompanion.insert({
    this.id = const Value.absent(),
    required int questId,
    required int stepIndex,
    required String title,
    this.done = const Value.absent(),
  }) : questId = Value(questId),
       stepIndex = Value(stepIndex),
       title = Value(title);
  static Insertable<QuestStepRow> custom({
    Expression<int>? id,
    Expression<int>? questId,
    Expression<int>? stepIndex,
    Expression<String>? title,
    Expression<bool>? done,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questId != null) 'quest_id': questId,
      if (stepIndex != null) 'step_index': stepIndex,
      if (title != null) 'title': title,
      if (done != null) 'done': done,
    });
  }

  QuestStepsCompanion copyWith({
    Value<int>? id,
    Value<int>? questId,
    Value<int>? stepIndex,
    Value<String>? title,
    Value<bool>? done,
  }) {
    return QuestStepsCompanion(
      id: id ?? this.id,
      questId: questId ?? this.questId,
      stepIndex: stepIndex ?? this.stepIndex,
      title: title ?? this.title,
      done: done ?? this.done,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (questId.present) {
      map['quest_id'] = Variable<int>(questId.value);
    }
    if (stepIndex.present) {
      map['step_index'] = Variable<int>(stepIndex.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestStepsCompanion(')
          ..write('id: $id, ')
          ..write('questId: $questId, ')
          ..write('stepIndex: $stepIndex, ')
          ..write('title: $title, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PlayerCharactersTable playerCharacters = $PlayerCharactersTable(
    this,
  );
  late final $StatsTable stats = $StatsTable(this);
  late final $XpEventsTable xpEvents = $XpEventsTable(this);
  late final $ActivityCategoriesTable activityCategories =
      $ActivityCategoriesTable(this);
  late final $ActivityLogsTable activityLogs = $ActivityLogsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $StreakStateTable streakState = $StreakStateTable(this);
  late final $QuestsTable quests = $QuestsTable(this);
  late final $QuestStepsTable questSteps = $QuestStepsTable(this);
  late final Index xpEventsStatDay = Index(
    'xp_events_stat_day',
    'CREATE INDEX xp_events_stat_day ON xp_events (stat_key, occurred_on)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    playerCharacters,
    stats,
    xpEvents,
    activityCategories,
    activityLogs,
    settings,
    streakState,
    quests,
    questSteps,
    xpEventsStatDay,
  ];
}

typedef $$PlayerCharactersTableCreateCompanionBuilder =
    PlayerCharactersCompanion Function({
      Value<int> id,
      required String name,
      required int avatarId,
      required DateTime createdAt,
    });
typedef $$PlayerCharactersTableUpdateCompanionBuilder =
    PlayerCharactersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> avatarId,
      Value<DateTime> createdAt,
    });

class $$PlayerCharactersTableFilterComposer
    extends Composer<_$AppDatabase, $PlayerCharactersTable> {
  $$PlayerCharactersTableFilterComposer({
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

  ColumnFilters<int> get avatarId => $composableBuilder(
    column: $table.avatarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayerCharactersTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayerCharactersTable> {
  $$PlayerCharactersTableOrderingComposer({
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

  ColumnOrderings<int> get avatarId => $composableBuilder(
    column: $table.avatarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayerCharactersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayerCharactersTable> {
  $$PlayerCharactersTableAnnotationComposer({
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

  GeneratedColumn<int> get avatarId =>
      $composableBuilder(column: $table.avatarId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PlayerCharactersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayerCharactersTable,
          PlayerCharacter,
          $$PlayerCharactersTableFilterComposer,
          $$PlayerCharactersTableOrderingComposer,
          $$PlayerCharactersTableAnnotationComposer,
          $$PlayerCharactersTableCreateCompanionBuilder,
          $$PlayerCharactersTableUpdateCompanionBuilder,
          (
            PlayerCharacter,
            BaseReferences<
              _$AppDatabase,
              $PlayerCharactersTable,
              PlayerCharacter
            >,
          ),
          PlayerCharacter,
          PrefetchHooks Function()
        > {
  $$PlayerCharactersTableTableManager(
    _$AppDatabase db,
    $PlayerCharactersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerCharactersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerCharactersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerCharactersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> avatarId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlayerCharactersCompanion(
                id: id,
                name: name,
                avatarId: avatarId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int avatarId,
                required DateTime createdAt,
              }) => PlayerCharactersCompanion.insert(
                id: id,
                name: name,
                avatarId: avatarId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayerCharactersTable, PlayerCharacter>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlayerCharactersTable,
                    PlayerCharacter
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayerCharactersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayerCharactersTable,
      PlayerCharacter,
      $$PlayerCharactersTableFilterComposer,
      $$PlayerCharactersTableOrderingComposer,
      $$PlayerCharactersTableAnnotationComposer,
      $$PlayerCharactersTableCreateCompanionBuilder,
      $$PlayerCharactersTableUpdateCompanionBuilder,
      (
        PlayerCharacter,
        BaseReferences<_$AppDatabase, $PlayerCharactersTable, PlayerCharacter>,
      ),
      PlayerCharacter,
      PrefetchHooks Function()
    >;
typedef $$StatsTableCreateCompanionBuilder = StatsCompanion Function({
  required String statKey,
  Value<int> totalXp,
  Value<int> level,
  Value<int> rowid,
});
typedef $$StatsTableUpdateCompanionBuilder = StatsCompanion Function({
  Value<String> statKey,
  Value<int> totalXp,
  Value<int> level,
  Value<int> rowid,
});

final class $$StatsTableReferences
    extends BaseReferences<_$AppDatabase, $StatsTable, Stat> {
  $$StatsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$XpEventsTable, List<XpEvent>> _xpEventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.xpEvents,
    aliasName: 'stats__stat_key__xp_events__stat_key',
  );

  $$XpEventsTableProcessedTableManager get xpEventsRefs {
    final manager = $$XpEventsTableTableManager($_db, $_db.xpEvents).filter(
      (f) => f.statKey.statKey.sqlEquals($_itemColumn<String>('stat_key')!),
    );

    final cache = $_typedResult.readTableOrNull(_xpEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ActivityCategoriesTable,
    List<ActivityCategoryRow>
  >
  _activityCategoriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.activityCategories,
        aliasName: 'stats__stat_key__activity_categories__stat_key',
      );

  $$ActivityCategoriesTableProcessedTableManager get activityCategoriesRefs {
    final manager =
        $$ActivityCategoriesTableTableManager(
          $_db,
          $_db.activityCategories,
        ).filter(
          (f) => f.statKey.statKey.sqlEquals($_itemColumn<String>('stat_key')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _activityCategoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$QuestsTable, List<QuestRow>> _questsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.quests,
    aliasName: 'stats__stat_key__quests__stat_key',
  );

  $$QuestsTableProcessedTableManager get questsRefs {
    final manager = $$QuestsTableTableManager($_db, $_db.quests).filter(
      (f) => f.statKey.statKey.sqlEquals($_itemColumn<String>('stat_key')!),
    );

    final cache = $_typedResult.readTableOrNull(_questsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StatsTableFilterComposer extends Composer<_$AppDatabase, $StatsTable> {
  $$StatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get statKey => $composableBuilder(
    column: $table.statKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalXp => $composableBuilder(
    column: $table.totalXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> xpEventsRefs(
    Expression<bool> Function($$XpEventsTableFilterComposer f) f,
  ) {
    final $$XpEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.xpEvents,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$XpEventsTableFilterComposer(
            $db: $db,
            $table: $db.xpEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> activityCategoriesRefs(
    Expression<bool> Function($$ActivityCategoriesTableFilterComposer f) f,
  ) {
    final $$ActivityCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.activityCategories,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.activityCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> questsRefs(
    Expression<bool> Function($$QuestsTableFilterComposer f) f,
  ) {
    final $$QuestsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.quests,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestsTableFilterComposer(
            $db: $db,
            $table: $db.quests,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StatsTableOrderingComposer
    extends Composer<_$AppDatabase, $StatsTable> {
  $$StatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get statKey => $composableBuilder(
    column: $table.statKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalXp => $composableBuilder(
    column: $table.totalXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StatsTable> {
  $$StatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get statKey =>
      $composableBuilder(column: $table.statKey, builder: (column) => column);

  GeneratedColumn<int> get totalXp =>
      $composableBuilder(column: $table.totalXp, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  Expression<T> xpEventsRefs<T extends Object>(
    Expression<T> Function($$XpEventsTableAnnotationComposer a) f,
  ) {
    final $$XpEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.xpEvents,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$XpEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.xpEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> activityCategoriesRefs<T extends Object>(
    Expression<T> Function($$ActivityCategoriesTableAnnotationComposer a) f,
  ) {
    final $$ActivityCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.statKey,
          referencedTable: $db.activityCategories,
          getReferencedColumn: (t) => t.statKey,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ActivityCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.activityCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> questsRefs<T extends Object>(
    Expression<T> Function($$QuestsTableAnnotationComposer a) f,
  ) {
    final $$QuestsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.quests,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestsTableAnnotationComposer(
            $db: $db,
            $table: $db.quests,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StatsTable,
          Stat,
          $$StatsTableFilterComposer,
          $$StatsTableOrderingComposer,
          $$StatsTableAnnotationComposer,
          $$StatsTableCreateCompanionBuilder,
          $$StatsTableUpdateCompanionBuilder,
          (Stat, $$StatsTableReferences),
          Stat,
          PrefetchHooks Function({
            bool xpEventsRefs,
            bool activityCategoriesRefs,
            bool questsRefs,
          })
        > {
  $$StatsTableTableManager(_$AppDatabase db, $StatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> statKey = const Value.absent(),
                Value<int> totalXp = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StatsCompanion(
                statKey: statKey,
                totalXp: totalXp,
                level: level,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String statKey,
                Value<int> totalXp = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StatsCompanion.insert(
                statKey: statKey,
                totalXp: totalXp,
                level: level,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StatsTable, Stat>(table),
                  $$StatsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                xpEventsRefs = false,
                activityCategoriesRefs = false,
                questsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (xpEventsRefs) db.xpEvents,
                    if (activityCategoriesRefs) db.activityCategories,
                    if (questsRefs) db.quests,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (xpEventsRefs)
                        await $_getPrefetchedData<Stat, $StatsTable, XpEvent>(
                          currentTable: table,
                          referencedTable: $$StatsTableReferences
                              ._xpEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StatsTableReferences(
                                db,
                                table,
                                p0,
                              ).xpEventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.statKey == item.statKey,
                              ),
                          typedResults: items,
                        ),
                      if (activityCategoriesRefs)
                        await $_getPrefetchedData<
                          Stat,
                          $StatsTable,
                          ActivityCategoryRow
                        >(
                          currentTable: table,
                          referencedTable: $$StatsTableReferences
                              ._activityCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StatsTableReferences(
                                db,
                                table,
                                p0,
                              ).activityCategoriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.statKey == item.statKey,
                              ),
                          typedResults: items,
                        ),
                      if (questsRefs)
                        await $_getPrefetchedData<Stat, $StatsTable, QuestRow>(
                          currentTable: table,
                          referencedTable: $$StatsTableReferences
                              ._questsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StatsTableReferences(db, table, p0).questsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.statKey == item.statKey,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StatsTable,
      Stat,
      $$StatsTableFilterComposer,
      $$StatsTableOrderingComposer,
      $$StatsTableAnnotationComposer,
      $$StatsTableCreateCompanionBuilder,
      $$StatsTableUpdateCompanionBuilder,
      (Stat, $$StatsTableReferences),
      Stat,
      PrefetchHooks Function({
        bool xpEventsRefs,
        bool activityCategoriesRefs,
        bool questsRefs,
      })
    >;
typedef $$XpEventsTableCreateCompanionBuilder = XpEventsCompanion Function({
  Value<int> id,
  required String statKey,
  required int amount,
  required String sourceType,
  Value<int?> sourceId,
  required String occurredOn,
  required DateTime createdAt,
});
typedef $$XpEventsTableUpdateCompanionBuilder = XpEventsCompanion Function({
  Value<int> id,
  Value<String> statKey,
  Value<int> amount,
  Value<String> sourceType,
  Value<int?> sourceId,
  Value<String> occurredOn,
  Value<DateTime> createdAt,
});

final class $$XpEventsTableReferences
    extends BaseReferences<_$AppDatabase, $XpEventsTable, XpEvent> {
  $$XpEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StatsTable _statKeyTable(_$AppDatabase db) =>
      db.stats.createAlias('xp_events__stat_key__stats__stat_key');

  $$StatsTableProcessedTableManager get statKey {
    final $_column = $_itemColumn<String>('stat_key')!;

    final manager = $$StatsTableTableManager(
      $_db,
      $_db.stats,
    ).filter((f) => f.statKey.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_statKeyTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$XpEventsTableFilterComposer
    extends Composer<_$AppDatabase, $XpEventsTable> {
  $$XpEventsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StatsTableFilterComposer get statKey {
    final $$StatsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.stats,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatsTableFilterComposer(
            $db: $db,
            $table: $db.stats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$XpEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $XpEventsTable> {
  $$XpEventsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StatsTableOrderingComposer get statKey {
    final $$StatsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.stats,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatsTableOrderingComposer(
            $db: $db,
            $table: $db.stats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$XpEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $XpEventsTable> {
  $$XpEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$StatsTableAnnotationComposer get statKey {
    final $$StatsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.stats,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatsTableAnnotationComposer(
            $db: $db,
            $table: $db.stats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$XpEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $XpEventsTable,
          XpEvent,
          $$XpEventsTableFilterComposer,
          $$XpEventsTableOrderingComposer,
          $$XpEventsTableAnnotationComposer,
          $$XpEventsTableCreateCompanionBuilder,
          $$XpEventsTableUpdateCompanionBuilder,
          (XpEvent, $$XpEventsTableReferences),
          XpEvent,
          PrefetchHooks Function({bool statKey})
        > {
  $$XpEventsTableTableManager(_$AppDatabase db, $XpEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$XpEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$XpEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$XpEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> statKey = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                Value<String> occurredOn = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => XpEventsCompanion(
                id: id,
                statKey: statKey,
                amount: amount,
                sourceType: sourceType,
                sourceId: sourceId,
                occurredOn: occurredOn,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String statKey,
                required int amount,
                required String sourceType,
                Value<int?> sourceId = const Value.absent(),
                required String occurredOn,
                required DateTime createdAt,
              }) => XpEventsCompanion.insert(
                id: id,
                statKey: statKey,
                amount: amount,
                sourceType: sourceType,
                sourceId: sourceId,
                occurredOn: occurredOn,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$XpEventsTable, XpEvent>(table),
                  $$XpEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({statKey = false}) {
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
                    if (statKey) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.statKey,
                        referencedTable: $$XpEventsTableReferences
                            ._statKeyTable(db),
                        referencedColumn: $$XpEventsTableReferences
                            ._statKeyTable(db)
                            .statKey,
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

typedef $$XpEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $XpEventsTable,
      XpEvent,
      $$XpEventsTableFilterComposer,
      $$XpEventsTableOrderingComposer,
      $$XpEventsTableAnnotationComposer,
      $$XpEventsTableCreateCompanionBuilder,
      $$XpEventsTableUpdateCompanionBuilder,
      (XpEvent, $$XpEventsTableReferences),
      XpEvent,
      PrefetchHooks Function({bool statKey})
    >;
typedef $$ActivityCategoriesTableCreateCompanionBuilder =
    ActivityCategoriesCompanion Function({
      Value<int> id,
      required String name,
      required String statKey,
      required double xpRate,
      required String icon,
      Value<bool> isCustom,
    });
typedef $$ActivityCategoriesTableUpdateCompanionBuilder =
    ActivityCategoriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> statKey,
      Value<double> xpRate,
      Value<String> icon,
      Value<bool> isCustom,
    });

final class $$ActivityCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ActivityCategoriesTable,
          ActivityCategoryRow
        > {
  $$ActivityCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StatsTable _statKeyTable(_$AppDatabase db) =>
      db.stats.createAlias('activity_categories__stat_key__stats__stat_key');

  $$StatsTableProcessedTableManager get statKey {
    final $_column = $_itemColumn<String>('stat_key')!;

    final manager = $$StatsTableTableManager(
      $_db,
      $_db.stats,
    ).filter((f) => f.statKey.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_statKeyTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ActivityLogsTable, List<ActivityLogRow>>
  _activityLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.activityLogs,
    aliasName: 'activity_categories__id__activity_logs__category_id',
  );

  $$ActivityLogsTableProcessedTableManager get activityLogsRefs {
    final manager = $$ActivityLogsTableTableManager(
      $_db,
      $_db.activityLogs,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_activityLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ActivityCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityCategoriesTable> {
  $$ActivityCategoriesTableFilterComposer({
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

  ColumnFilters<double> get xpRate => $composableBuilder(
    column: $table.xpRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  $$StatsTableFilterComposer get statKey {
    final $$StatsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.stats,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatsTableFilterComposer(
            $db: $db,
            $table: $db.stats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> activityLogsRefs(
    Expression<bool> Function($$ActivityLogsTableFilterComposer f) f,
  ) {
    final $$ActivityLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityLogs,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityLogsTableFilterComposer(
            $db: $db,
            $table: $db.activityLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActivityCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityCategoriesTable> {
  $$ActivityCategoriesTableOrderingComposer({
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

  ColumnOrderings<double> get xpRate => $composableBuilder(
    column: $table.xpRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );

  $$StatsTableOrderingComposer get statKey {
    final $$StatsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.stats,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatsTableOrderingComposer(
            $db: $db,
            $table: $db.stats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityCategoriesTable> {
  $$ActivityCategoriesTableAnnotationComposer({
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

  GeneratedColumn<double> get xpRate =>
      $composableBuilder(column: $table.xpRate, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  $$StatsTableAnnotationComposer get statKey {
    final $$StatsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.stats,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatsTableAnnotationComposer(
            $db: $db,
            $table: $db.stats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> activityLogsRefs<T extends Object>(
    Expression<T> Function($$ActivityLogsTableAnnotationComposer a) f,
  ) {
    final $$ActivityLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityLogs,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.activityLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActivityCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivityCategoriesTable,
          ActivityCategoryRow,
          $$ActivityCategoriesTableFilterComposer,
          $$ActivityCategoriesTableOrderingComposer,
          $$ActivityCategoriesTableAnnotationComposer,
          $$ActivityCategoriesTableCreateCompanionBuilder,
          $$ActivityCategoriesTableUpdateCompanionBuilder,
          (ActivityCategoryRow, $$ActivityCategoriesTableReferences),
          ActivityCategoryRow,
          PrefetchHooks Function({bool statKey, bool activityLogsRefs})
        > {
  $$ActivityCategoriesTableTableManager(
    _$AppDatabase db,
    $ActivityCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> statKey = const Value.absent(),
                Value<double> xpRate = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
              }) => ActivityCategoriesCompanion(
                id: id,
                name: name,
                statKey: statKey,
                xpRate: xpRate,
                icon: icon,
                isCustom: isCustom,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String statKey,
                required double xpRate,
                required String icon,
                Value<bool> isCustom = const Value.absent(),
              }) => ActivityCategoriesCompanion.insert(
                id: id,
                name: name,
                statKey: statKey,
                xpRate: xpRate,
                icon: icon,
                isCustom: isCustom,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivityCategoriesTable, ActivityCategoryRow>(
                    table,
                  ),
                  $$ActivityCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({statKey = false, activityLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (activityLogsRefs) db.activityLogs],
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
                    if (statKey) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.statKey,
                        referencedTable: $$ActivityCategoriesTableReferences
                            ._statKeyTable(db),
                        referencedColumn: $$ActivityCategoriesTableReferences
                            ._statKeyTable(db)
                            .statKey,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (activityLogsRefs)
                    await $_getPrefetchedData<
                      ActivityCategoryRow,
                      $ActivityCategoriesTable,
                      ActivityLogRow
                    >(
                      currentTable: table,
                      referencedTable: $$ActivityCategoriesTableReferences
                          ._activityLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ActivityCategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).activityLogsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.categoryId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ActivityCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivityCategoriesTable,
      ActivityCategoryRow,
      $$ActivityCategoriesTableFilterComposer,
      $$ActivityCategoriesTableOrderingComposer,
      $$ActivityCategoriesTableAnnotationComposer,
      $$ActivityCategoriesTableCreateCompanionBuilder,
      $$ActivityCategoriesTableUpdateCompanionBuilder,
      (ActivityCategoryRow, $$ActivityCategoriesTableReferences),
      ActivityCategoryRow,
      PrefetchHooks Function({bool statKey, bool activityLogsRefs})
    >;
typedef $$ActivityLogsTableCreateCompanionBuilder =
    ActivityLogsCompanion Function({
      Value<int> id,
      required int categoryId,
      required int durationMin,
      required String difficulty,
      Value<String?> note,
      required DateTime loggedAt,
      required DateTime createdAt,
      Value<int> xpEarned,
    });
typedef $$ActivityLogsTableUpdateCompanionBuilder =
    ActivityLogsCompanion Function({
      Value<int> id,
      Value<int> categoryId,
      Value<int> durationMin,
      Value<String> difficulty,
      Value<String?> note,
      Value<DateTime> loggedAt,
      Value<DateTime> createdAt,
      Value<int> xpEarned,
    });

final class $$ActivityLogsTableReferences
    extends BaseReferences<_$AppDatabase, $ActivityLogsTable, ActivityLogRow> {
  $$ActivityLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ActivityCategoriesTable _categoryIdTable(_$AppDatabase db) => db
      .activityCategories
      .createAlias('activity_logs__category_id__activity_categories__id');

  $$ActivityCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$ActivityCategoriesTableTableManager(
      $_db,
      $_db.activityCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActivityLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableFilterComposer({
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

  ColumnFilters<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xpEarned => $composableBuilder(
    column: $table.xpEarned,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivityCategoriesTableFilterComposer get categoryId {
    final $$ActivityCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.activityCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.activityCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableOrderingComposer({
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

  ColumnOrderings<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xpEarned => $composableBuilder(
    column: $table.xpEarned,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivityCategoriesTableOrderingComposer get categoryId {
    final $$ActivityCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.activityCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.activityCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get xpEarned =>
      $composableBuilder(column: $table.xpEarned, builder: (column) => column);

  $$ActivityCategoriesTableAnnotationComposer get categoryId {
    final $$ActivityCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.activityCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ActivityCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.activityCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ActivityLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivityLogsTable,
          ActivityLogRow,
          $$ActivityLogsTableFilterComposer,
          $$ActivityLogsTableOrderingComposer,
          $$ActivityLogsTableAnnotationComposer,
          $$ActivityLogsTableCreateCompanionBuilder,
          $$ActivityLogsTableUpdateCompanionBuilder,
          (ActivityLogRow, $$ActivityLogsTableReferences),
          ActivityLogRow,
          PrefetchHooks Function({bool categoryId})
        > {
  $$ActivityLogsTableTableManager(_$AppDatabase db, $ActivityLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<int> durationMin = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> loggedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> xpEarned = const Value.absent(),
              }) => ActivityLogsCompanion(
                id: id,
                categoryId: categoryId,
                durationMin: durationMin,
                difficulty: difficulty,
                note: note,
                loggedAt: loggedAt,
                createdAt: createdAt,
                xpEarned: xpEarned,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int categoryId,
                required int durationMin,
                required String difficulty,
                Value<String?> note = const Value.absent(),
                required DateTime loggedAt,
                required DateTime createdAt,
                Value<int> xpEarned = const Value.absent(),
              }) => ActivityLogsCompanion.insert(
                id: id,
                categoryId: categoryId,
                durationMin: durationMin,
                difficulty: difficulty,
                note: note,
                loggedAt: loggedAt,
                createdAt: createdAt,
                xpEarned: xpEarned,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivityLogsTable, ActivityLogRow>(table),
                  $$ActivityLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$ActivityLogsTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$ActivityLogsTableReferences
                            ._categoryIdTable(db)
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

typedef $$ActivityLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivityLogsTable,
      ActivityLogRow,
      $$ActivityLogsTableFilterComposer,
      $$ActivityLogsTableOrderingComposer,
      $$ActivityLogsTableAnnotationComposer,
      $$ActivityLogsTableCreateCompanionBuilder,
      $$ActivityLogsTableUpdateCompanionBuilder,
      (ActivityLogRow, $$ActivityLogsTableReferences),
      ActivityLogRow,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$StreakStateTableCreateCompanionBuilder =
    StreakStateCompanion Function({
      Value<int> id,
      Value<int> currentDays,
      Value<DateTime?> lastRecordedDate,
      Value<int> unusedFreezes,
      Value<int> lastFreezeWeek,
      Value<int> rowid,
    });
typedef $$StreakStateTableUpdateCompanionBuilder =
    StreakStateCompanion Function({
      Value<int> id,
      Value<int> currentDays,
      Value<DateTime?> lastRecordedDate,
      Value<int> unusedFreezes,
      Value<int> lastFreezeWeek,
      Value<int> rowid,
    });

class $$StreakStateTableFilterComposer
    extends Composer<_$AppDatabase, $StreakStateTable> {
  $$StreakStateTableFilterComposer({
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

  ColumnFilters<int> get currentDays => $composableBuilder(
    column: $table.currentDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastRecordedDate => $composableBuilder(
    column: $table.lastRecordedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unusedFreezes => $composableBuilder(
    column: $table.unusedFreezes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastFreezeWeek => $composableBuilder(
    column: $table.lastFreezeWeek,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StreakStateTableOrderingComposer
    extends Composer<_$AppDatabase, $StreakStateTable> {
  $$StreakStateTableOrderingComposer({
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

  ColumnOrderings<int> get currentDays => $composableBuilder(
    column: $table.currentDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastRecordedDate => $composableBuilder(
    column: $table.lastRecordedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unusedFreezes => $composableBuilder(
    column: $table.unusedFreezes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastFreezeWeek => $composableBuilder(
    column: $table.lastFreezeWeek,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StreakStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $StreakStateTable> {
  $$StreakStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentDays => $composableBuilder(
    column: $table.currentDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastRecordedDate => $composableBuilder(
    column: $table.lastRecordedDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unusedFreezes => $composableBuilder(
    column: $table.unusedFreezes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastFreezeWeek => $composableBuilder(
    column: $table.lastFreezeWeek,
    builder: (column) => column,
  );
}

class $$StreakStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StreakStateTable,
          StreakStateData,
          $$StreakStateTableFilterComposer,
          $$StreakStateTableOrderingComposer,
          $$StreakStateTableAnnotationComposer,
          $$StreakStateTableCreateCompanionBuilder,
          $$StreakStateTableUpdateCompanionBuilder,
          (
            StreakStateData,
            BaseReferences<_$AppDatabase, $StreakStateTable, StreakStateData>,
          ),
          StreakStateData,
          PrefetchHooks Function()
        > {
  $$StreakStateTableTableManager(_$AppDatabase db, $StreakStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StreakStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StreakStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StreakStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> currentDays = const Value.absent(),
                Value<DateTime?> lastRecordedDate = const Value.absent(),
                Value<int> unusedFreezes = const Value.absent(),
                Value<int> lastFreezeWeek = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StreakStateCompanion(
                id: id,
                currentDays: currentDays,
                lastRecordedDate: lastRecordedDate,
                unusedFreezes: unusedFreezes,
                lastFreezeWeek: lastFreezeWeek,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> currentDays = const Value.absent(),
                Value<DateTime?> lastRecordedDate = const Value.absent(),
                Value<int> unusedFreezes = const Value.absent(),
                Value<int> lastFreezeWeek = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StreakStateCompanion.insert(
                id: id,
                currentDays: currentDays,
                lastRecordedDate: lastRecordedDate,
                unusedFreezes: unusedFreezes,
                lastFreezeWeek: lastFreezeWeek,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StreakStateTable, StreakStateData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StreakStateTable,
                    StreakStateData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StreakStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StreakStateTable,
      StreakStateData,
      $$StreakStateTableFilterComposer,
      $$StreakStateTableOrderingComposer,
      $$StreakStateTableAnnotationComposer,
      $$StreakStateTableCreateCompanionBuilder,
      $$StreakStateTableUpdateCompanionBuilder,
      (
        StreakStateData,
        BaseReferences<_$AppDatabase, $StreakStateTable, StreakStateData>,
      ),
      StreakStateData,
      PrefetchHooks Function()
    >;
typedef $$QuestsTableCreateCompanionBuilder = QuestsCompanion Function({
  Value<int> id,
  required String title,
  required String questType,
  required String statKey,
  required int rewardXp,
  Value<DateTime?> deadline,
  Value<DateTime?> doneOn,
  Value<String?> templateId,
});
typedef $$QuestsTableUpdateCompanionBuilder = QuestsCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String> questType,
  Value<String> statKey,
  Value<int> rewardXp,
  Value<DateTime?> deadline,
  Value<DateTime?> doneOn,
  Value<String?> templateId,
});

final class $$QuestsTableReferences
    extends BaseReferences<_$AppDatabase, $QuestsTable, QuestRow> {
  $$QuestsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StatsTable _statKeyTable(_$AppDatabase db) =>
      db.stats.createAlias('quests__stat_key__stats__stat_key');

  $$StatsTableProcessedTableManager get statKey {
    final $_column = $_itemColumn<String>('stat_key')!;

    final manager = $$StatsTableTableManager(
      $_db,
      $_db.stats,
    ).filter((f) => f.statKey.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_statKeyTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$QuestStepsTable, List<QuestStepRow>>
  _questStepsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.questSteps,
    aliasName: 'quests__id__quest_steps__quest_id',
  );

  $$QuestStepsTableProcessedTableManager get questStepsRefs {
    final manager = $$QuestStepsTableTableManager(
      $_db,
      $_db.questSteps,
    ).filter((f) => f.questId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_questStepsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$QuestsTableFilterComposer
    extends Composer<_$AppDatabase, $QuestsTable> {
  $$QuestsTableFilterComposer({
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

  ColumnFilters<String> get questType => $composableBuilder(
    column: $table.questType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rewardXp => $composableBuilder(
    column: $table.rewardXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get doneOn => $composableBuilder(
    column: $table.doneOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  $$StatsTableFilterComposer get statKey {
    final $$StatsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.stats,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatsTableFilterComposer(
            $db: $db,
            $table: $db.stats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> questStepsRefs(
    Expression<bool> Function($$QuestStepsTableFilterComposer f) f,
  ) {
    final $$QuestStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questSteps,
      getReferencedColumn: (t) => t.questId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestStepsTableFilterComposer(
            $db: $db,
            $table: $db.questSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuestsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestsTable> {
  $$QuestsTableOrderingComposer({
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

  ColumnOrderings<String> get questType => $composableBuilder(
    column: $table.questType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rewardXp => $composableBuilder(
    column: $table.rewardXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get doneOn => $composableBuilder(
    column: $table.doneOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  $$StatsTableOrderingComposer get statKey {
    final $$StatsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.stats,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatsTableOrderingComposer(
            $db: $db,
            $table: $db.stats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestsTable> {
  $$QuestsTableAnnotationComposer({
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

  GeneratedColumn<String> get questType =>
      $composableBuilder(column: $table.questType, builder: (column) => column);

  GeneratedColumn<int> get rewardXp =>
      $composableBuilder(column: $table.rewardXp, builder: (column) => column);

  GeneratedColumn<DateTime> get deadline =>
      $composableBuilder(column: $table.deadline, builder: (column) => column);

  GeneratedColumn<DateTime> get doneOn =>
      $composableBuilder(column: $table.doneOn, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  $$StatsTableAnnotationComposer get statKey {
    final $$StatsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statKey,
      referencedTable: $db.stats,
      getReferencedColumn: (t) => t.statKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatsTableAnnotationComposer(
            $db: $db,
            $table: $db.stats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> questStepsRefs<T extends Object>(
    Expression<T> Function($$QuestStepsTableAnnotationComposer a) f,
  ) {
    final $$QuestStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questSteps,
      getReferencedColumn: (t) => t.questId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.questSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestsTable,
          QuestRow,
          $$QuestsTableFilterComposer,
          $$QuestsTableOrderingComposer,
          $$QuestsTableAnnotationComposer,
          $$QuestsTableCreateCompanionBuilder,
          $$QuestsTableUpdateCompanionBuilder,
          (QuestRow, $$QuestsTableReferences),
          QuestRow,
          PrefetchHooks Function({bool statKey, bool questStepsRefs})
        > {
  $$QuestsTableTableManager(_$AppDatabase db, $QuestsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> questType = const Value.absent(),
                Value<String> statKey = const Value.absent(),
                Value<int> rewardXp = const Value.absent(),
                Value<DateTime?> deadline = const Value.absent(),
                Value<DateTime?> doneOn = const Value.absent(),
                Value<String?> templateId = const Value.absent(),
              }) => QuestsCompanion(
                id: id,
                title: title,
                questType: questType,
                statKey: statKey,
                rewardXp: rewardXp,
                deadline: deadline,
                doneOn: doneOn,
                templateId: templateId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String questType,
                required String statKey,
                required int rewardXp,
                Value<DateTime?> deadline = const Value.absent(),
                Value<DateTime?> doneOn = const Value.absent(),
                Value<String?> templateId = const Value.absent(),
              }) => QuestsCompanion.insert(
                id: id,
                title: title,
                questType: questType,
                statKey: statKey,
                rewardXp: rewardXp,
                deadline: deadline,
                doneOn: doneOn,
                templateId: templateId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestsTable, QuestRow>(table),
                  $$QuestsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({statKey = false, questStepsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (questStepsRefs) db.questSteps],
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
                    if (statKey) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.statKey,
                        referencedTable: $$QuestsTableReferences._statKeyTable(
                          db,
                        ),
                        referencedColumn: $$QuestsTableReferences
                            ._statKeyTable(db)
                            .statKey,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (questStepsRefs)
                    await $_getPrefetchedData<
                      QuestRow,
                      $QuestsTable,
                      QuestStepRow
                    >(
                      currentTable: table,
                      referencedTable: $$QuestsTableReferences
                          ._questStepsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$QuestsTableReferences(db, table, p0).questStepsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.questId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$QuestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestsTable,
      QuestRow,
      $$QuestsTableFilterComposer,
      $$QuestsTableOrderingComposer,
      $$QuestsTableAnnotationComposer,
      $$QuestsTableCreateCompanionBuilder,
      $$QuestsTableUpdateCompanionBuilder,
      (QuestRow, $$QuestsTableReferences),
      QuestRow,
      PrefetchHooks Function({bool statKey, bool questStepsRefs})
    >;
typedef $$QuestStepsTableCreateCompanionBuilder = QuestStepsCompanion Function({
  Value<int> id,
  required int questId,
  required int stepIndex,
  required String title,
  Value<bool> done,
});
typedef $$QuestStepsTableUpdateCompanionBuilder = QuestStepsCompanion Function({
  Value<int> id,
  Value<int> questId,
  Value<int> stepIndex,
  Value<String> title,
  Value<bool> done,
});

final class $$QuestStepsTableReferences
    extends BaseReferences<_$AppDatabase, $QuestStepsTable, QuestStepRow> {
  $$QuestStepsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $QuestsTable _questIdTable(_$AppDatabase db) =>
      db.quests.createAlias('quest_steps__quest_id__quests__id');

  $$QuestsTableProcessedTableManager get questId {
    final $_column = $_itemColumn<int>('quest_id')!;

    final manager = $$QuestsTableTableManager(
      $_db,
      $_db.quests,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$QuestStepsTableFilterComposer
    extends Composer<_$AppDatabase, $QuestStepsTable> {
  $$QuestStepsTableFilterComposer({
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

  ColumnFilters<int> get stepIndex => $composableBuilder(
    column: $table.stepIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  $$QuestsTableFilterComposer get questId {
    final $$QuestsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questId,
      referencedTable: $db.quests,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestsTableFilterComposer(
            $db: $db,
            $table: $db.quests,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestStepsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestStepsTable> {
  $$QuestStepsTableOrderingComposer({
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

  ColumnOrderings<int> get stepIndex => $composableBuilder(
    column: $table.stepIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuestsTableOrderingComposer get questId {
    final $$QuestsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questId,
      referencedTable: $db.quests,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestsTableOrderingComposer(
            $db: $db,
            $table: $db.quests,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestStepsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestStepsTable> {
  $$QuestStepsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get stepIndex =>
      $composableBuilder(column: $table.stepIndex, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  $$QuestsTableAnnotationComposer get questId {
    final $$QuestsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questId,
      referencedTable: $db.quests,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestsTableAnnotationComposer(
            $db: $db,
            $table: $db.quests,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestStepsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestStepsTable,
          QuestStepRow,
          $$QuestStepsTableFilterComposer,
          $$QuestStepsTableOrderingComposer,
          $$QuestStepsTableAnnotationComposer,
          $$QuestStepsTableCreateCompanionBuilder,
          $$QuestStepsTableUpdateCompanionBuilder,
          (QuestStepRow, $$QuestStepsTableReferences),
          QuestStepRow,
          PrefetchHooks Function({bool questId})
        > {
  $$QuestStepsTableTableManager(_$AppDatabase db, $QuestStepsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestStepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestStepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestStepsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> questId = const Value.absent(),
                Value<int> stepIndex = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> done = const Value.absent(),
              }) => QuestStepsCompanion(
                id: id,
                questId: questId,
                stepIndex: stepIndex,
                title: title,
                done: done,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int questId,
                required int stepIndex,
                required String title,
                Value<bool> done = const Value.absent(),
              }) => QuestStepsCompanion.insert(
                id: id,
                questId: questId,
                stepIndex: stepIndex,
                title: title,
                done: done,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestStepsTable, QuestStepRow>(table),
                  $$QuestStepsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questId = false}) {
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
                    if (questId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.questId,
                        referencedTable: $$QuestStepsTableReferences
                            ._questIdTable(db),
                        referencedColumn: $$QuestStepsTableReferences
                            ._questIdTable(db)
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

typedef $$QuestStepsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestStepsTable,
      QuestStepRow,
      $$QuestStepsTableFilterComposer,
      $$QuestStepsTableOrderingComposer,
      $$QuestStepsTableAnnotationComposer,
      $$QuestStepsTableCreateCompanionBuilder,
      $$QuestStepsTableUpdateCompanionBuilder,
      (QuestStepRow, $$QuestStepsTableReferences),
      QuestStepRow,
      PrefetchHooks Function({bool questId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PlayerCharactersTableTableManager get playerCharacters =>
      $$PlayerCharactersTableTableManager(_db, _db.playerCharacters);
  $$StatsTableTableManager get stats =>
      $$StatsTableTableManager(_db, _db.stats);
  $$XpEventsTableTableManager get xpEvents =>
      $$XpEventsTableTableManager(_db, _db.xpEvents);
  $$ActivityCategoriesTableTableManager get activityCategories =>
      $$ActivityCategoriesTableTableManager(_db, _db.activityCategories);
  $$ActivityLogsTableTableManager get activityLogs =>
      $$ActivityLogsTableTableManager(_db, _db.activityLogs);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$StreakStateTableTableManager get streakState =>
      $$StreakStateTableTableManager(_db, _db.streakState);
  $$QuestsTableTableManager get quests =>
      $$QuestsTableTableManager(_db, _db.quests);
  $$QuestStepsTableTableManager get questSteps =>
      $$QuestStepsTableTableManager(_db, _db.questSteps);
}
