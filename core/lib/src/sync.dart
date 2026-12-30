import 'catalog.dart';
import 'read.dart';
import 'stock.dart';

/// The most documents in one request. A phone that was offline for a week sends several.
const syncBatch = 100;

/// `POST /api/signin`. The same phone may ask again with the same code, because
/// the answer can get lost on the way; another phone may not.
class SignInRequest {
  const SignInRequest({required this.code, required this.device});

  final String code;
  final String device;

  Map<String, dynamic> toJson() => {'code': code, 'device': device};

  factory SignInRequest.fromJson(Map<String, dynamic> json) =>
      SignInRequest(code: readText(json, 'code', max: 40), device: readText(json, 'device', max: 64));
}

class SignInReply {
  const SignInReply({
    required this.token,
    required this.book,
    required this.opening,
    required this.openingCash,
    required this.news,
  });

  final String token;

  /// The receipt book of this phone. See `receiptNumber`.
  final int book;

  /// What the office knows is in the van, when a rep moves to another phone.
  final Stock opening;
  final int openingCash;
  final SyncReply news;

  Map<String, dynamic> toJson() => {
    'token': token,
    'book': book,
    'opening': opening.toJson(),
    'openingCash': openingCash,
    'news': news.toJson(),
  };

  factory SignInReply.fromJson(Map<String, dynamic> json) => SignInReply(
    token: readText(json, 'token'),
    book: readInt(json, 'book', min: 1),
    opening: Stock.fromJson((json['opening'] as Map).cast()),
    openingCash: json['openingCash'] as int,
    news: SyncReply.fromJson((json['news'] as Map).cast()),
  );
}

/// `POST /api/sync`: what happened on the phone, and how far the phone has read
/// the office's changes.
///
/// [docs] stay as JSON, so one that the office cannot read does not block the others.
class SyncRequest {
  const SyncRequest({required this.cursor, required this.docs});

  final int cursor;
  final List<Map<String, dynamic>> docs;

  Map<String, dynamic> toJson() => {'cursor': cursor, 'docs': docs};

  factory SyncRequest.fromJson(Map<String, dynamic> json) => SyncRequest(
    cursor: readInt(json, 'cursor', max: 1 << 52),
    docs: readList(json, 'docs', max: syncBatch),
  );
}

class Refusal {
  const Refusal({required this.id, required this.reason});

  final String id;

  /// `unreadable`, `wrong_book` or `number_taken`.
  final String reason;

  Map<String, dynamic> toJson() => {'id': id, 'reason': reason};

  factory Refusal.fromJson(Map<String, dynamic> json) =>
      Refusal(id: readText(json, 'id'), reason: readText(json, 'reason'));
}

class SyncReply {
  const SyncReply({
    this.accepted = const [],
    this.refused = const [],
    required this.cursor,
    this.products = const [],
    this.customers = const [],
    this.loads = const [],
    required this.rep,
    required this.company,
  });

  /// Ids that are safe in the office now, including any it already had.
  final List<String> accepted;
  final List<Refusal> refused;
  final int cursor;
  final List<Product> products;

  /// With balances that already include every accepted document.
  final List<Customer> customers;
  final List<Load> loads;
  final Rep rep;
  final Company company;

  Map<String, dynamic> toJson() => {
    'accepted': accepted,
    'refused': [for (final r in refused) r.toJson()],
    'cursor': cursor,
    'products': [for (final p in products) p.toJson()],
    'customers': [for (final c in customers) c.toJson()],
    'loads': [for (final l in loads) l.toJson()],
    'rep': rep.toJson(),
    'company': company.toJson(),
  };

  factory SyncReply.fromJson(Map<String, dynamic> json) => SyncReply(
    accepted: (json['accepted'] as List).cast<String>(),
    refused: [for (final r in readList(json, 'refused')) Refusal.fromJson(r)],
    cursor: readInt(json, 'cursor', max: 1 << 52),
    products: [for (final p in readList(json, 'products', max: 100000)) Product.fromJson(p)],
    customers: [for (final c in readList(json, 'customers', max: 100000)) Customer.fromJson(c)],
    loads: [for (final l in readList(json, 'loads', max: 100000)) Load.fromJson(l)],
    rep: Rep.fromJson((json['rep'] as Map).cast()),
    company: Company.fromJson((json['company'] as Map).cast()),
  );
}
