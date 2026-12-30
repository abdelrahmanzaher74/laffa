import 'package:laffa_core/laffa_core.dart';

/// Where a document is on its way to the office.
enum Delivery { waiting, refused, arrived }

class Entry {
  const Entry(this.doc, this.delivery, {required this.today});

  final Doc doc;
  final Delivery delivery;

  /// Written since the last closing.
  final bool today;
}

/// Everything the screens show, read in one go, so no two parts of a screen disagree.
class Snapshot {
  const Snapshot({
    required this.rep,
    required this.company,
    required this.book,
    required this.demo,
    required this.practiceNetwork,
    required this.lastSent,
    required this.products,
    required this.customers,
    required this.openedAt,
    required this.today,
    required this.loads,
    required this.entries,
    required this.waiting,
    required this.refused,
  });

  final Rep rep;
  final Company company;
  final int book;
  final bool demo;

  /// The pretend connection of the demo company.
  final bool practiceNetwork;
  final DateTime? lastSent;
  final List<Product> products;

  /// Their balances include what this phone has not sent yet.
  final List<Customer> customers;
  final DateTime openedAt;
  final DayReport today;
  final List<Load> loads;

  /// The latest documents, newest first.
  final List<Entry> entries;
  final int waiting;
  final int refused;

  Stock get van => today.stock;
  int get cashInHand => today.expectedCash;
  int get unsent => waiting + refused;

  Customer? customer(String id) {
    for (final c in customers) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Customer> route(int weekday) =>
      customers.where((c) => c.visitedOn(weekday)).toList()..sort((a, b) => a.position.compareTo(b.position));

  /// Customers who got a receipt since the last closing.
  late final Set<String> visited = {
    for (final e in entries)
      if (e.today) ?e.doc.customerId,
  };
}
