// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts
    with TableInfo<$AccountsTable, AccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _officeMeta = const VerificationMeta('office');
  @override
  late final GeneratedColumn<String> office = GeneratedColumn<String>(
    'office',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookMeta = const VerificationMeta('book');
  @override
  late final GeneratedColumn<int> book = GeneratedColumn<int>(
    'book',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextSheetMeta = const VerificationMeta(
    'nextSheet',
  );
  @override
  late final GeneratedColumn<int> nextSheet = GeneratedColumn<int>(
    'next_sheet',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<int> cursor = GeneratedColumn<int>(
    'cursor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repMeta = const VerificationMeta('rep');
  @override
  late final GeneratedColumn<String> rep = GeneratedColumn<String>(
    'rep',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _companyMeta = const VerificationMeta(
    'company',
  );
  @override
  late final GeneratedColumn<String> company = GeneratedColumn<String>(
    'company',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSentMeta = const VerificationMeta(
    'lastSent',
  );
  @override
  late final GeneratedColumn<DateTime> lastSent = GeneratedColumn<DateTime>(
    'last_sent',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    office,
    token,
    book,
    nextSheet,
    cursor,
    rep,
    company,
    lastSent,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('office')) {
      context.handle(
        _officeMeta,
        office.isAcceptableOrUnknown(data['office']!, _officeMeta),
      );
    } else if (isInserting) {
      context.missing(_officeMeta);
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('book')) {
      context.handle(
        _bookMeta,
        book.isAcceptableOrUnknown(data['book']!, _bookMeta),
      );
    } else if (isInserting) {
      context.missing(_bookMeta);
    }
    if (data.containsKey('next_sheet')) {
      context.handle(
        _nextSheetMeta,
        nextSheet.isAcceptableOrUnknown(data['next_sheet']!, _nextSheetMeta),
      );
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    } else if (isInserting) {
      context.missing(_cursorMeta);
    }
    if (data.containsKey('rep')) {
      context.handle(
        _repMeta,
        rep.isAcceptableOrUnknown(data['rep']!, _repMeta),
      );
    } else if (isInserting) {
      context.missing(_repMeta);
    }
    if (data.containsKey('company')) {
      context.handle(
        _companyMeta,
        company.isAcceptableOrUnknown(data['company']!, _companyMeta),
      );
    } else if (isInserting) {
      context.missing(_companyMeta);
    }
    if (data.containsKey('last_sent')) {
      context.handle(
        _lastSentMeta,
        lastSent.isAcceptableOrUnknown(data['last_sent']!, _lastSentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      office: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}office'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      book: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book'],
      )!,
      nextSheet: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_sheet'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cursor'],
      )!,
      rep: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rep'],
      )!,
      company: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company'],
      )!,
      lastSent: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sent'],
      ),
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class AccountRow extends DataClass implements Insertable<AccountRow> {
  final int id;

  /// Empty in the demo company.
  final String office;
  final String token;
  final int book;
  final int nextSheet;
  final int cursor;
  final String rep;
  final String company;
  final DateTime? lastSent;
  const AccountRow({
    required this.id,
    required this.office,
    required this.token,
    required this.book,
    required this.nextSheet,
    required this.cursor,
    required this.rep,
    required this.company,
    this.lastSent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['office'] = Variable<String>(office);
    map['token'] = Variable<String>(token);
    map['book'] = Variable<int>(book);
    map['next_sheet'] = Variable<int>(nextSheet);
    map['cursor'] = Variable<int>(cursor);
    map['rep'] = Variable<String>(rep);
    map['company'] = Variable<String>(company);
    if (!nullToAbsent || lastSent != null) {
      map['last_sent'] = Variable<DateTime>(lastSent);
    }
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      office: Value(office),
      token: Value(token),
      book: Value(book),
      nextSheet: Value(nextSheet),
      cursor: Value(cursor),
      rep: Value(rep),
      company: Value(company),
      lastSent: lastSent == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSent),
    );
  }

  factory AccountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountRow(
      id: serializer.fromJson<int>(json['id']),
      office: serializer.fromJson<String>(json['office']),
      token: serializer.fromJson<String>(json['token']),
      book: serializer.fromJson<int>(json['book']),
      nextSheet: serializer.fromJson<int>(json['nextSheet']),
      cursor: serializer.fromJson<int>(json['cursor']),
      rep: serializer.fromJson<String>(json['rep']),
      company: serializer.fromJson<String>(json['company']),
      lastSent: serializer.fromJson<DateTime?>(json['lastSent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'office': serializer.toJson<String>(office),
      'token': serializer.toJson<String>(token),
      'book': serializer.toJson<int>(book),
      'nextSheet': serializer.toJson<int>(nextSheet),
      'cursor': serializer.toJson<int>(cursor),
      'rep': serializer.toJson<String>(rep),
      'company': serializer.toJson<String>(company),
      'lastSent': serializer.toJson<DateTime?>(lastSent),
    };
  }

  AccountRow copyWith({
    int? id,
    String? office,
    String? token,
    int? book,
    int? nextSheet,
    int? cursor,
    String? rep,
    String? company,
    Value<DateTime?> lastSent = const Value.absent(),
  }) => AccountRow(
    id: id ?? this.id,
    office: office ?? this.office,
    token: token ?? this.token,
    book: book ?? this.book,
    nextSheet: nextSheet ?? this.nextSheet,
    cursor: cursor ?? this.cursor,
    rep: rep ?? this.rep,
    company: company ?? this.company,
    lastSent: lastSent.present ? lastSent.value : this.lastSent,
  );
  AccountRow copyWithCompanion(AccountsCompanion data) {
    return AccountRow(
      id: data.id.present ? data.id.value : this.id,
      office: data.office.present ? data.office.value : this.office,
      token: data.token.present ? data.token.value : this.token,
      book: data.book.present ? data.book.value : this.book,
      nextSheet: data.nextSheet.present ? data.nextSheet.value : this.nextSheet,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      rep: data.rep.present ? data.rep.value : this.rep,
      company: data.company.present ? data.company.value : this.company,
      lastSent: data.lastSent.present ? data.lastSent.value : this.lastSent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountRow(')
          ..write('id: $id, ')
          ..write('office: $office, ')
          ..write('token: $token, ')
          ..write('book: $book, ')
          ..write('nextSheet: $nextSheet, ')
          ..write('cursor: $cursor, ')
          ..write('rep: $rep, ')
          ..write('company: $company, ')
          ..write('lastSent: $lastSent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    office,
    token,
    book,
    nextSheet,
    cursor,
    rep,
    company,
    lastSent,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountRow &&
          other.id == this.id &&
          other.office == this.office &&
          other.token == this.token &&
          other.book == this.book &&
          other.nextSheet == this.nextSheet &&
          other.cursor == this.cursor &&
          other.rep == this.rep &&
          other.company == this.company &&
          other.lastSent == this.lastSent);
}

class AccountsCompanion extends UpdateCompanion<AccountRow> {
  final Value<int> id;
  final Value<String> office;
  final Value<String> token;
  final Value<int> book;
  final Value<int> nextSheet;
  final Value<int> cursor;
  final Value<String> rep;
  final Value<String> company;
  final Value<DateTime?> lastSent;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.office = const Value.absent(),
    this.token = const Value.absent(),
    this.book = const Value.absent(),
    this.nextSheet = const Value.absent(),
    this.cursor = const Value.absent(),
    this.rep = const Value.absent(),
    this.company = const Value.absent(),
    this.lastSent = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required String office,
    required String token,
    required int book,
    this.nextSheet = const Value.absent(),
    required int cursor,
    required String rep,
    required String company,
    this.lastSent = const Value.absent(),
  }) : office = Value(office),
       token = Value(token),
       book = Value(book),
       cursor = Value(cursor),
       rep = Value(rep),
       company = Value(company);
  static Insertable<AccountRow> custom({
    Expression<int>? id,
    Expression<String>? office,
    Expression<String>? token,
    Expression<int>? book,
    Expression<int>? nextSheet,
    Expression<int>? cursor,
    Expression<String>? rep,
    Expression<String>? company,
    Expression<DateTime>? lastSent,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (office != null) 'office': office,
      if (token != null) 'token': token,
      if (book != null) 'book': book,
      if (nextSheet != null) 'next_sheet': nextSheet,
      if (cursor != null) 'cursor': cursor,
      if (rep != null) 'rep': rep,
      if (company != null) 'company': company,
      if (lastSent != null) 'last_sent': lastSent,
    });
  }

  AccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? office,
    Value<String>? token,
    Value<int>? book,
    Value<int>? nextSheet,
    Value<int>? cursor,
    Value<String>? rep,
    Value<String>? company,
    Value<DateTime?>? lastSent,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      office: office ?? this.office,
      token: token ?? this.token,
      book: book ?? this.book,
      nextSheet: nextSheet ?? this.nextSheet,
      cursor: cursor ?? this.cursor,
      rep: rep ?? this.rep,
      company: company ?? this.company,
      lastSent: lastSent ?? this.lastSent,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (office.present) {
      map['office'] = Variable<String>(office.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (book.present) {
      map['book'] = Variable<int>(book.value);
    }
    if (nextSheet.present) {
      map['next_sheet'] = Variable<int>(nextSheet.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<int>(cursor.value);
    }
    if (rep.present) {
      map['rep'] = Variable<String>(rep.value);
    }
    if (company.present) {
      map['company'] = Variable<String>(company.value);
    }
    if (lastSent.present) {
      map['last_sent'] = Variable<DateTime>(lastSent.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('office: $office, ')
          ..write('token: $token, ')
          ..write('book: $book, ')
          ..write('nextSheet: $nextSheet, ')
          ..write('cursor: $cursor, ')
          ..write('rep: $rep, ')
          ..write('company: $company, ')
          ..write('lastSent: $lastSent')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products
    with TableInfo<$ProductsTable, ProductRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _perCartonMeta = const VerificationMeta(
    'perCarton',
  );
  @override
  late final GeneratedColumn<int> perCarton = GeneratedColumn<int>(
    'per_carton',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _piecePriceMeta = const VerificationMeta(
    'piecePrice',
  );
  @override
  late final GeneratedColumn<int> piecePrice = GeneratedColumn<int>(
    'piece_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cartonPriceMeta = const VerificationMeta(
    'cartonPrice',
  );
  @override
  late final GeneratedColumn<int> cartonPrice = GeneratedColumn<int>(
    'carton_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    perCarton,
    piecePrice,
    cartonPrice,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('per_carton')) {
      context.handle(
        _perCartonMeta,
        perCarton.isAcceptableOrUnknown(data['per_carton']!, _perCartonMeta),
      );
    } else if (isInserting) {
      context.missing(_perCartonMeta);
    }
    if (data.containsKey('piece_price')) {
      context.handle(
        _piecePriceMeta,
        piecePrice.isAcceptableOrUnknown(data['piece_price']!, _piecePriceMeta),
      );
    } else if (isInserting) {
      context.missing(_piecePriceMeta);
    }
    if (data.containsKey('carton_price')) {
      context.handle(
        _cartonPriceMeta,
        cartonPrice.isAcceptableOrUnknown(
          data['carton_price']!,
          _cartonPriceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cartonPriceMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    } else if (isInserting) {
      context.missing(_activeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      perCarton: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}per_carton'],
      )!,
      piecePrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}piece_price'],
      )!,
      cartonPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carton_price'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class ProductRow extends DataClass implements Insertable<ProductRow> {
  final String id;
  final String name;
  final int perCarton;
  final int piecePrice;
  final int cartonPrice;
  final bool active;
  const ProductRow({
    required this.id,
    required this.name,
    required this.perCarton,
    required this.piecePrice,
    required this.cartonPrice,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['per_carton'] = Variable<int>(perCarton);
    map['piece_price'] = Variable<int>(piecePrice);
    map['carton_price'] = Variable<int>(cartonPrice);
    map['active'] = Variable<bool>(active);
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      name: Value(name),
      perCarton: Value(perCarton),
      piecePrice: Value(piecePrice),
      cartonPrice: Value(cartonPrice),
      active: Value(active),
    );
  }

  factory ProductRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      perCarton: serializer.fromJson<int>(json['perCarton']),
      piecePrice: serializer.fromJson<int>(json['piecePrice']),
      cartonPrice: serializer.fromJson<int>(json['cartonPrice']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'perCarton': serializer.toJson<int>(perCarton),
      'piecePrice': serializer.toJson<int>(piecePrice),
      'cartonPrice': serializer.toJson<int>(cartonPrice),
      'active': serializer.toJson<bool>(active),
    };
  }

  ProductRow copyWith({
    String? id,
    String? name,
    int? perCarton,
    int? piecePrice,
    int? cartonPrice,
    bool? active,
  }) => ProductRow(
    id: id ?? this.id,
    name: name ?? this.name,
    perCarton: perCarton ?? this.perCarton,
    piecePrice: piecePrice ?? this.piecePrice,
    cartonPrice: cartonPrice ?? this.cartonPrice,
    active: active ?? this.active,
  );
  ProductRow copyWithCompanion(ProductsCompanion data) {
    return ProductRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      perCarton: data.perCarton.present ? data.perCarton.value : this.perCarton,
      piecePrice: data.piecePrice.present
          ? data.piecePrice.value
          : this.piecePrice,
      cartonPrice: data.cartonPrice.present
          ? data.cartonPrice.value
          : this.cartonPrice,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('perCarton: $perCarton, ')
          ..write('piecePrice: $piecePrice, ')
          ..write('cartonPrice: $cartonPrice, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, perCarton, piecePrice, cartonPrice, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.perCarton == this.perCarton &&
          other.piecePrice == this.piecePrice &&
          other.cartonPrice == this.cartonPrice &&
          other.active == this.active);
}

class ProductsCompanion extends UpdateCompanion<ProductRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> perCarton;
  final Value<int> piecePrice;
  final Value<int> cartonPrice;
  final Value<bool> active;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.perCarton = const Value.absent(),
    this.piecePrice = const Value.absent(),
    this.cartonPrice = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String id,
    required String name,
    required int perCarton,
    required int piecePrice,
    required int cartonPrice,
    required bool active,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       perCarton = Value(perCarton),
       piecePrice = Value(piecePrice),
       cartonPrice = Value(cartonPrice),
       active = Value(active);
  static Insertable<ProductRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? perCarton,
    Expression<int>? piecePrice,
    Expression<int>? cartonPrice,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (perCarton != null) 'per_carton': perCarton,
      if (piecePrice != null) 'piece_price': piecePrice,
      if (cartonPrice != null) 'carton_price': cartonPrice,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? perCarton,
    Value<int>? piecePrice,
    Value<int>? cartonPrice,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      perCarton: perCarton ?? this.perCarton,
      piecePrice: piecePrice ?? this.piecePrice,
      cartonPrice: cartonPrice ?? this.cartonPrice,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (perCarton.present) {
      map['per_carton'] = Variable<int>(perCarton.value);
    }
    if (piecePrice.present) {
      map['piece_price'] = Variable<int>(piecePrice.value);
    }
    if (cartonPrice.present) {
      map['carton_price'] = Variable<int>(cartonPrice.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('perCarton: $perCarton, ')
          ..write('piecePrice: $piecePrice, ')
          ..write('cartonPrice: $cartonPrice, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, CustomerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _officeBalanceMeta = const VerificationMeta(
    'officeBalance',
  );
  @override
  late final GeneratedColumn<int> officeBalance = GeneratedColumn<int>(
    'office_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creditLimitMeta = const VerificationMeta(
    'creditLimit',
  );
  @override
  late final GeneratedColumn<int> creditLimit = GeneratedColumn<int>(
    'credit_limit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _daysMeta = const VerificationMeta('days');
  @override
  late final GeneratedColumn<int> days = GeneratedColumn<int>(
    'days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    address,
    phone,
    officeBalance,
    creditLimit,
    days,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('office_balance')) {
      context.handle(
        _officeBalanceMeta,
        officeBalance.isAcceptableOrUnknown(
          data['office_balance']!,
          _officeBalanceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_officeBalanceMeta);
    }
    if (data.containsKey('credit_limit')) {
      context.handle(
        _creditLimitMeta,
        creditLimit.isAcceptableOrUnknown(
          data['credit_limit']!,
          _creditLimitMeta,
        ),
      );
    }
    if (data.containsKey('days')) {
      context.handle(
        _daysMeta,
        days.isAcceptableOrUnknown(data['days']!, _daysMeta),
      );
    } else if (isInserting) {
      context.missing(_daysMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      officeBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}office_balance'],
      )!,
      creditLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit'],
      ),
      days: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class CustomerRow extends DataClass implements Insertable<CustomerRow> {
  final String id;
  final String name;
  final String address;
  final String phone;

  /// What the office knows. Documents still in the outbox are added when it is read.
  final int officeBalance;
  final int? creditLimit;
  final int days;
  final int position;
  const CustomerRow({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.officeBalance,
    this.creditLimit,
    required this.days,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['address'] = Variable<String>(address);
    map['phone'] = Variable<String>(phone);
    map['office_balance'] = Variable<int>(officeBalance);
    if (!nullToAbsent || creditLimit != null) {
      map['credit_limit'] = Variable<int>(creditLimit);
    }
    map['days'] = Variable<int>(days);
    map['position'] = Variable<int>(position);
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      name: Value(name),
      address: Value(address),
      phone: Value(phone),
      officeBalance: Value(officeBalance),
      creditLimit: creditLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimit),
      days: Value(days),
      position: Value(position),
    );
  }

  factory CustomerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      address: serializer.fromJson<String>(json['address']),
      phone: serializer.fromJson<String>(json['phone']),
      officeBalance: serializer.fromJson<int>(json['officeBalance']),
      creditLimit: serializer.fromJson<int?>(json['creditLimit']),
      days: serializer.fromJson<int>(json['days']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'address': serializer.toJson<String>(address),
      'phone': serializer.toJson<String>(phone),
      'officeBalance': serializer.toJson<int>(officeBalance),
      'creditLimit': serializer.toJson<int?>(creditLimit),
      'days': serializer.toJson<int>(days),
      'position': serializer.toJson<int>(position),
    };
  }

  CustomerRow copyWith({
    String? id,
    String? name,
    String? address,
    String? phone,
    int? officeBalance,
    Value<int?> creditLimit = const Value.absent(),
    int? days,
    int? position,
  }) => CustomerRow(
    id: id ?? this.id,
    name: name ?? this.name,
    address: address ?? this.address,
    phone: phone ?? this.phone,
    officeBalance: officeBalance ?? this.officeBalance,
    creditLimit: creditLimit.present ? creditLimit.value : this.creditLimit,
    days: days ?? this.days,
    position: position ?? this.position,
  );
  CustomerRow copyWithCompanion(CustomersCompanion data) {
    return CustomerRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      address: data.address.present ? data.address.value : this.address,
      phone: data.phone.present ? data.phone.value : this.phone,
      officeBalance: data.officeBalance.present
          ? data.officeBalance.value
          : this.officeBalance,
      creditLimit: data.creditLimit.present
          ? data.creditLimit.value
          : this.creditLimit,
      days: data.days.present ? data.days.value : this.days,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('phone: $phone, ')
          ..write('officeBalance: $officeBalance, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('days: $days, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    address,
    phone,
    officeBalance,
    creditLimit,
    days,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.address == this.address &&
          other.phone == this.phone &&
          other.officeBalance == this.officeBalance &&
          other.creditLimit == this.creditLimit &&
          other.days == this.days &&
          other.position == this.position);
}

class CustomersCompanion extends UpdateCompanion<CustomerRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> address;
  final Value<String> phone;
  final Value<int> officeBalance;
  final Value<int?> creditLimit;
  final Value<int> days;
  final Value<int> position;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.address = const Value.absent(),
    this.phone = const Value.absent(),
    this.officeBalance = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.days = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String id,
    required String name,
    required String address,
    required String phone,
    required int officeBalance,
    this.creditLimit = const Value.absent(),
    required int days,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       address = Value(address),
       phone = Value(phone),
       officeBalance = Value(officeBalance),
       days = Value(days),
       position = Value(position);
  static Insertable<CustomerRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? address,
    Expression<String>? phone,
    Expression<int>? officeBalance,
    Expression<int>? creditLimit,
    Expression<int>? days,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      if (officeBalance != null) 'office_balance': officeBalance,
      if (creditLimit != null) 'credit_limit': creditLimit,
      if (days != null) 'days': days,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? address,
    Value<String>? phone,
    Value<int>? officeBalance,
    Value<int?>? creditLimit,
    Value<int>? days,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      officeBalance: officeBalance ?? this.officeBalance,
      creditLimit: creditLimit ?? this.creditLimit,
      days: days ?? this.days,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (officeBalance.present) {
      map['office_balance'] = Variable<int>(officeBalance.value);
    }
    if (creditLimit.present) {
      map['credit_limit'] = Variable<int>(creditLimit.value);
    }
    if (days.present) {
      map['days'] = Variable<int>(days.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('phone: $phone, ')
          ..write('officeBalance: $officeBalance, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('days: $days, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DaysTable extends Days with TableInfo<$DaysTable, DayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openingMeta = const VerificationMeta(
    'opening',
  );
  @override
  late final GeneratedColumn<String> opening = GeneratedColumn<String>(
    'opening',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingCashMeta = const VerificationMeta(
    'openingCash',
  );
  @override
  late final GeneratedColumn<int> openingCash = GeneratedColumn<int>(
    'opening_cash',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    openedAt,
    closedAt,
    opening,
    openingCash,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'days';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('opening')) {
      context.handle(
        _openingMeta,
        opening.isAcceptableOrUnknown(data['opening']!, _openingMeta),
      );
    } else if (isInserting) {
      context.missing(_openingMeta);
    }
    if (data.containsKey('opening_cash')) {
      context.handle(
        _openingCashMeta,
        openingCash.isAcceptableOrUnknown(
          data['opening_cash']!,
          _openingCashMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      ),
      opening: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opening'],
      )!,
      openingCash: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_cash'],
      )!,
    );
  }

  @override
  $DaysTable createAlias(String alias) {
    return $DaysTable(attachedDatabase, alias);
  }
}

class DayRow extends DataClass implements Insertable<DayRow> {
  final int id;
  final DateTime openedAt;
  final DateTime? closedAt;
  final String opening;
  final int openingCash;
  const DayRow({
    required this.id,
    required this.openedAt,
    this.closedAt,
    required this.opening,
    required this.openingCash,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['opened_at'] = Variable<DateTime>(openedAt);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    map['opening'] = Variable<String>(opening);
    map['opening_cash'] = Variable<int>(openingCash);
    return map;
  }

  DaysCompanion toCompanion(bool nullToAbsent) {
    return DaysCompanion(
      id: Value(id),
      openedAt: Value(openedAt),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      opening: Value(opening),
      openingCash: Value(openingCash),
    );
  }

  factory DayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayRow(
      id: serializer.fromJson<int>(json['id']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      opening: serializer.fromJson<String>(json['opening']),
      openingCash: serializer.fromJson<int>(json['openingCash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'openedAt': serializer.toJson<DateTime>(openedAt),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'opening': serializer.toJson<String>(opening),
      'openingCash': serializer.toJson<int>(openingCash),
    };
  }

  DayRow copyWith({
    int? id,
    DateTime? openedAt,
    Value<DateTime?> closedAt = const Value.absent(),
    String? opening,
    int? openingCash,
  }) => DayRow(
    id: id ?? this.id,
    openedAt: openedAt ?? this.openedAt,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    opening: opening ?? this.opening,
    openingCash: openingCash ?? this.openingCash,
  );
  DayRow copyWithCompanion(DaysCompanion data) {
    return DayRow(
      id: data.id.present ? data.id.value : this.id,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      opening: data.opening.present ? data.opening.value : this.opening,
      openingCash: data.openingCash.present
          ? data.openingCash.value
          : this.openingCash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayRow(')
          ..write('id: $id, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('opening: $opening, ')
          ..write('openingCash: $openingCash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, openedAt, closedAt, opening, openingCash);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayRow &&
          other.id == this.id &&
          other.openedAt == this.openedAt &&
          other.closedAt == this.closedAt &&
          other.opening == this.opening &&
          other.openingCash == this.openingCash);
}

class DaysCompanion extends UpdateCompanion<DayRow> {
  final Value<int> id;
  final Value<DateTime> openedAt;
  final Value<DateTime?> closedAt;
  final Value<String> opening;
  final Value<int> openingCash;
  const DaysCompanion({
    this.id = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.opening = const Value.absent(),
    this.openingCash = const Value.absent(),
  });
  DaysCompanion.insert({
    this.id = const Value.absent(),
    required DateTime openedAt,
    this.closedAt = const Value.absent(),
    required String opening,
    this.openingCash = const Value.absent(),
  }) : openedAt = Value(openedAt),
       opening = Value(opening);
  static Insertable<DayRow> custom({
    Expression<int>? id,
    Expression<DateTime>? openedAt,
    Expression<DateTime>? closedAt,
    Expression<String>? opening,
    Expression<int>? openingCash,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (openedAt != null) 'opened_at': openedAt,
      if (closedAt != null) 'closed_at': closedAt,
      if (opening != null) 'opening': opening,
      if (openingCash != null) 'opening_cash': openingCash,
    });
  }

  DaysCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? openedAt,
    Value<DateTime?>? closedAt,
    Value<String>? opening,
    Value<int>? openingCash,
  }) {
    return DaysCompanion(
      id: id ?? this.id,
      openedAt: openedAt ?? this.openedAt,
      closedAt: closedAt ?? this.closedAt,
      opening: opening ?? this.opening,
      openingCash: openingCash ?? this.openingCash,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (opening.present) {
      map['opening'] = Variable<String>(opening.value);
    }
    if (openingCash.present) {
      map['opening_cash'] = Variable<int>(openingCash.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DaysCompanion(')
          ..write('id: $id, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('opening: $opening, ')
          ..write('openingCash: $openingCash')
          ..write(')'))
        .toString();
  }
}

class $LoadsTable extends Loads with TableInfo<$LoadsTable, LoadRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES days (id)',
    ),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, day, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loads';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoadRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoadRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoadRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
    );
  }

  @override
  $LoadsTable createAlias(String alias) {
    return $LoadsTable(attachedDatabase, alias);
  }
}

class LoadRow extends DataClass implements Insertable<LoadRow> {
  final String id;
  final int day;
  final String body;
  const LoadRow({required this.id, required this.day, required this.body});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['day'] = Variable<int>(day);
    map['body'] = Variable<String>(body);
    return map;
  }

  LoadsCompanion toCompanion(bool nullToAbsent) {
    return LoadsCompanion(id: Value(id), day: Value(day), body: Value(body));
  }

  factory LoadRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoadRow(
      id: serializer.fromJson<String>(json['id']),
      day: serializer.fromJson<int>(json['day']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'day': serializer.toJson<int>(day),
      'body': serializer.toJson<String>(body),
    };
  }

  LoadRow copyWith({String? id, int? day, String? body}) =>
      LoadRow(id: id ?? this.id, day: day ?? this.day, body: body ?? this.body);
  LoadRow copyWithCompanion(LoadsCompanion data) {
    return LoadRow(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoadRow(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, day, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoadRow &&
          other.id == this.id &&
          other.day == this.day &&
          other.body == this.body);
}

class LoadsCompanion extends UpdateCompanion<LoadRow> {
  final Value<String> id;
  final Value<int> day;
  final Value<String> body;
  final Value<int> rowid;
  const LoadsCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LoadsCompanion.insert({
    required String id,
    required int day,
    required String body,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       day = Value(day),
       body = Value(body);
  static Insertable<LoadRow> custom({
    Expression<String>? id,
    Expression<int>? day,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LoadsCompanion copyWith({
    Value<String>? id,
    Value<int>? day,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return LoadsCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoadsCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocsTable extends Docs with TableInfo<$DocsTable, DocRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sheetMeta = const VerificationMeta('sheet');
  @override
  late final GeneratedColumn<int> sheet = GeneratedColumn<int>(
    'sheet',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES days (id)',
    ),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, sheet, day, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'docs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sheet')) {
      context.handle(
        _sheetMeta,
        sheet.isAcceptableOrUnknown(data['sheet']!, _sheetMeta),
      );
    } else if (isInserting) {
      context.missing(_sheetMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sheet: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sheet'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
    );
  }

  @override
  $DocsTable createAlias(String alias) {
    return $DocsTable(attachedDatabase, alias);
  }
}

class DocRow extends DataClass implements Insertable<DocRow> {
  final String id;
  final int sheet;
  final int day;
  final String body;
  const DocRow({
    required this.id,
    required this.sheet,
    required this.day,
    required this.body,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sheet'] = Variable<int>(sheet);
    map['day'] = Variable<int>(day);
    map['body'] = Variable<String>(body);
    return map;
  }

  DocsCompanion toCompanion(bool nullToAbsent) {
    return DocsCompanion(
      id: Value(id),
      sheet: Value(sheet),
      day: Value(day),
      body: Value(body),
    );
  }

  factory DocRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocRow(
      id: serializer.fromJson<String>(json['id']),
      sheet: serializer.fromJson<int>(json['sheet']),
      day: serializer.fromJson<int>(json['day']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sheet': serializer.toJson<int>(sheet),
      'day': serializer.toJson<int>(day),
      'body': serializer.toJson<String>(body),
    };
  }

  DocRow copyWith({String? id, int? sheet, int? day, String? body}) => DocRow(
    id: id ?? this.id,
    sheet: sheet ?? this.sheet,
    day: day ?? this.day,
    body: body ?? this.body,
  );
  DocRow copyWithCompanion(DocsCompanion data) {
    return DocRow(
      id: data.id.present ? data.id.value : this.id,
      sheet: data.sheet.present ? data.sheet.value : this.sheet,
      day: data.day.present ? data.day.value : this.day,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocRow(')
          ..write('id: $id, ')
          ..write('sheet: $sheet, ')
          ..write('day: $day, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sheet, day, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocRow &&
          other.id == this.id &&
          other.sheet == this.sheet &&
          other.day == this.day &&
          other.body == this.body);
}

class DocsCompanion extends UpdateCompanion<DocRow> {
  final Value<String> id;
  final Value<int> sheet;
  final Value<int> day;
  final Value<String> body;
  final Value<int> rowid;
  const DocsCompanion({
    this.id = const Value.absent(),
    this.sheet = const Value.absent(),
    this.day = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocsCompanion.insert({
    required String id,
    required int sheet,
    required int day,
    required String body,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sheet = Value(sheet),
       day = Value(day),
       body = Value(body);
  static Insertable<DocRow> custom({
    Expression<String>? id,
    Expression<int>? sheet,
    Expression<int>? day,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sheet != null) 'sheet': sheet,
      if (day != null) 'day': day,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocsCompanion copyWith({
    Value<String>? id,
    Value<int>? sheet,
    Value<int>? day,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return DocsCompanion(
      id: id ?? this.id,
      sheet: sheet ?? this.sheet,
      day: day ?? this.day,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sheet.present) {
      map['sheet'] = Variable<int>(sheet.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocsCompanion(')
          ..write('id: $id, ')
          ..write('sheet: $sheet, ')
          ..write('day: $day, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _docMeta = const VerificationMeta('doc');
  @override
  late final GeneratedColumn<String> doc = GeneratedColumn<String>(
    'doc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES docs (id)',
    ),
  );
  static const VerificationMeta _problemMeta = const VerificationMeta(
    'problem',
  );
  @override
  late final GeneratedColumn<String> problem = GeneratedColumn<String>(
    'problem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [position, doc, problem];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('doc')) {
      context.handle(
        _docMeta,
        doc.isAcceptableOrUnknown(data['doc']!, _docMeta),
      );
    } else if (isInserting) {
      context.missing(_docMeta);
    }
    if (data.containsKey('problem')) {
      context.handle(
        _problemMeta,
        problem.isAcceptableOrUnknown(data['problem']!, _problemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {position};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      doc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doc'],
      )!,
      problem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}problem'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int position;
  final String doc;

  /// Why the office refused it. Null while it waits for a connection.
  final String? problem;
  const OutboxRow({required this.position, required this.doc, this.problem});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['position'] = Variable<int>(position);
    map['doc'] = Variable<String>(doc);
    if (!nullToAbsent || problem != null) {
      map['problem'] = Variable<String>(problem);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      position: Value(position),
      doc: Value(doc),
      problem: problem == null && nullToAbsent
          ? const Value.absent()
          : Value(problem),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      position: serializer.fromJson<int>(json['position']),
      doc: serializer.fromJson<String>(json['doc']),
      problem: serializer.fromJson<String?>(json['problem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'position': serializer.toJson<int>(position),
      'doc': serializer.toJson<String>(doc),
      'problem': serializer.toJson<String?>(problem),
    };
  }

  OutboxRow copyWith({
    int? position,
    String? doc,
    Value<String?> problem = const Value.absent(),
  }) => OutboxRow(
    position: position ?? this.position,
    doc: doc ?? this.doc,
    problem: problem.present ? problem.value : this.problem,
  );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      position: data.position.present ? data.position.value : this.position,
      doc: data.doc.present ? data.doc.value : this.doc,
      problem: data.problem.present ? data.problem.value : this.problem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('position: $position, ')
          ..write('doc: $doc, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(position, doc, problem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.position == this.position &&
          other.doc == this.doc &&
          other.problem == this.problem);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> position;
  final Value<String> doc;
  final Value<String?> problem;
  const OutboxCompanion({
    this.position = const Value.absent(),
    this.doc = const Value.absent(),
    this.problem = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.position = const Value.absent(),
    required String doc,
    this.problem = const Value.absent(),
  }) : doc = Value(doc);
  static Insertable<OutboxRow> custom({
    Expression<int>? position,
    Expression<String>? doc,
    Expression<String>? problem,
  }) {
    return RawValuesInsertable({
      if (position != null) 'position': position,
      if (doc != null) 'doc': doc,
      if (problem != null) 'problem': problem,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? position,
    Value<String>? doc,
    Value<String?>? problem,
  }) {
    return OutboxCompanion(
      position: position ?? this.position,
      doc: doc ?? this.doc,
      problem: problem ?? this.problem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (doc.present) {
      map['doc'] = Variable<String>(doc.value);
    }
    if (problem.present) {
      map['problem'] = Variable<String>(problem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('position: $position, ')
          ..write('doc: $doc, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String name;
  final String value;
  const SettingRow({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(name: Value(name), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? name, String? value}) =>
      SettingRow(name: name ?? this.name, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.name == this.name &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LaffaDatabase extends GeneratedDatabase {
  _$LaffaDatabase(QueryExecutor e) : super(e);
  $LaffaDatabaseManager get managers => $LaffaDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $DaysTable days = $DaysTable(this);
  late final $LoadsTable loads = $LoadsTable(this);
  late final $DocsTable docs = $DocsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    products,
    customers,
    days,
    loads,
    docs,
    outbox,
    settings,
  ];
}

typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  required String office,
  required String token,
  required int book,
  Value<int> nextSheet,
  required int cursor,
  required String rep,
  required String company,
  Value<DateTime?> lastSent,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  Value<String> office,
  Value<String> token,
  Value<int> book,
  Value<int> nextSheet,
  Value<int> cursor,
  Value<String> rep,
  Value<String> company,
  Value<DateTime?> lastSent,
});

class $$AccountsTableFilterComposer
    extends Composer<_$LaffaDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get office => $composableBuilder(
    column: $table.office,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextSheet => $composableBuilder(
    column: $table.nextSheet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rep => $composableBuilder(
    column: $table.rep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get company => $composableBuilder(
    column: $table.company,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSent => $composableBuilder(
    column: $table.lastSent,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer
    extends Composer<_$LaffaDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get office => $composableBuilder(
    column: $table.office,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextSheet => $composableBuilder(
    column: $table.nextSheet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rep => $composableBuilder(
    column: $table.rep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get company => $composableBuilder(
    column: $table.company,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSent => $composableBuilder(
    column: $table.lastSent,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$LaffaDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get office =>
      $composableBuilder(column: $table.office, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<int> get book =>
      $composableBuilder(column: $table.book, builder: (column) => column);

  GeneratedColumn<int> get nextSheet =>
      $composableBuilder(column: $table.nextSheet, builder: (column) => column);

  GeneratedColumn<int> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<String> get rep =>
      $composableBuilder(column: $table.rep, builder: (column) => column);

  GeneratedColumn<String> get company =>
      $composableBuilder(column: $table.company, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSent =>
      $composableBuilder(column: $table.lastSent, builder: (column) => column);
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$LaffaDatabase,
          $AccountsTable,
          AccountRow,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (
            AccountRow,
            BaseReferences<_$LaffaDatabase, $AccountsTable, AccountRow>,
          ),
          AccountRow,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$LaffaDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> office = const Value.absent(),
                Value<String> token = const Value.absent(),
                Value<int> book = const Value.absent(),
                Value<int> nextSheet = const Value.absent(),
                Value<int> cursor = const Value.absent(),
                Value<String> rep = const Value.absent(),
                Value<String> company = const Value.absent(),
                Value<DateTime?> lastSent = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                office: office,
                token: token,
                book: book,
                nextSheet: nextSheet,
                cursor: cursor,
                rep: rep,
                company: company,
                lastSent: lastSent,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String office,
                required String token,
                required int book,
                Value<int> nextSheet = const Value.absent(),
                required int cursor,
                required String rep,
                required String company,
                Value<DateTime?> lastSent = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                office: office,
                token: token,
                book: book,
                nextSheet: nextSheet,
                cursor: cursor,
                rep: rep,
                company: company,
                lastSent: lastSent,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, AccountRow>(table),
                  BaseReferences<_$LaffaDatabase, $AccountsTable, AccountRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$LaffaDatabase,
      $AccountsTable,
      AccountRow,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (AccountRow, BaseReferences<_$LaffaDatabase, $AccountsTable, AccountRow>),
      AccountRow,
      PrefetchHooks Function()
    >;
typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({
  required String id,
  required String name,
  required int perCarton,
  required int piecePrice,
  required int cartonPrice,
  required bool active,
  Value<int> rowid,
});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> perCarton,
  Value<int> piecePrice,
  Value<int> cartonPrice,
  Value<bool> active,
  Value<int> rowid,
});

class $$ProductsTableFilterComposer
    extends Composer<_$LaffaDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get perCarton => $composableBuilder(
    column: $table.perCarton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get piecePrice => $composableBuilder(
    column: $table.piecePrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cartonPrice => $composableBuilder(
    column: $table.cartonPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductsTableOrderingComposer
    extends Composer<_$LaffaDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get perCarton => $composableBuilder(
    column: $table.perCarton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get piecePrice => $composableBuilder(
    column: $table.piecePrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cartonPrice => $composableBuilder(
    column: $table.cartonPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$LaffaDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get perCarton =>
      $composableBuilder(column: $table.perCarton, builder: (column) => column);

  GeneratedColumn<int> get piecePrice => $composableBuilder(
    column: $table.piecePrice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cartonPrice => $composableBuilder(
    column: $table.cartonPrice,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$LaffaDatabase,
          $ProductsTable,
          ProductRow,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (
            ProductRow,
            BaseReferences<_$LaffaDatabase, $ProductsTable, ProductRow>,
          ),
          ProductRow,
          PrefetchHooks Function()
        > {
  $$ProductsTableTableManager(_$LaffaDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> perCarton = const Value.absent(),
                Value<int> piecePrice = const Value.absent(),
                Value<int> cartonPrice = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                name: name,
                perCarton: perCarton,
                piecePrice: piecePrice,
                cartonPrice: cartonPrice,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int perCarton,
                required int piecePrice,
                required int cartonPrice,
                required bool active,
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                name: name,
                perCarton: perCarton,
                piecePrice: piecePrice,
                cartonPrice: cartonPrice,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductsTable, ProductRow>(table),
                  BaseReferences<_$LaffaDatabase, $ProductsTable, ProductRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$LaffaDatabase,
      $ProductsTable,
      ProductRow,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (ProductRow, BaseReferences<_$LaffaDatabase, $ProductsTable, ProductRow>),
      ProductRow,
      PrefetchHooks Function()
    >;
typedef $$CustomersTableCreateCompanionBuilder = CustomersCompanion Function({
  required String id,
  required String name,
  required String address,
  required String phone,
  required int officeBalance,
  Value<int?> creditLimit,
  required int days,
  required int position,
  Value<int> rowid,
});
typedef $$CustomersTableUpdateCompanionBuilder = CustomersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> address,
  Value<String> phone,
  Value<int> officeBalance,
  Value<int?> creditLimit,
  Value<int> days,
  Value<int> position,
  Value<int> rowid,
});

class $$CustomersTableFilterComposer
    extends Composer<_$LaffaDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get officeBalance => $composableBuilder(
    column: $table.officeBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomersTableOrderingComposer
    extends Composer<_$LaffaDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get officeBalance => $composableBuilder(
    column: $table.officeBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$LaffaDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<int> get officeBalance => $composableBuilder(
    column: $table.officeBalance,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get days =>
      $composableBuilder(column: $table.days, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$LaffaDatabase,
          $CustomersTable,
          CustomerRow,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (
            CustomerRow,
            BaseReferences<_$LaffaDatabase, $CustomersTable, CustomerRow>,
          ),
          CustomerRow,
          PrefetchHooks Function()
        > {
  $$CustomersTableTableManager(_$LaffaDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<int> officeBalance = const Value.absent(),
                Value<int?> creditLimit = const Value.absent(),
                Value<int> days = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                name: name,
                address: address,
                phone: phone,
                officeBalance: officeBalance,
                creditLimit: creditLimit,
                days: days,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String address,
                required String phone,
                required int officeBalance,
                Value<int?> creditLimit = const Value.absent(),
                required int days,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                name: name,
                address: address,
                phone: phone,
                officeBalance: officeBalance,
                creditLimit: creditLimit,
                days: days,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomersTable, CustomerRow>(table),
                  BaseReferences<_$LaffaDatabase, $CustomersTable, CustomerRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$LaffaDatabase,
      $CustomersTable,
      CustomerRow,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (
        CustomerRow,
        BaseReferences<_$LaffaDatabase, $CustomersTable, CustomerRow>,
      ),
      CustomerRow,
      PrefetchHooks Function()
    >;
typedef $$DaysTableCreateCompanionBuilder = DaysCompanion Function({
  Value<int> id,
  required DateTime openedAt,
  Value<DateTime?> closedAt,
  required String opening,
  Value<int> openingCash,
});
typedef $$DaysTableUpdateCompanionBuilder = DaysCompanion Function({
  Value<int> id,
  Value<DateTime> openedAt,
  Value<DateTime?> closedAt,
  Value<String> opening,
  Value<int> openingCash,
});

final class $$DaysTableReferences
    extends BaseReferences<_$LaffaDatabase, $DaysTable, DayRow> {
  $$DaysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LoadsTable, List<LoadRow>> _loadsRefsTable(
    _$LaffaDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.loads,
    aliasName: 'days__id__loads__day',
  );

  $$LoadsTableProcessedTableManager get loadsRefs {
    final manager = $$LoadsTableTableManager(
      $_db,
      $_db.loads,
    ).filter((f) => f.day.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_loadsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocsTable, List<DocRow>> _docsRefsTable(
    _$LaffaDatabase db,
  ) => MultiTypedResultKey.fromTable(db.docs, aliasName: 'days__id__docs__day');

  $$DocsTableProcessedTableManager get docsRefs {
    final manager = $$DocsTableTableManager(
      $_db,
      $_db.docs,
    ).filter((f) => f.day.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_docsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DaysTableFilterComposer extends Composer<_$LaffaDatabase, $DaysTable> {
  $$DaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingCash => $composableBuilder(
    column: $table.openingCash,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> loadsRefs(
    Expression<bool> Function($$LoadsTableFilterComposer f) f,
  ) {
    final $$LoadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loads,
      getReferencedColumn: (t) => t.day,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoadsTableFilterComposer(
            $db: $db,
            $table: $db.loads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> docsRefs(
    Expression<bool> Function($$DocsTableFilterComposer f) f,
  ) {
    final $$DocsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.docs,
      getReferencedColumn: (t) => t.day,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocsTableFilterComposer(
            $db: $db,
            $table: $db.docs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DaysTableOrderingComposer
    extends Composer<_$LaffaDatabase, $DaysTable> {
  $$DaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingCash => $composableBuilder(
    column: $table.openingCash,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DaysTableAnnotationComposer
    extends Composer<_$LaffaDatabase, $DaysTable> {
  $$DaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<String> get opening =>
      $composableBuilder(column: $table.opening, builder: (column) => column);

  GeneratedColumn<int> get openingCash => $composableBuilder(
    column: $table.openingCash,
    builder: (column) => column,
  );

  Expression<T> loadsRefs<T extends Object>(
    Expression<T> Function($$LoadsTableAnnotationComposer a) f,
  ) {
    final $$LoadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loads,
      getReferencedColumn: (t) => t.day,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoadsTableAnnotationComposer(
            $db: $db,
            $table: $db.loads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> docsRefs<T extends Object>(
    Expression<T> Function($$DocsTableAnnotationComposer a) f,
  ) {
    final $$DocsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.docs,
      getReferencedColumn: (t) => t.day,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocsTableAnnotationComposer(
            $db: $db,
            $table: $db.docs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DaysTableTableManager
    extends
        RootTableManager<
          _$LaffaDatabase,
          $DaysTable,
          DayRow,
          $$DaysTableFilterComposer,
          $$DaysTableOrderingComposer,
          $$DaysTableAnnotationComposer,
          $$DaysTableCreateCompanionBuilder,
          $$DaysTableUpdateCompanionBuilder,
          (DayRow, $$DaysTableReferences),
          DayRow,
          PrefetchHooks Function({bool loadsRefs, bool docsRefs})
        > {
  $$DaysTableTableManager(_$LaffaDatabase db, $DaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<String> opening = const Value.absent(),
                Value<int> openingCash = const Value.absent(),
              }) => DaysCompanion(
                id: id,
                openedAt: openedAt,
                closedAt: closedAt,
                opening: opening,
                openingCash: openingCash,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime openedAt,
                Value<DateTime?> closedAt = const Value.absent(),
                required String opening,
                Value<int> openingCash = const Value.absent(),
              }) => DaysCompanion.insert(
                id: id,
                openedAt: openedAt,
                closedAt: closedAt,
                opening: opening,
                openingCash: openingCash,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DaysTable, DayRow>(table),
                  $$DaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({loadsRefs = false, docsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (loadsRefs) db.loads,
                if (docsRefs) db.docs,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (loadsRefs)
                    await $_getPrefetchedDataByColumns<
                      DayRow,
                      $DaysTable,
                      LoadRow,
                      $LoadsTable
                    >(
                      currentTable: table,
                      referencedTable: $$DaysTableReferences._loadsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$DaysTableReferences(db, table, p0).loadsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'day',
                      typedResults: items,
                    ),
                  if (docsRefs)
                    await $_getPrefetchedDataByColumns<
                      DayRow,
                      $DaysTable,
                      DocRow,
                      $DocsTable
                    >(
                      currentTable: table,
                      referencedTable: $$DaysTableReferences._docsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DaysTableReferences(db, table, p0).docsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'day',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DaysTableProcessedTableManager =
    ProcessedTableManager<
      _$LaffaDatabase,
      $DaysTable,
      DayRow,
      $$DaysTableFilterComposer,
      $$DaysTableOrderingComposer,
      $$DaysTableAnnotationComposer,
      $$DaysTableCreateCompanionBuilder,
      $$DaysTableUpdateCompanionBuilder,
      (DayRow, $$DaysTableReferences),
      DayRow,
      PrefetchHooks Function({bool loadsRefs, bool docsRefs})
    >;
typedef $$LoadsTableCreateCompanionBuilder = LoadsCompanion Function({
  required String id,
  required int day,
  required String body,
  Value<int> rowid,
});
typedef $$LoadsTableUpdateCompanionBuilder = LoadsCompanion Function({
  Value<String> id,
  Value<int> day,
  Value<String> body,
  Value<int> rowid,
});

final class $$LoadsTableReferences
    extends BaseReferences<_$LaffaDatabase, $LoadsTable, LoadRow> {
  $$LoadsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DaysTable _dayTable(_$LaffaDatabase db) =>
      db.days.createAlias('loads__day__days__id');

  $$DaysTableProcessedTableManager get day {
    final $_column = $_itemColumn<int>('day')!;

    final manager = $$DaysTableTableManager(
      $_db,
      $_db.days,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dayTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LoadsTableFilterComposer
    extends Composer<_$LaffaDatabase, $LoadsTable> {
  $$LoadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  $$DaysTableFilterComposer get day {
    final $$DaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.days,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DaysTableFilterComposer(
            $db: $db,
            $table: $db.days,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoadsTableOrderingComposer
    extends Composer<_$LaffaDatabase, $LoadsTable> {
  $$LoadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  $$DaysTableOrderingComposer get day {
    final $$DaysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.days,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DaysTableOrderingComposer(
            $db: $db,
            $table: $db.days,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoadsTableAnnotationComposer
    extends Composer<_$LaffaDatabase, $LoadsTable> {
  $$LoadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  $$DaysTableAnnotationComposer get day {
    final $$DaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.days,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DaysTableAnnotationComposer(
            $db: $db,
            $table: $db.days,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoadsTableTableManager
    extends
        RootTableManager<
          _$LaffaDatabase,
          $LoadsTable,
          LoadRow,
          $$LoadsTableFilterComposer,
          $$LoadsTableOrderingComposer,
          $$LoadsTableAnnotationComposer,
          $$LoadsTableCreateCompanionBuilder,
          $$LoadsTableUpdateCompanionBuilder,
          (LoadRow, $$LoadsTableReferences),
          LoadRow,
          PrefetchHooks Function({bool day})
        > {
  $$LoadsTableTableManager(_$LaffaDatabase db, $LoadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> day = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LoadsCompanion(id: id, day: day, body: body, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required int day,
                required String body,
                Value<int> rowid = const Value.absent(),
              }) => LoadsCompanion.insert(
                id: id,
                day: day,
                body: body,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoadsTable, LoadRow>(table),
                  $$LoadsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({day = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (day) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.day,
                        referencedTable: $$LoadsTableReferences._dayTable(db),
                        referencedColumn: $$LoadsTableReferences
                            ._dayTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LoadsTableProcessedTableManager =
    ProcessedTableManager<
      _$LaffaDatabase,
      $LoadsTable,
      LoadRow,
      $$LoadsTableFilterComposer,
      $$LoadsTableOrderingComposer,
      $$LoadsTableAnnotationComposer,
      $$LoadsTableCreateCompanionBuilder,
      $$LoadsTableUpdateCompanionBuilder,
      (LoadRow, $$LoadsTableReferences),
      LoadRow,
      PrefetchHooks Function({bool day})
    >;
typedef $$DocsTableCreateCompanionBuilder = DocsCompanion Function({
  required String id,
  required int sheet,
  required int day,
  required String body,
  Value<int> rowid,
});
typedef $$DocsTableUpdateCompanionBuilder = DocsCompanion Function({
  Value<String> id,
  Value<int> sheet,
  Value<int> day,
  Value<String> body,
  Value<int> rowid,
});

final class $$DocsTableReferences
    extends BaseReferences<_$LaffaDatabase, $DocsTable, DocRow> {
  $$DocsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DaysTable _dayTable(_$LaffaDatabase db) =>
      db.days.createAlias('docs__day__days__id');

  $$DaysTableProcessedTableManager get day {
    final $_column = $_itemColumn<int>('day')!;

    final manager = $$DaysTableTableManager(
      $_db,
      $_db.days,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dayTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$OutboxTable, List<OutboxRow>> _outboxRefsTable(
    _$LaffaDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.outbox,
    aliasName: 'docs__id__outbox__doc',
  );

  $$OutboxTableProcessedTableManager get outboxRefs {
    final manager = $$OutboxTableTableManager(
      $_db,
      $_db.outbox,
    ).filter((f) => f.doc.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outboxRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DocsTableFilterComposer extends Composer<_$LaffaDatabase, $DocsTable> {
  $$DocsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sheet => $composableBuilder(
    column: $table.sheet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  $$DaysTableFilterComposer get day {
    final $$DaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.days,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DaysTableFilterComposer(
            $db: $db,
            $table: $db.days,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> outboxRefs(
    Expression<bool> Function($$OutboxTableFilterComposer f) f,
  ) {
    final $$OutboxTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outbox,
      getReferencedColumn: (t) => t.doc,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutboxTableFilterComposer(
            $db: $db,
            $table: $db.outbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocsTableOrderingComposer
    extends Composer<_$LaffaDatabase, $DocsTable> {
  $$DocsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sheet => $composableBuilder(
    column: $table.sheet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  $$DaysTableOrderingComposer get day {
    final $$DaysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.days,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DaysTableOrderingComposer(
            $db: $db,
            $table: $db.days,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocsTableAnnotationComposer
    extends Composer<_$LaffaDatabase, $DocsTable> {
  $$DocsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sheet =>
      $composableBuilder(column: $table.sheet, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  $$DaysTableAnnotationComposer get day {
    final $$DaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.days,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DaysTableAnnotationComposer(
            $db: $db,
            $table: $db.days,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> outboxRefs<T extends Object>(
    Expression<T> Function($$OutboxTableAnnotationComposer a) f,
  ) {
    final $$OutboxTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outbox,
      getReferencedColumn: (t) => t.doc,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutboxTableAnnotationComposer(
            $db: $db,
            $table: $db.outbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocsTableTableManager
    extends
        RootTableManager<
          _$LaffaDatabase,
          $DocsTable,
          DocRow,
          $$DocsTableFilterComposer,
          $$DocsTableOrderingComposer,
          $$DocsTableAnnotationComposer,
          $$DocsTableCreateCompanionBuilder,
          $$DocsTableUpdateCompanionBuilder,
          (DocRow, $$DocsTableReferences),
          DocRow,
          PrefetchHooks Function({bool day, bool outboxRefs})
        > {
  $$DocsTableTableManager(_$LaffaDatabase db, $DocsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> sheet = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocsCompanion(
                id: id,
                sheet: sheet,
                day: day,
                body: body,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int sheet,
                required int day,
                required String body,
                Value<int> rowid = const Value.absent(),
              }) => DocsCompanion.insert(
                id: id,
                sheet: sheet,
                day: day,
                body: body,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocsTable, DocRow>(table),
                  $$DocsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({day = false, outboxRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (outboxRefs) db.outbox],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (day) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.day,
                        referencedTable: $$DocsTableReferences._dayTable(db),
                        referencedColumn: $$DocsTableReferences
                            ._dayTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (outboxRefs)
                    await $_getPrefetchedDataByColumns<
                      DocRow,
                      $DocsTable,
                      OutboxRow,
                      $OutboxTable
                    >(
                      currentTable: table,
                      referencedTable: $$DocsTableReferences._outboxRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$DocsTableReferences(db, table, p0).outboxRefs,
                      currentColumn: 'id',
                      referencedColumn: 'doc',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DocsTableProcessedTableManager =
    ProcessedTableManager<
      _$LaffaDatabase,
      $DocsTable,
      DocRow,
      $$DocsTableFilterComposer,
      $$DocsTableOrderingComposer,
      $$DocsTableAnnotationComposer,
      $$DocsTableCreateCompanionBuilder,
      $$DocsTableUpdateCompanionBuilder,
      (DocRow, $$DocsTableReferences),
      DocRow,
      PrefetchHooks Function({bool day, bool outboxRefs})
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> position,
  required String doc,
  Value<String?> problem,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> position,
  Value<String> doc,
  Value<String?> problem,
});

final class $$OutboxTableReferences
    extends BaseReferences<_$LaffaDatabase, $OutboxTable, OutboxRow> {
  $$OutboxTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DocsTable _docTable(_$LaffaDatabase db) =>
      db.docs.createAlias('outbox__doc__docs__id');

  $$DocsTableProcessedTableManager get doc {
    final $_column = $_itemColumn<String>('doc')!;

    final manager = $$DocsTableTableManager(
      $_db,
      $_db.docs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_docTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OutboxTableFilterComposer
    extends Composer<_$LaffaDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get problem => $composableBuilder(
    column: $table.problem,
    builder: (column) => ColumnFilters(column),
  );

  $$DocsTableFilterComposer get doc {
    final $$DocsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.doc,
      referencedTable: $db.docs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocsTableFilterComposer(
            $db: $db,
            $table: $db.docs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutboxTableOrderingComposer
    extends Composer<_$LaffaDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get problem => $composableBuilder(
    column: $table.problem,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocsTableOrderingComposer get doc {
    final $$DocsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.doc,
      referencedTable: $db.docs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocsTableOrderingComposer(
            $db: $db,
            $table: $db.docs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$LaffaDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => column);

  $$DocsTableAnnotationComposer get doc {
    final $$DocsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.doc,
      referencedTable: $db.docs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocsTableAnnotationComposer(
            $db: $db,
            $table: $db.docs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$LaffaDatabase,
          $OutboxTable,
          OutboxRow,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxRow, $$OutboxTableReferences),
          OutboxRow,
          PrefetchHooks Function({bool doc})
        > {
  $$OutboxTableTableManager(_$LaffaDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> position = const Value.absent(),
            Value<String> doc = const Value.absent(),
            Value<String?> problem = const Value.absent(),
          }) => OutboxCompanion(position: position, doc: doc, problem: problem),
          createCompanionCallback:
              ({
                Value<int> position = const Value.absent(),
                required String doc,
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion.insert(
                position: position,
                doc: doc,
                problem: problem,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxRow>(table),
                  $$OutboxTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({doc = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (doc) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.doc,
                        referencedTable: $$OutboxTableReferences._docTable(db),
                        referencedColumn: $$OutboxTableReferences
                            ._docTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$LaffaDatabase,
      $OutboxTable,
      OutboxRow,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxRow, $$OutboxTableReferences),
      OutboxRow,
      PrefetchHooks Function({bool doc})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String name,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> name,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$LaffaDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$LaffaDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$LaffaDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$LaffaDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$LaffaDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$LaffaDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$LaffaDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$LaffaDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$LaffaDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;

class $LaffaDatabaseManager {
  final _$LaffaDatabase _db;
  $LaffaDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$DaysTableTableManager get days => $$DaysTableTableManager(_db, _db.days);
  $$LoadsTableTableManager get loads =>
      $$LoadsTableTableManager(_db, _db.loads);
  $$DocsTableTableManager get docs => $$DocsTableTableManager(_db, _db.docs);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
