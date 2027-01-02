// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, ActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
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
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<int> colour = GeneratedColumn<int>(
    'colour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<int> start = GeneratedColumn<int>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lengthMeta = const VerificationMeta('length');
  @override
  late final GeneratedColumn<int> length = GeneratedColumn<int>(
    'length',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _leadMeta = const VerificationMeta('lead');
  @override
  late final GeneratedColumn<int> lead = GeneratedColumn<int>(
    'lead',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _markMeta = const VerificationMeta('mark');
  @override
  late final GeneratedColumn<int> mark = GeneratedColumn<int>(
    'mark',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _actualStartMeta = const VerificationMeta(
    'actualStart',
  );
  @override
  late final GeneratedColumn<int> actualStart = GeneratedColumn<int>(
    'actual_start',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualLengthMeta = const VerificationMeta(
    'actualLength',
  );
  @override
  late final GeneratedColumn<int> actualLength = GeneratedColumn<int>(
    'actual_length',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    name,
    emoji,
    colour,
    start,
    length,
    note,
    lead,
    mark,
    actualStart,
    actualLength,
    day,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    } else if (isInserting) {
      context.missing(_emojiMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    } else if (isInserting) {
      context.missing(_colourMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('length')) {
      context.handle(
        _lengthMeta,
        length.isAcceptableOrUnknown(data['length']!, _lengthMeta),
      );
    } else if (isInserting) {
      context.missing(_lengthMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('lead')) {
      context.handle(
        _leadMeta,
        lead.isAcceptableOrUnknown(data['lead']!, _leadMeta),
      );
    }
    if (data.containsKey('mark')) {
      context.handle(
        _markMeta,
        mark.isAcceptableOrUnknown(data['mark']!, _markMeta),
      );
    }
    if (data.containsKey('actual_start')) {
      context.handle(
        _actualStartMeta,
        actualStart.isAcceptableOrUnknown(
          data['actual_start']!,
          _actualStartMeta,
        ),
      );
    }
    if (data.containsKey('actual_length')) {
      context.handle(
        _actualLengthMeta,
        actualLength.isAcceptableOrUnknown(
          data['actual_length']!,
          _actualLengthMeta,
        ),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}colour'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start'],
      )!,
      length: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}length'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      lead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lead'],
      ),
      mark: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mark'],
      )!,
      actualStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_start'],
      ),
      actualLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_length'],
      ),
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }
}

class ActivityRow extends DataClass implements Insertable<ActivityRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final String emoji;
  final int colour;
  final int start;
  final int length;
  final String note;
  final int? lead;

  /// 0 open, 1 done, 2 skipped.
  final int mark;
  final int? actualStart;
  final int? actualLength;
  final int day;
  const ActivityRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.emoji,
    required this.colour,
    required this.start,
    required this.length,
    required this.note,
    this.lead,
    required this.mark,
    this.actualStart,
    this.actualLength,
    required this.day,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['name'] = Variable<String>(name);
    map['emoji'] = Variable<String>(emoji);
    map['colour'] = Variable<int>(colour);
    map['start'] = Variable<int>(start);
    map['length'] = Variable<int>(length);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || lead != null) {
      map['lead'] = Variable<int>(lead);
    }
    map['mark'] = Variable<int>(mark);
    if (!nullToAbsent || actualStart != null) {
      map['actual_start'] = Variable<int>(actualStart);
    }
    if (!nullToAbsent || actualLength != null) {
      map['actual_length'] = Variable<int>(actualLength);
    }
    map['day'] = Variable<int>(day);
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      name: Value(name),
      emoji: Value(emoji),
      colour: Value(colour),
      start: Value(start),
      length: Value(length),
      note: Value(note),
      lead: lead == null && nullToAbsent ? const Value.absent() : Value(lead),
      mark: Value(mark),
      actualStart: actualStart == null && nullToAbsent
          ? const Value.absent()
          : Value(actualStart),
      actualLength: actualLength == null && nullToAbsent
          ? const Value.absent()
          : Value(actualLength),
      day: Value(day),
    );
  }

  factory ActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      emoji: serializer.fromJson<String>(json['emoji']),
      colour: serializer.fromJson<int>(json['colour']),
      start: serializer.fromJson<int>(json['start']),
      length: serializer.fromJson<int>(json['length']),
      note: serializer.fromJson<String>(json['note']),
      lead: serializer.fromJson<int?>(json['lead']),
      mark: serializer.fromJson<int>(json['mark']),
      actualStart: serializer.fromJson<int?>(json['actualStart']),
      actualLength: serializer.fromJson<int?>(json['actualLength']),
      day: serializer.fromJson<int>(json['day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'name': serializer.toJson<String>(name),
      'emoji': serializer.toJson<String>(emoji),
      'colour': serializer.toJson<int>(colour),
      'start': serializer.toJson<int>(start),
      'length': serializer.toJson<int>(length),
      'note': serializer.toJson<String>(note),
      'lead': serializer.toJson<int?>(lead),
      'mark': serializer.toJson<int>(mark),
      'actualStart': serializer.toJson<int?>(actualStart),
      'actualLength': serializer.toJson<int?>(actualLength),
      'day': serializer.toJson<int>(day),
    };
  }

  ActivityRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    String? emoji,
    int? colour,
    int? start,
    int? length,
    String? note,
    Value<int?> lead = const Value.absent(),
    int? mark,
    Value<int?> actualStart = const Value.absent(),
    Value<int?> actualLength = const Value.absent(),
    int? day,
  }) => ActivityRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    colour: colour ?? this.colour,
    start: start ?? this.start,
    length: length ?? this.length,
    note: note ?? this.note,
    lead: lead.present ? lead.value : this.lead,
    mark: mark ?? this.mark,
    actualStart: actualStart.present ? actualStart.value : this.actualStart,
    actualLength: actualLength.present ? actualLength.value : this.actualLength,
    day: day ?? this.day,
  );
  ActivityRow copyWithCompanion(ActivitiesCompanion data) {
    return ActivityRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      colour: data.colour.present ? data.colour.value : this.colour,
      start: data.start.present ? data.start.value : this.start,
      length: data.length.present ? data.length.value : this.length,
      note: data.note.present ? data.note.value : this.note,
      lead: data.lead.present ? data.lead.value : this.lead,
      mark: data.mark.present ? data.mark.value : this.mark,
      actualStart: data.actualStart.present
          ? data.actualStart.value
          : this.actualStart,
      actualLength: data.actualLength.present
          ? data.actualLength.value
          : this.actualLength,
      day: data.day.present ? data.day.value : this.day,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('colour: $colour, ')
          ..write('start: $start, ')
          ..write('length: $length, ')
          ..write('note: $note, ')
          ..write('lead: $lead, ')
          ..write('mark: $mark, ')
          ..write('actualStart: $actualStart, ')
          ..write('actualLength: $actualLength, ')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    name,
    emoji,
    colour,
    start,
    length,
    note,
    lead,
    mark,
    actualStart,
    actualLength,
    day,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.emoji == this.emoji &&
          other.colour == this.colour &&
          other.start == this.start &&
          other.length == this.length &&
          other.note == this.note &&
          other.lead == this.lead &&
          other.mark == this.mark &&
          other.actualStart == this.actualStart &&
          other.actualLength == this.actualLength &&
          other.day == this.day);
}

class ActivitiesCompanion extends UpdateCompanion<ActivityRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> name;
  final Value<String> emoji;
  final Value<int> colour;
  final Value<int> start;
  final Value<int> length;
  final Value<String> note;
  final Value<int?> lead;
  final Value<int> mark;
  final Value<int?> actualStart;
  final Value<int?> actualLength;
  final Value<int> day;
  final Value<int> rowid;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.emoji = const Value.absent(),
    this.colour = const Value.absent(),
    this.start = const Value.absent(),
    this.length = const Value.absent(),
    this.note = const Value.absent(),
    this.lead = const Value.absent(),
    this.mark = const Value.absent(),
    this.actualStart = const Value.absent(),
    this.actualLength = const Value.absent(),
    this.day = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String name,
    required String emoji,
    required int colour,
    required int start,
    required int length,
    this.note = const Value.absent(),
    this.lead = const Value.absent(),
    this.mark = const Value.absent(),
    this.actualStart = const Value.absent(),
    this.actualLength = const Value.absent(),
    required int day,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       emoji = Value(emoji),
       colour = Value(colour),
       start = Value(start),
       length = Value(length),
       day = Value(day);
  static Insertable<ActivityRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? name,
    Expression<String>? emoji,
    Expression<int>? colour,
    Expression<int>? start,
    Expression<int>? length,
    Expression<String>? note,
    Expression<int>? lead,
    Expression<int>? mark,
    Expression<int>? actualStart,
    Expression<int>? actualLength,
    Expression<int>? day,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (emoji != null) 'emoji': emoji,
      if (colour != null) 'colour': colour,
      if (start != null) 'start': start,
      if (length != null) 'length': length,
      if (note != null) 'note': note,
      if (lead != null) 'lead': lead,
      if (mark != null) 'mark': mark,
      if (actualStart != null) 'actual_start': actualStart,
      if (actualLength != null) 'actual_length': actualLength,
      if (day != null) 'day': day,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivitiesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? name,
    Value<String>? emoji,
    Value<int>? colour,
    Value<int>? start,
    Value<int>? length,
    Value<String>? note,
    Value<int?>? lead,
    Value<int>? mark,
    Value<int?>? actualStart,
    Value<int?>? actualLength,
    Value<int>? day,
    Value<int>? rowid,
  }) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colour: colour ?? this.colour,
      start: start ?? this.start,
      length: length ?? this.length,
      note: note ?? this.note,
      lead: lead ?? this.lead,
      mark: mark ?? this.mark,
      actualStart: actualStart ?? this.actualStart,
      actualLength: actualLength ?? this.actualLength,
      day: day ?? this.day,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (colour.present) {
      map['colour'] = Variable<int>(colour.value);
    }
    if (start.present) {
      map['start'] = Variable<int>(start.value);
    }
    if (length.present) {
      map['length'] = Variable<int>(length.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (lead.present) {
      map['lead'] = Variable<int>(lead.value);
    }
    if (mark.present) {
      map['mark'] = Variable<int>(mark.value);
    }
    if (actualStart.present) {
      map['actual_start'] = Variable<int>(actualStart.value);
    }
    if (actualLength.present) {
      map['actual_length'] = Variable<int>(actualLength.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('colour: $colour, ')
          ..write('start: $start, ')
          ..write('length: $length, ')
          ..write('note: $note, ')
          ..write('lead: $lead, ')
          ..write('mark: $mark, ')
          ..write('actualStart: $actualStart, ')
          ..write('actualLength: $actualLength, ')
          ..write('day: $day, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutinesTable extends Routines
    with TableInfo<$RoutinesTable, RoutineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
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
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, name, emoji];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    } else if (isInserting) {
      context.missing(_emojiMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
    );
  }

  @override
  $RoutinesTable createAlias(String alias) {
    return $RoutinesTable(attachedDatabase, alias);
  }
}

class RoutineRow extends DataClass implements Insertable<RoutineRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final String emoji;
  const RoutineRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.emoji,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['name'] = Variable<String>(name);
    map['emoji'] = Variable<String>(emoji);
    return map;
  }

  RoutinesCompanion toCompanion(bool nullToAbsent) {
    return RoutinesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      name: Value(name),
      emoji: Value(emoji),
    );
  }

  factory RoutineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      emoji: serializer.fromJson<String>(json['emoji']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'name': serializer.toJson<String>(name),
      'emoji': serializer.toJson<String>(emoji),
    };
  }

  RoutineRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    String? emoji,
  }) => RoutineRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
  );
  RoutineRow copyWithCompanion(RoutinesCompanion data) {
    return RoutineRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, name, emoji);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.emoji == this.emoji);
}

class RoutinesCompanion extends UpdateCompanion<RoutineRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> name;
  final Value<String> emoji;
  final Value<int> rowid;
  const RoutinesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.emoji = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutinesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String name,
    required String emoji,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       emoji = Value(emoji);
  static Insertable<RoutineRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? name,
    Expression<String>? emoji,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (emoji != null) 'emoji': emoji,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutinesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? name,
    Value<String>? emoji,
    Value<int>? rowid,
  }) {
    return RoutinesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineSpansTable extends RoutineSpans
    with TableInfo<$RoutineSpansTable, SpanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineSpansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fromDayMeta = const VerificationMeta(
    'fromDay',
  );
  @override
  late final GeneratedColumn<int> fromDay = GeneratedColumn<int>(
    'from_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _untilDayMeta = const VerificationMeta(
    'untilDay',
  );
  @override
  late final GeneratedColumn<int> untilDay = GeneratedColumn<int>(
    'until_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<int> weekdays = GeneratedColumn<int>(
    'weekdays',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    routineId,
    fromDay,
    untilDay,
    weekdays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_spans';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('from_day')) {
      context.handle(
        _fromDayMeta,
        fromDay.isAcceptableOrUnknown(data['from_day']!, _fromDayMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDayMeta);
    }
    if (data.containsKey('until_day')) {
      context.handle(
        _untilDayMeta,
        untilDay.isAcceptableOrUnknown(data['until_day']!, _untilDayMeta),
      );
    }
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdaysMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      fromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_day'],
      )!,
      untilDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}until_day'],
      ),
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays'],
      )!,
    );
  }

  @override
  $RoutineSpansTable createAlias(String alias) {
    return $RoutineSpansTable(attachedDatabase, alias);
  }
}

class SpanRow extends DataClass implements Insertable<SpanRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String routineId;
  final int fromDay;
  final int? untilDay;
  final int weekdays;
  const SpanRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.routineId,
    required this.fromDay,
    this.untilDay,
    required this.weekdays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['routine_id'] = Variable<String>(routineId);
    map['from_day'] = Variable<int>(fromDay);
    if (!nullToAbsent || untilDay != null) {
      map['until_day'] = Variable<int>(untilDay);
    }
    map['weekdays'] = Variable<int>(weekdays);
    return map;
  }

  RoutineSpansCompanion toCompanion(bool nullToAbsent) {
    return RoutineSpansCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      routineId: Value(routineId),
      fromDay: Value(fromDay),
      untilDay: untilDay == null && nullToAbsent
          ? const Value.absent()
          : Value(untilDay),
      weekdays: Value(weekdays),
    );
  }

  factory SpanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpanRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      routineId: serializer.fromJson<String>(json['routineId']),
      fromDay: serializer.fromJson<int>(json['fromDay']),
      untilDay: serializer.fromJson<int?>(json['untilDay']),
      weekdays: serializer.fromJson<int>(json['weekdays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'routineId': serializer.toJson<String>(routineId),
      'fromDay': serializer.toJson<int>(fromDay),
      'untilDay': serializer.toJson<int?>(untilDay),
      'weekdays': serializer.toJson<int>(weekdays),
    };
  }

  SpanRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? routineId,
    int? fromDay,
    Value<int?> untilDay = const Value.absent(),
    int? weekdays,
  }) => SpanRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    routineId: routineId ?? this.routineId,
    fromDay: fromDay ?? this.fromDay,
    untilDay: untilDay.present ? untilDay.value : this.untilDay,
    weekdays: weekdays ?? this.weekdays,
  );
  SpanRow copyWithCompanion(RoutineSpansCompanion data) {
    return SpanRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      fromDay: data.fromDay.present ? data.fromDay.value : this.fromDay,
      untilDay: data.untilDay.present ? data.untilDay.value : this.untilDay,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpanRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('routineId: $routineId, ')
          ..write('fromDay: $fromDay, ')
          ..write('untilDay: $untilDay, ')
          ..write('weekdays: $weekdays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    routineId,
    fromDay,
    untilDay,
    weekdays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpanRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.routineId == this.routineId &&
          other.fromDay == this.fromDay &&
          other.untilDay == this.untilDay &&
          other.weekdays == this.weekdays);
}

class RoutineSpansCompanion extends UpdateCompanion<SpanRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> routineId;
  final Value<int> fromDay;
  final Value<int?> untilDay;
  final Value<int> weekdays;
  final Value<int> rowid;
  const RoutineSpansCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.routineId = const Value.absent(),
    this.fromDay = const Value.absent(),
    this.untilDay = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineSpansCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String routineId,
    required int fromDay,
    this.untilDay = const Value.absent(),
    required int weekdays,
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       fromDay = Value(fromDay),
       weekdays = Value(weekdays);
  static Insertable<SpanRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? routineId,
    Expression<int>? fromDay,
    Expression<int>? untilDay,
    Expression<int>? weekdays,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (routineId != null) 'routine_id': routineId,
      if (fromDay != null) 'from_day': fromDay,
      if (untilDay != null) 'until_day': untilDay,
      if (weekdays != null) 'weekdays': weekdays,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineSpansCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? routineId,
    Value<int>? fromDay,
    Value<int?>? untilDay,
    Value<int>? weekdays,
    Value<int>? rowid,
  }) {
    return RoutineSpansCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      routineId: routineId ?? this.routineId,
      fromDay: fromDay ?? this.fromDay,
      untilDay: untilDay ?? this.untilDay,
      weekdays: weekdays ?? this.weekdays,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (fromDay.present) {
      map['from_day'] = Variable<int>(fromDay.value);
    }
    if (untilDay.present) {
      map['until_day'] = Variable<int>(untilDay.value);
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<int>(weekdays.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineSpansCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('routineId: $routineId, ')
          ..write('fromDay: $fromDay, ')
          ..write('untilDay: $untilDay, ')
          ..write('weekdays: $weekdays, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineItemsTable extends RoutineItems
    with TableInfo<$RoutineItemsTable, ItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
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
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<int> colour = GeneratedColumn<int>(
    'colour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<int> start = GeneratedColumn<int>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lengthMeta = const VerificationMeta('length');
  @override
  late final GeneratedColumn<int> length = GeneratedColumn<int>(
    'length',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _leadMeta = const VerificationMeta('lead');
  @override
  late final GeneratedColumn<int> lead = GeneratedColumn<int>(
    'lead',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<String> seriesId = GeneratedColumn<String>(
    'series_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fromDayMeta = const VerificationMeta(
    'fromDay',
  );
  @override
  late final GeneratedColumn<int> fromDay = GeneratedColumn<int>(
    'from_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _untilDayMeta = const VerificationMeta(
    'untilDay',
  );
  @override
  late final GeneratedColumn<int> untilDay = GeneratedColumn<int>(
    'until_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    name,
    emoji,
    colour,
    start,
    length,
    note,
    lead,
    seriesId,
    routineId,
    fromDay,
    untilDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    } else if (isInserting) {
      context.missing(_emojiMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    } else if (isInserting) {
      context.missing(_colourMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('length')) {
      context.handle(
        _lengthMeta,
        length.isAcceptableOrUnknown(data['length']!, _lengthMeta),
      );
    } else if (isInserting) {
      context.missing(_lengthMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('lead')) {
      context.handle(
        _leadMeta,
        lead.isAcceptableOrUnknown(data['lead']!, _leadMeta),
      );
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_seriesIdMeta);
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('from_day')) {
      context.handle(
        _fromDayMeta,
        fromDay.isAcceptableOrUnknown(data['from_day']!, _fromDayMeta),
      );
    }
    if (data.containsKey('until_day')) {
      context.handle(
        _untilDayMeta,
        untilDay.isAcceptableOrUnknown(data['until_day']!, _untilDayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}colour'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start'],
      )!,
      length: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}length'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      lead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lead'],
      ),
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      fromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_day'],
      ),
      untilDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}until_day'],
      ),
    );
  }

  @override
  $RoutineItemsTable createAlias(String alias) {
    return $RoutineItemsTable(attachedDatabase, alias);
  }
}

class ItemRow extends DataClass implements Insertable<ItemRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final String emoji;
  final int colour;
  final int start;
  final int length;
  final String note;
  final int? lead;
  final String seriesId;
  final String routineId;
  final int? fromDay;
  final int? untilDay;
  const ItemRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.emoji,
    required this.colour,
    required this.start,
    required this.length,
    required this.note,
    this.lead,
    required this.seriesId,
    required this.routineId,
    this.fromDay,
    this.untilDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['name'] = Variable<String>(name);
    map['emoji'] = Variable<String>(emoji);
    map['colour'] = Variable<int>(colour);
    map['start'] = Variable<int>(start);
    map['length'] = Variable<int>(length);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || lead != null) {
      map['lead'] = Variable<int>(lead);
    }
    map['series_id'] = Variable<String>(seriesId);
    map['routine_id'] = Variable<String>(routineId);
    if (!nullToAbsent || fromDay != null) {
      map['from_day'] = Variable<int>(fromDay);
    }
    if (!nullToAbsent || untilDay != null) {
      map['until_day'] = Variable<int>(untilDay);
    }
    return map;
  }

  RoutineItemsCompanion toCompanion(bool nullToAbsent) {
    return RoutineItemsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      name: Value(name),
      emoji: Value(emoji),
      colour: Value(colour),
      start: Value(start),
      length: Value(length),
      note: Value(note),
      lead: lead == null && nullToAbsent ? const Value.absent() : Value(lead),
      seriesId: Value(seriesId),
      routineId: Value(routineId),
      fromDay: fromDay == null && nullToAbsent
          ? const Value.absent()
          : Value(fromDay),
      untilDay: untilDay == null && nullToAbsent
          ? const Value.absent()
          : Value(untilDay),
    );
  }

  factory ItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      emoji: serializer.fromJson<String>(json['emoji']),
      colour: serializer.fromJson<int>(json['colour']),
      start: serializer.fromJson<int>(json['start']),
      length: serializer.fromJson<int>(json['length']),
      note: serializer.fromJson<String>(json['note']),
      lead: serializer.fromJson<int?>(json['lead']),
      seriesId: serializer.fromJson<String>(json['seriesId']),
      routineId: serializer.fromJson<String>(json['routineId']),
      fromDay: serializer.fromJson<int?>(json['fromDay']),
      untilDay: serializer.fromJson<int?>(json['untilDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'name': serializer.toJson<String>(name),
      'emoji': serializer.toJson<String>(emoji),
      'colour': serializer.toJson<int>(colour),
      'start': serializer.toJson<int>(start),
      'length': serializer.toJson<int>(length),
      'note': serializer.toJson<String>(note),
      'lead': serializer.toJson<int?>(lead),
      'seriesId': serializer.toJson<String>(seriesId),
      'routineId': serializer.toJson<String>(routineId),
      'fromDay': serializer.toJson<int?>(fromDay),
      'untilDay': serializer.toJson<int?>(untilDay),
    };
  }

  ItemRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    String? emoji,
    int? colour,
    int? start,
    int? length,
    String? note,
    Value<int?> lead = const Value.absent(),
    String? seriesId,
    String? routineId,
    Value<int?> fromDay = const Value.absent(),
    Value<int?> untilDay = const Value.absent(),
  }) => ItemRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    colour: colour ?? this.colour,
    start: start ?? this.start,
    length: length ?? this.length,
    note: note ?? this.note,
    lead: lead.present ? lead.value : this.lead,
    seriesId: seriesId ?? this.seriesId,
    routineId: routineId ?? this.routineId,
    fromDay: fromDay.present ? fromDay.value : this.fromDay,
    untilDay: untilDay.present ? untilDay.value : this.untilDay,
  );
  ItemRow copyWithCompanion(RoutineItemsCompanion data) {
    return ItemRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      colour: data.colour.present ? data.colour.value : this.colour,
      start: data.start.present ? data.start.value : this.start,
      length: data.length.present ? data.length.value : this.length,
      note: data.note.present ? data.note.value : this.note,
      lead: data.lead.present ? data.lead.value : this.lead,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      fromDay: data.fromDay.present ? data.fromDay.value : this.fromDay,
      untilDay: data.untilDay.present ? data.untilDay.value : this.untilDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('colour: $colour, ')
          ..write('start: $start, ')
          ..write('length: $length, ')
          ..write('note: $note, ')
          ..write('lead: $lead, ')
          ..write('seriesId: $seriesId, ')
          ..write('routineId: $routineId, ')
          ..write('fromDay: $fromDay, ')
          ..write('untilDay: $untilDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    name,
    emoji,
    colour,
    start,
    length,
    note,
    lead,
    seriesId,
    routineId,
    fromDay,
    untilDay,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.emoji == this.emoji &&
          other.colour == this.colour &&
          other.start == this.start &&
          other.length == this.length &&
          other.note == this.note &&
          other.lead == this.lead &&
          other.seriesId == this.seriesId &&
          other.routineId == this.routineId &&
          other.fromDay == this.fromDay &&
          other.untilDay == this.untilDay);
}

class RoutineItemsCompanion extends UpdateCompanion<ItemRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> name;
  final Value<String> emoji;
  final Value<int> colour;
  final Value<int> start;
  final Value<int> length;
  final Value<String> note;
  final Value<int?> lead;
  final Value<String> seriesId;
  final Value<String> routineId;
  final Value<int?> fromDay;
  final Value<int?> untilDay;
  final Value<int> rowid;
  const RoutineItemsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.emoji = const Value.absent(),
    this.colour = const Value.absent(),
    this.start = const Value.absent(),
    this.length = const Value.absent(),
    this.note = const Value.absent(),
    this.lead = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.routineId = const Value.absent(),
    this.fromDay = const Value.absent(),
    this.untilDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineItemsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String name,
    required String emoji,
    required int colour,
    required int start,
    required int length,
    this.note = const Value.absent(),
    this.lead = const Value.absent(),
    required String seriesId,
    required String routineId,
    this.fromDay = const Value.absent(),
    this.untilDay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       emoji = Value(emoji),
       colour = Value(colour),
       start = Value(start),
       length = Value(length),
       seriesId = Value(seriesId),
       routineId = Value(routineId);
  static Insertable<ItemRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? name,
    Expression<String>? emoji,
    Expression<int>? colour,
    Expression<int>? start,
    Expression<int>? length,
    Expression<String>? note,
    Expression<int>? lead,
    Expression<String>? seriesId,
    Expression<String>? routineId,
    Expression<int>? fromDay,
    Expression<int>? untilDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (emoji != null) 'emoji': emoji,
      if (colour != null) 'colour': colour,
      if (start != null) 'start': start,
      if (length != null) 'length': length,
      if (note != null) 'note': note,
      if (lead != null) 'lead': lead,
      if (seriesId != null) 'series_id': seriesId,
      if (routineId != null) 'routine_id': routineId,
      if (fromDay != null) 'from_day': fromDay,
      if (untilDay != null) 'until_day': untilDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineItemsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? name,
    Value<String>? emoji,
    Value<int>? colour,
    Value<int>? start,
    Value<int>? length,
    Value<String>? note,
    Value<int?>? lead,
    Value<String>? seriesId,
    Value<String>? routineId,
    Value<int?>? fromDay,
    Value<int?>? untilDay,
    Value<int>? rowid,
  }) {
    return RoutineItemsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colour: colour ?? this.colour,
      start: start ?? this.start,
      length: length ?? this.length,
      note: note ?? this.note,
      lead: lead ?? this.lead,
      seriesId: seriesId ?? this.seriesId,
      routineId: routineId ?? this.routineId,
      fromDay: fromDay ?? this.fromDay,
      untilDay: untilDay ?? this.untilDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (colour.present) {
      map['colour'] = Variable<int>(colour.value);
    }
    if (start.present) {
      map['start'] = Variable<int>(start.value);
    }
    if (length.present) {
      map['length'] = Variable<int>(length.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (lead.present) {
      map['lead'] = Variable<int>(lead.value);
    }
    if (seriesId.present) {
      map['series_id'] = Variable<String>(seriesId.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (fromDay.present) {
      map['from_day'] = Variable<int>(fromDay.value);
    }
    if (untilDay.present) {
      map['until_day'] = Variable<int>(untilDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineItemsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('colour: $colour, ')
          ..write('start: $start, ')
          ..write('length: $length, ')
          ..write('note: $note, ')
          ..write('lead: $lead, ')
          ..write('seriesId: $seriesId, ')
          ..write('routineId: $routineId, ')
          ..write('fromDay: $fromDay, ')
          ..write('untilDay: $untilDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemDaysTable extends ItemDays
    with TableInfo<$ItemDaysTable, ItemDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _markMeta = const VerificationMeta('mark');
  @override
  late final GeneratedColumn<int> mark = GeneratedColumn<int>(
    'mark',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _actualStartMeta = const VerificationMeta(
    'actualStart',
  );
  @override
  late final GeneratedColumn<int> actualStart = GeneratedColumn<int>(
    'actual_start',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualLengthMeta = const VerificationMeta(
    'actualLength',
  );
  @override
  late final GeneratedColumn<int> actualLength = GeneratedColumn<int>(
    'actual_length',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<String> seriesId = GeneratedColumn<String>(
    'series_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cancelledMeta = const VerificationMeta(
    'cancelled',
  );
  @override
  late final GeneratedColumn<bool> cancelled = GeneratedColumn<bool>(
    'cancelled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("cancelled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<int> colour = GeneratedColumn<int>(
    'colour',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<int> start = GeneratedColumn<int>(
    'start',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lengthMeta = const VerificationMeta('length');
  @override
  late final GeneratedColumn<int> length = GeneratedColumn<int>(
    'length',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _leadMeta = const VerificationMeta('lead');
  @override
  late final GeneratedColumn<int> lead = GeneratedColumn<int>(
    'lead',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    mark,
    actualStart,
    actualLength,
    seriesId,
    day,
    cancelled,
    name,
    emoji,
    colour,
    start,
    length,
    note,
    lead,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('mark')) {
      context.handle(
        _markMeta,
        mark.isAcceptableOrUnknown(data['mark']!, _markMeta),
      );
    }
    if (data.containsKey('actual_start')) {
      context.handle(
        _actualStartMeta,
        actualStart.isAcceptableOrUnknown(
          data['actual_start']!,
          _actualStartMeta,
        ),
      );
    }
    if (data.containsKey('actual_length')) {
      context.handle(
        _actualLengthMeta,
        actualLength.isAcceptableOrUnknown(
          data['actual_length']!,
          _actualLengthMeta,
        ),
      );
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_seriesIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('cancelled')) {
      context.handle(
        _cancelledMeta,
        cancelled.isAcceptableOrUnknown(data['cancelled']!, _cancelledMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    }
    if (data.containsKey('length')) {
      context.handle(
        _lengthMeta,
        length.isAcceptableOrUnknown(data['length']!, _lengthMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('lead')) {
      context.handle(
        _leadMeta,
        lead.isAcceptableOrUnknown(data['lead']!, _leadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {seriesId, day},
  ];
  @override
  ItemDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemDayRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      mark: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mark'],
      )!,
      actualStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_start'],
      ),
      actualLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_length'],
      ),
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      cancelled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}cancelled'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      ),
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}colour'],
      ),
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start'],
      ),
      length: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}length'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      lead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lead'],
      ),
    );
  }

  @override
  $ItemDaysTable createAlias(String alias) {
    return $ItemDaysTable(attachedDatabase, alias);
  }
}

class ItemDayRow extends DataClass implements Insertable<ItemDayRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 0 open, 1 done, 2 skipped.
  final int mark;
  final int? actualStart;
  final int? actualLength;
  final String seriesId;
  final int day;
  final bool cancelled;
  final String? name;
  final String? emoji;
  final int? colour;
  final int? start;
  final int? length;
  final String? note;
  final int? lead;
  const ItemDayRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.mark,
    this.actualStart,
    this.actualLength,
    required this.seriesId,
    required this.day,
    required this.cancelled,
    this.name,
    this.emoji,
    this.colour,
    this.start,
    this.length,
    this.note,
    this.lead,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['mark'] = Variable<int>(mark);
    if (!nullToAbsent || actualStart != null) {
      map['actual_start'] = Variable<int>(actualStart);
    }
    if (!nullToAbsent || actualLength != null) {
      map['actual_length'] = Variable<int>(actualLength);
    }
    map['series_id'] = Variable<String>(seriesId);
    map['day'] = Variable<int>(day);
    map['cancelled'] = Variable<bool>(cancelled);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || emoji != null) {
      map['emoji'] = Variable<String>(emoji);
    }
    if (!nullToAbsent || colour != null) {
      map['colour'] = Variable<int>(colour);
    }
    if (!nullToAbsent || start != null) {
      map['start'] = Variable<int>(start);
    }
    if (!nullToAbsent || length != null) {
      map['length'] = Variable<int>(length);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || lead != null) {
      map['lead'] = Variable<int>(lead);
    }
    return map;
  }

  ItemDaysCompanion toCompanion(bool nullToAbsent) {
    return ItemDaysCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      mark: Value(mark),
      actualStart: actualStart == null && nullToAbsent
          ? const Value.absent()
          : Value(actualStart),
      actualLength: actualLength == null && nullToAbsent
          ? const Value.absent()
          : Value(actualLength),
      seriesId: Value(seriesId),
      day: Value(day),
      cancelled: Value(cancelled),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      emoji: emoji == null && nullToAbsent
          ? const Value.absent()
          : Value(emoji),
      colour: colour == null && nullToAbsent
          ? const Value.absent()
          : Value(colour),
      start: start == null && nullToAbsent
          ? const Value.absent()
          : Value(start),
      length: length == null && nullToAbsent
          ? const Value.absent()
          : Value(length),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      lead: lead == null && nullToAbsent ? const Value.absent() : Value(lead),
    );
  }

  factory ItemDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemDayRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      mark: serializer.fromJson<int>(json['mark']),
      actualStart: serializer.fromJson<int?>(json['actualStart']),
      actualLength: serializer.fromJson<int?>(json['actualLength']),
      seriesId: serializer.fromJson<String>(json['seriesId']),
      day: serializer.fromJson<int>(json['day']),
      cancelled: serializer.fromJson<bool>(json['cancelled']),
      name: serializer.fromJson<String?>(json['name']),
      emoji: serializer.fromJson<String?>(json['emoji']),
      colour: serializer.fromJson<int?>(json['colour']),
      start: serializer.fromJson<int?>(json['start']),
      length: serializer.fromJson<int?>(json['length']),
      note: serializer.fromJson<String?>(json['note']),
      lead: serializer.fromJson<int?>(json['lead']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'mark': serializer.toJson<int>(mark),
      'actualStart': serializer.toJson<int?>(actualStart),
      'actualLength': serializer.toJson<int?>(actualLength),
      'seriesId': serializer.toJson<String>(seriesId),
      'day': serializer.toJson<int>(day),
      'cancelled': serializer.toJson<bool>(cancelled),
      'name': serializer.toJson<String?>(name),
      'emoji': serializer.toJson<String?>(emoji),
      'colour': serializer.toJson<int?>(colour),
      'start': serializer.toJson<int?>(start),
      'length': serializer.toJson<int?>(length),
      'note': serializer.toJson<String?>(note),
      'lead': serializer.toJson<int?>(lead),
    };
  }

  ItemDayRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? mark,
    Value<int?> actualStart = const Value.absent(),
    Value<int?> actualLength = const Value.absent(),
    String? seriesId,
    int? day,
    bool? cancelled,
    Value<String?> name = const Value.absent(),
    Value<String?> emoji = const Value.absent(),
    Value<int?> colour = const Value.absent(),
    Value<int?> start = const Value.absent(),
    Value<int?> length = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<int?> lead = const Value.absent(),
  }) => ItemDayRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    mark: mark ?? this.mark,
    actualStart: actualStart.present ? actualStart.value : this.actualStart,
    actualLength: actualLength.present ? actualLength.value : this.actualLength,
    seriesId: seriesId ?? this.seriesId,
    day: day ?? this.day,
    cancelled: cancelled ?? this.cancelled,
    name: name.present ? name.value : this.name,
    emoji: emoji.present ? emoji.value : this.emoji,
    colour: colour.present ? colour.value : this.colour,
    start: start.present ? start.value : this.start,
    length: length.present ? length.value : this.length,
    note: note.present ? note.value : this.note,
    lead: lead.present ? lead.value : this.lead,
  );
  ItemDayRow copyWithCompanion(ItemDaysCompanion data) {
    return ItemDayRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      mark: data.mark.present ? data.mark.value : this.mark,
      actualStart: data.actualStart.present
          ? data.actualStart.value
          : this.actualStart,
      actualLength: data.actualLength.present
          ? data.actualLength.value
          : this.actualLength,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      day: data.day.present ? data.day.value : this.day,
      cancelled: data.cancelled.present ? data.cancelled.value : this.cancelled,
      name: data.name.present ? data.name.value : this.name,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      colour: data.colour.present ? data.colour.value : this.colour,
      start: data.start.present ? data.start.value : this.start,
      length: data.length.present ? data.length.value : this.length,
      note: data.note.present ? data.note.value : this.note,
      lead: data.lead.present ? data.lead.value : this.lead,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemDayRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('mark: $mark, ')
          ..write('actualStart: $actualStart, ')
          ..write('actualLength: $actualLength, ')
          ..write('seriesId: $seriesId, ')
          ..write('day: $day, ')
          ..write('cancelled: $cancelled, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('colour: $colour, ')
          ..write('start: $start, ')
          ..write('length: $length, ')
          ..write('note: $note, ')
          ..write('lead: $lead')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    mark,
    actualStart,
    actualLength,
    seriesId,
    day,
    cancelled,
    name,
    emoji,
    colour,
    start,
    length,
    note,
    lead,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemDayRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.mark == this.mark &&
          other.actualStart == this.actualStart &&
          other.actualLength == this.actualLength &&
          other.seriesId == this.seriesId &&
          other.day == this.day &&
          other.cancelled == this.cancelled &&
          other.name == this.name &&
          other.emoji == this.emoji &&
          other.colour == this.colour &&
          other.start == this.start &&
          other.length == this.length &&
          other.note == this.note &&
          other.lead == this.lead);
}

