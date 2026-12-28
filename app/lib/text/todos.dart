import 'sentences.dart';

/// Something a person promised or was asked to do.
class Todo {
  Todo(this.line, this.said, {this.who, this.due, String? own}) : lines = {line}, own = own ?? said;
  final int line; // index of the line where it was said
  final Set<int> lines; // every line that belongs to it
  String said; // the words it came from, with an earlier line if the topic is there
  final String own; // only the line itself
  String? who;
  String? due;
  bool answered = false;
}

// Why rules and not the language model: in our tests a model small enough for a
// phone invented tasks when a meeting had none. Rules can miss a task, but they
// can only point at something that was really said.

// ---- When ----

const _n = '[0-9０-９一二三四五六七八九十]+';
final _due = RegExp(
  '(?:(?:来週|今週|再来週)の?)?[月火水木金土日]曜日?(?:の?(?:午前|午後|朝|昼|夕方)?(?:$_n時)?)|(?:来月|今月)の?(?:$_n日|末|初め|頭)|$_n月$_n日|$_n日(?![間目])|'
  '(?:今日|きょう|本日|明日|あした|明後日|あさって)の?(?:朝|お?昼|夕方|夜|午前中?|午後|$_n時|中)?|(?:今週|来週|再来週|今月|来月|年内|午前)中|(?:今週|来週)の?(?:頭|末|初め)|'
  '月末|週末|週明け|年明け|年末|(?:午前|午後)?$_n時半?|(?:朝|お?昼|夕方|夜|今週|来週|今月|来月)(?=まで)|(?:今週|来週|再来週|今月|来月)(?=あたり|いっぱい|のうち)|前の日|前日|当日',
);
final _until = RegExp('^(?:までに|まで|に)');
final _untilEnd = RegExp('(?:までに|まで|に)\$');

/// The deadline in a line, with its ending: "by Friday", not only "Friday".
/// A topic ("this month's review") or a start ("from the 1st") is no deadline.
String? _dueIn(String t, {bool atEnd = false}) {
  final all = _due.allMatches(t).where((m) => !RegExp('^(?:の(?!うち|.{1,5}まで)|から|以降|って|台|代)').hasMatch(t.substring(m.end))).toList();
  if (all.isEmpty) return null;
  final m = all.firstWhere((m) => t.startsWith('まで', m.end), orElse: () => atEnd ? all.last : all.first);
  return m.group(0)! + (_until.firstMatch(t.substring(m.end))?.group(0) ?? '');
}

// ---- Who ----

// People outside the room, who are talked about and not to.
final _outside = RegExp('^(?:業者|団体|お?客|皆|大家|農協|銀行|先方|担当|患者|職人|生徒|奥|旦那|親|警備員?|.*(?:屋|社|店|者))(?:さん|様)');
final _me = RegExp('(?:私|僕|俺|わたし|自分|こちら|うち)(?:が|は|の方で|のほうで|の方から|のほうから|から|も|で|(?=[^のにをへとま]))');

String? _personIn(String t, {required bool asked}) {
  for (final m in RegExp(name).allMatches(t)) {
    final who = m.group(0)!, rest = t.substring(m.end);
    if (_outside.hasMatch(who)) continue;
    // "Email Hayashi" is about Hayashi; "could Hayashi do it" is a request.
    if (RegExp('^(?:が|は|の方で|のほうで|の班|のところで|も)').hasMatch(rest)) return who;
    if (RegExp('^に.{0,8}(?:お願い|頼|任せ|やって)|^に.*[てで](?:もら(?:い|お|う)|いただ(?:き|こ|く))').hasMatch(rest)) return who;
    if (asked && !RegExp('^(?:に|を|と|の|から|へ|宛)').hasMatch(rest)) return who;
  }
  return null;
}

// ---- What was said ----

