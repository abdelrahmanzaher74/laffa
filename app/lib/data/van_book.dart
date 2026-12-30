import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:laffa_core/laffa_core.dart';

import 'database.dart';
import 'snapshot.dart';

/// Why something was not saved. The screens check first, so a person sees this only
/// when something changed under their hands.
enum NotSaved {
  rules,

  /// Goods arrived or a receipt was written while the rep was counting.
  dayChanged,
  unsentLeft,
}

class NotSavedException implements Exception {
  const NotSavedException(this.why);
  final NotSaved why;

  @override
  String toString() => 'NotSavedException(${why.name})';
}

/// The rep's book on this phone: everything is written here first, with or
/// without a connection. Each method is one transaction.
class VanBook {
  VanBook(this._db, {DateTime Function()? clock}) : now = clock ?? DateTime.now;

  final LaffaDatabase _db;
  final DateTime Function() now;

  static const _entriesShown = 400;

  Future<void> close() => _db.close();

  // Reading

  /// Null while nobody is signed in. A new value follows every change.
  Stream<Snapshot?> watch() => _db
      .customSelect('SELECT 1', readsFrom: {..._db.allTables})
      .watch()
      .asyncMap((_) => read());

  Future<Snapshot?> read() => _db.transaction(() async {
    final account = await _db.select(_db.accounts).getSingleOrNull();
    if (account == null) return null;
    final day = await _openDay();
    final products = await _products();
    final loads = await _loads(day.id);
    final docs = await (_db.select(_db.docs)
          ..orderBy([(d) => OrderingTerm.desc(d.sheet)])
          ..where((d) => d.day.equals(day.id) | d.sheet.isBiggerThanValue(account.nextSheet - _entriesShown)))
        .get();
    final outbox = {for (final row in await _db.select(_db.outbox).get()) row.doc: row.problem};
    final entries = [
      for (final row in docs)
        Entry(
          _doc(row.body),
          !outbox.containsKey(row.id)
              ? Delivery.arrived
              : outbox[row.id] == null
              ? Delivery.waiting
              : Delivery.refused,
          today: row.day == day.id,
        ),
    ];
    final unsent = await _unsentBalances();
    final customers = await (_db.select(_db.customers)..orderBy([(c) => OrderingTerm.asc(c.position), (c) => OrderingTerm.asc(c.name)])).get();
    final today = _report(day, products, loads, [for (final e in entries.reversed) if (e.today) e.doc]);
    return Snapshot(
      rep: Rep.fromJson(_json(account.rep)),
      company: Company.fromJson(_json(account.company)),
      book: account.book,
      demo: account.office.isEmpty,
      practiceNetwork: await setting('practice_network') == 'on',
      lastSent: account.lastSent,
      products: products,
      customers: [for (final c in customers) _customer(c, unsent[c.id] ?? 0)],
      openedAt: day.openedAt,
      today: today,
      loads: loads,
      entries: entries,
      waiting: outbox.values.where((problem) => problem == null).length,
      refused: outbox.values.nonNulls.length,
    );
  });

  Future<DayRow> _openDay() => (_db.select(_db.days)..where((d) => d.closedAt.isNull())).getSingle();

  Future<List<Product>> _products() async => [
    for (final p in await (_db.select(_db.products)..orderBy([(p) => OrderingTerm.asc(p.rowId)])).get())
      Product(
        id: p.id,
        name: p.name,
        perCarton: p.perCarton,
        piecePrice: p.piecePrice,
        cartonPrice: p.cartonPrice,
        active: p.active,
      ),
  ];

  Future<List<Load>> _loads(int day) async => [
    for (final row in await (_db.select(_db.loads)..where((l) => l.day.equals(day))).get()) Load.fromJson(_json(row.body)),
  ];

  Future<List<Doc>> _docsOf(int day) async => [
    for (final row in await (_db.select(_db.docs)..where((d) => d.day.equals(day))..orderBy([(d) => OrderingTerm.asc(d.sheet)])).get())
      _doc(row.body),
  ];

