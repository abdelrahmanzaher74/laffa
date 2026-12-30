import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:laffa/data/van_book.dart';
import 'package:laffa/l10n/words.dart';
import 'package:laffa/main.dart';
import 'package:laffa/ui/receipt.dart';
import 'package:laffa_core/laffa_core.dart';

/// A short day on a real Android, with the database in a real file.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sell, collect, send and close the day in Arabic', (tester) async {
    final w = lookupWords(const Locale('ar'));
    final demo = DemoCompany(arabic: true);
    final app = await openLaffa();
    final VanBook book = app.book;
    if (await book.read() != null) await book.leave();
    await tester.pumpWidget(app);

    Future<void> see(Finder what) async {
      for (var i = 0; i < 100 && what.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(what, findsWidgets);
    }

    Future<void> tap(Finder what) async {
      await see(what);
      await tester.ensureVisible(what.first);
      await tester.pumpAndSettle();
      await tester.tap(what.first);
      await tester.pumpAndSettle();
    }

    Finder labelled(String label) => find.byWidgetPredicate((x) => x is Semantics && x.properties.label == label);

    await tap(find.text(w.tryDemo));
    await see(find.textContaining(w.visitedOf(0, 7)));
    await tap(find.text(w.sell));
    await tap(labelled(w.add(demo.products[0].name)));
    await tap(find.text(w.continueButton));
    await tap(find.text(w.save));
    await see(find.text('1-0001'));

    // The picture for the customer, drawn by this phone's own graphics
    final context = tester.element(find.byType(ReceiptSheet));
    final picture = await receiptPicture(context, tester.widget<ReceiptSheet>(find.byType(ReceiptSheet)));
    expect(picture.length, greaterThan(20000));

    await tap(find.text(w.done));
    await tap(find.text(w.collect));
    await tap(labelled('5'));
    await tap(labelled('0'));
    await tap(find.text(w.ok));
    await tap(find.text(w.saveCollection));
    await see(find.text('1-0002'));
    await tap(find.text(w.done));
    await see(find.text(w.unsent(2)));

    await tap(find.text(w.tabBook));
    await tap(find.text(w.practiceNetwork));
    await see(find.text(w.allArrived));

    // What was written is really in the file: open it again
    final now = (await book.read())!;
    expect(now.cashInHand, 57600 + 5000);
    expect(now.van.goodOf(demo.products[0].id), 48);
    await book.closeDay(id: newId(), seen: now.today, counted: const {}, countedDamaged: const {}, countedCash: 62600);
    await tester.pumpAndSettle();
    await see(find.text('1-0003'));
    await book.leave();
    await tester.pumpAndSettle();
    await see(find.text(w.tryDemo));
  });
}
