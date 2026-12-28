import 'dart:async';

import 'package:flutter/material.dart';

import '../native.dart';
import '../strings.dart';
import '../work/models.dart';
import 'home.dart';
import 'look.dart';

/// First open: fetch the models once.
class Setup extends StatefulWidget {
  const Setup({super.key, required this.folder, required this.onReady});
  final String folder;
  final VoidCallback onReady;
  @override
  State<Setup> createState() => _SetupState();
}

class _SetupState extends State<Setup> {
  bool _going = false;
  String? _problem;
  late final _have = {
    for (final f in [...speechFiles, ...summaryFiles]) f.name: f.have(widget.folder),
  };
  late final StreamSubscription<Object?> _sub;

  @override
  void initState() {
    super.initState();
    _sub = Native.events.listen((e) {
      if (e['type'] != 'download') return;
      final name = (e['path'] as String).split('/').last;
      setState(() => _have[name] = (e['bytes'] as num).toInt());
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  Future<void> _start(S s) async {
    setState(() {
      _going = true;
      _problem = null;
    });
    await Native.stayAwake(true, s.stays);
    var result = 'ok';
    for (final f in [...speechFiles, ...summaryFiles]) {
      result = await Native.download(f.url, f.path(widget.folder), f.size, f.sha256);
      if (!mounted) return;
      setState(() => _have[f.name] = f.have(widget.folder));
      if (result != 'ok') break;
    }
    await Native.stayAwake(false);
    if (!mounted) return;
    if (result == 'ok') return widget.onReady();
    setState(() {
      _going = false;
      _problem = switch (result) {
        'network' => s.noNet,
        'damaged' => s.damaged,
        _ => null,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final begun = _have.values.any((v) => v > 0);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Look.side),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(alignment: Alignment.centerRight, child: LanguageSwitch()),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(s.stays, style: Look.title.copyWith(fontSize: s.ja ? 31 : 36)),
                          const SizedBox(height: 18),
                          Text(s.needs, style: Look.body.copyWith(color: Look.muted)),
                          const SizedBox(height: 40),
                          _bar(s, s.speech, speechFiles),
                          const SizedBox(height: 26),
                          _bar(s, s.summaryModel, summaryFiles),
                          if (_problem != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 26),
                              child: Text(_problem!, style: Look.row.copyWith(color: Look.red)),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              WideButton(_going ? s.pause : (begun ? s.resume : s.download), filled: !_going, onTap: () => _going ? Native.pauseDownload() : _start(s)),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(S s, String name, List<ModelFile> files) {
    final all = files.fold(0, (a, f) => a + f.size), have = files.fold(0, (a, f) => a + _have[f.name]!);
    String mb(int b) => b >= 1e9 ? '${(b / 1e9).toStringAsFixed(2)} GB' : '${(b / 1e6).round()} MB';
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(name, style: Look.row)),
            Text(have == 0 || have == all ? mb(all) : s.part(mb(have), mb(all)), style: Look.small.copyWith(fontFeatures: Look.digits)),
          ],
        ),
        const SizedBox(height: 10),
        ThinBar(have / all),
      ],
    );
  }
}
