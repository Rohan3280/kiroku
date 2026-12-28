import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiroku/text/sentences.dart';
import 'package:kiroku/text/todos.dart';

/// The spoken test meeting, exactly as the speech model heard it.
void main() {
  test('finds the three to-dos at the right moments', () {
    final lines = [
      for (final p in jsonDecode(File('../tools/meeting/pieces.json').readAsStringSync()) as List)
        ...splitSentences((p['tokens'] as List).cast(), [for (final t in p['times']) (t as num).toDouble()], p['start'], p['end']),
    ];
    for (final l in lines) {
      printOnFailure('${l.start.toStringAsFixed(1)} ${l.text}');
    }
    // ignore: avoid_print
    print([for (final l in lines) 'LINE ${l.text}'].join('\n'));
    final got = findTodos(lines);
    for (final g in got) {
      // ignore: avoid_print
      print('TODO\t${g.said}\t${g.who ?? ''}\t${g.due ?? ''}');
      // ignore: avoid_print
      print('${lines[g.line].start.toStringAsFixed(1)}s ${g.said} | ${g.who} | ${g.due}');
    }
    expect(got.map((g) => lines[g.line].start.round()), [43, 48, 70]);
  });
}