class ItemDaysCompanion extends UpdateCompanion<ItemDayRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> mark;
  final Value<int?> actualStart;
  final Value<int?> actualLength;
  final Value<String> seriesId;
  final Value<int> day;
  final Value<bool> cancelled;
  final Value<String?> name;
  final Value<String?> emoji;
  final Value<int?> colour;
  final Value<int?> start;
  final Value<int?> length;
  final Value<String?> note;
  final Value<int?> lead;
  final Value<int> rowid;
  const ItemDaysCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.mark = const Value.absent(),
    this.actualStart = const Value.absent(),
    this.actualLength = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.day = const Value.absent(),
    this.cancelled = const Value.absent(),
    this.name = const Value.absent(),
    this.emoji = const Value.absent(),
    this.colour = const Value.absent(),
    this.start = const Value.absent(),
    this.length = const Value.absent(),
    this.note = const Value.absent(),
    this.lead = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemDaysCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.mark = const Value.absent(),
    this.actualStart = const Value.absent(),
    this.actualLength = const Value.absent(),
    required String seriesId,
    required int day,
    this.cancelled = const Value.absent(),
    this.name = const Value.absent(),
    this.emoji = const Value.absent(),
    this.colour = const Value.absent(),
    this.start = const Value.absent(),
    this.length = const Value.absent(),
    this.note = const Value.absent(),
    this.lead = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : seriesId = Value(seriesId),
       day = Value(day);
  static Insertable<ItemDayRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? mark,
    Expression<int>? actualStart,
    Expression<int>? actualLength,
    Expression<String>? seriesId,
    Expression<int>? day,
    Expression<bool>? cancelled,
    Expression<String>? name,
    Expression<String>? emoji,
    Expression<int>? colour,
    Expression<int>? start,
    Expression<int>? length,
    Expression<String>? note,
    Expression<int>? lead,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (mark != null) 'mark': mark,
      if (actualStart != null) 'actual_start': actualStart,
      if (actualLength != null) 'actual_length': actualLength,
      if (seriesId != null) 'series_id': seriesId,
      if (day != null) 'day': day,
      if (cancelled != null) 'cancelled': cancelled,
      if (name != null) 'name': name,
      if (emoji != null) 'emoji': emoji,
      if (colour != null) 'colour': colour,
      if (start != null) 'start': start,
      if (length != null) 'length': length,
      if (note != null) 'note': note,
      if (lead != null) 'lead': lead,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemDaysCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? mark,
    Value<int?>? actualStart,
    Value<int?>? actualLength,
    Value<String>? seriesId,
    Value<int>? day,
    Value<bool>? cancelled,
    Value<String?>? name,
    Value<String?>? emoji,
    Value<int?>? colour,
    Value<int?>? start,
    Value<int?>? length,
    Value<String?>? note,
    Value<int?>? lead,
    Value<int>? rowid,
  }) {
    return ItemDaysCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      mark: mark ?? this.mark,
      actualStart: actualStart ?? this.actualStart,
      actualLength: actualLength ?? this.actualLength,
      seriesId: seriesId ?? this.seriesId,
      day: day ?? this.day,
      cancelled: cancelled ?? this.cancelled,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colour: colour ?? this.colour,
      start: start ?? this.start,
      length: length ?? this.length,
      note: note ?? this.note,
      lead: lead ?? this.lead,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (mark.present) {
      map['mark'] = Variable<int>(mark.value);
    }
    if (actualStart.present) {
      map['actual_start'] = Variable<int>(actualStart.value);
    }
    if (actualLength.present) {
      map['actual_length'] = Variable<int>(actualLength.value);
    }
    if (seriesId.present) {
      map['series_id'] = Variable<String>(seriesId.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (cancelled.present) {
      map['cancelled'] = Variable<bool>(cancelled.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (colour.present) {
      map['colour'] = Variable<int>(colour.value);
    }
    if (start.present) {
      map['start'] = Variable<int>(start.value);
    }
    if (length.present) {
      map['length'] = Variable<int>(length.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (lead.present) {
      map['lead'] = Variable<int>(lead.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemDaysCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('mark: $mark, ')
          ..write('actualStart: $actualStart, ')
          ..write('actualLength: $actualLength, ')
          ..write('seriesId: $seriesId, ')
          ..write('day: $day, ')
          ..write('cancelled: $cancelled, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('colour: $colour, ')
          ..write('start: $start, ')
          ..write('length: $length, ')
          ..write('note: $note, ')
          ..write('lead: $lead, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TakeoversTable extends Takeovers
    with TableInfo<$TakeoversTable, TakeoverRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TakeoversTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _winnerMeta = const VerificationMeta('winner');
  @override
  late final GeneratedColumn<String> winner = GeneratedColumn<String>(
    'winner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _loserMeta = const VerificationMeta('loser');
  @override
  late final GeneratedColumn<String> loser = GeneratedColumn<String>(
    'loser',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    winner,
    loser,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'takeovers';
  @override
  VerificationContext validateIntegrity(
    Insertable<TakeoverRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('winner')) {
      context.handle(
        _winnerMeta,
        winner.isAcceptableOrUnknown(data['winner']!, _winnerMeta),
      );
    } else if (isInserting) {
      context.missing(_winnerMeta);
    }
    if (data.containsKey('loser')) {
      context.handle(
        _loserMeta,
        loser.isAcceptableOrUnknown(data['loser']!, _loserMeta),
      );
    } else if (isInserting) {
      context.missing(_loserMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {winner, loser},
  ];
  @override
  TakeoverRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TakeoverRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      winner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}winner'],
      )!,
      loser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loser'],
      )!,
    );
  }

  @override
  $TakeoversTable createAlias(String alias) {
    return $TakeoversTable(attachedDatabase, alias);
  }
}

class TakeoverRow extends DataClass implements Insertable<TakeoverRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String winner;
  final String loser;
  const TakeoverRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.winner,
    required this.loser,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['winner'] = Variable<String>(winner);
    map['loser'] = Variable<String>(loser);
    return map;
  }

  TakeoversCompanion toCompanion(bool nullToAbsent) {
    return TakeoversCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      winner: Value(winner),
      loser: Value(loser),
    );
  }

  factory TakeoverRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TakeoverRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      winner: serializer.fromJson<String>(json['winner']),
      loser: serializer.fromJson<String>(json['loser']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'winner': serializer.toJson<String>(winner),
      'loser': serializer.toJson<String>(loser),
    };
  }

  TakeoverRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? winner,
    String? loser,
  }) => TakeoverRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    winner: winner ?? this.winner,
    loser: loser ?? this.loser,
  );
  TakeoverRow copyWithCompanion(TakeoversCompanion data) {
    return TakeoverRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      winner: data.winner.present ? data.winner.value : this.winner,
      loser: data.loser.present ? data.loser.value : this.loser,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TakeoverRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('winner: $winner, ')
          ..write('loser: $loser')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, winner, loser);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TakeoverRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.winner == this.winner &&
          other.loser == this.loser);
}

class TakeoversCompanion extends UpdateCompanion<TakeoverRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> winner;
  final Value<String> loser;
  final Value<int> rowid;
  const TakeoversCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.winner = const Value.absent(),
    this.loser = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TakeoversCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String winner,
    required String loser,
    this.rowid = const Value.absent(),
  }) : winner = Value(winner),
       loser = Value(loser);
  static Insertable<TakeoverRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? winner,
    Expression<String>? loser,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (winner != null) 'winner': winner,
      if (loser != null) 'loser': loser,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TakeoversCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? winner,
    Value<String>? loser,
    Value<int>? rowid,
  }) {
    return TakeoversCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      winner: winner ?? this.winner,
      loser: loser ?? this.loser,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (winner.present) {
      map['winner'] = Variable<String>(winner.value);
    }
    if (loser.present) {
      map['loser'] = Variable<String>(loser.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TakeoversCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('winner: $winner, ')
          ..write('loser: $loser, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const SettingRow({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SettingRow copyWith({String? key, String? value, DateTime? updatedAt}) =>
      SettingRow(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, TaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<int> colour = GeneratedColumn<int>(
    'colour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optimisticMeta = const VerificationMeta(
    'optimistic',
  );
  @override
  late final GeneratedColumn<int> optimistic = GeneratedColumn<int>(
    'optimistic',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _likelyMeta = const VerificationMeta('likely');
  @override
  late final GeneratedColumn<int> likely = GeneratedColumn<int>(
    'likely',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pessimisticMeta = const VerificationMeta(
    'pessimistic',
  );
  @override
  late final GeneratedColumn<int> pessimistic = GeneratedColumn<int>(
    'pessimistic',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _doneAtMeta = const VerificationMeta('doneAt');
  @override
  late final GeneratedColumn<int> doneAt = GeneratedColumn<int>(
    'done_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _realLengthMeta = const VerificationMeta(
    'realLength',
  );
  @override
  late final GeneratedColumn<int> realLength = GeneratedColumn<int>(
    'real_length',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heldFromMeta = const VerificationMeta(
    'heldFrom',
  );
  @override
  late final GeneratedColumn<int> heldFrom = GeneratedColumn<int>(
    'held_from',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heldLengthMeta = const VerificationMeta(
    'heldLength',
  );
  @override
  late final GeneratedColumn<int> heldLength = GeneratedColumn<int>(
    'held_length',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftMeta = const VerificationMeta('left');
  @override
  late final GeneratedColumn<bool> left = GeneratedColumn<bool>(
    'left',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("left" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    day,
    position,
    name,
    emoji,
    colour,
    optimistic,
    likely,
    pessimistic,
    at,
    done,
    doneAt,
    realLength,
    heldFrom,
    heldLength,
    left,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    } else if (isInserting) {
      context.missing(_emojiMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    } else if (isInserting) {
      context.missing(_colourMeta);
    }
    if (data.containsKey('optimistic')) {
      context.handle(
        _optimisticMeta,
        optimistic.isAcceptableOrUnknown(data['optimistic']!, _optimisticMeta),
      );
    } else if (isInserting) {
      context.missing(_optimisticMeta);
    }
    if (data.containsKey('likely')) {
      context.handle(
        _likelyMeta,
        likely.isAcceptableOrUnknown(data['likely']!, _likelyMeta),
      );
    } else if (isInserting) {
      context.missing(_likelyMeta);
    }
    if (data.containsKey('pessimistic')) {
      context.handle(
        _pessimisticMeta,
        pessimistic.isAcceptableOrUnknown(
          data['pessimistic']!,
          _pessimisticMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pessimisticMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('done_at')) {
      context.handle(
        _doneAtMeta,
        doneAt.isAcceptableOrUnknown(data['done_at']!, _doneAtMeta),
      );
    }
    if (data.containsKey('real_length')) {
      context.handle(
        _realLengthMeta,
        realLength.isAcceptableOrUnknown(data['real_length']!, _realLengthMeta),
      );
    }
    if (data.containsKey('held_from')) {
      context.handle(
        _heldFromMeta,
        heldFrom.isAcceptableOrUnknown(data['held_from']!, _heldFromMeta),
      );
    }
    if (data.containsKey('held_length')) {
      context.handle(
        _heldLengthMeta,
        heldLength.isAcceptableOrUnknown(data['held_length']!, _heldLengthMeta),
      );
    }
    if (data.containsKey('left')) {
      context.handle(
        _leftMeta,
        left.isAcceptableOrUnknown(data['left']!, _leftMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}colour'],
      )!,
      optimistic: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}optimistic'],
      )!,
      likely: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}likely'],
      )!,
      pessimistic: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pessimistic'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      ),
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      doneAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}done_at'],
      ),
      realLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}real_length'],
      ),
      heldFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}held_from'],
      ),
      heldLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}held_length'],
      ),
      left: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}left'],
      )!,
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class TaskRow extends DataClass implements Insertable<TaskRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int day;

  /// Its place in the day's list. The first is the most important.
  final int position;
  final String name;
  final String emoji;
  final int colour;
  final int optimistic;
  final int likely;
  final int pessimistic;

  /// Its own start. Empty when it follows directly after the one before it.
  final int? at;
  final bool done;
  final int? doneAt;
  final int? realLength;

  /// Where a finished task stays after the rest of the day was planned again.
  final int? heldFrom;
  final int? heldLength;

  /// Unfinished, and left on its day on purpose.
  final bool left;
  const TaskRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.day,
    required this.position,
    required this.name,
    required this.emoji,
    required this.colour,
    required this.optimistic,
    required this.likely,
    required this.pessimistic,
    this.at,
    required this.done,
    this.doneAt,
    this.realLength,
    this.heldFrom,
    this.heldLength,
    required this.left,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['day'] = Variable<int>(day);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['emoji'] = Variable<String>(emoji);
    map['colour'] = Variable<int>(colour);
    map['optimistic'] = Variable<int>(optimistic);
    map['likely'] = Variable<int>(likely);
    map['pessimistic'] = Variable<int>(pessimistic);
    if (!nullToAbsent || at != null) {
      map['at'] = Variable<int>(at);
    }
    map['done'] = Variable<bool>(done);
    if (!nullToAbsent || doneAt != null) {
      map['done_at'] = Variable<int>(doneAt);
    }
    if (!nullToAbsent || realLength != null) {
      map['real_length'] = Variable<int>(realLength);
    }
    if (!nullToAbsent || heldFrom != null) {
      map['held_from'] = Variable<int>(heldFrom);
    }
    if (!nullToAbsent || heldLength != null) {
      map['held_length'] = Variable<int>(heldLength);
    }
    map['left'] = Variable<bool>(left);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      day: Value(day),
      position: Value(position),
      name: Value(name),
      emoji: Value(emoji),
      colour: Value(colour),
      optimistic: Value(optimistic),
      likely: Value(likely),
      pessimistic: Value(pessimistic),
      at: at == null && nullToAbsent ? const Value.absent() : Value(at),
      done: Value(done),
      doneAt: doneAt == null && nullToAbsent
          ? const Value.absent()
          : Value(doneAt),
      realLength: realLength == null && nullToAbsent
          ? const Value.absent()
          : Value(realLength),
      heldFrom: heldFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(heldFrom),
      heldLength: heldLength == null && nullToAbsent
          ? const Value.absent()
          : Value(heldLength),
      left: Value(left),
    );
  }

  factory TaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      day: serializer.fromJson<int>(json['day']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      emoji: serializer.fromJson<String>(json['emoji']),
      colour: serializer.fromJson<int>(json['colour']),
      optimistic: serializer.fromJson<int>(json['optimistic']),
      likely: serializer.fromJson<int>(json['likely']),
      pessimistic: serializer.fromJson<int>(json['pessimistic']),
      at: serializer.fromJson<int?>(json['at']),
      done: serializer.fromJson<bool>(json['done']),
      doneAt: serializer.fromJson<int?>(json['doneAt']),
      realLength: serializer.fromJson<int?>(json['realLength']),
      heldFrom: serializer.fromJson<int?>(json['heldFrom']),
      heldLength: serializer.fromJson<int?>(json['heldLength']),
      left: serializer.fromJson<bool>(json['left']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'day': serializer.toJson<int>(day),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'emoji': serializer.toJson<String>(emoji),
      'colour': serializer.toJson<int>(colour),
      'optimistic': serializer.toJson<int>(optimistic),
      'likely': serializer.toJson<int>(likely),
      'pessimistic': serializer.toJson<int>(pessimistic),
      'at': serializer.toJson<int?>(at),
      'done': serializer.toJson<bool>(done),
      'doneAt': serializer.toJson<int?>(doneAt),
      'realLength': serializer.toJson<int?>(realLength),
      'heldFrom': serializer.toJson<int?>(heldFrom),
      'heldLength': serializer.toJson<int?>(heldLength),
      'left': serializer.toJson<bool>(left),
    };
  }

  TaskRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? day,
    int? position,
    String? name,
    String? emoji,
    int? colour,
    int? optimistic,
    int? likely,
    int? pessimistic,
    Value<int?> at = const Value.absent(),
    bool? done,
    Value<int?> doneAt = const Value.absent(),
    Value<int?> realLength = const Value.absent(),
    Value<int?> heldFrom = const Value.absent(),
    Value<int?> heldLength = const Value.absent(),
    bool? left,
  }) => TaskRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    day: day ?? this.day,
    position: position ?? this.position,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    colour: colour ?? this.colour,
    optimistic: optimistic ?? this.optimistic,
    likely: likely ?? this.likely,
    pessimistic: pessimistic ?? this.pessimistic,
    at: at.present ? at.value : this.at,
    done: done ?? this.done,
    doneAt: doneAt.present ? doneAt.value : this.doneAt,
    realLength: realLength.present ? realLength.value : this.realLength,
    heldFrom: heldFrom.present ? heldFrom.value : this.heldFrom,
    heldLength: heldLength.present ? heldLength.value : this.heldLength,
    left: left ?? this.left,
  );
  TaskRow copyWithCompanion(TasksCompanion data) {
    return TaskRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      day: data.day.present ? data.day.value : this.day,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      colour: data.colour.present ? data.colour.value : this.colour,
      optimistic: data.optimistic.present
          ? data.optimistic.value
          : this.optimistic,
      likely: data.likely.present ? data.likely.value : this.likely,
      pessimistic: data.pessimistic.present
          ? data.pessimistic.value
          : this.pessimistic,
      at: data.at.present ? data.at.value : this.at,
      done: data.done.present ? data.done.value : this.done,
      doneAt: data.doneAt.present ? data.doneAt.value : this.doneAt,
      realLength: data.realLength.present
          ? data.realLength.value
          : this.realLength,
      heldFrom: data.heldFrom.present ? data.heldFrom.value : this.heldFrom,
      heldLength: data.heldLength.present
          ? data.heldLength.value
          : this.heldLength,
      left: data.left.present ? data.left.value : this.left,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('colour: $colour, ')
          ..write('optimistic: $optimistic, ')
          ..write('likely: $likely, ')
          ..write('pessimistic: $pessimistic, ')
          ..write('at: $at, ')
          ..write('done: $done, ')
          ..write('doneAt: $doneAt, ')
          ..write('realLength: $realLength, ')
          ..write('heldFrom: $heldFrom, ')
          ..write('heldLength: $heldLength, ')
          ..write('left: $left')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    day,
    position,
    name,
    emoji,
    colour,
    optimistic,
    likely,
    pessimistic,
    at,
    done,
    doneAt,
    realLength,
    heldFrom,
    heldLength,
    left,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.day == this.day &&
          other.position == this.position &&
          other.name == this.name &&
          other.emoji == this.emoji &&
          other.colour == this.colour &&
          other.optimistic == this.optimistic &&
          other.likely == this.likely &&
          other.pessimistic == this.pessimistic &&
          other.at == this.at &&
          other.done == this.done &&
          other.doneAt == this.doneAt &&
          other.realLength == this.realLength &&
          other.heldFrom == this.heldFrom &&
          other.heldLength == this.heldLength &&
          other.left == this.left);
}

class TasksCompanion extends UpdateCompanion<TaskRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> day;
  final Value<int> position;
  final Value<String> name;
  final Value<String> emoji;
  final Value<int> colour;
  final Value<int> optimistic;
  final Value<int> likely;
  final Value<int> pessimistic;
  final Value<int?> at;
  final Value<bool> done;
  final Value<int?> doneAt;
  final Value<int?> realLength;
  final Value<int?> heldFrom;
  final Value<int?> heldLength;
  final Value<bool> left;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.emoji = const Value.absent(),
    this.colour = const Value.absent(),
    this.optimistic = const Value.absent(),
    this.likely = const Value.absent(),
    this.pessimistic = const Value.absent(),
    this.at = const Value.absent(),
    this.done = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.realLength = const Value.absent(),
    this.heldFrom = const Value.absent(),
    this.heldLength = const Value.absent(),
    this.left = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required int day,
    required int position,
    required String name,
    required String emoji,
    required int colour,
    required int optimistic,
    required int likely,
    required int pessimistic,
    this.at = const Value.absent(),
    this.done = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.realLength = const Value.absent(),
    this.heldFrom = const Value.absent(),
    this.heldLength = const Value.absent(),
    this.left = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       position = Value(position),
       name = Value(name),
       emoji = Value(emoji),
       colour = Value(colour),
       optimistic = Value(optimistic),
       likely = Value(likely),
       pessimistic = Value(pessimistic);
  static Insertable<TaskRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? day,
    Expression<int>? position,
    Expression<String>? name,
    Expression<String>? emoji,
    Expression<int>? colour,
    Expression<int>? optimistic,
    Expression<int>? likely,
    Expression<int>? pessimistic,
    Expression<int>? at,
    Expression<bool>? done,
    Expression<int>? doneAt,
    Expression<int>? realLength,
    Expression<int>? heldFrom,
    Expression<int>? heldLength,
    Expression<bool>? left,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (day != null) 'day': day,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (emoji != null) 'emoji': emoji,
      if (colour != null) 'colour': colour,
      if (optimistic != null) 'optimistic': optimistic,
      if (likely != null) 'likely': likely,
      if (pessimistic != null) 'pessimistic': pessimistic,
      if (at != null) 'at': at,
      if (done != null) 'done': done,
      if (doneAt != null) 'done_at': doneAt,
      if (realLength != null) 'real_length': realLength,
      if (heldFrom != null) 'held_from': heldFrom,
      if (heldLength != null) 'held_length': heldLength,
      if (left != null) 'left': left,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? day,
    Value<int>? position,
    Value<String>? name,
    Value<String>? emoji,
    Value<int>? colour,
    Value<int>? optimistic,
    Value<int>? likely,
    Value<int>? pessimistic,
    Value<int?>? at,
    Value<bool>? done,
    Value<int?>? doneAt,
    Value<int?>? realLength,
    Value<int?>? heldFrom,
    Value<int?>? heldLength,
    Value<bool>? left,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      day: day ?? this.day,
      position: position ?? this.position,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colour: colour ?? this.colour,
      optimistic: optimistic ?? this.optimistic,
      likely: likely ?? this.likely,
      pessimistic: pessimistic ?? this.pessimistic,
      at: at ?? this.at,
      done: done ?? this.done,
      doneAt: doneAt ?? this.doneAt,
      realLength: realLength ?? this.realLength,
      heldFrom: heldFrom ?? this.heldFrom,
      heldLength: heldLength ?? this.heldLength,
      left: left ?? this.left,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (colour.present) {
      map['colour'] = Variable<int>(colour.value);
    }
    if (optimistic.present) {
      map['optimistic'] = Variable<int>(optimistic.value);
    }
    if (likely.present) {
      map['likely'] = Variable<int>(likely.value);
    }
    if (pessimistic.present) {
      map['pessimistic'] = Variable<int>(pessimistic.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (doneAt.present) {
      map['done_at'] = Variable<int>(doneAt.value);
    }
    if (realLength.present) {
      map['real_length'] = Variable<int>(realLength.value);
    }
    if (heldFrom.present) {
      map['held_from'] = Variable<int>(heldFrom.value);
    }
    if (heldLength.present) {
      map['held_length'] = Variable<int>(heldLength.value);
    }
    if (left.present) {
      map['left'] = Variable<bool>(left.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('colour: $colour, ')
          ..write('optimistic: $optimistic, ')
          ..write('likely: $likely, ')
          ..write('pessimistic: $pessimistic, ')
          ..write('at: $at, ')
          ..write('done: $done, ')
          ..write('doneAt: $doneAt, ')
          ..write('realLength: $realLength, ')
          ..write('heldFrom: $heldFrom, ')
          ..write('heldLength: $heldLength, ')
          ..write('left: $left, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanDaysTable extends PlanDays
    with TableInfo<$PlanDaysTable, PlanDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<int> start = GeneratedColumn<int>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pauseMeta = const VerificationMeta('pause');
  @override
  late final GeneratedColumn<int> pause = GeneratedColumn<int>(
    'pause',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _aroundMeta = const VerificationMeta('around');
  @override
  late final GeneratedColumn<bool> around = GeneratedColumn<bool>(
    'around',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("around" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _fillMeta = const VerificationMeta('fill');
  @override
  late final GeneratedColumn<bool> fill = GeneratedColumn<bool>(
    'fill',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fill" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    day,
    start,
    pause,
    around,
    fill,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('pause')) {
      context.handle(
        _pauseMeta,
        pause.isAcceptableOrUnknown(data['pause']!, _pauseMeta),
      );
    }
    if (data.containsKey('around')) {
      context.handle(
        _aroundMeta,
        around.isAcceptableOrUnknown(data['around']!, _aroundMeta),
      );
    }
    if (data.containsKey('fill')) {
      context.handle(
        _fillMeta,
        fill.isAcceptableOrUnknown(data['fill']!, _fillMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanDayRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start'],
      )!,
      pause: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pause'],
      )!,
      around: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}around'],
      )!,
      fill: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fill'],
      )!,
    );
  }

  @override
  $PlanDaysTable createAlias(String alias) {
    return $PlanDaysTable(attachedDatabase, alias);
  }
}

class PlanDayRow extends DataClass implements Insertable<PlanDayRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int day;
  final int start;
  final int pause;
  final bool around;
  final bool fill;
  const PlanDayRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.day,
    required this.start,
    required this.pause,
    required this.around,
    required this.fill,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['day'] = Variable<int>(day);
    map['start'] = Variable<int>(start);
    map['pause'] = Variable<int>(pause);
    map['around'] = Variable<bool>(around);
    map['fill'] = Variable<bool>(fill);
    return map;
  }

  PlanDaysCompanion toCompanion(bool nullToAbsent) {
    return PlanDaysCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      day: Value(day),
      start: Value(start),
      pause: Value(pause),
      around: Value(around),
      fill: Value(fill),
    );
  }

  factory PlanDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanDayRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      day: serializer.fromJson<int>(json['day']),
      start: serializer.fromJson<int>(json['start']),
      pause: serializer.fromJson<int>(json['pause']),
      around: serializer.fromJson<bool>(json['around']),
      fill: serializer.fromJson<bool>(json['fill']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'day': serializer.toJson<int>(day),
      'start': serializer.toJson<int>(start),
      'pause': serializer.toJson<int>(pause),
      'around': serializer.toJson<bool>(around),
      'fill': serializer.toJson<bool>(fill),
    };
  }

  PlanDayRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? day,
    int? start,
    int? pause,
    bool? around,
    bool? fill,
  }) => PlanDayRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    day: day ?? this.day,
    start: start ?? this.start,
    pause: pause ?? this.pause,
    around: around ?? this.around,
    fill: fill ?? this.fill,
  );
  PlanDayRow copyWithCompanion(PlanDaysCompanion data) {
    return PlanDayRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      day: data.day.present ? data.day.value : this.day,
      start: data.start.present ? data.start.value : this.start,
      pause: data.pause.present ? data.pause.value : this.pause,
      around: data.around.present ? data.around.value : this.around,
      fill: data.fill.present ? data.fill.value : this.fill,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanDayRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('start: $start, ')
          ..write('pause: $pause, ')
          ..write('around: $around, ')
          ..write('fill: $fill')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, day, start, pause, around, fill);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanDayRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.day == this.day &&
          other.start == this.start &&
          other.pause == this.pause &&
          other.around == this.around &&
          other.fill == this.fill);
}

