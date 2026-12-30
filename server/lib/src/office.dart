import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:laffa_core/laffa_core.dart';
import 'package:sqlite3/sqlite3.dart';

import 'password.dart';

/// Why a phone could not sign in.
class SignInRefused implements Exception {
  const SignInRefused(this.reason);

  /// `wrong_code` or `code_used`.
  final String reason;
}

/// A phone that signed in, and the receipt book it writes in.
typedef Phone = ({int book, String repId});

/// The office's records. One SQLite file, and every change is one transaction.
///
/// Who may change what is fixed, so the office and a phone never edit the same thing:
/// the office owns products, prices, customers, limits and loads; a phone owns what
/// happened in the shops. Balances and stock are sums of both, never overwritten.
class Office {
  Office(this._db, {DateTime Function()? clock, this.passwordRounds = 150000}) : _now = clock ?? DateTime.now {
    _db.execute('PRAGMA journal_mode = WAL');
    _db.execute('PRAGMA foreign_keys = ON');
    _db.execute(_tables);
  }

  final Database _db;
  final int passwordRounds;
  final DateTime Function() _now;

  static const _tables = '''
    CREATE TABLE IF NOT EXISTS meta (name TEXT PRIMARY KEY, value TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS products (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, per_carton INTEGER NOT NULL, piece_price INTEGER NOT NULL,
      carton_price INTEGER NOT NULL, active INTEGER NOT NULL DEFAULT 1, rev INTEGER NOT NULL);
    CREATE TABLE IF NOT EXISTS reps (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, discount_limit INTEGER NOT NULL, cash INTEGER NOT NULL DEFAULT 0,
      code_hash TEXT UNIQUE, code_device TEXT);
    CREATE TABLE IF NOT EXISTS customers (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, address TEXT NOT NULL, phone TEXT NOT NULL, credit_limit INTEGER,
      balance INTEGER NOT NULL, days INTEGER NOT NULL, position INTEGER NOT NULL,
      rep_id TEXT REFERENCES reps, rev INTEGER NOT NULL);
    CREATE TABLE IF NOT EXISTS moves (
      customer_id TEXT NOT NULL REFERENCES customers, from_rep TEXT NOT NULL REFERENCES reps, rev INTEGER NOT NULL);
    CREATE TABLE IF NOT EXISTS adjustments (
      id INTEGER PRIMARY KEY, customer_id TEXT NOT NULL REFERENCES customers, at TEXT NOT NULL,
      amount INTEGER NOT NULL, note TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS books (
      number INTEGER PRIMARY KEY, rep_id TEXT NOT NULL REFERENCES reps, device TEXT NOT NULL,
      token_hash TEXT NOT NULL UNIQUE, opening TEXT NOT NULL, opening_cash INTEGER NOT NULL, since INTEGER NOT NULL,
      opened_at TEXT NOT NULL, last_seen TEXT);
    CREATE TABLE IF NOT EXISTS loads (
      id TEXT PRIMARY KEY, rep_id TEXT NOT NULL REFERENCES reps, at TEXT NOT NULL, pieces TEXT NOT NULL,
      rev INTEGER NOT NULL);
    CREATE TABLE IF NOT EXISTS van (
      rep_id TEXT NOT NULL REFERENCES reps, product_id TEXT NOT NULL, good INTEGER NOT NULL DEFAULT 0,
      damaged INTEGER NOT NULL DEFAULT 0, PRIMARY KEY (rep_id, product_id));
    CREATE TABLE IF NOT EXISTS docs (
      id TEXT PRIMARY KEY, rep_id TEXT NOT NULL REFERENCES reps, book INTEGER NOT NULL REFERENCES books,
      sheet INTEGER NOT NULL, kind TEXT NOT NULL, customer_id TEXT, at TEXT NOT NULL, received_at TEXT NOT NULL,
      total INTEGER NOT NULL, cash INTEGER NOT NULL, flags TEXT NOT NULL, body TEXT NOT NULL,
      UNIQUE (book, sheet));
    CREATE INDEX IF NOT EXISTS docs_at ON docs (at);
    CREATE INDEX IF NOT EXISTS docs_customer ON docs (customer_id);
  ''';

  void close() => _db.close();

  T _together<T>(T Function() work) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      final result = work();
      _db.execute('COMMIT');
      return result;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  Row? _one(String sql, [List<Object?> values = const []]) => _db.select(sql, values).firstOrNull;

