import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/db.dart';
import 'native.dart';
import 'strings.dart';
import 'ui/home.dart';
import 'ui/look.dart';
import 'ui/record.dart';
import 'ui/setup.dart';
import 'work/cut.dart';
import 'work/desk.dart';
import 'work/models.dart';

/// The parts every screen needs.
class App extends InheritedWidget {
  const App({super.key, required this.db, required this.folder, required this.desk, required this.setJapanese, required super.child});
  final Db db;
  final String folder;
  final Desk desk;
  final ValueChanged<bool> setJapanese;

  static App of(BuildContext c) => c.getInheritedWidgetOfExactType<App>()!;

  /// Starts writing up whatever is waiting.
  void write(S s) {
    desk.notice = s.working;
    desk.run();
  }

  @override
  bool updateShouldNotify(App old) => false;
}

class Kiroku extends StatefulWidget {
  const Kiroku({super.key, required this.db, required this.folder, required this.japanese});
  final Db db;
  final String folder;
  final bool japanese;
  @override
  State<Kiroku> createState() => _KirokuState();
}

class _KirokuState extends State<Kiroku> {
  final _nav = GlobalKey<NavigatorState>();
  late final _desk = Desk(widget.db, widget.folder);
  late var _s = S(widget.japanese);
  late var _ready = modelsReady(widget.folder);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _pickUp());
  }

  /// After a restart: return to a recording that is still going, and write up
  /// one that was cut short.
  Future<void> _pickUp() async {
    final live = await Native.recording();
    final open = await (widget.db.select(widget.db.meetings)..where((m) => m.stage.equalsValue(Stage.recording))).get();
    for (final m in open) {
      if (m.audio == live) {
        _nav.currentState?.push(recordRoute(m.id, m.audio, null));
      } else {
        final seconds = secondsIn(m.audio);
        seconds < 1
            ? await widget.db.removeMeeting(m)
            : await widget.db.change(m.id, MeetingsCompanion(seconds: Value(seconds), stage: const Value(Stage.waiting)));
      }
    }
    _desk
      ..notice = _s.working
      ..run();
  }

  @override
  Widget build(BuildContext context) => App(
    db: widget.db,
    folder: widget.folder,
    desk: _desk,
    setJapanese: (v) {
      setState(() => _s = S(v));
      widget.db.choose('language', v ? 'ja' : 'en');
    },
    child: Words(
      s: _s,
      child: MaterialApp(
        title: 'Kiroku',
        debugShowCheckedModeBanner: false,
        navigatorKey: _nav,
        locale: Locale(_s.ja ? 'ja' : 'en'),
        supportedLocales: const [Locale('en'), Locale('ja')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: Look.theme,
        builder: (_, child) => AnnotatedRegion(value: Look.bars(onRed: false), child: child!),
        home: _ready
            ? const Home()
            : Setup(
                folder: widget.folder,
                onReady: () {
                  setState(() => _ready = true);
                  _desk.run();
                },
              ),
      ),
    ),
  );
}
