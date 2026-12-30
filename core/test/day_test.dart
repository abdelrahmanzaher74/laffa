import 'dart:convert';
import 'dart:math';

import 'package:laffa_core/laffa_core.dart';
import 'package:test/test.dart';

const products = [
  Product(id: 'tea', name: 'Tea', perCarton: 48, piecePrice: 1250, cartonPrice: 57600),
  Product(id: 'oil', name: 'Oil', perCarton: 12, piecePrice: 6275, cartonPrice: 73800),
  Product(id: 'cheese', name: 'Cheese', perCarton: 1, piecePrice: 9500, cartonPrice: 9500),
];
final at = DateTime.utc(2026, 12, 30, 9);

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

Sale sale(int sheet, List<Line> lines, {int discount = 0, int paid = 0}) => Sale(
  id: 's$sheet',
  book: 3,
  sheet: sheet,
  at: at,
  customerId: 'c',
  customerName: 'Shop',
  lines: lines,
  discount: discount,
  paid: paid,
  balanceAfter: 0,
);

GoodsReturn back(int sheet, List<Line> lines, {int refunded = 0}) => GoodsReturn(
  id: 'r$sheet',
  book: 3,
  sheet: sheet,
  at: at,
  customerId: 'c',
  customerName: 'Shop',
  lines: lines,
  deduction: 0,
  refunded: refunded,
  balanceAfter: 0,
);

Collection collection(int sheet, int amount) => Collection(
  id: 'k$sheet',
  book: 3,
  sheet: sheet,
  at: at,
  customerId: 'c',
  customerName: 'Shop',
  amount: amount,
  balanceAfter: 0,
);

DayClose close(DayReport report, {Map<String, int> counted = const {}, int? cash}) => DayClose(
  id: 'close',
  book: 3,
  sheet: 99,
  at: at,
  openedAt: at,
  lines: [
    for (final l in report.lines)
      l.withCount(counted: counted[l.productId] ?? l.expected, countedDamaged: l.damaged),
  ],
  openingCash: report.openingCash,
  cashSales: report.cashSales,
  collected: report.collected,
  refunded: report.refunded,
  countedCash: cash ?? report.expectedCash,
);

