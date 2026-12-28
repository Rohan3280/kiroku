// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiroku/text/sentences.dart';
import 'package:kiroku/text/todos.dart';

/// The hardest case: nobody pauses, so the whole meeting arrives as one string
/// and only the words show where a sentence ends.
void main() {
  test('finds to-dos when nobody pauses', () {
    var right = 0, total = 0, extra = 0;
    for (final set in ['more', 'held', 'fresh']) {
      for (final m in jsonDecode(File('../tools/meeting/$set.json').readAsStringSync()) as List) {
        final text = (m['lines'] as List).cast<String>().join().split('');
        final lines = splitSentences(text, [for (var i = 0; i < text.length; i++) i * .1], 0, text.length * .1);
        if (Platform.environment['SHOW'] != null) lines.forEach(((l) => print('  ${l.text}')));
        final got = findTodos(lines), used = <Todo>{};
        for (final [who as String, due as String, words as List, _] in (m['todos'] as List).cast<List>()) {
          total++;
          final hit = got
              .where((g) => !used.contains(g) && (g.who ?? '').contains(who) && (g.due ?? '').contains(due) && words.any((w) => g.said.contains(w as String)))
              .firstOrNull;
          if (hit == null) {
            print('MISSED $who $due $words');
          } else {
            used.add(hit);
            right++;
          }
        }
        for (final g in got.where((g) => !used.contains(g))) {
          extra++;
          print('EXTRA ${g.said} | ${g.who} | ${g.due}');
        }
      }
    }
    expect(right, greaterThanOrEqualTo(30));
    print('no pauses: right $right/$total, wrong $extra');
  });
}