class PlanDaysCompanion extends UpdateCompanion<PlanDayRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> day;
  final Value<int> start;
  final Value<int> pause;
  final Value<bool> around;
  final Value<bool> fill;
  final Value<int> rowid;
  const PlanDaysCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.start = const Value.absent(),
    this.pause = const Value.absent(),
    this.around = const Value.absent(),
    this.fill = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanDaysCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required int day,
    required int start,
    this.pause = const Value.absent(),
    this.around = const Value.absent(),
    this.fill = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       start = Value(start);
  static Insertable<PlanDayRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? day,
    Expression<int>? start,
    Expression<int>? pause,
    Expression<bool>? around,
    Expression<bool>? fill,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (day != null) 'day': day,
      if (start != null) 'start': start,
      if (pause != null) 'pause': pause,
      if (around != null) 'around': around,
      if (fill != null) 'fill': fill,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanDaysCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? day,
    Value<int>? start,
    Value<int>? pause,
    Value<bool>? around,
    Value<bool>? fill,
    Value<int>? rowid,
  }) {
    return PlanDaysCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      day: day ?? this.day,
      start: start ?? this.start,
      pause: pause ?? this.pause,
      around: around ?? this.around,
      fill: fill ?? this.fill,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (start.present) {
      map['start'] = Variable<int>(start.value);
    }
    if (pause.present) {
      map['pause'] = Variable<int>(pause.value);
    }
    if (around.present) {
      map['around'] = Variable<bool>(around.value);
    }
    if (fill.present) {
      map['fill'] = Variable<bool>(fill.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanDaysCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('start: $start, ')
          ..write('pause: $pause, ')
          ..write('around: $around, ')
          ..write('fill: $fill, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReflectionsTable extends Reflections
    with TableInfo<$ReflectionsTable, ReflectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReflectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<int> start = GeneratedColumn<int>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishMeta = const VerificationMeta('finish');
  @override
  late final GeneratedColumn<int> finish = GeneratedColumn<int>(
    'finish',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reactionsMeta = const VerificationMeta(
    'reactions',
  );
  @override
  late final GeneratedColumn<String> reactions = GeneratedColumn<String>(
    'reactions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _paperMeta = const VerificationMeta('paper');
  @override
  late final GeneratedColumn<double> paper = GeneratedColumn<double>(
    'paper',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    day,
    start,
    finish,
    body,
    mood,
    reactions,
    paper,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reflections';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReflectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('finish')) {
      context.handle(
        _finishMeta,
        finish.isAcceptableOrUnknown(data['finish']!, _finishMeta),
      );
    } else if (isInserting) {
      context.missing(_finishMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('reactions')) {
      context.handle(
        _reactionsMeta,
        reactions.isAcceptableOrUnknown(data['reactions']!, _reactionsMeta),
      );
    }
    if (data.containsKey('paper')) {
      context.handle(
        _paperMeta,
        paper.isAcceptableOrUnknown(data['paper']!, _paperMeta),
      );
    } else if (isInserting) {
      context.missing(_paperMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReflectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReflectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start'],
      )!,
      finish: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finish'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      ),
      reactions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reactions'],
      )!,
      paper: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}paper'],
      )!,
    );
  }

  @override
  $ReflectionsTable createAlias(String alias) {
    return $ReflectionsTable(attachedDatabase, alias);
  }
}

class ReflectionRow extends DataClass implements Insertable<ReflectionRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int day;
  final int start;
  final int finish;
  final String body;
  final String? mood;

  /// Emoji with a space between them.
  final String reactions;

  /// How wide the paper is, in its own units.
  final double paper;
  const ReflectionRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.day,
    required this.start,
    required this.finish,
    required this.body,
    this.mood,
    required this.reactions,
    required this.paper,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['day'] = Variable<int>(day);
    map['start'] = Variable<int>(start);
    map['finish'] = Variable<int>(finish);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<String>(mood);
    }
    map['reactions'] = Variable<String>(reactions);
    map['paper'] = Variable<double>(paper);
    return map;
  }

  ReflectionsCompanion toCompanion(bool nullToAbsent) {
    return ReflectionsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      day: Value(day),
      start: Value(start),
      finish: Value(finish),
      body: Value(body),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      reactions: Value(reactions),
      paper: Value(paper),
    );
  }

  factory ReflectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReflectionRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      day: serializer.fromJson<int>(json['day']),
      start: serializer.fromJson<int>(json['start']),
      finish: serializer.fromJson<int>(json['finish']),
      body: serializer.fromJson<String>(json['body']),
      mood: serializer.fromJson<String?>(json['mood']),
      reactions: serializer.fromJson<String>(json['reactions']),
      paper: serializer.fromJson<double>(json['paper']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'day': serializer.toJson<int>(day),
      'start': serializer.toJson<int>(start),
      'finish': serializer.toJson<int>(finish),
      'body': serializer.toJson<String>(body),
      'mood': serializer.toJson<String?>(mood),
      'reactions': serializer.toJson<String>(reactions),
      'paper': serializer.toJson<double>(paper),
    };
  }

  ReflectionRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? day,
    int? start,
    int? finish,
    String? body,
    Value<String?> mood = const Value.absent(),
    String? reactions,
    double? paper,
  }) => ReflectionRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    day: day ?? this.day,
    start: start ?? this.start,
    finish: finish ?? this.finish,
    body: body ?? this.body,
    mood: mood.present ? mood.value : this.mood,
    reactions: reactions ?? this.reactions,
    paper: paper ?? this.paper,
  );
  ReflectionRow copyWithCompanion(ReflectionsCompanion data) {
    return ReflectionRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      day: data.day.present ? data.day.value : this.day,
      start: data.start.present ? data.start.value : this.start,
      finish: data.finish.present ? data.finish.value : this.finish,
      body: data.body.present ? data.body.value : this.body,
      mood: data.mood.present ? data.mood.value : this.mood,
      reactions: data.reactions.present ? data.reactions.value : this.reactions,
      paper: data.paper.present ? data.paper.value : this.paper,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReflectionRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('start: $start, ')
          ..write('finish: $finish, ')
          ..write('body: $body, ')
          ..write('mood: $mood, ')
          ..write('reactions: $reactions, ')
          ..write('paper: $paper')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    day,
    start,
    finish,
    body,
    mood,
    reactions,
    paper,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReflectionRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.day == this.day &&
          other.start == this.start &&
          other.finish == this.finish &&
          other.body == this.body &&
          other.mood == this.mood &&
          other.reactions == this.reactions &&
          other.paper == this.paper);
}

class ReflectionsCompanion extends UpdateCompanion<ReflectionRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> day;
  final Value<int> start;
  final Value<int> finish;
  final Value<String> body;
  final Value<String?> mood;
  final Value<String> reactions;
  final Value<double> paper;
  final Value<int> rowid;
  const ReflectionsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.start = const Value.absent(),
    this.finish = const Value.absent(),
    this.body = const Value.absent(),
    this.mood = const Value.absent(),
    this.reactions = const Value.absent(),
    this.paper = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReflectionsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required int day,
    required int start,
    required int finish,
    this.body = const Value.absent(),
    this.mood = const Value.absent(),
    this.reactions = const Value.absent(),
    required double paper,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       start = Value(start),
       finish = Value(finish),
       paper = Value(paper);
  static Insertable<ReflectionRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? day,
    Expression<int>? start,
    Expression<int>? finish,
    Expression<String>? body,
    Expression<String>? mood,
    Expression<String>? reactions,
    Expression<double>? paper,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (day != null) 'day': day,
      if (start != null) 'start': start,
      if (finish != null) 'finish': finish,
      if (body != null) 'body': body,
      if (mood != null) 'mood': mood,
      if (reactions != null) 'reactions': reactions,
      if (paper != null) 'paper': paper,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReflectionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? day,
    Value<int>? start,
    Value<int>? finish,
    Value<String>? body,
    Value<String?>? mood,
    Value<String>? reactions,
    Value<double>? paper,
    Value<int>? rowid,
  }) {
    return ReflectionsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      day: day ?? this.day,
      start: start ?? this.start,
      finish: finish ?? this.finish,
      body: body ?? this.body,
      mood: mood ?? this.mood,
      reactions: reactions ?? this.reactions,
      paper: paper ?? this.paper,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (start.present) {
      map['start'] = Variable<int>(start.value);
    }
    if (finish.present) {
      map['finish'] = Variable<int>(finish.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (reactions.present) {
      map['reactions'] = Variable<String>(reactions.value);
    }
    if (paper.present) {
      map['paper'] = Variable<double>(paper.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReflectionsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('start: $start, ')
          ..write('finish: $finish, ')
          ..write('body: $body, ')
          ..write('mood: $mood, ')
          ..write('reactions: $reactions, ')
          ..write('paper: $paper, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StrokesTable extends Strokes with TableInfo<$StrokesTable, StrokeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StrokesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _reflectionIdMeta = const VerificationMeta(
    'reflectionId',
  );
  @override
  late final GeneratedColumn<String> reflectionId = GeneratedColumn<String>(
    'reflection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reflections (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _zMeta = const VerificationMeta('z');
  @override
  late final GeneratedColumn<int> z = GeneratedColumn<int>(
    'z',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<int> colour = GeneratedColumn<int>(
    'colour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<double> width = GeneratedColumn<double>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<Uint8List> points = GeneratedColumn<Uint8List>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    reflectionId,
    z,
    colour,
    width,
    points,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'strokes';
  @override
  VerificationContext validateIntegrity(
    Insertable<StrokeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('reflection_id')) {
      context.handle(
        _reflectionIdMeta,
        reflectionId.isAcceptableOrUnknown(
          data['reflection_id']!,
          _reflectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reflectionIdMeta);
    }
    if (data.containsKey('z')) {
      context.handle(_zMeta, z.isAcceptableOrUnknown(data['z']!, _zMeta));
    } else if (isInserting) {
      context.missing(_zMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    } else if (isInserting) {
      context.missing(_colourMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StrokeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StrokeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      reflectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reflection_id'],
      )!,
      z: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}z'],
      )!,
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}colour'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}width'],
      )!,
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}points'],
      )!,
    );
  }

  @override
  $StrokesTable createAlias(String alias) {
    return $StrokesTable(attachedDatabase, alias);
  }
}

class StrokeRow extends DataClass implements Insertable<StrokeRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String reflectionId;

  /// Its place in the pile. Later strokes lie on earlier ones.
  final int z;
  final int colour;
  final double width;

  /// Packed by `pack` in `lib/reflect/rules/ink.dart`.
  final Uint8List points;
  const StrokeRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.reflectionId,
    required this.z,
    required this.colour,
    required this.width,
    required this.points,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['reflection_id'] = Variable<String>(reflectionId);
    map['z'] = Variable<int>(z);
    map['colour'] = Variable<int>(colour);
    map['width'] = Variable<double>(width);
    map['points'] = Variable<Uint8List>(points);
    return map;
  }

  StrokesCompanion toCompanion(bool nullToAbsent) {
    return StrokesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      reflectionId: Value(reflectionId),
      z: Value(z),
      colour: Value(colour),
      width: Value(width),
      points: Value(points),
    );
  }

  factory StrokeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StrokeRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      reflectionId: serializer.fromJson<String>(json['reflectionId']),
      z: serializer.fromJson<int>(json['z']),
      colour: serializer.fromJson<int>(json['colour']),
      width: serializer.fromJson<double>(json['width']),
      points: serializer.fromJson<Uint8List>(json['points']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'reflectionId': serializer.toJson<String>(reflectionId),
      'z': serializer.toJson<int>(z),
      'colour': serializer.toJson<int>(colour),
      'width': serializer.toJson<double>(width),
      'points': serializer.toJson<Uint8List>(points),
    };
  }

  StrokeRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? reflectionId,
    int? z,
    int? colour,
    double? width,
    Uint8List? points,
  }) => StrokeRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    reflectionId: reflectionId ?? this.reflectionId,
    z: z ?? this.z,
    colour: colour ?? this.colour,
    width: width ?? this.width,
    points: points ?? this.points,
  );
  StrokeRow copyWithCompanion(StrokesCompanion data) {
    return StrokeRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      reflectionId: data.reflectionId.present
          ? data.reflectionId.value
          : this.reflectionId,
      z: data.z.present ? data.z.value : this.z,
      colour: data.colour.present ? data.colour.value : this.colour,
      width: data.width.present ? data.width.value : this.width,
      points: data.points.present ? data.points.value : this.points,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StrokeRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('reflectionId: $reflectionId, ')
          ..write('z: $z, ')
          ..write('colour: $colour, ')
          ..write('width: $width, ')
          ..write('points: $points')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    reflectionId,
    z,
    colour,
    width,
    $driftBlobEquality.hash(points),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StrokeRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.reflectionId == this.reflectionId &&
          other.z == this.z &&
          other.colour == this.colour &&
          other.width == this.width &&
          $driftBlobEquality.equals(other.points, this.points));
}

class StrokesCompanion extends UpdateCompanion<StrokeRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> reflectionId;
  final Value<int> z;
  final Value<int> colour;
  final Value<double> width;
  final Value<Uint8List> points;
  final Value<int> rowid;
  const StrokesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.reflectionId = const Value.absent(),
    this.z = const Value.absent(),
    this.colour = const Value.absent(),
    this.width = const Value.absent(),
    this.points = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StrokesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String reflectionId,
    required int z,
    required int colour,
    required double width,
    required Uint8List points,
    this.rowid = const Value.absent(),
  }) : reflectionId = Value(reflectionId),
       z = Value(z),
       colour = Value(colour),
       width = Value(width),
       points = Value(points);
  static Insertable<StrokeRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? reflectionId,
    Expression<int>? z,
    Expression<int>? colour,
    Expression<double>? width,
    Expression<Uint8List>? points,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (reflectionId != null) 'reflection_id': reflectionId,
      if (z != null) 'z': z,
      if (colour != null) 'colour': colour,
      if (width != null) 'width': width,
      if (points != null) 'points': points,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StrokesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? reflectionId,
    Value<int>? z,
    Value<int>? colour,
    Value<double>? width,
    Value<Uint8List>? points,
    Value<int>? rowid,
  }) {
    return StrokesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reflectionId: reflectionId ?? this.reflectionId,
      z: z ?? this.z,
      colour: colour ?? this.colour,
      width: width ?? this.width,
      points: points ?? this.points,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (reflectionId.present) {
      map['reflection_id'] = Variable<String>(reflectionId.value);
    }
    if (z.present) {
      map['z'] = Variable<int>(z.value);
    }
    if (colour.present) {
      map['colour'] = Variable<int>(colour.value);
    }
    if (width.present) {
      map['width'] = Variable<double>(width.value);
    }
    if (points.present) {
      map['points'] = Variable<Uint8List>(points.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StrokesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('reflectionId: $reflectionId, ')
          ..write('z: $z, ')
          ..write('colour: $colour, ')
          ..write('width: $width, ')
          ..write('points: $points, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MoneyEntriesTable extends MoneyEntries
    with TableInfo<$MoneyEntriesTable, MoneyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoneyEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sideMeta = const VerificationMeta('side');
  @override
  late final GeneratedColumn<String> side = GeneratedColumn<String>(
    'side',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _repeatMeta = const VerificationMeta('repeat');
  @override
  late final GeneratedColumn<String> repeat = GeneratedColumn<String>(
    'repeat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    day,
    minute,
    kind,
    side,
    amount,
    category,
    title,
    repeat,
    goal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'money_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoneyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('side')) {
      context.handle(
        _sideMeta,
        side.isAcceptableOrUnknown(data['side']!, _sideMeta),
      );
    } else if (isInserting) {
      context.missing(_sideMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('repeat')) {
      context.handle(
        _repeatMeta,
        repeat.isAcceptableOrUnknown(data['repeat']!, _repeatMeta),
      );
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoneyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoneyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      side: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}side'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      repeat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat'],
      ),
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      ),
    );
  }

  @override
  $MoneyEntriesTable createAlias(String alias) {
    return $MoneyEntriesTable(attachedDatabase, alias);
  }
}

class MoneyRow extends DataClass implements Insertable<MoneyRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// The calendar date.
  final int day;
  final int? minute;

  /// The names in `lib/money/rules/ledger.dart`.
  final String kind;
  final String side;

  /// In paise, never below zero.
  final int amount;
  final String category;
  final String title;

  /// The repeat that entered it, which may be gone by now.
  final String? repeat;

  /// The goal it went to or came back from, which may be gone too.
  final String? goal;
  const MoneyRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.day,
    this.minute,
    required this.kind,
    required this.side,
    required this.amount,
    required this.category,
    required this.title,
    this.repeat,
    this.goal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['day'] = Variable<int>(day);
    if (!nullToAbsent || minute != null) {
      map['minute'] = Variable<int>(minute);
    }
    map['kind'] = Variable<String>(kind);
    map['side'] = Variable<String>(side);
    map['amount'] = Variable<int>(amount);
    map['category'] = Variable<String>(category);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || repeat != null) {
      map['repeat'] = Variable<String>(repeat);
    }
    if (!nullToAbsent || goal != null) {
      map['goal'] = Variable<String>(goal);
    }
    return map;
  }

  MoneyEntriesCompanion toCompanion(bool nullToAbsent) {
    return MoneyEntriesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      day: Value(day),
      minute: minute == null && nullToAbsent
          ? const Value.absent()
          : Value(minute),
      kind: Value(kind),
      side: Value(side),
      amount: Value(amount),
      category: Value(category),
      title: Value(title),
      repeat: repeat == null && nullToAbsent
          ? const Value.absent()
          : Value(repeat),
      goal: goal == null && nullToAbsent ? const Value.absent() : Value(goal),
    );
  }

  factory MoneyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoneyRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      day: serializer.fromJson<int>(json['day']),
      minute: serializer.fromJson<int?>(json['minute']),
      kind: serializer.fromJson<String>(json['kind']),
      side: serializer.fromJson<String>(json['side']),
      amount: serializer.fromJson<int>(json['amount']),
      category: serializer.fromJson<String>(json['category']),
      title: serializer.fromJson<String>(json['title']),
      repeat: serializer.fromJson<String?>(json['repeat']),
      goal: serializer.fromJson<String?>(json['goal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'day': serializer.toJson<int>(day),
      'minute': serializer.toJson<int?>(minute),
      'kind': serializer.toJson<String>(kind),
      'side': serializer.toJson<String>(side),
      'amount': serializer.toJson<int>(amount),
      'category': serializer.toJson<String>(category),
      'title': serializer.toJson<String>(title),
      'repeat': serializer.toJson<String?>(repeat),
      'goal': serializer.toJson<String?>(goal),
    };
  }

  MoneyRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? day,
    Value<int?> minute = const Value.absent(),
    String? kind,
    String? side,
    int? amount,
    String? category,
    String? title,
    Value<String?> repeat = const Value.absent(),
    Value<String?> goal = const Value.absent(),
  }) => MoneyRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    day: day ?? this.day,
    minute: minute.present ? minute.value : this.minute,
    kind: kind ?? this.kind,
    side: side ?? this.side,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    title: title ?? this.title,
    repeat: repeat.present ? repeat.value : this.repeat,
    goal: goal.present ? goal.value : this.goal,
  );
  MoneyRow copyWithCompanion(MoneyEntriesCompanion data) {
    return MoneyRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      day: data.day.present ? data.day.value : this.day,
      minute: data.minute.present ? data.minute.value : this.minute,
      kind: data.kind.present ? data.kind.value : this.kind,
      side: data.side.present ? data.side.value : this.side,
      amount: data.amount.present ? data.amount.value : this.amount,
      category: data.category.present ? data.category.value : this.category,
      title: data.title.present ? data.title.value : this.title,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
      goal: data.goal.present ? data.goal.value : this.goal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoneyRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('minute: $minute, ')
          ..write('kind: $kind, ')
          ..write('side: $side, ')
          ..write('amount: $amount, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('repeat: $repeat, ')
          ..write('goal: $goal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    day,
    minute,
    kind,
    side,
    amount,
    category,
    title,
    repeat,
    goal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoneyRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.day == this.day &&
          other.minute == this.minute &&
          other.kind == this.kind &&
          other.side == this.side &&
          other.amount == this.amount &&
          other.category == this.category &&
          other.title == this.title &&
          other.repeat == this.repeat &&
          other.goal == this.goal);
}

class MoneyEntriesCompanion extends UpdateCompanion<MoneyRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> day;
  final Value<int?> minute;
  final Value<String> kind;
  final Value<String> side;
  final Value<int> amount;
  final Value<String> category;
  final Value<String> title;
  final Value<String?> repeat;
  final Value<String?> goal;
  final Value<int> rowid;
  const MoneyEntriesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.minute = const Value.absent(),
    this.kind = const Value.absent(),
    this.side = const Value.absent(),
    this.amount = const Value.absent(),
    this.category = const Value.absent(),
    this.title = const Value.absent(),
    this.repeat = const Value.absent(),
    this.goal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MoneyEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required int day,
    this.minute = const Value.absent(),
    required String kind,
    required String side,
    required int amount,
    required String category,
    required String title,
    this.repeat = const Value.absent(),
    this.goal = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       kind = Value(kind),
       side = Value(side),
       amount = Value(amount),
       category = Value(category),
       title = Value(title);
  static Insertable<MoneyRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? day,
    Expression<int>? minute,
    Expression<String>? kind,
    Expression<String>? side,
    Expression<int>? amount,
    Expression<String>? category,
    Expression<String>? title,
    Expression<String>? repeat,
    Expression<String>? goal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (day != null) 'day': day,
      if (minute != null) 'minute': minute,
      if (kind != null) 'kind': kind,
      if (side != null) 'side': side,
      if (amount != null) 'amount': amount,
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (repeat != null) 'repeat': repeat,
      if (goal != null) 'goal': goal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MoneyEntriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? day,
    Value<int?>? minute,
    Value<String>? kind,
    Value<String>? side,
    Value<int>? amount,
    Value<String>? category,
    Value<String>? title,
    Value<String?>? repeat,
    Value<String?>? goal,
    Value<int>? rowid,
  }) {
    return MoneyEntriesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      day: day ?? this.day,
      minute: minute ?? this.minute,
      kind: kind ?? this.kind,
      side: side ?? this.side,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      title: title ?? this.title,
      repeat: repeat ?? this.repeat,
      goal: goal ?? this.goal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (side.present) {
      map['side'] = Variable<String>(side.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (repeat.present) {
      map['repeat'] = Variable<String>(repeat.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoneyEntriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('minute: $minute, ')
          ..write('kind: $kind, ')
          ..write('side: $side, ')
          ..write('amount: $amount, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('repeat: $repeat, ')
          ..write('goal: $goal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MoneyRepeatsTable extends MoneyRepeats
    with TableInfo<$MoneyRepeatsTable, MoneyRepeatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoneyRepeatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sideMeta = const VerificationMeta('side');
  @override
  late final GeneratedColumn<String> side = GeneratedColumn<String>(
    'side',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _dayOfMonthMeta = const VerificationMeta(
    'dayOfMonth',
  );
  @override
  late final GeneratedColumn<int> dayOfMonth = GeneratedColumn<int>(
    'day_of_month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _everyMeta = const VerificationMeta('every');
  @override
  late final GeneratedColumn<int> every = GeneratedColumn<int>(
    'every',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sinceMeta = const VerificationMeta('since');
  @override
  late final GeneratedColumn<int> since = GeneratedColumn<int>(
    'since',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _untilMeta = const VerificationMeta('until');
  @override
  late final GeneratedColumn<int> until = GeneratedColumn<int>(
    'until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _variesMeta = const VerificationMeta('varies');
  @override
  late final GeneratedColumn<bool> varies = GeneratedColumn<bool>(
    'varies',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("varies" IN (0, 1))',
    ),
  );
  static const VerificationMeta _lastMeta = const VerificationMeta('last');
  @override
  late final GeneratedColumn<int> last = GeneratedColumn<int>(
    'last',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    title,
    category,
    kind,
    side,
    amount,
    dayOfMonth,
    every,
    month,
    since,
    until,
    varies,
    last,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'money_repeats';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoneyRepeatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('side')) {
      context.handle(
        _sideMeta,
        side.isAcceptableOrUnknown(data['side']!, _sideMeta),
      );
    } else if (isInserting) {
      context.missing(_sideMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('day_of_month')) {
      context.handle(
        _dayOfMonthMeta,
        dayOfMonth.isAcceptableOrUnknown(
          data['day_of_month']!,
          _dayOfMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dayOfMonthMeta);
    }
    if (data.containsKey('every')) {
      context.handle(
        _everyMeta,
        every.isAcceptableOrUnknown(data['every']!, _everyMeta),
      );
    } else if (isInserting) {
      context.missing(_everyMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('since')) {
      context.handle(
        _sinceMeta,
        since.isAcceptableOrUnknown(data['since']!, _sinceMeta),
      );
    } else if (isInserting) {
      context.missing(_sinceMeta);
    }
    if (data.containsKey('until')) {
      context.handle(
        _untilMeta,
        until.isAcceptableOrUnknown(data['until']!, _untilMeta),
      );
    }
    if (data.containsKey('varies')) {
      context.handle(
        _variesMeta,
        varies.isAcceptableOrUnknown(data['varies']!, _variesMeta),
      );
    } else if (isInserting) {
      context.missing(_variesMeta);
    }
    if (data.containsKey('last')) {
      context.handle(
        _lastMeta,
        last.isAcceptableOrUnknown(data['last']!, _lastMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoneyRepeatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoneyRepeatRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      side: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}side'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      dayOfMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_of_month'],
      )!,
      every: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      since: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}since'],
      )!,
      until: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}until'],
      ),
      varies: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}varies'],
      )!,
      last: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last'],
      ),
    );
  }

  @override
  $MoneyRepeatsTable createAlias(String alias) {
    return $MoneyRepeatsTable(attachedDatabase, alias);
  }
}

class MoneyRepeatRow extends DataClass implements Insertable<MoneyRepeatRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String title;
  final String category;
  final String kind;
  final String side;
  final int amount;
  final int dayOfMonth;

  /// Every how many months, counted from [month].
  final int every;
  final int month;
  final int since;
  final int? until;
  final bool varies;

  /// How much comes on the last day, when it is another amount.
  final int? last;
  const MoneyRepeatRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.title,
    required this.category,
    required this.kind,
    required this.side,
    required this.amount,
    required this.dayOfMonth,
    required this.every,
    required this.month,
    required this.since,
    this.until,
    required this.varies,
    this.last,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['kind'] = Variable<String>(kind);
    map['side'] = Variable<String>(side);
    map['amount'] = Variable<int>(amount);
    map['day_of_month'] = Variable<int>(dayOfMonth);
    map['every'] = Variable<int>(every);
    map['month'] = Variable<int>(month);
    map['since'] = Variable<int>(since);
    if (!nullToAbsent || until != null) {
      map['until'] = Variable<int>(until);
    }
    map['varies'] = Variable<bool>(varies);
    if (!nullToAbsent || last != null) {
      map['last'] = Variable<int>(last);
    }
    return map;
  }

  MoneyRepeatsCompanion toCompanion(bool nullToAbsent) {
    return MoneyRepeatsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      title: Value(title),
      category: Value(category),
      kind: Value(kind),
      side: Value(side),
      amount: Value(amount),
      dayOfMonth: Value(dayOfMonth),
      every: Value(every),
      month: Value(month),
      since: Value(since),
      until: until == null && nullToAbsent
          ? const Value.absent()
          : Value(until),
      varies: Value(varies),
      last: last == null && nullToAbsent ? const Value.absent() : Value(last),
    );
  }

  factory MoneyRepeatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoneyRepeatRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      kind: serializer.fromJson<String>(json['kind']),
      side: serializer.fromJson<String>(json['side']),
      amount: serializer.fromJson<int>(json['amount']),
      dayOfMonth: serializer.fromJson<int>(json['dayOfMonth']),
      every: serializer.fromJson<int>(json['every']),
      month: serializer.fromJson<int>(json['month']),
      since: serializer.fromJson<int>(json['since']),
      until: serializer.fromJson<int?>(json['until']),
      varies: serializer.fromJson<bool>(json['varies']),
      last: serializer.fromJson<int?>(json['last']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'kind': serializer.toJson<String>(kind),
      'side': serializer.toJson<String>(side),
      'amount': serializer.toJson<int>(amount),
      'dayOfMonth': serializer.toJson<int>(dayOfMonth),
      'every': serializer.toJson<int>(every),
      'month': serializer.toJson<int>(month),
      'since': serializer.toJson<int>(since),
      'until': serializer.toJson<int?>(until),
      'varies': serializer.toJson<bool>(varies),
      'last': serializer.toJson<int?>(last),
    };
  }

  MoneyRepeatRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? title,
    String? category,
    String? kind,
    String? side,
    int? amount,
    int? dayOfMonth,
    int? every,
    int? month,
    int? since,
    Value<int?> until = const Value.absent(),
    bool? varies,
    Value<int?> last = const Value.absent(),
  }) => MoneyRepeatRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    title: title ?? this.title,
    category: category ?? this.category,
    kind: kind ?? this.kind,
    side: side ?? this.side,
    amount: amount ?? this.amount,
    dayOfMonth: dayOfMonth ?? this.dayOfMonth,
    every: every ?? this.every,
    month: month ?? this.month,
    since: since ?? this.since,
    until: until.present ? until.value : this.until,
    varies: varies ?? this.varies,
    last: last.present ? last.value : this.last,
  );
  MoneyRepeatRow copyWithCompanion(MoneyRepeatsCompanion data) {
    return MoneyRepeatRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      kind: data.kind.present ? data.kind.value : this.kind,
      side: data.side.present ? data.side.value : this.side,
      amount: data.amount.present ? data.amount.value : this.amount,
      dayOfMonth: data.dayOfMonth.present
          ? data.dayOfMonth.value
          : this.dayOfMonth,
      every: data.every.present ? data.every.value : this.every,
      month: data.month.present ? data.month.value : this.month,
      since: data.since.present ? data.since.value : this.since,
      until: data.until.present ? data.until.value : this.until,
      varies: data.varies.present ? data.varies.value : this.varies,
      last: data.last.present ? data.last.value : this.last,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoneyRepeatRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('kind: $kind, ')
          ..write('side: $side, ')
          ..write('amount: $amount, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('every: $every, ')
          ..write('month: $month, ')
          ..write('since: $since, ')
          ..write('until: $until, ')
          ..write('varies: $varies, ')
          ..write('last: $last')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    title,
    category,
    kind,
    side,
    amount,
    dayOfMonth,
    every,
    month,
    since,
    until,
    varies,
    last,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoneyRepeatRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.title == this.title &&
          other.category == this.category &&
          other.kind == this.kind &&
          other.side == this.side &&
          other.amount == this.amount &&
          other.dayOfMonth == this.dayOfMonth &&
          other.every == this.every &&
          other.month == this.month &&
          other.since == this.since &&
          other.until == this.until &&
          other.varies == this.varies &&
          other.last == this.last);
}

class MoneyRepeatsCompanion extends UpdateCompanion<MoneyRepeatRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> title;
  final Value<String> category;
  final Value<String> kind;
  final Value<String> side;
  final Value<int> amount;
  final Value<int> dayOfMonth;
  final Value<int> every;
  final Value<int> month;
  final Value<int> since;
  final Value<int?> until;
  final Value<bool> varies;
  final Value<int?> last;
  final Value<int> rowid;
  const MoneyRepeatsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.kind = const Value.absent(),
    this.side = const Value.absent(),
    this.amount = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.every = const Value.absent(),
    this.month = const Value.absent(),
    this.since = const Value.absent(),
    this.until = const Value.absent(),
    this.varies = const Value.absent(),
    this.last = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MoneyRepeatsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String title,
    required String category,
    required String kind,
    required String side,
    required int amount,
    required int dayOfMonth,
    required int every,
    required int month,
    required int since,
    this.until = const Value.absent(),
    required bool varies,
    this.last = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : title = Value(title),
       category = Value(category),
       kind = Value(kind),
       side = Value(side),
       amount = Value(amount),
       dayOfMonth = Value(dayOfMonth),
       every = Value(every),
       month = Value(month),
       since = Value(since),
       varies = Value(varies);
  static Insertable<MoneyRepeatRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? title,
    Expression<String>? category,
    Expression<String>? kind,
    Expression<String>? side,
    Expression<int>? amount,
    Expression<int>? dayOfMonth,
    Expression<int>? every,
    Expression<int>? month,
    Expression<int>? since,
    Expression<int>? until,
    Expression<bool>? varies,
    Expression<int>? last,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (kind != null) 'kind': kind,
      if (side != null) 'side': side,
      if (amount != null) 'amount': amount,
      if (dayOfMonth != null) 'day_of_month': dayOfMonth,
      if (every != null) 'every': every,
      if (month != null) 'month': month,
      if (since != null) 'since': since,
      if (until != null) 'until': until,
      if (varies != null) 'varies': varies,
      if (last != null) 'last': last,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MoneyRepeatsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? title,
    Value<String>? category,
    Value<String>? kind,
    Value<String>? side,
    Value<int>? amount,
    Value<int>? dayOfMonth,
    Value<int>? every,
    Value<int>? month,
    Value<int>? since,
    Value<int?>? until,
    Value<bool>? varies,
    Value<int?>? last,
    Value<int>? rowid,
  }) {
    return MoneyRepeatsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      title: title ?? this.title,
      category: category ?? this.category,
      kind: kind ?? this.kind,
      side: side ?? this.side,
      amount: amount ?? this.amount,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      every: every ?? this.every,
      month: month ?? this.month,
      since: since ?? this.since,
      until: until ?? this.until,
      varies: varies ?? this.varies,
      last: last ?? this.last,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (side.present) {
      map['side'] = Variable<String>(side.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (dayOfMonth.present) {
      map['day_of_month'] = Variable<int>(dayOfMonth.value);
    }
    if (every.present) {
      map['every'] = Variable<int>(every.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (since.present) {
      map['since'] = Variable<int>(since.value);
    }
    if (until.present) {
      map['until'] = Variable<int>(until.value);
    }
    if (varies.present) {
      map['varies'] = Variable<bool>(varies.value);
    }
    if (last.present) {
      map['last'] = Variable<int>(last.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoneyRepeatsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('kind: $kind, ')
          ..write('side: $side, ')
          ..write('amount: $amount, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('every: $every, ')
          ..write('month: $month, ')
          ..write('since: $since, ')
          ..write('until: $until, ')
          ..write('varies: $varies, ')
          ..write('last: $last, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MoneyDuesTable extends MoneyDues
    with TableInfo<$MoneyDuesTable, MoneyDueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoneyDuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _repeatIdMeta = const VerificationMeta(
    'repeatId',
  );
  @override
  late final GeneratedColumn<String> repeatId = GeneratedColumn<String>(
    'repeat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES money_repeats (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<int> period = GeneratedColumn<int>(
    'period',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    repeatId,
    period,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'money_dues';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoneyDueRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('repeat_id')) {
      context.handle(
        _repeatIdMeta,
        repeatId.isAcceptableOrUnknown(data['repeat_id']!, _repeatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repeatIdMeta);
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
      );
    } else if (isInserting) {
      context.missing(_periodMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {repeatId, period},
  ];
  @override
  MoneyDueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoneyDueRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      repeatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_id'],
      )!,
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period'],
      )!,
    );
  }

  @override
  $MoneyDuesTable createAlias(String alias) {
    return $MoneyDuesTable(attachedDatabase, alias);
  }
}

class MoneyDueRow extends DataClass implements Insertable<MoneyDueRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String repeatId;
  final int period;
  const MoneyDueRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.repeatId,
    required this.period,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['repeat_id'] = Variable<String>(repeatId);
    map['period'] = Variable<int>(period);
    return map;
  }

  MoneyDuesCompanion toCompanion(bool nullToAbsent) {
    return MoneyDuesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      repeatId: Value(repeatId),
      period: Value(period),
    );
  }

  factory MoneyDueRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoneyDueRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      repeatId: serializer.fromJson<String>(json['repeatId']),
      period: serializer.fromJson<int>(json['period']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'repeatId': serializer.toJson<String>(repeatId),
      'period': serializer.toJson<int>(period),
    };
  }

  MoneyDueRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? repeatId,
    int? period,
  }) => MoneyDueRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    repeatId: repeatId ?? this.repeatId,
    period: period ?? this.period,
  );
  MoneyDueRow copyWithCompanion(MoneyDuesCompanion data) {
    return MoneyDueRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      repeatId: data.repeatId.present ? data.repeatId.value : this.repeatId,
      period: data.period.present ? data.period.value : this.period,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoneyDueRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('repeatId: $repeatId, ')
          ..write('period: $period')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, repeatId, period);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoneyDueRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.repeatId == this.repeatId &&
          other.period == this.period);
}

