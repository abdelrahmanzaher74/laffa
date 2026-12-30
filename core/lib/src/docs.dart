import 'dart:math';

import 'money.dart';
import 'read.dart';
import 'stock.dart';

/// An id made on the phone, with no need to ask the office. 128 random bits.
String newId([Random? random]) {
  final r = random ?? Random.secure();
  return List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

/// The number on a receipt, such as `12-0045`: sheet 45 of receipt book 12.
///
/// The office hands every phone a book of its own when it signs in, and no two
/// phones ever get the same one. That is why numbers stay unique while many
/// reps are offline.
String receiptNumber(int book, int sheet) => '$book-${sheet.toString().padLeft(4, '0')}';

/// One line of a sale or a return. It keeps the name and the prices of that
/// moment, so an old receipt never changes when the office changes a price.
class Line {
  const Line({
    required this.productId,
    required this.name,
    required this.perCarton,
    required this.cartonPrice,
    required this.piecePrice,
    this.cartons = 0,
    this.pieces = 0,
    this.damaged = false,
  });

  final String productId;
  final String name;
  final int perCarton;
  final int cartonPrice;
  final int piecePrice;
  final int cartons;
  final int pieces;

  /// Only for returns: it cannot be sold again.
  final bool damaged;

  int get quantity => cartons * perCarton + pieces;
  int get total => cartons * cartonPrice + pieces * piecePrice;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'perCarton': perCarton,
    'cartonPrice': cartonPrice,
    'piecePrice': piecePrice,
    'cartons': cartons,
    'pieces': pieces,
    if (damaged) 'damaged': true,
  };

  factory Line.fromJson(Map<String, dynamic> json) {
    final line = Line(
      productId: readText(json, 'productId'),
      name: readText(json, 'name'),
      perCarton: readInt(json, 'perCarton', min: 1, max: 10000),
      cartonPrice: readMoney(json, 'cartonPrice'),
      piecePrice: readMoney(json, 'piecePrice'),
      cartons: readInt(json, 'cartons', max: 100000),
      pieces: readInt(json, 'pieces', max: 100000),
      damaged: json['damaged'] == true,
    );
    if (line.quantity == 0) throw const FormatException('empty line');
    return line;
  }
}

/// Something that happened in a shop or at the end of a day. It is written once
/// on the phone and never edited. A mistake is corrected with another one.
sealed class Doc {
  const Doc({required this.id, required this.book, required this.sheet, required this.at});

  final String id;
  final int book;
  final int sheet;
  final DateTime at;

  String get kind;
  String get number => receiptNumber(book, sheet);
  String? get customerId => null;

  /// The amount in the title of the receipt.
  int get total;

  /// How it changes what the customer owes.
  int get balanceChange => 0;

  /// How it changes the cash in the rep's hand.
  int get cashChange => 0;

  /// How it changes the goods in the van.
  Stock get stockChange => Stock.empty;

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind,
    'book': book,
    'sheet': sheet,
    'at': at.toUtc().toIso8601String(),
  };

  factory Doc.fromJson(Map<String, dynamic> json) => switch (json['kind']) {
    'sale' => Sale.fromJson(json),
    'return' => GoodsReturn.fromJson(json),
    'collection' => Collection.fromJson(json),
    'close' => DayClose.fromJson(json),
    _ => throw const FormatException('bad kind'),
  };
}

/// A sale from the van. What is not [paid] in cash is added to the customer's balance.
class Sale extends Doc {
  const Sale({
    required super.id,
    required super.book,
    required super.sheet,
    required super.at,
    required this.customerId,
    required this.customerName,
    required this.lines,
    required this.discount,
    required this.paid,
    required this.balanceAfter,
  });

  @override
  final String customerId;
  final String customerName;
  final List<Line> lines;
  final int discount;
  final int paid;

  /// What the customer owed after this receipt, as printed on it.
  final int balanceAfter;

