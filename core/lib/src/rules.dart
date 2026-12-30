import 'docs.dart';
import 'stock.dart';

/// The largest discount in piastres on [subtotal], rounded down.
int maxDiscount(int subtotal, int discountLimit) => subtotal * discountLimit ~/ 10000;

/// What stops a sale, and what the rep should know before saving it.
class SaleCheck {
  const SaleCheck._({
    required this.short,
    required this.empty,
    required this.discountAllowed,
    required this.discountTooBig,
    required this.paidTooMuch,
    required this.balanceAfter,
    required this.overCredit,
  });

  /// Products that the van does not hold enough of.
  final Set<String> short;
  final bool empty;
  
  /// The largest discount this rep may give on these goods.
  final int discountAllowed;

  final bool discountTooBig;
  final bool paidTooMuch;
  final int balanceAfter;

  /// By how much the customer would pass the credit limit. 0 when it is fine.
  /// This is a warning: the rep decides, and the office sees it.
  final int overCredit;

  bool get allowed => !empty && short.isEmpty && !discountTooBig && !paidTooMuch;

  factory SaleCheck({
    required List<Line> lines,
    required Stock van,
    required int discount,
    required int discountLimit,
    required int paid,
    required int balance,
    required int? creditLimit,
  }) {
    final wanted = <String, int>{};
    for (final line in lines) {
      wanted[line.productId] = (wanted[line.productId] ?? 0) + line.quantity;
    }
    final subtotal = lines.fold(0, (sum, line) => sum + line.total);
    final most = maxDiscount(subtotal, discountLimit);
    final total = subtotal - discount;
    final credit = total - paid;
    final after = balance + credit;
    return SaleCheck._(
      short: {for (final e in wanted.entries) if (e.value > van.goodOf(e.key)) e.key},
      empty: lines.every((line) => line.quantity == 0),
      discountAllowed: most,
      discountTooBig: discount < 0 || discount > most,
      paidTooMuch: paid < 0 || paid > total,
      balanceAfter: after,
      overCredit: creditLimit != null && credit > 0 && after > creditLimit ? after - creditLimit : 0,
    );
  }
}

/// What stops a return. The rep cannot give back more cash than there is in hand.
class ReturnCheck {
  ReturnCheck({
    required List<Line> lines,
    required this._deduction,
    required this._refunded,
    required this._balance,
    required this.cashInHand,
  }) : empty = lines.every((line) => line.quantity == 0),
       _subtotal = lines.fold(0, (sum, line) => sum + line.total);

  final bool empty;
  final int cashInHand;
  final int _subtotal, _deduction, _refunded, _balance;

  int get _total => _subtotal - _deduction;
  bool get deductionTooBig => _deduction < 0 || _deduction > _subtotal;
  bool get refundTooBig => _refunded < 0 || _refunded > _total;
  bool get notEnoughCash => _refunded > cashInHand;
  int get balanceAfter => _balance - _total + _refunded;

  bool get allowed => !empty && !deductionTooBig && !refundTooBig && !notEnoughCash;
}