class MoneyDuesCompanion extends UpdateCompanion<MoneyDueRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> repeatId;
  final Value<int> period;
  final Value<int> rowid;
  const MoneyDuesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.repeatId = const Value.absent(),
    this.period = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MoneyDuesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String repeatId,
    required int period,
    this.rowid = const Value.absent(),
  }) : repeatId = Value(repeatId),
       period = Value(period);
  static Insertable<MoneyDueRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? repeatId,
    Expression<int>? period,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (repeatId != null) 'repeat_id': repeatId,
      if (period != null) 'period': period,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MoneyDuesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? repeatId,
    Value<int>? period,
    Value<int>? rowid,
  }) {
    return MoneyDuesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      repeatId: repeatId ?? this.repeatId,
      period: period ?? this.period,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (repeatId.present) {
      map['repeat_id'] = Variable<String>(repeatId.value);
    }
    if (period.present) {
      map['period'] = Variable<int>(period.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoneyDuesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('repeatId: $repeatId, ')
          ..write('period: $period, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, GoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<int> colour = GeneratedColumn<int>(
    'colour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromDayMeta = const VerificationMeta(
    'fromDay',
  );
  @override
  late final GeneratedColumn<int> fromDay = GeneratedColumn<int>(
    'from_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<int> start = GeneratedColumn<int>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wholeMeta = const VerificationMeta('whole');
  @override
  late final GeneratedColumn<int> whole = GeneratedColumn<int>(
    'whole',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<int> rate = GeneratedColumn<int>(
    'rate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthlyMeta = const VerificationMeta(
    'monthly',
  );
  @override
  late final GeneratedColumn<int> monthly = GeneratedColumn<int>(
    'monthly',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _extraMeta = const VerificationMeta('extra');
  @override
  late final GeneratedColumn<int> extra = GeneratedColumn<int>(
    'extra',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wishedMeta = const VerificationMeta('wished');
  @override
  late final GeneratedColumn<int> wished = GeneratedColumn<int>(
    'wished',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _elsewhereMeta = const VerificationMeta(
    'elsewhere',
  );
  @override
  late final GeneratedColumn<bool> elsewhere = GeneratedColumn<bool>(
    'elsewhere',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("elsewhere" IN (0, 1))',
    ),
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatMeta = const VerificationMeta('repeat');
  @override
  late final GeneratedColumn<String> repeat = GeneratedColumn<String>(
    'repeat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payByMeta = const VerificationMeta('payBy');
  @override
  late final GeneratedColumn<String> payBy = GeneratedColumn<String>(
    'pay_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _potRateMeta = const VerificationMeta(
    'potRate',
  );
  @override
  late final GeneratedColumn<int> potRate = GeneratedColumn<int>(
    'pot_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _laterMeta = const VerificationMeta('later');
  @override
  late final GeneratedColumn<int> later = GeneratedColumn<int>(
    'later',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedMeta = const VerificationMeta('closed');
  @override
  late final GeneratedColumn<int> closed = GeneratedColumn<int>(
    'closed',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    position,
    name,
    emoji,
    colour,
    kind,
    fromDay,
    start,
    whole,
    rate,
    monthly,
    extra,
    wished,
    elsewhere,
    dueDay,
    repeat,
    payBy,
    potRate,
    later,
    closed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    } else if (isInserting) {
      context.missing(_emojiMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    } else if (isInserting) {
      context.missing(_colourMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('from_day')) {
      context.handle(
        _fromDayMeta,
        fromDay.isAcceptableOrUnknown(data['from_day']!, _fromDayMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDayMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('whole')) {
      context.handle(
        _wholeMeta,
        whole.isAcceptableOrUnknown(data['whole']!, _wholeMeta),
      );
    } else if (isInserting) {
      context.missing(_wholeMeta);
    }
    if (data.containsKey('rate')) {
      context.handle(
        _rateMeta,
        rate.isAcceptableOrUnknown(data['rate']!, _rateMeta),
      );
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    if (data.containsKey('monthly')) {
      context.handle(
        _monthlyMeta,
        monthly.isAcceptableOrUnknown(data['monthly']!, _monthlyMeta),
      );
    } else if (isInserting) {
      context.missing(_monthlyMeta);
    }
    if (data.containsKey('extra')) {
      context.handle(
        _extraMeta,
        extra.isAcceptableOrUnknown(data['extra']!, _extraMeta),
      );
    } else if (isInserting) {
      context.missing(_extraMeta);
    }
    if (data.containsKey('wished')) {
      context.handle(
        _wishedMeta,
        wished.isAcceptableOrUnknown(data['wished']!, _wishedMeta),
      );
    }
    if (data.containsKey('elsewhere')) {
      context.handle(
        _elsewhereMeta,
        elsewhere.isAcceptableOrUnknown(data['elsewhere']!, _elsewhereMeta),
      );
    } else if (isInserting) {
      context.missing(_elsewhereMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    }
    if (data.containsKey('repeat')) {
      context.handle(
        _repeatMeta,
        repeat.isAcceptableOrUnknown(data['repeat']!, _repeatMeta),
      );
    }
    if (data.containsKey('pay_by')) {
      context.handle(
        _payByMeta,
        payBy.isAcceptableOrUnknown(data['pay_by']!, _payByMeta),
      );
    }
    if (data.containsKey('pot_rate')) {
      context.handle(
        _potRateMeta,
        potRate.isAcceptableOrUnknown(data['pot_rate']!, _potRateMeta),
      );
    }
    if (data.containsKey('later')) {
      context.handle(
        _laterMeta,
        later.isAcceptableOrUnknown(data['later']!, _laterMeta),
      );
    }
    if (data.containsKey('closed')) {
      context.handle(
        _closedMeta,
        closed.isAcceptableOrUnknown(data['closed']!, _closedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}colour'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      fromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_day'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start'],
      )!,
      whole: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}whole'],
      )!,
      rate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate'],
      )!,
      monthly: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly'],
      )!,
      extra: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}extra'],
      )!,
      wished: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wished'],
      ),
      elsewhere: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}elsewhere'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      ),
      repeat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat'],
      ),
      payBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pay_by'],
      ),
      potRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pot_rate'],
      ),
      later: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}later'],
      ),
      closed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closed'],
      ),
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }
}

class GoalRow extends DataClass implements Insertable<GoalRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Its place in the owner's list. The first is the most important.
  final int position;
  final String name;
  final String emoji;
  final int colour;

  /// "saving" or "loan".
  final String kind;

  /// The day [start] was true: what was kept elsewhere, or what was owed. Amounts are in paise.
  final int fromDay;
  final int start;

  /// What it takes: the amount to save, or what was owed at first.
  final int whole;

  /// Interest a year, in thousandths of a percent.
  final int rate;

  /// The amount saved each month, or the EMI, and what is paid on top of the EMI.
  final int monthly;
  final int extra;

  /// The month it is wished for.
  final int? wished;

  /// Whether the money is kept outside the bank account.
  final bool elsewhere;

  /// For a loan the day its EMI is due. The repeat in Money that pays it, or that goes to a saving goal by itself.
  final int? dueDay;
  final String? repeat;

  /// For a loan: how the money on top of the EMI gets to it, the interest a year on what is saved for it, and the month from which
  /// on that can be paid in. The names of the first are in `lib/goals/rules/goal.dart`. Empty means every month at once.
  final String? payBy;
  final int? potRate;
  final int? later;

  /// The day it was put away.
  final int? closed;
  const GoalRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.position,
    required this.name,
    required this.emoji,
    required this.colour,
    required this.kind,
    required this.fromDay,
    required this.start,
    required this.whole,
    required this.rate,
    required this.monthly,
    required this.extra,
    this.wished,
    required this.elsewhere,
    this.dueDay,
    this.repeat,
    this.payBy,
    this.potRate,
    this.later,
    this.closed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['emoji'] = Variable<String>(emoji);
    map['colour'] = Variable<int>(colour);
    map['kind'] = Variable<String>(kind);
    map['from_day'] = Variable<int>(fromDay);
    map['start'] = Variable<int>(start);
    map['whole'] = Variable<int>(whole);
    map['rate'] = Variable<int>(rate);
    map['monthly'] = Variable<int>(monthly);
    map['extra'] = Variable<int>(extra);
    if (!nullToAbsent || wished != null) {
      map['wished'] = Variable<int>(wished);
    }
    map['elsewhere'] = Variable<bool>(elsewhere);
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    if (!nullToAbsent || repeat != null) {
      map['repeat'] = Variable<String>(repeat);
    }
    if (!nullToAbsent || payBy != null) {
      map['pay_by'] = Variable<String>(payBy);
    }
    if (!nullToAbsent || potRate != null) {
      map['pot_rate'] = Variable<int>(potRate);
    }
    if (!nullToAbsent || later != null) {
      map['later'] = Variable<int>(later);
    }
    if (!nullToAbsent || closed != null) {
      map['closed'] = Variable<int>(closed);
    }
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      position: Value(position),
      name: Value(name),
      emoji: Value(emoji),
      colour: Value(colour),
      kind: Value(kind),
      fromDay: Value(fromDay),
      start: Value(start),
      whole: Value(whole),
      rate: Value(rate),
      monthly: Value(monthly),
      extra: Value(extra),
      wished: wished == null && nullToAbsent
          ? const Value.absent()
          : Value(wished),
      elsewhere: Value(elsewhere),
      dueDay: dueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDay),
      repeat: repeat == null && nullToAbsent
          ? const Value.absent()
          : Value(repeat),
      payBy: payBy == null && nullToAbsent
          ? const Value.absent()
          : Value(payBy),
      potRate: potRate == null && nullToAbsent
          ? const Value.absent()
          : Value(potRate),
      later: later == null && nullToAbsent
          ? const Value.absent()
          : Value(later),
      closed: closed == null && nullToAbsent
          ? const Value.absent()
          : Value(closed),
    );
  }

  factory GoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      emoji: serializer.fromJson<String>(json['emoji']),
      colour: serializer.fromJson<int>(json['colour']),
      kind: serializer.fromJson<String>(json['kind']),
      fromDay: serializer.fromJson<int>(json['fromDay']),
      start: serializer.fromJson<int>(json['start']),
      whole: serializer.fromJson<int>(json['whole']),
      rate: serializer.fromJson<int>(json['rate']),
      monthly: serializer.fromJson<int>(json['monthly']),
      extra: serializer.fromJson<int>(json['extra']),
      wished: serializer.fromJson<int?>(json['wished']),
      elsewhere: serializer.fromJson<bool>(json['elsewhere']),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      repeat: serializer.fromJson<String?>(json['repeat']),
      payBy: serializer.fromJson<String?>(json['payBy']),
      potRate: serializer.fromJson<int?>(json['potRate']),
      later: serializer.fromJson<int?>(json['later']),
      closed: serializer.fromJson<int?>(json['closed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'emoji': serializer.toJson<String>(emoji),
      'colour': serializer.toJson<int>(colour),
      'kind': serializer.toJson<String>(kind),
      'fromDay': serializer.toJson<int>(fromDay),
      'start': serializer.toJson<int>(start),
      'whole': serializer.toJson<int>(whole),
      'rate': serializer.toJson<int>(rate),
      'monthly': serializer.toJson<int>(monthly),
      'extra': serializer.toJson<int>(extra),
      'wished': serializer.toJson<int?>(wished),
      'elsewhere': serializer.toJson<bool>(elsewhere),
      'dueDay': serializer.toJson<int?>(dueDay),
      'repeat': serializer.toJson<String?>(repeat),
      'payBy': serializer.toJson<String?>(payBy),
      'potRate': serializer.toJson<int?>(potRate),
      'later': serializer.toJson<int?>(later),
      'closed': serializer.toJson<int?>(closed),
    };
  }

  GoalRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? position,
    String? name,
    String? emoji,
    int? colour,
    String? kind,
    int? fromDay,
    int? start,
    int? whole,
    int? rate,
    int? monthly,
    int? extra,
    Value<int?> wished = const Value.absent(),
    bool? elsewhere,
    Value<int?> dueDay = const Value.absent(),
    Value<String?> repeat = const Value.absent(),
    Value<String?> payBy = const Value.absent(),
    Value<int?> potRate = const Value.absent(),
    Value<int?> later = const Value.absent(),
    Value<int?> closed = const Value.absent(),
  }) => GoalRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    position: position ?? this.position,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    colour: colour ?? this.colour,
    kind: kind ?? this.kind,
    fromDay: fromDay ?? this.fromDay,
    start: start ?? this.start,
    whole: whole ?? this.whole,
    rate: rate ?? this.rate,
    monthly: monthly ?? this.monthly,
    extra: extra ?? this.extra,
    wished: wished.present ? wished.value : this.wished,
    elsewhere: elsewhere ?? this.elsewhere,
    dueDay: dueDay.present ? dueDay.value : this.dueDay,
    repeat: repeat.present ? repeat.value : this.repeat,
    payBy: payBy.present ? payBy.value : this.payBy,
    potRate: potRate.present ? potRate.value : this.potRate,
    later: later.present ? later.value : this.later,
    closed: closed.present ? closed.value : this.closed,
  );
  GoalRow copyWithCompanion(GoalsCompanion data) {
    return GoalRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      colour: data.colour.present ? data.colour.value : this.colour,
      kind: data.kind.present ? data.kind.value : this.kind,
      fromDay: data.fromDay.present ? data.fromDay.value : this.fromDay,
      start: data.start.present ? data.start.value : this.start,
      whole: data.whole.present ? data.whole.value : this.whole,
      rate: data.rate.present ? data.rate.value : this.rate,
      monthly: data.monthly.present ? data.monthly.value : this.monthly,
      extra: data.extra.present ? data.extra.value : this.extra,
      wished: data.wished.present ? data.wished.value : this.wished,
      elsewhere: data.elsewhere.present ? data.elsewhere.value : this.elsewhere,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
      payBy: data.payBy.present ? data.payBy.value : this.payBy,
      potRate: data.potRate.present ? data.potRate.value : this.potRate,
      later: data.later.present ? data.later.value : this.later,
      closed: data.closed.present ? data.closed.value : this.closed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('colour: $colour, ')
          ..write('kind: $kind, ')
          ..write('fromDay: $fromDay, ')
          ..write('start: $start, ')
          ..write('whole: $whole, ')
          ..write('rate: $rate, ')
          ..write('monthly: $monthly, ')
          ..write('extra: $extra, ')
          ..write('wished: $wished, ')
          ..write('elsewhere: $elsewhere, ')
          ..write('dueDay: $dueDay, ')
          ..write('repeat: $repeat, ')
          ..write('payBy: $payBy, ')
          ..write('potRate: $potRate, ')
          ..write('later: $later, ')
          ..write('closed: $closed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    position,
    name,
    emoji,
    colour,
    kind,
    fromDay,
    start,
    whole,
    rate,
    monthly,
    extra,
    wished,
    elsewhere,
    dueDay,
    repeat,
    payBy,
    potRate,
    later,
    closed,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.position == this.position &&
          other.name == this.name &&
          other.emoji == this.emoji &&
          other.colour == this.colour &&
          other.kind == this.kind &&
          other.fromDay == this.fromDay &&
          other.start == this.start &&
          other.whole == this.whole &&
          other.rate == this.rate &&
          other.monthly == this.monthly &&
          other.extra == this.extra &&
          other.wished == this.wished &&
          other.elsewhere == this.elsewhere &&
          other.dueDay == this.dueDay &&
          other.repeat == this.repeat &&
          other.payBy == this.payBy &&
          other.potRate == this.potRate &&
          other.later == this.later &&
          other.closed == this.closed);
}

class GoalsCompanion extends UpdateCompanion<GoalRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> position;
  final Value<String> name;
  final Value<String> emoji;
  final Value<int> colour;
  final Value<String> kind;
  final Value<int> fromDay;
  final Value<int> start;
  final Value<int> whole;
  final Value<int> rate;
  final Value<int> monthly;
  final Value<int> extra;
  final Value<int?> wished;
  final Value<bool> elsewhere;
  final Value<int?> dueDay;
  final Value<String?> repeat;
  final Value<String?> payBy;
  final Value<int?> potRate;
  final Value<int?> later;
  final Value<int?> closed;
  final Value<int> rowid;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.emoji = const Value.absent(),
    this.colour = const Value.absent(),
    this.kind = const Value.absent(),
    this.fromDay = const Value.absent(),
    this.start = const Value.absent(),
    this.whole = const Value.absent(),
    this.rate = const Value.absent(),
    this.monthly = const Value.absent(),
    this.extra = const Value.absent(),
    this.wished = const Value.absent(),
    this.elsewhere = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.repeat = const Value.absent(),
    this.payBy = const Value.absent(),
    this.potRate = const Value.absent(),
    this.later = const Value.absent(),
    this.closed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required int position,
    required String name,
    required String emoji,
    required int colour,
    required String kind,
    required int fromDay,
    required int start,
    required int whole,
    required int rate,
    required int monthly,
    required int extra,
    this.wished = const Value.absent(),
    required bool elsewhere,
    this.dueDay = const Value.absent(),
    this.repeat = const Value.absent(),
    this.payBy = const Value.absent(),
    this.potRate = const Value.absent(),
    this.later = const Value.absent(),
    this.closed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : position = Value(position),
       name = Value(name),
       emoji = Value(emoji),
       colour = Value(colour),
       kind = Value(kind),
       fromDay = Value(fromDay),
       start = Value(start),
       whole = Value(whole),
       rate = Value(rate),
       monthly = Value(monthly),
       extra = Value(extra),
       elsewhere = Value(elsewhere);
  static Insertable<GoalRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? position,
    Expression<String>? name,
    Expression<String>? emoji,
    Expression<int>? colour,
    Expression<String>? kind,
    Expression<int>? fromDay,
    Expression<int>? start,
    Expression<int>? whole,
    Expression<int>? rate,
    Expression<int>? monthly,
    Expression<int>? extra,
    Expression<int>? wished,
    Expression<bool>? elsewhere,
    Expression<int>? dueDay,
    Expression<String>? repeat,
    Expression<String>? payBy,
    Expression<int>? potRate,
    Expression<int>? later,
    Expression<int>? closed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (emoji != null) 'emoji': emoji,
      if (colour != null) 'colour': colour,
      if (kind != null) 'kind': kind,
      if (fromDay != null) 'from_day': fromDay,
      if (start != null) 'start': start,
      if (whole != null) 'whole': whole,
      if (rate != null) 'rate': rate,
      if (monthly != null) 'monthly': monthly,
      if (extra != null) 'extra': extra,
      if (wished != null) 'wished': wished,
      if (elsewhere != null) 'elsewhere': elsewhere,
      if (dueDay != null) 'due_day': dueDay,
      if (repeat != null) 'repeat': repeat,
      if (payBy != null) 'pay_by': payBy,
      if (potRate != null) 'pot_rate': potRate,
      if (later != null) 'later': later,
      if (closed != null) 'closed': closed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? position,
    Value<String>? name,
    Value<String>? emoji,
    Value<int>? colour,
    Value<String>? kind,
    Value<int>? fromDay,
    Value<int>? start,
    Value<int>? whole,
    Value<int>? rate,
    Value<int>? monthly,
    Value<int>? extra,
    Value<int?>? wished,
    Value<bool>? elsewhere,
    Value<int?>? dueDay,
    Value<String?>? repeat,
    Value<String?>? payBy,
    Value<int?>? potRate,
    Value<int?>? later,
    Value<int?>? closed,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      position: position ?? this.position,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colour: colour ?? this.colour,
      kind: kind ?? this.kind,
      fromDay: fromDay ?? this.fromDay,
      start: start ?? this.start,
      whole: whole ?? this.whole,
      rate: rate ?? this.rate,
      monthly: monthly ?? this.monthly,
      extra: extra ?? this.extra,
      wished: wished ?? this.wished,
      elsewhere: elsewhere ?? this.elsewhere,
      dueDay: dueDay ?? this.dueDay,
      repeat: repeat ?? this.repeat,
      payBy: payBy ?? this.payBy,
      potRate: potRate ?? this.potRate,
      later: later ?? this.later,
      closed: closed ?? this.closed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (colour.present) {
      map['colour'] = Variable<int>(colour.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (fromDay.present) {
      map['from_day'] = Variable<int>(fromDay.value);
    }
    if (start.present) {
      map['start'] = Variable<int>(start.value);
    }
    if (whole.present) {
      map['whole'] = Variable<int>(whole.value);
    }
    if (rate.present) {
      map['rate'] = Variable<int>(rate.value);
    }
    if (monthly.present) {
      map['monthly'] = Variable<int>(monthly.value);
    }
    if (extra.present) {
      map['extra'] = Variable<int>(extra.value);
    }
    if (wished.present) {
      map['wished'] = Variable<int>(wished.value);
    }
    if (elsewhere.present) {
      map['elsewhere'] = Variable<bool>(elsewhere.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (repeat.present) {
      map['repeat'] = Variable<String>(repeat.value);
    }
    if (payBy.present) {
      map['pay_by'] = Variable<String>(payBy.value);
    }
    if (potRate.present) {
      map['pot_rate'] = Variable<int>(potRate.value);
    }
    if (later.present) {
      map['later'] = Variable<int>(later.value);
    }
    if (closed.present) {
      map['closed'] = Variable<int>(closed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('colour: $colour, ')
          ..write('kind: $kind, ')
          ..write('fromDay: $fromDay, ')
          ..write('start: $start, ')
          ..write('whole: $whole, ')
          ..write('rate: $rate, ')
          ..write('monthly: $monthly, ')
          ..write('extra: $extra, ')
          ..write('wished: $wished, ')
          ..write('elsewhere: $elsewhere, ')
          ..write('dueDay: $dueDay, ')
          ..write('repeat: $repeat, ')
          ..write('payBy: $payBy, ')
          ..write('potRate: $potRate, ')
          ..write('later: $later, ')
          ..write('closed: $closed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalMovesTable extends GoalMoves
    with TableInfo<$GoalMovesTable, GoalMoveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalMovesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    goalId,
    day,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalMoveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalMoveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalMoveRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $GoalMovesTable createAlias(String alias) {
    return $GoalMovesTable(attachedDatabase, alias);
  }
}

class GoalMoveRow extends DataClass implements Insertable<GoalMoveRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String goalId;
  final int day;
  final int amount;
  const GoalMoveRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.goalId,
    required this.day,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['goal_id'] = Variable<String>(goalId);
    map['day'] = Variable<int>(day);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  GoalMovesCompanion toCompanion(bool nullToAbsent) {
    return GoalMovesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      goalId: Value(goalId),
      day: Value(day),
      amount: Value(amount),
    );
  }

  factory GoalMoveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalMoveRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      goalId: serializer.fromJson<String>(json['goalId']),
      day: serializer.fromJson<int>(json['day']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'goalId': serializer.toJson<String>(goalId),
      'day': serializer.toJson<int>(day),
      'amount': serializer.toJson<int>(amount),
    };
  }

  GoalMoveRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? goalId,
    int? day,
    int? amount,
  }) => GoalMoveRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    goalId: goalId ?? this.goalId,
    day: day ?? this.day,
    amount: amount ?? this.amount,
  );
  GoalMoveRow copyWithCompanion(GoalMovesCompanion data) {
    return GoalMoveRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      day: data.day.present ? data.day.value : this.day,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalMoveRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('goalId: $goalId, ')
          ..write('day: $day, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, goalId, day, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalMoveRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.goalId == this.goalId &&
          other.day == this.day &&
          other.amount == this.amount);
}

class GoalMovesCompanion extends UpdateCompanion<GoalMoveRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> goalId;
  final Value<int> day;
  final Value<int> amount;
  final Value<int> rowid;
  const GoalMovesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.goalId = const Value.absent(),
    this.day = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalMovesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String goalId,
    required int day,
    required int amount,
    this.rowid = const Value.absent(),
  }) : goalId = Value(goalId),
       day = Value(day),
       amount = Value(amount);
  static Insertable<GoalMoveRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? goalId,
    Expression<int>? day,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (goalId != null) 'goal_id': goalId,
      if (day != null) 'day': day,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalMovesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? goalId,
    Value<int>? day,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return GoalMovesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      goalId: goalId ?? this.goalId,
      day: day ?? this.day,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalMovesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('goalId: $goalId, ')
          ..write('day: $day, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalMonthsTable extends GoalMonths
    with TableInfo<$GoalMonthsTable, GoalMonthRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalMonthsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<int> period = GeneratedColumn<int>(
    'period',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _freeMeta = const VerificationMeta('free');
  @override
  late final GeneratedColumn<int> free = GeneratedColumn<int>(
    'free',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    goalId,
    period,
    free,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_months';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalMonthRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
      );
    } else if (isInserting) {
      context.missing(_periodMeta);
    }
    if (data.containsKey('free')) {
      context.handle(
        _freeMeta,
        free.isAcceptableOrUnknown(data['free']!, _freeMeta),
      );
    } else if (isInserting) {
      context.missing(_freeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {goalId, period},
  ];
  @override
  GoalMonthRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalMonthRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_id'],
      )!,
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period'],
      )!,
      free: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free'],
      )!,
    );
  }

  @override
  $GoalMonthsTable createAlias(String alias) {
    return $GoalMonthsTable(attachedDatabase, alias);
  }
}

class GoalMonthRow extends DataClass implements Insertable<GoalMonthRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String goalId;
  final int period;

  /// How much money of reached goals was in the question. Below zero, it left some to others.
  final int free;
  const GoalMonthRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.goalId,
    required this.period,
    required this.free,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['goal_id'] = Variable<String>(goalId);
    map['period'] = Variable<int>(period);
    map['free'] = Variable<int>(free);
    return map;
  }

  GoalMonthsCompanion toCompanion(bool nullToAbsent) {
    return GoalMonthsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      goalId: Value(goalId),
      period: Value(period),
      free: Value(free),
    );
  }

  factory GoalMonthRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalMonthRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      goalId: serializer.fromJson<String>(json['goalId']),
      period: serializer.fromJson<int>(json['period']),
      free: serializer.fromJson<int>(json['free']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'goalId': serializer.toJson<String>(goalId),
      'period': serializer.toJson<int>(period),
      'free': serializer.toJson<int>(free),
    };
  }

  GoalMonthRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? goalId,
    int? period,
    int? free,
  }) => GoalMonthRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    goalId: goalId ?? this.goalId,
    period: period ?? this.period,
    free: free ?? this.free,
  );
  GoalMonthRow copyWithCompanion(GoalMonthsCompanion data) {
    return GoalMonthRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      period: data.period.present ? data.period.value : this.period,
      free: data.free.present ? data.free.value : this.free,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalMonthRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('goalId: $goalId, ')
          ..write('period: $period, ')
          ..write('free: $free')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, goalId, period, free);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalMonthRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.goalId == this.goalId &&
          other.period == this.period &&
          other.free == this.free);
}

class GoalMonthsCompanion extends UpdateCompanion<GoalMonthRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> goalId;
  final Value<int> period;
  final Value<int> free;
  final Value<int> rowid;
  const GoalMonthsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.goalId = const Value.absent(),
    this.period = const Value.absent(),
    this.free = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalMonthsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String goalId,
    required int period,
    required int free,
    this.rowid = const Value.absent(),
  }) : goalId = Value(goalId),
       period = Value(period),
       free = Value(free);
  static Insertable<GoalMonthRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? goalId,
    Expression<int>? period,
    Expression<int>? free,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (goalId != null) 'goal_id': goalId,
      if (period != null) 'period': period,
      if (free != null) 'free': free,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalMonthsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? goalId,
    Value<int>? period,
    Value<int>? free,
    Value<int>? rowid,
  }) {
    return GoalMonthsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      goalId: goalId ?? this.goalId,
      period: period ?? this.period,
      free: free ?? this.free,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (period.present) {
      map['period'] = Variable<int>(period.value);
    }
    if (free.present) {
      map['free'] = Variable<int>(free.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalMonthsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('goalId: $goalId, ')
          ..write('period: $period, ')
          ..write('free: $free, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodPhotosTable extends FoodPhotos
    with TableInfo<$FoodPhotosTable, FoodPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _pictureMeta = const VerificationMeta(
    'picture',
  );
  @override
  late final GeneratedColumn<Uint8List> picture = GeneratedColumn<Uint8List>(
    'picture',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, picture];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('picture')) {
      context.handle(
        _pictureMeta,
        picture.isAcceptableOrUnknown(data['picture']!, _pictureMeta),
      );
    } else if (isInserting) {
      context.missing(_pictureMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodPhotoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      picture: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}picture'],
      )!,
    );
  }

  @override
  $FoodPhotosTable createAlias(String alias) {
    return $FoodPhotosTable(attachedDatabase, alias);
  }
}

class FoodPhotoRow extends DataClass implements Insertable<FoodPhotoRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Uint8List picture;
  const FoodPhotoRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.picture,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['picture'] = Variable<Uint8List>(picture);
    return map;
  }

  FoodPhotosCompanion toCompanion(bool nullToAbsent) {
    return FoodPhotosCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      picture: Value(picture),
    );
  }

  factory FoodPhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodPhotoRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      picture: serializer.fromJson<Uint8List>(json['picture']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'picture': serializer.toJson<Uint8List>(picture),
    };
  }

  FoodPhotoRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Uint8List? picture,
  }) => FoodPhotoRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    picture: picture ?? this.picture,
  );
  FoodPhotoRow copyWithCompanion(FoodPhotosCompanion data) {
    return FoodPhotoRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      picture: data.picture.present ? data.picture.value : this.picture,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodPhotoRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('picture: $picture')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, $driftBlobEquality.hash(picture));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodPhotoRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          $driftBlobEquality.equals(other.picture, this.picture));
}

