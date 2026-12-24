import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Bookings,
    OnlineBookings,
    OnlineBookingNotices,
    OnlineBookingAlerts,
    Expenses,
    ExpenseCategories,
    Settings,
    SyncStates,
    SyncOutbox,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'soccer'));

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();

      // Slot မထပ်ရန် — cancelled က slot မကိုင်ဘူး။
      await customStatement(
        "CREATE UNIQUE INDEX IF NOT EXISTS bookings_active_slot_idx "
        "ON bookings (date, start_time) "
        "WHERE status IN ('booked', 'completed')",
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS bookings_date_idx ON bookings (date)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS expenses_date_idx '
        'ON expenses (date) WHERE deleted_at IS NULL',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS expense_categories_active_idx '
        'ON expense_categories (name) WHERE deleted_at IS NULL',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS sync_outbox_entity_idx '
        'ON sync_outbox (entity, entity_id)',
      );
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        // Phase 4: persisted PIN lockout state.
        await migrator.addColumn(settings, settings.failedAttempts);
        await migrator.addColumn(settings, settings.lockUntil);
      }
      if (from < 3) {
        // Phase 6: stable device id + last sync cursor.
        await migrator.createTable(syncStates);
      }
      if (from < 4) {
        // Phase 9: owner phone shown on the public schedule page.
        await migrator.addColumn(settings, settings.ownerPhone);
      }
      if (from < 5) {
        // Phase 10: linked owner account + subscription state.
        await migrator.addColumn(settings, settings.accountPhone);
        await migrator.addColumn(settings, settings.ownerName);
        await migrator.addColumn(settings, settings.fieldName);
        await migrator.addColumn(settings, settings.publicId);
        await migrator.addColumn(settings, settings.subscriptionPlan);
        await migrator.addColumn(settings, settings.subscriptionExpiresAt);
        await migrator.addColumn(settings, settings.accessMode);
        // PIN/recovery hashes are device-local now; drop old credential outbox
        // rows queued by previous versions.
        await customStatement(
          "DELETE FROM sync_outbox WHERE entity = 'credentials'",
        );
      }
      if (from < 6) {
        // App theme + custom expense categories + plan duration.
        await migrator.addColumn(settings, settings.themeMode);
        await migrator.addColumn(settings, settings.subscriptionMonths);
        await migrator.createTable(expenseCategories);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS expense_categories_active_idx '
          'ON expense_categories (name) WHERE deleted_at IS NULL',
        );
      }
      if (from < 7) {
        // Online booking / MMQR settings + booking payment metadata pulled
        // from the server for approved online bookings.
        await migrator.addColumn(settings, settings.onlineBookingEnabled);
        await migrator.addColumn(settings, settings.onlineBookingPrice);
        await migrator.addColumn(settings, settings.paymentAccountName);
        await migrator.addColumn(settings, settings.paymentAccountPhone);
        await migrator.addColumn(settings, settings.paymentQrImage);
        await migrator.addColumn(settings, settings.paymentInstructions);
        await migrator.addColumn(bookings, bookings.source);
        await migrator.addColumn(bookings, bookings.paymentStatus);
        await migrator.addColumn(bookings, bookings.paidAmount);
        await migrator.addColumn(bookings, bookings.cancelledBy);
        await migrator.addColumn(bookings, bookings.onlineBookingId);
      }
      if (from < 8) {
        // Offline cache of online booking requests/MMQR payments pulled
        // from the server for the owner review screen and notifications.
        await migrator.createTable(onlineBookings);
      }
      if (from < 9) {
        // Auto-delete in-app notices + phone-notification dedupe log.
        await migrator.createTable(onlineBookingNotices);
        await migrator.createTable(onlineBookingAlerts);
      }
    },
  );
}
