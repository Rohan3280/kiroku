import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../text/sentences.dart';

part 'db.g.dart';

/// How far a meeting has got.
enum Stage { recording, waiting, hearing, wording, done, failed }

class Meetings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  RealColumn get seconds => real().withDefault(const Constant(0))();
  TextColumn get audio => text()();
  IntColumn get stage => intEnum<Stage>()();
  TextColumn get summary => text().nullable()();
  TextColumn get peaks => text().withDefault(const Constant(''))();
}

@DataClassName('Said')
class SaidLines extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get meeting => integer().references(Meetings, #id, onDelete: KeyAction.cascade)();
  RealColumn get start => real()();
  RealColumn get end => real()();
  TextColumn get words => text()();
}

@DataClassName('Task')
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get meeting => integer().references(Meetings, #id, onDelete: KeyAction.cascade)();
  RealColumn get at => real()();
  TextColumn get words => text()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
}

/// Small choices, such as the app language.
class Choices extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {name};
}

typedef MeetingRow = ({Meeting meeting, int open, int total});

@DriftDatabase(tables: [Meetings, SaidLines, Tasks, Choices])
class Db extends _$Db {
  Db(super.e);
  Db.file(String folder) : super(NativeDatabase.createInBackground(File('$folder/kiroku.db')));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'));

  Stream<List<MeetingRow>> watchMeetings() {
    final total = tasks.id.count();
    final open = tasks.id.count(filter: tasks.done.not());
    final q = select(meetings).join([leftOuterJoin(tasks, tasks.meeting.equalsExp(meetings.id), useColumns: false)])
      ..addColumns([total, open])
      ..groupBy([meetings.id])
      ..orderBy([OrderingTerm.desc(meetings.startedAt)]);
    return q.watch().map((rows) => [for (final r in rows) (meeting: r.readTable(meetings), open: r.read(open) ?? 0, total: r.read(total) ?? 0)]);
  }

  Stream<Meeting?> watchMeeting(int id) => (select(meetings)..where((m) => m.id.equals(id))).watchSingleOrNull();
  Stream<List<Said>> watchLines(int id) =>
      (select(saidLines)
            ..where((l) => l.meeting.equals(id))
            ..orderBy([(l) => OrderingTerm.asc(l.start), (l) => OrderingTerm.asc(l.id)]))
          .watch();
  Stream<List<Task>> watchTasks(int id) =>
      (select(tasks)
            ..where((t) => t.meeting.equals(id))
            ..orderBy([(t) => OrderingTerm.asc(t.at), (t) => OrderingTerm.asc(t.id)]))
          .watch();

  Future<int> addMeeting(String audio, DateTime at, Stage stage, {String? title}) =>
      into(meetings).insert(MeetingsCompanion.insert(audio: audio, startedAt: at, stage: stage, title: Value(title)));

  Future<void> change(int id, MeetingsCompanion to) => (update(meetings)..where((m) => m.id.equals(id))).write(to);

  Future<void> addLines(int id, List<Line> lines) =>
      batch((b) => b.insertAll(saidLines, [for (final l in lines) SaidLinesCompanion.insert(meeting: id, start: l.start, end: l.end, words: l.text)]));

  /// Clears what was written up, so an interrupted meeting can start again.
  Future<void> clearText(int id) => transaction(() async {
    await (delete(saidLines)..where((l) => l.meeting.equals(id))).go();
    await (delete(tasks)..where((t) => t.meeting.equals(id))).go();
  });

  Future<void> removeMeeting(Meeting m) async {
    await (delete(meetings)..where((x) => x.id.equals(m.id))).go();
    final f = File(m.audio);
    if (f.existsSync()) f.deleteSync();
  }

  Future<String?> choice(String name) async => (await (select(choices)..where((c) => c.name.equals(name))).getSingleOrNull())?.value;
  Future<void> choose(String name, String value) => into(choices).insertOnConflictUpdate(ChoicesCompanion.insert(name: name, value: value));
}
