import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiroku/work/cut.dart';

void main() {
  final noise = Random(1);
  Float64List db(List<(double seconds, double level)> parts) => Float64List.fromList([
    for (final (s, l) in parts)
      for (var i = 0; i < s / .03; i++) l + noise.nextDouble() * 4,
  ]);

  test('a silent recording has no pieces', () {
    final d = db([(30, -87)]);
    expect(cutAtPauses(d, d.length * 480), isEmpty);
  });

  test('faint microphone noise is not speech', () {
    final d = db([(10, -120), (5, -83), (10, -120), (5, -83)]);
    expect(cutAtPauses(d, d.length * 480), isEmpty);
  });

  test('a long silence between two people is left out, quiet speech is kept', () {
    final d = db([(5, -20), (40, -65), (5, -42), (1, -65)]);
    final cut = cutAtPauses(d, d.length * 480);
    bool heard(double t) => cut.any((p) => p.$1 <= t * rate && t * rate < p.$2);
    expect(heard(2), true);
    expect(heard(30), false);
    expect(heard(47), true);
  });

  test('no piece is longer than 20 seconds', () {
    final d = db([(70, -20), (1, -60)]);
    expect(cutAtPauses(d, d.length * 480).every((p) => p.$2 - p.$1 <= 20.1 * rate), true);
  });

  test('the test meeting keeps everything but the silence at its end', () {
    final f = File('../tools/meeting/meeting.wav').openSync();
    final cut = cutAtPauses(loudness(f), samplesIn(f));
    for (var i = 1; i < cut.length; i++) {
      expect(cut[i].$1, cut[i - 1].$2);
    }
    final rest = loudness(f).sublist(cut.last.$2 ~/ 480);
    expect(rest.length * .03, lessThan(1.5));
    expect(rest.reduce(max), lessThan(-60));
  });
}
