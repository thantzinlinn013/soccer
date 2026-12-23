import 'booking.dart';
import 'booking_status.dart';
import '../services/slot_schedule.dart';

class DayStats {
  const DayStats({
    required this.completedCount,
    required this.bookedCount,
    required this.cancelledCount,
    required this.income,
  });

  factory DayStats.fromBookings(Iterable<Booking> bookings, {DateTime? now}) {
    var completed = 0;
    var booked = 0;
    var cancelled = 0;
    var income = 0;

    for (final booking in bookings) {
      income += booking.recognizedIncome;
      switch (booking.status) {
        case BookingStatus.completed:
          completed++;
        case BookingStatus.booked:
          booked++;
        case BookingStatus.cancelled:
          // Early cancellations only release a slot; they stay out of the
          // daily cancelled count/list (the record is still kept).
          if (!isReleasedCancellation(booking, now: now)) cancelled++;
      }
    }

    return DayStats(
      completedCount: completed,
      bookedCount: booked,
      cancelledCount: cancelled,
      income: income,
    );
  }

  final int completedCount;
  final int bookedCount;
  final int cancelledCount;
  final int income;

  int get totalCount => completedCount + bookedCount + cancelledCount;
}
