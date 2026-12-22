import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/domain/models/booking.dart';
import 'package:soccer/domain/models/booking_status.dart';
import 'package:soccer/domain/services/slot_schedule.dart';

Booking _booking({
  String id = 'b1',
  required String date,
  String startTime = '19:00',
  BookingStatus status = BookingStatus.booked,
  String teamName = 'Team',
}) {
  return Booking(
    id: id,
    teamName: teamName,
    date: date,
    startTime: startTime,
    durationMinutes: 60,
    endTime: '20:00',
    price: 30000,
    status: status,
    createdAt: DateTime.utc(2026, 12, 1),
    updatedAt: DateTime.utc(2026, 12, 1),
  );
}

void main() {
  final now = DateTime.utc(2026, 12, 22, 10, 0);

  test('a future cancelled booking frees its slot', () {
    final bookings = [
      _booking(
        date: '2026-12-22',
        status: BookingStatus.cancelled,
      ),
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
      _booking(
        id: 'rebooked',
        date: '2026-12-22',
        teamName: 'New Team',
      ),
    ];

    final result = bookingAtSlot(bookings, '19:00', now: now);
    expect(result?.id, 'rebooked');
  });
}