class FoodPhotosCompanion extends UpdateCompanion<FoodPhotoRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<Uint8List> picture;
  final Value<int> rowid;
  const FoodPhotosCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.picture = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodPhotosCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required Uint8List picture,
    this.rowid = const Value.absent(),
  }) : picture = Value(picture);
  static Insertable<FoodPhotoRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<Uint8List>? picture,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (picture != null) 'picture': picture,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodPhotosCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<Uint8List>? picture,
    Value<int>? rowid,
  }) {
    return FoodPhotosCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      picture: picture ?? this.picture,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (picture.present) {
      map['picture'] = Variable<Uint8List>(picture.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodPhotosCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('picture: $picture, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodEntriesTable extends FoodEntries
    with TableInfo<$FoodEntriesTable, FoodEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<double> count = GeneratedColumn<double>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _measureMeta = const VerificationMeta(
    'measure',
  );
  @override
  late final GeneratedColumn<String> measure = GeneratedColumn<String>(
    'measure',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mlMeta = const VerificationMeta('ml');
  @override
  late final GeneratedColumn<bool> ml = GeneratedColumn<bool>(
    'ml',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ml" IN (0, 1))',
    ),
  );
  static const VerificationMeta _per100Meta = const VerificationMeta('per100');
  @override
  late final GeneratedColumn<String> per100 = GeneratedColumn<String>(
    'per100',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodMeta = const VerificationMeta('food');
  @override
  late final GeneratedColumn<String> food = GeneratedColumn<String>(
    'food',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<String> photo = GeneratedColumn<String>(
    'photo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES food_photos (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    day,
    minute,
    name,
    count,
    measure,
    weight,
    ml,
    per100,
    food,
    photo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    } else if (isInserting) {
      context.missing(_minuteMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    if (data.containsKey('measure')) {
      context.handle(
        _measureMeta,
        measure.isAcceptableOrUnknown(data['measure']!, _measureMeta),
      );
    } else if (isInserting) {
      context.missing(_measureMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    } else if (isInserting) {
      context.missing(_weightMeta);
    }
    if (data.containsKey('ml')) {
      context.handle(_mlMeta, ml.isAcceptableOrUnknown(data['ml']!, _mlMeta));
    } else if (isInserting) {
      context.missing(_mlMeta);
    }
    if (data.containsKey('per100')) {
      context.handle(
        _per100Meta,
        per100.isAcceptableOrUnknown(data['per100']!, _per100Meta),
      );
    } else if (isInserting) {
      context.missing(_per100Meta);
    }
    if (data.containsKey('food')) {
      context.handle(
        _foodMeta,
        food.isAcceptableOrUnknown(data['food']!, _foodMeta),
      );
    }
    if (data.containsKey('photo')) {
      context.handle(
        _photoMeta,
        photo.isAcceptableOrUnknown(data['photo']!, _photoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}count'],
      )!,
      measure: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measure'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
      ml: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ml'],
      )!,
      per100: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}per100'],
      )!,
      food: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food'],
      ),
      photo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo'],
      ),
    );
  }

  @override
  $FoodEntriesTable createAlias(String alias) {
    return $FoodEntriesTable(attachedDatabase, alias);
  }
}

class FoodEntryRow extends DataClass implements Insertable<FoodEntryRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int day;
  final int minute;
  final String name;

  /// "1.5" of a measure that is called "cup" and weighs 200 g. With [ml] it is 200 ml.
  final double count;
  final String measure;
  final double weight;
  final bool ml;

  /// For 100 g or 100 ml, written by `Values.write` in `lib/food/rules/nutrients.dart`.
  final String per100;

  /// The key of its food, which may be gone by now.
  final String? food;
  final String? photo;
  const FoodEntryRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.day,
    required this.minute,
    required this.name,
    required this.count,
    required this.measure,
    required this.weight,
    required this.ml,
    required this.per100,
    this.food,
    this.photo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['day'] = Variable<int>(day);
    map['minute'] = Variable<int>(minute);
    map['name'] = Variable<String>(name);
    map['count'] = Variable<double>(count);
    map['measure'] = Variable<String>(measure);
    map['weight'] = Variable<double>(weight);
    map['ml'] = Variable<bool>(ml);
    map['per100'] = Variable<String>(per100);
    if (!nullToAbsent || food != null) {
      map['food'] = Variable<String>(food);
    }
    if (!nullToAbsent || photo != null) {
      map['photo'] = Variable<String>(photo);
    }
    return map;
  }

  FoodEntriesCompanion toCompanion(bool nullToAbsent) {
    return FoodEntriesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      day: Value(day),
      minute: Value(minute),
      name: Value(name),
      count: Value(count),
      measure: Value(measure),
      weight: Value(weight),
      ml: Value(ml),
      per100: Value(per100),
      food: food == null && nullToAbsent ? const Value.absent() : Value(food),
      photo: photo == null && nullToAbsent
          ? const Value.absent()
          : Value(photo),
    );
  }

  factory FoodEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodEntryRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      day: serializer.fromJson<int>(json['day']),
      minute: serializer.fromJson<int>(json['minute']),
      name: serializer.fromJson<String>(json['name']),
      count: serializer.fromJson<double>(json['count']),
      measure: serializer.fromJson<String>(json['measure']),
      weight: serializer.fromJson<double>(json['weight']),
      ml: serializer.fromJson<bool>(json['ml']),
      per100: serializer.fromJson<String>(json['per100']),
      food: serializer.fromJson<String?>(json['food']),
      photo: serializer.fromJson<String?>(json['photo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'day': serializer.toJson<int>(day),
      'minute': serializer.toJson<int>(minute),
      'name': serializer.toJson<String>(name),
      'count': serializer.toJson<double>(count),
      'measure': serializer.toJson<String>(measure),
      'weight': serializer.toJson<double>(weight),
      'ml': serializer.toJson<bool>(ml),
      'per100': serializer.toJson<String>(per100),
      'food': serializer.toJson<String?>(food),
      'photo': serializer.toJson<String?>(photo),
    };
  }

  FoodEntryRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? day,
    int? minute,
    String? name,
    double? count,
    String? measure,
    double? weight,
    bool? ml,
    String? per100,
    Value<String?> food = const Value.absent(),
    Value<String?> photo = const Value.absent(),
  }) => FoodEntryRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    day: day ?? this.day,
    minute: minute ?? this.minute,
    name: name ?? this.name,
    count: count ?? this.count,
    measure: measure ?? this.measure,
    weight: weight ?? this.weight,
    ml: ml ?? this.ml,
    per100: per100 ?? this.per100,
    food: food.present ? food.value : this.food,
    photo: photo.present ? photo.value : this.photo,
  );
  FoodEntryRow copyWithCompanion(FoodEntriesCompanion data) {
    return FoodEntryRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      day: data.day.present ? data.day.value : this.day,
      minute: data.minute.present ? data.minute.value : this.minute,
      name: data.name.present ? data.name.value : this.name,
      count: data.count.present ? data.count.value : this.count,
      measure: data.measure.present ? data.measure.value : this.measure,
      weight: data.weight.present ? data.weight.value : this.weight,
      ml: data.ml.present ? data.ml.value : this.ml,
      per100: data.per100.present ? data.per100.value : this.per100,
      food: data.food.present ? data.food.value : this.food,
      photo: data.photo.present ? data.photo.value : this.photo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntryRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('minute: $minute, ')
          ..write('name: $name, ')
          ..write('count: $count, ')
          ..write('measure: $measure, ')
          ..write('weight: $weight, ')
          ..write('ml: $ml, ')
          ..write('per100: $per100, ')
          ..write('food: $food, ')
          ..write('photo: $photo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    day,
    minute,
    name,
    count,
    measure,
    weight,
    ml,
    per100,
    food,
    photo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodEntryRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.day == this.day &&
          other.minute == this.minute &&
          other.name == this.name &&
          other.count == this.count &&
          other.measure == this.measure &&
          other.weight == this.weight &&
          other.ml == this.ml &&
          other.per100 == this.per100 &&
          other.food == this.food &&
          other.photo == this.photo);
}

class FoodEntriesCompanion extends UpdateCompanion<FoodEntryRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> day;
  final Value<int> minute;
  final Value<String> name;
  final Value<double> count;
  final Value<String> measure;
  final Value<double> weight;
  final Value<bool> ml;
  final Value<String> per100;
  final Value<String?> food;
  final Value<String?> photo;
  final Value<int> rowid;
  const FoodEntriesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.minute = const Value.absent(),
    this.name = const Value.absent(),
    this.count = const Value.absent(),
    this.measure = const Value.absent(),
    this.weight = const Value.absent(),
    this.ml = const Value.absent(),
    this.per100 = const Value.absent(),
    this.food = const Value.absent(),
    this.photo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required int day,
    required int minute,
    required String name,
    required double count,
    required String measure,
    required double weight,
    required bool ml,
    required String per100,
    this.food = const Value.absent(),
    this.photo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       minute = Value(minute),
       name = Value(name),
       count = Value(count),
       measure = Value(measure),
       weight = Value(weight),
       ml = Value(ml),
       per100 = Value(per100);
  static Insertable<FoodEntryRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? day,
    Expression<int>? minute,
    Expression<String>? name,
    Expression<double>? count,
    Expression<String>? measure,
    Expression<double>? weight,
    Expression<bool>? ml,
    Expression<String>? per100,
    Expression<String>? food,
    Expression<String>? photo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (day != null) 'day': day,
      if (minute != null) 'minute': minute,
      if (name != null) 'name': name,
      if (count != null) 'count': count,
      if (measure != null) 'measure': measure,
      if (weight != null) 'weight': weight,
      if (ml != null) 'ml': ml,
      if (per100 != null) 'per100': per100,
      if (food != null) 'food': food,
      if (photo != null) 'photo': photo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodEntriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? day,
    Value<int>? minute,
    Value<String>? name,
    Value<double>? count,
    Value<String>? measure,
    Value<double>? weight,
    Value<bool>? ml,
    Value<String>? per100,
    Value<String?>? food,
    Value<String?>? photo,
    Value<int>? rowid,
  }) {
    return FoodEntriesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      day: day ?? this.day,
      minute: minute ?? this.minute,
      name: name ?? this.name,
      count: count ?? this.count,
      measure: measure ?? this.measure,
      weight: weight ?? this.weight,
      ml: ml ?? this.ml,
      per100: per100 ?? this.per100,
      food: food ?? this.food,
      photo: photo ?? this.photo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (count.present) {
      map['count'] = Variable<double>(count.value);
    }
    if (measure.present) {
      map['measure'] = Variable<String>(measure.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (ml.present) {
      map['ml'] = Variable<bool>(ml.value);
    }
    if (per100.present) {
      map['per100'] = Variable<String>(per100.value);
    }
    if (food.present) {
      map['food'] = Variable<String>(food.value);
    }
    if (photo.present) {
      map['photo'] = Variable<String>(photo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('minute: $minute, ')
          ..write('name: $name, ')
          ..write('count: $count, ')
          ..write('measure: $measure, ')
          ..write('weight: $weight, ')
          ..write('ml: $ml, ')
          ..write('per100: $per100, ')
          ..write('food: $food, ')
          ..write('photo: $photo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OwnFoodsTable extends OwnFoods
    with TableInfo<$OwnFoodsTable, OwnFoodRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwnFoodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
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
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mlMeta = const VerificationMeta('ml');
  @override
  late final GeneratedColumn<bool> ml = GeneratedColumn<bool>(
    'ml',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ml" IN (0, 1))',
    ),
  );
  static const VerificationMeta _per100Meta = const VerificationMeta('per100');
  @override
  late final GeneratedColumn<String> per100 = GeneratedColumn<String>(
    'per100',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _measuresMeta = const VerificationMeta(
    'measures',
  );
  @override
  late final GeneratedColumn<String> measures = GeneratedColumn<String>(
    'measures',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    name,
    brand,
    ml,
    per100,
    measures,
    barcode,
    code,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'own_foods';
  @override
  VerificationContext validateIntegrity(
    Insertable<OwnFoodRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    } else if (isInserting) {
      context.missing(_brandMeta);
    }
    if (data.containsKey('ml')) {
      context.handle(_mlMeta, ml.isAcceptableOrUnknown(data['ml']!, _mlMeta));
    } else if (isInserting) {
      context.missing(_mlMeta);
    }
    if (data.containsKey('per100')) {
      context.handle(
        _per100Meta,
        per100.isAcceptableOrUnknown(data['per100']!, _per100Meta),
      );
    } else if (isInserting) {
      context.missing(_per100Meta);
    }
    if (data.containsKey('measures')) {
      context.handle(
        _measuresMeta,
        measures.isAcceptableOrUnknown(data['measures']!, _measuresMeta),
      );
    } else if (isInserting) {
      context.missing(_measuresMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OwnFoodRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwnFoodRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      ml: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ml'],
      )!,
      per100: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}per100'],
      )!,
      measures: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measures'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
    );
  }

  @override
  $OwnFoodsTable createAlias(String alias) {
    return $OwnFoodsTable(attachedDatabase, alias);
  }
}

class OwnFoodRow extends DataClass implements Insertable<OwnFoodRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final String brand;
  final bool ml;
  final String per100;

  /// "serving=30" on lines of their own.
  final String measures;
  final String? barcode;

  /// The recipe's code in its file. Empty for the owner's own.
  final String? code;
  const OwnFoodRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.brand,
    required this.ml,
    required this.per100,
    required this.measures,
    this.barcode,
    this.code,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['name'] = Variable<String>(name);
    map['brand'] = Variable<String>(brand);
    map['ml'] = Variable<bool>(ml);
    map['per100'] = Variable<String>(per100);
    map['measures'] = Variable<String>(measures);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    return map;
  }

  OwnFoodsCompanion toCompanion(bool nullToAbsent) {
    return OwnFoodsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      name: Value(name),
      brand: Value(brand),
      ml: Value(ml),
      per100: Value(per100),
      measures: Value(measures),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
    );
  }

  factory OwnFoodRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwnFoodRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String>(json['brand']),
      ml: serializer.fromJson<bool>(json['ml']),
      per100: serializer.fromJson<String>(json['per100']),
      measures: serializer.fromJson<String>(json['measures']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      code: serializer.fromJson<String?>(json['code']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String>(brand),
      'ml': serializer.toJson<bool>(ml),
      'per100': serializer.toJson<String>(per100),
      'measures': serializer.toJson<String>(measures),
      'barcode': serializer.toJson<String?>(barcode),
      'code': serializer.toJson<String?>(code),
    };
  }

  OwnFoodRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    String? brand,
    bool? ml,
    String? per100,
    String? measures,
    Value<String?> barcode = const Value.absent(),
    Value<String?> code = const Value.absent(),
  }) => OwnFoodRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    name: name ?? this.name,
    brand: brand ?? this.brand,
    ml: ml ?? this.ml,
    per100: per100 ?? this.per100,
    measures: measures ?? this.measures,
    barcode: barcode.present ? barcode.value : this.barcode,
    code: code.present ? code.value : this.code,
  );
  OwnFoodRow copyWithCompanion(OwnFoodsCompanion data) {
    return OwnFoodRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      ml: data.ml.present ? data.ml.value : this.ml,
      per100: data.per100.present ? data.per100.value : this.per100,
      measures: data.measures.present ? data.measures.value : this.measures,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      code: data.code.present ? data.code.value : this.code,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwnFoodRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('ml: $ml, ')
          ..write('per100: $per100, ')
          ..write('measures: $measures, ')
          ..write('barcode: $barcode, ')
          ..write('code: $code')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    name,
    brand,
    ml,
    per100,
    measures,
    barcode,
    code,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwnFoodRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.ml == this.ml &&
          other.per100 == this.per100 &&
          other.measures == this.measures &&
          other.barcode == this.barcode &&
          other.code == this.code);
}

class OwnFoodsCompanion extends UpdateCompanion<OwnFoodRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> name;
  final Value<String> brand;
  final Value<bool> ml;
  final Value<String> per100;
  final Value<String> measures;
  final Value<String?> barcode;
  final Value<String?> code;
  final Value<int> rowid;
  const OwnFoodsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.ml = const Value.absent(),
    this.per100 = const Value.absent(),
    this.measures = const Value.absent(),
    this.barcode = const Value.absent(),
    this.code = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OwnFoodsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String name,
    required String brand,
    required bool ml,
    required String per100,
    required String measures,
    this.barcode = const Value.absent(),
    this.code = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       brand = Value(brand),
       ml = Value(ml),
       per100 = Value(per100),
       measures = Value(measures);
  static Insertable<OwnFoodRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<bool>? ml,
    Expression<String>? per100,
    Expression<String>? measures,
    Expression<String>? barcode,
    Expression<String>? code,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (ml != null) 'ml': ml,
      if (per100 != null) 'per100': per100,
      if (measures != null) 'measures': measures,
      if (barcode != null) 'barcode': barcode,
      if (code != null) 'code': code,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OwnFoodsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? name,
    Value<String>? brand,
    Value<bool>? ml,
    Value<String>? per100,
    Value<String>? measures,
    Value<String?>? barcode,
    Value<String?>? code,
    Value<int>? rowid,
  }) {
    return OwnFoodsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      ml: ml ?? this.ml,
      per100: per100 ?? this.per100,
      measures: measures ?? this.measures,
      barcode: barcode ?? this.barcode,
      code: code ?? this.code,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (ml.present) {
      map['ml'] = Variable<bool>(ml.value);
    }
    if (per100.present) {
      map['per100'] = Variable<String>(per100.value);
    }
    if (measures.present) {
      map['measures'] = Variable<String>(measures.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnFoodsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('ml: $ml, ')
          ..write('per100: $per100, ')
          ..write('measures: $measures, ')
          ..write('barcode: $barcode, ')
          ..write('code: $code, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodMeasuresTable extends FoodMeasures
    with TableInfo<$FoodMeasuresTable, FoodMeasureRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodMeasuresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _foodMeta = const VerificationMeta('food');
  @override
  late final GeneratedColumn<String> food = GeneratedColumn<String>(
    'food',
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
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    food,
    name,
    weight,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_measures';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodMeasureRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('food')) {
      context.handle(
        _foodMeta,
        food.isAcceptableOrUnknown(data['food']!, _foodMeta),
      );
    } else if (isInserting) {
      context.missing(_foodMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    } else if (isInserting) {
      context.missing(_weightMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {food, name},
  ];
  @override
  FoodMeasureRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodMeasureRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      food: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
    );
  }

  @override
  $FoodMeasuresTable createAlias(String alias) {
    return $FoodMeasuresTable(attachedDatabase, alias);
  }
}

class FoodMeasureRow extends DataClass implements Insertable<FoodMeasureRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String food;
  final String name;
  final double weight;
  const FoodMeasureRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.food,
    required this.name,
    required this.weight,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['food'] = Variable<String>(food);
    map['name'] = Variable<String>(name);
    map['weight'] = Variable<double>(weight);
    return map;
  }

  FoodMeasuresCompanion toCompanion(bool nullToAbsent) {
    return FoodMeasuresCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      food: Value(food),
      name: Value(name),
      weight: Value(weight),
    );
  }

  factory FoodMeasureRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodMeasureRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      food: serializer.fromJson<String>(json['food']),
      name: serializer.fromJson<String>(json['name']),
      weight: serializer.fromJson<double>(json['weight']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'food': serializer.toJson<String>(food),
      'name': serializer.toJson<String>(name),
      'weight': serializer.toJson<double>(weight),
    };
  }

  FoodMeasureRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? food,
    String? name,
    double? weight,
  }) => FoodMeasureRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    food: food ?? this.food,
    name: name ?? this.name,
    weight: weight ?? this.weight,
  );
  FoodMeasureRow copyWithCompanion(FoodMeasuresCompanion data) {
    return FoodMeasureRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      food: data.food.present ? data.food.value : this.food,
      name: data.name.present ? data.name.value : this.name,
      weight: data.weight.present ? data.weight.value : this.weight,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodMeasureRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('food: $food, ')
          ..write('name: $name, ')
          ..write('weight: $weight')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, food, name, weight);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodMeasureRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.food == this.food &&
          other.name == this.name &&
          other.weight == this.weight);
}

class FoodMeasuresCompanion extends UpdateCompanion<FoodMeasureRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> food;
  final Value<String> name;
  final Value<double> weight;
  final Value<int> rowid;
  const FoodMeasuresCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.food = const Value.absent(),
    this.name = const Value.absent(),
    this.weight = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodMeasuresCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String food,
    required String name,
    required double weight,
    this.rowid = const Value.absent(),
  }) : food = Value(food),
       name = Value(name),
       weight = Value(weight);
  static Insertable<FoodMeasureRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? food,
    Expression<String>? name,
    Expression<double>? weight,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (food != null) 'food': food,
      if (name != null) 'name': name,
      if (weight != null) 'weight': weight,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodMeasuresCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? food,
    Value<String>? name,
    Value<double>? weight,
    Value<int>? rowid,
  }) {
    return FoodMeasuresCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      food: food ?? this.food,
      name: name ?? this.name,
      weight: weight ?? this.weight,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (food.present) {
      map['food'] = Variable<String>(food.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodMeasuresCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('food: $food, ')
          ..write('name: $name, ')
          ..write('weight: $weight, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodTargetsTable extends FoodTargets
    with TableInfo<$FoodTargetsTable, FoodTargetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodTargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _nutrientMeta = const VerificationMeta(
    'nutrient',
  );
  @override
  late final GeneratedColumn<String> nutrient = GeneratedColumn<String>(
    'nutrient',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromDayMeta = const VerificationMeta(
    'fromDay',
  );
  @override
  late final GeneratedColumn<int> fromDay = GeneratedColumn<int>(
    'from_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    nutrient,
    fromDay,
    kind,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodTargetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('nutrient')) {
      context.handle(
        _nutrientMeta,
        nutrient.isAcceptableOrUnknown(data['nutrient']!, _nutrientMeta),
      );
    } else if (isInserting) {
      context.missing(_nutrientMeta);
    }
    if (data.containsKey('from_day')) {
      context.handle(
        _fromDayMeta,
        fromDay.isAcceptableOrUnknown(data['from_day']!, _fromDayMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDayMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {nutrient, fromDay},
  ];
  @override
  FoodTargetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodTargetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      nutrient: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nutrient'],
      )!,
      fromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_day'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      ),
    );
  }

  @override
  $FoodTargetsTable createAlias(String alias) {
    return $FoodTargetsTable(attachedDatabase, alias);
  }
}

class FoodTargetRow extends DataClass implements Insertable<FoodTargetRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String nutrient;
  final int fromDay;

  /// The names in `lib/food/rules/targets.dart`.
  final String kind;
  final double? amount;
  const FoodTargetRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.nutrient,
    required this.fromDay,
    required this.kind,
    this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['nutrient'] = Variable<String>(nutrient);
    map['from_day'] = Variable<int>(fromDay);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<double>(amount);
    }
    return map;
  }

  FoodTargetsCompanion toCompanion(bool nullToAbsent) {
    return FoodTargetsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      nutrient: Value(nutrient),
      fromDay: Value(fromDay),
      kind: Value(kind),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
    );
  }

  factory FoodTargetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodTargetRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      nutrient: serializer.fromJson<String>(json['nutrient']),
      fromDay: serializer.fromJson<int>(json['fromDay']),
      kind: serializer.fromJson<String>(json['kind']),
      amount: serializer.fromJson<double?>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'nutrient': serializer.toJson<String>(nutrient),
      'fromDay': serializer.toJson<int>(fromDay),
      'kind': serializer.toJson<String>(kind),
      'amount': serializer.toJson<double?>(amount),
    };
  }

  FoodTargetRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? nutrient,
    int? fromDay,
    String? kind,
    Value<double?> amount = const Value.absent(),
  }) => FoodTargetRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    nutrient: nutrient ?? this.nutrient,
    fromDay: fromDay ?? this.fromDay,
    kind: kind ?? this.kind,
    amount: amount.present ? amount.value : this.amount,
  );
  FoodTargetRow copyWithCompanion(FoodTargetsCompanion data) {
    return FoodTargetRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      nutrient: data.nutrient.present ? data.nutrient.value : this.nutrient,
      fromDay: data.fromDay.present ? data.fromDay.value : this.fromDay,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodTargetRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('nutrient: $nutrient, ')
          ..write('fromDay: $fromDay, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, nutrient, fromDay, kind, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodTargetRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.nutrient == this.nutrient &&
          other.fromDay == this.fromDay &&
          other.kind == this.kind &&
          other.amount == this.amount);
}

class FoodTargetsCompanion extends UpdateCompanion<FoodTargetRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> nutrient;
  final Value<int> fromDay;
  final Value<String> kind;
  final Value<double?> amount;
  final Value<int> rowid;
  const FoodTargetsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.nutrient = const Value.absent(),
    this.fromDay = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodTargetsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String nutrient,
    required int fromDay,
    required String kind,
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nutrient = Value(nutrient),
       fromDay = Value(fromDay),
       kind = Value(kind);
  static Insertable<FoodTargetRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? nutrient,
    Expression<int>? fromDay,
    Expression<String>? kind,
    Expression<double>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (nutrient != null) 'nutrient': nutrient,
      if (fromDay != null) 'from_day': fromDay,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodTargetsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? nutrient,
    Value<int>? fromDay,
    Value<String>? kind,
    Value<double?>? amount,
    Value<int>? rowid,
  }) {
    return FoodTargetsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      nutrient: nutrient ?? this.nutrient,
      fromDay: fromDay ?? this.fromDay,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (nutrient.present) {
      map['nutrient'] = Variable<String>(nutrient.value);
    }
    if (fromDay.present) {
      map['from_day'] = Variable<int>(fromDay.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodTargetsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('nutrient: $nutrient, ')
          ..write('fromDay: $fromDay, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeightsTable extends Weights with TableInfo<$WeightsTable, WeightRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<int> grams = GeneratedColumn<int>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, day, grams];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weights';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grams'],
      )!,
    );
  }

  @override
  $WeightsTable createAlias(String alias) {
    return $WeightsTable(attachedDatabase, alias);
  }
}

class WeightRow extends DataClass implements Insertable<WeightRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int day;
  final int grams;
  const WeightRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.day,
    required this.grams,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['day'] = Variable<int>(day);
    map['grams'] = Variable<int>(grams);
    return map;
  }

  WeightsCompanion toCompanion(bool nullToAbsent) {
    return WeightsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      day: Value(day),
      grams: Value(grams),
    );
  }

  factory WeightRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      day: serializer.fromJson<int>(json['day']),
      grams: serializer.fromJson<int>(json['grams']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'day': serializer.toJson<int>(day),
      'grams': serializer.toJson<int>(grams),
    };
  }

  WeightRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? day,
    int? grams,
  }) => WeightRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    day: day ?? this.day,
    grams: grams ?? this.grams,
  );
  WeightRow copyWithCompanion(WeightsCompanion data) {
    return WeightRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      day: data.day.present ? data.day.value : this.day,
      grams: data.grams.present ? data.grams.value : this.grams,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, day, grams);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.day == this.day &&
          other.grams == this.grams);
}

class WeightsCompanion extends UpdateCompanion<WeightRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> day;
  final Value<int> grams;
  final Value<int> rowid;
  const WeightsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.grams = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeightsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required int day,
    required int grams,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       grams = Value(grams);
  static Insertable<WeightRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? day,
    Expression<int>? grams,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (day != null) 'day': day,
      if (grams != null) 'grams': grams,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeightsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? day,
    Value<int>? grams,
    Value<int>? rowid,
  }) {
    return WeightsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      day: day ?? this.day,
      grams: grams ?? this.grams,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (grams.present) {
      map['grams'] = Variable<int>(grams.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('grams: $grams, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BodiesTable extends Bodies with TableInfo<$BodiesTable, BodyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _fromDayMeta = const VerificationMeta(
    'fromDay',
  );
  @override
  late final GeneratedColumn<int> fromDay = GeneratedColumn<int>(
    'from_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bornMeta = const VerificationMeta('born');
  @override
  late final GeneratedColumn<int> born = GeneratedColumn<int>(
    'born',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<int> grams = GeneratedColumn<int>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lifeMeta = const VerificationMeta('life');
  @override
  late final GeneratedColumn<String> life = GeneratedColumn<String>(
    'life',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aimMeta = const VerificationMeta('aim');
  @override
  late final GeneratedColumn<String> aim = GeneratedColumn<String>(
    'aim',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paceMeta = const VerificationMeta('pace');
  @override
  late final GeneratedColumn<String> pace = GeneratedColumn<String>(
    'pace',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _declinedGramsMeta = const VerificationMeta(
    'declinedGrams',
  );
  @override
  late final GeneratedColumn<int> declinedGrams = GeneratedColumn<int>(
    'declined_grams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _declinedDayMeta = const VerificationMeta(
    'declinedDay',
  );
  @override
  late final GeneratedColumn<int> declinedDay = GeneratedColumn<int>(
    'declined_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    fromDay,
    sex,
    born,
    height,
    grams,
    life,
    aim,
    pace,
    declinedGrams,
    declinedDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bodies';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('from_day')) {
      context.handle(
        _fromDayMeta,
        fromDay.isAcceptableOrUnknown(data['from_day']!, _fromDayMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDayMeta);
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    } else if (isInserting) {
      context.missing(_sexMeta);
    }
    if (data.containsKey('born')) {
      context.handle(
        _bornMeta,
        born.isAcceptableOrUnknown(data['born']!, _bornMeta),
      );
    } else if (isInserting) {
      context.missing(_bornMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    if (data.containsKey('life')) {
      context.handle(
        _lifeMeta,
        life.isAcceptableOrUnknown(data['life']!, _lifeMeta),
      );
    } else if (isInserting) {
      context.missing(_lifeMeta);
    }
    if (data.containsKey('aim')) {
      context.handle(
        _aimMeta,
        aim.isAcceptableOrUnknown(data['aim']!, _aimMeta),
      );
    }
    if (data.containsKey('pace')) {
      context.handle(
        _paceMeta,
        pace.isAcceptableOrUnknown(data['pace']!, _paceMeta),
      );
    } else if (isInserting) {
      context.missing(_paceMeta);
    }
    if (data.containsKey('declined_grams')) {
      context.handle(
        _declinedGramsMeta,
        declinedGrams.isAcceptableOrUnknown(
          data['declined_grams']!,
          _declinedGramsMeta,
        ),
      );
    }
    if (data.containsKey('declined_day')) {
      context.handle(
        _declinedDayMeta,
        declinedDay.isAcceptableOrUnknown(
          data['declined_day']!,
          _declinedDayMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      fromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_day'],
      )!,
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      )!,
      born: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}born'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grams'],
      )!,
      life: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}life'],
      )!,
      aim: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aim'],
      ),
      pace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pace'],
      )!,
      declinedGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}declined_grams'],
      ),
      declinedDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}declined_day'],
      ),
    );
  }

  @override
  $BodiesTable createAlias(String alias) {
    return $BodiesTable(attachedDatabase, alias);
  }
}

class BodyRow extends DataClass implements Insertable<BodyRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int fromDay;
  final String sex;

  /// A year, millimetres and grams.
  final int born;
  final int height;
  final int grams;
  final String life;

  /// Empty when nothing is to be worked out.
  final String? aim;
  final String pace;

  /// A weight and a day whose new targets were not wanted.
  final int? declinedGrams;
  final int? declinedDay;
  const BodyRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.fromDay,
    required this.sex,
    required this.born,
    required this.height,
    required this.grams,
    required this.life,
    this.aim,
    required this.pace,
    this.declinedGrams,
    this.declinedDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['from_day'] = Variable<int>(fromDay);
    map['sex'] = Variable<String>(sex);
    map['born'] = Variable<int>(born);
    map['height'] = Variable<int>(height);
    map['grams'] = Variable<int>(grams);
    map['life'] = Variable<String>(life);
    if (!nullToAbsent || aim != null) {
      map['aim'] = Variable<String>(aim);
    }
    map['pace'] = Variable<String>(pace);
    if (!nullToAbsent || declinedGrams != null) {
      map['declined_grams'] = Variable<int>(declinedGrams);
    }
    if (!nullToAbsent || declinedDay != null) {
      map['declined_day'] = Variable<int>(declinedDay);
    }
    return map;
  }

  BodiesCompanion toCompanion(bool nullToAbsent) {
    return BodiesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      fromDay: Value(fromDay),
      sex: Value(sex),
      born: Value(born),
      height: Value(height),
      grams: Value(grams),
      life: Value(life),
      aim: aim == null && nullToAbsent ? const Value.absent() : Value(aim),
      pace: Value(pace),
      declinedGrams: declinedGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(declinedGrams),
      declinedDay: declinedDay == null && nullToAbsent
          ? const Value.absent()
          : Value(declinedDay),
    );
  }

  factory BodyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      fromDay: serializer.fromJson<int>(json['fromDay']),
      sex: serializer.fromJson<String>(json['sex']),
      born: serializer.fromJson<int>(json['born']),
      height: serializer.fromJson<int>(json['height']),
      grams: serializer.fromJson<int>(json['grams']),
      life: serializer.fromJson<String>(json['life']),
      aim: serializer.fromJson<String?>(json['aim']),
      pace: serializer.fromJson<String>(json['pace']),
      declinedGrams: serializer.fromJson<int?>(json['declinedGrams']),
      declinedDay: serializer.fromJson<int?>(json['declinedDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'fromDay': serializer.toJson<int>(fromDay),
      'sex': serializer.toJson<String>(sex),
      'born': serializer.toJson<int>(born),
      'height': serializer.toJson<int>(height),
      'grams': serializer.toJson<int>(grams),
      'life': serializer.toJson<String>(life),
      'aim': serializer.toJson<String?>(aim),
      'pace': serializer.toJson<String>(pace),
      'declinedGrams': serializer.toJson<int?>(declinedGrams),
      'declinedDay': serializer.toJson<int?>(declinedDay),
    };
  }

  BodyRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? fromDay,
    String? sex,
    int? born,
    int? height,
    int? grams,
    String? life,
    Value<String?> aim = const Value.absent(),
    String? pace,
    Value<int?> declinedGrams = const Value.absent(),
    Value<int?> declinedDay = const Value.absent(),
  }) => BodyRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    fromDay: fromDay ?? this.fromDay,
    sex: sex ?? this.sex,
    born: born ?? this.born,
    height: height ?? this.height,
    grams: grams ?? this.grams,
    life: life ?? this.life,
    aim: aim.present ? aim.value : this.aim,
    pace: pace ?? this.pace,
    declinedGrams: declinedGrams.present
        ? declinedGrams.value
        : this.declinedGrams,
    declinedDay: declinedDay.present ? declinedDay.value : this.declinedDay,
  );
  BodyRow copyWithCompanion(BodiesCompanion data) {
    return BodyRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      fromDay: data.fromDay.present ? data.fromDay.value : this.fromDay,
      sex: data.sex.present ? data.sex.value : this.sex,
      born: data.born.present ? data.born.value : this.born,
      height: data.height.present ? data.height.value : this.height,
      grams: data.grams.present ? data.grams.value : this.grams,
      life: data.life.present ? data.life.value : this.life,
      aim: data.aim.present ? data.aim.value : this.aim,
      pace: data.pace.present ? data.pace.value : this.pace,
      declinedGrams: data.declinedGrams.present
          ? data.declinedGrams.value
          : this.declinedGrams,
      declinedDay: data.declinedDay.present
          ? data.declinedDay.value
          : this.declinedDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('fromDay: $fromDay, ')
          ..write('sex: $sex, ')
          ..write('born: $born, ')
          ..write('height: $height, ')
          ..write('grams: $grams, ')
          ..write('life: $life, ')
          ..write('aim: $aim, ')
          ..write('pace: $pace, ')
          ..write('declinedGrams: $declinedGrams, ')
          ..write('declinedDay: $declinedDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    fromDay,
    sex,
    born,
    height,
    grams,
    life,
    aim,
    pace,
    declinedGrams,
    declinedDay,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.fromDay == this.fromDay &&
          other.sex == this.sex &&
          other.born == this.born &&
          other.height == this.height &&
          other.grams == this.grams &&
          other.life == this.life &&
          other.aim == this.aim &&
          other.pace == this.pace &&
          other.declinedGrams == this.declinedGrams &&
          other.declinedDay == this.declinedDay);
}