  // Settings

  String? _meta(String name) => _one('SELECT value FROM meta WHERE name = ?', [name])?['value'] as String?;

  void _setMeta(String name, String value) =>
      _db.execute('INSERT INTO meta VALUES (?, ?) ON CONFLICT DO UPDATE SET value = excluded.value', [name, value]);

  /// Grows with every change, so a phone can ask for what is newer than it knows.
  int get _rev => int.parse(_meta('rev') ?? '0');

  int _nextRev() {
    final next = _rev + 1;
    _setMeta('rev', '$next');
    return next;
  }

  Company get company => Company(name: _meta('company') ?? 'Laffa', phone: _meta('company_phone') ?? '');

  void saveCompany(Company company) => _together(() {
    _setMeta('company', company.name);
    _setMeta('company_phone', company.phone);
  });

  bool get hasPassword => _meta('password') != null;
  void setPassword(String password) => _together(() {
    _setMeta('password', hashPassword(password, rounds: passwordRounds));
    _setMeta('session_key', newId());
  });
  bool checkPassword(String password) => passwordMatches(password, _meta('password') ?? '');

  /// Signs the office's cookie. A new password makes a new key, which ends every open session.
  String get sessionKey => _meta('session_key')!;

  // Products

  List<Product> products() => [for (final row in _db.select('SELECT * FROM products ORDER BY active DESC, rowid')) _product(row)];

  Product _product(Row row) => Product(
    id: row['id'] as String,
    name: row['name'] as String,
    perCarton: row['per_carton'] as int,
    piecePrice: row['piece_price'] as int,
    cartonPrice: row['carton_price'] as int,
    active: row['active'] == 1,
  );

  void saveProduct(Product p) => _together(() {
    _db.execute(
      'INSERT INTO products VALUES (?, ?, ?, ?, ?, ?, ?) ON CONFLICT DO UPDATE SET name = excluded.name, '
      'per_carton = excluded.per_carton, piece_price = excluded.piece_price, '
      'carton_price = excluded.carton_price, active = excluded.active, rev = excluded.rev',
      [p.id, p.name, p.perCarton, p.piecePrice, p.cartonPrice, p.active ? 1 : 0, _nextRev()],
    );
  });

  // Reps

  List<({Rep rep, int cash, bool waiting, int? book, DateTime? lastSeen})> reps() => [
    for (final row in _db.select(
      'SELECT reps.*, books.number, books.last_seen FROM reps '
      'LEFT JOIN books ON books.number = (SELECT max(number) FROM books WHERE rep_id = reps.id) ORDER BY reps.rowid',
    ))
      (
        rep: _rep(row),
        cash: row['cash'] as int,
        waiting: row['code_hash'] != null && row['code_device'] == null,
        book: row['number'] as int?,
        lastSeen: _time(row['last_seen']),
      ),
  ];

  Rep _rep(Row row) =>
      Rep(id: row['id'] as String, name: row['name'] as String, discountLimit: row['discount_limit'] as int);

  Rep rep(String id) => _rep(_one('SELECT * FROM reps WHERE id = ?', [id])!);

  void saveRep(Rep rep) => _db.execute(
    'INSERT INTO reps (id, name, discount_limit) VALUES (?, ?, ?) '
    'ON CONFLICT DO UPDATE SET name = excluded.name, discount_limit = excluded.discount_limit',
    [rep.id, rep.name, rep.discountLimit],
  );

  /// A new sign-in code of eight digits. It is shown once; only its hash is kept.
  String newCode(String repId) {
    final random = Random.secure();
    while (true) {
      final code = List.generate(8, (_) => random.nextInt(10)).join();
      if (_one('SELECT 1 FROM reps WHERE code_hash = ?', [_hash(code)]) != null) continue;
      _db.execute('UPDATE reps SET code_hash = ?, code_device = NULL WHERE id = ?', [_hash(code), repId]);
      return code;
    }
  }

  // Customers

  List<({Customer customer, String? repId})> customers() => [
    for (final row in _db.select('SELECT * FROM customers ORDER BY rep_id, position, name'))
      (customer: _customer(row), repId: row['rep_id'] as String?),
  ];

  Customer _customer(Row row) => Customer(
    id: row['id'] as String,
    name: row['name'] as String,
    address: row['address'] as String,
    phone: row['phone'] as String,
    balance: row['balance'] as int,
    creditLimit: row['credit_limit'] as int?,
    days: row['days'] as int,
    position: row['position'] as int,
  );

