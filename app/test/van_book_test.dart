import 'package:flutter_test/flutter_test.dart';
import 'package:laffa/data/office_link.dart';
import 'package:laffa/data/snapshot.dart';
import 'package:laffa/data/van_book.dart';
import 'package:laffa/state/sender.dart';
import 'package:laffa_core/laffa_core.dart';

import 'help.dart';

/// The rules again, this time where they matter: in front of the phone's database.
void main() {
  late VanBook book;
  late Snapshot start;

  setUp(() async {
    book = memoryBook();
    await book.startDemo(arabic: false);
    start = (await book.read())!;
  });
  tearDown(() => book.close());

  Matcher refused([NotSaved why = NotSaved.rules]) => throwsA(isA<NotSavedException>().having((e) => e.why, 'why', why));

  Future<Sale> sell(List<Line> lines, {String? id, int discount = 0, int paid = 0, Customer? to}) =>
      book.sell(id: id ?? newId(), customerId: (to ?? shop).id, lines: lines, discount: discount, paid: paid);

  test('the demo starts with a full van and nothing waiting', () {
    expect(start.van, Stock(good: demo.load));
    expect(start.customers, hasLength(9));
    expect((start.unsent, start.cashInHand, start.demo), (0, 0, true));
  });

  test('it never sells more than the van holds, also over several sales', () async {
    await expectLater(sell([line(sugar, cartons: 8, pieces: 1)]), refused());
    await sell([line(sugar, cartons: 7)]);
    await expectLater(sell([line(sugar, cartons: 1, pieces: 1)]), refused());
    await sell([line(sugar, cartons: 1)]);
    await expectLater(sell([line(sugar, pieces: 1)]), refused());
    expect((await book.read())!.van.goodOf(sugar.id), 0);
  });

  test('goods that came back in order can be sold again, damaged goods cannot', () async {
    await sell([line(sugar, cartons: 8)]);
    await book.takeBack(
      id: newId(),
      customerId: shop.id,
      lines: [line(sugar, pieces: 2), line(sugar, pieces: 3, damaged: true)],
      deduction: 0,
      refunded: 0,
    );
    await expectLater(sell([line(sugar, pieces: 3)]), refused());
    await sell([line(sugar, pieces: 2)]);
    final now = (await book.read())!;
    expect(now.van, isA<Stock>().having((s) => s.goodOf(sugar.id), 'good', 0).having((s) => s.damagedOf(sugar.id), 'damaged', 3));
  });

  test('a discount over the limit is not saved, and leaves no gap in the numbers', () async {
    await expectLater(sell([line(sugar, cartons: 2)], discount: 3501), refused());
    expect((await sell([line(sugar, cartons: 2)], discount: 3500)).number, '1-0001');
    expect((await sell([line(sugar, cartons: 1)])).number, '1-0002');
  });

  test('passing the credit limit is allowed and shown', () async {
    final kiosk = demo.customers[2]; // owes 225.75, may owe 250
    final sale = await sell([line(sugar, pieces: 1)], to: kiosk);
    expect(sale.balanceAfter, 26175);
    expect((await book.read())!.customer(kiosk.id)!.balance, 26175);
  });

  test('pressing Save twice writes one receipt', () async {
    final id = newId();
    final both = await Future.wait([sell([line(sugar, cartons: 1)], id: id), sell([line(sugar, cartons: 1)], id: id)]);
    expect(both.first.number, both.last.number);
    final now = (await book.read())!;
    expect((now.entries.length, now.van.goodOf(sugar.id)), (1, 70));
  });

  test('no more cash goes back than the rep holds', () async {
    Future<GoodsReturn> back(int refunded) =>
        book.takeBack(id: newId(), customerId: shop.id, lines: [line(sugar, cartons: 1)], deduction: 0, refunded: refunded);
    await expectLater(back(100), refused());
    await book.collect(id: newId(), customerId: shop.id, amount: 100);
    await back(100);
    expect((await book.read())!.cashInHand, 0);
  });

  test('a day closes with its differences, and the next one starts from the count', () async {
    await sell([line(sugar, cartons: 1)], paid: 35000);
    final day = (await book.read())!.today;
    final close = await book.closeDay(
      id: newId(),
      seen: day,
      counted: {sugar.id: 68},
      countedDamaged: const {},
      countedCash: 34000,
    );
    expect(close.lines.firstWhere((l) => l.productId == sugar.id).difference, -2);
    expect(close.cashDifference, -1000);
    final next = (await book.read())!;
    expect(next.van.goodOf(sugar.id), 68);
    expect(next.cashInHand, 0);
    expect(next.today.lines.firstWhere((l) => l.productId == sugar.id).opening, 68);
    expect(next.visited, isEmpty);
  });

  test('a day does not close on numbers that changed while counting', () async {
    final seen = (await book.read())!.today;
    await sell([line(sugar, pieces: 1)]);
    await expectLater(
      book.closeDay(id: newId(), seen: seen, counted: const {}, countedDamaged: const {}, countedCash: 0),
      refused(NotSaved.dayChanged),
    );
    expect((await book.read())!.entries, hasLength(1));
  });

  test('the practice connection: receipts wait, then arrive, and balances stay the same', () async {
    final sender = Sender(book, HttpOfficeLink(), DemoOfficeLink(book), automatic: false);
    addTearDown(sender.close);
    await sell([line(sugar, cartons: 1)]);
    await book.collect(id: newId(), customerId: shop.id, amount: 5000);
    await sender.send();
    expect(sender.state.problem, LinkProblem.noConnection);
    var now = (await book.read())!;
    expect((now.waiting, now.customer(shop.id)!.balance), (2, shop.balance + 30000));

    await book.saveSetting('practice_network', 'on');
    await sender.send();
    now = (await book.read())!;
    expect((now.waiting, now.customer(shop.id)!.balance), (0, shop.balance + 30000));
    expect(now.entries.map((e) => e.delivery).toSet(), {Delivery.arrived});
    expect(now.lastSent, isNotNull);
  });

  test('every change is told to whoever is watching', () async {
    final waiting = <int?>[];
    final watching = book.watch().listen((now) => waiting.add(now?.waiting));
    await pumpEventQueue();
    await sell([line(sugar, pieces: 1)]);
    await pumpEventQueue();
    await book.leave();
    await pumpEventQueue();
    await watching.cancel();
    expect(waiting.first, 0);
    expect(waiting, contains(1));
    expect(waiting.last, isNull);
  });
}
