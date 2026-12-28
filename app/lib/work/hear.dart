import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import '../text/sentences.dart';
import 'cut.dart';
import 'models.dart';

/// Progress while a recording is turned into text.
sealed class Heard {}

class HeardPeaks extends Heard {
  HeardPeaks(this.peaks);
  final List<double> peaks;
}

class HeardLines extends Heard {
  HeardLines(this.lines, this.share);
  final List<Line> lines;
  final double share; // how much of the recording is done, 0 to 1
}

/// Runs the speech model in its own isolate, so the screen stays smooth.
Stream<Heard> hear(String wav, String folder) async* {
  final port = ReceivePort();
  final worker = await Isolate.spawn(_work, (port.sendPort, wav, folder), onError: port.sendPort, onExit: port.sendPort);
  try {
    await for (final m in port) {
      if (m == null) return; // finished
      if (m is List) throw StateError('${m.first}'); // the isolate failed
      yield m as Heard;
    }
  } finally {
    worker.kill();
    port.close();
  }
}

void _work((SendPort, String, String) job) {
  final (send, wav, folder) = job;
  final f = File(wav).openSync();
  final samples = samplesIn(f);
  final db = loudness(f);
  send.send(HeardPeaks(peaksOf(db, 110)));

  sherpa.initBindings();
  String path(String n) => '$folder/models/$n';
  final model = sherpa.OfflineRecognizer(
    sherpa.OfflineRecognizerConfig(
      model: sherpa.OfflineModelConfig(
        transducer: sherpa.OfflineTransducerModelConfig(encoder: path('encoder.onnx'), decoder: path('decoder.onnx'), joiner: path('joiner.onnx')),
        tokens: path(speechFiles.first.name),
        numThreads: 2,
        debug: false,
      ),
    ),
  );
  const pad = rate * 3 ~/ 10; // 0.3 s of silence on both sides
  for (final (a, b) in cutAtPauses(db, samples)) {
    final sound = Float32List(b - a + pad * 2)..setAll(pad, readWav(f, a, b));
    final s = model.createStream()..acceptWaveform(samples: sound, sampleRate: rate);
    model.decode(s);
    final r = model.getResult(s);
    s.free();
    final times = [for (final t in r.timestamps) t < .3 ? 0.0 : t - .3];
    send.send(HeardLines(splitSentences(r.tokens, times, a / rate, b / rate), b / samples));
  }
  model.free();
  f.closeSync();
}
