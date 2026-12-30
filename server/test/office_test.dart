import 'package:laffa_core/laffa_core.dart';
import 'package:laffa_server/laffa_server.dart';
import 'package:test/test.dart';

import 'help.dart';

void main() {
  late Office office;
  setUp(() => office = newOffice());
  tearDown(() => office.close());

  group('signing in', () {
    test('gives the phone its own book, its customers and what is in the van', () {
      final phone = TestPhone(office);
      expect(phone.reply.opening, Stock(good: demo.load));
      expect(phone.reply.news.customers, hasLength(7), reason: 'only the customers of this rep');
      expect(phone.reply.news.products, hasLength(demo.products.length));
      expect(phone.reply.news.loads, isEmpty, reason: 'the load is already in the opening stock');
    });

    test('no two phones ever write in the same book', () {
      final books = [
        for (final rep in [demo.rep, demo.secondRep, demo.rep, demo.rep]) TestPhone(office, rep: rep).book,
      ];
      expect(books.toSet(), hasLength(4));
    });

    test('works again on the same phone when the answer was lost', () {
      final code = office.newCode(demo.rep.id);
      final first = office.signIn(SignInRequest(code: code, device: 'a'));
      final second = office.signIn(SignInRequest(code: code, device: 'a'));
      expect(second.book, first.book);
      expect(second.opening, first.opening);
      expect(office.phoneWith(first.token), isNull, reason: 'only the last answer counts');
      expect(office.phoneWith(second.token)?.book, first.book);
    });

    test('a code works on one phone', () {
      final code = office.newCode(demo.rep.id);
      office.signIn(SignInRequest(code: code, device: 'a'));
      expect(() => office.signIn(SignInRequest(code: code, device: 'b')), throwsA(isA<SignInRefused>()));
      expect(() => office.signIn(const SignInRequest(code: '00000000', device: 'b')), throwsA(isA<SignInRefused>()));
    });

    test('reads a code with spaces and Arabic digits', () {
      final code = office.newCode(demo.rep.id);
      final arabic = code.split('').map((d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join();
      final typed = '${arabic.substring(0, 4)} ${arabic.substring(4)}';
      expect(office.signIn(SignInRequest(code: typed, device: 'a')).book, 1);
    });
  });

  group('receiving', () {
    test('a sale and a collection change the balance, the van and the cash', () {
      final phone = TestPhone(office);
      final reply = phone.send([phone.sale(cartons: 2, paid: 20000), phone.collect(10000)]);
      expect(reply.accepted, hasLength(2));
      expect(owes(office), shop.balance + 50000 - 10000);
      expect(reply.customers.single.balance, owes(office), reason: 'the phone hears the new balance');
      expect(office.van(demo.rep.id).goodOf(sugar.id), 60);
      expect(office.reps().first.cash, 30000);
    });

    test('the same batch twice changes nothing the second time', () {
      final phone = TestPhone(office);
      final docs = [phone.sale(paid: 0), phone.collect(5000)];
      final first = phone.send(docs);
      final before = (owes(office), office.van(demo.rep.id), office.reps().first.cash);
      final second = phone.send(docs);
      expect(second.accepted, first.accepted);
      expect((owes(office), office.van(demo.rep.id), office.reps().first.cash), before);
      expect(office.docs(), hasLength(2));
    });

    test('one unreadable document does not hold back the others', () {
      final phone = TestPhone(office);
      final bad = phone.sale().toJson()..['paid'] = -5;
      final good = phone.sale();
      final reply = phone.sendJson([bad, good.toJson()]);
      expect(reply.accepted, [good.id]);
      expect(reply.refused.single.reason, 'unreadable');
      expect(office.missingSheets(), [receiptNumber(phone.book, 1)], reason: 'the office sees the hole');
    });

    test('a phone cannot write in the book of another', () {
      final phone = TestPhone(office), other = TestPhone(office, rep: demo.secondRep);
      final doc = other.sale();
      expect(phone.send([doc]).refused.single.reason, 'wrong_book');
      other.send([doc]);
      expect(phone.send([doc]).refused.single.reason, 'wrong_book');
    });

    test('a number that is taken is refused, not overwritten', () {
      final phone = TestPhone(office);
      phone.send([phone.sale()]);
      phone.sheet = 0;
      expect(phone.send([phone.sale(cartons: 3)]).refused.single.reason, 'number_taken');
      expect(office.docs(), hasLength(1));
    });

    test('closing a day hands over the cash and keeps the counted goods', () {
      final phone = TestPhone(office);
      final sale = phone.sale(cartons: 2);
      final report = DayReport.of(opening: phone.reply.opening, products: demo.products, docs: [sale]);
      final close = DayClose(
        id: newId(),
        book: phone.book,
        sheet: ++phone.sheet,
        at: DateTime.now(),
        openedAt: DateTime.now(),
        lines: [
          for (final l in report.lines)
            l.withCount(counted: l.productId == sugar.id ? l.expected - 1 : l.expected, countedDamaged: 0),
        ],
        openingCash: 0,
        cashSales: report.cashSales,
        collected: 0,
        refunded: 0,
        countedCash: report.expectedCash,
      );
      phone.send([sale, close]);
      expect(office.van(demo.rep.id).goodOf(sugar.id), 59);
      expect(office.reps().first.cash, 0);
      expect(office.docs(flagged: true).single.flags, ['difference']);
    });
  });

  group('what the office should look at', () {
    List<String> flagsOf(TestPhone phone, Doc doc) {
      expect(phone.send([doc]).accepted, [doc.id], reason: 'flagged, never refused');
      return office.doc(doc.id)!.flags;
    }

    test('an ordinary sale has no flags', () {
      final phone = TestPhone(office);
      expect(flagsOf(phone, phone.sale(discount: 1750)), isEmpty);
    });

    test('limits, prices and stock', () {
      final phone = TestPhone(office);
      expect(flagsOf(phone, phone.sale(discount: 1751)), ['discount']);
      expect(flagsOf(phone, phone.sale(price: 34000)), ['price']);
      expect(flagsOf(phone, phone.sale(cartons: 20)), ['stock']);
      final other = TestPhone(office, rep: demo.secondRep);
      expect(flagsOf(other, other.sale(paid: 0, to: demo.customers[4])), ['stock', 'credit']);
    });

    test('an old phone that sends late is recorded and marked', () {
      final old = TestPhone(office), unsent = old.sale();
      final now = TestPhone(office);
      expect(flagsOf(old, unsent), ['late']);
      office.loadVan(demo.rep.id, {sugar.id: 10});
      expect(old.send([]).loads, isEmpty, reason: 'new goods go to the phone in use');
      expect(now.send([]).loads.single.pieces, {sugar.id: 10});
    });
  });

  group('news for a phone', () {
    test('only what changed since last time', () {
      final phone = TestPhone(office);
      expect(phone.send([]).products, isEmpty);
      office.saveProduct(Product(id: sugar.id, name: 'Sugar', perCarton: 10, piecePrice: 1, cartonPrice: 2));
      final reply = phone.send([]);
      expect(reply.products.single.name, 'Sugar');
      expect(reply.customers, isEmpty);
      expect(phone.send([]).products, isEmpty);
    });

    test('a load arrives once, and an answer that got lost brings it again', () {
      final phone = TestPhone(office), before = phone.cursor;
      office.loadVan(demo.rep.id, {sugar.id: 20});
      final first = phone.send([]).loads.single;
      expect(phone.send([]).loads, isEmpty);
      phone.cursor = before;
      expect(phone.send([]).loads.single.id, first.id);
    });

    test('a customer who moved to another rep leaves one phone and reaches the other', () {
      final a = TestPhone(office), b = TestPhone(office, rep: demo.secondRep);
      office.saveCustomer(shop, repId: demo.secondRep.id);
      expect(a.send([]).customers.single.gone, isTrue);
      expect(b.send([]).customers.single.id, shop.id);
      office.saveCustomer(shop, repId: demo.rep.id);
      expect(a.send([]).customers.single.gone, isFalse);
    });

    test('editing a customer never changes the balance', () {
      final phone = TestPhone(office);
      phone.send([phone.collect(4050)]);
      office.saveCustomer(shop, repId: demo.rep.id); // still holds the old balance
      expect(owes(office), 180000);
      office.adjust(shop.id, -30000, 'Paid at the office');
      expect(owes(office), 150000);
      expect(phone.send([]).customers.single.balance, 150000);
    });
  });

  test('a new phone starts from everything the old one sent', () {
    final old = TestPhone(office);
    old.send([old.sale(cartons: 3, paid: 100000)]);
    final now = TestPhone(office);
    expect(now.reply.opening.goodOf(sugar.id), 50);
    expect(now.reply.openingCash, 100000);
    expect(now.reply.news.customers.firstWhere((c) => c.id == shop.id).balance, shop.balance + 5000);
  });
}