  /// Saves everything except the balance, which only documents and [adjust] change.
  /// For a new customer, the balance is what they already owe.
  void saveCustomer(Customer c, {required String? repId}) => _together(() {
    final rev = _nextRev();
    final before = _one('SELECT rep_id FROM customers WHERE id = ?', [c.id])?['rep_id'] as String?;
    if (before != null && before != repId) {
      _db.execute('INSERT INTO moves VALUES (?, ?, ?)', [c.id, before, rev]);
    }
    _db.execute(
      'INSERT INTO customers VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?) ON CONFLICT DO UPDATE SET name = excluded.name, '
      'address = excluded.address, phone = excluded.phone, credit_limit = excluded.credit_limit, '
      'days = excluded.days, position = excluded.position, rep_id = excluded.rep_id, rev = excluded.rev',
      [c.id, c.name, c.address, c.phone, c.creditLimit, c.balance, c.days, c.position, repId, rev],
    );
  });

  /// A change to a balance that did not happen in a shop: a payment at the office, or a mistake put right.
  void adjust(String customerId, int amount, String note) => _together(() {
    _db.execute('INSERT INTO adjustments (customer_id, at, amount, note) VALUES (?, ?, ?, ?)', [
      customerId,
      _stamp(_now()),
      amount,
      note,
    ]);
    _changeBalance(customerId, amount);
  });

  List<({DateTime at, int amount, String note})> adjustments(String customerId) => [
    for (final row in _db.select('SELECT * FROM adjustments WHERE customer_id = ? ORDER BY id DESC', [customerId]))
      (at: _time(row['at'])!, amount: row['amount'] as int, note: row['note'] as String),
  ];

  bool _changeBalance(String customerId, int amount) {
    _db.execute('UPDATE customers SET balance = balance + ?, rev = ? WHERE id = ?', [amount, _nextRev(), customerId]);
    return _db.updatedRows == 1;
  }

  // Vans

  Stock van(String repId) {
    final rows = _db.select('SELECT * FROM van WHERE rep_id = ?', [repId]);
    return Stock(
      good: {for (final r in rows) if (r['good'] != 0) r['product_id'] as String: r['good'] as int},
      damaged: {for (final r in rows) if (r['damaged'] != 0) r['product_id'] as String: r['damaged'] as int},
    );
  }

  void _changeVan(String repId, Stock change) {
    for (final id in change.products) {
      _db.execute(
        'INSERT INTO van VALUES (?, ?, ?, ?) ON CONFLICT DO UPDATE SET '
        'good = good + excluded.good, damaged = damaged + excluded.damaged',
        [repId, id, change.goodOf(id), change.damagedOf(id)],
      );
    }
  }

  void loadVan(String repId, Map<String, int> pieces) => _together(() {
    final load = Load(id: newId(), at: _now(), pieces: {...pieces}..removeWhere((_, n) => n == 0));
    if (load.pieces.isEmpty) return;
    _db.execute('INSERT INTO loads VALUES (?, ?, ?, ?, ?)', [
      load.id,
      repId,
      _stamp(load.at),
      jsonEncode(load.pieces),
      _nextRev(),
    ]);
    _changeVan(repId, Stock(good: load.pieces));
  });

  List<Load> loads(String repId, {int limit = 20}) => [
    for (final row in _db.select('SELECT * FROM loads WHERE rep_id = ? ORDER BY rev DESC LIMIT ?', [repId, limit])) _load(row),
  ];

  Load _load(Row row) => Load(
    id: row['id'] as String,
    at: _time(row['at'])!,
    pieces: (jsonDecode(row['pieces'] as String) as Map).cast<String, int>(),
  );

  // Phones

