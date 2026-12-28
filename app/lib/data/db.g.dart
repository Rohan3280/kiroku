// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $MeetingsTable extends Meetings with TableInfo<$MeetingsTable, Meeting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeetingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>('title', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta('seconds');
  @override
  late final GeneratedColumn<double> seconds = GeneratedColumn<double>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _audioMeta = const VerificationMeta('audio');
  @override
  late final GeneratedColumn<String> audio = GeneratedColumn<String>('audio', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<Stage, int> stage = GeneratedColumn<int>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Stage>($MeetingsTable.$converterstage);
  static const VerificationMeta _summaryMeta = const VerificationMeta('summary');
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>('summary', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _peaksMeta = const VerificationMeta('peaks');
  @override
  late final GeneratedColumn<String> peaks = GeneratedColumn<String>(
    'peaks',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, startedAt, seconds, audio, stage, summary, peaks];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meetings';
  @override
  VerificationContext validateIntegrity(Insertable<Meeting> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta, startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(_secondsMeta, seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta));
    }
    if (data.containsKey('audio')) {
      context.handle(_audioMeta, audio.isAcceptableOrUnknown(data['audio']!, _audioMeta));
    } else if (isInserting) {
      context.missing(_audioMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(_summaryMeta, summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta));
    }
    if (data.containsKey('peaks')) {
      context.handle(_peaksMeta, peaks.isAcceptableOrUnknown(data['peaks']!, _peaksMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Meeting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Meeting(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title']),
      startedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}started_at'])!,
      seconds: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}seconds'])!,
      audio: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}audio'])!,
      stage: $MeetingsTable.$converterstage.fromSql(attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}stage'])!),
      summary: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}summary']),
      peaks: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}peaks'])!,
    );
  }

  @override
  $MeetingsTable createAlias(String alias) {
    return $MeetingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Stage, int, int> $converterstage = const EnumIndexConverter<Stage>(Stage.values);
}

