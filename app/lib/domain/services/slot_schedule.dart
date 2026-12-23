import '../../core/utils/mm_time.dart';
import '../models/booking.dart';
import '../models/booking_status.dart';

/// Whether a cancellation happened before the match's scheduled start time.
///
/// Such a cancellation is only a slot release: it hides the record from the
/// day's cancelled count/list and leaves the slot free to rebook, while the
/// cancelled record itself stays in the database (never deleted). A late
/// cancellation (at/after the start time) remains counted/listed as cancelled.
///
/// `cancelledAt` is a true UTC instant for both local pending and synced rows;
/// compare it as Myanmar wall-clock fields against the scheduled slot.
bool isReleasedCancellation(Booking booking, {DateTime? now}) {
  if (booking.status != BookingStatus.cancelled) return false;
  final start = MmtTime.parseDateTime(booking.date, booking.startTime);
  if (start == null) return false;

  final cancelledAt = booking.cancelledAt;
  if (cancelledAt == null) {
    final current = (now ?? MmtTime.now()).toUtc();
    return current.isBefore(start);
  }

  final cancelled = cancelledAt.toUtc().add(MmtTime.offset);
  return cancelled.isBefore(start);
}

/// True when [now] falls inside the `[startTime, endTime)` interval on [date],
/// using Myanmar wall-clock fields (the same convention as [MmtTime.now]).
bool isOngoingAt(
  String date,
  String startTime,
  String endTime, {
  DateTime? now,
}) {
  final start = MmtTime.parseDateTime(date, startTime);
  final end = MmtTime.parseDateTime(date, endTime);
  if (start == null || end == null) return false;
  final current = (now ?? MmtTime.now()).toUtc();
  return !current.isBefore(start) && current.isBefore(end);
}

/// True when the booking currently occupies the clock time (cancelled records
/// do not count as an active match).
bool isOngoingBooking(Booking booking, {DateTime? now}) {
  if (booking.status == BookingStatus.cancelled) return false;
  return isOngoingAt(
    booking.date,
    booking.startTime,
    booking.endTime,
    now: now,
  );
}

/// Returns the booking shown for a one-hour [slot] in the day view.
///
/// A `cancelled` booking that was cancelled before its match start time frees
/// the slot again, so it is not shown as a cancelled card and the slot can be
/// rebooked. A late cancellation remains visible once its start time passes.
Booking? bookingAtSlot(List<Booking> bookings, String slot, {DateTime? now}) {
  final current = (now ?? MmtTime.now()).toUtc();
  Booking? pastCancelled;

  for (final booking in bookings) {
    if (booking.startTime != slot) continue;
    if (booking.status != BookingStatus.cancelled) return booking;
    if (isReleasedCancellation(booking, now: now)) continue;

    final start = MmtTime.parseDateTime(booking.date, booking.startTime);
    final passed = start == null || !current.isBefore(start);
    if (passed) pastCancelled ??= booking;
  }

  return pastCancelled;
}
