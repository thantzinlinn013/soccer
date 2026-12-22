import '../../core/utils/mm_time.dart';
import '../models/booking.dart';
import '../models/booking_status.dart';

/// Returns the booking shown for a one-hour [slot] in the day view.
///
/// A `cancelled` booking whose start time is still in the future frees the
/// slot again, so the day view shows it as free and it can be rebooked. Once
/// the start time has passed, the cancelled record is shown as cancelled.
Booking? bookingAtSlot(
  List<Booking> bookings,
  String slot, {
  DateTime? now,
}) {
  final current = (now ?? MmtTime.now()).toUtc();
  Booking? pastCancelled;

  for (final booking in bookings) {
    if (booking.startTime != slot) continue;
    if (booking.status != BookingStatus.cancelled) return booking;

    final start = MmtTime.parseDateTime(booking.date, booking.startTime);
    final passed = start == null || !current.isBefore(start);
    if (passed) pastCancelled ??= booking;
  }

  return pastCancelled;
}
