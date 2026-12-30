import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:laffa/data/database.dart';
import 'package:laffa/data/office_link.dart';
import 'package:laffa/data/van_book.dart';
import 'package:laffa/state/sender.dart';
import 'package:laffa_core/laffa_core.dart';
import 'package:laffa_server/laffa_server.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:sqlite3/sqlite3.dart' show sqlite3;

final demo = DemoCompany(arabic: false);
final shop = demo.customers.first; // owes 1,840.50, may owe 5,000
final sugar = demo.products[1]; // 10 in a carton, 36.00 each, 350.00 a carton; 80 in the van

Line line(Product p, {int cartons = 0, int pieces = 0, bool damaged = false}) => Line(
  productId: p.id,
  name: p.name,
  perCarton: p.perCarton,
  cartonPrice: p.cartonPrice,
  piecePrice: p.piecePrice,
  cartons: cartons,
  pieces: pieces,
  damaged: damaged,
);

VanBook memoryBook() => VanBook(LaffaDatabase(NativeDatabase.memory()));

/// A real office on this computer, reached over real HTTP.
class TestOffice {
  TestOffice._(this.office, this._server);

  static Future<TestOffice> open() async {
    final office = Office(sqlite3.openInMemory(), passwordRounds: 10);
    fillWithDemo(office, arabic: false);
    return TestOffice._(office, await io.serve(OfficeWeb(office).call, InternetAddress.loopbackIPv4, 0));
  }

  final Office office;
  HttpServer _server;
  late final int _port = _server.port;

  Uri get address => Uri.parse('http://127.0.0.1:$_port');

  Future<void> stop() => _server.close(force: true);
  Future<void> startAgain() async => _server = await io.serve(OfficeWeb(office).call, InternetAddress.loopbackIPv4, _port);

  Future<void> close() async {
    await stop();
    office.close();
  }

  int get owed => office.customers().firstWhere((c) => c.customer.id == shop.id).customer.balance;
  int get sugarInVan => office.van(demo.rep.id).goodOf(sugar.id);
}

/// The real way to the office, with a hand on the cable.
class ShakyLink implements OfficeLink {
  ShakyLink([OfficeLink? link]) : _link = link ?? HttpOfficeLink(patience: const Duration(seconds: 5));

  final OfficeLink _link;

  /// The office gets the request, and the answer never arrives.
  var loseAnswers = 0;
  var offline = false;
  var requests = 0;

  /// Runs after the office answered and before the phone hears it.
  Future<void> Function()? beforeAnswer;

  Future<T> _pass<T>(Future<T> Function() go) async {
    if (offline) throw const LinkException(LinkProblem.noConnection);
    requests++;
    final answer = await go();
    await beforeAnswer?.call();
    if (loseAnswers > 0) {
      loseAnswers--;
      throw const LinkException(LinkProblem.noConnection);
    }
    return answer;
  }

  @override
  Future<SignInReply> signIn(Uri office, SignInRequest request) => _pass(() => _link.signIn(office, request));

  @override
  Future<SyncReply> sync(Uri office, String token, SyncRequest request) =>
      _pass(() => _link.sync(office, token, request));
}

/// A phone that is signed in to a [TestOffice].
class TestPhone {
  TestPhone._(this.book, this.link) : sender = Sender(book, link, link, automatic: false);

  static Future<TestPhone> signedIn(TestOffice office, {VanBook? book, Rep? rep}) async {
    final link = ShakyLink();
    final phone = TestPhone._(book ?? memoryBook(), link);
    final code = office.office.newCode((rep ?? demo.rep).id);
    await phone.book.start(await link.signIn(office.address, SignInRequest(code: code, device: newId())), office.address);
    return phone;
  }

  /// The same phone after its process died: only the file is left.
  static TestPhone reopened(VanBook book) => TestPhone._(book, ShakyLink());

  final VanBook book;
  final ShakyLink link;
  final Sender sender;

  Future<Sale> sell({int cartons = 1, int paid = 0, int discount = 0}) => book.sell(
    id: newId(),
    customerId: shop.id,
    lines: [line(sugar, cartons: cartons)],
    discount: discount,
    paid: paid,
  );

  Future<Collection> collect(int amount) => book.collect(id: newId(), customerId: shop.id, amount: amount);

  Future<int> get owed async => (await book.read())!.customer(shop.id)!.balance;
  Future<int> get sugarInVan async => (await book.read())!.van.goodOf(sugar.id);
  Future<int> get unsent async => (await book.read())!.unsent;

  Future<void> close() async {
    await sender.close();
    await book.close();
  }
}