class BodiesCompanion extends UpdateCompanion<BodyRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> fromDay;
  final Value<String> sex;
  final Value<int> born;
  final Value<int> height;
  final Value<int> grams;
  final Value<String> life;
  final Value<String?> aim;
  final Value<String> pace;
  final Value<int?> declinedGrams;
  final Value<int?> declinedDay;
  final Value<int> rowid;
  const BodiesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.fromDay = const Value.absent(),
    this.sex = const Value.absent(),
    this.born = const Value.absent(),
    this.height = const Value.absent(),
    this.grams = const Value.absent(),
    this.life = const Value.absent(),
    this.aim = const Value.absent(),
    this.pace = const Value.absent(),
    this.declinedGrams = const Value.absent(),
    this.declinedDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BodiesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required int fromDay,
    required String sex,
    required int born,
    required int height,
    required int grams,
    required String life,
    this.aim = const Value.absent(),
    required String pace,
    this.declinedGrams = const Value.absent(),
    this.declinedDay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : fromDay = Value(fromDay),
       sex = Value(sex),
       born = Value(born),
       height = Value(height),
       grams = Value(grams),
       life = Value(life),
       pace = Value(pace);
  static Insertable<BodyRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? fromDay,
    Expression<String>? sex,
    Expression<int>? born,
    Expression<int>? height,
    Expression<int>? grams,
    Expression<String>? life,
    Expression<String>? aim,
    Expression<String>? pace,
    Expression<int>? declinedGrams,
    Expression<int>? declinedDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (fromDay != null) 'from_day': fromDay,
      if (sex != null) 'sex': sex,
      if (born != null) 'born': born,
      if (height != null) 'height': height,
      if (grams != null) 'grams': grams,
      if (life != null) 'life': life,
      if (aim != null) 'aim': aim,
      if (pace != null) 'pace': pace,
      if (declinedGrams != null) 'declined_grams': declinedGrams,
      if (declinedDay != null) 'declined_day': declinedDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BodiesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? fromDay,
    Value<String>? sex,
    Value<int>? born,
    Value<int>? height,
    Value<int>? grams,
    Value<String>? life,
    Value<String?>? aim,
    Value<String>? pace,
    Value<int?>? declinedGrams,
    Value<int?>? declinedDay,
    Value<int>? rowid,
  }) {
    return BodiesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      fromDay: fromDay ?? this.fromDay,
      sex: sex ?? this.sex,
      born: born ?? this.born,
      height: height ?? this.height,
      grams: grams ?? this.grams,
      life: life ?? this.life,
      aim: aim ?? this.aim,
      pace: pace ?? this.pace,
      declinedGrams: declinedGrams ?? this.declinedGrams,
      declinedDay: declinedDay ?? this.declinedDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (fromDay.present) {
      map['from_day'] = Variable<int>(fromDay.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (born.present) {
      map['born'] = Variable<int>(born.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (grams.present) {
      map['grams'] = Variable<int>(grams.value);
    }
    if (life.present) {
      map['life'] = Variable<String>(life.value);
    }
    if (aim.present) {
      map['aim'] = Variable<String>(aim.value);
    }
    if (pace.present) {
      map['pace'] = Variable<String>(pace.value);
    }
    if (declinedGrams.present) {
      map['declined_grams'] = Variable<int>(declinedGrams.value);
    }
    if (declinedDay.present) {
      map['declined_day'] = Variable<int>(declinedDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodiesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('fromDay: $fromDay, ')
          ..write('sex: $sex, ')
          ..write('born: $born, ')
          ..write('height: $height, ')
          ..write('grams: $grams, ')
          ..write('life: $life, ')
          ..write('aim: $aim, ')
          ..write('pace: $pace, ')
          ..write('declinedGrams: $declinedGrams, ')
          ..write('declinedDay: $declinedDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WaistsTable extends Waists with TableInfo<$WaistsTable, WaistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, day, width];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'waists';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaistRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaistRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
    );
  }

  @override
  $WaistsTable createAlias(String alias) {
    return $WaistsTable(attachedDatabase, alias);
  }
}

class WaistRow extends DataClass implements Insertable<WaistRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int day;
  final int width;
  const WaistRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.day,
    required this.width,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['day'] = Variable<int>(day);
    map['width'] = Variable<int>(width);
    return map;
  }

  WaistsCompanion toCompanion(bool nullToAbsent) {
    return WaistsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      day: Value(day),
      width: Value(width),
    );
  }

  factory WaistRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaistRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      day: serializer.fromJson<int>(json['day']),
      width: serializer.fromJson<int>(json['width']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'day': serializer.toJson<int>(day),
      'width': serializer.toJson<int>(width),
    };
  }

  WaistRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? day,
    int? width,
  }) => WaistRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    day: day ?? this.day,
    width: width ?? this.width,
  );
  WaistRow copyWithCompanion(WaistsCompanion data) {
    return WaistRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      day: data.day.present ? data.day.value : this.day,
      width: data.width.present ? data.width.value : this.width,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaistRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('width: $width')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, day, width);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaistRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.day == this.day &&
          other.width == this.width);
}