class Meeting extends DataClass implements Insertable<Meeting> {
  final int id;
  final String? title;
  final DateTime startedAt;
  final double seconds;
  final String audio;
  final Stage stage;
  final String? summary;
  final String peaks;
  const Meeting({
    required this.id,
    this.title,
    required this.startedAt,
    required this.seconds,
    required this.audio,
    required this.stage,
    this.summary,
    required this.peaks,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    map['seconds'] = Variable<double>(seconds);
    map['audio'] = Variable<String>(audio);
    {
      map['stage'] = Variable<int>($MeetingsTable.$converterstage.toSql(stage));
    }
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    map['peaks'] = Variable<String>(peaks);
    return map;
  }

  MeetingsCompanion toCompanion(bool nullToAbsent) {
    return MeetingsCompanion(
      id: Value(id),
      title: title == null && nullToAbsent ? const Value.absent() : Value(title),
      startedAt: Value(startedAt),
      seconds: Value(seconds),
      audio: Value(audio),
      stage: Value(stage),
      summary: summary == null && nullToAbsent ? const Value.absent() : Value(summary),
      peaks: Value(peaks),
    );
  }

  factory Meeting.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Meeting(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String?>(json['title']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      seconds: serializer.fromJson<double>(json['seconds']),
      audio: serializer.fromJson<String>(json['audio']),
      stage: $MeetingsTable.$converterstage.fromJson(serializer.fromJson<int>(json['stage'])),
      summary: serializer.fromJson<String?>(json['summary']),
      peaks: serializer.fromJson<String>(json['peaks']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String?>(title),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'seconds': serializer.toJson<double>(seconds),
      'audio': serializer.toJson<String>(audio),
      'stage': serializer.toJson<int>($MeetingsTable.$converterstage.toJson(stage)),
      'summary': serializer.toJson<String?>(summary),
      'peaks': serializer.toJson<String>(peaks),
    };
  }

  Meeting copyWith({
    int? id,
    Value<String?> title = const Value.absent(),
    DateTime? startedAt,
    double? seconds,
    String? audio,
    Stage? stage,
    Value<String?> summary = const Value.absent(),
    String? peaks,
  }) => Meeting(
    id: id ?? this.id,
    title: title.present ? title.value : this.title,
    startedAt: startedAt ?? this.startedAt,
    seconds: seconds ?? this.seconds,
    audio: audio ?? this.audio,
    stage: stage ?? this.stage,
    summary: summary.present ? summary.value : this.summary,
    peaks: peaks ?? this.peaks,
  );
  Meeting copyWithCompanion(MeetingsCompanion data) {
    return Meeting(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      audio: data.audio.present ? data.audio.value : this.audio,
      stage: data.stage.present ? data.stage.value : this.stage,
      summary: data.summary.present ? data.summary.value : this.summary,
      peaks: data.peaks.present ? data.peaks.value : this.peaks,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Meeting(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('seconds: $seconds, ')
          ..write('audio: $audio, ')
          ..write('stage: $stage, ')
          ..write('summary: $summary, ')
          ..write('peaks: $peaks')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, startedAt, seconds, audio, stage, summary, peaks);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Meeting &&
          other.id == this.id &&
          other.title == this.title &&
          other.startedAt == this.startedAt &&
          other.seconds == this.seconds &&
          other.audio == this.audio &&
          other.stage == this.stage &&
          other.summary == this.summary &&
          other.peaks == this.peaks);
}

class MeetingsCompanion extends UpdateCompanion<Meeting> {
  final Value<int> id;
  final Value<String?> title;
  final Value<DateTime> startedAt;
  final Value<double> seconds;
  final Value<String> audio;
  final Value<Stage> stage;
  final Value<String?> summary;
  final Value<String> peaks;
  const MeetingsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.seconds = const Value.absent(),
    this.audio = const Value.absent(),
    this.stage = const Value.absent(),
    this.summary = const Value.absent(),
    this.peaks = const Value.absent(),
  });
  MeetingsCompanion.insert({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    required DateTime startedAt,
    this.seconds = const Value.absent(),
    required String audio,
    required Stage stage,
    this.summary = const Value.absent(),
    this.peaks = const Value.absent(),
  }) : startedAt = Value(startedAt),
       audio = Value(audio),
       stage = Value(stage);
  static Insertable<Meeting> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<DateTime>? startedAt,
    Expression<double>? seconds,
    Expression<String>? audio,
    Expression<int>? stage,
    Expression<String>? summary,
    Expression<String>? peaks,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (startedAt != null) 'started_at': startedAt,
      if (seconds != null) 'seconds': seconds,
      if (audio != null) 'audio': audio,
      if (stage != null) 'stage': stage,
      if (summary != null) 'summary': summary,
      if (peaks != null) 'peaks': peaks,
    });
  }

  MeetingsCompanion copyWith({
    Value<int>? id,
    Value<String?>? title,
    Value<DateTime>? startedAt,
    Value<double>? seconds,
    Value<String>? audio,
    Value<Stage>? stage,
    Value<String?>? summary,
    Value<String>? peaks,
  }) {
    return MeetingsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      startedAt: startedAt ?? this.startedAt,
      seconds: seconds ?? this.seconds,
      audio: audio ?? this.audio,
      stage: stage ?? this.stage,
      summary: summary ?? this.summary,
      peaks: peaks ?? this.peaks,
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
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<double>(seconds.value);
    }
    if (audio.present) {
      map['audio'] = Variable<String>(audio.value);
    }
    if (stage.present) {
      map['stage'] = Variable<int>($MeetingsTable.$converterstage.toSql(stage.value));
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (peaks.present) {
      map['peaks'] = Variable<String>(peaks.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeetingsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('seconds: $seconds, ')
          ..write('audio: $audio, ')
          ..write('stage: $stage, ')
          ..write('summary: $summary, ')
          ..write('peaks: $peaks')
          ..write(')'))
        .toString();
  }
}

class $SaidLinesTable extends SaidLines with TableInfo<$SaidLinesTable, Said> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaidLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _meetingMeta = const VerificationMeta('meeting');
  @override
  late final GeneratedColumn<int> meeting = GeneratedColumn<int>(
    'meeting',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES meetings (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<double> start = GeneratedColumn<double>('start', aliasedName, false, type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<double> end = GeneratedColumn<double>('end', aliasedName, false, type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _wordsMeta = const VerificationMeta('words');
  @override
  late final GeneratedColumn<String> words = GeneratedColumn<String>('words', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, meeting, start, end, words];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'said_lines';
  @override
  VerificationContext validateIntegrity(Insertable<Said> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('meeting')) {
      context.handle(_meetingMeta, meeting.isAcceptableOrUnknown(data['meeting']!, _meetingMeta));
    } else if (isInserting) {
      context.missing(_meetingMeta);
    }
    if (data.containsKey('start')) {
      context.handle(_startMeta, start.isAcceptableOrUnknown(data['start']!, _startMeta));
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('end')) {
      context.handle(_endMeta, end.isAcceptableOrUnknown(data['end']!, _endMeta));
    } else if (isInserting) {
      context.missing(_endMeta);
    }
    if (data.containsKey('words')) {
      context.handle(_wordsMeta, words.isAcceptableOrUnknown(data['words']!, _wordsMeta));
    } else if (isInserting) {
      context.missing(_wordsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Said map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Said(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      meeting: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}meeting'])!,
      start: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}start'])!,
      end: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}end'])!,
      words: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}words'])!,
    );
  }

  @override
  $SaidLinesTable createAlias(String alias) {
    return $SaidLinesTable(attachedDatabase, alias);
  }
}