  /// Gives a phone a receipt book of its own. The same phone may repeat the
  /// request when the answer was lost, as long as it has sent nothing yet.
  SignInReply signIn(SignInRequest request) => _together(() {
    final code = latinDigits(request.code).replaceAll(RegExp('[^0-9]'), '');
    final row = _one('SELECT * FROM reps WHERE code_hash = ?', [_hash(code)]);
    if (row == null) throw const SignInRefused('wrong_code');
    final repId = row['id'] as String;
    final token = newId() + newId();

    if (row['code_device'] != null) {
      final book = _one(
        'SELECT * FROM books WHERE rep_id = ? AND device = ? AND NOT EXISTS (SELECT 1 FROM docs WHERE book = number)',
        [repId, request.device],
      );
      if (row['code_device'] != request.device || book == null) throw const SignInRefused('code_used');
      _db.execute('UPDATE books SET token_hash = ? WHERE number = ?', [_hash(token), book['number']]);
      return _welcome(token, book);
    }

    _db.execute('UPDATE reps SET code_device = ? WHERE id = ?', [request.device, repId]);
    _db.execute(
      'INSERT INTO books (rep_id, device, token_hash, opening, opening_cash, since, opened_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [repId, request.device, _hash(token), jsonEncode(van(repId).toJson()), row['cash'], _rev, _stamp(_now())],
    );
    return _welcome(token, _one('SELECT * FROM books WHERE number = ?', [_db.lastInsertRowId])!);
  });

  SignInReply _welcome(String token, Row book) => SignInReply(
    token: token,
    book: book['number'] as int,
    opening: Stock.fromJson((jsonDecode(book['opening'] as String) as Map).cast()),
    openingCash: book['opening_cash'] as int,
    news: _news((book: book['number'] as int, repId: book['rep_id'] as String), cursor: 0),
  );

  Phone? phoneWith(String token) {
    final row = _one('SELECT number, rep_id FROM books WHERE token_hash = ?', [_hash(token)]);
    return row == null ? null : (book: row['number'] as int, repId: row['rep_id'] as String);
  }

  /// Takes what happened on a phone and answers with what is new in the office.
  ///
  /// What happened in a shop has happened, so nothing is refused because it breaks a
  /// limit: it is recorded with a flag that the office sees. A document that is already
  /// here is accepted again and changes nothing, so a phone may safely send twice.
  SyncReply sync(Phone phone, SyncRequest request) => _together(() {
    final accepted = <String>[], refused = <Refusal>[];
    for (final json in request.docs) {
      final id = json['id'];
      if (id is! String) continue;
      final reason = _take(phone, json, id);
      reason == null ? accepted.add(id) : refused.add(Refusal(id: id, reason: reason));
    }
    _db.execute('UPDATE books SET last_seen = ? WHERE number = ?', [_stamp(_now()), phone.book]);
    return _news(phone, cursor: request.cursor, accepted: accepted, refused: refused);
  });

  String? _take(Phone phone, Map<String, dynamic> json, String id) {
    final known = _one('SELECT book FROM docs WHERE id = ?', [id]);
    if (known != null) return known['book'] == phone.book ? null : 'wrong_book';
    final Doc doc;
    try {
      doc = Doc.fromJson(json);
    } on FormatException {
      return 'unreadable';
    } on TypeError {
      return 'unreadable';
    }
    if (doc.book != phone.book) return 'wrong_book';
    if (_one('SELECT 1 FROM docs WHERE book = ? AND sheet = ?', [doc.book, doc.sheet]) != null) return 'number_taken';

    final flags = <String>[];
    if (phone.book != _currentBook(phone.repId)) flags.add('late');
    _changeVan(phone.repId, doc.stockChange);
    _db.execute('UPDATE reps SET cash = cash + ? WHERE id = ?', [doc.cashChange, phone.repId]);
    if (doc.customerId case final customerId?) {
      if (!_changeBalance(customerId, doc.balanceChange)) flags.add('customer');
    }
    flags.addAll(_flags(phone, doc));
    _db.execute('INSERT INTO docs VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)', [
      doc.id,
      phone.repId,
      doc.book,
      doc.sheet,
      doc.kind,
      doc.customerId,
      _stamp(doc.at),
      _stamp(_now()),
      doc.total,
      doc.cashChange,
      flags.join(' '),
      jsonEncode(doc.toJson()),
    ]);
    return null;
  }

  int _currentBook(String repId) =>
      _one('SELECT max(number) AS n FROM books WHERE rep_id = ?', [repId])!['n'] as int;

  /// What the office should look at. The document is already recorded.
  Iterable<String> _flags(Phone phone, Doc doc) sync* {
    if (doc is DayClose && !doc.matches) yield 'difference';
    if (doc is! Sale) return;
    if (doc.discount > maxDiscount(doc.subtotal, rep(phone.repId).discountLimit)) yield 'discount';
    final prices = {for (final p in products()) p.id: p};
    if (doc.lines.any((line) {
      final p = prices[line.productId];
      return p == null || p.piecePrice != line.piecePrice || p.cartonPrice != line.cartonPrice;
    })) {
      yield 'price';
    }
    final van = this.van(phone.repId);
    if (doc.lines.any((line) => van.goodOf(line.productId) < 0)) yield 'stock';
    final customer = _one('SELECT * FROM customers WHERE id = ?', [doc.customerId]);
    final limit = customer?['credit_limit'] as int?;
    if (limit != null && doc.balanceChange > 0 && (customer!['balance'] as int) > limit) yield 'credit';
  }

