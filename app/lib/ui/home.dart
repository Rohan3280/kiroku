import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../app.dart';
import '../data/db.dart';
import '../native.dart';
import '../strings.dart';
import 'look.dart';
import 'meeting.dart';
import 'record.dart';
import 'sheets.dart';

class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final ja = S.of(context).ja;
    TextStyle style(bool on) => Look.small.copyWith(fontSize: 15, color: on ? Look.ink : Look.muted, fontWeight: on ? FontWeight.w700 : FontWeight.w400);
    return Press(
      onTap: () => App.of(context).setJapanese(!ja),
      label: ja ? 'Switch to English' : '日本語に切り替える',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('EN', style: style(!ja)),
            const SizedBox(width: 12),
            Text('日本語', style: style(ja)),
          ],
        ),
      ),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _button = GlobalKey();
  late final _meetings = App.of(context).db.watchMeetings();
  bool _opening = false;

  Future<void> _record() async {
    final app = App.of(context), s = S.of(context);
    if (!await Native.askForMic()) {
      if (mounted) say(context, s.noMic);
      return;
    }
    final at = DateTime.now();
    final path = '${app.folder}/audio/${at.millisecondsSinceEpoch}.wav';
    Directory('${app.folder}/audio').createSync(recursive: true);
    final id = await app.db.addMeeting(path, at, Stage.recording);
    await Native.record(path, 'Kiroku', s.recording);
    if (!mounted) return;
    final box = _button.currentContext!.findRenderObject()! as RenderBox;
    Navigator.push(context, recordRoute(id, path, box.localToGlobal(Offset.zero) & box.size, still: MediaQuery.disableAnimationsOf(context)));
  }

  Future<void> _open() async {
    final app = App.of(context), s = S.of(context);
    final at = DateTime.now();
    final path = '${app.folder}/audio/${at.millisecondsSinceEpoch}.wav';
    Directory('${app.folder}/audio').createSync(recursive: true);
    setState(() => _opening = true);
    try {
      final got = await Native.pickAudio(path);
      if (got == null) return;
      final id = await app.db.addMeeting(path, at, Stage.waiting, title: got.name.isEmpty ? null : got.name);
      await app.db.change(id, MeetingsCompanion(seconds: Value(got.seconds)));
      app.write(s);
      if (mounted) Navigator.push(context, MaterialPageRoute<void>(builder: (_) => MeetingPage(id)));
    } catch (_) {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
      if (mounted) say(context, s.cantOpen);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Look.side, 22, Look.side, 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text('Kiroku', style: Look.title.copyWith(fontSize: 36, height: 1.2)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const LanguageSwitch(),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder(
                stream: _meetings,
                builder: (_, snap) {
                  final rows = snap.data;
                  if (rows == null) return const SizedBox();
                  if (rows.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(Look.side, 60, 60, 0),
                      child: Text(s.empty, style: Look.body.copyWith(color: Look.muted)),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(Look.side, 0, Look.side, 24),
                    itemCount: rows.length,
                    itemBuilder: (_, i) => _Row(rows[i], key: ValueKey(rows[i].meeting.id)),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Look.side, 10, Look.side, 6),
              child: KeyedSubtree(
                key: _button,
                child: WideButton(s.record, onTap: _record),
              ),
            ),
            Press(
              onTap: _opening ? null : _open,
              child: SizedBox(
                height: 52,
                child: Center(
                  child: Text(
                    _opening ? s.opening : s.openFile,
                    style: Look.row.copyWith(color: _opening ? Look.muted : Look.red, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.row, {super.key});
  final MeetingRow row;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), m = row.meeting;
    final state = switch (m.stage) {
      Stage.waiting || Stage.recording => s.waiting,
      Stage.hearing => s.writing,
      Stage.wording => s.wording,
      _ => null,
    };
    return Press(
      onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => MeetingPage(m.id))),
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Look.line)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.title ?? s.untitled(m.startedAt),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Look.title.copyWith(fontSize: 20, height: 1.45),
                  ),
                  const SizedBox(height: 2),
                  Text(state ?? '${s.near(m.startedAt, DateTime.now())}${s.ja ? '、' : ', '}${s.length(m.seconds)}', style: Look.small),
                ],
              ),
            ),
            if (row.total > 0)
              Padding(
                padding: const EdgeInsets.only(left: 14, top: 4),
                child: Text(
                  row.open > 0 ? s.todo(row.open) : s.allDone,
                  style: Look.small.copyWith(color: row.open > 0 ? Look.red : Look.muted, fontWeight: FontWeight.w500),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