// Requests that are clear wherever they stand in a line.
final _ask = RegExp(
  '[てで](?:おいて|といて|いて)?(?:ください|下さい)(?!ま)|[てで](?:もらえ|いただけ|頂け|くれ)(?:ます|ません)か|'
  '(?:もらえ|いただけ|頂け)(?:る|ます|れば|たら)?と?(?:助か|うれし|嬉し|ありがた)|'
  '[てで](?:もらって|いただいて|頂いて)も?(?:いい|よろしい|大丈夫)|[てで](?:いただく|もらう)こと.{0,3}(?:でき|可能)|'
  '[てで](?:もらいたい|いただきたい|頂きたい|ほしい|欲しい)(?!って|と|そう)|お願い(?:でき(?:ます|ません|る|ない)|しても?(?:いい|よろしい|大丈夫)|したい|したく)|任せ(?:しても?|ても?|たい|ます)',
);
// Casual requests. In the middle of a line these mean something else.
final _askEnd = RegExp('(?:[てで]くれ(?:る|ない)?|[てで]もらえ(?:る|ない)|[とど]いて(?:ね|よ)?|[てで]おいて(?:ね|よ)?|頼む(?:ね|よ)?|頼める)(?:かな|か)?(?:$name)?\$');
final _please = RegExp('[をに]お願いします');
final _anyone = RegExp('(?:だれか|誰か|手が?空いた|どなたか)');
// "By six, please": a bare て is a request only next to a deadline.
final _bare = RegExp('まで.*[てで]\$');
final _greeting = RegExp('よろしく|また.{0,6}お願いします|させてください|(?:ご(?:覧|注意|確認の上))');

// "I'll see to it": a promise even without a name or a date.
final _volunteer = RegExp('(?:[てで]おき|[とど]き|[てで]み)ます(?:ね|よ|から)?\$|(?:[とど]く|[てで]おく|[てで]みる)(?:ね|よ|わ|から)\$');
final _will = RegExp('ます(?:ね|よ)?\$|予定です(?:ね|よ)?\$|ますよ.{0,12}(?:んで|ので|から)\$');
final _question = RegExp('(?:か|よね|かね|かな|っけ|の)\$');
// ます endings that report or decide instead of promising work.
final _not = RegExp(
  '(?:あり|い|でき|なり|思い|ござい|始め|始まり|終わり|終え|にし|ことにし|決定し|分かり|わかり|集まり|集合し|願い|お願いし|願いいたし|変わり|かかり|来|届き|入り|続き|続け|'
  '増え|減り|余り|見送り|やめ|使い|開き|行い|開催し|開店し|閉店し|休業し|実施し|発売し|され|られ|助かり|困り|くれ|ください|いただけ|もらえ|[てで]いき|'
  '[ぁ-ん][てで]|[てで]き|にしておき|もらっておき)ます(?:ね|よ)?\$|^(?:いや|いえ|いいえ)',
);
final _yes = RegExp('^(?:あ|え|ああ|あー|えー|では|じゃあ|じゃ)?(?:は[いー]+|ええ|うん|わかりました|分かりました|承知|かしこまり|了解|りょうかい|オッケー|いいですよ|もちろん|大丈夫です|構いません|すみません|すいません|ごめん)');
final _sorry = RegExp('^(?:あ|いや|えっと)?(?:すみません|すいません|ごめん|申し訳)|勘弁|無理');
final _refuse = RegExp('(?:んです(?:が|けど|よ|よね)?|んで|無理です?|難しいです|できません|出られません|行けません|厳しいです)\$|勘弁|無理');
// Words that open a new subject, so the line is not an answer.
final _next = RegExp('^(?:あと|それと|それから|あわせて|ついでに|もう一つ)');
final _instead = RegExp('(?:なら|でどう|ではどう|でいかが|にし)');
final _thanks = RegExp('助か|ありがと|悪いね|お願い|頼む|やってくれる');
final _byThen = RegExp('まで|と思います|いけます|できます|なります|大丈夫');
final _limit = RegExp('締め切り|締切|期限|いっぱい');

bool _heavy(int c) => (c >= 0x4e00 && c <= 0x9fff) || (c >= 0x30a1 && c <= 0x30ff);

bool _shares(String a, String b) {
  String strip(String s) => s.replaceAll(_due, '').replaceAll(RegExp(name), '').replaceAll('私', '');
  final x = strip(a).runes.where(_heavy).toSet();
  return strip(b).runes.where(_heavy).any(x.contains);
}

/// Whether a line says what the task is about: "send it by Monday" does not.
bool _hasTopic(String t) {
  final own = t.replaceAll(RegExp('(?:$name|${_due.pattern}|私|僕|俺|時間|一度|一回)は?'), '');
  return RegExp('[をは]').hasMatch(own.replaceAll(RegExp('では|には|または|はい|はー|はっきり'), '')) || own.runes.where(_heavy).length > 3;
}

