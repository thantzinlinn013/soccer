import 'booking_status.dart';

const Object _unset = Object();

class Booking {
  const Booking({
    required this.id,
    required this.teamName,
    this.phone,
    required this.date,
    required this.startTime,
    required this.durationMinutes,
    required this.endTime,
    required this.price,
    this.deposit,
    this.depositRefunded,
    required this.status,
    this.completedAt,
    this.cancelledAt,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = 'pending',
    this.lastError,
  });

  final String id;
  final String teamName;
  final String? phone;
  final String date;
  final String startTime;
  final int durationMinutes;
  final String endTime;
  final int price;
  final int? deposit;

  /// `null` = not applicable (no deposit, or not cancelled).
  final bool? depositRefunded;
  final BookingStatus status;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Local-only sync bookkeeping (`pending` / `synced` / `error`).
  final String syncStatus;
  final String? lastError;

  bool get hasDeposit => (deposit ?? 0) > 0;

  bool get isCancelled => status == BookingStatus.cancelled;

  /// Income recognized from this booking:
  /// - `completed` contributes the full field fee;
  /// - `cancelled` contributes a retained deposit (deposit present and not
  ///   refunded);
  /// - `booked` contributes nothing yet.
  int get recognizedIncome {
    switch (status) {
      case BookingStatus.completed:
        return price;
      case BookingStatus.cancelled:
        return hasDeposit && depositRefunded != true ? deposit! : 0;
      case BookingStatus.booked:
        return 0;
    }
  }

  Booking copyWith({
    String? teamName,
    Object? phone = _unset,
    String? date,
    String? startTime,
    int? durationMinutes,
    String? endTime,
    int? price,
    Object? deposit = _unset,
    Object? depositRefunded = _unset,
    BookingStatus? status,
    Object? completedAt = _unset,
    Object? cancelledAt = _unset,
    Object? note = _unset,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    Object? lastError = _unset,
  }) {
    return Booking(
      id: id,
      teamName: teamName ?? this.teamName,
      phone: identical(phone, _unset) ? this.phone : phone as String?,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      endTime: endTime ?? this.endTime,
      price: price ?? this.price,
      deposit: identical(deposit, _unset) ? this.deposit : deposit as int?,
      depositRefunded: identical(depositRefunded, _unset)
          ? this.depositRefunded
          : depositRefunded as bool?,
      status: status ?? this.status,
      completedAt: identical(completedAt, _unset)
          ? this.completedAt
          : completedAt as DateTime?,
      cancelledAt: identical(cancelledAt, _unset)
          ? this.cancelledAt
          : cancelledAt as DateTime?,
      note: identical(note, _unset) ? this.note : note as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      lastError: identical(lastError, _unset)
          ? this.lastError
          : lastError as String?,
    );
  }
}
