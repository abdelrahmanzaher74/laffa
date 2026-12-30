import 'package:laffa_core/laffa_core.dart';
import 'package:test/test.dart';

const tea = Product(id: 'tea', name: 'Tea', perCarton: 48, piecePrice: 1250, cartonPrice: 57600);

Line line({int cartons = 0, int pieces = 0, Product p = tea}) => Line(
  productId: p.id,
  name: p.name,
  perCarton: p.perCarton,
  cartonPrice: p.cartonPrice,
  piecePrice: p.piecePrice,
  cartons: cartons,
  pieces: pieces,
);

SaleCheck check({
  required List<Line> lines,
  int van = 100,
  int discount = 0,
  int discountLimit = 500,
  int? paid,
  int balance = 0,
  int? creditLimit,
}) => SaleCheck(
  lines: lines,
  van: Stock(good: {'tea': van}),
  discount: discount,
  discountLimit: discountLimit,
  paid: paid ?? lines.fold(0, (s, l) => s + l.total) - discount,
  balance: balance,
  creditLimit: creditLimit,
);

void main() {
  group('stock', () {
    test('cartons and pieces of the same product count together', () {
      expect(line(cartons: 2, pieces: 4).quantity, 100);
      expect(line(cartons: 2, pieces: 4).total, 2 * 57600 + 4 * 1250);
      expect(check(lines: [line(cartons: 2, pieces: 4)]).allowed, isTrue);
      expect(check(lines: [line(cartons: 2, pieces: 5)]).short, {'tea'});
      expect(check(lines: [line(cartons: 2), line(pieces: 5)]).short, {'tea'}, reason: 'also over two lines');
    });

    test('a product that was never loaded cannot be sold', () {
      const oil = Product(id: 'oil', name: 'Oil', perCarton: 12, piecePrice: 100, cartonPrice: 1000);
      expect(check(lines: [line(pieces: 1, p: oil)]).short, {'oil'});
    });

    test('an empty sale is refused', () {
      expect(check(lines: []).allowed, isFalse);
      expect(check(lines: [line()]).empty, isTrue);
    });
  });

  group('discount', () {
    test('the limit is a share of the goods, rounded down', () {
      expect(maxDiscount(10000, 500), 500);
      expect(maxDiscount(1999, 500), 99);
      expect(maxDiscount(10000, 0), 0);
      expect(maxDiscount(10000, 10000), 10000);
    });

    test('up to the limit and not a piastre more', () {
      final lines = [line(pieces: 8)]; // 100 pounds
      expect(check(lines: lines, discount: 500).allowed, isTrue);
      expect(check(lines: lines, discount: 501).discountTooBig, isTrue);
      expect(check(lines: lines, discount: 1, discountLimit: 0).allowed, isFalse);
      expect(check(lines: lines, discount: -1).allowed, isFalse);
    });
  });

  group('credit', () {
    final lines = [line(pieces: 8)]; // 100 pounds

    test('warns by how much, and still lets the rep decide', () {
      final c = check(lines: lines, paid: 0, balance: 45000, creditLimit: 50000);
      expect(c.overCredit, 5000);
      expect(c.balanceAfter, 55000);
      expect(c.allowed, isTrue);
    });

    test('exactly at the limit is fine', () {
      expect(check(lines: lines, paid: 0, balance: 40000, creditLimit: 50000).overCredit, 0);
    });

    test('a cash sale never warns, even when the customer is already over', () {
      expect(check(lines: lines, balance: 90000, creditLimit: 50000).overCredit, 0);
    });

    test('a limit of zero means cash only, no limit means no warning', () {
      expect(check(lines: lines, paid: 9999, creditLimit: 0).overCredit, 1);
      expect(check(lines: lines, paid: 0, balance: 100000000).overCredit, 0);
    });

    test('paying more than the sale is a collection, not a sale', () {
      expect(check(lines: lines, paid: 10001).paidTooMuch, isTrue);
    });
  });

  group('returns', () {
    ReturnCheck back({int deduction = 0, int refunded = 0, int cash = 5000, int balance = 20000}) => ReturnCheck(
      lines: [line(pieces: 8)],
      deduction: deduction,
      refunded: refunded,
      balance: balance,
      cashInHand: cash,
    );

    test('come off the balance unless the cash is given back', () {
      expect(back().balanceAfter, 10000);
      expect(back(refunded: 4000).balanceAfter, 14000);
      expect(back(deduction: 1000).balanceAfter, 11000);
      expect(back(balance: 0).balanceAfter, -10000, reason: 'the company owes the customer');
    });

    test('no more cash than the goods are worth, or than the rep holds', () {
      expect(back(refunded: 5000).allowed, isTrue);
      expect(back(refunded: 5001).notEnoughCash, isTrue);
      expect(back(refunded: 10001, cash: 100000).refundTooBig, isTrue);
      expect(back(deduction: 10001).deductionTooBig, isTrue);
      expect(back(deduction: 2000, refunded: 8001, cash: 100000).refundTooBig, isTrue);
    });
  });
}
