import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests draw boxes instead of letters unless the real fonts are loaded.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null; // the tests talk to a real office on this computer
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true; // several phones at once, each with its own
  final fonts = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in fonts.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
  await testMain();
}
