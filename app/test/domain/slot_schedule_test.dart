import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/domain/models/booking.dart';
import 'package:soccer/domain/models/booking_status.dart';
import 'package:soccer/domain/models/day_stats.dart';
import 'package:soccer/domain/services/slot_schedule.dart';

Booking _booking({
  String id = 'b1',
  required String date,
  String startTime = '19:00',
  String endTime = '20:00',
  BookingStatus status = BookingStatus.booked,
  String teamName = 'Team',
  DateTime? cancelledAt,
  String syncStatus = 'pending',
  int? deposit,
  bool? depositRefunded,
}) {
  return Booking(
    id: id,
    teamName: teamName,
    date: date,
    startTime: startTime,
    durationMinutes: 60,
    endTime: endTime,
    price: 30000,
    deposit: deposit,
    depositRefunded: depositRefunded,
    status: status,
    cancelledAt: cancelledAt,
    createdAt: DateTime.utc(2026, 12, 1),
    updatedAt: DateTime.utc(2026, 12, 1),
    syncStatus: syncStatus,
  );
}

void main() {
  final now = DateTime.utc(2026, 12, 22, 10, 0);

  test('a future cancelled booking frees its slot', () {
    final bookings = [
      _booking(date: '2026-12-22', status: BookingStatus.cancelled),
    ];

    expect(bookingAtSlot(bookings, '19:00', now: now), isNull);
  });

  test('a booking cancelled after its start time is still shown', () {
    final bookings = [
      _booking(
        date: '2026-12-22',
        startTime: '09:00',
        status: BookingStatus.cancelled,
      ),
    ];

    final result = bookingAtSlot(bookings, '09:00', now: now);
    expect(result, isNotNull);
    expect(result!.status, BookingStatus.cancelled);
  });

  test('a rebooked future slot shows the new booking', () {
    final bookings = [
      _booking(
        id: 'cancelled',
        date: '2026-12-22',
        status: BookingStatus.cancelled,
      ),
      _booking(id: 'rebooked', date: '2026-12-22', teamName: 'New Team'),
    ];

    final result = bookingAtSlot(bookings, '19:00', now: now);
    expect(result?.id, 'rebooked');
  });

  test('an early cancellation stays hidden from the day slot and count', () {
    final cancelled = _booking(
      date: '2026-12-22',
      status: BookingStatus.cancelled,
      // 10:00 Myanmar = 03:30 UTC.
      cancelledAt: DateTime.utc(2026, 12, 22, 3, 30),
      deposit: 10000,
      depositRefunded: false,
    );
    final later = DateTime.utc(2026, 12, 22, 20, 0);

    expect(isReleasedCancellation(cancelled, now: later), isTrue);
    expect(bookingAtSlot([cancelled], '19:00', now: later), isNull);
    final stats = DayStats.fromBookings([cancelled], now: later);
    expect(stats.cancelledCount, 0);
    // Retained deposit still counts as income.
    expect(stats.income, 10000);
  });

  test(
    'local pending and synced cancellations both compare true UTC to the slot',
    () {
      final early = _booking(
        date: '2026-12-22',
        status: BookingStatus.cancelled,
        // 10:00 Myanmar = 03:30 UTC.
        cancelledAt: DateTime.utc(2026, 12, 22, 3, 30),
        syncStatus: 'synced',
      );
      final late = _booking(
        date: '2026-12-22',
        status: BookingStatus.cancelled,
        // 20:00 Myanmar = 13:30 UTC (after 19:00 start).
        cancelledAt: DateTime.utc(2026, 12, 22, 13, 30),
        syncStatus: 'synced',
      );
      final later = DateTime.utc(2026, 12, 22, 21, 0);

      expect(isReleasedCancellation(early, now: later), isTrue);
      expect(bookingAtSlot([early], '19:00', now: later), isNull);
      expect(isReleasedCancellation(late, now: later), isFalse);
      expect(bookingAtSlot([late], '19:00', now: later), isNotNull);
      expect(DayStats.fromBookings([late], now: later).cancelledCount, 1);

      final pendingLate = _booking(
        id: 'pending-late',
        date: '2026-12-22',
        status: BookingStatus.cancelled,
        // 20:00 Myanmar = 13:30 UTC (after 19:00 start), not yet synced.
        cancelledAt: DateTime.utc(2026, 12, 22, 13, 30),
      );
      expect(isReleasedCancellation(pendingLate, now: later), isFalse);
      expect(bookingAtSlot([pendingLate], '19:00', now: later), isNotNull);
    },
  );

  test('detects whether the current time falls in a slot', () {
    expect(
      isOngoingAt(
        '2026-12-22',
        '07:00',
        '08:00',
        now: DateTime.utc(2026, 12, 22, 7, 30),
      ),
      isTrue,
    );
    expect(
      isOngoingAt(
        '2026-12-22',
        '07:00',
        '08:00',
        now: DateTime.utc(2026, 12, 22, 8, 0),
      ),
      isFalse,
    );
    expect(
      isOngoingAt(
        '2026-12-22',
        '07:00',
        '08:00',
        now: DateTime.utc(2026, 12, 23, 7, 30),
      ),
      isFalse,
    );
  });
}
