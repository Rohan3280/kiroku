import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../data/db.dart';
import '../native.dart';
import '../text/sentences.dart';
import '../text/todos.dart';
import 'hear.dart';
import 'models.dart';
import 'words.dart';

/// Writes up waiting meetings, one at a time.
class Desk {
  Desk(this.db, this.folder);
  final Db db;
  final String folder;

  /// How much of the current meeting has been heard, by meeting id.
  final progress = ValueNotifier<(int, double)?>(null);
  bool _busy = false;
  String notice = 'Kiroku';

  Future<void> run() async {
    if (_busy || !modelsReady(folder)) return;
    _busy = true;
    try {
      while (true) {
        final next =
            await (db.select(db.meetings)
                  ..where((m) => m.stage.isInValues([Stage.waiting, Stage.hearing, Stage.wording]))
                  ..orderBy([(m) => OrderingTerm.desc(m.startedAt)])
                  ..limit(1))
                .getSingleOrNull();
        if (next == null) break;
        await Native.stayAwake(true, notice);
        try {
          await _write(next);
        } catch (e, s) {
          debugPrint('write-up failed: $e\n$s');
          await db.change(next.id, const MeetingsCompanion(stage: Value(Stage.failed)));
        }
      }
    } finally {
      _busy = false;
      progress.value = null;
      await Native.llmFree();
      await Native.stayAwake(false);
    }
  }

  Future<void> _write(Meeting m) async {
    final watch = Stopwatch()..start();
    await db.clearText(m.id);
    await db.change(m.id, const MeetingsCompanion(stage: Value(Stage.hearing), summary: Value(null)));
    progress.value = (m.id, 0);
    await Native.llmFree(); // both models at once would need 2.4 GB
    final lines = <Line>[];
    await for (final h in hear(m.audio, folder)) {
      switch (h) {
        case HeardPeaks(:final peaks):
          await db.change(m.id, MeetingsCompanion(peaks: Value(peaks.map((p) => p.toStringAsFixed(2)).join(','))));
        case HeardLines(lines: final more, :final share):
          lines.addAll(more);
          await db.addLines(m.id, more);
          progress.value = (m.id, share);
      }
    }
    debugPrint('KIROKU heard ${m.seconds.toStringAsFixed(1)}s of audio in ${watch.elapsedMilliseconds} ms');
    if (await _gone(m.id)) return;
    progress.value = (m.id, 0);
    await db.change(m.id, const MeetingsCompanion(stage: Value(Stage.wording)));

    watch.reset();
    final ready = lines.isNotEmpty && await Native.llmLoad(summaryFiles.first.path(folder));
    debugPrint('KIROKU model ready=$ready in ${watch.elapsedMilliseconds} ms');
    watch.reset();
    final found = findTodos(lines);
    for (final (i, t) in found.indexed) {
      progress.value = (m.id, (i + .5) / (found.length + 2));
      final words = wordTodo(t, ready ? await Native.llmAsk(todoPrompt(t.said), 40) : null);
      if (await _gone(m.id)) return;
      await db.into(db.tasks).insert(TasksCompanion.insert(meeting: m.id, at: lines[t.line].start, words: words));
    }
    debugPrint('KIROKU ${found.length} to-dos in ${watch.elapsedMilliseconds} ms');
    watch.reset();
    progress.value = (m.id, (found.length + .5) / (found.length + 2));
    final summary = ready ? await _summary(lines, found) : null;
    debugPrint('KIROKU summary in ${watch.elapsedMilliseconds} ms');
    await db.change(m.id, MeetingsCompanion(stage: const Value(Stage.done), summary: Value(summary)));
  }

  /// To-dos have their own list, and the model mixes up names, so their lines
  /// are left out here.
  Future<String?> _summary(List<Line> lines, List<Todo> found) async {
    final skip = {for (final t in found) ...t.lines};
    final rest = [
      for (final (i, l) in lines.indexed)
        if (!skip.contains(i) && l.text.length > 6) l.text,
    ];
    var texts = parts(rest);
    if (texts.isEmpty) return null;
    final said = lines.map((l) => l.text).join();
    // A long meeting is summed up part by part, then the parts are.
    while (true) {
      final got = <String>[];
      for (final t in texts) {
        final s = checkSummary(await Native.llmAsk(summaryPrompt(t), 110), said);
        if (s != null) got.add(s);
      }
      if (got.length <= 2) return got.isEmpty ? null : got.join('\n');
      final fewer = parts(got);
      if (fewer.length >= texts.length) return got.take(3).join('\n');
      texts = fewer;
    }
  }

  Future<bool> _gone(int id) async => await (db.select(db.meetings)..where((m) => m.id.equals(id))).getSingleOrNull() == null;
}
