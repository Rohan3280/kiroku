import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../data/db.dart';
import '../native.dart';
import '../strings.dart';
import 'look.dart';
import 'meeting.dart';
import 'sheets.dart';
import 'wave.dart';

/// The record button grows until the whole screen is red.
Route<void> recordRoute(int id, String path, Rect? from, {bool still = false}) => PageRouteBuilder<void>(
  transitionDuration: Duration(milliseconds: still || from == null ? 0 : 520),
  reverseTransitionDuration: const Duration(milliseconds: 200),
  pageBuilder: (_, _, _) => RecordPage(id, path),
  transitionsBuilder: (context, a, _, child) {
    if (from == null || a.status == AnimationStatus.reverse) return FadeTransition(opacity: a, child: child);
    final t = CurvedAnimation(parent: a, curve: Curves.easeInOutCubicEmphasized).value;
    final r = Rect.lerp(from, Offset.zero & MediaQuery.sizeOf(context), t)!;
    return ClipPath(
      clipper: _Grow(RRect.fromRectAndRadius(r, Radius.circular(26 * (1 - t)))),
      child: ColoredBox(
        color: Look.red,
        child: Opacity(opacity: ((t - .5) * 2).clamp(0, 1), child: child),
      ),
    );
  },
);

class _Grow extends CustomClipper<Path> {
  _Grow(this.r);
  final RRect r;
  @override
  Path getClip(Size size) => Path()..addRRect(r);
  @override
  bool shouldReclip(_Grow old) => old.r != r;
}

class RecordPage extends StatefulWidget {
  const RecordPage(this.id, this.path, {super.key});
  final int id;
  final String path;
  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  static const _bars = 64;
  final _levels = ValueNotifier<List<double>>(List.filled(_bars, 0));
  final _seconds = ValueNotifier<double>(0);
  late final StreamSubscription<Object?> _sub;
  bool _stopping = false;

  @override
  void initState() {
    super.initState();
    _sub = Native.events.listen((e) async {
      if (e['type'] == 'level') {
        // Quiet speech still moves the bars.
        final v = pow((e['level'] as num) * 9, .6).clamp(0, 1).toDouble();
        _levels.value = [..._levels.value.skip(1), v];
        _seconds.value = (e['seconds'] as num).toDouble();
      } else if (e['type'] == 'stopped' && e['path'] == widget.path) {
        await _finish((e['seconds'] as num).toDouble(), e['failed'] == true);
      }
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  Future<void> _finish(double seconds, bool failed) async {
    if (!mounted) return;
    final app = App.of(context), s = S.of(context), nav = Navigator.of(context);
    if (failed) say(context, s.micFailed);
    if (seconds < .5) {
      final m = await app.db.watchMeeting(widget.id).first;
      if (m != null) await app.db.removeMeeting(m);
      nav.pop();
      return;
    }
    await app.db.change(widget.id, MeetingsCompanion(seconds: Value(seconds), stage: const Value(Stage.waiting)));
    app.write(s);
    nav.pushReplacement(MaterialPageRoute<void>(builder: (_) => MeetingPage(widget.id)));
  }

  void _stop() {
    if (_stopping) return;
    _stopping = true;
    HapticFeedback.mediumImpact();
    Native.stop();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return PopScope(
      canPop: false, // leaving by accident must not end a recording
      child: AnnotatedRegion(
        value: Look.bars(onRed: true),
        child: Scaffold(
          backgroundColor: Look.red,
          body: SafeArea(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  ValueListenableBuilder(
                    valueListenable: _seconds,
                    builder: (_, v, _) => FittedBox(
                      child: Text(
                        stamp(v),
                        style: Look.title.copyWith(fontSize: 84, height: 1.1, color: Colors.white, fontFeatures: Look.digits),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Text(
                      s.recording,
                      textAlign: TextAlign.center,
                      style: Look.body.copyWith(fontSize: 16, color: Look.blush),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: Center(
                      child: ExcludeSemantics(
                        child: ValueListenableBuilder(
                          valueListenable: _levels,
                          builder: (_, v, _) => CustomPaint(size: const Size(double.infinity, 170), painter: Wave(v)),
                        ),
                      ),
                    ),
                  ),
                  Press(
                    onTap: _stop,
                    label: s.stop,
                    child: Container(
                      width: 86,
                      height: 86,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(color: Look.red, borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(s.nothingLeaves, style: Look.small.copyWith(color: Look.blush, fontSize: 14.5)),
                  const SizedBox(height: 26),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
