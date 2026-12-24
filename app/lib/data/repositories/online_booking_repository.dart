import 'package:drift/drift.dart';

import '../../domain/models/online_booking.dart';
import '../../domain/models/online_booking_notice.dart';
import '../local/app_database.dart';
import '../local/online_booking_mapper.dart';
import '../remote/api_client.dart';
import '../services/online_booking_alert_service.dart';

/// Owner-side online booking review/payment operations with a local cache.
///
/// The list is cached in `online_bookings` (updated by sync pull and by
/// [refresh]) so the review screen and notification badge keep working
/// offline; approve/reject/delete always talk to the server.
class OnlineBookingRepository {
  OnlineBookingRepository(
    this._db,
    this._api, {
    this.alerts,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final SyncApi _api;
  final OnlineBookingAlertService? alerts;
  final DateTime Function() _clock;

  Stream<List<OnlineBooking>> watchAll() {
    final query = _db.select(_db.onlineBookings)
      ..orderBy([
        (table) => OrderingTerm.desc(table.createdAt),
        (table) => OrderingTerm.desc(table.id),
      ]);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(growable: false),
    );
  }

  Future<List<OnlineBooking>> cached() async {
    final query = _db.select(_db.onlineBookings)
      ..orderBy([
        (table) => OrderingTerm.desc(table.createdAt),
        (table) => OrderingTerm.desc(table.id),
      ]);
    final rows = await query.get();
    return rows.map((row) => row.toDomain()).toList(growable: false);
  }

  /// Auto-delete notices, newest first; dismissed notices stay hidden.
  Stream<List<OnlineBookingNotice>> watchNotices() {
    final query = _db.select(_db.onlineBookingNotices)
      ..where((table) => table.dismissedAt.isNull())
      ..orderBy([
        (table) => OrderingTerm.desc(table.deletedAt),
        (table) => OrderingTerm.desc(table.id),
      ]);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(growable: false),
    );
  }

  Future<List<OnlineBookingNotice>> cachedNotices() async {
    final query = _db.select(_db.onlineBookingNotices)
      ..where((table) => table.dismissedAt.isNull())
      ..orderBy([
        (table) => OrderingTerm.desc(table.deletedAt),
        (table) => OrderingTerm.desc(table.id),
      ]);
    final rows = await query.get();
    return rows.map((row) => row.toDomain()).toList(growable: false);
  }

  /// Downloads the owner's latest requests/payments and replaces the cache.
  Future<void> refresh() async {
    final items = await _api.fetchOnlineBookings(limit: 200);
    final notices = await _api.fetchOnlineBookingNotices();
    await _db.transaction(() async {
      await _db.delete(_db.onlineBookings).go();
      for (final item in items) {
        await _db
            .into(_db.onlineBookings)
            .insertOnConflictUpdate(item.toCompanion());
      }
    });
    for (final notice in notices) {
      await recordAutoDeletedNotice(_db, notice);
    }
    await alerts?.notifyPendingReview(items);
  }

  Future<OnlineBooking> approve(String id, {String? reviewNote}) async {
    final updated = await _api.approveOnlineBooking(
      id,
      reviewNote: _nullIfBlank(reviewNote),
    );
    await upsert(updated);
    return updated;
  }

  Future<OnlineBooking> reject(String id, {String? reviewNote}) async {
    final updated = await _api.rejectOnlineBooking(
      id,
      reviewNote: _nullIfBlank(reviewNote),
    );
    await upsert(updated);
    return updated;
  }

  /// Deletes a finished request from the online booking list only. The
  /// server keeps the record (soft delete) and never touches the linked
  /// Booking ledger/report.
  Future<void> delete(String id) async {
    await _api.deleteOnlineBooking(id);
    await (_db.delete(_db.onlineBookings)
          ..where((table) => table.id.equals(id)))
        .go();
  }

  Future<void> dismissNotice(String id) async {
    await (_db.update(_db.onlineBookingNotices)
          ..where((table) => table.id.equals(id)))
        .write(
          OnlineBookingNoticesCompanion(
            dismissedAt: Value(_clock().toUtc()),
          ),
        );
  }

  Future<void> dismissAllNotices() async {
    await (_db.update(_db.onlineBookingNotices)
          ..where((table) => table.dismissedAt.isNull()))
        .write(
          OnlineBookingNoticesCompanion(
            dismissedAt: Value(_clock().toUtc()),
          ),
        );
  }

  /// Stores one server copy locally (used after approve/reject).
  Future<void> upsert(OnlineBooking booking) async {
    await _db
        .into(_db.onlineBookings)
        .insertOnConflictUpdate(booking.toCompanion());
  }

  String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
