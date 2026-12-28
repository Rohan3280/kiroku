// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiroku/text/sentences.dart';
import 'package:kiroku/text/todos.dart';

/// Scores the rules on made-up meetings, in two ways: how many to-dos are found
/// at the right moment, and how many also have the right person, deadline and
/// topic. A false alarm is an entry that belongs to no to-do.
/// Run with SHOW=1 to see every miss.
void main() {
  final show = Platform.environment['SHOW'] != null;
  // The rules were written with the first four sets. They had never seen "final"
  // when it was scored, so the readme uses that score.
  for (final (set, leastFound, leastRight, mostFalse) in [
    ('more', 5, 5, 0),
    ('held', 7, 7, 0),
    ('fresh', 26, 25, 0),
    ('fresh2', 26, 19, 0),
    ('final', 28, 16, 10),
  ]) {
    test('finds the to-dos in "$set"', () {
      var total = 0, found = 0, right = 0, wrong = 0;
      for (final m in jsonDecode(File('../tools/meeting/$set.json').readAsStringSync()) as List) {
        final spoken = (m['lines'] as List).cast<String>();
        // Through the app's own splitter, as in a real recording. Line 3 starts at 300 s.
        final lines = [
          for (final (i, t) in spoken.indexed)
            ...splitSentences(t.split(''), [for (var c = 0; c < t.length; c++) c.toDouble()], i * 100, i * 100 + t.length * 1.0),
        ];
        final got = findTodos(lines);
        int at(Todo g) => lines[g.line].start ~/ 100 + 1;
        final used = <Todo>{};
        for (final [who as String, due as String, words as List, line as int] in (m['todos'] as List).cast<List>()) {
          total++;
          bool complete(Todo g) => (g.who ?? '').contains(who) && (g.due ?? '').contains(due) && words.any((w) => g.said.contains(w as String));
          final near = got.where((g) => !used.contains(g) && (at(g) - line).abs() <= 1).toList();
          final hit = near.where(complete).firstOrNull ?? near.firstOrNull;
          if (hit == null) {
            if (show) print('MISSED ${m['name']} $line ${spoken[line - 1]}');
            continue;
          }
          used.add(hit);
          found++;
          if (complete(hit)) {
            right++;
          } else if (show) {
            print('PARTLY ${m['name']} $line ${hit.said} | ${hit.who} | ${hit.due} (should be $who, $due, $words)');
          }
        }
        for (final g in got.where((g) => !used.contains(g))) {
          wrong++;
          if (show) print('FALSE ${m['name']} ${at(g)} ${g.said} | ${g.who} | ${g.due}');
        }
      }
      print('$set: $total to-dos, $found found at the right moment, $right of them completely right, $wrong false alarms');
      expect(found, greaterThanOrEqualTo(leastFound));
      expect(right, greaterThanOrEqualTo(leastRight));
      expect(wrong, lessThanOrEqualTo(mostFalse));
    });
  }
}
