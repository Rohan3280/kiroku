import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const rate = 16000;
const _frame = 480; // 30 ms
const _header = 44;

/// Reads part of a 16 kHz mono 16-bit WAV as numbers between -1 and 1.
Float32List readWav(RandomAccessFile f, int from, int to) {
  f.setPositionSync(_header + from * 2);
  final b = f.readSync((to - from) * 2);
  final d = ByteData.sublistView(b);
  final out = Float32List(b.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = d.getInt16(i * 2, Endian.little) / 32768;
  }
  return out;
}

int samplesIn(RandomAccessFile f) => max(0, (f.lengthSync() - _header) ~/ 2);

/// Loudness of every 30 ms, in decibels.
Float64List loudness(RandomAccessFile f) {
  final n = samplesIn(f) ~/ _frame;
  final db = Float64List(n);
  const step = 2000; // one minute at a time, so a long meeting needs little memory
  for (var a = 0; a < n; a += step) {
    final count = min(step, n - a);
    final s = readWav(f, a * _frame, (a + count) * _frame);
    for (var i = 0; i < count; i++) {
      var e = 0.0;
      for (var j = i * _frame; j < (i + 1) * _frame; j++) {
        e += s[j] * s[j];
      }
      db[a + i] = 20 * log(sqrt(e / _frame) + 1e-6) / ln10;
    }
  }
  return db;
}

/// Cuts the recording in the middle of pauses, into pieces of 3 to 20 seconds.
/// The speech model drops words when a long clip has pauses inside it. Pieces
/// with no sound above the pauses are left out: given silence, the model makes
/// up words. Quiet speech is kept.
List<(int, int)> cutAtPauses(Float64List db, int samples, {double pause = 0.6, double least = 3, double most = 20}) {
  if (db.length < 2) return [(0, samples)];
  final sorted = Float64List.fromList(db)..sort();
  double at(double q) => sorted[((sorted.length - 1) * q).round()];
  if (at(.95) - at(.05) < 6) return []; // one steady hum, nobody spoke
  final quiet = at(.05) + (at(.90) - at(.05)) * .3;
  final out = <(int, int)>[];
  var s = 0, still = 0;
  for (var i = 0; i < db.length; i++) {
    still = db[i] < quiet ? still + 1 : 0;
    int? c;
    if (still * .03 >= pause && (i - s) * .03 >= least) {
      c = i - still ~/ 2;
      still = 0;
    } else if ((i - s) * .03 >= most) {
      // No pause for too long: cut at the quietest moment of the second half.
      c = s + (i - s) ~/ 2;
      for (var j = c; j < i; j++) {
        if (db[j] < db[c!]) c = j;
      }
    }
    if (c != null && c > s) {
      out.add((s * _frame, c * _frame));
      s = c;
    }
  }
  out.add((s * _frame, samples));
  // 90 ms above the pauses counts as sound. No voice is as faint as -65 dB.
  return [
    for (final (a, b) in out)
      if (db.sublist(a ~/ _frame, min(db.length, (b / _frame).ceil())).where((v) => v >= max(quiet, -65)).length >= 3) (a, b),
  ];
}

/// [count] bar heights between 0 and 1 for the waveform.
List<double> peaksOf(Float64List db, int count) {
  if (db.isEmpty) return List.filled(count, 0);
  final v = [
    for (var i = 0; i < count; i++)
      () {
        final a = i * db.length ~/ count, b = max(a + 1, (i + 1) * db.length ~/ count);
        var m = 0.0;
        for (var j = a; j < min(b, db.length); j++) {
          m += pow(10, db[j] / 20);
        }
        return m / (b - a);
      }(),
  ];
  final top = max(.004, v.reduce(max)); // keeps a silent recording flat
  return [for (final x in v) pow(x / top, .7).toDouble()];
}

/// Length of a recording, even if its header was never finished.
double secondsIn(String path) {
  final f = File(path);
  return f.existsSync() ? max(0, f.lengthSync() - _header) / 2 / rate : 0;
}
