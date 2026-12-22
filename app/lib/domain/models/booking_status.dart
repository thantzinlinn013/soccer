enum BookingStatus {
  booked('booked'),
  completed('completed'),
  cancelled('cancelled');

  const BookingStatus(this.value);

  final String value;

  static BookingStatus fromValue(String value) {
    for (final status in BookingStatus.values) {
      if (status.value == value) return status;
    }
    return BookingStatus.booked;
  }

  /// Whether the full field fee of this status counts as income. A cancelled
  /// booking can still contribute a retained deposit, which is handled by
  /// `Booking.recognizedIncome`.
  bool get countsAsIncome => this == BookingStatus.completed;

  /// Only `booked` and `completed` occupy a slot.
  bool get blocksSlot => this != BookingStatus.cancelled;
}
