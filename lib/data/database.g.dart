// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ProfileTableTable extends ProfileTable
    with TableInfo<$ProfileTableTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfileTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Instrument, String> instrument =
      GeneratedColumn<String>(
        'instrument',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Instrument>($ProfileTableTable.$converterinstrument);
  @override
  late final GeneratedColumnWithTypeConverter<SkillLevel, String> level =
      GeneratedColumn<String>(
        'level',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SkillLevel>($ProfileTableTable.$converterlevel);
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noiseFloorDbMeta = const VerificationMeta(
    'noiseFloorDb',
  );
  @override
  late final GeneratedColumn<double> noiseFloorDb = GeneratedColumn<double>(
    'noise_floor_db',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderMinutesMeta = const VerificationMeta(
    'reminderMinutes',
  );
  @override
  late final GeneratedColumn<int> reminderMinutes = GeneratedColumn<int>(
    'reminder_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    instrument,
    level,
    createdAtMs,
    noiseFloorDb,
    reminderMinutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('noise_floor_db')) {
      context.handle(
        _noiseFloorDbMeta,
        noiseFloorDb.isAcceptableOrUnknown(
          data['noise_floor_db']!,
          _noiseFloorDbMeta,
        ),
      );
    }
    if (data.containsKey('reminder_minutes')) {
      context.handle(
        _reminderMinutesMeta,
        reminderMinutes.isAcceptableOrUnknown(
          data['reminder_minutes']!,
          _reminderMinutesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      instrument: $ProfileTableTable.$converterinstrument.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}instrument'],
        )!,
      ),
      level: $ProfileTableTable.$converterlevel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}level'],
        )!,
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      noiseFloorDb: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}noise_floor_db'],
      ),
      reminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minutes'],
      ),
    );
  }

  @override
  $ProfileTableTable createAlias(String alias) {
    return $ProfileTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Instrument, String, String> $converterinstrument =
      const EnumNameConverter<Instrument>(Instrument.values);
  static JsonTypeConverter2<SkillLevel, String, String> $converterlevel =
      const EnumNameConverter<SkillLevel>(SkillLevel.values);
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final int id;
  final Instrument instrument;
  final SkillLevel level;
  final int createdAtMs;
  final double? noiseFloorDb;

  /// Added in schema 2 (RF-11).
  final int? reminderMinutes;
  const ProfileRow({
    required this.id,
    required this.instrument,
    required this.level,
    required this.createdAtMs,
    this.noiseFloorDb,
    this.reminderMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['instrument'] = Variable<String>(
        $ProfileTableTable.$converterinstrument.toSql(instrument),
      );
    }
    {
      map['level'] = Variable<String>(
        $ProfileTableTable.$converterlevel.toSql(level),
      );
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    if (!nullToAbsent || noiseFloorDb != null) {
      map['noise_floor_db'] = Variable<double>(noiseFloorDb);
    }
    if (!nullToAbsent || reminderMinutes != null) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes);
    }
    return map;
  }

  ProfileTableCompanion toCompanion(bool nullToAbsent) {
    return ProfileTableCompanion(
      id: Value(id),
      instrument: Value(instrument),
      level: Value(level),
      createdAtMs: Value(createdAtMs),
      noiseFloorDb: noiseFloorDb == null && nullToAbsent
          ? const Value.absent()
          : Value(noiseFloorDb),
      reminderMinutes: reminderMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinutes),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<int>(json['id']),
      instrument: $ProfileTableTable.$converterinstrument.fromJson(
        serializer.fromJson<String>(json['instrument']),
      ),
      level: $ProfileTableTable.$converterlevel.fromJson(
        serializer.fromJson<String>(json['level']),
      ),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      noiseFloorDb: serializer.fromJson<double?>(json['noiseFloorDb']),
      reminderMinutes: serializer.fromJson<int?>(json['reminderMinutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'instrument': serializer.toJson<String>(
        $ProfileTableTable.$converterinstrument.toJson(instrument),
      ),
      'level': serializer.toJson<String>(
        $ProfileTableTable.$converterlevel.toJson(level),
      ),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'noiseFloorDb': serializer.toJson<double?>(noiseFloorDb),
      'reminderMinutes': serializer.toJson<int?>(reminderMinutes),
    };
  }

  ProfileRow copyWith({
    int? id,
    Instrument? instrument,
    SkillLevel? level,
    int? createdAtMs,
    Value<double?> noiseFloorDb = const Value.absent(),
    Value<int?> reminderMinutes = const Value.absent(),
  }) => ProfileRow(
    id: id ?? this.id,
    instrument: instrument ?? this.instrument,
    level: level ?? this.level,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    noiseFloorDb: noiseFloorDb.present ? noiseFloorDb.value : this.noiseFloorDb,
    reminderMinutes: reminderMinutes.present
        ? reminderMinutes.value
        : this.reminderMinutes,
  );
  ProfileRow copyWithCompanion(ProfileTableCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      instrument: data.instrument.present
          ? data.instrument.value
          : this.instrument,
      level: data.level.present ? data.level.value : this.level,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      noiseFloorDb: data.noiseFloorDb.present
          ? data.noiseFloorDb.value
          : this.noiseFloorDb,
      reminderMinutes: data.reminderMinutes.present
          ? data.reminderMinutes.value
          : this.reminderMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('instrument: $instrument, ')
          ..write('level: $level, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('noiseFloorDb: $noiseFloorDb, ')
          ..write('reminderMinutes: $reminderMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    instrument,
    level,
    createdAtMs,
    noiseFloorDb,
    reminderMinutes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.instrument == this.instrument &&
          other.level == this.level &&
          other.createdAtMs == this.createdAtMs &&
          other.noiseFloorDb == this.noiseFloorDb &&
          other.reminderMinutes == this.reminderMinutes);
}

class ProfileTableCompanion extends UpdateCompanion<ProfileRow> {
  final Value<int> id;
  final Value<Instrument> instrument;
  final Value<SkillLevel> level;
  final Value<int> createdAtMs;
  final Value<double?> noiseFloorDb;
  final Value<int?> reminderMinutes;
  const ProfileTableCompanion({
    this.id = const Value.absent(),
    this.instrument = const Value.absent(),
    this.level = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.noiseFloorDb = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
  });
  ProfileTableCompanion.insert({
    this.id = const Value.absent(),
    required Instrument instrument,
    required SkillLevel level,
    required int createdAtMs,
    this.noiseFloorDb = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
  }) : instrument = Value(instrument),
       level = Value(level),
       createdAtMs = Value(createdAtMs);
  static Insertable<ProfileRow> custom({
    Expression<int>? id,
    Expression<String>? instrument,
    Expression<String>? level,
    Expression<int>? createdAtMs,
    Expression<double>? noiseFloorDb,
    Expression<int>? reminderMinutes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (instrument != null) 'instrument': instrument,
      if (level != null) 'level': level,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (noiseFloorDb != null) 'noise_floor_db': noiseFloorDb,
      if (reminderMinutes != null) 'reminder_minutes': reminderMinutes,
    });
  }

  ProfileTableCompanion copyWith({
    Value<int>? id,
    Value<Instrument>? instrument,
    Value<SkillLevel>? level,
    Value<int>? createdAtMs,
    Value<double?>? noiseFloorDb,
    Value<int?>? reminderMinutes,
  }) {
    return ProfileTableCompanion(
      id: id ?? this.id,
      instrument: instrument ?? this.instrument,
      level: level ?? this.level,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      noiseFloorDb: noiseFloorDb ?? this.noiseFloorDb,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (instrument.present) {
      map['instrument'] = Variable<String>(
        $ProfileTableTable.$converterinstrument.toSql(instrument.value),
      );
    }
    if (level.present) {
      map['level'] = Variable<String>(
        $ProfileTableTable.$converterlevel.toSql(level.value),
      );
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (noiseFloorDb.present) {
      map['noise_floor_db'] = Variable<double>(noiseFloorDb.value);
    }
    if (reminderMinutes.present) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfileTableCompanion(')
          ..write('id: $id, ')
          ..write('instrument: $instrument, ')
          ..write('level: $level, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('noiseFloorDb: $noiseFloorDb, ')
          ..write('reminderMinutes: $reminderMinutes')
          ..write(')'))
        .toString();
  }
}

class $AttemptTableTable extends AttemptTable
    with TableInfo<$AttemptTableTable, AttemptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttemptTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExerciseKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ExerciseKind>($AttemptTableTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<Instrument, String> instrument =
      GeneratedColumn<String>(
        'instrument',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Instrument>($AttemptTableTable.$converterinstrument);
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _responseTimeMsMeta = const VerificationMeta(
    'responseTimeMs',
  );
  @override
  late final GeneratedColumn<int> responseTimeMs = GeneratedColumn<int>(
    'response_time_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<NoteSource?, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<NoteSource?>($AttemptTableTable.$convertersourcen);
  static const VerificationMeta _expectedMidiMeta = const VerificationMeta(
    'expectedMidi',
  );
  @override
  late final GeneratedColumn<int> expectedMidi = GeneratedColumn<int>(
    'expected_midi',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receivedMidiMeta = const VerificationMeta(
    'receivedMidi',
  );
  @override
  late final GeneratedColumn<int> receivedMidi = GeneratedColumn<int>(
    'received_midi',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _offsetCentsMeta = const VerificationMeta(
    'offsetCents',
  );
  @override
  late final GeneratedColumn<double> offsetCents = GeneratedColumn<double>(
    'offset_cents',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctOptionMeta = const VerificationMeta(
    'correctOption',
  );
  @override
  late final GeneratedColumn<String> correctOption = GeneratedColumn<String>(
    'correct_option',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chosenOptionMeta = const VerificationMeta(
    'chosenOption',
  );
  @override
  late final GeneratedColumn<String> chosenOption = GeneratedColumn<String>(
    'chosen_option',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isTrustedMeta = const VerificationMeta(
    'isTrusted',
  );
  @override
  late final GeneratedColumn<bool> isTrusted = GeneratedColumn<bool>(
    'is_trusted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_trusted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _holdMsMeta = const VerificationMeta('holdMs');
  @override
  late final GeneratedColumn<int> holdMs = GeneratedColumn<int>(
    'hold_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    exerciseId,
    kind,
    instrument,
    isCorrect,
    responseTimeMs,
    createdAtMs,
    source,
    expectedMidi,
    receivedMidi,
    offsetCents,
    correctOption,
    chosenOption,
    isTrusted,
    holdMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attempt';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttemptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('response_time_ms')) {
      context.handle(
        _responseTimeMsMeta,
        responseTimeMs.isAcceptableOrUnknown(
          data['response_time_ms']!,
          _responseTimeMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_responseTimeMsMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('expected_midi')) {
      context.handle(
        _expectedMidiMeta,
        expectedMidi.isAcceptableOrUnknown(
          data['expected_midi']!,
          _expectedMidiMeta,
        ),
      );
    }
    if (data.containsKey('received_midi')) {
      context.handle(
        _receivedMidiMeta,
        receivedMidi.isAcceptableOrUnknown(
          data['received_midi']!,
          _receivedMidiMeta,
        ),
      );
    }
    if (data.containsKey('offset_cents')) {
      context.handle(
        _offsetCentsMeta,
        offsetCents.isAcceptableOrUnknown(
          data['offset_cents']!,
          _offsetCentsMeta,
        ),
      );
    }
    if (data.containsKey('correct_option')) {
      context.handle(
        _correctOptionMeta,
        correctOption.isAcceptableOrUnknown(
          data['correct_option']!,
          _correctOptionMeta,
        ),
      );
    }
    if (data.containsKey('chosen_option')) {
      context.handle(
        _chosenOptionMeta,
        chosenOption.isAcceptableOrUnknown(
          data['chosen_option']!,
          _chosenOptionMeta,
        ),
      );
    }
    if (data.containsKey('is_trusted')) {
      context.handle(
        _isTrustedMeta,
        isTrusted.isAcceptableOrUnknown(data['is_trusted']!, _isTrustedMeta),
      );
    }
    if (data.containsKey('hold_ms')) {
      context.handle(
        _holdMsMeta,
        holdMs.isAcceptableOrUnknown(data['hold_ms']!, _holdMsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttemptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttemptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      kind: $AttemptTableTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      instrument: $AttemptTableTable.$converterinstrument.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}instrument'],
        )!,
      ),
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
      responseTimeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}response_time_ms'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      source: $AttemptTableTable.$convertersourcen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        ),
      ),
      expectedMidi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_midi'],
      ),
      receivedMidi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_midi'],
      ),
      offsetCents: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}offset_cents'],
      ),
      correctOption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_option'],
      ),
      chosenOption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chosen_option'],
      ),
      isTrusted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_trusted'],
      )!,
      holdMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hold_ms'],
      ),
    );
  }

  @override
  $AttemptTableTable createAlias(String alias) {
    return $AttemptTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ExerciseKind, String, String> $converterkind =
      const EnumNameConverter<ExerciseKind>(ExerciseKind.values);
  static JsonTypeConverter2<Instrument, String, String> $converterinstrument =
      const EnumNameConverter<Instrument>(Instrument.values);
  static JsonTypeConverter2<NoteSource, String, String> $convertersource =
      const EnumNameConverter<NoteSource>(NoteSource.values);
  static JsonTypeConverter2<NoteSource?, String?, String?> $convertersourcen =
      JsonTypeConverter2.asNullable($convertersource);
}

class AttemptRow extends DataClass implements Insertable<AttemptRow> {
  final int id;
  final String exerciseId;
  final ExerciseKind kind;
  final Instrument instrument;
  final bool isCorrect;
  final int responseTimeMs;
  final int createdAtMs;
  final NoteSource? source;
  final int? expectedMidi;
  final int? receivedMidi;
  final double? offsetCents;
  final String? correctOption;
  final String? chosenOption;

  /// Added in schema 3: "La toqué bien" (trust me).
  final bool isTrusted;

  /// Added in schema 4: how long a note was held in tune (RF-13).
  final int? holdMs;
  const AttemptRow({
    required this.id,
    required this.exerciseId,
    required this.kind,
    required this.instrument,
    required this.isCorrect,
    required this.responseTimeMs,
    required this.createdAtMs,
    this.source,
    this.expectedMidi,
    this.receivedMidi,
    this.offsetCents,
    this.correctOption,
    this.chosenOption,
    required this.isTrusted,
    this.holdMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exercise_id'] = Variable<String>(exerciseId);
    {
      map['kind'] = Variable<String>(
        $AttemptTableTable.$converterkind.toSql(kind),
      );
    }
    {
      map['instrument'] = Variable<String>(
        $AttemptTableTable.$converterinstrument.toSql(instrument),
      );
    }
    map['is_correct'] = Variable<bool>(isCorrect);
    map['response_time_ms'] = Variable<int>(responseTimeMs);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(
        $AttemptTableTable.$convertersourcen.toSql(source),
      );
    }
    if (!nullToAbsent || expectedMidi != null) {
      map['expected_midi'] = Variable<int>(expectedMidi);
    }
    if (!nullToAbsent || receivedMidi != null) {
      map['received_midi'] = Variable<int>(receivedMidi);
    }
    if (!nullToAbsent || offsetCents != null) {
      map['offset_cents'] = Variable<double>(offsetCents);
    }
    if (!nullToAbsent || correctOption != null) {
      map['correct_option'] = Variable<String>(correctOption);
    }
    if (!nullToAbsent || chosenOption != null) {
      map['chosen_option'] = Variable<String>(chosenOption);
    }
    map['is_trusted'] = Variable<bool>(isTrusted);
    if (!nullToAbsent || holdMs != null) {
      map['hold_ms'] = Variable<int>(holdMs);
    }
    return map;
  }

  AttemptTableCompanion toCompanion(bool nullToAbsent) {
    return AttemptTableCompanion(
      id: Value(id),
      exerciseId: Value(exerciseId),
      kind: Value(kind),
      instrument: Value(instrument),
      isCorrect: Value(isCorrect),
      responseTimeMs: Value(responseTimeMs),
      createdAtMs: Value(createdAtMs),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      expectedMidi: expectedMidi == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedMidi),
      receivedMidi: receivedMidi == null && nullToAbsent
          ? const Value.absent()
          : Value(receivedMidi),
      offsetCents: offsetCents == null && nullToAbsent
          ? const Value.absent()
          : Value(offsetCents),
      correctOption: correctOption == null && nullToAbsent
          ? const Value.absent()
          : Value(correctOption),
      chosenOption: chosenOption == null && nullToAbsent
          ? const Value.absent()
          : Value(chosenOption),
      isTrusted: Value(isTrusted),
      holdMs: holdMs == null && nullToAbsent
          ? const Value.absent()
          : Value(holdMs),
    );
  }

  factory AttemptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttemptRow(
      id: serializer.fromJson<int>(json['id']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      kind: $AttemptTableTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      instrument: $AttemptTableTable.$converterinstrument.fromJson(
        serializer.fromJson<String>(json['instrument']),
      ),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      responseTimeMs: serializer.fromJson<int>(json['responseTimeMs']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      source: $AttemptTableTable.$convertersourcen.fromJson(
        serializer.fromJson<String?>(json['source']),
      ),
      expectedMidi: serializer.fromJson<int?>(json['expectedMidi']),
      receivedMidi: serializer.fromJson<int?>(json['receivedMidi']),
      offsetCents: serializer.fromJson<double?>(json['offsetCents']),
      correctOption: serializer.fromJson<String?>(json['correctOption']),
      chosenOption: serializer.fromJson<String?>(json['chosenOption']),
      isTrusted: serializer.fromJson<bool>(json['isTrusted']),
      holdMs: serializer.fromJson<int?>(json['holdMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'kind': serializer.toJson<String>(
        $AttemptTableTable.$converterkind.toJson(kind),
      ),
      'instrument': serializer.toJson<String>(
        $AttemptTableTable.$converterinstrument.toJson(instrument),
      ),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'responseTimeMs': serializer.toJson<int>(responseTimeMs),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'source': serializer.toJson<String?>(
        $AttemptTableTable.$convertersourcen.toJson(source),
      ),
      'expectedMidi': serializer.toJson<int?>(expectedMidi),
      'receivedMidi': serializer.toJson<int?>(receivedMidi),
      'offsetCents': serializer.toJson<double?>(offsetCents),
      'correctOption': serializer.toJson<String?>(correctOption),
      'chosenOption': serializer.toJson<String?>(chosenOption),
      'isTrusted': serializer.toJson<bool>(isTrusted),
      'holdMs': serializer.toJson<int?>(holdMs),
    };
  }

  AttemptRow copyWith({
    int? id,
    String? exerciseId,
    ExerciseKind? kind,
    Instrument? instrument,
    bool? isCorrect,
    int? responseTimeMs,
    int? createdAtMs,
    Value<NoteSource?> source = const Value.absent(),
    Value<int?> expectedMidi = const Value.absent(),
    Value<int?> receivedMidi = const Value.absent(),
    Value<double?> offsetCents = const Value.absent(),
    Value<String?> correctOption = const Value.absent(),
    Value<String?> chosenOption = const Value.absent(),
    bool? isTrusted,
    Value<int?> holdMs = const Value.absent(),
  }) => AttemptRow(
    id: id ?? this.id,
    exerciseId: exerciseId ?? this.exerciseId,
    kind: kind ?? this.kind,
    instrument: instrument ?? this.instrument,
    isCorrect: isCorrect ?? this.isCorrect,
    responseTimeMs: responseTimeMs ?? this.responseTimeMs,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    source: source.present ? source.value : this.source,
    expectedMidi: expectedMidi.present ? expectedMidi.value : this.expectedMidi,
    receivedMidi: receivedMidi.present ? receivedMidi.value : this.receivedMidi,
    offsetCents: offsetCents.present ? offsetCents.value : this.offsetCents,
    correctOption: correctOption.present
        ? correctOption.value
        : this.correctOption,
    chosenOption: chosenOption.present ? chosenOption.value : this.chosenOption,
    isTrusted: isTrusted ?? this.isTrusted,
    holdMs: holdMs.present ? holdMs.value : this.holdMs,
  );
  AttemptRow copyWithCompanion(AttemptTableCompanion data) {
    return AttemptRow(
      id: data.id.present ? data.id.value : this.id,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      kind: data.kind.present ? data.kind.value : this.kind,
      instrument: data.instrument.present
          ? data.instrument.value
          : this.instrument,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      responseTimeMs: data.responseTimeMs.present
          ? data.responseTimeMs.value
          : this.responseTimeMs,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      source: data.source.present ? data.source.value : this.source,
      expectedMidi: data.expectedMidi.present
          ? data.expectedMidi.value
          : this.expectedMidi,
      receivedMidi: data.receivedMidi.present
          ? data.receivedMidi.value
          : this.receivedMidi,
      offsetCents: data.offsetCents.present
          ? data.offsetCents.value
          : this.offsetCents,
      correctOption: data.correctOption.present
          ? data.correctOption.value
          : this.correctOption,
      chosenOption: data.chosenOption.present
          ? data.chosenOption.value
          : this.chosenOption,
      isTrusted: data.isTrusted.present ? data.isTrusted.value : this.isTrusted,
      holdMs: data.holdMs.present ? data.holdMs.value : this.holdMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttemptRow(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('kind: $kind, ')
          ..write('instrument: $instrument, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('responseTimeMs: $responseTimeMs, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('source: $source, ')
          ..write('expectedMidi: $expectedMidi, ')
          ..write('receivedMidi: $receivedMidi, ')
          ..write('offsetCents: $offsetCents, ')
          ..write('correctOption: $correctOption, ')
          ..write('chosenOption: $chosenOption, ')
          ..write('isTrusted: $isTrusted, ')
          ..write('holdMs: $holdMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    exerciseId,
    kind,
    instrument,
    isCorrect,
    responseTimeMs,
    createdAtMs,
    source,
    expectedMidi,
    receivedMidi,
    offsetCents,
    correctOption,
    chosenOption,
    isTrusted,
    holdMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttemptRow &&
          other.id == this.id &&
          other.exerciseId == this.exerciseId &&
          other.kind == this.kind &&
          other.instrument == this.instrument &&
          other.isCorrect == this.isCorrect &&
          other.responseTimeMs == this.responseTimeMs &&
          other.createdAtMs == this.createdAtMs &&
          other.source == this.source &&
          other.expectedMidi == this.expectedMidi &&
          other.receivedMidi == this.receivedMidi &&
          other.offsetCents == this.offsetCents &&
          other.correctOption == this.correctOption &&
          other.chosenOption == this.chosenOption &&
          other.isTrusted == this.isTrusted &&
          other.holdMs == this.holdMs);
}

class AttemptTableCompanion extends UpdateCompanion<AttemptRow> {
  final Value<int> id;
  final Value<String> exerciseId;
  final Value<ExerciseKind> kind;
  final Value<Instrument> instrument;
  final Value<bool> isCorrect;
  final Value<int> responseTimeMs;
  final Value<int> createdAtMs;
  final Value<NoteSource?> source;
  final Value<int?> expectedMidi;
  final Value<int?> receivedMidi;
  final Value<double?> offsetCents;
  final Value<String?> correctOption;
  final Value<String?> chosenOption;
  final Value<bool> isTrusted;
  final Value<int?> holdMs;
  const AttemptTableCompanion({
    this.id = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.kind = const Value.absent(),
    this.instrument = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.responseTimeMs = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.source = const Value.absent(),
    this.expectedMidi = const Value.absent(),
    this.receivedMidi = const Value.absent(),
    this.offsetCents = const Value.absent(),
    this.correctOption = const Value.absent(),
    this.chosenOption = const Value.absent(),
    this.isTrusted = const Value.absent(),
    this.holdMs = const Value.absent(),
  });
  AttemptTableCompanion.insert({
    this.id = const Value.absent(),
    required String exerciseId,
    required ExerciseKind kind,
    required Instrument instrument,
    required bool isCorrect,
    required int responseTimeMs,
    required int createdAtMs,
    this.source = const Value.absent(),
    this.expectedMidi = const Value.absent(),
    this.receivedMidi = const Value.absent(),
    this.offsetCents = const Value.absent(),
    this.correctOption = const Value.absent(),
    this.chosenOption = const Value.absent(),
    this.isTrusted = const Value.absent(),
    this.holdMs = const Value.absent(),
  }) : exerciseId = Value(exerciseId),
       kind = Value(kind),
       instrument = Value(instrument),
       isCorrect = Value(isCorrect),
       responseTimeMs = Value(responseTimeMs),
       createdAtMs = Value(createdAtMs);
  static Insertable<AttemptRow> custom({
    Expression<int>? id,
    Expression<String>? exerciseId,
    Expression<String>? kind,
    Expression<String>? instrument,
    Expression<bool>? isCorrect,
    Expression<int>? responseTimeMs,
    Expression<int>? createdAtMs,
    Expression<String>? source,
    Expression<int>? expectedMidi,
    Expression<int>? receivedMidi,
    Expression<double>? offsetCents,
    Expression<String>? correctOption,
    Expression<String>? chosenOption,
    Expression<bool>? isTrusted,
    Expression<int>? holdMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (kind != null) 'kind': kind,
      if (instrument != null) 'instrument': instrument,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (responseTimeMs != null) 'response_time_ms': responseTimeMs,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (source != null) 'source': source,
      if (expectedMidi != null) 'expected_midi': expectedMidi,
      if (receivedMidi != null) 'received_midi': receivedMidi,
      if (offsetCents != null) 'offset_cents': offsetCents,
      if (correctOption != null) 'correct_option': correctOption,
      if (chosenOption != null) 'chosen_option': chosenOption,
      if (isTrusted != null) 'is_trusted': isTrusted,
      if (holdMs != null) 'hold_ms': holdMs,
    });
  }

  AttemptTableCompanion copyWith({
    Value<int>? id,
    Value<String>? exerciseId,
    Value<ExerciseKind>? kind,
    Value<Instrument>? instrument,
    Value<bool>? isCorrect,
    Value<int>? responseTimeMs,
    Value<int>? createdAtMs,
    Value<NoteSource?>? source,
    Value<int?>? expectedMidi,
    Value<int?>? receivedMidi,
    Value<double?>? offsetCents,
    Value<String?>? correctOption,
    Value<String?>? chosenOption,
    Value<bool>? isTrusted,
    Value<int?>? holdMs,
  }) {
    return AttemptTableCompanion(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      kind: kind ?? this.kind,
      instrument: instrument ?? this.instrument,
      isCorrect: isCorrect ?? this.isCorrect,
      responseTimeMs: responseTimeMs ?? this.responseTimeMs,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      source: source ?? this.source,
      expectedMidi: expectedMidi ?? this.expectedMidi,
      receivedMidi: receivedMidi ?? this.receivedMidi,
      offsetCents: offsetCents ?? this.offsetCents,
      correctOption: correctOption ?? this.correctOption,
      chosenOption: chosenOption ?? this.chosenOption,
      isTrusted: isTrusted ?? this.isTrusted,
      holdMs: holdMs ?? this.holdMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $AttemptTableTable.$converterkind.toSql(kind.value),
      );
    }
    if (instrument.present) {
      map['instrument'] = Variable<String>(
        $AttemptTableTable.$converterinstrument.toSql(instrument.value),
      );
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (responseTimeMs.present) {
      map['response_time_ms'] = Variable<int>(responseTimeMs.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $AttemptTableTable.$convertersourcen.toSql(source.value),
      );
    }
    if (expectedMidi.present) {
      map['expected_midi'] = Variable<int>(expectedMidi.value);
    }
    if (receivedMidi.present) {
      map['received_midi'] = Variable<int>(receivedMidi.value);
    }
    if (offsetCents.present) {
      map['offset_cents'] = Variable<double>(offsetCents.value);
    }
    if (correctOption.present) {
      map['correct_option'] = Variable<String>(correctOption.value);
    }
    if (chosenOption.present) {
      map['chosen_option'] = Variable<String>(chosenOption.value);
    }
    if (isTrusted.present) {
      map['is_trusted'] = Variable<bool>(isTrusted.value);
    }
    if (holdMs.present) {
      map['hold_ms'] = Variable<int>(holdMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttemptTableCompanion(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('kind: $kind, ')
          ..write('instrument: $instrument, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('responseTimeMs: $responseTimeMs, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('source: $source, ')
          ..write('expectedMidi: $expectedMidi, ')
          ..write('receivedMidi: $receivedMidi, ')
          ..write('offsetCents: $offsetCents, ')
          ..write('correctOption: $correctOption, ')
          ..write('chosenOption: $chosenOption, ')
          ..write('isTrusted: $isTrusted, ')
          ..write('holdMs: $holdMs')
          ..write(')'))
        .toString();
  }
}

abstract class _$TonicaDatabase extends GeneratedDatabase {
  _$TonicaDatabase(QueryExecutor e) : super(e);
  $TonicaDatabaseManager get managers => $TonicaDatabaseManager(this);
  late final $ProfileTableTable profileTable = $ProfileTableTable(this);
  late final $AttemptTableTable attemptTable = $AttemptTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profileTable,
    attemptTable,
  ];
}

typedef $$ProfileTableTableCreateCompanionBuilder =
    ProfileTableCompanion Function({
      Value<int> id,
      required Instrument instrument,
      required SkillLevel level,
      required int createdAtMs,
      Value<double?> noiseFloorDb,
      Value<int?> reminderMinutes,
    });
typedef $$ProfileTableTableUpdateCompanionBuilder =
    ProfileTableCompanion Function({
      Value<int> id,
      Value<Instrument> instrument,
      Value<SkillLevel> level,
      Value<int> createdAtMs,
      Value<double?> noiseFloorDb,
      Value<int?> reminderMinutes,
    });

class $$ProfileTableTableFilterComposer
    extends Composer<_$TonicaDatabase, $ProfileTableTable> {
  $$ProfileTableTableFilterComposer({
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

  ColumnWithTypeConverterFilters<Instrument, Instrument, String>
  get instrument => $composableBuilder(
    column: $table.instrument,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<SkillLevel, SkillLevel, String> get level =>
      $composableBuilder(
        column: $table.level,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get noiseFloorDb => $composableBuilder(
    column: $table.noiseFloorDb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfileTableTableOrderingComposer
    extends Composer<_$TonicaDatabase, $ProfileTableTable> {
  $$ProfileTableTableOrderingComposer({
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

  ColumnOrderings<String> get instrument => $composableBuilder(
    column: $table.instrument,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get noiseFloorDb => $composableBuilder(
    column: $table.noiseFloorDb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfileTableTableAnnotationComposer
    extends Composer<_$TonicaDatabase, $ProfileTableTable> {
  $$ProfileTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Instrument, String> get instrument =>
      $composableBuilder(
        column: $table.instrument,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<SkillLevel, String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get noiseFloorDb => $composableBuilder(
    column: $table.noiseFloorDb,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => column,
  );
}

class $$ProfileTableTableTableManager
    extends
        RootTableManager<
          _$TonicaDatabase,
          $ProfileTableTable,
          ProfileRow,
          $$ProfileTableTableFilterComposer,
          $$ProfileTableTableOrderingComposer,
          $$ProfileTableTableAnnotationComposer,
          $$ProfileTableTableCreateCompanionBuilder,
          $$ProfileTableTableUpdateCompanionBuilder,
          (
            ProfileRow,
            BaseReferences<_$TonicaDatabase, $ProfileTableTable, ProfileRow>,
          ),
          ProfileRow,
          PrefetchHooks Function()
        > {
  $$ProfileTableTableTableManager(_$TonicaDatabase db, $ProfileTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfileTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfileTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfileTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<Instrument> instrument = const Value.absent(),
                Value<SkillLevel> level = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<double?> noiseFloorDb = const Value.absent(),
                Value<int?> reminderMinutes = const Value.absent(),
              }) => ProfileTableCompanion(
                id: id,
                instrument: instrument,
                level: level,
                createdAtMs: createdAtMs,
                noiseFloorDb: noiseFloorDb,
                reminderMinutes: reminderMinutes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required Instrument instrument,
                required SkillLevel level,
                required int createdAtMs,
                Value<double?> noiseFloorDb = const Value.absent(),
                Value<int?> reminderMinutes = const Value.absent(),
              }) => ProfileTableCompanion.insert(
                id: id,
                instrument: instrument,
                level: level,
                createdAtMs: createdAtMs,
                noiseFloorDb: noiseFloorDb,
                reminderMinutes: reminderMinutes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfileTableTable, ProfileRow>(table),
                  BaseReferences<
                    _$TonicaDatabase,
                    $ProfileTableTable,
                    ProfileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfileTableTableProcessedTableManager =
    ProcessedTableManager<
      _$TonicaDatabase,
      $ProfileTableTable,
      ProfileRow,
      $$ProfileTableTableFilterComposer,
      $$ProfileTableTableOrderingComposer,
      $$ProfileTableTableAnnotationComposer,
      $$ProfileTableTableCreateCompanionBuilder,
      $$ProfileTableTableUpdateCompanionBuilder,
      (
        ProfileRow,
        BaseReferences<_$TonicaDatabase, $ProfileTableTable, ProfileRow>,
      ),
      ProfileRow,
      PrefetchHooks Function()
    >;
typedef $$AttemptTableTableCreateCompanionBuilder =
    AttemptTableCompanion Function({
      Value<int> id,
      required String exerciseId,
      required ExerciseKind kind,
      required Instrument instrument,
      required bool isCorrect,
      required int responseTimeMs,
      required int createdAtMs,
      Value<NoteSource?> source,
      Value<int?> expectedMidi,
      Value<int?> receivedMidi,
      Value<double?> offsetCents,
      Value<String?> correctOption,
      Value<String?> chosenOption,
      Value<bool> isTrusted,
      Value<int?> holdMs,
    });
typedef $$AttemptTableTableUpdateCompanionBuilder =
    AttemptTableCompanion Function({
      Value<int> id,
      Value<String> exerciseId,
      Value<ExerciseKind> kind,
      Value<Instrument> instrument,
      Value<bool> isCorrect,
      Value<int> responseTimeMs,
      Value<int> createdAtMs,
      Value<NoteSource?> source,
      Value<int?> expectedMidi,
      Value<int?> receivedMidi,
      Value<double?> offsetCents,
      Value<String?> correctOption,
      Value<String?> chosenOption,
      Value<bool> isTrusted,
      Value<int?> holdMs,
    });

class $$AttemptTableTableFilterComposer
    extends Composer<_$TonicaDatabase, $AttemptTableTable> {
  $$AttemptTableTableFilterComposer({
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

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExerciseKind, ExerciseKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Instrument, Instrument, String>
  get instrument => $composableBuilder(
    column: $table.instrument,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<NoteSource?, NoteSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get expectedMidi => $composableBuilder(
    column: $table.expectedMidi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedMidi => $composableBuilder(
    column: $table.receivedMidi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get offsetCents => $composableBuilder(
    column: $table.offsetCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chosenOption => $composableBuilder(
    column: $table.chosenOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTrusted => $composableBuilder(
    column: $table.isTrusted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get holdMs => $composableBuilder(
    column: $table.holdMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttemptTableTableOrderingComposer
    extends Composer<_$TonicaDatabase, $AttemptTableTable> {
  $$AttemptTableTableOrderingComposer({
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

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instrument => $composableBuilder(
    column: $table.instrument,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedMidi => $composableBuilder(
    column: $table.expectedMidi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedMidi => $composableBuilder(
    column: $table.receivedMidi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get offsetCents => $composableBuilder(
    column: $table.offsetCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chosenOption => $composableBuilder(
    column: $table.chosenOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTrusted => $composableBuilder(
    column: $table.isTrusted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get holdMs => $composableBuilder(
    column: $table.holdMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttemptTableTableAnnotationComposer
    extends Composer<_$TonicaDatabase, $AttemptTableTable> {
  $$AttemptTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ExerciseKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Instrument, String> get instrument =>
      $composableBuilder(
        column: $table.instrument,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<NoteSource?, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get expectedMidi => $composableBuilder(
    column: $table.expectedMidi,
    builder: (column) => column,
  );

  GeneratedColumn<int> get receivedMidi => $composableBuilder(
    column: $table.receivedMidi,
    builder: (column) => column,
  );

  GeneratedColumn<double> get offsetCents => $composableBuilder(
    column: $table.offsetCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chosenOption => $composableBuilder(
    column: $table.chosenOption,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTrusted =>
      $composableBuilder(column: $table.isTrusted, builder: (column) => column);

  GeneratedColumn<int> get holdMs =>
      $composableBuilder(column: $table.holdMs, builder: (column) => column);
}

class $$AttemptTableTableTableManager
    extends
        RootTableManager<
          _$TonicaDatabase,
          $AttemptTableTable,
          AttemptRow,
          $$AttemptTableTableFilterComposer,
          $$AttemptTableTableOrderingComposer,
          $$AttemptTableTableAnnotationComposer,
          $$AttemptTableTableCreateCompanionBuilder,
          $$AttemptTableTableUpdateCompanionBuilder,
          (
            AttemptRow,
            BaseReferences<_$TonicaDatabase, $AttemptTableTable, AttemptRow>,
          ),
          AttemptRow,
          PrefetchHooks Function()
        > {
  $$AttemptTableTableTableManager(_$TonicaDatabase db, $AttemptTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttemptTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttemptTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttemptTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<ExerciseKind> kind = const Value.absent(),
                Value<Instrument> instrument = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<int> responseTimeMs = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<NoteSource?> source = const Value.absent(),
                Value<int?> expectedMidi = const Value.absent(),
                Value<int?> receivedMidi = const Value.absent(),
                Value<double?> offsetCents = const Value.absent(),
                Value<String?> correctOption = const Value.absent(),
                Value<String?> chosenOption = const Value.absent(),
                Value<bool> isTrusted = const Value.absent(),
                Value<int?> holdMs = const Value.absent(),
              }) => AttemptTableCompanion(
                id: id,
                exerciseId: exerciseId,
                kind: kind,
                instrument: instrument,
                isCorrect: isCorrect,
                responseTimeMs: responseTimeMs,
                createdAtMs: createdAtMs,
                source: source,
                expectedMidi: expectedMidi,
                receivedMidi: receivedMidi,
                offsetCents: offsetCents,
                correctOption: correctOption,
                chosenOption: chosenOption,
                isTrusted: isTrusted,
                holdMs: holdMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String exerciseId,
                required ExerciseKind kind,
                required Instrument instrument,
                required bool isCorrect,
                required int responseTimeMs,
                required int createdAtMs,
                Value<NoteSource?> source = const Value.absent(),
                Value<int?> expectedMidi = const Value.absent(),
                Value<int?> receivedMidi = const Value.absent(),
                Value<double?> offsetCents = const Value.absent(),
                Value<String?> correctOption = const Value.absent(),
                Value<String?> chosenOption = const Value.absent(),
                Value<bool> isTrusted = const Value.absent(),
                Value<int?> holdMs = const Value.absent(),
              }) => AttemptTableCompanion.insert(
                id: id,
                exerciseId: exerciseId,
                kind: kind,
                instrument: instrument,
                isCorrect: isCorrect,
                responseTimeMs: responseTimeMs,
                createdAtMs: createdAtMs,
                source: source,
                expectedMidi: expectedMidi,
                receivedMidi: receivedMidi,
                offsetCents: offsetCents,
                correctOption: correctOption,
                chosenOption: chosenOption,
                isTrusted: isTrusted,
                holdMs: holdMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttemptTableTable, AttemptRow>(table),
                  BaseReferences<
                    _$TonicaDatabase,
                    $AttemptTableTable,
                    AttemptRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttemptTableTableProcessedTableManager =
    ProcessedTableManager<
      _$TonicaDatabase,
      $AttemptTableTable,
      AttemptRow,
      $$AttemptTableTableFilterComposer,
      $$AttemptTableTableOrderingComposer,
      $$AttemptTableTableAnnotationComposer,
      $$AttemptTableTableCreateCompanionBuilder,
      $$AttemptTableTableUpdateCompanionBuilder,
      (
        AttemptRow,
        BaseReferences<_$TonicaDatabase, $AttemptTableTable, AttemptRow>,
      ),
      AttemptRow,
      PrefetchHooks Function()
    >;

class $TonicaDatabaseManager {
  final _$TonicaDatabase _db;
  $TonicaDatabaseManager(this._db);
  $$ProfileTableTableTableManager get profileTable =>
      $$ProfileTableTableTableManager(_db, _db.profileTable);
  $$AttemptTableTableTableManager get attemptTable =>
      $$AttemptTableTableTableManager(_db, _db.attemptTable);
}
