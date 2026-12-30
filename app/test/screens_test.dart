import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laffa/data/office_link.dart';
import 'package:laffa/ui/parts.dart';
import 'package:laffa/ui/receipt.dart';
import 'package:laffa_core/laffa_core.dart';

import 'help.dart';
import 'screens_help.dart';

/// A day in the demo company, screen by screen. Text that does not fit fails the test.
void main() {
  for (final (language, fontSize) in [('ar', 1.0), ('en', 1.0), ('ar', 2.0), ('en', 2.0)]) {
    testWidgets('a whole day, $language, font size $fontSize', (tester) async {
      final app = AppUnderTest(tester, language: language, fontSize: fontSize);
      final w = app.w, demo = DemoCompany(arabic: language == 'ar');
      final [nour, sayed, kiosk, ...] = demo.customers;
      Finder choice(String text) => find.descendant(of: find.byWidgetPredicate((x) => x is Choice), matching: find.text(text));
      await app.open();
      await app.shoot('01-welcome');
      await app.tap(w.haveCode);
      await app.tap(w.signIn);
      expect(find.text(w.badAddress), findsOne);
      await app.shoot('02-sign-in');
      await app.tap(find.byTooltip(w.back));

      await app.tap(w.tryDemo);
      expect(find.textContaining(w.visitedOf(0, 7)), findsOne);
      await app.shoot('03-route');

      // Sell two cartons of tea and three pieces of sugar, partly on account
      await app.tap(w.sell);
      await app.tap(app.labelled(w.add(demo.products[0].name)));
      await app.tap(app.labelled(w.add(demo.products[0].name)));
      expect(find.text(w.noneLeft), findsOne, reason: 'the van holds two cartons of tea');
      await app.tap(app.labelled(w.add(demo.products[2].name)));
      await app.tap(choice(w.piece));
      await app.tap(app.labelled(w.add(demo.products[1].name)));
      await app.tap(find.text('1'), at: 0);
      await app.shoot('05-keypad');
      await app.type('3');
      await tester.drag(find.byType(ListView).first, const Offset(0, 2000));
      await tester.pumpAndSettle();
      await app.shoot('04-sell');
      await app.tap(w.continueButton);
      await app.tap(w.discount);
      expect(find.text(w.discountMost('99.90')), findsOne);
      await app.type('50');
      await app.tap(w.partCash);
      await app.type('1000');
      await app.shoot('06-checkout');
      await app.tap(w.save);
      expect(find.text('1-0001'), findsOne);
      expect(find.text(w.notTax), findsOne);
      await app.shoot('07-receipt');
      await app.tap(w.done);
      expect(find.textContaining(w.visitedOf(1, 7)), findsOne);
      expect(find.text(w.unsent(1)), findsOne);

      // Collect from the first shop. It is no longer the next one
      expect(find.textContaining(sayed.name), findsWidgets);
      await app.tap(find.text(nour.name));
      await app.shoot('08-customer');
      await app.tap(w.collect);
      await app.shoot('09-collect-keypad');
      await app.type('500.5');
      await app.shoot('10-collect');
      await app.tap(w.saveCollection);
      expect(find.text('1-0002'), findsOne);
      await app.shoot('11-collection-receipt');
      await app.tap(w.done);

      // The kiosk may owe 250 and owes 225.75
      await app.tap(find.text(kiosk.name));
      await app.tap(w.sell);
      await app.tap(app.labelled(w.add(demo.products[5].name)));
      await app.tap(w.continueButton);
      await app.tap(w.allCredit);
      expect(find.text(w.overCredit('83.75')), findsOne);
      await app.shoot('12-over-credit');
      await app.tap(w.saveAnyway);
      await app.tap(w.done);

      // Something came back broken
      await app.tap(find.text(nour.name));
      await app.tap(w.takeBack);
      await app.tap(choice(w.damaged));
      await app.tap(choice(w.piece));
      await app.tap(app.labelled(w.add(demo.products[2].name)));
      await app.shoot('13-return');
      await app.tap(w.continueButton);
      await app.shoot('14-return-checkout');
      await app.tap(w.save);
      await app.shoot('15-return-receipt');
      await app.tap(w.done);
      await app.shoot('16-route-later');
      await app.tap(w.allCustomers);
      await app.shoot('17-everyone');

      await app.tap(w.tabVan);
      await app.shoot('18-van');
      await app.tap(w.tabBook);
      expect(find.text(w.unsent(4)), findsOne);
      await app.shoot('19-book-offline');
      await app.tap(w.practiceNetwork);
      expect(find.text(w.allArrived), findsOne);
      await app.shoot('20-book-sent');

      await app.tap(w.tabClose);
      await app.shoot('21-close');
      await app.tap(w.startCount);
      await app.tap(w.typeCount);
      await app.type('1500');
      while (find.text(w.closeNow).evaluate().isEmpty) {
        // Lines that are counted keep their button, so go down the list
        final buttons = find.widgetWithText(Container, w.matches);
        await _countNext(tester, app);
        expect(buttons, findsWidgets);
      }
      await app.shoot('22-counted');
      await app.tap(w.closeNow);
      expect(find.text(w.closeDifferences(1)), findsOne);
      await app.shoot('23-close-question');
      await app.tap(w.closeNow, at: 1);
      await app.shoot('24-close-sheet');
      await app.tap(w.done);
      await app.shoot('27-after-close');
      await app.tap(w.tabRoute);
      expect(find.textContaining(w.visitedOf(0, 7)), findsOne, reason: 'a new day');

      await app.tap(find.byTooltip(w.settings));
      await app.shoot('25-settings');
      await app.tap(w.leaveDemo);
      expect(find.text(w.tryDemo), findsOne);
      await app.close();
    });
  }

  testWidgets('the picture that is sent to the customer', (tester) async {
    for (final language in ['ar', 'en']) {
      final app = AppUnderTest(tester, language: language);
      final demo = DemoCompany(arabic: language == 'ar');
      await app.open();
      final sale = Sale(
        id: 'x',
        book: 12,
        sheet: 45,
        at: DateTime(2026, 12, 30, 10, 42),
        customerId: demo.customers.first.id,
        customerName: demo.customers.first.name,
        lines: [
          line(demo.products[0], cartons: 2),
          line(demo.products[2], cartons: 1, pieces: 3),
          line(demo.products[5], pieces: 7),
        ],
        discount: 5000,
        paid: 100000,
        balanceAfter: 293200,
      );
      final sheet = ReceiptSheet(doc: sale, company: demo.company, repName: demo.rep.name);
      final context = tester.element(find.byType(Scaffold).first);
      final picture = (await tester.runAsync(() => receiptPicture(context, sheet)))!;
      await tester.runAsync(() => app.writePicture('26-sent-receipt', picture));
      expect(picture.length, greaterThan(20000));
      final size = await tester.runAsync(() async => await decodeImageFromList(picture));
      expect(size!.width, 1080);
      expect(size.height, greaterThan(1200));
      await app.close();
    }
  });

  testWidgets('goods that arrive during the count start it again', (tester) async {
    final app = AppUnderTest(tester, language: 'en');
    final w = app.w;
    await app.open();
    await app.tap(w.tryDemo);
    await app.tap(w.tabClose);
    await app.tap(w.startCount);
    await app.tap(w.matches);
    expect(find.text(w.noDifference), findsOne);
    final all = find.text(w.toCount(demo.products.length));
    expect(all, findsWidgets);

    await tester.runAsync(
      () => app.book.apply(
        SyncReply(
          cursor: 1,
          loads: [Load(id: newId(), at: DateTime.now(), pieces: {sugar.id: 10})],
          rep: demo.rep,
          company: demo.company,
        ),
        token: '',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(w.dayChanged), findsOne);
    expect(find.text(w.noDifference), findsNothing);
    expect(find.text(w.toCount(demo.products.length + 1)), findsWidgets);
    await app.close();
  });

  testWidgets('signing in with a code, and a connection that is not there', (tester) async {
    final link = ShakyLink(_FixedOffice())..offline = true;
    final app = AppUnderTest(tester, language: 'en', link: link);
    await app.open();
    await app.tap(app.w.haveCode);
    await tester.enterText(find.byType(TextField).first, '192.168.1.20:8080');
    await tester.enterText(find.byType(TextField).last, '1234 5678');
    await app.tap(app.w.signIn);
    expect(find.text(app.w.problemNoConnection), findsOne);
    link.offline = false;
    await app.tap(app.w.signIn);
    expect(find.text(app.w.routeToday), findsWidgets);
    expect((await app.book.read())!.book, 41);
    await app.close();
  });
}

Future<void> _countNext(WidgetTester tester, AppUnderTest app) async {
  final list = find.byType(ListView).first;
  // The first button that is still blue belongs to the first line that is not counted
  final open = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Frame' && (w as dynamic).done == false);
  if (open.evaluate().isEmpty) {
    await tester.drag(list, const Offset(0, -300));
    await tester.pumpAndSettle();
    return;
  }
  await app.tap(find.descendant(of: open.first, matching: find.text(app.w.matches)));
}

class _FixedOffice implements OfficeLink {
  @override
  Future<SignInReply> signIn(Uri office, SignInRequest request) async => SignInReply(
    token: 't',
    book: 41,
    opening: Stock(good: demo.load),
    openingCash: 0,
    news: await sync(office, 't', const SyncRequest(cursor: 0, docs: [])),
  );

  @override
  Future<SyncReply> sync(Uri office, String token, SyncRequest request) async =>
      SyncReply(cursor: 1, products: demo.products, customers: demo.customers, rep: demo.rep, company: demo.company);
}
