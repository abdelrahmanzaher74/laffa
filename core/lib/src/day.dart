import 'catalog.dart';
import 'docs.dart';
import 'stock.dart';

/// Everything since the last time the rep closed a day: what should be in the van
/// and what cash should be in hand.
class DayReport {
  const DayReport({
    required this.lines,
    required this.openingCash,
    required this.cashSales,
    required this.collected,
    required this.refunded,
  });

  final List<CountLine> lines;
  final int openingCash;
  final int cashSales;
  final int collected;
  final int refunded;

  int get expectedCash => openingCash + cashSales + collected - refunded;

  Stock get stock => Stock(
    good: {for (final l in lines) if (l.expected != 0) l.productId: l.expected},
    damaged: {for (final l in lines) if (l.damaged != 0) l.productId: l.damaged},
  );

  /// [products] gives the names and the order of the lines. Goods that the
  /// phone has no product for are still counted, under their id.
  factory DayReport.of({
    required Stock opening,
    required Iterable<Product> products,
    int openingCash = 0,
    Iterable<Load> loads = const [],
    Iterable<Doc> docs = const [],
  }) {
    final loaded = <String, int>{}, sold = <String, int>{};
    final returned = <String, int>{}, damaged = <String, int>{...opening.damaged};
    void add(Map<String, int> to, String id, int pieces) => to[id] = (to[id] ?? 0) + pieces;

    for (final load in loads) {
      load.pieces.forEach((id, pieces) => add(loaded, id, pieces));
    }
    var cashSales = 0, collected = 0, refunded = 0;
    for (final doc in docs) {
      switch (doc) {
        case Sale():
          cashSales += doc.paid;
          for (final line in doc.lines) {
            add(sold, line.productId, line.quantity);
          }
        case GoodsReturn():
          refunded += doc.refunded;
          for (final line in doc.lines) {
            add(line.damaged ? damaged : returned, line.productId, line.quantity);
          }
        case Collection():
          collected += doc.amount;
        case DayClose():
          throw ArgumentError('a closed day has no place in an open one');
      }
    }

    final known = {for (final product in products) product.id: product};
    final moved = {...opening.good.keys, ...loaded.keys, ...sold.keys, ...returned.keys, ...damaged.keys};
    final order = [...known.keys.where(moved.contains), ...moved.where((id) => !known.containsKey(id))];
    return DayReport(
      openingCash: openingCash,
      cashSales: cashSales,
      collected: collected,
      refunded: refunded,
      lines: [
        for (final id in order)
          CountLine(
            productId: id,
            name: known[id]?.name ?? id,
            perCarton: known[id]?.perCarton ?? 1,
            opening: opening.goodOf(id),
            loaded: loaded[id] ?? 0,
            sold: sold[id] ?? 0,
            returned: returned[id] ?? 0,
            damaged: damaged[id] ?? 0,
          ),
      ],
    );
  }
}
