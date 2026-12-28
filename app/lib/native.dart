import 'package:flutter/services.dart';

/// Everything the Android side does for us.
class Native {
  static const _m = MethodChannel('kiroku/native');
  static final Stream<Map<Object?, Object?>> events = const EventChannel(
    'kiroku/events',
  ).receiveBroadcastStream().map((e) => e as Map<Object?, Object?>).asBroadcastStream();

  static Future<String> folder() async => (await _m.invokeMethod<String>('folder'))!;
  static Future<bool> askForMic() async => await _m.invokeMethod<bool>('askForMic') ?? false;
  static Future<void> record(String path, String title, String text) => _m.invokeMethod('record', {'path': path, 'title': title, 'text': text});
  static Future<void> stop() => _m.invokeMethod('stop');

  /// The file being recorded right now, if any.
  static Future<String?> recording() => _m.invokeMethod<String>('recording');
  static Future<void> stayAwake(bool on, [String title = '']) => _m.invokeMethod('stayAwake', {'on': on, 'title': title});
  static Future<String> download(String url, String path, int size, String sha256) async =>
      (await _m.invokeMethod<String>('download', {'url': url, 'path': path, 'size': size, 'sha256': sha256}))!;
  static Future<void> pauseDownload() => _m.invokeMethod('pauseDownload');
  static Future<bool> llmLoad(String path) async => await _m.invokeMethod<bool>('llmLoad', {'path': path}) ?? false;
  static Future<String?> llmAsk(String prompt, int max, {String stop = '\n'}) =>
      _m.invokeMethod<String>('llmAsk', {'prompt': prompt, 'max': max, 'stop': stop});
  static Future<void> llmFree() => _m.invokeMethod('llmFree');
  static Future<void> share(String text) => _m.invokeMethod('share', {'text': text});
  static Future<({double seconds, String name})?> pickAudio(String path) async {
    final r = await _m.invokeMapMethod<String, Object?>('pickAudio', {'path': path});
    return r == null ? null : (seconds: (r['seconds'] as num).toDouble(), name: r['name'] as String);
  }
}