  @override
  String get kind => 'sale';
  int get subtotal => lines.fold(0, (sum, line) => sum + line.total);
  @override
  int get total => subtotal - discount;
  @override
  int get balanceChange => total - paid;
  @override
  int get cashChange => paid;
  @override
  Stock get stockChange => Stock(good: _count(lines, sign: -1));

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'customerId': customerId,
    'customerName': customerName,
    'lines': [for (final line in lines) line.toJson()],
    'discount': discount,
    'paid': paid,
    'balanceAfter': balanceAfter,
  };

  factory Sale.fromJson(Map<String, dynamic> json) {
    final sale = Sale(
      id: readText(json, 'id'),
      book: readInt(json, 'book', min: 1),
      sheet: readInt(json, 'sheet', min: 1),
      at: readTime(json, 'at'),
      customerId: readText(json, 'customerId'),
      customerName: readText(json, 'customerName'),
      lines: [for (final line in readList(json, 'lines')) Line.fromJson(line)],
      discount: readMoney(json, 'discount'),
      paid: readMoney(json, 'paid'),
      balanceAfter: json['balanceAfter'] as int,
    );
    if (sale.lines.isEmpty || sale.discount > sale.subtotal || sale.paid > sale.total) {
      throw const FormatException('sale does not add up');
    }
    return sale;
  }
}

/// Goods that a customer gave back. What is not [refunded] in cash comes off the balance.
class GoodsReturn extends Doc {
  const GoodsReturn({
    required super.id,
    required super.book,
    required super.sheet,
    required super.at,
    required this.customerId,
    required this.customerName,
    required this.lines,
    required this.deduction,
    required this.refunded,
    required this.balanceAfter,
  });

  @override
  final String customerId;
  final String customerName;
  final List<Line> lines;

  /// Taken off the value of the goods, for example because they were sold with a discount.
  final int deduction;
  final int refunded;
  final int balanceAfter;

  @override
  String get kind => 'return';
  int get subtotal => lines.fold(0, (sum, line) => sum + line.total);
  @override
  int get total => subtotal - deduction;
  @override
  int get balanceChange => refunded - total;
  @override
  int get cashChange => -refunded;
  @override
  Stock get stockChange => Stock(
    good: _count(lines.where((line) => !line.damaged)),
    damaged: _count(lines.where((line) => line.damaged)),
  );

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'customerId': customerId,
    'customerName': customerName,
    'lines': [for (final line in lines) line.toJson()],
    'deduction': deduction,
    'refunded': refunded,
    'balanceAfter': balanceAfter,
  };

  factory GoodsReturn.fromJson(Map<String, dynamic> json) {
    final back = GoodsReturn(
      id: readText(json, 'id'),
      book: readInt(json, 'book', min: 1),
      sheet: readInt(json, 'sheet', min: 1),
      at: readTime(json, 'at'),
      customerId: readText(json, 'customerId'),
      customerName: readText(json, 'customerName'),
      lines: [for (final line in readList(json, 'lines')) Line.fromJson(line)],
      deduction: readMoney(json, 'deduction'),
      refunded: readMoney(json, 'refunded'),
      balanceAfter: json['balanceAfter'] as int,
    );
    if (back.lines.isEmpty || back.deduction > back.subtotal || back.refunded > back.total) {
      throw const FormatException('return does not add up');
    }
    return back;
  }
}

/// Cash that a customer paid against the balance.
class Collection extends Doc {
  const Collection({
    required super.id,
    required super.book,
    required super.sheet,
    required super.at,
    required this.customerId,
    required this.customerName,
    required this.amount,
    required this.balanceAfter,
  });

  @override
  final String customerId;
  final String customerName;
  final int amount;
  final int balanceAfter;

  @override
  String get kind => 'collection';
  @override
  int get total => amount;
  @override
  int get balanceChange => -amount;
  @override
  int get cashChange => amount;

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'customerId': customerId,
    'customerName': customerName,
    'amount': amount,
    'balanceAfter': balanceAfter,
  };

  factory Collection.fromJson(Map<String, dynamic> json) => Collection(
    id: readText(json, 'id'),
    book: readInt(json, 'book', min: 1),
    sheet: readInt(json, 'sheet', min: 1),
    at: readTime(json, 'at'),
    customerId: readText(json, 'customerId'),
    customerName: readText(json, 'customerName'),
    amount: readInt(json, 'amount', min: 1, max: maxMoney),
    balanceAfter: json['balanceAfter'] as int,
  );
}

/// One product on the end-of-day sheet, in pieces.
class CountLine {
  const CountLine({
    required this.productId,
    required this.name,
    required this.perCarton,
    this.opening = 0,
    this.loaded = 0,
    this.sold = 0,
    this.returned = 0,
    this.damaged = 0,
    int? counted,
    int? countedDamaged,
  }) : counted = counted ?? opening + loaded - sold + returned,
       countedDamaged = countedDamaged ?? damaged;