void main() {
  final [tea, oil, cheese] = products;

  test('opening, loaded, sold and returned add up to what should be left', () {
    final report = DayReport.of(
      opening: const Stock(good: {'tea': 10}),
      products: products,
      loads: [Load(id: 'l1', at: at, pieces: {'tea': 96, 'oil': 24}), Load(id: 'l2', at: at, pieces: {'oil': -2})],
      docs: [
        sale(1, [line(tea, cartons: 1, pieces: 2), line(oil, pieces: 3)], discount: 25, paid: 50000),
        collection(2, 12345),
        back(3, [line(tea, pieces: 4), line(tea, pieces: 1, damaged: true)], refunded: 2500),
      ],
    );
    final teaLine = report.lines.first;
    expect((teaLine.opening, teaLine.loaded, teaLine.sold, teaLine.returned), (10, 96, 50, 4));
    expect(teaLine.expected, 60);
    expect(teaLine.damaged, 1);
    expect(report.lines.last.expected, 19);
    expect(report.lines, hasLength(2), reason: 'products that never moved are left out');
    expect((report.cashSales, report.collected, report.refunded), (50000, 12345, 2500));
    expect(report.expectedCash, 59845);
    expect(report.stock, const Stock(good: {'tea': 60, 'oil': 19}, damaged: {'tea': 1}));
  });

  test('counting less than expected shows the difference', () {
    final report = DayReport.of(
      opening: const Stock(good: {'tea': 10, 'cheese': 5}),
      products: products,
      docs: [sale(1, [line(tea, pieces: 2)], paid: 2500)],
    );
    final done = close(report, counted: {'tea': 7}, cash: 2000);
    expect(done.lines.first.difference, -1);
    expect(done.lines.last.difference, 0);
    expect(done.cashDifference, -500);
    expect(done.matches, isFalse);
    expect(close(report).matches, isTrue);
  });

  test('after closing, the van holds what was counted and the cash is handed over', () {
    final report = DayReport.of(
      opening: const Stock(good: {'tea': 10}, damaged: {'oil': 2}),
      openingCash: 700,
      products: products,
      docs: [sale(1, [line(tea, pieces: 2)], paid: 2500)],
    );
    final done = close(report, counted: {'tea': 7});
    expect(report.stock + done.stockChange, const Stock(good: {'tea': 7}));
    expect(report.expectedCash + done.cashChange, 0);
  });

  test('goods with no known product are still counted', () {
    final report = DayReport.of(opening: const Stock(good: {'old': 3}), products: products);
    expect(report.lines.single.name, 'old');
  });

  test('any mix of documents: the day sheet agrees with the sum of the changes', () {
    for (var seed = 0; seed < 300; seed++) {
      final r = Random(seed);
      final opening = Stock(good: {for (final p in products) p.id: r.nextInt(50)});
      final docs = <Doc>[];
      for (var sheet = 1; sheet <= r.nextInt(30); sheet++) {
        final p = products[r.nextInt(3)];
        docs.add(switch (r.nextInt(3)) {
          0 => () {
            final l = line(p, cartons: r.nextInt(3), pieces: 1 + r.nextInt(5));
            return sale(sheet, [l], discount: r.nextInt(100), paid: r.nextInt(l.total - 100));
          }(),
          1 => back(sheet, [line(p, pieces: 1 + r.nextInt(3), damaged: r.nextBool())], refunded: r.nextInt(500)),
          _ => collection(sheet, 1 + r.nextInt(100000)),
        });
      }
      final report = DayReport.of(opening: opening, products: products, docs: docs);
      expect(report.stock, docs.fold(opening, (sum, doc) => sum + doc.stockChange));
      expect(report.expectedCash, docs.fold(0, (sum, doc) => sum + doc.cashChange));
      // Cash and credit together are always the value of what changed hands
      for (final doc in docs) {
        expect(doc.cashChange + doc.balanceChange, switch (doc) {
          Sale() => doc.total,
          GoodsReturn() => -doc.total,
          _ => 0,
        });
      }
    }
  });

  group('documents as JSON', () {
    final docs = [
      sale(1, [line(tea, cartons: 1)], discount: 5, paid: 100),
      back(2, [line(tea, pieces: 1, damaged: true)]),
      collection(3, 500),
      close(DayReport.of(opening: const Stock(good: {'tea': 1}), products: products)),
    ];

    test('come back the same', () {
      for (final doc in docs) {
        final again = Doc.fromJson(jsonDecode(jsonEncode(doc.toJson())) as Map<String, dynamic>);
        expect(jsonEncode(again.toJson()), jsonEncode(doc.toJson()));
        expect(again.runtimeType, doc.runtimeType);
      }
    });

    test('that make no sense are refused', () {
      Map<String, dynamic> broken(Doc doc, Map<String, dynamic> change) => {...doc.toJson(), ...change};
      for (final json in [
        broken(docs[0], {'paid': 99999999}),
        broken(docs[0], {'discount': 99999999}),
        broken(docs[0], {'lines': <Object>[]}),
        broken(docs[0], {'lines': 'x'}),
        broken(docs[0], {'paid': 1.5}),
        broken(docs[0], {'paid': -1}),
        broken(docs[0], {'at': 'yesterday'}),
        broken(docs[0], {'sheet': 0}),
        broken(docs[1], {'refunded': 1251}),
        broken(docs[2], {'amount': 0}),
        broken(docs[2], {'kind': 'gift'}),
        {...docs[2].toJson()}..remove('id'),
      ]) {
        expect(() => Doc.fromJson(json), throwsFormatException, reason: '$json');
      }
    });
  });
}
