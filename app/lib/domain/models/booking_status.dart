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

  bool get countsAsIncome => this == BookingStatus.completed;

  /// Only `booked` and `completed` occupy a slot.
  bool get blocksSlot => this != BookingStatus.cancelled;
}