  final String productId;
  final String name;
  final int perCarton;
  final int opening;
  final int loaded;
  final int sold;

  /// Came back and can be sold again.
  final int returned;

  /// Damaged goods that should be in the van.
  final int damaged;

  final int counted;
  final int countedDamaged;

  int get expected => opening + loaded - sold + returned;
  int get difference => counted - expected;
  int get damagedDifference => countedDamaged - damaged;

  CountLine withCount({required int counted, required int countedDamaged}) => CountLine(
    productId: productId,
    name: name,
    perCarton: perCarton,
    opening: opening,
    loaded: loaded,
    sold: sold,
    returned: returned,
    damaged: damaged,
    counted: counted,
    countedDamaged: countedDamaged,
  );

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'perCarton': perCarton,
    'opening': opening,
    'loaded': loaded,
    'sold': sold,
    'returned': returned,
    'damaged': damaged,
    'counted': counted,
    'countedDamaged': countedDamaged,
  };

  factory CountLine.fromJson(Map<String, dynamic> json) => CountLine(
    productId: readText(json, 'productId'),
    name: readText(json, 'name'),
    perCarton: readInt(json, 'perCarton', min: 1, max: 10000),
    opening: json['opening'] as int,
    loaded: json['loaded'] as int,
    sold: readInt(json, 'sold'),
    returned: readInt(json, 'returned'),
    damaged: readInt(json, 'damaged'),
    counted: readInt(json, 'counted', max: 100000000),
    countedDamaged: readInt(json, 'countedDamaged', max: 100000000),
  );
}

/// The end of a day: the goods and the cash are counted, the cash and the
/// damaged goods go to the office, and the next day starts with what was counted.
class DayClose extends Doc {
  const DayClose({
    required super.id,
    required super.book,
    required super.sheet,
    required super.at,
    required this.openedAt,
    required this.lines,
    required this.openingCash,
    required this.cashSales,
    required this.collected,
    required this.refunded,
    required this.countedCash,
  });

  final DateTime openedAt;
  final List<CountLine> lines;

  /// Not zero only when the rep changed phones in the middle of a day.
  final int openingCash;
  final int cashSales;
  final int collected;
  final int refunded;
  final int countedCash;

  int get expectedCash => openingCash + cashSales + collected - refunded;
  int get cashDifference => countedCash - expectedCash;
  bool get matches =>
      cashDifference == 0 && lines.every((l) => l.difference == 0 && l.damagedDifference == 0);

  @override
  String get kind => 'close';
  @override
  int get total => countedCash;
  @override
  int get cashChange => -expectedCash;
  @override
  Stock get stockChange => Stock(
    good: {for (final l in lines) if (l.difference != 0) l.productId: l.difference},
    damaged: {for (final l in lines) if (l.damaged != 0) l.productId: -l.damaged},
  );

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'openedAt': openedAt.toUtc().toIso8601String(),
    'lines': [for (final line in lines) line.toJson()],
    'openingCash': openingCash,
    'cashSales': cashSales,
    'collected': collected,
    'refunded': refunded,
    'countedCash': countedCash,
  };

  factory DayClose.fromJson(Map<String, dynamic> json) => DayClose(
    id: readText(json, 'id'),
    book: readInt(json, 'book', min: 1),
    sheet: readInt(json, 'sheet', min: 1),
    at: readTime(json, 'at'),
    openedAt: readTime(json, 'openedAt'),
    lines: [for (final line in readList(json, 'lines', max: 5000)) CountLine.fromJson(line)],
    openingCash: json['openingCash'] as int,
    cashSales: readInt(json, 'cashSales', max: maxMoney * 100),
    collected: readInt(json, 'collected', max: maxMoney * 100),
    refunded: readInt(json, 'refunded', max: maxMoney * 100),
    countedCash: readInt(json, 'countedCash', max: maxMoney * 100),
  );
}

Map<String, int> _count(Iterable<Line> lines, {int sign = 1}) {
  final pieces = <String, int>{};
  for (final line in lines) {
    pieces[line.productId] = (pieces[line.productId] ?? 0) + sign * line.quantity;
  }
  return pieces;
}
