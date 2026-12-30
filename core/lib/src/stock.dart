/// Goods in single pieces, by product id: what can be sold, and what came back damaged.
///
/// It also describes a change, so numbers may be below zero.
class Stock {
  const Stock({this.good = const {}, this.damaged = const {}});

  final Map<String, int> good;
  final Map<String, int> damaged;

  static const empty = Stock();

  int goodOf(String productId) => good[productId] ?? 0;
  int damagedOf(String productId) => damaged[productId] ?? 0;

  Set<String> get products => {...good.keys, ...damaged.keys};

  Stock operator +(Stock other) =>
      Stock(good: _add(good, other.good), damaged: _add(damaged, other.damaged));

  static Map<String, int> _add(Map<String, int> a, Map<String, int> b) {
    final sum = {...a};
    b.forEach((id, pieces) => sum[id] = (sum[id] ?? 0) + pieces);
    sum.removeWhere((_, pieces) => pieces == 0);
    return sum;
  }

  Map<String, dynamic> toJson() => {'good': good, 'damaged': damaged};

  factory Stock.fromJson(Map<String, dynamic> json) => Stock(
    good: (json['good'] as Map).cast<String, int>(),
    damaged: (json['damaged'] as Map).cast<String, int>(),
  );

  @override
  bool operator ==(Object other) => other is Stock && _same(good, other.good) && _same(damaged, other.damaged);

  static bool _same(Map<String, int> a, Map<String, int> b) =>
      {...a.keys, ...b.keys}.every((id) => (a[id] ?? 0) == (b[id] ?? 0));

  @override
  int get hashCode => Object.hash(_sum(good), _sum(damaged));

  static int _sum(Map<String, int> m) => m.values.fold(0, (a, b) => a + b);

  @override
  String toString() => 'Stock(good: $good, damaged: $damaged)';
}
