import 'package:flutter/material.dart';

import '../strings.dart';
import 'look.dart';

Future<T?> _sheet<T>(BuildContext context, WidgetBuilder child) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.white,
  elevation: 0,
  barrierColor: const Color(0x8C241A1B),
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
  builder: (c) => SafeArea(
    child: Padding(padding: EdgeInsets.fromLTRB(Look.side, 28, Look.side, 20 + MediaQuery.viewInsetsOf(c).bottom), child: child(c)),
  ),
);

/// A list of things to do with a meeting. Returns the index of the choice.
Future<int?> chooseSheet(BuildContext context, List<(IconData, String)> choices) => _sheet<int>(
  context,
  (c) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (i, (icon, text)) in choices.indexed)
        Press(
          onTap: () => Navigator.pop(c, i),
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                Icon(icon, size: 22, color: Look.red),
                const SizedBox(width: 18),
                Expanded(child: Text(text, style: Look.row.copyWith(fontSize: 17))),
              ],
            ),
          ),
        ),
    ],
  ),
);

Future<bool> confirmSheet(BuildContext context, String ask, String yes, String no) async =>
    await _sheet<bool>(
      context,
      (c) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ask, style: Look.body),
          const SizedBox(height: 24),
          WideButton(yes, onTap: () => Navigator.pop(c, true)),
          const SizedBox(height: 10),
          WideButton(no, filled: false, onTap: () => Navigator.pop(c, false)),
        ],
      ),
    ) ??
    false;

/// Why the app is secure and needs little memory.
Future<void> whySheet(BuildContext context) => _sheet<void>(context, (c) {
  final s = S.of(c);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(s.secure, style: Look.title.copyWith(fontSize: 23)),
      const SizedBox(height: 6),
      Text(s.secureWhy, style: Look.body),
      const SizedBox(height: 22),
      Text(s.lowMemory, style: Look.title.copyWith(fontSize: 23)),
      const SizedBox(height: 6),
      Text(s.lowMemoryWhy, style: Look.body),
      const SizedBox(height: 8),
    ],
  );
});

Future<String?> editSheet(BuildContext context, String title, String text) => _sheet<String>(context, (_) => _Edit(title, text));

class _Edit extends StatefulWidget {
  const _Edit(this.title, this.text);
  final String title, text;
  @override
  State<_Edit> createState() => _EditState();
}

class _EditState extends State<_Edit> {
  late final _c = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _save() {
    final t = _c.text.trim();
    if (t.isNotEmpty) Navigator.pop(context, t);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(widget.title, style: Look.title.copyWith(fontSize: 23)),
      const SizedBox(height: 14),
      TextField(
        controller: _c,
        autofocus: true,
        minLines: 1,
        maxLines: 6,
        style: Look.body,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          semanticCounterText: widget.title,
          enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Look.muted)),
          focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Look.red, width: 2)),
        ),
      ),
      const SizedBox(height: 26),
      WideButton(S.of(context).save, onTap: _save),
    ],
  );
}

/// One short message at the bottom.
void say(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(text, style: Look.row.copyWith(color: Colors.white)),
      backgroundColor: Look.ink,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      duration: const Duration(seconds: 6),
    ),
  );