  SyncReply _news(
    Phone phone, {
    required int cursor,
    List<String> accepted = const [],
    List<Refusal> refused = const [],
  }) {
    final since = _one('SELECT since FROM books WHERE number = ?', [phone.book])!['since'] as int;
    final current = phone.book == _currentBook(phone.repId);
    return SyncReply(
      accepted: accepted,
      refused: refused,
      cursor: _rev,
      products: [for (final row in _db.select('SELECT * FROM products WHERE rev > ? ORDER BY rowid', [cursor])) _product(row)],
      customers: [
        for (final row in _db.select(
          'SELECT DISTINCT customer_id FROM moves JOIN customers ON id = customer_id '
          'WHERE from_rep = ?1 AND moves.rev > ?2 AND rep_id IS NOT ?1',
          [phone.repId, cursor],
        ))
          Customer(id: row['customer_id'] as String, name: '', gone: true),
        for (final row in _db.select('SELECT * FROM customers WHERE rep_id = ? AND rev > ?', [phone.repId, cursor])) _customer(row),
      ],
      // Only the phone in use gets new loads. What was loaded before it signed in is in its opening stock
      loads: [
        if (current)
          for (final row in _db.select('SELECT * FROM loads WHERE rep_id = ? AND rev > ? ORDER BY rev', [
            phone.repId,
            max(cursor, since),
          ]))
            _load(row),
      ],
      rep: rep(phone.repId),
      company: company,
    );
  }

  // Reading the records

  List<Record> docs({String? repId, String? kind, String? customerId, DateTime? day, bool flagged = false, int limit = 200}) {
    final where = <String>['1 = 1'];
    final values = <Object?>[];
    void add(String condition, List<Object?> with_) {
      where.add(condition);
      values.addAll(with_);
    }

    if (repId != null) add('rep_id = ?', [repId]);
    if (kind != null) add('kind = ?', [kind]);
    if (customerId != null) add('customer_id = ?', [customerId]);
    if (flagged) add("flags <> ''", []);
    if (day != null) {
      add('at >= ? AND at < ?', [
        _stamp(DateTime(day.year, day.month, day.day)),
        _stamp(DateTime(day.year, day.month, day.day + 1)),
      ]);
    }
    return [
      for (final row in _db.select('SELECT * FROM docs WHERE ${where.join(' AND ')} ORDER BY at DESC, sheet DESC LIMIT ?', [
        ...values,
        limit,
      ]))
        _record(row),
    ];
  }

  Record? doc(String id) {
    final row = _one('SELECT * FROM docs WHERE id = ?', [id]);
    return row == null ? null : _record(row);
  }

  Record _record(Row row) => (
    doc: Doc.fromJson((jsonDecode(row['body'] as String) as Map).cast()),
    repId: row['rep_id'] as String,
    receivedAt: _time(row['received_at'])!,
    flags: (row['flags'] as String).split(' ').where((f) => f.isNotEmpty).toList(),
  );

  /// Numbers that a book skipped. A phone sends in order, so this means that a
  /// receipt was refused or that a phone was lost.
  List<String> missingSheets() => [
    for (final row in _db.select(
      'SELECT book, sheet, (SELECT coalesce(max(sheet), 0) FROM docs b WHERE b.book = docs.book AND b.sheet < docs.sheet) '
      'AS before FROM docs WHERE before < sheet - 1 ORDER BY book, sheet LIMIT 50',
    ))
      for (var sheet = (row['before'] as int) + 1; sheet < (row['sheet'] as int); sheet++)
        receiptNumber(row['book'] as int, sheet),
  ];
}

typedef Record = ({Doc doc, String repId, DateTime receivedAt, List<String> flags});

String _stamp(DateTime time) => time.toUtc().toIso8601String();
DateTime? _time(Object? text) => text == null ? null : DateTime.parse(text as String).toLocal();
String _hash(String secret) => sha256.convert(utf8.encode(secret)).toString();
