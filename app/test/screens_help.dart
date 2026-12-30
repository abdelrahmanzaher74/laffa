import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laffa/app.dart';
import 'package:laffa/data/van_book.dart';
import 'package:laffa/l10n/words.dart';

import 'help.dart';

/// The app on a phone-sized screen, with real fonts and a database in memory.
class AppUnderTest {
  AppUnderTest(this.tester, {required this.language, this.fontSize = 1, this.link});

  final WidgetTester tester;
  final String language;
  final double fontSize;
  final ShakyLink? link;
  final _picture = GlobalKey();

  /// The clock at the top of a phone, and the line at the bottom.
  static const _bars = FakeViewPadding(top: 56, bottom: 32);

  late final VanBook book = memoryBook();
  late final Words w = lookupWords(Locale(language));

  Future<void> open({Size size = const Size(400, 860)}) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = size * 2
      ..padding = _bars
      ..viewPadding = _bars;
    tester.platformDispatcher.textScaleFactorTestValue = fontSize;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      RepaintBoundary(
        key: _picture,
        child: LaffaApp(book: book, link: link ?? ShakyLink(), language: language, automatic: false),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Lets the database finish its timers before the test ends.
  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.runAsync(book.close);
    await tester.pumpAndSettle();
  }

  Future<void> tap(Object what, {int at = 0}) async {
    final all = switch (what) {
      Finder() => what,
      String() => find.text(what),
      _ => throw ArgumentError(what),
    };
    await see(all);
    final finder = all.at(at);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Scrolls the list from its top until [what] is on the screen.
  Future<void> see(Finder what) async {
    if (what.evaluate().isNotEmpty) return;
    for (final element in find.byType(Scrollable).evaluate()) {
      final position = (element as StatefulElement).state as ScrollableState;
      if (axisDirectionToAxis(position.axisDirection) != Axis.vertical) continue;
      for (var at = 0.0; ; at += 150) {
        position.position.jumpTo(at.clamp(0, position.position.maxScrollExtent));
        await tester.pumpAndSettle();
        if (what.evaluate().isNotEmpty) return;
        if (at >= position.position.maxScrollExtent) break;
      }
    }
    final seen = find.byType(Text).evaluate().map((e) => (e.widget as Text).data ?? (e.widget as Text).textSpan?.toPlainText());
    fail('$what is not on the screen. There is: ${seen.join(' | ')}');
  }

  Finder labelled(String label) => find.byWidgetPredicate((widget) => widget is Semantics && widget.properties.label == label);

  Future<void> type(String digits) async {
    for (final digit in digits.split('')) {
      await tap(labelled(digit));
    }
    await tap(w.ok);
  }

  /// Keeps what is on the screen in `build/screens/`, to be looked at by a person.
  Future<void> shoot(String name) => save(name, _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary);

  Future<void> save(String name, RenderRepaintBoundary boundary) async {
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      await writePicture(name, png!.buffer.asUint8List());
    });
  }

  Future<void> writePicture(String name, List<int> png) async {
    final size = fontSize == 1 ? '' : '-large';
    final file = File('build/screens/$language$size/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(png);
  }
}
