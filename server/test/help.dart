import 'dart:convert';
import 'dart:math';

import 'package:laffa_core/laffa_core.dart';
import 'package:laffa_server/laffa_server.dart';
import 'package:sqlite3/sqlite3.dart';

final demo = DemoCompany(arabic: false);
final shop = demo.customers.first; // owes 1,840.50, may owe 5,000
final sugar = demo.products[1]; // 10 in a carton, 36.00 each, 350.00 a carton

Office newOffice() {
  final office = Office(sqlite3.openInMemory(), passwordRounds: 10);
  fillWithDemo(office, arabic: false);
  return office;
}

/// A phone as the server sees it: it writes sheets in order.
class TestPhone {
  TestPhone(this.office, {Rep? rep, String? device}) : reply = _signIn(office, rep ?? demo.rep, device);

  static SignInReply _signIn(Office office, Rep rep, String? device) => office.signIn(
    SignInRequest(code: office.newCode(rep.id), device: device ?? 'phone-${Random().nextInt(1 << 31)}'),
  );

  final Office office;
  final SignInReply reply;
  var sheet = 0;
  late var cursor = reply.news.cursor;

  int get book => reply.book;

  Sale sale({int cartons = 1, int pieces = 0, int discount = 0, int? paid, Customer? to, int? price}) {
    final line = Line(
      productId: sugar.id,
      name: sugar.name,
      perCarton: sugar.perCarton,
      cartonPrice: price ?? sugar.cartonPrice,
      piecePrice: sugar.piecePrice,
      cartons: cartons,
      pieces: pieces,
    );
    return Sale(
      id: newId(),
      book: book,
      sheet: ++sheet,
      at: DateTime.now(),
      customerId: (to ?? shop).id,
      customerName: (to ?? shop).name,
      lines: [line],
      discount: discount,
      paid: paid ?? line.total - discount,
      balanceAfter: 0,
    );
  }

  Collection collect(int amount) => Collection(
    id: newId(),
    book: book,
    sheet: ++sheet,
    at: DateTime.now(),
    customerId: shop.id,
    customerName: shop.name,
    amount: amount,
    balanceAfter: 0,
  );

  SyncReply send(List<Doc> docs) => sendJson([for (final d in docs) d.toJson()]);

  SyncReply sendJson(List<Map<String, dynamic>> docs) {
    final phone = office.phoneWith(reply.token)!;
    // Through JSON, as on the network
    final request = SyncRequest(cursor: cursor, docs: docs).toJson();
    final answer = office.sync(phone, SyncRequest.fromJson(jsonDecode(jsonEncode(request)) as Map<String, dynamic>));
    cursor = answer.cursor;
    return answer;
  }
}

int owes(Office office, [String? id]) =>
    office.customers().firstWhere((c) => c.customer.id == (id ?? shop.id)).customer.balance;