/// Finds the promises and requests in a meeting.
List<Todo> findTodos(List<Line> lines) {
  final out = <Todo>[];
  Todo? refused; // still needs someone
  for (var i = 0; i < lines.length; i++) {
    final t = lines[i].text;
    final before = i == 0 ? null : lines[i - 1].text;
    final whenAsked = before != null && before.contains('いつまで');
    final due = _dueIn(t, atEnd: whenAsked || t.endsWith('になります'));
    final me = _me.hasMatch(t);
    final last = out.isEmpty ? null : out.last;
    final gap = last == null ? 99 : i - last.lines.last;

    // "Sorry, I'm away that day": nobody took the job.
    if (gap == 1 && _sorry.hasMatch(t) && _refuse.hasMatch(t)) {
      refused = out.removeLast();
      continue;
    }

    final asker = _personIn(t, asked: true);
    final polite = !_greeting.hasMatch(t);
    final ask =
        polite &&
        (_ask.hasMatch(t) || _askEnd.hasMatch(t) || (_please.hasMatch(t) && (asker != null || due != null || _anyone.hasMatch(t))) || _bare.hasMatch(t));
    final doer = ask ? asker : _personIn(t, asked: false);
    final says = !_question.hasMatch(t) && !_not.hasMatch(t);
    final promise = !ask && says && (_volunteer.hasMatch(t) || (_will.hasMatch(t) && (due != null || doer != null || me)));

    // "Thanks, Matsuo": now the volunteer has a name.
    if (last != null && gap == 1 && last.who == null && t.length < 16 && asker != null && _thanks.hasMatch(t) && !_next.hasMatch(t)) {
      last
        ..lines.add(i)
        ..who = asker;
      continue;
    }

    // An answer to the last request: "Yes, by Tuesday" is not a second task.
    if (last != null && !ask && gap <= 2 && !_next.hasMatch(t)) {
      // "By the 10th?" "A bit tight." "Then the 12th?"
      if (due != null && last.due != null && last.due!.startsWith(due.replaceAll(_untilEnd, ''))) last.lines.add(i);
      if (due != null && _instead.hasMatch(t) && !promise) {
        last
          ..lines.add(i)
          ..due = due;
        continue;
      }
      final answers = _yes.hasMatch(t) || whenAsked || (gap == 1 && due != null && !promise && _byThen.hasMatch(t));
      final same = promise && (last.due == null || due == null) && (_shares(last.said, t) || (gap == 1 && !t.contains(RegExp('[をがは]'))));
      final other = promise && last.answered && t.contains('を') && !_shares(last.said, t);
      if ((answers || same) && !other && (doer == null || last.who == null || doer == last.who)) {
        last
          ..lines.add(i)
          ..due ??= due
          ..who ??= doer
          ..answered = true;
        if (promise) last.said = '${last.said} $t';
        continue;
      }
      if (t.contains('いつまで')) {
        last.lines.add(i);
        continue;
      }
    }
    if (!ask && !promise) continue;

    // Answers and short requests lean on an earlier line for the topic. A bare
    // "right" or "not yet" has none, so look past it.
    var topic = before;
    for (var j = i - 1; j >= 0 && j >= i - 3; j--) {
      topic = lines[j].text;
      if (topic.runes.where(_heavy).length > 1 && topic.length > 6) break;
    }
    final leans = before != null && (!_hasTopic(t) || RegExp('それ|あれ|これ').hasMatch(t));
    final open = refused != null && i - refused.lines.last <= 3 ? refused : null;
    refused = null;
    // "Mori, your expenses are missing." "Sorry, I'll send them tomorrow."
    final called = before != null && !me && (ask ? before.startsWith(RegExp(name)) : _yes.hasMatch(t));
    final who = doer ?? (called ? _personIn(before, asked: true) : null);
    // "The application is due at the end of the month." "I'll send it in."
    final limit = open?.due ?? (before != null && _limit.hasMatch(before) ? _dueIn(before) : null);
    out.add(Todo(i, open != null ? '${open.said} $t' : (leans ? '$topic $t' : t), who: who, due: due ?? limit, own: t));
  }
  return out;
}
