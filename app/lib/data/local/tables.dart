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
  /// `manual` | `online` (server-owned for online bookings).
  TextColumn get source => text().withDefault(const Constant('manual'))();
  /// `unpaid` | `paid`.
  TextColumn get paymentStatus => text().withDefault(const Constant('unpaid'))();
  IntColumn get paidAmount => integer().withDefault(const Constant(0))();
  /// `owner` | `client` for cancelled bookings.
  TextColumn get cancelledBy => text().nullable()();
  TextColumn get onlineBookingId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'bookings';
}

@DataClassName('OnlineBookingRow')
class OnlineBookings extends Table {
  TextColumn get id => text()();
  TextColumn get teamName => text()();
  TextColumn get phone => text()();
  TextColumn get date => text()();
  TextColumn get startTime => text()();
  IntColumn get durationMinutes => integer().withDefault(const Constant(60))();
  TextColumn get endTime => text()();
  IntColumn get price => integer()();
  TextColumn get status => text().withDefault(const Constant('awaiting_payment'))();
  DateTimeColumn get holdExpiresAt => dateTime()();
  TextColumn get paymentJson => text().nullable()();
  TextColumn get reviewNote => text().nullable()();
  DateTimeColumn get reviewedAt => dateTime().nullable()();
  TextColumn get bookingId => text().nullable()();
  DateTimeColumn get cancelledAt => dateTime().nullable()();
  TextColumn get cancelledBy => text().nullable()();
  BoolColumn get noRefund => boolean().withDefault(const Constant(false))();
  TextColumn get noRefundNotice => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'online_bookings';
}

@DataClassName('OnlineBookingNoticeRow')
class OnlineBookingNotices extends Table {
  /// Online booking id; one notice per auto-deleted request.
  TextColumn get id => text()();
  TextColumn get teamName => text()();
  TextColumn get date => text()();
  TextColumn get startTime => text()();
  TextColumn get endTime => text()();
  TextColumn get deleteReason => text().nullable()();
  DateTimeColumn get deletedAt => dateTime()();
  DateTimeColumn get dismissedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'online_booking_notices';
}

@DataClassName('OnlineBookingAlertRow')
class OnlineBookingAlerts extends Table {
  /// Local dedupe log for phone notifications of pending review requests.
  TextColumn get bookingId => text()();
  DateTimeColumn get notifiedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {bookingId};

  @override
  String get tableName => 'online_booking_alerts';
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
  BoolColumn get onlineBookingEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get onlineBookingPrice => integer().nullable()();
  TextColumn get paymentAccountName => text().nullable()();
  TextColumn get paymentAccountPhone => text().nullable()();
  TextColumn get paymentQrImage => text().nullable()();
  TextColumn get paymentInstructions => text().nullable()();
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
