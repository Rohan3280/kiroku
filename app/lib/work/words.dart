import '../text/todos.dart';

// The two jobs the language model has. It is small, so each prompt is a few
// examples followed by one short question.

const _short = [
  ('請求書はどうしますか 木村さんが月曜までに送ります', '請求書を送る'),
  ('会場には私が明日電話します', '会場に電話する'),
  ('契約書は法務の森さんが確認してください', '契約書を確認する'),
  ('看板を直したいです石井さんお願いできますか はい十日までに直します', '看板を直す'),
  ('林さんに新しい価格をメールします 今週中に送ります', '林さんに新しい価格をメールする'),
];

const _sum = [
  ('昨日の売上は五十万円でした\n目標より良かったです\nでは値段はこのままにします', '売上は五十万円で目標を上回り、値段は変えないことになった。'),
  ('新しい店の場所を決めたいです\n駅前は家賃が高いですね\nでは公園の近くにしましょう\n工事は三月から始めます', '新しい店は公園の近くに決まり、工事は三月から始まる。'),
];

String todoPrompt(String said) => '発言を短い作業名にします。名前と期限は書きません。\n\n${[for (final (a, b) in _short) '発言：$a\n作業：$b\n\n'].join()}発言：$said\n作業：';

String summaryPrompt(String text) =>
    '会議の文字起こしを一文か二文で要約します。書かれていないことは足しません。\n\n${[for (final (a, b) in _sum) '文字起こし：\n$a\n要約：$b\n\n'].join()}文字起こし：\n$text\n要約：';

bool _heavy(int c) => (c >= 0x4e00 && c <= 0x9fff) || (c >= 0x30a1 && c <= 0x30fa);

/// How much of [text]'s kanji and katakana was really said in [said].
double overlap(String text, String said) {
  final t = text.runes.where(_heavy).toList();
  if (t.isEmpty) return 0;
  final s = said.runes.toSet();
  return t.where(s.contains).length / t.length;
}

/// The finished to-do. Falls back to the spoken words if the model's wording
/// strays from them.
String wordTodo(Todo t, String? short) {
  var task = (short ?? '').trim().replaceAll(RegExp('[。．]\$'), '');
  final who = t.who;
  if (who != null) task = task.replaceFirst(RegExp('^${RegExp.escape(who)}[がはに]'), '');
  if (task.length < 3 || task.length > 40 || overlap(task, t.said) < .8) return t.own;
  var due = t.due ?? '';
  if (due.endsWith('まで') || (RegExp('[日末時頭]\$').hasMatch(due) && !RegExp('(?:今|明|本|後)日\$').hasMatch(due))) due += 'に';
  final plain = due.replaceAll(RegExp('(までに|に)\$'), '');
  if (plain.isNotEmpty && task.contains(plain)) due = '';
  final name = who == null || task.contains(who) ? '' : '（$who）';
  return '$due$task$name';
}

/// A summary is shown only if it looks like Japanese made from this meeting.
String? checkSummary(String? s, String said) {
  final t = (s ?? '').trim();
  if (t.length < 8 || t.length > 260 || RegExp('[A-Za-z]{4,}').allMatches(t).any((m) => !said.contains(m[0]!))) return null;
  return overlap(t, said) < .6 ? null : t;
}

/// Groups lines into parts small enough for the model.
List<String> parts(Iterable<String> lines, {int most = 700}) {
  final out = <String>[];
  var now = StringBuffer();
  for (final l in lines) {
    if (now.length + l.length > most && now.isNotEmpty) {
      out.add('$now'.trim());
      now = StringBuffer();
    }
    now.writeln(l);
  }
  if ('$now'.trim().isNotEmpty) out.add('$now'.trim());
  return out;
}
