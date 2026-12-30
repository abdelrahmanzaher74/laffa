import 'read.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.perCarton,
    required this.piecePrice,
    required this.cartonPrice,
    this.active = true,
  });

  final String id;
  final String name;

  /// Pieces in one carton. 1 means that it is sold only by the piece.
  final int perCarton;
  final int piecePrice;
  final int cartonPrice;

  /// The office stopped selling it. It stays known, because old receipts name it.
  final bool active;

  bool get hasCartons => perCarton > 1;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'perCarton': perCarton,
    'piecePrice': piecePrice,
    'cartonPrice': cartonPrice,
    'active': active,
  };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: readText(json, 'id'),
    name: readText(json, 'name'),
    perCarton: readInt(json, 'perCarton', min: 1, max: 10000),
    piecePrice: readMoney(json, 'piecePrice'),
    cartonPrice: readMoney(json, 'cartonPrice'),
    active: json['active'] as bool? ?? true,
  );
}

class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.address = '',
    this.phone = '',
    this.balance = 0,
    this.creditLimit,
    this.days = 0,
    this.position = 0,
    this.gone = false,
  });

  final String id;
  final String name;
  final String address;
  final String phone;

  /// What the customer owes, in piastres. Below zero means the company owes the customer.
  final int balance;

  /// The most this customer may owe. 0 means cash only, null means no limit.
  final int? creditLimit;

  /// Visiting days, one bit for each: Monday is 1, Tuesday is 2, Wednesday is 4 and so on.
  final int days;

  /// The place in the route.
  final int position;

  /// The office moved this customer to another rep.
  final bool gone;

  bool visitedOn(int weekday) => days & (1 << (weekday - 1)) != 0;

  Customer owing(int balance) => Customer(
    id: id,
    name: name,
    address: address,
    phone: phone,
    balance: balance,
    creditLimit: creditLimit,
    days: days,
    position: position,
  );

  Map<String, dynamic> toJson() => gone
      ? {'id': id, 'gone': true}
      : {
          'id': id,
          'name': name,
          'address': address,
          'phone': phone,
          'balance': balance,
          'creditLimit': creditLimit,
          'days': days,
          'position': position,
        };

  factory Customer.fromJson(Map<String, dynamic> json) => json['gone'] == true
      ? Customer(id: readText(json, 'id'), name: '', gone: true)
      : Customer(
          id: readText(json, 'id'),
          name: readText(json, 'name'),
          address: json['address'] as String? ?? '',
          phone: json['phone'] as String? ?? '',
          balance: json['balance'] as int,
          creditLimit: json['creditLimit'] as int?,
          days: json['days'] as int? ?? 0,
          position: json['position'] as int? ?? 0,
        );
}

class Rep {
  const Rep({required this.id, required this.name, required this.discountLimit});

  final String id;
  final String name;

  /// The largest discount this rep may give, in hundredths of a percent: 500 is 5%.
  final int discountLimit;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'discountLimit': discountLimit};

  factory Rep.fromJson(Map<String, dynamic> json) => Rep(
    id: readText(json, 'id'),
    name: readText(json, 'name'),
    discountLimit: readInt(json, 'discountLimit', max: 10000),
  );
}

class Company {
  const Company({required this.name, this.phone = ''});

  final String name;
  final String phone;

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone};

  factory Company.fromJson(Map<String, dynamic> json) =>
      Company(name: readText(json, 'name'), phone: json['phone'] as String? ?? '');
}

/// Goods that the office put in a van. It never changes after it is saved:
/// a mistake is corrected with another load that has numbers below zero.
class Load {
  const Load({required this.id, required this.at, required this.pieces});

  final String id;
  final DateTime at;
  final Map<String, int> pieces;

  Map<String, dynamic> toJson() => {'id': id, 'at': at.toUtc().toIso8601String(), 'pieces': pieces};

  factory Load.fromJson(Map<String, dynamic> json) => Load(
    id: readText(json, 'id'),
    at: readTime(json, 'at'),
    pieces: (json['pieces'] as Map).cast<String, int>(),
  );
}
