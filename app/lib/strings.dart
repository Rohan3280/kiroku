import 'package:flutter/widgets.dart';

/// Every word the app shows, in English and Japanese.
class S {
  const S(this.ja);
  final bool ja;
  static S of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<Words>()!.s;
  String _(String en, String jp) => ja ? jp : en;

  String get record => _('Record a meeting', '会議を録音する');
  String get openFile => _('Open an audio file', '音声ファイルを開く');
  String get opening => _('Opening the file', 'ファイルを読み込んでいます');
  String get cantOpen => _('This file has no audio Kiroku can read. Try an MP3, M4A or WAV.', 'この音声は読み込めません。MP3、M4A、WAVをお試しください。');
  String get empty => _('No meetings yet. Press record and leave your phone on the table.', 'まだ会議がありません。録音を押して、スマホを机に置いてください。');
  String todo(int n) => _('$n to do', 'やること $n件');
  String get allDone => _('All done', 'すべて完了');

  String get stays => _('Your meetings stay on this phone', '会議の記録は、このスマホの中だけに');
  String get needs => _(
    'Kiroku needs its speech and summary models once. After that it works without internet, even in airplane mode.',
    '音声認識と要約のモデルを最初に一度だけダウンロードします。その後は機内モードでも使えます。',
  );
  String get speech => _('Speech', '音声認識');
  String get summaryModel => _('Summary', '要約');
  String get download => _('Download 1.3 GB', '1.3 GBをダウンロード');
  String get pause => _('Pause download', '一時停止');
  String get resume => _('Continue download', 'ダウンロードを再開');
  String get noNet => _('The connection dropped. What you have so far is saved.', '接続が切れました。途中までのデータは保存されています。');
  String get damaged => _('A file arrived damaged and was removed. Please download it again.', 'ファイルが壊れていたため削除しました。もう一度ダウンロードしてください。');
  String part(String a, String b) => _('$a of $b', '$b中 $a');

  String get recording => _('Recording. You can lock your phone, it keeps going.', '録音中です。\n画面をロックしても続きます。');
  String get nothingLeaves => _('Nothing leaves this phone', 'データは外に送信されません');
  String get stop => _('Stop recording', '録音を終える');
  String get noMic =>
      _('Kiroku needs the microphone to record. You can allow it in Android settings, under Apps.', '録音にはマイクの許可が必要です。Androidの設定の「アプリ」から許可できます。');
  String get micFailed => _('The microphone stopped, perhaps because another app is using it.', 'マイクが止まりました。ほかのアプリが使っている可能性があります。');

  String get waiting => _('Waiting for its turn', '順番を待っています');
  String get writing => _('Writing down what was said', '文字に起こしています');
  String get wording => _('Finding to-dos and writing the summary', 'やることと要約をまとめています');
  String get canLeave => _('You can use other apps. The summary and to-dos come next.', 'ほかのアプリを使っても大丈夫です。このあと要約とやることが出ます。');
  String get failed => _('This recording could not be written up.', '文字起こしができませんでした。');
  String get again => _('Try again', 'もう一度試す');
  String get nobody => _('No speech was found in this recording.', 'この録音から話し声が見つかりませんでした。');
  String get working => _('Writing up a meeting', '会議をまとめています');

  String get light => _('Secure and featherlight', '安全・軽やか');
  String get secure => _('Secure', '安全');
  String get secureWhy => _('Your meeting is written up on this phone. It never goes to a server.', '会議はこのスマホの中でまとめるため、サーバーには送られません。');
  String get lowMemory => _('Low memory', '省メモリ');
  String get lowMemoryWhy => _(
    'The summary model keeps its working memory in 8 bits instead of 16, so it needs 102 MB, not 192.',
    '要約モデルの作業メモリを16ビットではなく8ビットで持つので、192 MBが102 MBで済みます。',
  );

  String get play => _('Play', '再生');
  String get pausePlay => _('Pause', '一時停止');
  String get back => _('Back', '戻る');
  String get more => _('More', 'その他');
  String get rename => _('Rename', '名前を変更');
  String get share => _('Share as text', 'テキストで共有');
  String get delete => _('Delete', '削除');
  String get deleteAsk => _('Delete this meeting and its audio? This can\'t be undone.', 'この会議と音声を削除しますか？元に戻せません。');
  String get keep => _('Keep it', '残す');
  String get save => _('Save', '保存');
  String get fixTodo => _('Fix this to-do', 'やることを直す');
  String get fixLine => _('Fix this line', 'この行を直す');
  String get todos => _('To do', 'やること');
  String get done => _('Done', '完了');
  String get notDone => _('Not done', '未完了');

  static const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const _months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  String clock(DateTime d) => '${d.hour}:${'${d.minute}'.padLeft(2, '0')}';
  String day(DateTime d) => ja ? '${d.month}月${d.day}日（${'月火水木金土日'[d.weekday - 1]}）' : '${_days[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';
  String near(DateTime d, DateTime now) {
    final gap = DateTime(now.year, now.month, now.day).difference(DateTime(d.year, d.month, d.day)).inHours;
    final name = gap < 12 ? _('Today', '今日') : (gap < 36 ? _('Yesterday', '昨日') : day(d));
    return '$name ${clock(d)}';
  }

  String length(double s) {
    final t = s.floor();
    if (t < 60) return _('$t s', '$t秒');
    if (t < 600) return _('${t ~/ 60} min ${t % 60} s', '${t ~/ 60}分${t % 60}秒');
    return _('${t ~/ 60} min', '${t ~/ 60}分');
  }

  String untitled(DateTime d) => ja ? '${d.month}月${d.day}日 ${clock(d)}' : '${d.day} ${_months[d.month - 1].substring(0, 3)}, ${clock(d)}';
}

String stamp(double s) {
  final t = s.floor(), h = t ~/ 3600;
  final rest = '${t % 3600 ~/ 60}'.padLeft(h > 0 ? 2 : 1, '0');
  return '${h > 0 ? '$h:' : ''}$rest:${'${t % 60}'.padLeft(2, '0')}';
}

class Words extends InheritedWidget {
  const Words({super.key, required this.s, required super.child});
  final S s;
  @override
  bool updateShouldNotify(Words old) => old.s.ja != s.ja;
}
