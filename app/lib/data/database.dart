import 'package:drift/drift.dart';

part 'database.g.dart';

/// One row: which rep, which receipt book, and how far this phone has read the office's changes.
@DataClassName('AccountRow')
class Accounts extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Empty in the demo company.
  TextColumn get office => text()();
  TextColumn get token => text()();
  IntColumn get book => integer()();
  IntColumn get nextSheet => integer().withDefault(const Constant(1))();
  IntColumn get cursor => integer()();
  TextColumn get rep => text()();
  TextColumn get company => text()();
  DateTimeColumn get lastSent => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ProductRow')
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get perCarton => integer()();
  IntColumn get piecePrice => integer()();
  IntColumn get cartonPrice => integer()();
  BoolColumn get active => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CustomerRow')
class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get address => text()();
  TextColumn get phone => text()();

  /// What the office knows. Documents still in the outbox are added when it is read.
  IntColumn get officeBalance => integer()();
  IntColumn get creditLimit => integer().nullable()();
  IntColumn get days => integer()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// From one closing to the next.
@DataClassName('DayRow')
class Days extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get openedAt => dateTime()();
  DateTimeColumn get closedAt => dateTime().nullable()();
  TextColumn get opening => text()();
  IntColumn get openingCash => integer().withDefault(const Constant(0))();
}

@DataClassName('LoadRow')
class Loads extends Table {
  TextColumn get id => text()();
  IntColumn get day => integer().references(Days, #id)();
  TextColumn get body => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Every receipt this phone wrote. The body is exactly what the office gets.
@DataClassName('DocRow')
class Docs extends Table {
  TextColumn get id => text()();
  IntColumn get sheet => integer().unique()();
  IntColumn get day => integer().references(Days, #id)();
  TextColumn get body => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// What the office has not confirmed yet, in the order it happened. A row is
/// written together with its document and leaves only when the office confirms it.
@DataClassName('OutboxRow')
class Outbox extends Table {
  IntColumn get position => integer().autoIncrement()();
  TextColumn get doc => text().unique().references(Docs, #id)();

  /// Why the office refused it. Null while it waits for a connection.
  TextColumn get problem => text().nullable()();
}

/// Choices that stay when the rep signs out, such as the language.
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {name};
}

@DriftDatabase(tables: [Accounts, Products, Customers, Days, Loads, Docs, Outbox, Settings])
class LaffaDatabase extends _$LaffaDatabase {
  LaffaDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Written to the disk before a receipt is shown, even if the battery dies a moment later
      await customStatement('PRAGMA synchronous = FULL');
    },
  );
}
