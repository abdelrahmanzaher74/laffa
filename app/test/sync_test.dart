import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laffa/data/database.dart';
import 'package:laffa/data/office_link.dart';
import 'package:laffa/data/van_book.dart';
import 'package:laffa_core/laffa_core.dart';

import 'help.dart';

/// The phone's own database and sender against the real office server, over HTTP on this computer.
void main() {
  late TestOffice office;
  late TestPhone phone;

  setUp(() async {
    office = await TestOffice.open();
    phone = await TestPhone.signedIn(office);
  });
  tearDown(() async {
    await phone.close();
    await office.close();
  });

  /// Nothing waits, and the phone and the office tell the same story.
  Future<void> expectSame({required int receipts}) async {
    expect(await phone.unsent, 0);
    expect(office.office.docs(), hasLength(receipts));
    expect(office.owed, await phone.owed);
    expect(office.sugarInVan, await phone.sugarInVan);
    expect(office.office.reps().first.cash, (await phone.book.read())!.cashInHand);
    expect(office.office.missingSheets(), isEmpty);
  }

  test('a sale and a collection reach the office', () async {
    await phone.sell(paid: 10000);
    await phone.collect(5000);
    expect(await phone.unsent, 2);
    expect(await phone.owed, shop.balance + 25000 - 5000, reason: 'the phone counts it before the office does');
    await phone.sender.send();
    await expectSame(receipts: 2);
  });

  test('the connection breaks before the answer arrives', () async {
    await phone.sell();
    phone.link.loseAnswers = 1;
    await phone.sender.send();
    expect(phone.sender.state.problem, LinkProblem.noConnection);
    expect(office.office.docs(), hasLength(1), reason: 'the office has it');
    expect(await phone.unsent, 1, reason: 'the phone cannot know that, so it keeps it');
    expect(await phone.owed, shop.balance + 35000);

    await phone.sender.send();
    expect(phone.sender.state.problem, isNull);
    await expectSame(receipts: 1);
    expect(office.owed, shop.balance + 35000, reason: 'one sale, not two');
  });

  test('the answer is lost several times, with new receipts in between', () async {
    for (var i = 0; i < 5; i++) {
      await phone.sell(paid: 1000 * i);
      phone.link.loseAnswers = 1;
      await phone.sender.send();
      await phone.collect(700);
    }
    await phone.sender.send();
    await expectSame(receipts: 10);
  });

  test('a receipt written while the office is answering is neither lost nor counted twice', () async {
    await phone.sell();
    phone.link.beforeAnswer = () async {
      phone.link.beforeAnswer = null;
      await phone.collect(1234);
      expect(await phone.owed, shop.balance + 35000 - 1234);
    };
    await phone.sender.send();
    await expectSame(receipts: 2);
    expect(office.owed, shop.balance + 35000 - 1234);
  });

  test('the office is down for a day', () async {
    await office.stop();
    for (var i = 0; i < 130; i++) {
      i.isEven ? await phone.collect(100 + i) : await phone.book.sell(id: newId(), customerId: shop.id, lines: [line(sugar, pieces: 1)], discount: 0, paid: 0);
      if (i % 40 == 0) await phone.sender.send();
    }
    expect(phone.sender.state.problem, LinkProblem.noConnection);
    expect(await phone.unsent, 130);
    await office.startAgain();
    await phone.sender.send();
    await expectSame(receipts: 130);
    expect(phone.link.requests, greaterThanOrEqualTo(2), reason: 'more than fits in one request');
  });

  test('the app is killed after the office got the receipts and before it heard so', () async {
    final folder = await Directory.systemTemp.createTemp('laffa');
    addTearDown(() => folder.delete(recursive: true));
    VanBook open() => VanBook(LaffaDatabase(NativeDatabase(File('${folder.path}/phone.db'))));

    final before = await TestPhone.signedIn(office, book: open());
    await before.sell(paid: 35000);
    await before.collect(5000);
    before.link.loseAnswers = 1; // the process is gone, so nobody reads the answer
    await before.sender.send();
    await before.close();
    expect(office.office.docs(), hasLength(2));

    final after = TestPhone.reopened(open());
    addTearDown(after.close);
    expect(await after.unsent, 2);
    expect(await after.owed, shop.balance - 5000);
    await after.sender.send();
    expect(await after.unsent, 0);
    expect(office.office.docs(), hasLength(2));
    expect(office.owed, shop.balance - 5000);
    expect((await after.sell()).sheet, 3, reason: 'the numbers go on where they stopped');
  });

  test('several reps offline together never write the same number', () async {
    final others = [
      await TestPhone.signedIn(office, rep: demo.secondRep),
      await TestPhone.signedIn(office, rep: demo.secondRep),
    ];
    final numbers = <String>[];
    for (final p in [phone, ...others]) {
      for (var i = 0; i < 20; i++) {
        final Doc doc = p == phone ? await p.collect(100) : await p.book.collect(id: newId(), customerId: demo.customers[7].id, amount: 100);
        numbers.add(doc.number);
      }
    }
    expect(numbers.toSet(), hasLength(60));
    for (final p in [...others, phone]) {
      await p.sender.send();
      expect(await p.unsent, 0);
      if (p != phone) await p.close();
    }
    expect(office.office.docs(), hasLength(60));
  });

  test('a load and a new price arrive, and a load that comes twice counts once', () async {
    office.office.loadVan(demo.rep.id, {sugar.id: 20});
    office.office.saveProduct(Product(id: sugar.id, name: sugar.name, perCarton: 10, piecePrice: 4000, cartonPrice: 39000));
    phone.link.loseAnswers = 1;
    await phone.sender.send();
    expect(await phone.sugarInVan, 80);
    await phone.sender.send();
    await phone.sender.send();
    expect(await phone.sugarInVan, 100);
    final now = (await phone.book.read())!;
    expect(now.products.firstWhere((p) => p.id == sugar.id).cartonPrice, 39000);
    expect(now.today.lines.firstWhere((l) => l.productId == sugar.id).loaded, 20);
  });

  test('the office corrects a balance while the phone is offline: both changes stay', () async {
    phone.link.offline = true;
    await phone.collect(10000);
    office.office.adjust(shop.id, -20000, 'Paid at the office');
    await phone.sender.send();
    expect(await phone.owed, shop.balance - 10000);
    phone.link.offline = false;
    await phone.sender.send();
    expect(await phone.owed, shop.balance - 30000);
    await expectSame(receipts: 1);
  });

  test('a day that was closed offline', () async {
    await phone.sell(cartons: 2, paid: 70000);
    final day = (await phone.book.read())!.today;
    await phone.book.closeDay(
      id: newId(),
      seen: day,
      counted: {sugar.id: 59},
      countedDamaged: const {},
      countedCash: 69900,
    );
    await phone.sell(cartons: 1, paid: 35000);
    expect(await phone.sugarInVan, 49);
    expect((await phone.book.read())!.cashInHand, 35000);
    await phone.sender.send();
    await expectSame(receipts: 3);
  });

  test('something else answers, such as a hotel sign-in page', () async {
    final hotel = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => hotel.close(force: true));
    var answer = '<html>Welcome! Sign in to our Wi-Fi</html>';
    List<int>? page;
    hotel.listen((request) async {
      await request.drain<void>();
      request.response.add(page ?? utf8.encode(answer));
      await request.response.close();
    });
    final link = HttpOfficeLink(), request = SyncRequest(cursor: 0, docs: const []);
    final at = Uri.parse('http://127.0.0.1:${hotel.port}');
    Matcher trouble() => throwsA(isA<LinkException>().having((e) => e.problem, 'problem', LinkProblem.trouble));
    await expectLater(link.sync(at, 't', request), trouble());
    page = [0xe3, 0xd1, 0xcd, 0xc8, 0xc7]; // a greeting in Windows-1256, which is not valid UTF-8
    await expectLater(link.sync(at, 't', request), trouble());
    page = null;
    answer = '{"accepted": "everything"}';
    await expectLater(link.sync(at, 't', request), trouble());
    answer = jsonEncode({'ok': true});
    await expectLater(link.signIn(at, const SignInRequest(code: '1', device: 'd')), trouble());
  });

  test('something nobody thought of goes wrong: the receipts stay, and sending goes on', () async {
    await phone.sell();
    phone.link.beforeAnswer = () async => throw StateError('surprise');
    await phone.sender.send();
    expect(phone.sender.state.busy, isFalse);
    expect(phone.sender.state.problem, LinkProblem.trouble);
    expect(await phone.unsent, 1);
    phone.link.beforeAnswer = null;
    await phone.sender.send();
    expect(phone.sender.state.problem, isNull);
    await expectSame(receipts: 1);
  });

  test('a phone that the office does not know keeps its receipts', () async {
    await phone.sell();
    final stranger = TestPhone.reopened(phone.book);
    final other = await TestOffice.open();
    addTearDown(other.close);
    await phone.book.start(
      SignInReply(
        token: 'unknown',
        book: 1,
        opening: Stock(good: demo.load),
        openingCash: 0,
        news: SyncReply(cursor: 0, customers: demo.customers, products: demo.products, rep: demo.rep, company: demo.company),
      ),
      other.address,
    );
    await phone.sell();
    await stranger.sender.send();
    expect(stranger.sender.state.problem, LinkProblem.signedOut);
    expect(await phone.unsent, 1);
  });

  test('signing out is refused until the office has everything', () async {
    await phone.sell();
    await expectLater(phone.book.leave(), throwsA(isA<NotSavedException>()));
    await phone.sender.send();
    await phone.book.leave();
    expect(await phone.book.read(), isNull);
  });

  test('a wrong code and a used code', () async {
    Future<LinkProblem?> tryCode(String code, String device) async {
      try {
        await phone.link.signIn(office.address, SignInRequest(code: code, device: device));
        return null;
      } on LinkException catch (e) {
        return e.problem;
      }
    }

    expect(await tryCode('00000000', 'x'), LinkProblem.wrongCode);
    final code = office.office.newCode(demo.secondRep.id);
    expect(await tryCode(code, 'x'), isNull);
    expect(await tryCode(code, 'x'), isNull, reason: 'the first answer may have been lost');
    expect(await tryCode(code, 'y'), LinkProblem.codeUsed);
  });
}