  /// What each customer's balance gains from documents that the office has not counted yet.
  Future<Map<String, int>> _unsentBalances() async {
    final rows = await _db.select(_db.outbox).join([innerJoin(_db.docs, _db.docs.id.equalsExp(_db.outbox.doc))]).get();
    final sums = <String, int>{};
    for (final row in rows) {
      final doc = _doc(row.readTable(_db.docs).body);
      if (doc.customerId case final id?) sums[id] = (sums[id] ?? 0) + doc.balanceChange;
    }
    return sums;
  }

  Customer _customer(CustomerRow c, int unsent) => Customer(
    id: c.id,
    name: c.name,
    address: c.address,
    phone: c.phone,
    balance: c.officeBalance + unsent,
    creditLimit: c.creditLimit,
    days: c.days,
    position: c.position,
  );

  DayReport _report(DayRow day, List<Product> products, List<Load> loads, List<Doc> docs) => DayReport.of(
    opening: Stock.fromJson(_json(day.opening)),
    openingCash: day.openingCash,
    products: products,
    loads: loads,
    docs: docs,
  );

  Future<DayReport> _today() async {
    final day = await _openDay();
    return _report(day, await _products(), await _loads(day.id), await _docsOf(day.id));
  }

  // Starting and leaving

  Future<void> start(SignInReply reply, Uri office) => _db.transaction(() async {
    await _begin(
      office: office.toString(),
      token: reply.token,
      book: reply.book,
      opening: reply.opening,
      openingCash: reply.openingCash,
      news: reply.news,
    );
  });

  Future<void> startDemo({required bool arabic}) => _db.transaction(() async {
    final demo = DemoCompany(arabic: arabic);
    await saveSetting('practice_network', 'off');
    await _begin(
      office: '',
      token: '',
      book: 1,
      opening: Stock.empty,
      openingCash: 0,
      news: SyncReply(
        cursor: 0,
        products: demo.products,
        customers: demo.customers,
        loads: [Load(id: newId(), at: now(), pieces: demo.load)],
        rep: demo.rep,
        company: demo.company,
      ),
    );
  });

  Future<void> _begin({
    required String office,
    required String token,
    required int book,
    required Stock opening,
    required int openingCash,
    required SyncReply news,
  }) async {
    await _wipe();
    await _db.into(_db.accounts).insert(
      AccountsCompanion.insert(
        office: office,
        token: token,
        book: book,
        cursor: news.cursor,
        rep: jsonEncode(news.rep.toJson()),
        company: jsonEncode(news.company.toJson()),
      ),
    );
    await _db.into(_db.days).insert(
      DaysCompanion.insert(openedAt: now(), opening: jsonEncode(opening.toJson()), openingCash: Value(openingCash)),
    );
    await _learn(news);
  }

  /// Signs out. Refused while anything is still only on this phone; the demo has no office, so it may go.
  Future<void> leave() => _db.transaction(() async {
    final account = await _db.select(_db.accounts).getSingle();
    final unsent = await _db.select(_db.outbox).get();
    if (account.office.isNotEmpty && unsent.isNotEmpty) throw const NotSavedException(NotSaved.unsentLeft);
    await _wipe();
  });

  Future<void> _wipe() async {
    for (final table in <TableInfo<Table, Object?>>[_db.outbox, _db.docs, _db.loads, _db.days, _db.customers, _db.products, _db.accounts]) {
      await _db.delete(table).go();
    }
  }

  Future<String?> setting(String name) async =>
      (await (_db.select(_db.settings)..where((s) => s.name.equals(name))).getSingleOrNull())?.value;

  Future<void> saveSetting(String name, String value) =>
      _db.into(_db.settings).insertOnConflictUpdate(SettingRow(name: name, value: value));

  // Writing receipts. [id] is made when the screen opens, so pressing Save twice writes one receipt.

