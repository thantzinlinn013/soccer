import 'package:drift/drift.dart';

import '../../domain/models/online_booking.dart';
import '../local/app_database.dart';
import '../local/online_booking_mapper.dart';
import '../remote/api_client.dart';

/// Owner-side online booking review/payment operations with a local cache.
///
/// The list is cached in `online_bookings` (updated by sync pull and by
/// [refresh]) so the review screen and notification badge keep working
/// offline; approve/reject always talk to the server.
class OnlineBookingRepository {
  OnlineBookingRepository(this._db, this._api);

  final AppDatabase _db;
  final SyncApi _api;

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

  /// Downloads the owner's latest requests/payments and replaces the cache.
  Future<void> refresh() async {
    final items = await _api.fetchOnlineBookings(limit: 200);
    await _db.transaction(() async {
      await _db.delete(_db.onlineBookings).go();
      for (final item in items) {
        await _db
            .into(_db.onlineBookings)
            .insertOnConflictUpdate(item.toCompanion());
      }
    });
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