class Said extends DataClass implements Insertable<Said> {
  final int id;
  final int meeting;
  final double start;
  final double end;
  final String words;
  const Said({required this.id, required this.meeting, required this.start, required this.end, required this.words});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['meeting'] = Variable<int>(meeting);
    map['start'] = Variable<double>(start);
    map['end'] = Variable<double>(end);
    map['words'] = Variable<String>(words);
    return map;
  }

  SaidLinesCompanion toCompanion(bool nullToAbsent) {
    return SaidLinesCompanion(id: Value(id), meeting: Value(meeting), start: Value(start), end: Value(end), words: Value(words));
  }

  factory Said.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Said(
      id: serializer.fromJson<int>(json['id']),
      meeting: serializer.fromJson<int>(json['meeting']),
      start: serializer.fromJson<double>(json['start']),
      end: serializer.fromJson<double>(json['end']),
      words: serializer.fromJson<String>(json['words']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'meeting': serializer.toJson<int>(meeting),
      'start': serializer.toJson<double>(start),
      'end': serializer.toJson<double>(end),
      'words': serializer.toJson<String>(words),
    };
  }

  Said copyWith({int? id, int? meeting, double? start, double? end, String? words}) =>
      Said(id: id ?? this.id, meeting: meeting ?? this.meeting, start: start ?? this.start, end: end ?? this.end, words: words ?? this.words);
  Said copyWithCompanion(SaidLinesCompanion data) {
    return Said(
      id: data.id.present ? data.id.value : this.id,
      meeting: data.meeting.present ? data.meeting.value : this.meeting,
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      words: data.words.present ? data.words.value : this.words,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Said(')
          ..write('id: $id, ')
          ..write('meeting: $meeting, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('words: $words')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, meeting, start, end, words);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Said &&
          other.id == this.id &&
          other.meeting == this.meeting &&
          other.start == this.start &&
          other.end == this.end &&
          other.words == this.words);
}

class SaidLinesCompanion extends UpdateCompanion<Said> {
  final Value<int> id;
  final Value<int> meeting;
  final Value<double> start;
  final Value<double> end;
  final Value<String> words;
  const SaidLinesCompanion({
    this.id = const Value.absent(),
    this.meeting = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.words = const Value.absent(),
  });
  SaidLinesCompanion.insert({this.id = const Value.absent(), required int meeting, required double start, required double end, required String words})
    : meeting = Value(meeting),
      start = Value(start),
      end = Value(end),
      words = Value(words);
  static Insertable<Said> custom({
    Expression<int>? id,
    Expression<int>? meeting,
    Expression<double>? start,
    Expression<double>? end,
    Expression<String>? words,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (meeting != null) 'meeting': meeting,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (words != null) 'words': words,
    });
  }

  SaidLinesCompanion copyWith({Value<int>? id, Value<int>? meeting, Value<double>? start, Value<double>? end, Value<String>? words}) {
    return SaidLinesCompanion(
      id: id ?? this.id,
      meeting: meeting ?? this.meeting,
      start: start ?? this.start,
      end: end ?? this.end,
      words: words ?? this.words,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (meeting.present) {
      map['meeting'] = Variable<int>(meeting.value);
    }
    if (start.present) {
      map['start'] = Variable<double>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<double>(end.value);
    }
    if (words.present) {
      map['words'] = Variable<String>(words.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaidLinesCompanion(')
          ..write('id: $id, ')
          ..write('meeting: $meeting, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('words: $words')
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _meetingMeta = const VerificationMeta('meeting');
  @override
  late final GeneratedColumn<int> meeting = GeneratedColumn<int>(
    'meeting',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES meetings (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<double> at = GeneratedColumn<double>('at', aliasedName, false, type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _wordsMeta = const VerificationMeta('words');
  @override
  late final GeneratedColumn<String> words = GeneratedColumn<String>('words', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("done" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, meeting, at, words, done];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(Insertable<Task> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('meeting')) {
      context.handle(_meetingMeta, meeting.isAcceptableOrUnknown(data['meeting']!, _meetingMeta));
    } else if (isInserting) {
      context.missing(_meetingMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('words')) {
      context.handle(_wordsMeta, words.isAcceptableOrUnknown(data['words']!, _wordsMeta));
    } else if (isInserting) {
      context.missing(_wordsMeta);
    }
    if (data.containsKey('done')) {
      context.handle(_doneMeta, done.isAcceptableOrUnknown(data['done']!, _doneMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      meeting: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}meeting'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}at'])!,
      words: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}words'])!,
      done: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}done'])!,
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class Task extends DataClass implements Insertable<Task> {
  final int id;
  final int meeting;
  final double at;
  final String words;
  final bool done;
  const Task({required this.id, required this.meeting, required this.at, required this.words, required this.done});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['meeting'] = Variable<int>(meeting);
    map['at'] = Variable<double>(at);
    map['words'] = Variable<String>(words);
    map['done'] = Variable<bool>(done);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(id: Value(id), meeting: Value(meeting), at: Value(at), words: Value(words), done: Value(done));
  }

  factory Task.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<int>(json['id']),
      meeting: serializer.fromJson<int>(json['meeting']),
      at: serializer.fromJson<double>(json['at']),
      words: serializer.fromJson<String>(json['words']),
      done: serializer.fromJson<bool>(json['done']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'meeting': serializer.toJson<int>(meeting),
      'at': serializer.toJson<double>(at),
      'words': serializer.toJson<String>(words),
      'done': serializer.toJson<bool>(done),
    };
  }

  Task copyWith({int? id, int? meeting, double? at, String? words, bool? done}) =>
      Task(id: id ?? this.id, meeting: meeting ?? this.meeting, at: at ?? this.at, words: words ?? this.words, done: done ?? this.done);
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      meeting: data.meeting.present ? data.meeting.value : this.meeting,
      at: data.at.present ? data.at.value : this.at,
      words: data.words.present ? data.words.value : this.words,
      done: data.done.present ? data.done.value : this.done,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('meeting: $meeting, ')
          ..write('at: $at, ')
          ..write('words: $words, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, meeting, at, words, done);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Task && other.id == this.id && other.meeting == this.meeting && other.at == this.at && other.words == this.words && other.done == this.done);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<int> id;
  final Value<int> meeting;
  final Value<double> at;
  final Value<String> words;
  final Value<bool> done;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.meeting = const Value.absent(),
    this.at = const Value.absent(),
    this.words = const Value.absent(),
    this.done = const Value.absent(),
  });
  TasksCompanion.insert({this.id = const Value.absent(), required int meeting, required double at, required String words, this.done = const Value.absent()})
    : meeting = Value(meeting),
      at = Value(at),
      words = Value(words);
  static Insertable<Task> custom({Expression<int>? id, Expression<int>? meeting, Expression<double>? at, Expression<String>? words, Expression<bool>? done}) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (meeting != null) 'meeting': meeting,
      if (at != null) 'at': at,
      if (words != null) 'words': words,
      if (done != null) 'done': done,
    });
  }

  TasksCompanion copyWith({Value<int>? id, Value<int>? meeting, Value<double>? at, Value<String>? words, Value<bool>? done}) {
    return TasksCompanion(id: id ?? this.id, meeting: meeting ?? this.meeting, at: at ?? this.at, words: words ?? this.words, done: done ?? this.done);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (meeting.present) {
      map['meeting'] = Variable<int>(meeting.value);
    }
    if (at.present) {
      map['at'] = Variable<double>(at.value);
    }
    if (words.present) {
      map['words'] = Variable<String>(words.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('meeting: $meeting, ')
          ..write('at: $at, ')
          ..write('words: $words, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }
}

class $ChoicesTable extends Choices with TableInfo<$ChoicesTable, Choice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>('name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>('value', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'choices';
  @override
  VerificationContext validateIntegrity(Insertable<Choice> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  Choice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Choice(
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $ChoicesTable createAlias(String alias) {
    return $ChoicesTable(attachedDatabase, alias);
  }
}

class Choice extends DataClass implements Insertable<Choice> {
  final String name;
  final String value;
  const Choice({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  ChoicesCompanion toCompanion(bool nullToAbsent) {
    return ChoicesCompanion(name: Value(name), value: Value(value));
  }

  factory Choice.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Choice(name: serializer.fromJson<String>(json['name']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'name': serializer.toJson<String>(name), 'value': serializer.toJson<String>(value)};
  }

  Choice copyWith({String? name, String? value}) => Choice(name: name ?? this.name, value: value ?? this.value);
  Choice copyWithCompanion(ChoicesCompanion data) {
    return Choice(name: data.name.present ? data.name.value : this.name, value: data.value.present ? data.value.value : this.value);
  }

  @override
  String toString() {
    return (StringBuffer('Choice(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) => identical(this, other) || (other is Choice && other.name == this.name && other.value == this.value);
}

class ChoicesCompanion extends UpdateCompanion<Choice> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const ChoicesCompanion({this.name = const Value.absent(), this.value = const Value.absent(), this.rowid = const Value.absent()});
  ChoicesCompanion.insert({required String name, required String value, this.rowid = const Value.absent()}) : name = Value(name), value = Value(value);
  static Insertable<Choice> custom({Expression<String>? name, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({if (name != null) 'name': name, if (value != null) 'value': value, if (rowid != null) 'rowid': rowid});
  }

  ChoicesCompanion copyWith({Value<String>? name, Value<String>? value, Value<int>? rowid}) {
    return ChoicesCompanion(name: name ?? this.name, value: value ?? this.value, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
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
    return (StringBuffer('ChoicesCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Db extends GeneratedDatabase {
  _$Db(QueryExecutor e) : super(e);
  $DbManager get managers => $DbManager(this);
  late final $MeetingsTable meetings = $MeetingsTable(this);
  late final $SaidLinesTable saidLines = $SaidLinesTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $ChoicesTable choices = $ChoicesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [meetings, saidLines, tasks, choices];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName('meetings', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('said_lines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('meetings', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('tasks', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$MeetingsTableCreateCompanionBuilder =
    MeetingsCompanion Function({
      Value<int> id,
      Value<String?> title,
      required DateTime startedAt,
      Value<double> seconds,
      required String audio,
      required Stage stage,
      Value<String?> summary,
      Value<String> peaks,
    });
typedef $$MeetingsTableUpdateCompanionBuilder =
    MeetingsCompanion Function({
      Value<int> id,
      Value<String?> title,
      Value<DateTime> startedAt,
      Value<double> seconds,
      Value<String> audio,
      Value<Stage> stage,
      Value<String?> summary,
      Value<String> peaks,
    });

final class $$MeetingsTableReferences extends BaseReferences<_$Db, $MeetingsTable, Meeting> {
  $$MeetingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SaidLinesTable, List<Said>> _saidLinesRefsTable(_$Db db) =>
      MultiTypedResultKey.fromTable(db.saidLines, aliasName: 'meetings__id__said_lines__meeting');

  $$SaidLinesTableProcessedTableManager get saidLinesRefs {
    final manager = $$SaidLinesTableTableManager($_db, $_db.saidLines).filter((f) => f.meeting.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_saidLinesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$TasksTable, List<Task>> _tasksRefsTable(_$Db db) =>
      MultiTypedResultKey.fromTable(db.tasks, aliasName: 'meetings__id__tasks__meeting');

  $$TasksTableProcessedTableManager get tasksRefs {
    final manager = $$TasksTableTableManager($_db, $_db.tasks).filter((f) => f.meeting.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tasksRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MeetingsTableFilterComposer extends Composer<_$Db, $MeetingsTable> {
  $$MeetingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get seconds => $composableBuilder(column: $table.seconds, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get audio => $composableBuilder(column: $table.audio, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Stage, Stage, int> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get summary => $composableBuilder(column: $table.summary, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get peaks => $composableBuilder(column: $table.peaks, builder: (column) => ColumnFilters(column));

  Expression<bool> saidLinesRefs(Expression<bool> Function($$SaidLinesTableFilterComposer f) f) {
    final $$SaidLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saidLines,
      getReferencedColumn: (t) => t.meeting,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) => $$SaidLinesTableFilterComposer(
        $db: $db,
        $table: $db.saidLines,
        $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
        joinBuilder: joinBuilder,
        $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
      ),
    );
    return f(composer);
  }

  Expression<bool> tasksRefs(Expression<bool> Function($$TasksTableFilterComposer f) f) {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.meeting,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) => $$TasksTableFilterComposer(
        $db: $db,
        $table: $db.tasks,
        $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
        joinBuilder: joinBuilder,
        $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
      ),
    );
    return f(composer);
  }
}

class $$MeetingsTableOrderingComposer extends Composer<_$Db, $MeetingsTable> {
  $$MeetingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get seconds => $composableBuilder(column: $table.seconds, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get audio => $composableBuilder(column: $table.audio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stage => $composableBuilder(column: $table.stage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summary => $composableBuilder(column: $table.summary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get peaks => $composableBuilder(column: $table.peaks, builder: (column) => ColumnOrderings(column));
}

class $$MeetingsTableAnnotationComposer extends Composer<_$Db, $MeetingsTable> {
  $$MeetingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<double> get seconds => $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<String> get audio => $composableBuilder(column: $table.audio, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Stage, int> get stage => $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<String> get summary => $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get peaks => $composableBuilder(column: $table.peaks, builder: (column) => column);

  Expression<T> saidLinesRefs<T extends Object>(Expression<T> Function($$SaidLinesTableAnnotationComposer a) f) {
    final $$SaidLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saidLines,
      getReferencedColumn: (t) => t.meeting,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) => $$SaidLinesTableAnnotationComposer(
        $db: $db,
        $table: $db.saidLines,
        $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
        joinBuilder: joinBuilder,
        $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
      ),
    );
    return f(composer);
  }

  Expression<T> tasksRefs<T extends Object>(Expression<T> Function($$TasksTableAnnotationComposer a) f) {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.meeting,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) => $$TasksTableAnnotationComposer(
        $db: $db,
        $table: $db.tasks,
        $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
        joinBuilder: joinBuilder,
        $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
      ),
    );
    return f(composer);
  }
}

class $$MeetingsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $MeetingsTable,
          Meeting,
          $$MeetingsTableFilterComposer,
          $$MeetingsTableOrderingComposer,
          $$MeetingsTableAnnotationComposer,
          $$MeetingsTableCreateCompanionBuilder,
          $$MeetingsTableUpdateCompanionBuilder,
          (Meeting, $$MeetingsTableReferences),
          Meeting,
          PrefetchHooks Function({bool saidLinesRefs, bool tasksRefs})
        > {
  $$MeetingsTableTableManager(_$Db db, $MeetingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MeetingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MeetingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$MeetingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<double> seconds = const Value.absent(),
                Value<String> audio = const Value.absent(),
                Value<Stage> stage = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<String> peaks = const Value.absent(),
              }) => MeetingsCompanion(id: id, title: title, startedAt: startedAt, seconds: seconds, audio: audio, stage: stage, summary: summary, peaks: peaks),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> title = const Value.absent(),
                required DateTime startedAt,
                Value<double> seconds = const Value.absent(),
                required String audio,
                required Stage stage,
                Value<String?> summary = const Value.absent(),
                Value<String> peaks = const Value.absent(),
              }) => MeetingsCompanion.insert(
                id: id,
                title: title,
                startedAt: startedAt,
                seconds: seconds,
                audio: audio,
                stage: stage,
                summary: summary,
                peaks: peaks,
              ),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$MeetingsTable, Meeting>(table), $$MeetingsTableReferences(db, table, e))).toList(),
          prefetchHooksCallback: ({saidLinesRefs = false, tasksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (saidLinesRefs) db.saidLines, if (tasksRefs) db.tasks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (saidLinesRefs)
                    await $_getPrefetchedDataByColumns<Meeting, $MeetingsTable, Said, $SaidLinesTable>(
                      currentTable: table,
                      referencedTable: $$MeetingsTableReferences._saidLinesRefsTable(db),
                      managerFromTypedResult: (p0) => $$MeetingsTableReferences(db, table, p0).saidLinesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'meeting',
                      typedResults: items,
                    ),
                  if (tasksRefs)
                    await $_getPrefetchedDataByColumns<Meeting, $MeetingsTable, Task, $TasksTable>(
                      currentTable: table,
                      referencedTable: $$MeetingsTableReferences._tasksRefsTable(db),
                      managerFromTypedResult: (p0) => $$MeetingsTableReferences(db, table, p0).tasksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'meeting',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MeetingsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $MeetingsTable,
      Meeting,
      $$MeetingsTableFilterComposer,
      $$MeetingsTableOrderingComposer,
      $$MeetingsTableAnnotationComposer,
      $$MeetingsTableCreateCompanionBuilder,
      $$MeetingsTableUpdateCompanionBuilder,
      (Meeting, $$MeetingsTableReferences),
      Meeting,
      PrefetchHooks Function({bool saidLinesRefs, bool tasksRefs})
    >;
typedef $$SaidLinesTableCreateCompanionBuilder =
    SaidLinesCompanion Function({Value<int> id, required int meeting, required double start, required double end, required String words});
typedef $$SaidLinesTableUpdateCompanionBuilder =
    SaidLinesCompanion Function({Value<int> id, Value<int> meeting, Value<double> start, Value<double> end, Value<String> words});

final class $$SaidLinesTableReferences extends BaseReferences<_$Db, $SaidLinesTable, Said> {
  $$SaidLinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MeetingsTable _meetingTable(_$Db db) => db.meetings.createAlias('said_lines__meeting__meetings__id');

  $$MeetingsTableProcessedTableManager get meeting {
    final $_column = $_itemColumn<int>('meeting')!;

    final manager = $$MeetingsTableTableManager($_db, $_db.meetings).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_meetingTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SaidLinesTableFilterComposer extends Composer<_$Db, $SaidLinesTable> {
  $$SaidLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get start => $composableBuilder(column: $table.start, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get end => $composableBuilder(column: $table.end, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get words => $composableBuilder(column: $table.words, builder: (column) => ColumnFilters(column));

  $$MeetingsTableFilterComposer get meeting {
    final $$MeetingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meeting,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) => $$MeetingsTableFilterComposer(
        $db: $db,
        $table: $db.meetings,
        $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
        joinBuilder: joinBuilder,
        $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
      ),
    );
    return composer;
  }
}

class $$SaidLinesTableOrderingComposer extends Composer<_$Db, $SaidLinesTable> {
  $$SaidLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get start => $composableBuilder(column: $table.start, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get end => $composableBuilder(column: $table.end, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get words => $composableBuilder(column: $table.words, builder: (column) => ColumnOrderings(column));

  $$MeetingsTableOrderingComposer get meeting {
    final $$MeetingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meeting,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) => $$MeetingsTableOrderingComposer(
        $db: $db,
        $table: $db.meetings,
        $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
        joinBuilder: joinBuilder,
        $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
      ),
    );
    return composer;
  }
}

class $$SaidLinesTableAnnotationComposer extends Composer<_$Db, $SaidLinesTable> {
  $$SaidLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get start => $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<double> get end => $composableBuilder(column: $table.end, builder: (column) => column);

  GeneratedColumn<String> get words => $composableBuilder(column: $table.words, builder: (column) => column);

  $$MeetingsTableAnnotationComposer get meeting {
    final $$MeetingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meeting,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) => $$MeetingsTableAnnotationComposer(
        $db: $db,
        $table: $db.meetings,
        $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
        joinBuilder: joinBuilder,
        $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
      ),
    );
    return composer;
  }
}

class $$SaidLinesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $SaidLinesTable,
          Said,
          $$SaidLinesTableFilterComposer,
          $$SaidLinesTableOrderingComposer,
          $$SaidLinesTableAnnotationComposer,
          $$SaidLinesTableCreateCompanionBuilder,
          $$SaidLinesTableUpdateCompanionBuilder,
          (Said, $$SaidLinesTableReferences),
          Said,
          PrefetchHooks Function({bool meeting})
        > {
  $$SaidLinesTableTableManager(_$Db db, $SaidLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SaidLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SaidLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SaidLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> meeting = const Value.absent(),
                Value<double> start = const Value.absent(),
                Value<double> end = const Value.absent(),
                Value<String> words = const Value.absent(),
              }) => SaidLinesCompanion(id: id, meeting: meeting, start: start, end: end, words: words),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required int meeting, required double start, required double end, required String words}) =>
                  SaidLinesCompanion.insert(id: id, meeting: meeting, start: start, end: end, words: words),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$SaidLinesTable, Said>(table), $$SaidLinesTableReferences(db, table, e))).toList(),
          prefetchHooksCallback: ({meeting = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <T extends TableManagerState<dynamic, dynamic, dynamic, dynamic, dynamic, dynamic, dynamic, dynamic, dynamic, dynamic, dynamic>>(state) {
                    if (meeting) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.meeting,
                                referencedTable: $$SaidLinesTableReferences._meetingTable(db),
                                referencedColumn: $$SaidLinesTableReferences._meetingTable(db).id,
                              )
                              as T;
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

typedef $$SaidLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $SaidLinesTable,
      Said,
      $$SaidLinesTableFilterComposer,
      $$SaidLinesTableOrderingComposer,
      $$SaidLinesTableAnnotationComposer,
      $$SaidLinesTableCreateCompanionBuilder,
      $$SaidLinesTableUpdateCompanionBuilder,
      (Said, $$SaidLinesTableReferences),
      Said,
      PrefetchHooks Function({bool meeting})
    >;
typedef $$TasksTableCreateCompanionBuilder =
    TasksCompanion Function({Value<int> id, required int meeting, required double at, required String words, Value<bool> done});
typedef $$TasksTableUpdateCompanionBuilder =
    TasksCompanion Function({Value<int> id, Value<int> meeting, Value<double> at, Value<String> words, Value<bool> done});

final class $$TasksTableReferences extends BaseReferences<_$Db, $TasksTable, Task> {
  $$TasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MeetingsTable _meetingTable(_$Db db) => db.meetings.createAlias('tasks__meeting__meetings__id');

  $$MeetingsTableProcessedTableManager get meeting {
    final $_column = $_itemColumn<int>('meeting')!;

    final manager = $$MeetingsTableTableManager($_db, $_db.meetings).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_meetingTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$TasksTableFilterComposer extends Composer<_$Db, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get words => $composableBuilder(column: $table.words, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get done => $composableBuilder(column: $table.done, builder: (column) => ColumnFilters(column));

  $$MeetingsTableFilterComposer get meeting {
    final $$MeetingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meeting,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) => $$MeetingsTableFilterComposer(
        $db: $db,
        $table: $db.meetings,
        $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
        joinBuilder: joinBuilder,
        $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
      ),
    );
    return composer;
  }
}

class $$TasksTableOrderingComposer extends Composer<_$Db, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get words => $composableBuilder(column: $table.words, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get done => $composableBuilder(column: $table.done, builder: (column) => ColumnOrderings(column));

  $$MeetingsTableOrderingComposer get meeting {
    final $$MeetingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meeting,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) => $$MeetingsTableOrderingComposer(
        $db: $db,
        $table: $db.meetings,
        $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
        joinBuilder: joinBuilder,
        $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
      ),
    );
    return composer;
  }
}

class $$TasksTableAnnotationComposer extends Composer<_$Db, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get at => $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get words => $composableBuilder(column: $table.words, builder: (column) => column);

  GeneratedColumn<bool> get done => $composableBuilder(column: $table.done, builder: (column) => column);

  $$MeetingsTableAnnotationComposer get meeting {
    final $$MeetingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meeting,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) => $$MeetingsTableAnnotationComposer(
        $db: $db,
        $table: $db.meetings,
        $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
        joinBuilder: joinBuilder,
        $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
      ),
    );
    return composer;
  }
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TasksTable,
          Task,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (Task, $$TasksTableReferences),
          Task,
          PrefetchHooks Function({bool meeting})
        > {
  $$TasksTableTableManager(_$Db db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> meeting = const Value.absent(),
                Value<double> at = const Value.absent(),
                Value<String> words = const Value.absent(),
                Value<bool> done = const Value.absent(),
              }) => TasksCompanion(id: id, meeting: meeting, at: at, words: words, done: done),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int meeting,
                required double at,
                required String words,
                Value<bool> done = const Value.absent(),
              }) => TasksCompanion.insert(id: id, meeting: meeting, at: at, words: words, done: done),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$TasksTable, Task>(table), $$TasksTableReferences(db, table, e))).toList(),
          prefetchHooksCallback: ({meeting = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <T extends TableManagerState<dynamic, dynamic, dynamic, dynamic, dynamic, dynamic, dynamic, dynamic, dynamic, dynamic, dynamic>>(state) {
                    if (meeting) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.meeting,
                                referencedTable: $$TasksTableReferences._meetingTable(db),
                                referencedColumn: $$TasksTableReferences._meetingTable(db).id,
                              )
                              as T;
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
      _$Db,
      $TasksTable,
      Task,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (Task, $$TasksTableReferences),
      Task,
      PrefetchHooks Function({bool meeting})
    >;
typedef $$ChoicesTableCreateCompanionBuilder = ChoicesCompanion Function({required String name, required String value, Value<int> rowid});
typedef $$ChoicesTableUpdateCompanionBuilder = ChoicesCompanion Function({Value<String> name, Value<String> value, Value<int> rowid});

class $$ChoicesTableFilterComposer extends Composer<_$Db, $ChoicesTable> {
  $$ChoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$ChoicesTableOrderingComposer extends Composer<_$Db, $ChoicesTable> {
  $$ChoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$ChoicesTableAnnotationComposer extends Composer<_$Db, $ChoicesTable> {
  $$ChoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$ChoicesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $ChoicesTable,
          Choice,
          $$ChoicesTableFilterComposer,
          $$ChoicesTableOrderingComposer,
          $$ChoicesTableAnnotationComposer,
          $$ChoicesTableCreateCompanionBuilder,
          $$ChoicesTableUpdateCompanionBuilder,
          (Choice, BaseReferences<_$Db, $ChoicesTable, Choice>),
          Choice,
          PrefetchHooks Function()
        > {
  $$ChoicesTableTableManager(_$Db db, $ChoicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ChoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ChoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ChoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({Value<String> name = const Value.absent(), Value<String> value = const Value.absent(), Value<int> rowid = const Value.absent()}) =>
                  ChoicesCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback: ({required String name, required String value, Value<int> rowid = const Value.absent()}) =>
              ChoicesCompanion.insert(name: name, value: value, rowid: rowid),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$ChoicesTable, Choice>(table), BaseReferences<_$Db, $ChoicesTable, Choice>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $ChoicesTable,
      Choice,
      $$ChoicesTableFilterComposer,
      $$ChoicesTableOrderingComposer,
      $$ChoicesTableAnnotationComposer,
      $$ChoicesTableCreateCompanionBuilder,
      $$ChoicesTableUpdateCompanionBuilder,
      (Choice, BaseReferences<_$Db, $ChoicesTable, Choice>),
      Choice,
      PrefetchHooks Function()
    >;

class $DbManager {
  final _$Db _db;
  $DbManager(this._db);
  $$MeetingsTableTableManager get meetings => $$MeetingsTableTableManager(_db, _db.meetings);
  $$SaidLinesTableTableManager get saidLines => $$SaidLinesTableTableManager(_db, _db.saidLines);
  $$TasksTableTableManager get tasks => $$TasksTableTableManager(_db, _db.tasks);
  $$ChoicesTableTableManager get choices => $$ChoicesTableTableManager(_db, _db.choices);
}
