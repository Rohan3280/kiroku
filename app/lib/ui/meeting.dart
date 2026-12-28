import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

import '../app.dart';
import '../data/db.dart';
import '../native.dart';
import '../strings.dart';
import 'look.dart';
import 'sheets.dart';
import 'wave.dart';

/// Everything about one meeting on one page.
class MeetingPage extends StatefulWidget {
  const MeetingPage(this.id, {super.key});
  final int id;
  @override
  State<MeetingPage> createState() => _MeetingPageState();
}

class _MeetingPageState extends State<MeetingPage> {
  late final App _app = App.of(context);
  final _player = AudioPlayer();
  final _scroll = ScrollController();
  final _list = ListController();
  final _at = ValueNotifier<double>(0); // seconds
  final _now = ValueNotifier<int>(-1); // line being played
  final _subs = <StreamSubscription<Object?>>[];
  Meeting? _m;
  List<Said> _lines = const [];
  List<Task> _tasks = const [];
  String? _loaded;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_subs.isNotEmpty) return;
    _subs
      ..add(
        _app.db.watchMeeting(widget.id).listen((m) {
          if (m == null || !mounted) return;
          setState(() => _m = m);
          if (_loaded == null && m.stage != Stage.recording) {
            _loaded = m.audio;
            _player.setFilePath(m.audio).then((_) {}, onError: (Object e) => debugPrint('audio: $e'));
          }
        }),
      )
      ..add(_app.db.watchLines(widget.id).listen((l) => setState(() => _lines = l)))
      ..add(_app.db.watchTasks(widget.id).listen((t) => setState(() => _tasks = t)))
      ..add(
        _player.positionStream.listen((p) {
          _at.value = p.inMilliseconds / 1000;
          _now.value = _at.value == 0 && !_player.playing ? -1 : _lineAt(_at.value);
        }),
      )
      ..add(
        _player.processingStateStream.listen((s) async {
          if (s != ProcessingState.completed) return;
          await _player.pause();
          await _player.seek(Duration.zero);
        }),
      );
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    _scroll.dispose();
    _list.dispose();
    super.dispose();
  }

  int _lineAt(double t) {
    var a = 0, b = _lines.length;
    while (a < b) {
      final m = (a + b) ~/ 2;
      _lines[m].start <= t + .05 ? a = m + 1 : b = m;
    }
    return a - 1;
  }

  Future<void> _playFrom(double t, {bool show = false}) async {
    await _player.seek(Duration(milliseconds: (t * 1000).round()));
    unawaited(_player.play());
    final i = _lineAt(t);
    if (!show || i < 0 || !_list.isAttached || !mounted) return;
    final still = MediaQuery.disableAnimationsOf(context);
    _list.animateToItem(
      index: i,
      scrollController: _scroll,
      alignment: .35,
      duration: (_) => Duration(milliseconds: still ? 1 : 420),
      curve: (_) => Curves.easeInOutCubic,
    );
  }

  Future<void> _more() async {
    final s = S.of(context), m = _m!;
    final pick = await chooseSheet(context, [(LucideIcons.pencil, s.rename), (LucideIcons.share, s.share), (LucideIcons.trash2, s.delete)]);
    if (!mounted) return;
    switch (pick) {
      case 0:
        final t = await editSheet(context, s.rename, m.title ?? s.untitled(m.startedAt));
        if (t != null) await _app.db.change(m.id, MeetingsCompanion(title: Value(t)));
      case 1:
        await Native.share(
          [
            m.title ?? s.untitled(m.startedAt),
            '${s.day(m.startedAt)} ${s.clock(m.startedAt)}',
            if (m.summary != null) '\n${m.summary}',
            if (_tasks.isNotEmpty) '\n${s.todos}',
            for (final t in _tasks) '${t.done ? '☑' : '☐'} ${t.words}',
            if (m.summary == null && _tasks.isEmpty) '\n${_lines.map((l) => l.words).join('\n')}',
          ].join('\n'),
        );
      case 2:
        if (!await confirmSheet(context, s.deleteAsk, s.delete, s.keep) || !mounted) return;
        Navigator.pop(context);
        await _player.stop();
        await _app.db.removeMeeting(m);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), m = _m;
    if (m == null) return const Scaffold();
    final working = m.stage == Stage.waiting || m.stage == Stage.hearing || m.stage == Stage.wording;
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Look.side - 12),
                  child: Row(
                    children: [
                      IconPress(LucideIcons.arrowLeft, s.back, onTap: () => Navigator.maybePop(context)),
                      const Spacer(),
                      IconPress(LucideIcons.ellipsis, s.more, onTap: _more),
                    ],
                  ),
                ),
                Expanded(
                  child: CustomScrollView(
                    controller: _scroll,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: Look.side),
                        sliver: SliverList.list(
                          children: [
                            const SizedBox(height: 6),
                            Semantics(header: true, child: Text(m.title ?? s.untitled(m.startedAt), style: Look.title)),
                            const SizedBox(height: 4),
                            Text('${s.day(m.startedAt)}${s.ja ? '、' : ', '}${s.length(m.seconds)}', style: Look.small),
                            const SizedBox(height: 20),
                            if (working)
                              _Working(m, _app)
                            else if (m.stage == Stage.failed)
                              _failed(s)
                            else if (_lines.isEmpty)
                              Text(s.nobody, style: Look.body),
                            if (m.summary != null) SelectableText(m.summary!, style: Look.body),
                            if (m.summary != null)
                              Align(
                                alignment: Alignment.centerRight,
                                child: Press(
                                  onTap: () => whySheet(context),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(20, 14, 0, 16),
                                    child: Text(s.light, style: Look.small.copyWith(fontSize: 12)),
                                  ),
                                ),
                              ),
                            for (final t in _tasks)
                              _TaskRow(
                                t,
                                m.seconds,
                                key: ValueKey(t.id),
                                onPlay: () => _playFrom(t.at, show: true),
                                onTick: () => _tick(t),
                                onFix: () => _fixTask(t),
                              ),
                            if (_lines.isNotEmpty) Container(height: 1, color: Look.line, margin: const EdgeInsets.only(bottom: 14)),
                          ],
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(Look.side, 0, Look.side, 140 + MediaQuery.paddingOf(context).bottom),
                        sliver: SuperSliverList(
                          listController: _list,
                          delegate: SliverChildBuilderDelegate(
                            childCount: _lines.length,
                            (_, i) => _LineRow(_lines[i], i, _now, m.seconds, onPlay: () => _playFrom(_lines[i].start), onFix: () => _fixLine(_lines[i])),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // The text fades out before it reaches the player.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 150 + MediaQuery.paddingOf(context).bottom,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [0, .4], colors: [Color(0x00FFFFFF), Colors.white]),
                ),
              ),
            ),
          ),
          if (m.stage != Stage.recording)
            Positioned(
              left: 12,
              right: 12,
              bottom: 14 + MediaQuery.paddingOf(context).bottom,
              child: _PlayerBar(m, _player, _at, [for (final t in _tasks) t.at]),
            ),
        ],
      ),
    );
  }

  Widget _failed(S s) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(s.failed, style: Look.body),
      const SizedBox(height: 16),
      WideButton(
        s.again,
        filled: false,
        onTap: () async {
          await _app.db.change(widget.id, const MeetingsCompanion(stage: Value(Stage.waiting)));
          _app.write(s);
        },
      ),
    ],
  );

  Future<void> _tick(Task t) {
    HapticFeedback.selectionClick();
    return (_app.db.update(_app.db.tasks)..where((x) => x.id.equals(t.id))).write(TasksCompanion(done: Value(!t.done)));
  }

  Future<void> _fixTask(Task t) async {
    final words = await editSheet(context, S.of(context).fixTodo, t.words);
    if (words != null) await (_app.db.update(_app.db.tasks)..where((x) => x.id.equals(t.id))).write(TasksCompanion(words: Value(words)));
  }

  Future<void> _fixLine(Said l) async {
    final words = await editSheet(context, S.of(context).fixLine, l.words);
    if (words != null) await (_app.db.update(_app.db.saidLines)..where((x) => x.id.equals(l.id))).write(SaidLinesCompanion(words: Value(words)));
  }
}