  Future<Sale> sell({
    required String id,
    required String customerId,
    required List<Line> lines,
    required int discount,
    required int paid,
  }) => _write(id, (at, book, sheet) async {
    final customer = await _customerNow(customerId);
    final check = SaleCheck(
      lines: lines,
      van: (await _today()).stock,
      discount: discount,
      discountLimit: (await _rep()).discountLimit,
      paid: paid,
      balance: customer.balance,
      creditLimit: customer.creditLimit,
    );
    if (!check.allowed) throw const NotSavedException(NotSaved.rules);
    return Sale(
      id: id,
      book: book,
      sheet: sheet,
      at: at,
      customerId: customer.id,
      customerName: customer.name,
      lines: lines,
      discount: discount,
      paid: paid,
      balanceAfter: check.balanceAfter,
    );
  });

  Future<GoodsReturn> takeBack({
    required String id,
    required String customerId,
    required List<Line> lines,
    required int deduction,
    required int refunded,
  }) => _write(id, (at, book, sheet) async {
    final customer = await _customerNow(customerId);
    final check = ReturnCheck(
      lines: lines,
      deduction: deduction,
      refunded: refunded,
      balance: customer.balance,
      cashInHand: (await _today()).expectedCash,
    );
    if (!check.allowed) throw const NotSavedException(NotSaved.rules);
    return GoodsReturn(
      id: id,
      book: book,
      sheet: sheet,
      at: at,
      customerId: customer.id,
      customerName: customer.name,
      lines: lines,
      deduction: deduction,
      refunded: refunded,
      balanceAfter: check.balanceAfter,
    );
  });

  Future<Collection> collect({required String id, required String customerId, required int amount}) =>
      _write(id, (at, book, sheet) async {
        final customer = await _customerNow(customerId);
        if (amount <= 0 || amount > maxMoney) throw const NotSavedException(NotSaved.rules);
        return Collection(
          id: id,
          book: book,
          sheet: sheet,
          at: at,
          customerId: customer.id,
          customerName: customer.name,
          amount: amount,
          balanceAfter: customer.balance - amount,
        );
      });

  /// Ends the day and opens the next one with what was counted. [seen] is the report
  /// that the rep counted against; if it is no longer true, nothing is saved.
  Future<DayClose> closeDay({
    required String id,
    required DayReport seen,
    required Map<String, int> counted,
    required Map<String, int> countedDamaged,
    required int countedCash,
  }) async {
    final close = await _write(id, (at, book, sheet) async {
      final day = await _openDay();
      final report = await _today();
      if (report.stock != seen.stock || report.expectedCash != seen.expectedCash) {
        throw const NotSavedException(NotSaved.dayChanged);
      }
      return DayClose(
        id: id,
        book: book,
        sheet: sheet,
        at: at,
        openedAt: day.openedAt,
        lines: [
          for (final l in report.lines)
            l.withCount(
              counted: counted[l.productId] ?? l.expected,
              countedDamaged: countedDamaged[l.productId] ?? l.damaged,
            ),
        ],
        openingCash: report.openingCash,
        cashSales: report.cashSales,
        collected: report.collected,
        refunded: report.refunded,
        countedCash: countedCash,
      );
    });
    return close;
  }

  Future<T> _write<T extends Doc>(String id, Future<T> Function(DateTime at, int book, int sheet) make) =>
      _db.transaction(() async {
        final saved = await (_db.select(_db.docs)..where((d) => d.id.equals(id))).getSingleOrNull();
        if (saved != null) return _doc(saved.body) as T;

        final account = await _db.select(_db.accounts).getSingle();
        final day = await _openDay();
        final doc = await make(now(), account.book, account.nextSheet);
        await _db.into(_db.docs).insert(
          DocsCompanion.insert(id: doc.id, sheet: doc.sheet, day: day.id, body: jsonEncode(doc.toJson())),
        );
        await _db.into(_db.outbox).insert(OutboxCompanion.insert(doc: doc.id));
        await _db.update(_db.accounts).write(AccountsCompanion(nextSheet: Value(account.nextSheet + 1)));
        if (doc is DayClose) await _nextDay(day, doc);
        return doc;
      });

