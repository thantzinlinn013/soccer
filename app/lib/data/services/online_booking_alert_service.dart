import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart' show Locale;

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/notifications/local_notification_service.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/online_booking.dart';
import '../local/app_database.dart';

/// Stores a dismissible in-app notice for a system auto-deleted request,
/// keeping an existing dismissed state if the same notice is pulled again.
Future<void> recordAutoDeletedNotice(
  AppDatabase db,
  OnlineBooking booking,
) async {
  if (!booking.isDeleted || booking.deletedBy != 'system') return;
  final existing = await (db.select(db.onlineBookingNotices)
        ..where((table) => table.id.equals(booking.id)))
      .getSingleOrNull();
  if (existing != null) return;

  await db
      .into(db.onlineBookingNotices)
      .insert(
        OnlineBookingNoticesCompanion.insert(
          id: booking.id,
          teamName: booking.teamName,
          date: booking.date,
          startTime: booking.startTime,
          endTime: booking.endTime,
          deleteReason: Value(booking.deleteReason),
          deletedAt: booking.deletedAt!.toUtc(),
        ),
        mode: InsertMode.insertOrIgnore,
      );
}

/// Persists auto-delete notices and triggers one phone notification per
/// online booking request that enters `pending_review`.
class OnlineBookingAlertService {
  OnlineBookingAlertService(
    this._db,
    this._notifications, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final LocalNotificationService _notifications;
  final DateTime Function() _clock;

  Future<void> notifyPendingReview(Iterable<OnlineBooking> bookings) async {
    for (final booking in bookings) {
      if (!booking.isPendingReview || booking.isDeleted) continue;

      final existing = await (_db.select(_db.onlineBookingAlerts)
            ..where((table) => table.bookingId.equals(booking.id)))
          .getSingleOrNull();
      if (existing != null) continue;

      try {
        final language = await _language();
        final l10n = lookupAppLocalizations(Locale(language));
        final title = l10n.onlineBookingPendingAlertTitle;
        String dayLabel;
        try {
          dayLabel = formatDayLabel(booking.date, locale: language);
        } catch (_) {
          // Locale date symbols may not be loaded yet during early startup.
          dayLabel = formatDayLabel(booking.date);
        }
        final body = l10n.onlineBookingPendingAlertBody(
          booking.teamName,
          dayLabel,
          formatTimeRange(booking.startTime, booking.endTime),
        );
        await _notifications.showOnlineBookingPending(
          id: booking.id.hashCode & 0x7fffffff,
          title: title,
          body: body,
          payload: booking.id,
        );
        // Persist the dedupe marker only after the phone notification
        // succeeds, so a transient failure can retry on the next refresh.
        await _db
            .into(_db.onlineBookingAlerts)
            .insertOnConflictUpdate(
              OnlineBookingAlertsCompanion.insert(
                bookingId: booking.id,
                notifiedAt: _clock().toUtc(),
              ),
            );
      } catch (_) {
        // Notification failures must never break sync or list refresh.
      }
    }
  }

  /// Stores a dismissible in-app notice for a system auto-deleted request.
  Future<void> recordAutoDeleted(OnlineBooking booking) {
    return recordAutoDeletedNotice(_db, booking);
  }

  Future<String> _language() async {
    final row = await (_db.select(_db.settings)
          ..where((table) => table.id.equals('app-settings')))
        .getSingleOrNull();
    return row?.language == 'en' ? 'en' : 'my';
  }
}