class _Working extends StatelessWidget {
  const _Working(this.m, this.app);
  final Meeting m;
  final App app;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(switch (m.stage) {
            Stage.hearing => s.writing,
            Stage.wording => s.wording,
            _ => s.waiting,
          }, style: Look.body),
          const SizedBox(height: 10),
          ValueListenableBuilder(
            valueListenable: app.desk.progress,
            builder: (_, p, _) => ThinBar(p != null && p.$1 == m.id ? p.$2 : 0, key: ValueKey(m.stage)),
          ),
          if (m.stage != Stage.wording)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(s.canLeave, style: Look.small),
            ),
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow(this.t, this.long, {super.key, required this.onPlay, required this.onTick, required this.onFix});
  final Task t;
  final double long; // the meeting's length
  final VoidCallback onPlay, onTick, onFix;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Look.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Press(
              onTap: onPlay,
              onHold: onFix,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: Look.timeWidth(context, long),
                      child: Text(stamp(t.at), style: Look.time),
                    ),
                    Expanded(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: Look.row.copyWith(color: t.done ? Look.muted : Look.ink),
                        child: Text(t.words),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Press(
            onTap: onTick,
            on: t.done,
            label: '${t.words}, ${t.done ? s.done : s.notDone}',
            child: SizedBox(
              width: 50,
              height: 50,
              child: Align(
                alignment: Alignment.centerRight,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 23,
                  height: 23,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.done ? Look.red : Colors.white,
                    border: Border.all(color: Look.red, width: 1.5),
                  ),
                  child: t.done ? const Icon(LucideIcons.check, size: 14, color: Colors.white) : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow(this.l, this.i, this.now, this.long, {required this.onPlay, required this.onFix});
  final Said l;
  final int i;
  final ValueNotifier<int> now;
  final double long;
  final VoidCallback onPlay, onFix;

  @override
  Widget build(BuildContext context) => Press(
    onTap: onPlay,
    onHold: onFix,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ValueListenableBuilder(
        valueListenable: now,
        builder: (_, n, _) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: Look.timeWidth(context, long),
              child: Text(
                stamp(l.start),
                style: Look.time.copyWith(color: n == i ? Look.red : Look.muted, fontWeight: n == i ? FontWeight.w500 : FontWeight.w400),
              ),
            ),
            Expanded(
              child: Text(
                l.words,
                style: Look.row.copyWith(height: 1.7, color: n < 0 || n == i ? Look.ink : Look.muted, fontWeight: n == i ? FontWeight.w500 : FontWeight.w400),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PlayerBar extends StatelessWidget {
  const _PlayerBar(this.m, this.player, this.at, this.marks);
  final Meeting m;
  final AudioPlayer player;
  final ValueNotifier<double> at;
  final List<double> marks;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final peaks = m.peaks.isEmpty ? List.filled(110, 0.0) : [for (final p in m.peaks.split(',')) double.parse(p)];
    final long = m.seconds <= 0 ? 1.0 : m.seconds;
    return Container(
      height: 92,
      padding: const EdgeInsets.fromLTRB(16, 0, 20, 0),
      decoration: BoxDecoration(color: Look.red, borderRadius: BorderRadius.circular(26)),
      child: Row(
        children: [
          StreamBuilder(
            stream: player.playingStream,
            initialData: player.playing,
            builder: (_, p) => Press(
              onTap: () => p.data! ? player.pause() : player.play(),
              label: p.data! ? s.pausePlay : s.play,
              child: Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(p.data! ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Look.red, size: 30),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) {
                void go(double x) => player.seek(Duration(milliseconds: ((x / box.maxWidth).clamp(0, 1) * long * 1000).round()));
                void step(double by) => player.seek(Duration(milliseconds: ((at.value + by).clamp(0, long) * 1000).round()));
                return ValueListenableBuilder(
                  valueListenable: at,
                  builder: (_, v, _) => Semantics(
                    slider: true,
                    value: stamp(v),
                    increasedValue: stamp((v + 10).clamp(0, long)),
                    decreasedValue: stamp((v - 10).clamp(0, long)),
                    onIncrease: () => step(10),
                    onDecrease: () => step(-10),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) => go(d.localPosition.dx),
                      onHorizontalDragUpdate: (d) => go(d.localPosition.dx),
                      child: SizedBox(
                        height: 92,
                        child: Center(
                          child: CustomPaint(
                            size: Size(box.maxWidth, 52),
                            painter: Wave(peaks, played: v / long, marks: [for (final t in marks) t / long], markColor: Look.mark, fill: .6),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 14),
          ValueListenableBuilder(
            valueListenable: at,
            builder: (_, v, _) => Text(
              stamp(v == 0 ? m.seconds : v),
              style: const TextStyle(letterSpacing: 0, color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w500, fontFeatures: Look.digits),
            ),
          ),
        ],
      ),
    );
  }
}
