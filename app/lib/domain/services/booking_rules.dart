import '../models/booking_status.dart';

class BookingRules {
  const BookingRules._();

  /// Two `HH:mm` ranges overlap when each starts before the other ends.
  /// Zero-padded 24-hour strings compare correctly as text.
  static bool overlaps({
    required String startA,
    required String endA,
    required String startB,
    required String endB,
  }) {
    return startA.compareTo(endB) < 0 && endA.compareTo(startB) > 0;
  }

  static bool blocksSlot(BookingStatus status) => status.blocksSlot;
}