class WaistsCompanion extends UpdateCompanion<WaistRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> day;
  final Value<int> width;
  final Value<int> rowid;
  const WaistsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.width = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaistsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required int day,
    required int width,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       width = Value(width);
  static Insertable<WaistRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? day,
    Expression<int>? width,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (day != null) 'day': day,
      if (width != null) 'width': width,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaistsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? day,
    Value<int>? width,
    Value<int>? rowid,
  }) {
    return WaistsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      day: day ?? this.day,
      width: width ?? this.width,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaistsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('day: $day, ')
          ..write('width: $width, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $RoutinesTable routines = $RoutinesTable(this);
  late final $RoutineSpansTable routineSpans = $RoutineSpansTable(this);
  late final $RoutineItemsTable routineItems = $RoutineItemsTable(this);
  late final $ItemDaysTable itemDays = $ItemDaysTable(this);
  late final $TakeoversTable takeovers = $TakeoversTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $PlanDaysTable planDays = $PlanDaysTable(this);
  late final $ReflectionsTable reflections = $ReflectionsTable(this);
  late final $StrokesTable strokes = $StrokesTable(this);
  late final $MoneyEntriesTable moneyEntries = $MoneyEntriesTable(this);
  late final $MoneyRepeatsTable moneyRepeats = $MoneyRepeatsTable(this);
  late final $MoneyDuesTable moneyDues = $MoneyDuesTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $GoalMovesTable goalMoves = $GoalMovesTable(this);
  late final $GoalMonthsTable goalMonths = $GoalMonthsTable(this);
  late final $FoodPhotosTable foodPhotos = $FoodPhotosTable(this);
  late final $FoodEntriesTable foodEntries = $FoodEntriesTable(this);
  late final $OwnFoodsTable ownFoods = $OwnFoodsTable(this);
  late final $FoodMeasuresTable foodMeasures = $FoodMeasuresTable(this);
  late final $FoodTargetsTable foodTargets = $FoodTargetsTable(this);
  late final $WeightsTable weights = $WeightsTable(this);
  late final $BodiesTable bodies = $BodiesTable(this);
  late final $WaistsTable waists = $WaistsTable(this);
  late final Index activitiesDay = Index(
    'activities_day',
    'CREATE INDEX activities_day ON activities (day)',
  );
  late final Index itemDaysDay = Index(
    'item_days_day',
    'CREATE INDEX item_days_day ON item_days (day)',
  );
  late final Index tasksDay = Index(
    'tasks_day',
    'CREATE INDEX tasks_day ON tasks (day)',
  );
  late final Index reflectionsDay = Index(
    'reflections_day',
    'CREATE INDEX reflections_day ON reflections (day)',
  );
  late final Index strokesReflection = Index(
    'strokes_reflection',
    'CREATE INDEX strokes_reflection ON strokes (reflection_id)',
  );
  late final Index moneyEntriesDay = Index(
    'money_entries_day',
    'CREATE INDEX money_entries_day ON money_entries (day)',
  );
  late final Index foodEntriesDay = Index(
    'food_entries_day',
    'CREATE INDEX food_entries_day ON food_entries (day)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    activities,
    routines,
    routineSpans,
    routineItems,
    itemDays,
    takeovers,
    settings,
    tasks,
    planDays,
    reflections,
    strokes,
    moneyEntries,
    moneyRepeats,
    moneyDues,
    goals,
    goalMoves,
    goalMonths,
    foodPhotos,
    foodEntries,
    ownFoods,
    foodMeasures,
    foodTargets,
    weights,
    bodies,
    waists,
    activitiesDay,
    itemDaysDay,
    tasksDay,
    reflectionsDay,
    strokesReflection,
    moneyEntriesDay,
    foodEntriesDay,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('routine_spans', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('routine_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('takeovers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('takeovers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reflections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('strokes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'money_repeats',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('money_dues', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'goals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('goal_moves', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'goals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('goal_months', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'food_photos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('food_entries', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$ActivitiesTableCreateCompanionBuilder = ActivitiesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required String name,
  required String emoji,
  required int colour,
  required int start,
  required int length,
  Value<String> note,
  Value<int?> lead,
  Value<int> mark,
  Value<int?> actualStart,
  Value<int?> actualLength,
  required int day,
  Value<int> rowid,
});
typedef $$ActivitiesTableUpdateCompanionBuilder = ActivitiesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> name,
  Value<String> emoji,
  Value<int> colour,
  Value<int> start,
  Value<int> length,
  Value<String> note,
  Value<int?> lead,
  Value<int> mark,
  Value<int?> actualStart,
  Value<int?> actualLength,
  Value<int> day,
  Value<int> rowid,
});

class $$ActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lead => $composableBuilder(
    column: $table.lead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mark => $composableBuilder(
    column: $table.mark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualStart => $composableBuilder(
    column: $table.actualStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualLength => $composableBuilder(
    column: $table.actualLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lead => $composableBuilder(
    column: $table.lead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mark => $composableBuilder(
    column: $table.mark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualStart => $composableBuilder(
    column: $table.actualStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualLength => $composableBuilder(
    column: $table.actualLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<int> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<int> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get length =>
      $composableBuilder(column: $table.length, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get lead =>
      $composableBuilder(column: $table.lead, builder: (column) => column);

  GeneratedColumn<int> get mark =>
      $composableBuilder(column: $table.mark, builder: (column) => column);

  GeneratedColumn<int> get actualStart => $composableBuilder(
    column: $table.actualStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualLength => $composableBuilder(
    column: $table.actualLength,
    builder: (column) => column,
  );

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);
}

class $$ActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivitiesTable,
          ActivityRow,
          $$ActivitiesTableFilterComposer,
          $$ActivitiesTableOrderingComposer,
          $$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (
            ActivityRow,
            BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow>,
          ),
          ActivityRow,
          PrefetchHooks Function()
        > {
  $$ActivitiesTableTableManager(_$AppDatabase db, $ActivitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<int> colour = const Value.absent(),
                Value<int> start = const Value.absent(),
                Value<int> length = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int?> lead = const Value.absent(),
                Value<int> mark = const Value.absent(),
                Value<int?> actualStart = const Value.absent(),
                Value<int?> actualLength = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                emoji: emoji,
                colour: colour,
                start: start,
                length: length,
                note: note,
                lead: lead,
                mark: mark,
                actualStart: actualStart,
                actualLength: actualLength,
                day: day,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String name,
                required String emoji,
                required int colour,
                required int start,
                required int length,
                Value<String> note = const Value.absent(),
                Value<int?> lead = const Value.absent(),
                Value<int> mark = const Value.absent(),
                Value<int?> actualStart = const Value.absent(),
                Value<int?> actualLength = const Value.absent(),
                required int day,
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                emoji: emoji,
                colour: colour,
                start: start,
                length: length,
                note: note,
                lead: lead,
                mark: mark,
                actualStart: actualStart,
                actualLength: actualLength,
                day: day,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivitiesTable, ActivityRow>(table),
                  BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow>(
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

typedef $$ActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivitiesTable,
      ActivityRow,
      $$ActivitiesTableFilterComposer,
      $$ActivitiesTableOrderingComposer,
      $$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (
        ActivityRow,
        BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow>,
      ),
      ActivityRow,
      PrefetchHooks Function()
    >;
typedef $$RoutinesTableCreateCompanionBuilder = RoutinesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required String name,
  required String emoji,
  Value<int> rowid,
});
typedef $$RoutinesTableUpdateCompanionBuilder = RoutinesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> name,
  Value<String> emoji,
  Value<int> rowid,
});

final class $$RoutinesTableReferences
    extends BaseReferences<_$AppDatabase, $RoutinesTable, RoutineRow> {
  $$RoutinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RoutineSpansTable, List<SpanRow>>
  _routineSpansRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routineSpans,
    aliasName: 'routines__id__routine_spans__routine_id',
  );

  $$RoutineSpansTableProcessedTableManager get routineSpansRefs {
    final manager = $$RoutineSpansTableTableManager(
      $_db,
      $_db.routineSpans,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_routineSpansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RoutineItemsTable, List<ItemRow>>
  _routineItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routineItems,
    aliasName: 'routines__id__routine_items__routine_id',
  );

  $$RoutineItemsTableProcessedTableManager get routineItemsRefs {
    final manager = $$RoutineItemsTableTableManager(
      $_db,
      $_db.routineItems,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_routineItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RoutinesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> routineSpansRefs(
    Expression<bool> Function($$RoutineSpansTableFilterComposer f) f,
  ) {
    final $$RoutineSpansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineSpans,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineSpansTableFilterComposer(
            $db: $db,
            $table: $db.routineSpans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> routineItemsRefs(
    Expression<bool> Function($$RoutineItemsTableFilterComposer f) f,
  ) {
    final $$RoutineItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineItems,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineItemsTableFilterComposer(
            $db: $db,
            $table: $db.routineItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutinesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  Expression<T> routineSpansRefs<T extends Object>(
    Expression<T> Function($$RoutineSpansTableAnnotationComposer a) f,
  ) {
    final $$RoutineSpansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineSpans,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineSpansTableAnnotationComposer(
            $db: $db,
            $table: $db.routineSpans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> routineItemsRefs<T extends Object>(
    Expression<T> Function($$RoutineItemsTableAnnotationComposer a) f,
  ) {
    final $$RoutineItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineItems,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.routineItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutinesTable,
          RoutineRow,
          $$RoutinesTableFilterComposer,
          $$RoutinesTableOrderingComposer,
          $$RoutinesTableAnnotationComposer,
          $$RoutinesTableCreateCompanionBuilder,
          $$RoutinesTableUpdateCompanionBuilder,
          (RoutineRow, $$RoutinesTableReferences),
          RoutineRow,
          PrefetchHooks Function({bool routineSpansRefs, bool routineItemsRefs})
        > {
  $$RoutinesTableTableManager(_$AppDatabase db, $RoutinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                emoji: emoji,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String name,
                required String emoji,
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                emoji: emoji,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutinesTable, RoutineRow>(table),
                  $$RoutinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({routineSpansRefs = false, routineItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (routineSpansRefs) db.routineSpans,
                    if (routineItemsRefs) db.routineItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (routineSpansRefs)
                        await $_getPrefetchedDataByColumns<
                          RoutineRow,
                          $RoutinesTable,
                          SpanRow,
                          $RoutineSpansTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._routineSpansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).routineSpansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (routineItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          RoutineRow,
                          $RoutinesTable,
                          ItemRow,
                          $RoutineItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._routineItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).routineItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RoutinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutinesTable,
      RoutineRow,
      $$RoutinesTableFilterComposer,
      $$RoutinesTableOrderingComposer,
      $$RoutinesTableAnnotationComposer,
      $$RoutinesTableCreateCompanionBuilder,
      $$RoutinesTableUpdateCompanionBuilder,
      (RoutineRow, $$RoutinesTableReferences),
      RoutineRow,
      PrefetchHooks Function({bool routineSpansRefs, bool routineItemsRefs})
    >;
typedef $$RoutineSpansTableCreateCompanionBuilder =
    RoutineSpansCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      required String routineId,
      required int fromDay,
      Value<int?> untilDay,
      required int weekdays,
      Value<int> rowid,
    });
typedef $$RoutineSpansTableUpdateCompanionBuilder =
    RoutineSpansCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> routineId,
      Value<int> fromDay,
      Value<int?> untilDay,
      Value<int> weekdays,
      Value<int> rowid,
    });

final class $$RoutineSpansTableReferences
    extends BaseReferences<_$AppDatabase, $RoutineSpansTable, SpanRow> {
  $$RoutineSpansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('routine_spans__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoutineSpansTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineSpansTable> {
  $$RoutineSpansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get untilDay => $composableBuilder(
    column: $table.untilDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineSpansTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineSpansTable> {
  $$RoutineSpansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get untilDay => $composableBuilder(
    column: $table.untilDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineSpansTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineSpansTable> {
  $$RoutineSpansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get fromDay =>
      $composableBuilder(column: $table.fromDay, builder: (column) => column);

  GeneratedColumn<int> get untilDay =>
      $composableBuilder(column: $table.untilDay, builder: (column) => column);

  GeneratedColumn<int> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineSpansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineSpansTable,
          SpanRow,
          $$RoutineSpansTableFilterComposer,
          $$RoutineSpansTableOrderingComposer,
          $$RoutineSpansTableAnnotationComposer,
          $$RoutineSpansTableCreateCompanionBuilder,
          $$RoutineSpansTableUpdateCompanionBuilder,
          (SpanRow, $$RoutineSpansTableReferences),
          SpanRow,
          PrefetchHooks Function({bool routineId})
        > {
  $$RoutineSpansTableTableManager(_$AppDatabase db, $RoutineSpansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineSpansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineSpansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineSpansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<int> fromDay = const Value.absent(),
                Value<int?> untilDay = const Value.absent(),
                Value<int> weekdays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineSpansCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                routineId: routineId,
                fromDay: fromDay,
                untilDay: untilDay,
                weekdays: weekdays,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String routineId,
                required int fromDay,
                Value<int?> untilDay = const Value.absent(),
                required int weekdays,
                Value<int> rowid = const Value.absent(),
              }) => RoutineSpansCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                routineId: routineId,
                fromDay: fromDay,
                untilDay: untilDay,
                weekdays: weekdays,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineSpansTable, SpanRow>(table),
                  $$RoutineSpansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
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
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$RoutineSpansTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$RoutineSpansTableReferences
                            ._routineIdTable(db)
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

typedef $$RoutineSpansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineSpansTable,
      SpanRow,
      $$RoutineSpansTableFilterComposer,
      $$RoutineSpansTableOrderingComposer,
      $$RoutineSpansTableAnnotationComposer,
      $$RoutineSpansTableCreateCompanionBuilder,
      $$RoutineSpansTableUpdateCompanionBuilder,
      (SpanRow, $$RoutineSpansTableReferences),
      SpanRow,
      PrefetchHooks Function({bool routineId})
    >;
typedef $$RoutineItemsTableCreateCompanionBuilder =
    RoutineItemsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      required String name,
      required String emoji,
      required int colour,
      required int start,
      required int length,
      Value<String> note,
      Value<int?> lead,
      required String seriesId,
      required String routineId,
      Value<int?> fromDay,
      Value<int?> untilDay,
      Value<int> rowid,
    });
typedef $$RoutineItemsTableUpdateCompanionBuilder =
    RoutineItemsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> name,
      Value<String> emoji,
      Value<int> colour,
      Value<int> start,
      Value<int> length,
      Value<String> note,
      Value<int?> lead,
      Value<String> seriesId,
      Value<String> routineId,
      Value<int?> fromDay,
      Value<int?> untilDay,
      Value<int> rowid,
    });

final class $$RoutineItemsTableReferences
    extends BaseReferences<_$AppDatabase, $RoutineItemsTable, ItemRow> {
  $$RoutineItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('routine_items__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoutineItemsTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineItemsTable> {
  $$RoutineItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lead => $composableBuilder(
    column: $table.lead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get untilDay => $composableBuilder(
    column: $table.untilDay,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineItemsTable> {
  $$RoutineItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lead => $composableBuilder(
    column: $table.lead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get untilDay => $composableBuilder(
    column: $table.untilDay,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineItemsTable> {
  $$RoutineItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<int> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<int> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get length =>
      $composableBuilder(column: $table.length, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get lead =>
      $composableBuilder(column: $table.lead, builder: (column) => column);

  GeneratedColumn<String> get seriesId =>
      $composableBuilder(column: $table.seriesId, builder: (column) => column);

  GeneratedColumn<int> get fromDay =>
      $composableBuilder(column: $table.fromDay, builder: (column) => column);

  GeneratedColumn<int> get untilDay =>
      $composableBuilder(column: $table.untilDay, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineItemsTable,
          ItemRow,
          $$RoutineItemsTableFilterComposer,
          $$RoutineItemsTableOrderingComposer,
          $$RoutineItemsTableAnnotationComposer,
          $$RoutineItemsTableCreateCompanionBuilder,
          $$RoutineItemsTableUpdateCompanionBuilder,
          (ItemRow, $$RoutineItemsTableReferences),
          ItemRow,
          PrefetchHooks Function({bool routineId})
        > {
  $$RoutineItemsTableTableManager(_$AppDatabase db, $RoutineItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<int> colour = const Value.absent(),
                Value<int> start = const Value.absent(),
                Value<int> length = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int?> lead = const Value.absent(),
                Value<String> seriesId = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<int?> fromDay = const Value.absent(),
                Value<int?> untilDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineItemsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                emoji: emoji,
                colour: colour,
                start: start,
                length: length,
                note: note,
                lead: lead,
                seriesId: seriesId,
                routineId: routineId,
                fromDay: fromDay,
                untilDay: untilDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String name,
                required String emoji,
                required int colour,
                required int start,
                required int length,
                Value<String> note = const Value.absent(),
                Value<int?> lead = const Value.absent(),
                required String seriesId,
                required String routineId,
                Value<int?> fromDay = const Value.absent(),
                Value<int?> untilDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineItemsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                emoji: emoji,
                colour: colour,
                start: start,
                length: length,
                note: note,
                lead: lead,
                seriesId: seriesId,
                routineId: routineId,
                fromDay: fromDay,
                untilDay: untilDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineItemsTable, ItemRow>(table),
                  $$RoutineItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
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
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$RoutineItemsTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$RoutineItemsTableReferences
                            ._routineIdTable(db)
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

typedef $$RoutineItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineItemsTable,
      ItemRow,
      $$RoutineItemsTableFilterComposer,
      $$RoutineItemsTableOrderingComposer,
      $$RoutineItemsTableAnnotationComposer,
      $$RoutineItemsTableCreateCompanionBuilder,
      $$RoutineItemsTableUpdateCompanionBuilder,
      (ItemRow, $$RoutineItemsTableReferences),
      ItemRow,
      PrefetchHooks Function({bool routineId})
    >;
typedef $$ItemDaysTableCreateCompanionBuilder = ItemDaysCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> mark,
  Value<int?> actualStart,
  Value<int?> actualLength,
  required String seriesId,
  required int day,
  Value<bool> cancelled,
  Value<String?> name,
  Value<String?> emoji,
  Value<int?> colour,
  Value<int?> start,
  Value<int?> length,
  Value<String?> note,
  Value<int?> lead,
  Value<int> rowid,
});
typedef $$ItemDaysTableUpdateCompanionBuilder = ItemDaysCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> mark,
  Value<int?> actualStart,
  Value<int?> actualLength,
  Value<String> seriesId,
  Value<int> day,
  Value<bool> cancelled,
  Value<String?> name,
  Value<String?> emoji,
  Value<int?> colour,
  Value<int?> start,
  Value<int?> length,
  Value<String?> note,
  Value<int?> lead,
  Value<int> rowid,
});

class $$ItemDaysTableFilterComposer
    extends Composer<_$AppDatabase, $ItemDaysTable> {
  $$ItemDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mark => $composableBuilder(
    column: $table.mark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualStart => $composableBuilder(
    column: $table.actualStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualLength => $composableBuilder(
    column: $table.actualLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get cancelled => $composableBuilder(
    column: $table.cancelled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lead => $composableBuilder(
    column: $table.lead,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemDaysTable> {
  $$ItemDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mark => $composableBuilder(
    column: $table.mark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualStart => $composableBuilder(
    column: $table.actualStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualLength => $composableBuilder(
    column: $table.actualLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get cancelled => $composableBuilder(
    column: $table.cancelled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lead => $composableBuilder(
    column: $table.lead,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemDaysTable> {
  $$ItemDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get mark =>
      $composableBuilder(column: $table.mark, builder: (column) => column);

  GeneratedColumn<int> get actualStart => $composableBuilder(
    column: $table.actualStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualLength => $composableBuilder(
    column: $table.actualLength,
    builder: (column) => column,
  );

  GeneratedColumn<String> get seriesId =>
      $composableBuilder(column: $table.seriesId, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<bool> get cancelled =>
      $composableBuilder(column: $table.cancelled, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<int> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<int> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get length =>
      $composableBuilder(column: $table.length, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get lead =>
      $composableBuilder(column: $table.lead, builder: (column) => column);
}

class $$ItemDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemDaysTable,
          ItemDayRow,
          $$ItemDaysTableFilterComposer,
          $$ItemDaysTableOrderingComposer,
          $$ItemDaysTableAnnotationComposer,
          $$ItemDaysTableCreateCompanionBuilder,
          $$ItemDaysTableUpdateCompanionBuilder,
          (
            ItemDayRow,
            BaseReferences<_$AppDatabase, $ItemDaysTable, ItemDayRow>,
          ),
          ItemDayRow,
          PrefetchHooks Function()
        > {
  $$ItemDaysTableTableManager(_$AppDatabase db, $ItemDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> mark = const Value.absent(),
                Value<int?> actualStart = const Value.absent(),
                Value<int?> actualLength = const Value.absent(),
                Value<String> seriesId = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<bool> cancelled = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> emoji = const Value.absent(),
                Value<int?> colour = const Value.absent(),
                Value<int?> start = const Value.absent(),
                Value<int?> length = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> lead = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemDaysCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                mark: mark,
                actualStart: actualStart,
                actualLength: actualLength,
                seriesId: seriesId,
                day: day,
                cancelled: cancelled,
                name: name,
                emoji: emoji,
                colour: colour,
                start: start,
                length: length,
                note: note,
                lead: lead,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> mark = const Value.absent(),
                Value<int?> actualStart = const Value.absent(),
                Value<int?> actualLength = const Value.absent(),
                required String seriesId,
                required int day,
                Value<bool> cancelled = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> emoji = const Value.absent(),
                Value<int?> colour = const Value.absent(),
                Value<int?> start = const Value.absent(),
                Value<int?> length = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> lead = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemDaysCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                mark: mark,
                actualStart: actualStart,
                actualLength: actualLength,
                seriesId: seriesId,
                day: day,
                cancelled: cancelled,
                name: name,
                emoji: emoji,
                colour: colour,
                start: start,
                length: length,
                note: note,
                lead: lead,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemDaysTable, ItemDayRow>(table),
                  BaseReferences<_$AppDatabase, $ItemDaysTable, ItemDayRow>(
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

typedef $$ItemDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemDaysTable,
      ItemDayRow,
      $$ItemDaysTableFilterComposer,
      $$ItemDaysTableOrderingComposer,
      $$ItemDaysTableAnnotationComposer,
      $$ItemDaysTableCreateCompanionBuilder,
      $$ItemDaysTableUpdateCompanionBuilder,
      (ItemDayRow, BaseReferences<_$AppDatabase, $ItemDaysTable, ItemDayRow>),
      ItemDayRow,
      PrefetchHooks Function()
    >;
typedef $$TakeoversTableCreateCompanionBuilder = TakeoversCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required String winner,
  required String loser,
  Value<int> rowid,
});
typedef $$TakeoversTableUpdateCompanionBuilder = TakeoversCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> winner,
  Value<String> loser,
  Value<int> rowid,
});

final class $$TakeoversTableReferences
    extends BaseReferences<_$AppDatabase, $TakeoversTable, TakeoverRow> {
  $$TakeoversTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutinesTable _winnerTable(_$AppDatabase db) =>
      db.routines.createAlias('takeovers__winner__routines__id');

  $$RoutinesTableProcessedTableManager get winner {
    final $_column = $_itemColumn<String>('winner')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_winnerTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RoutinesTable _loserTable(_$AppDatabase db) =>
      db.routines.createAlias('takeovers__loser__routines__id');

  $$RoutinesTableProcessedTableManager get loser {
    final $_column = $_itemColumn<String>('loser')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loserTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TakeoversTableFilterComposer
    extends Composer<_$AppDatabase, $TakeoversTable> {
  $$TakeoversTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get winner {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.winner,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RoutinesTableFilterComposer get loser {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loser,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TakeoversTableOrderingComposer
    extends Composer<_$AppDatabase, $TakeoversTable> {
  $$TakeoversTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get winner {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.winner,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RoutinesTableOrderingComposer get loser {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loser,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TakeoversTableAnnotationComposer
    extends Composer<_$AppDatabase, $TakeoversTable> {
  $$TakeoversTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get winner {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.winner,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RoutinesTableAnnotationComposer get loser {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loser,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TakeoversTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TakeoversTable,
          TakeoverRow,
          $$TakeoversTableFilterComposer,
          $$TakeoversTableOrderingComposer,
          $$TakeoversTableAnnotationComposer,
          $$TakeoversTableCreateCompanionBuilder,
          $$TakeoversTableUpdateCompanionBuilder,
          (TakeoverRow, $$TakeoversTableReferences),
          TakeoverRow,
          PrefetchHooks Function({bool winner, bool loser})
        > {
  $$TakeoversTableTableManager(_$AppDatabase db, $TakeoversTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TakeoversTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TakeoversTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TakeoversTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> winner = const Value.absent(),
                Value<String> loser = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TakeoversCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                winner: winner,
                loser: loser,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String winner,
                required String loser,
                Value<int> rowid = const Value.absent(),
              }) => TakeoversCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                winner: winner,
                loser: loser,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TakeoversTable, TakeoverRow>(table),
                  $$TakeoversTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({winner = false, loser = false}) {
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
                    if (winner) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.winner,
                        referencedTable: $$TakeoversTableReferences
                            ._winnerTable(db),
                        referencedColumn: $$TakeoversTableReferences
                            ._winnerTable(db)
                            .id,
                      ) as T;
                    }
                    if (loser) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.loser,
                        referencedTable: $$TakeoversTableReferences._loserTable(
                          db,
                        ),
                        referencedColumn: $$TakeoversTableReferences
                            ._loserTable(db)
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

typedef $$TakeoversTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TakeoversTable,
      TakeoverRow,
      $$TakeoversTableFilterComposer,
      $$TakeoversTableOrderingComposer,
      $$TakeoversTableAnnotationComposer,
      $$TakeoversTableCreateCompanionBuilder,
      $$TakeoversTableUpdateCompanionBuilder,
      (TakeoverRow, $$TakeoversTableReferences),
      TakeoverRow,
      PrefetchHooks Function({bool winner, bool loser})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<DateTime> updatedAt,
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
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
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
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
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required int day,
  required int position,
  required String name,
  required String emoji,
  required int colour,
  required int optimistic,
  required int likely,
  required int pessimistic,
  Value<int?> at,
  Value<bool> done,
  Value<int?> doneAt,
  Value<int?> realLength,
  Value<int?> heldFrom,
  Value<int?> heldLength,
  Value<bool> left,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> day,
  Value<int> position,
  Value<String> name,
  Value<String> emoji,
  Value<int> colour,
  Value<int> optimistic,
  Value<int> likely,
  Value<int> pessimistic,
  Value<int?> at,
  Value<bool> done,
  Value<int?> doneAt,
  Value<int?> realLength,
  Value<int?> heldFrom,
  Value<int?> heldLength,
  Value<bool> left,
  Value<int> rowid,
});

class $$TasksTableFilterComposer extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get optimistic => $composableBuilder(
    column: $table.optimistic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get likely => $composableBuilder(
    column: $table.likely,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pessimistic => $composableBuilder(
    column: $table.pessimistic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get realLength => $composableBuilder(
    column: $table.realLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heldFrom => $composableBuilder(
    column: $table.heldFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heldLength => $composableBuilder(
    column: $table.heldLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get left => $composableBuilder(
    column: $table.left,
    builder: (column) => ColumnFilters(column),
  );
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
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get optimistic => $composableBuilder(
    column: $table.optimistic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get likely => $composableBuilder(
    column: $table.likely,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pessimistic => $composableBuilder(
    column: $table.pessimistic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get realLength => $composableBuilder(
    column: $table.realLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heldFrom => $composableBuilder(
    column: $table.heldFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heldLength => $composableBuilder(
    column: $table.heldLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get left => $composableBuilder(
    column: $table.left,
    builder: (column) => ColumnOrderings(column),
  );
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
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<int> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<int> get optimistic => $composableBuilder(
    column: $table.optimistic,
    builder: (column) => column,
  );

  GeneratedColumn<int> get likely =>
      $composableBuilder(column: $table.likely, builder: (column) => column);

  GeneratedColumn<int> get pessimistic => $composableBuilder(
    column: $table.pessimistic,
    builder: (column) => column,
  );

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<int> get doneAt =>
      $composableBuilder(column: $table.doneAt, builder: (column) => column);

  GeneratedColumn<int> get realLength => $composableBuilder(
    column: $table.realLength,
    builder: (column) => column,
  );

  GeneratedColumn<int> get heldFrom =>
      $composableBuilder(column: $table.heldFrom, builder: (column) => column);

  GeneratedColumn<int> get heldLength => $composableBuilder(
    column: $table.heldLength,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get left =>
      $composableBuilder(column: $table.left, builder: (column) => column);
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasksTable,
          TaskRow,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (TaskRow, BaseReferences<_$AppDatabase, $TasksTable, TaskRow>),
          TaskRow,
          PrefetchHooks Function()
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
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<int> colour = const Value.absent(),
                Value<int> optimistic = const Value.absent(),
                Value<int> likely = const Value.absent(),
                Value<int> pessimistic = const Value.absent(),
                Value<int?> at = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int?> doneAt = const Value.absent(),
                Value<int?> realLength = const Value.absent(),
                Value<int?> heldFrom = const Value.absent(),
                Value<int?> heldLength = const Value.absent(),
                Value<bool> left = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                position: position,
                name: name,
                emoji: emoji,
                colour: colour,
                optimistic: optimistic,
                likely: likely,
                pessimistic: pessimistic,
                at: at,
                done: done,
                doneAt: doneAt,
                realLength: realLength,
                heldFrom: heldFrom,
                heldLength: heldLength,
                left: left,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required int day,
                required int position,
                required String name,
                required String emoji,
                required int colour,
                required int optimistic,
                required int likely,
                required int pessimistic,
                Value<int?> at = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int?> doneAt = const Value.absent(),
                Value<int?> realLength = const Value.absent(),
                Value<int?> heldFrom = const Value.absent(),
                Value<int?> heldLength = const Value.absent(),
                Value<bool> left = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                position: position,
                name: name,
                emoji: emoji,
                colour: colour,
                optimistic: optimistic,
                likely: likely,
                pessimistic: pessimistic,
                at: at,
                done: done,
                doneAt: doneAt,
                realLength: realLength,
                heldFrom: heldFrom,
                heldLength: heldLength,
                left: left,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, TaskRow>(table),
                  BaseReferences<_$AppDatabase, $TasksTable, TaskRow>(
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

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasksTable,
      TaskRow,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (TaskRow, BaseReferences<_$AppDatabase, $TasksTable, TaskRow>),
      TaskRow,
      PrefetchHooks Function()
    >;
typedef $$PlanDaysTableCreateCompanionBuilder = PlanDaysCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required int day,
  required int start,
  Value<int> pause,
  Value<bool> around,
  Value<bool> fill,
  Value<int> rowid,
});
typedef $$PlanDaysTableUpdateCompanionBuilder = PlanDaysCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> day,
  Value<int> start,
  Value<int> pause,
  Value<bool> around,
  Value<bool> fill,
  Value<int> rowid,
});

class $$PlanDaysTableFilterComposer
    extends Composer<_$AppDatabase, $PlanDaysTable> {
  $$PlanDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pause => $composableBuilder(
    column: $table.pause,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get around => $composableBuilder(
    column: $table.around,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fill => $composableBuilder(
    column: $table.fill,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanDaysTable> {
  $$PlanDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pause => $composableBuilder(
    column: $table.pause,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get around => $composableBuilder(
    column: $table.around,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fill => $composableBuilder(
    column: $table.fill,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanDaysTable> {
  $$PlanDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get pause =>
      $composableBuilder(column: $table.pause, builder: (column) => column);

  GeneratedColumn<bool> get around =>
      $composableBuilder(column: $table.around, builder: (column) => column);

  GeneratedColumn<bool> get fill =>
      $composableBuilder(column: $table.fill, builder: (column) => column);
}

class $$PlanDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanDaysTable,
          PlanDayRow,
          $$PlanDaysTableFilterComposer,
          $$PlanDaysTableOrderingComposer,
          $$PlanDaysTableAnnotationComposer,
          $$PlanDaysTableCreateCompanionBuilder,
          $$PlanDaysTableUpdateCompanionBuilder,
          (
            PlanDayRow,
            BaseReferences<_$AppDatabase, $PlanDaysTable, PlanDayRow>,
          ),
          PlanDayRow,
          PrefetchHooks Function()
        > {
  $$PlanDaysTableTableManager(_$AppDatabase db, $PlanDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> start = const Value.absent(),
                Value<int> pause = const Value.absent(),
                Value<bool> around = const Value.absent(),
                Value<bool> fill = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanDaysCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                start: start,
                pause: pause,
                around: around,
                fill: fill,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required int day,
                required int start,
                Value<int> pause = const Value.absent(),
                Value<bool> around = const Value.absent(),
                Value<bool> fill = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanDaysCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                start: start,
                pause: pause,
                around: around,
                fill: fill,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanDaysTable, PlanDayRow>(table),
                  BaseReferences<_$AppDatabase, $PlanDaysTable, PlanDayRow>(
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

typedef $$PlanDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanDaysTable,
      PlanDayRow,
      $$PlanDaysTableFilterComposer,
      $$PlanDaysTableOrderingComposer,
      $$PlanDaysTableAnnotationComposer,
      $$PlanDaysTableCreateCompanionBuilder,
      $$PlanDaysTableUpdateCompanionBuilder,
      (PlanDayRow, BaseReferences<_$AppDatabase, $PlanDaysTable, PlanDayRow>),
      PlanDayRow,
      PrefetchHooks Function()
    >;
typedef $$ReflectionsTableCreateCompanionBuilder =
    ReflectionsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      required int day,
      required int start,
      required int finish,
      Value<String> body,
      Value<String?> mood,
      Value<String> reactions,
      required double paper,
      Value<int> rowid,
    });
typedef $$ReflectionsTableUpdateCompanionBuilder =
    ReflectionsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> day,
      Value<int> start,
      Value<int> finish,
      Value<String> body,
      Value<String?> mood,
      Value<String> reactions,
      Value<double> paper,
      Value<int> rowid,
    });

final class $$ReflectionsTableReferences
    extends BaseReferences<_$AppDatabase, $ReflectionsTable, ReflectionRow> {
  $$ReflectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StrokesTable, List<StrokeRow>> _strokesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.strokes,
    aliasName: 'reflections__id__strokes__reflection_id',
  );

  $$StrokesTableProcessedTableManager get strokesRefs {
    final manager = $$StrokesTableTableManager(
      $_db,
      $_db.strokes,
    ).filter((f) => f.reflectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_strokesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReflectionsTableFilterComposer
    extends Composer<_$AppDatabase, $ReflectionsTable> {
  $$ReflectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finish => $composableBuilder(
    column: $table.finish,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reactions => $composableBuilder(
    column: $table.reactions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get paper => $composableBuilder(
    column: $table.paper,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> strokesRefs(
    Expression<bool> Function($$StrokesTableFilterComposer f) f,
  ) {
    final $$StrokesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.strokes,
      getReferencedColumn: (t) => t.reflectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StrokesTableFilterComposer(
            $db: $db,
            $table: $db.strokes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReflectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReflectionsTable> {
  $$ReflectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finish => $composableBuilder(
    column: $table.finish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reactions => $composableBuilder(
    column: $table.reactions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get paper => $composableBuilder(
    column: $table.paper,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReflectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReflectionsTable> {
  $$ReflectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get finish =>
      $composableBuilder(column: $table.finish, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<String> get reactions =>
      $composableBuilder(column: $table.reactions, builder: (column) => column);

  GeneratedColumn<double> get paper =>
      $composableBuilder(column: $table.paper, builder: (column) => column);

  Expression<T> strokesRefs<T extends Object>(
    Expression<T> Function($$StrokesTableAnnotationComposer a) f,
  ) {
    final $$StrokesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.strokes,
      getReferencedColumn: (t) => t.reflectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StrokesTableAnnotationComposer(
            $db: $db,
            $table: $db.strokes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReflectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReflectionsTable,
          ReflectionRow,
          $$ReflectionsTableFilterComposer,
          $$ReflectionsTableOrderingComposer,
          $$ReflectionsTableAnnotationComposer,
          $$ReflectionsTableCreateCompanionBuilder,
          $$ReflectionsTableUpdateCompanionBuilder,
          (ReflectionRow, $$ReflectionsTableReferences),
          ReflectionRow,
          PrefetchHooks Function({bool strokesRefs})
        > {
  $$ReflectionsTableTableManager(_$AppDatabase db, $ReflectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReflectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReflectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReflectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> start = const Value.absent(),
                Value<int> finish = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> mood = const Value.absent(),
                Value<String> reactions = const Value.absent(),
                Value<double> paper = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReflectionsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                start: start,
                finish: finish,
                body: body,
                mood: mood,
                reactions: reactions,
                paper: paper,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required int day,
                required int start,
                required int finish,
                Value<String> body = const Value.absent(),
                Value<String?> mood = const Value.absent(),
                Value<String> reactions = const Value.absent(),
                required double paper,
                Value<int> rowid = const Value.absent(),
              }) => ReflectionsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                start: start,
                finish: finish,
                body: body,
                mood: mood,
                reactions: reactions,
                paper: paper,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReflectionsTable, ReflectionRow>(table),
                  $$ReflectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({strokesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (strokesRefs) db.strokes],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (strokesRefs)
                    await $_getPrefetchedDataByColumns<
                      ReflectionRow,
                      $ReflectionsTable,
                      StrokeRow,
                      $StrokesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ReflectionsTableReferences
                          ._strokesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ReflectionsTableReferences(
                            db,
                            table,
                            p0,
                          ).strokesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'reflection_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ReflectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReflectionsTable,
      ReflectionRow,
      $$ReflectionsTableFilterComposer,
      $$ReflectionsTableOrderingComposer,
      $$ReflectionsTableAnnotationComposer,
      $$ReflectionsTableCreateCompanionBuilder,
      $$ReflectionsTableUpdateCompanionBuilder,
      (ReflectionRow, $$ReflectionsTableReferences),
      ReflectionRow,
      PrefetchHooks Function({bool strokesRefs})
    >;
typedef $$StrokesTableCreateCompanionBuilder = StrokesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required String reflectionId,
  required int z,
  required int colour,
  required double width,
  required Uint8List points,
  Value<int> rowid,
});
typedef $$StrokesTableUpdateCompanionBuilder = StrokesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> reflectionId,
  Value<int> z,
  Value<int> colour,
  Value<double> width,
  Value<Uint8List> points,
  Value<int> rowid,
});

final class $$StrokesTableReferences
    extends BaseReferences<_$AppDatabase, $StrokesTable, StrokeRow> {
  $$StrokesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ReflectionsTable _reflectionIdTable(_$AppDatabase db) =>
      db.reflections.createAlias('strokes__reflection_id__reflections__id');

  $$ReflectionsTableProcessedTableManager get reflectionId {
    final $_column = $_itemColumn<String>('reflection_id')!;

    final manager = $$ReflectionsTableTableManager(
      $_db,
      $_db.reflections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reflectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StrokesTableFilterComposer
    extends Composer<_$AppDatabase, $StrokesTable> {
  $$StrokesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get z => $composableBuilder(
    column: $table.z,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  $$ReflectionsTableFilterComposer get reflectionId {
    final $$ReflectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reflectionId,
      referencedTable: $db.reflections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReflectionsTableFilterComposer(
            $db: $db,
            $table: $db.reflections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StrokesTableOrderingComposer
    extends Composer<_$AppDatabase, $StrokesTable> {
  $$StrokesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get z => $composableBuilder(
    column: $table.z,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReflectionsTableOrderingComposer get reflectionId {
    final $$ReflectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reflectionId,
      referencedTable: $db.reflections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReflectionsTableOrderingComposer(
            $db: $db,
            $table: $db.reflections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StrokesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StrokesTable> {
  $$StrokesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get z =>
      $composableBuilder(column: $table.z, builder: (column) => column);

  GeneratedColumn<int> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<double> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<Uint8List> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  $$ReflectionsTableAnnotationComposer get reflectionId {
    final $$ReflectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reflectionId,
      referencedTable: $db.reflections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReflectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.reflections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StrokesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StrokesTable,
          StrokeRow,
          $$StrokesTableFilterComposer,
          $$StrokesTableOrderingComposer,
          $$StrokesTableAnnotationComposer,
          $$StrokesTableCreateCompanionBuilder,
          $$StrokesTableUpdateCompanionBuilder,
          (StrokeRow, $$StrokesTableReferences),
          StrokeRow,
          PrefetchHooks Function({bool reflectionId})
        > {
  $$StrokesTableTableManager(_$AppDatabase db, $StrokesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StrokesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StrokesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StrokesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> reflectionId = const Value.absent(),
                Value<int> z = const Value.absent(),
                Value<int> colour = const Value.absent(),
                Value<double> width = const Value.absent(),
                Value<Uint8List> points = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StrokesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                reflectionId: reflectionId,
                z: z,
                colour: colour,
                width: width,
                points: points,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String reflectionId,
                required int z,
                required int colour,
                required double width,
                required Uint8List points,
                Value<int> rowid = const Value.absent(),
              }) => StrokesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                reflectionId: reflectionId,
                z: z,
                colour: colour,
                width: width,
                points: points,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StrokesTable, StrokeRow>(table),
                  $$StrokesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reflectionId = false}) {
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
                    if (reflectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.reflectionId,
                        referencedTable: $$StrokesTableReferences
                            ._reflectionIdTable(db),
                        referencedColumn: $$StrokesTableReferences
                            ._reflectionIdTable(db)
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

typedef $$StrokesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StrokesTable,
      StrokeRow,
      $$StrokesTableFilterComposer,
      $$StrokesTableOrderingComposer,
      $$StrokesTableAnnotationComposer,
      $$StrokesTableCreateCompanionBuilder,
      $$StrokesTableUpdateCompanionBuilder,
      (StrokeRow, $$StrokesTableReferences),
      StrokeRow,
      PrefetchHooks Function({bool reflectionId})
    >;
typedef $$MoneyEntriesTableCreateCompanionBuilder =
    MoneyEntriesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      required int day,
      Value<int?> minute,
      required String kind,
      required String side,
      required int amount,
      required String category,
      required String title,
      Value<String?> repeat,
      Value<String?> goal,
      Value<int> rowid,
    });
typedef $$MoneyEntriesTableUpdateCompanionBuilder =
    MoneyEntriesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> day,
      Value<int?> minute,
      Value<String> kind,
      Value<String> side,
      Value<int> amount,
      Value<String> category,
      Value<String> title,
      Value<String?> repeat,
      Value<String?> goal,
      Value<int> rowid,
    });

class $$MoneyEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MoneyEntriesTable> {
  $$MoneyEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MoneyEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MoneyEntriesTable> {
  $$MoneyEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MoneyEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoneyEntriesTable> {
  $$MoneyEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get side =>
      $composableBuilder(column: $table.side, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get repeat =>
      $composableBuilder(column: $table.repeat, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);
}

class $$MoneyEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoneyEntriesTable,
          MoneyRow,
          $$MoneyEntriesTableFilterComposer,
          $$MoneyEntriesTableOrderingComposer,
          $$MoneyEntriesTableAnnotationComposer,
          $$MoneyEntriesTableCreateCompanionBuilder,
          $$MoneyEntriesTableUpdateCompanionBuilder,
          (
            MoneyRow,
            BaseReferences<_$AppDatabase, $MoneyEntriesTable, MoneyRow>,
          ),
          MoneyRow,
          PrefetchHooks Function()
        > {
  $$MoneyEntriesTableTableManager(_$AppDatabase db, $MoneyEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoneyEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoneyEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoneyEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int?> minute = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> side = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> repeat = const Value.absent(),
                Value<String?> goal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyEntriesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                minute: minute,
                kind: kind,
                side: side,
                amount: amount,
                category: category,
                title: title,
                repeat: repeat,
                goal: goal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required int day,
                Value<int?> minute = const Value.absent(),
                required String kind,
                required String side,
                required int amount,
                required String category,
                required String title,
                Value<String?> repeat = const Value.absent(),
                Value<String?> goal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyEntriesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                minute: minute,
                kind: kind,
                side: side,
                amount: amount,
                category: category,
                title: title,
                repeat: repeat,
                goal: goal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MoneyEntriesTable, MoneyRow>(table),
                  BaseReferences<_$AppDatabase, $MoneyEntriesTable, MoneyRow>(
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

typedef $$MoneyEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoneyEntriesTable,
      MoneyRow,
      $$MoneyEntriesTableFilterComposer,
      $$MoneyEntriesTableOrderingComposer,
      $$MoneyEntriesTableAnnotationComposer,
      $$MoneyEntriesTableCreateCompanionBuilder,
      $$MoneyEntriesTableUpdateCompanionBuilder,
      (MoneyRow, BaseReferences<_$AppDatabase, $MoneyEntriesTable, MoneyRow>),
      MoneyRow,
      PrefetchHooks Function()
    >;
typedef $$MoneyRepeatsTableCreateCompanionBuilder =
    MoneyRepeatsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      required String title,
      required String category,
      required String kind,
      required String side,
      required int amount,
      required int dayOfMonth,
      required int every,
      required int month,
      required int since,
      Value<int?> until,
      required bool varies,
      Value<int?> last,
      Value<int> rowid,
    });
typedef $$MoneyRepeatsTableUpdateCompanionBuilder =
    MoneyRepeatsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> title,
      Value<String> category,
      Value<String> kind,
      Value<String> side,
      Value<int> amount,
      Value<int> dayOfMonth,
      Value<int> every,
      Value<int> month,
      Value<int> since,
      Value<int?> until,
      Value<bool> varies,
      Value<int?> last,
      Value<int> rowid,
    });

final class $$MoneyRepeatsTableReferences
    extends BaseReferences<_$AppDatabase, $MoneyRepeatsTable, MoneyRepeatRow> {
  $$MoneyRepeatsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MoneyDuesTable, List<MoneyDueRow>>
  _moneyDuesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.moneyDues,
    aliasName: 'money_repeats__id__money_dues__repeat_id',
  );

  $$MoneyDuesTableProcessedTableManager get moneyDuesRefs {
    final manager = $$MoneyDuesTableTableManager(
      $_db,
      $_db.moneyDues,
    ).filter((f) => f.repeatId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_moneyDuesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MoneyRepeatsTableFilterComposer
    extends Composer<_$AppDatabase, $MoneyRepeatsTable> {
  $$MoneyRepeatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get every => $composableBuilder(
    column: $table.every,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get until => $composableBuilder(
    column: $table.until,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get varies => $composableBuilder(
    column: $table.varies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get last => $composableBuilder(
    column: $table.last,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> moneyDuesRefs(
    Expression<bool> Function($$MoneyDuesTableFilterComposer f) f,
  ) {
    final $$MoneyDuesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyDues,
      getReferencedColumn: (t) => t.repeatId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyDuesTableFilterComposer(
            $db: $db,
            $table: $db.moneyDues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MoneyRepeatsTableOrderingComposer
    extends Composer<_$AppDatabase, $MoneyRepeatsTable> {
  $$MoneyRepeatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get every => $composableBuilder(
    column: $table.every,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get until => $composableBuilder(
    column: $table.until,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get varies => $composableBuilder(
    column: $table.varies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get last => $composableBuilder(
    column: $table.last,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MoneyRepeatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoneyRepeatsTable> {
  $$MoneyRepeatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get side =>
      $composableBuilder(column: $table.side, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get every =>
      $composableBuilder(column: $table.every, builder: (column) => column);

  GeneratedColumn<int> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<int> get since =>
      $composableBuilder(column: $table.since, builder: (column) => column);

  GeneratedColumn<int> get until =>
      $composableBuilder(column: $table.until, builder: (column) => column);

  GeneratedColumn<bool> get varies =>
      $composableBuilder(column: $table.varies, builder: (column) => column);

  GeneratedColumn<int> get last =>
      $composableBuilder(column: $table.last, builder: (column) => column);

  Expression<T> moneyDuesRefs<T extends Object>(
    Expression<T> Function($$MoneyDuesTableAnnotationComposer a) f,
  ) {
    final $$MoneyDuesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyDues,
      getReferencedColumn: (t) => t.repeatId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyDuesTableAnnotationComposer(
            $db: $db,
            $table: $db.moneyDues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MoneyRepeatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoneyRepeatsTable,
          MoneyRepeatRow,
          $$MoneyRepeatsTableFilterComposer,
          $$MoneyRepeatsTableOrderingComposer,
          $$MoneyRepeatsTableAnnotationComposer,
          $$MoneyRepeatsTableCreateCompanionBuilder,
          $$MoneyRepeatsTableUpdateCompanionBuilder,
          (MoneyRepeatRow, $$MoneyRepeatsTableReferences),
          MoneyRepeatRow,
          PrefetchHooks Function({bool moneyDuesRefs})
        > {
  $$MoneyRepeatsTableTableManager(_$AppDatabase db, $MoneyRepeatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoneyRepeatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoneyRepeatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoneyRepeatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> side = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> dayOfMonth = const Value.absent(),
                Value<int> every = const Value.absent(),
                Value<int> month = const Value.absent(),
                Value<int> since = const Value.absent(),
                Value<int?> until = const Value.absent(),
                Value<bool> varies = const Value.absent(),
                Value<int?> last = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyRepeatsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                title: title,
                category: category,
                kind: kind,
                side: side,
                amount: amount,
                dayOfMonth: dayOfMonth,
                every: every,
                month: month,
                since: since,
                until: until,
                varies: varies,
                last: last,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String title,
                required String category,
                required String kind,
                required String side,
                required int amount,
                required int dayOfMonth,
                required int every,
                required int month,
                required int since,
                Value<int?> until = const Value.absent(),
                required bool varies,
                Value<int?> last = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyRepeatsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                title: title,
                category: category,
                kind: kind,
                side: side,
                amount: amount,
                dayOfMonth: dayOfMonth,
                every: every,
                month: month,
                since: since,
                until: until,
                varies: varies,
                last: last,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MoneyRepeatsTable, MoneyRepeatRow>(table),
                  $$MoneyRepeatsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({moneyDuesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (moneyDuesRefs) db.moneyDues],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (moneyDuesRefs)
                    await $_getPrefetchedDataByColumns<
                      MoneyRepeatRow,
                      $MoneyRepeatsTable,
                      MoneyDueRow,
                      $MoneyDuesTable
                    >(
                      currentTable: table,
                      referencedTable: $$MoneyRepeatsTableReferences
                          ._moneyDuesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MoneyRepeatsTableReferences(
                            db,
                            table,
                            p0,
                          ).moneyDuesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'repeat_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MoneyRepeatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoneyRepeatsTable,
      MoneyRepeatRow,
      $$MoneyRepeatsTableFilterComposer,
      $$MoneyRepeatsTableOrderingComposer,
      $$MoneyRepeatsTableAnnotationComposer,
      $$MoneyRepeatsTableCreateCompanionBuilder,
      $$MoneyRepeatsTableUpdateCompanionBuilder,
      (MoneyRepeatRow, $$MoneyRepeatsTableReferences),
      MoneyRepeatRow,
      PrefetchHooks Function({bool moneyDuesRefs})
    >;
typedef $$MoneyDuesTableCreateCompanionBuilder = MoneyDuesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required String repeatId,
  required int period,
  Value<int> rowid,
});
typedef $$MoneyDuesTableUpdateCompanionBuilder = MoneyDuesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> repeatId,
  Value<int> period,
  Value<int> rowid,
});

final class $$MoneyDuesTableReferences
    extends BaseReferences<_$AppDatabase, $MoneyDuesTable, MoneyDueRow> {
  $$MoneyDuesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MoneyRepeatsTable _repeatIdTable(_$AppDatabase db) =>
      db.moneyRepeats.createAlias('money_dues__repeat_id__money_repeats__id');

  $$MoneyRepeatsTableProcessedTableManager get repeatId {
    final $_column = $_itemColumn<String>('repeat_id')!;

    final manager = $$MoneyRepeatsTableTableManager(
      $_db,
      $_db.moneyRepeats,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_repeatIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MoneyDuesTableFilterComposer
    extends Composer<_$AppDatabase, $MoneyDuesTable> {
  $$MoneyDuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnFilters(column),
  );

  $$MoneyRepeatsTableFilterComposer get repeatId {
    final $$MoneyRepeatsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repeatId,
      referencedTable: $db.moneyRepeats,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyRepeatsTableFilterComposer(
            $db: $db,
            $table: $db.moneyRepeats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MoneyDuesTableOrderingComposer
    extends Composer<_$AppDatabase, $MoneyDuesTable> {
  $$MoneyDuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  $$MoneyRepeatsTableOrderingComposer get repeatId {
    final $$MoneyRepeatsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repeatId,
      referencedTable: $db.moneyRepeats,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyRepeatsTableOrderingComposer(
            $db: $db,
            $table: $db.moneyRepeats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MoneyDuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoneyDuesTable> {
  $$MoneyDuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  $$MoneyRepeatsTableAnnotationComposer get repeatId {
    final $$MoneyRepeatsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repeatId,
      referencedTable: $db.moneyRepeats,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyRepeatsTableAnnotationComposer(
            $db: $db,
            $table: $db.moneyRepeats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MoneyDuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoneyDuesTable,
          MoneyDueRow,
          $$MoneyDuesTableFilterComposer,
          $$MoneyDuesTableOrderingComposer,
          $$MoneyDuesTableAnnotationComposer,
          $$MoneyDuesTableCreateCompanionBuilder,
          $$MoneyDuesTableUpdateCompanionBuilder,
          (MoneyDueRow, $$MoneyDuesTableReferences),
          MoneyDueRow,
          PrefetchHooks Function({bool repeatId})
        > {
  $$MoneyDuesTableTableManager(_$AppDatabase db, $MoneyDuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoneyDuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoneyDuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoneyDuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> repeatId = const Value.absent(),
                Value<int> period = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyDuesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                repeatId: repeatId,
                period: period,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String repeatId,
                required int period,
                Value<int> rowid = const Value.absent(),
              }) => MoneyDuesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                repeatId: repeatId,
                period: period,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MoneyDuesTable, MoneyDueRow>(table),
                  $$MoneyDuesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({repeatId = false}) {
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
                    if (repeatId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.repeatId,
                        referencedTable: $$MoneyDuesTableReferences
                            ._repeatIdTable(db),
                        referencedColumn: $$MoneyDuesTableReferences
                            ._repeatIdTable(db)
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

typedef $$MoneyDuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoneyDuesTable,
      MoneyDueRow,
      $$MoneyDuesTableFilterComposer,
      $$MoneyDuesTableOrderingComposer,
      $$MoneyDuesTableAnnotationComposer,
      $$MoneyDuesTableCreateCompanionBuilder,
      $$MoneyDuesTableUpdateCompanionBuilder,
      (MoneyDueRow, $$MoneyDuesTableReferences),
      MoneyDueRow,
      PrefetchHooks Function({bool repeatId})
    >;
typedef $$GoalsTableCreateCompanionBuilder = GoalsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required int position,
  required String name,
  required String emoji,
  required int colour,
  required String kind,
  required int fromDay,
  required int start,
  required int whole,
  required int rate,
  required int monthly,
  required int extra,
  Value<int?> wished,
  required bool elsewhere,
  Value<int?> dueDay,
  Value<String?> repeat,
  Value<String?> payBy,
  Value<int?> potRate,
  Value<int?> later,
  Value<int?> closed,
  Value<int> rowid,
});
typedef $$GoalsTableUpdateCompanionBuilder = GoalsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> position,
  Value<String> name,
  Value<String> emoji,
  Value<int> colour,
  Value<String> kind,
  Value<int> fromDay,
  Value<int> start,
  Value<int> whole,
  Value<int> rate,
  Value<int> monthly,
  Value<int> extra,
  Value<int?> wished,
  Value<bool> elsewhere,
  Value<int?> dueDay,
  Value<String?> repeat,
  Value<String?> payBy,
  Value<int?> potRate,
  Value<int?> later,
  Value<int?> closed,
  Value<int> rowid,
});

final class $$GoalsTableReferences
    extends BaseReferences<_$AppDatabase, $GoalsTable, GoalRow> {
  $$GoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GoalMovesTable, List<GoalMoveRow>>
  _goalMovesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.goalMoves,
    aliasName: 'goals__id__goal_moves__goal_id',
  );

  $$GoalMovesTableProcessedTableManager get goalMovesRefs {
    final manager = $$GoalMovesTableTableManager(
      $_db,
      $_db.goalMoves,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_goalMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GoalMonthsTable, List<GoalMonthRow>>
  _goalMonthsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.goalMonths,
    aliasName: 'goals__id__goal_months__goal_id',
  );

  $$GoalMonthsTableProcessedTableManager get goalMonthsRefs {
    final manager = $$GoalMonthsTableTableManager(
      $_db,
      $_db.goalMonths,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_goalMonthsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GoalsTableFilterComposer extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get whole => $composableBuilder(
    column: $table.whole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthly => $composableBuilder(
    column: $table.monthly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get extra => $composableBuilder(
    column: $table.extra,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wished => $composableBuilder(
    column: $table.wished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get elsewhere => $composableBuilder(
    column: $table.elsewhere,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payBy => $composableBuilder(
    column: $table.payBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get potRate => $composableBuilder(
    column: $table.potRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get later => $composableBuilder(
    column: $table.later,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get closed => $composableBuilder(
    column: $table.closed,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> goalMovesRefs(
    Expression<bool> Function($$GoalMovesTableFilterComposer f) f,
  ) {
    final $$GoalMovesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalMoves,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalMovesTableFilterComposer(
            $db: $db,
            $table: $db.goalMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> goalMonthsRefs(
    Expression<bool> Function($$GoalMonthsTableFilterComposer f) f,
  ) {
    final $$GoalMonthsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalMonths,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalMonthsTableFilterComposer(
            $db: $db,
            $table: $db.goalMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get whole => $composableBuilder(
    column: $table.whole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthly => $composableBuilder(
    column: $table.monthly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get extra => $composableBuilder(
    column: $table.extra,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wished => $composableBuilder(
    column: $table.wished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get elsewhere => $composableBuilder(
    column: $table.elsewhere,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payBy => $composableBuilder(
    column: $table.payBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get potRate => $composableBuilder(
    column: $table.potRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get later => $composableBuilder(
    column: $table.later,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closed => $composableBuilder(
    column: $table.closed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<int> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get fromDay =>
      $composableBuilder(column: $table.fromDay, builder: (column) => column);

  GeneratedColumn<int> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get whole =>
      $composableBuilder(column: $table.whole, builder: (column) => column);

  GeneratedColumn<int> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumn<int> get monthly =>
      $composableBuilder(column: $table.monthly, builder: (column) => column);

  GeneratedColumn<int> get extra =>
      $composableBuilder(column: $table.extra, builder: (column) => column);

  GeneratedColumn<int> get wished =>
      $composableBuilder(column: $table.wished, builder: (column) => column);

  GeneratedColumn<bool> get elsewhere =>
      $composableBuilder(column: $table.elsewhere, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<String> get repeat =>
      $composableBuilder(column: $table.repeat, builder: (column) => column);

  GeneratedColumn<String> get payBy =>
      $composableBuilder(column: $table.payBy, builder: (column) => column);

  GeneratedColumn<int> get potRate =>
      $composableBuilder(column: $table.potRate, builder: (column) => column);

  GeneratedColumn<int> get later =>
      $composableBuilder(column: $table.later, builder: (column) => column);

  GeneratedColumn<int> get closed =>
      $composableBuilder(column: $table.closed, builder: (column) => column);

  Expression<T> goalMovesRefs<T extends Object>(
    Expression<T> Function($$GoalMovesTableAnnotationComposer a) f,
  ) {
    final $$GoalMovesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalMoves,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalMovesTableAnnotationComposer(
            $db: $db,
            $table: $db.goalMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> goalMonthsRefs<T extends Object>(
    Expression<T> Function($$GoalMonthsTableAnnotationComposer a) f,
  ) {
    final $$GoalMonthsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalMonths,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalMonthsTableAnnotationComposer(
            $db: $db,
            $table: $db.goalMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalsTable,
          GoalRow,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (GoalRow, $$GoalsTableReferences),
          GoalRow,
          PrefetchHooks Function({bool goalMovesRefs, bool goalMonthsRefs})
        > {
  $$GoalsTableTableManager(_$AppDatabase db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<int> colour = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> fromDay = const Value.absent(),
                Value<int> start = const Value.absent(),
                Value<int> whole = const Value.absent(),
                Value<int> rate = const Value.absent(),
                Value<int> monthly = const Value.absent(),
                Value<int> extra = const Value.absent(),
                Value<int?> wished = const Value.absent(),
                Value<bool> elsewhere = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<String?> repeat = const Value.absent(),
                Value<String?> payBy = const Value.absent(),
                Value<int?> potRate = const Value.absent(),
                Value<int?> later = const Value.absent(),
                Value<int?> closed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                position: position,
                name: name,
                emoji: emoji,
                colour: colour,
                kind: kind,
                fromDay: fromDay,
                start: start,
                whole: whole,
                rate: rate,
                monthly: monthly,
                extra: extra,
                wished: wished,
                elsewhere: elsewhere,
                dueDay: dueDay,
                repeat: repeat,
                payBy: payBy,
                potRate: potRate,
                later: later,
                closed: closed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required int position,
                required String name,
                required String emoji,
                required int colour,
                required String kind,
                required int fromDay,
                required int start,
                required int whole,
                required int rate,
                required int monthly,
                required int extra,
                Value<int?> wished = const Value.absent(),
                required bool elsewhere,
                Value<int?> dueDay = const Value.absent(),
                Value<String?> repeat = const Value.absent(),
                Value<String?> payBy = const Value.absent(),
                Value<int?> potRate = const Value.absent(),
                Value<int?> later = const Value.absent(),
                Value<int?> closed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                position: position,
                name: name,
                emoji: emoji,
                colour: colour,
                kind: kind,
                fromDay: fromDay,
                start: start,
                whole: whole,
                rate: rate,
                monthly: monthly,
                extra: extra,
                wished: wished,
                elsewhere: elsewhere,
                dueDay: dueDay,
                repeat: repeat,
                payBy: payBy,
                potRate: potRate,
                later: later,
                closed: closed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalsTable, GoalRow>(table),
                  $$GoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({goalMovesRefs = false, goalMonthsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (goalMovesRefs) db.goalMoves,
                    if (goalMonthsRefs) db.goalMonths,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (goalMovesRefs)
                        await $_getPrefetchedDataByColumns<
                          GoalRow,
                          $GoalsTable,
                          GoalMoveRow,
                          $GoalMovesTable
                        >(
                          currentTable: table,
                          referencedTable: $$GoalsTableReferences
                              ._goalMovesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GoalsTableReferences(
                                db,
                                table,
                                p0,
                              ).goalMovesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'goal_id',
                          typedResults: items,
                        ),
                      if (goalMonthsRefs)
                        await $_getPrefetchedDataByColumns<
                          GoalRow,
                          $GoalsTable,
                          GoalMonthRow,
                          $GoalMonthsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GoalsTableReferences
                              ._goalMonthsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GoalsTableReferences(
                                db,
                                table,
                                p0,
                              ).goalMonthsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'goal_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalsTable,
      GoalRow,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (GoalRow, $$GoalsTableReferences),
      GoalRow,
      PrefetchHooks Function({bool goalMovesRefs, bool goalMonthsRefs})
    >;
typedef $$GoalMovesTableCreateCompanionBuilder = GoalMovesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required String goalId,
  required int day,
  required int amount,
  Value<int> rowid,
});
typedef $$GoalMovesTableUpdateCompanionBuilder = GoalMovesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> goalId,
  Value<int> day,
  Value<int> amount,
  Value<int> rowid,
});

final class $$GoalMovesTableReferences
    extends BaseReferences<_$AppDatabase, $GoalMovesTable, GoalMoveRow> {
  $$GoalMovesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GoalsTable _goalIdTable(_$AppDatabase db) =>
      db.goals.createAlias('goal_moves__goal_id__goals__id');

  $$GoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<String>('goal_id')!;

    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GoalMovesTableFilterComposer
    extends Composer<_$AppDatabase, $GoalMovesTable> {
  $$GoalMovesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMovesTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalMovesTable> {
  $$GoalMovesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableOrderingComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMovesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalMovesTable> {
  $$GoalMovesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMovesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalMovesTable,
          GoalMoveRow,
          $$GoalMovesTableFilterComposer,
          $$GoalMovesTableOrderingComposer,
          $$GoalMovesTableAnnotationComposer,
          $$GoalMovesTableCreateCompanionBuilder,
          $$GoalMovesTableUpdateCompanionBuilder,
          (GoalMoveRow, $$GoalMovesTableReferences),
          GoalMoveRow,
          PrefetchHooks Function({bool goalId})
        > {
  $$GoalMovesTableTableManager(_$AppDatabase db, $GoalMovesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalMovesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalMovesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalMovesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> goalId = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalMovesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                goalId: goalId,
                day: day,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String goalId,
                required int day,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => GoalMovesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                goalId: goalId,
                day: day,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalMovesTable, GoalMoveRow>(table),
                  $$GoalMovesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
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
                    if (goalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.goalId,
                        referencedTable: $$GoalMovesTableReferences
                            ._goalIdTable(db),
                        referencedColumn: $$GoalMovesTableReferences
                            ._goalIdTable(db)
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

typedef $$GoalMovesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalMovesTable,
      GoalMoveRow,
      $$GoalMovesTableFilterComposer,
      $$GoalMovesTableOrderingComposer,
      $$GoalMovesTableAnnotationComposer,
      $$GoalMovesTableCreateCompanionBuilder,
      $$GoalMovesTableUpdateCompanionBuilder,
      (GoalMoveRow, $$GoalMovesTableReferences),
      GoalMoveRow,
      PrefetchHooks Function({bool goalId})
    >;
typedef $$GoalMonthsTableCreateCompanionBuilder = GoalMonthsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required String goalId,
  required int period,
  required int free,
  Value<int> rowid,
});
typedef $$GoalMonthsTableUpdateCompanionBuilder = GoalMonthsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> goalId,
  Value<int> period,
  Value<int> free,
  Value<int> rowid,
});

final class $$GoalMonthsTableReferences
    extends BaseReferences<_$AppDatabase, $GoalMonthsTable, GoalMonthRow> {
  $$GoalMonthsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GoalsTable _goalIdTable(_$AppDatabase db) =>
      db.goals.createAlias('goal_months__goal_id__goals__id');

  $$GoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<String>('goal_id')!;

    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GoalMonthsTableFilterComposer
    extends Composer<_$AppDatabase, $GoalMonthsTable> {
  $$GoalMonthsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get free => $composableBuilder(
    column: $table.free,
    builder: (column) => ColumnFilters(column),
  );

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMonthsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalMonthsTable> {
  $$GoalMonthsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get free => $composableBuilder(
    column: $table.free,
    builder: (column) => ColumnOrderings(column),
  );

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableOrderingComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMonthsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalMonthsTable> {
  $$GoalMonthsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<int> get free =>
      $composableBuilder(column: $table.free, builder: (column) => column);

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMonthsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalMonthsTable,
          GoalMonthRow,
          $$GoalMonthsTableFilterComposer,
          $$GoalMonthsTableOrderingComposer,
          $$GoalMonthsTableAnnotationComposer,
          $$GoalMonthsTableCreateCompanionBuilder,
          $$GoalMonthsTableUpdateCompanionBuilder,
          (GoalMonthRow, $$GoalMonthsTableReferences),
          GoalMonthRow,
          PrefetchHooks Function({bool goalId})
        > {
  $$GoalMonthsTableTableManager(_$AppDatabase db, $GoalMonthsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalMonthsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalMonthsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalMonthsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> goalId = const Value.absent(),
                Value<int> period = const Value.absent(),
                Value<int> free = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalMonthsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                goalId: goalId,
                period: period,
                free: free,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String goalId,
                required int period,
                required int free,
                Value<int> rowid = const Value.absent(),
              }) => GoalMonthsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                goalId: goalId,
                period: period,
                free: free,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalMonthsTable, GoalMonthRow>(table),
                  $$GoalMonthsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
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
                    if (goalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.goalId,
                        referencedTable: $$GoalMonthsTableReferences
                            ._goalIdTable(db),
                        referencedColumn: $$GoalMonthsTableReferences
                            ._goalIdTable(db)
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

typedef $$GoalMonthsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalMonthsTable,
      GoalMonthRow,
      $$GoalMonthsTableFilterComposer,
      $$GoalMonthsTableOrderingComposer,
      $$GoalMonthsTableAnnotationComposer,
      $$GoalMonthsTableCreateCompanionBuilder,
      $$GoalMonthsTableUpdateCompanionBuilder,
      (GoalMonthRow, $$GoalMonthsTableReferences),
      GoalMonthRow,
      PrefetchHooks Function({bool goalId})
    >;
typedef $$FoodPhotosTableCreateCompanionBuilder = FoodPhotosCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required Uint8List picture,
  Value<int> rowid,
});
typedef $$FoodPhotosTableUpdateCompanionBuilder = FoodPhotosCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<Uint8List> picture,
  Value<int> rowid,
});

final class $$FoodPhotosTableReferences
    extends BaseReferences<_$AppDatabase, $FoodPhotosTable, FoodPhotoRow> {
  $$FoodPhotosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FoodEntriesTable, List<FoodEntryRow>>
  _foodEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.foodEntries,
    aliasName: 'food_photos__id__food_entries__photo',
  );

  $$FoodEntriesTableProcessedTableManager get foodEntriesRefs {
    final manager = $$FoodEntriesTableTableManager(
      $_db,
      $_db.foodEntries,
    ).filter((f) => f.photo.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_foodEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FoodPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $FoodPhotosTable> {
  $$FoodPhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get picture => $composableBuilder(
    column: $table.picture,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> foodEntriesRefs(
    Expression<bool> Function($$FoodEntriesTableFilterComposer f) f,
  ) {
    final $$FoodEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodEntries,
      getReferencedColumn: (t) => t.photo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodEntriesTableFilterComposer(
            $db: $db,
            $table: $db.foodEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoodPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodPhotosTable> {
  $$FoodPhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get picture => $composableBuilder(
    column: $table.picture,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodPhotosTable> {
  $$FoodPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<Uint8List> get picture =>
      $composableBuilder(column: $table.picture, builder: (column) => column);

  Expression<T> foodEntriesRefs<T extends Object>(
    Expression<T> Function($$FoodEntriesTableAnnotationComposer a) f,
  ) {
    final $$FoodEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodEntries,
      getReferencedColumn: (t) => t.photo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoodPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodPhotosTable,
          FoodPhotoRow,
          $$FoodPhotosTableFilterComposer,
          $$FoodPhotosTableOrderingComposer,
          $$FoodPhotosTableAnnotationComposer,
          $$FoodPhotosTableCreateCompanionBuilder,
          $$FoodPhotosTableUpdateCompanionBuilder,
          (FoodPhotoRow, $$FoodPhotosTableReferences),
          FoodPhotoRow,
          PrefetchHooks Function({bool foodEntriesRefs})
        > {
  $$FoodPhotosTableTableManager(_$AppDatabase db, $FoodPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<Uint8List> picture = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodPhotosCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                picture: picture,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required Uint8List picture,
                Value<int> rowid = const Value.absent(),
              }) => FoodPhotosCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                picture: picture,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodPhotosTable, FoodPhotoRow>(table),
                  $$FoodPhotosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({foodEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (foodEntriesRefs) db.foodEntries],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (foodEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      FoodPhotoRow,
                      $FoodPhotosTable,
                      FoodEntryRow,
                      $FoodEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$FoodPhotosTableReferences
                          ._foodEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FoodPhotosTableReferences(
                            db,
                            table,
                            p0,
                          ).foodEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'photo',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FoodPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodPhotosTable,
      FoodPhotoRow,
      $$FoodPhotosTableFilterComposer,
      $$FoodPhotosTableOrderingComposer,
      $$FoodPhotosTableAnnotationComposer,
      $$FoodPhotosTableCreateCompanionBuilder,
      $$FoodPhotosTableUpdateCompanionBuilder,
      (FoodPhotoRow, $$FoodPhotosTableReferences),
      FoodPhotoRow,
      PrefetchHooks Function({bool foodEntriesRefs})
    >;
typedef $$FoodEntriesTableCreateCompanionBuilder =
    FoodEntriesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      required int day,
      required int minute,
      required String name,
      required double count,
      required String measure,
      required double weight,
      required bool ml,
      required String per100,
      Value<String?> food,
      Value<String?> photo,
      Value<int> rowid,
    });
typedef $$FoodEntriesTableUpdateCompanionBuilder =
    FoodEntriesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> day,
      Value<int> minute,
      Value<String> name,
      Value<double> count,
      Value<String> measure,
      Value<double> weight,
      Value<bool> ml,
      Value<String> per100,
      Value<String?> food,
      Value<String?> photo,
      Value<int> rowid,
    });

final class $$FoodEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $FoodEntriesTable, FoodEntryRow> {
  $$FoodEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FoodPhotosTable _photoTable(_$AppDatabase db) =>
      db.foodPhotos.createAlias('food_entries__photo__food_photos__id');

  $$FoodPhotosTableProcessedTableManager? get photo {
    final $_column = $_itemColumn<String>('photo');
    if ($_column == null) return null;
    final manager = $$FoodPhotosTableTableManager(
      $_db,
      $_db.foodPhotos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_photoTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FoodEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get measure => $composableBuilder(
    column: $table.measure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ml => $composableBuilder(
    column: $table.ml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get per100 => $composableBuilder(
    column: $table.per100,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get food => $composableBuilder(
    column: $table.food,
    builder: (column) => ColumnFilters(column),
  );

  $$FoodPhotosTableFilterComposer get photo {
    final $$FoodPhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.photo,
      referencedTable: $db.foodPhotos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodPhotosTableFilterComposer(
            $db: $db,
            $table: $db.foodPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get measure => $composableBuilder(
    column: $table.measure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ml => $composableBuilder(
    column: $table.ml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get per100 => $composableBuilder(
    column: $table.per100,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get food => $composableBuilder(
    column: $table.food,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoodPhotosTableOrderingComposer get photo {
    final $$FoodPhotosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.photo,
      referencedTable: $db.foodPhotos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodPhotosTableOrderingComposer(
            $db: $db,
            $table: $db.foodPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<String> get measure =>
      $composableBuilder(column: $table.measure, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<bool> get ml =>
      $composableBuilder(column: $table.ml, builder: (column) => column);

  GeneratedColumn<String> get per100 =>
      $composableBuilder(column: $table.per100, builder: (column) => column);

  GeneratedColumn<String> get food =>
      $composableBuilder(column: $table.food, builder: (column) => column);

  $$FoodPhotosTableAnnotationComposer get photo {
    final $$FoodPhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.photo,
      referencedTable: $db.foodPhotos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodPhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.foodPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodEntriesTable,
          FoodEntryRow,
          $$FoodEntriesTableFilterComposer,
          $$FoodEntriesTableOrderingComposer,
          $$FoodEntriesTableAnnotationComposer,
          $$FoodEntriesTableCreateCompanionBuilder,
          $$FoodEntriesTableUpdateCompanionBuilder,
          (FoodEntryRow, $$FoodEntriesTableReferences),
          FoodEntryRow,
          PrefetchHooks Function({bool photo})
        > {
  $$FoodEntriesTableTableManager(_$AppDatabase db, $FoodEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> count = const Value.absent(),
                Value<String> measure = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<bool> ml = const Value.absent(),
                Value<String> per100 = const Value.absent(),
                Value<String?> food = const Value.absent(),
                Value<String?> photo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodEntriesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                minute: minute,
                name: name,
                count: count,
                measure: measure,
                weight: weight,
                ml: ml,
                per100: per100,
                food: food,
                photo: photo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required int day,
                required int minute,
                required String name,
                required double count,
                required String measure,
                required double weight,
                required bool ml,
                required String per100,
                Value<String?> food = const Value.absent(),
                Value<String?> photo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodEntriesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                minute: minute,
                name: name,
                count: count,
                measure: measure,
                weight: weight,
                ml: ml,
                per100: per100,
                food: food,
                photo: photo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodEntriesTable, FoodEntryRow>(table),
                  $$FoodEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({photo = false}) {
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
                    if (photo) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.photo,
                        referencedTable: $$FoodEntriesTableReferences
                            ._photoTable(db),
                        referencedColumn: $$FoodEntriesTableReferences
                            ._photoTable(db)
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

typedef $$FoodEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodEntriesTable,
      FoodEntryRow,
      $$FoodEntriesTableFilterComposer,
      $$FoodEntriesTableOrderingComposer,
      $$FoodEntriesTableAnnotationComposer,
      $$FoodEntriesTableCreateCompanionBuilder,
      $$FoodEntriesTableUpdateCompanionBuilder,
      (FoodEntryRow, $$FoodEntriesTableReferences),
      FoodEntryRow,
      PrefetchHooks Function({bool photo})
    >;
typedef $$OwnFoodsTableCreateCompanionBuilder = OwnFoodsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required String name,
  required String brand,
  required bool ml,
  required String per100,
  required String measures,
  Value<String?> barcode,
  Value<String?> code,
  Value<int> rowid,
});
typedef $$OwnFoodsTableUpdateCompanionBuilder = OwnFoodsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> name,
  Value<String> brand,
  Value<bool> ml,
  Value<String> per100,
  Value<String> measures,
  Value<String?> barcode,
  Value<String?> code,
  Value<int> rowid,
});

class $$OwnFoodsTableFilterComposer
    extends Composer<_$AppDatabase, $OwnFoodsTable> {
  $$OwnFoodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ml => $composableBuilder(
    column: $table.ml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get per100 => $composableBuilder(
    column: $table.per100,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get measures => $composableBuilder(
    column: $table.measures,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OwnFoodsTableOrderingComposer
    extends Composer<_$AppDatabase, $OwnFoodsTable> {
  $$OwnFoodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ml => $composableBuilder(
    column: $table.ml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get per100 => $composableBuilder(
    column: $table.per100,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get measures => $composableBuilder(
    column: $table.measures,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OwnFoodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OwnFoodsTable> {
  $$OwnFoodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<bool> get ml =>
      $composableBuilder(column: $table.ml, builder: (column) => column);

  GeneratedColumn<String> get per100 =>
      $composableBuilder(column: $table.per100, builder: (column) => column);

  GeneratedColumn<String> get measures =>
      $composableBuilder(column: $table.measures, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);
}

class $$OwnFoodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OwnFoodsTable,
          OwnFoodRow,
          $$OwnFoodsTableFilterComposer,
          $$OwnFoodsTableOrderingComposer,
          $$OwnFoodsTableAnnotationComposer,
          $$OwnFoodsTableCreateCompanionBuilder,
          $$OwnFoodsTableUpdateCompanionBuilder,
          (
            OwnFoodRow,
            BaseReferences<_$AppDatabase, $OwnFoodsTable, OwnFoodRow>,
          ),
          OwnFoodRow,
          PrefetchHooks Function()
        > {
  $$OwnFoodsTableTableManager(_$AppDatabase db, $OwnFoodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OwnFoodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OwnFoodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OwnFoodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<bool> ml = const Value.absent(),
                Value<String> per100 = const Value.absent(),
                Value<String> measures = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwnFoodsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                brand: brand,
                ml: ml,
                per100: per100,
                measures: measures,
                barcode: barcode,
                code: code,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String name,
                required String brand,
                required bool ml,
                required String per100,
                required String measures,
                Value<String?> barcode = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwnFoodsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                brand: brand,
                ml: ml,
                per100: per100,
                measures: measures,
                barcode: barcode,
                code: code,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OwnFoodsTable, OwnFoodRow>(table),
                  BaseReferences<_$AppDatabase, $OwnFoodsTable, OwnFoodRow>(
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

typedef $$OwnFoodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OwnFoodsTable,
      OwnFoodRow,
      $$OwnFoodsTableFilterComposer,
      $$OwnFoodsTableOrderingComposer,
      $$OwnFoodsTableAnnotationComposer,
      $$OwnFoodsTableCreateCompanionBuilder,
      $$OwnFoodsTableUpdateCompanionBuilder,
      (OwnFoodRow, BaseReferences<_$AppDatabase, $OwnFoodsTable, OwnFoodRow>),
      OwnFoodRow,
      PrefetchHooks Function()
    >;
typedef $$FoodMeasuresTableCreateCompanionBuilder =
    FoodMeasuresCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      required String food,
      required String name,
      required double weight,
      Value<int> rowid,
    });
typedef $$FoodMeasuresTableUpdateCompanionBuilder =
    FoodMeasuresCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> food,
      Value<String> name,
      Value<double> weight,
      Value<int> rowid,
    });

class $$FoodMeasuresTableFilterComposer
    extends Composer<_$AppDatabase, $FoodMeasuresTable> {
  $$FoodMeasuresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get food => $composableBuilder(
    column: $table.food,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoodMeasuresTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodMeasuresTable> {
  $$FoodMeasuresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get food => $composableBuilder(
    column: $table.food,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodMeasuresTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodMeasuresTable> {
  $$FoodMeasuresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get food =>
      $composableBuilder(column: $table.food, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);
}

class $$FoodMeasuresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodMeasuresTable,
          FoodMeasureRow,
          $$FoodMeasuresTableFilterComposer,
          $$FoodMeasuresTableOrderingComposer,
          $$FoodMeasuresTableAnnotationComposer,
          $$FoodMeasuresTableCreateCompanionBuilder,
          $$FoodMeasuresTableUpdateCompanionBuilder,
          (
            FoodMeasureRow,
            BaseReferences<_$AppDatabase, $FoodMeasuresTable, FoodMeasureRow>,
          ),
          FoodMeasureRow,
          PrefetchHooks Function()
        > {
  $$FoodMeasuresTableTableManager(_$AppDatabase db, $FoodMeasuresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodMeasuresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodMeasuresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodMeasuresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> food = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodMeasuresCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                food: food,
                name: name,
                weight: weight,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String food,
                required String name,
                required double weight,
                Value<int> rowid = const Value.absent(),
              }) => FoodMeasuresCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                food: food,
                name: name,
                weight: weight,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodMeasuresTable, FoodMeasureRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FoodMeasuresTable,
                    FoodMeasureRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoodMeasuresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodMeasuresTable,
      FoodMeasureRow,
      $$FoodMeasuresTableFilterComposer,
      $$FoodMeasuresTableOrderingComposer,
      $$FoodMeasuresTableAnnotationComposer,
      $$FoodMeasuresTableCreateCompanionBuilder,
      $$FoodMeasuresTableUpdateCompanionBuilder,
      (
        FoodMeasureRow,
        BaseReferences<_$AppDatabase, $FoodMeasuresTable, FoodMeasureRow>,
      ),
      FoodMeasureRow,
      PrefetchHooks Function()
    >;
typedef $$FoodTargetsTableCreateCompanionBuilder =
    FoodTargetsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      required String nutrient,
      required int fromDay,
      required String kind,
      Value<double?> amount,
      Value<int> rowid,
    });
typedef $$FoodTargetsTableUpdateCompanionBuilder =
    FoodTargetsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> nutrient,
      Value<int> fromDay,
      Value<String> kind,
      Value<double?> amount,
      Value<int> rowid,
    });

class $$FoodTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $FoodTargetsTable> {
  $$FoodTargetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nutrient => $composableBuilder(
    column: $table.nutrient,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoodTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodTargetsTable> {
  $$FoodTargetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nutrient => $composableBuilder(
    column: $table.nutrient,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodTargetsTable> {
  $$FoodTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get nutrient =>
      $composableBuilder(column: $table.nutrient, builder: (column) => column);

  GeneratedColumn<int> get fromDay =>
      $composableBuilder(column: $table.fromDay, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);
}

class $$FoodTargetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodTargetsTable,
          FoodTargetRow,
          $$FoodTargetsTableFilterComposer,
          $$FoodTargetsTableOrderingComposer,
          $$FoodTargetsTableAnnotationComposer,
          $$FoodTargetsTableCreateCompanionBuilder,
          $$FoodTargetsTableUpdateCompanionBuilder,
          (
            FoodTargetRow,
            BaseReferences<_$AppDatabase, $FoodTargetsTable, FoodTargetRow>,
          ),
          FoodTargetRow,
          PrefetchHooks Function()
        > {
  $$FoodTargetsTableTableManager(_$AppDatabase db, $FoodTargetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodTargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> nutrient = const Value.absent(),
                Value<int> fromDay = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double?> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodTargetsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                nutrient: nutrient,
                fromDay: fromDay,
                kind: kind,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required String nutrient,
                required int fromDay,
                required String kind,
                Value<double?> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodTargetsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                nutrient: nutrient,
                fromDay: fromDay,
                kind: kind,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodTargetsTable, FoodTargetRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FoodTargetsTable,
                    FoodTargetRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoodTargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodTargetsTable,
      FoodTargetRow,
      $$FoodTargetsTableFilterComposer,
      $$FoodTargetsTableOrderingComposer,
      $$FoodTargetsTableAnnotationComposer,
      $$FoodTargetsTableCreateCompanionBuilder,
      $$FoodTargetsTableUpdateCompanionBuilder,
      (
        FoodTargetRow,
        BaseReferences<_$AppDatabase, $FoodTargetsTable, FoodTargetRow>,
      ),
      FoodTargetRow,
      PrefetchHooks Function()
    >;
typedef $$WeightsTableCreateCompanionBuilder = WeightsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required int day,
  required int grams,
  Value<int> rowid,
});
typedef $$WeightsTableUpdateCompanionBuilder = WeightsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> day,
  Value<int> grams,
  Value<int> rowid,
});

class $$WeightsTableFilterComposer
    extends Composer<_$AppDatabase, $WeightsTable> {
  $$WeightsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeightsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeightsTable> {
  $$WeightsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeightsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeightsTable> {
  $$WeightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);
}

class $$WeightsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeightsTable,
          WeightRow,
          $$WeightsTableFilterComposer,
          $$WeightsTableOrderingComposer,
          $$WeightsTableAnnotationComposer,
          $$WeightsTableCreateCompanionBuilder,
          $$WeightsTableUpdateCompanionBuilder,
          (WeightRow, BaseReferences<_$AppDatabase, $WeightsTable, WeightRow>),
          WeightRow,
          PrefetchHooks Function()
        > {
  $$WeightsTableTableManager(_$AppDatabase db, $WeightsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> grams = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeightsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                grams: grams,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required int day,
                required int grams,
                Value<int> rowid = const Value.absent(),
              }) => WeightsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                grams: grams,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeightsTable, WeightRow>(table),
                  BaseReferences<_$AppDatabase, $WeightsTable, WeightRow>(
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

typedef $$WeightsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeightsTable,
      WeightRow,
      $$WeightsTableFilterComposer,
      $$WeightsTableOrderingComposer,
      $$WeightsTableAnnotationComposer,
      $$WeightsTableCreateCompanionBuilder,
      $$WeightsTableUpdateCompanionBuilder,
      (WeightRow, BaseReferences<_$AppDatabase, $WeightsTable, WeightRow>),
      WeightRow,
      PrefetchHooks Function()
    >;
typedef $$BodiesTableCreateCompanionBuilder = BodiesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required int fromDay,
  required String sex,
  required int born,
  required int height,
  required int grams,
  required String life,
  Value<String?> aim,
  required String pace,
  Value<int?> declinedGrams,
  Value<int?> declinedDay,
  Value<int> rowid,
});
typedef $$BodiesTableUpdateCompanionBuilder = BodiesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> fromDay,
  Value<String> sex,
  Value<int> born,
  Value<int> height,
  Value<int> grams,
  Value<String> life,
  Value<String?> aim,
  Value<String> pace,
  Value<int?> declinedGrams,
  Value<int?> declinedDay,
  Value<int> rowid,
});

class $$BodiesTableFilterComposer
    extends Composer<_$AppDatabase, $BodiesTable> {
  $$BodiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get born => $composableBuilder(
    column: $table.born,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get life => $composableBuilder(
    column: $table.life,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aim => $composableBuilder(
    column: $table.aim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pace => $composableBuilder(
    column: $table.pace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get declinedGrams => $composableBuilder(
    column: $table.declinedGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get declinedDay => $composableBuilder(
    column: $table.declinedDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodiesTableOrderingComposer
    extends Composer<_$AppDatabase, $BodiesTable> {
  $$BodiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get born => $composableBuilder(
    column: $table.born,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get life => $composableBuilder(
    column: $table.life,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aim => $composableBuilder(
    column: $table.aim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pace => $composableBuilder(
    column: $table.pace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get declinedGrams => $composableBuilder(
    column: $table.declinedGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get declinedDay => $composableBuilder(
    column: $table.declinedDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodiesTable> {
  $$BodiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get fromDay =>
      $composableBuilder(column: $table.fromDay, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<int> get born =>
      $composableBuilder(column: $table.born, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  GeneratedColumn<String> get life =>
      $composableBuilder(column: $table.life, builder: (column) => column);

  GeneratedColumn<String> get aim =>
      $composableBuilder(column: $table.aim, builder: (column) => column);

  GeneratedColumn<String> get pace =>
      $composableBuilder(column: $table.pace, builder: (column) => column);

  GeneratedColumn<int> get declinedGrams => $composableBuilder(
    column: $table.declinedGrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get declinedDay => $composableBuilder(
    column: $table.declinedDay,
    builder: (column) => column,
  );
}

class $$BodiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodiesTable,
          BodyRow,
          $$BodiesTableFilterComposer,
          $$BodiesTableOrderingComposer,
          $$BodiesTableAnnotationComposer,
          $$BodiesTableCreateCompanionBuilder,
          $$BodiesTableUpdateCompanionBuilder,
          (BodyRow, BaseReferences<_$AppDatabase, $BodiesTable, BodyRow>),
          BodyRow,
          PrefetchHooks Function()
        > {
  $$BodiesTableTableManager(_$AppDatabase db, $BodiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> fromDay = const Value.absent(),
                Value<String> sex = const Value.absent(),
                Value<int> born = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> grams = const Value.absent(),
                Value<String> life = const Value.absent(),
                Value<String?> aim = const Value.absent(),
                Value<String> pace = const Value.absent(),
                Value<int?> declinedGrams = const Value.absent(),
                Value<int?> declinedDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodiesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                fromDay: fromDay,
                sex: sex,
                born: born,
                height: height,
                grams: grams,
                life: life,
                aim: aim,
                pace: pace,
                declinedGrams: declinedGrams,
                declinedDay: declinedDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required int fromDay,
                required String sex,
                required int born,
                required int height,
                required int grams,
                required String life,
                Value<String?> aim = const Value.absent(),
                required String pace,
                Value<int?> declinedGrams = const Value.absent(),
                Value<int?> declinedDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodiesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                fromDay: fromDay,
                sex: sex,
                born: born,
                height: height,
                grams: grams,
                life: life,
                aim: aim,
                pace: pace,
                declinedGrams: declinedGrams,
                declinedDay: declinedDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodiesTable, BodyRow>(table),
                  BaseReferences<_$AppDatabase, $BodiesTable, BodyRow>(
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

typedef $$BodiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodiesTable,
      BodyRow,
      $$BodiesTableFilterComposer,
      $$BodiesTableOrderingComposer,
      $$BodiesTableAnnotationComposer,
      $$BodiesTableCreateCompanionBuilder,
      $$BodiesTableUpdateCompanionBuilder,
      (BodyRow, BaseReferences<_$AppDatabase, $BodiesTable, BodyRow>),
      BodyRow,
      PrefetchHooks Function()
    >;
typedef $$WaistsTableCreateCompanionBuilder = WaistsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  required int day,
  required int width,
  Value<int> rowid,
});
typedef $$WaistsTableUpdateCompanionBuilder = WaistsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> day,
  Value<int> width,
  Value<int> rowid,
});

class $$WaistsTableFilterComposer
    extends Composer<_$AppDatabase, $WaistsTable> {
  $$WaistsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaistsTableOrderingComposer
    extends Composer<_$AppDatabase, $WaistsTable> {
  $$WaistsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaistsTable> {
  $$WaistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);
}

class $$WaistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaistsTable,
          WaistRow,
          $$WaistsTableFilterComposer,
          $$WaistsTableOrderingComposer,
          $$WaistsTableAnnotationComposer,
          $$WaistsTableCreateCompanionBuilder,
          $$WaistsTableUpdateCompanionBuilder,
          (WaistRow, BaseReferences<_$AppDatabase, $WaistsTable, WaistRow>),
          WaistRow,
          PrefetchHooks Function()
        > {
  $$WaistsTableTableManager(_$AppDatabase db, $WaistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaistsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                width: width,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                required int day,
                required int width,
                Value<int> rowid = const Value.absent(),
              }) => WaistsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                day: day,
                width: width,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WaistsTable, WaistRow>(table),
                  BaseReferences<_$AppDatabase, $WaistsTable, WaistRow>(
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

typedef $$WaistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaistsTable,
      WaistRow,
      $$WaistsTableFilterComposer,
      $$WaistsTableOrderingComposer,
      $$WaistsTableAnnotationComposer,
      $$WaistsTableCreateCompanionBuilder,
      $$WaistsTableUpdateCompanionBuilder,
      (WaistRow, BaseReferences<_$AppDatabase, $WaistsTable, WaistRow>),
      WaistRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$RoutinesTableTableManager get routines =>
      $$RoutinesTableTableManager(_db, _db.routines);
  $$RoutineSpansTableTableManager get routineSpans =>
      $$RoutineSpansTableTableManager(_db, _db.routineSpans);
  $$RoutineItemsTableTableManager get routineItems =>
      $$RoutineItemsTableTableManager(_db, _db.routineItems);
  $$ItemDaysTableTableManager get itemDays =>
      $$ItemDaysTableTableManager(_db, _db.itemDays);
  $$TakeoversTableTableManager get takeovers =>
      $$TakeoversTableTableManager(_db, _db.takeovers);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$PlanDaysTableTableManager get planDays =>
      $$PlanDaysTableTableManager(_db, _db.planDays);
  $$ReflectionsTableTableManager get reflections =>
      $$ReflectionsTableTableManager(_db, _db.reflections);
  $$StrokesTableTableManager get strokes =>
      $$StrokesTableTableManager(_db, _db.strokes);
  $$MoneyEntriesTableTableManager get moneyEntries =>
      $$MoneyEntriesTableTableManager(_db, _db.moneyEntries);
  $$MoneyRepeatsTableTableManager get moneyRepeats =>
      $$MoneyRepeatsTableTableManager(_db, _db.moneyRepeats);
  $$MoneyDuesTableTableManager get moneyDues =>
      $$MoneyDuesTableTableManager(_db, _db.moneyDues);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$GoalMovesTableTableManager get goalMoves =>
      $$GoalMovesTableTableManager(_db, _db.goalMoves);
  $$GoalMonthsTableTableManager get goalMonths =>
      $$GoalMonthsTableTableManager(_db, _db.goalMonths);
  $$FoodPhotosTableTableManager get foodPhotos =>
      $$FoodPhotosTableTableManager(_db, _db.foodPhotos);
  $$FoodEntriesTableTableManager get foodEntries =>
      $$FoodEntriesTableTableManager(_db, _db.foodEntries);
  $$OwnFoodsTableTableManager get ownFoods =>
      $$OwnFoodsTableTableManager(_db, _db.ownFoods);
  $$FoodMeasuresTableTableManager get foodMeasures =>
      $$FoodMeasuresTableTableManager(_db, _db.foodMeasures);
  $$FoodTargetsTableTableManager get foodTargets =>
      $$FoodTargetsTableTableManager(_db, _db.foodTargets);
  $$WeightsTableTableManager get weights =>
      $$WeightsTableTableManager(_db, _db.weights);
  $$BodiesTableTableManager get bodies =>
      $$BodiesTableTableManager(_db, _db.bodies);
  $$WaistsTableTableManager get waists =>
      $$WaistsTableTableManager(_db, _db.waists);
}
