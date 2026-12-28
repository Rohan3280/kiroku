import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'data/db.dart';
import 'native.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final folder = await Native.folder();
  final db = Db.file(folder);
  final chosen = await db.choice('language');
  runApp(Kiroku(db: db, folder: folder, japanese: chosen == null ? PlatformDispatcher.instance.locale.languageCode == 'ja' : chosen == 'ja'));
}
