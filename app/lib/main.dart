import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/database.dart';
import 'data/office_link.dart';
import 'data/van_book.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Rubik', 'Lalezar', 'CourierPrime']) {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('licenses/$font-OFL.txt'));
    }
  });
  runApp(await openLaffa());
}

/// The whole app with its own database file on this phone.
Future<LaffaApp> openLaffa() async {
  final folder = await getApplicationSupportDirectory();
  final book = VanBook(LaffaDatabase(NativeDatabase.createInBackground(File('${folder.path}/laffa.db'))));
  return LaffaApp(book: book, link: HttpOfficeLink(), language: await book.setting('language'));
}