  Future<void> _nextDay(DayRow day, DayClose close) async {
    await (_db.update(_db.days)..where((d) => d.id.equals(day.id))).write(DaysCompanion(closedAt: Value(close.at)));
    final left = Stock(good: {for (final l in close.lines) if (l.counted != 0) l.productId: l.counted});
    await _db.into(_db.days).insert(DaysCompanion.insert(openedAt: close.at, opening: jsonEncode(left.toJson())));
  }

  Future<Customer> _customerNow(String id) async {
    final row = await (_db.select(_db.customers)..where((c) => c.id.equals(id))).getSingleOrNull();
    if (row == null) throw const NotSavedException(NotSaved.rules);
    return _customer(row, (await _unsentBalances())[id] ?? 0);
  }

  Future<Rep> _rep() async => Rep.fromJson(_json((await _db.select(_db.accounts).getSingle()).rep));

  // The outbox

  Future<({Uri office, String token, SyncRequest request})?> nextBatch() => _db.transaction(() async {
    final account = await _db.select(_db.accounts).getSingleOrNull();
    if (account == null) return null;
    final rows = await (_db.select(_db.outbox).join([innerJoin(_db.docs, _db.docs.id.equalsExp(_db.outbox.doc))])
          ..where(_db.outbox.problem.isNull())
          ..orderBy([OrderingTerm.asc(_db.outbox.position)])
          ..limit(syncBatch))
        .get();
    return (
      office: Uri.parse(account.office),
      token: account.token,
      request: SyncRequest(cursor: account.cursor, docs: [for (final row in rows) _json(row.readTable(_db.docs).body)]),
    );
  });

  /// Takes in the office's answer as one step: a document leaves the outbox in the
  /// same moment that the balance which already includes it arrives.
  /// [token] is the sign-in that asked, in case the rep signed out meanwhile.
  Future<void> apply(SyncReply reply, {required String token}) => _db.transaction(() async {
    final account = await _db.select(_db.accounts).getSingleOrNull();
    if (account == null || account.token != token) return;
    await (_db.delete(_db.outbox)..where((o) => o.doc.isIn(reply.accepted))).go();
    for (final refusal in reply.refused) {
      await (_db.update(_db.outbox)..where((o) => o.doc.equals(refusal.id))).write(OutboxCompanion(problem: Value(refusal.reason)));
    }
    await _learn(reply);
    await _db.update(_db.accounts).write(
      AccountsCompanion(
        cursor: Value(reply.cursor),
        rep: Value(jsonEncode(reply.rep.toJson())),
        company: Value(jsonEncode(reply.company.toJson())),
        lastSent: Value(now()),
      ),
    );
  });

  /// Lets refused documents try again, for example after the office was updated.
  Future<void> retryRefused() => _db.update(_db.outbox).write(const OutboxCompanion(problem: Value(null)));

  Future<void> _learn(SyncReply news) async {
    for (final p in news.products) {
      await _db.into(_db.products).insertOnConflictUpdate(
        ProductRow(
          id: p.id,
          name: p.name,
          perCarton: p.perCarton,
          piecePrice: p.piecePrice,
          cartonPrice: p.cartonPrice,
          active: p.active,
        ),
      );
    }
    for (final c in news.customers) {
      if (c.gone) {
        await (_db.delete(_db.customers)..where((row) => row.id.equals(c.id))).go();
        continue;
      }
      await _db.into(_db.customers).insertOnConflictUpdate(
        CustomerRow(
          id: c.id,
          name: c.name,
          address: c.address,
          phone: c.phone,
          officeBalance: c.balance,
          creditLimit: c.creditLimit,
          days: c.days,
          position: c.position,
        ),
      );
    }
    final day = await _openDay();
    for (final load in news.loads) {
      // The same load may come twice when an answer was lost. It counts once
      await _db.into(_db.loads).insert(
        LoadsCompanion.insert(id: load.id, day: day.id, body: jsonEncode(load.toJson())),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }
}

Map<String, dynamic> _json(String text) => jsonDecode(text) as Map<String, dynamic>;
Doc _doc(String body) => Doc.fromJson(_json(body));
