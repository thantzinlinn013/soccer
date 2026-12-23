import 'package:drift/drift.dart';

@DataClassName('BookingRow')
class Bookings extends Table {
  TextColumn get id => text()();
  TextColumn get teamName => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get date => text()();
  TextColumn get startTime => text()();
  IntColumn get durationMinutes => integer().withDefault(const Constant(60))();
  TextColumn get endTime => text()();
  IntColumn get price => integer()();
  IntColumn get deposit => integer().nullable()();
  BoolColumn get depositRefunded => boolean().nullable()();
  TextColumn get status => text().withDefault(const Constant('booked'))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get cancelledAt => dateTime().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'bookings';
}

@DataClassName('ExpenseRow')
class Expenses extends Table {
  TextColumn get id => text()();
  TextColumn get date => text()();
  TextColumn get category => text()();
  IntColumn get amount => integer()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'expenses';
}

@DataClassName('ExpenseCategoryRow')
class ExpenseCategories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'expense_categories';
}

@DataClassName('AppSetting')
class Settings extends Table {
  TextColumn get id => text().withDefault(const Constant('app-settings'))();
  TextColumn get pinHash => text().nullable()();
  TextColumn get pinSalt => text().nullable()();
  DateTimeColumn get pinUpdatedAt => dateTime().nullable()();
  TextColumn get recoveryCodeHash => text().nullable()();
  TextColumn get recoveryCodeSalt => text().nullable()();
  DateTimeColumn get recoveryCodeCreatedAt => dateTime().nullable()();
  BoolColumn get biometricEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get failedAttempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get lockUntil => dateTime().nullable()();
  TextColumn get currency => text().withDefault(const Constant('MMK'))();
  IntColumn get slotMinutes => integer().withDefault(const Constant(60))();
  IntColumn get defaultPrice => integer().nullable()();
  TextColumn get language => text().withDefault(const Constant('my'))();
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  TextColumn get ownerPhone => text().nullable()();
  TextColumn get accountPhone => text().nullable()();
  TextColumn get ownerName => text().nullable()();
  TextColumn get fieldName => text().nullable()();
  TextColumn get publicId => text().nullable()();
  TextColumn get subscriptionPlan => text().nullable()();
  IntColumn get subscriptionMonths => integer().nullable()();
  DateTimeColumn get subscriptionExpiresAt => dateTime().nullable()();
  TextColumn get accessMode => text().nullable()();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'settings';
}

@DataClassName('SyncStateRow')
class SyncStates extends Table {
  TextColumn get id => text().withDefault(const Constant('sync-state'))();
  TextColumn get deviceId => text()();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'sync_state';
}

@DataClassName('SyncOutboxEntry')
class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get op => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  @override
  String get tableName => 'sync_outbox';
}
