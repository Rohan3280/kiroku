/// One line of the transcript: what was said and when, in seconds.
class Line {
  const Line(this.start, this.end, this.text);
  final double start;
  final double end;
  final String text;
}

// The speech model writes no punctuation, so the words must show where a
// sentence ends: at a polite verb ending, unless the next word shows that the
// sentence goes on (ですが, ますので), or at a casual ending or a name that is
// followed by a typical reply or opening word (はい, わかりました, じゃあ).
const _opening =
    '(?:は[いー]+(?!け[なる]|っ|り|る)|わかりました|分かりました|承知|かしこまり|了解|いいですよ|ええ|すみません|すいません|ありがとう|お願いします|'
    'じゃあ|それでは|では(?!な)|それ(?:と|から|は|って)|あと|まじ|よし|あ(?=[私僕俺])|(?=$name))';
const name = '(?:[一-龥々]{1,3}|[ァ-ヶー]{2,6})(?:さん|先生|くん|君|ちゃん|部長|課長|係長|主任|社長|店長)';
final _end = RegExp(
  '(?:ました|でした|ません|ます|です|ください(?!ま)|下さい(?!ま)|ましょう)(?:よね|かね|っけ|か|ね|よ)?(?!が|の|から|け|し|と|た|で|ん|か|ね|よ|って)(?:$name(?=$_opening|\$))?|'
  '(?:[どと]いて|[てで]おいて|くれる|もらえる|くれない|もらって(?:も)?いい|[どと]く|みる|だよ|だ|かな|っけ|けど|んで)(?:よね|ね|よ|かな)?(?:$name)?(?=$_opening)',
);

// "Sorry" or "understood" stays with the words after it.
final _short = RegExp('^(?:あ|ええ|は[いー]+)?(?:すみません|すいません|ごめんなさい|(?:わか|分か)りました|承知(?:いた)?しました|了解(?:です|しました)|構いません|いいですよ)\$');

/// Splits recognised pieces into sentences. [tokens] and [times] come from the
/// speech model; [offset] is where the piece starts in the recording.
List<Line> splitSentences(List<String> tokens, List<double> times, double offset, double end) {
  final text = tokens.join();
  if (text.trim().isEmpty) return const [];
  // Start time of every character.
  final at = <double>[];
  for (var i = 0; i < tokens.length; i++) {
    at.addAll(List.filled(tokens[i].length, offset + times[i]));
  }
  final cuts = [0];
  for (final m in _end.allMatches(text)) {
    if (!_short.hasMatch(text.substring(cuts.last, m.end))) cuts.add(m.end);
  }
  if (cuts.last != text.length) cuts.add(text.length);
  final out = <Line>[];
  for (var i = 0; i + 1 < cuts.length; i++) {
    final s = text.substring(cuts[i], cuts[i + 1]).trim();
    if (s.isEmpty) continue;
    out.add(Line(i == 0 ? offset : at[cuts[i]], cuts[i + 1] < at.length ? at[cuts[i + 1]] : end, s));
  }
  return out;
}
