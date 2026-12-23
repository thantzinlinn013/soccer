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
    this.source = 'manual',
    this.paymentStatus = 'unpaid',
    this.paidAmount = 0,
    this.cancelledBy,
    this.onlineBookingId,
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

  /// `manual` (entered in the app) or `online` (approved online booking).
  final String source;

  /// `unpaid` (manual bookings) or `paid` (online prepayment).
  final String paymentStatus;

  /// Amount prepaid online (MMK). Zero for manual bookings.
  final int paidAmount;

  /// `owner` or `client` for cancelled online bookings.
  final String? cancelledBy;

  /// Linked online booking request (server-owned).
  final String? onlineBookingId;

  final DateTime createdAt;
  final DateTime updatedAt;

  /// Local-only sync bookkeeping (`pending` / `synced` / `error`).
  final String syncStatus;
  final String? lastError;

  bool get hasDeposit => (deposit ?? 0) > 0;

  bool get isCancelled => status == BookingStatus.cancelled;

  bool get isOnline => source == 'online';

  bool get isPaidOnline => paymentStatus == 'paid' && paidAmount > 0;

  /// True when cancelling this booking forfeits an online prepayment.
  bool get hasNoRefund => isCancelled && isPaidOnline;

  /// Income recognized from this booking:
  /// - `completed` contributes the full field fee;
  /// - `cancelled` contributes a retained online prepayment first, otherwise
  ///   a retained deposit (deposit present and not refunded);
  /// - `booked` contributes nothing yet.
  int get recognizedIncome {
    switch (status) {
      case BookingStatus.completed:
        return price;
      case BookingStatus.cancelled:
        if (isPaidOnline) return paidAmount;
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
    String? source,
    String? paymentStatus,
    int? paidAmount,
    Object? cancelledBy = _unset,
    Object? onlineBookingId = _unset,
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
      source: source ?? this.source,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paidAmount: paidAmount ?? this.paidAmount,
      cancelledBy: identical(cancelledBy, _unset)
          ? this.cancelledBy
          : cancelledBy as String?,
      onlineBookingId: identical(onlineBookingId, _unset)
          ? this.onlineBookingId
          : onlineBookingId as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      lastError: identical(lastError, _unset)
          ? this.lastError
          : lastError as String?,
    );
  }
}
