/// Owner-facing online booking request / MMQR prepayment.
class OnlineBookingPayment {
  const OnlineBookingPayment({
    required this.senderName,
    required this.senderPhone,
    required this.transactionRef,
    this.slipImage,
    required this.submittedAt,
  });

  factory OnlineBookingPayment.fromJson(Map<String, dynamic> json) {
    return OnlineBookingPayment(
      senderName: json['senderName'] as String? ?? '',
      senderPhone: json['senderPhone'] as String? ?? '',
      transactionRef: json['transactionRef'] as String? ?? '',
      slipImage: json['slipImage'] as String?,
      submittedAt:
          DateTime.tryParse(json['submittedAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
    );
  }

  final String senderName;
  final String senderPhone;
  final String transactionRef;

  /// Compressed data URL or https URL; `null` when no slip was attached.
  final String? slipImage;
  final DateTime submittedAt;
}

class OnlineBooking {
  const OnlineBooking({
    required this.id,
    required this.teamName,
    required this.phone,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
    required this.price,
    required this.status,
    required this.holdExpiresAt,
    this.payment,
    this.reviewNote,
    this.reviewedAt,
    this.bookingId,
    this.cancelledAt,
    this.cancelledBy,
    required this.noRefund,
    this.noRefundNotice,
    this.deletedAt,
    this.deletedBy,
    this.deleteReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OnlineBooking.fromJson(Map<String, dynamic> json) {
    final paymentJson = json['payment'];
    return OnlineBooking(
      id: json['id'] as String? ?? '',
      teamName: json['teamName'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      date: json['date'] as String? ?? '',
      startTime: json['startTime'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 60,
      price: (json['price'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'awaiting_payment',
      holdExpiresAt:
          DateTime.tryParse(json['holdExpiresAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
      payment: paymentJson is Map<String, dynamic>
          ? OnlineBookingPayment.fromJson(paymentJson)
          : null,
      reviewNote: json['reviewNote'] as String?,
      reviewedAt: DateTime.tryParse(json['reviewedAt'] as String? ?? '')
          ?.toUtc(),
      bookingId: json['bookingId'] as String?,
      cancelledAt: DateTime.tryParse(json['cancelledAt'] as String? ?? '')
          ?.toUtc(),
      cancelledBy: json['cancelledBy'] as String?,
      noRefund: json['noRefund'] as bool? ?? false,
      noRefundNotice: json['noRefundNotice'] as String?,
      deletedAt: DateTime.tryParse(json['deletedAt'] as String? ?? '')
          ?.toUtc(),
      deletedBy: json['deletedBy'] as String?,
      deleteReason: json['deleteReason'] as String?,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
    );
  }

  final String id;
  final String teamName;
  final String phone;
  final String date;
  final String startTime;
  final String endTime;
  final int durationMinutes;
  final int price;

  /// `awaiting_payment` | `pending_review` | `confirmed` | `rejected` |
  /// `cancelled` | `expired`.
  final String status;
  final DateTime holdExpiresAt;
  final OnlineBookingPayment? payment;
  final String? reviewNote;
  final DateTime? reviewedAt;
  final String? bookingId;
  final DateTime? cancelledAt;
  final String? cancelledBy;
  final bool noRefund;
  final String? noRefundNotice;

  /// Soft-delete/archive metadata (hidden only from the owner requests list).
  final DateTime? deletedAt;
  final String? deletedBy;
  final String? deleteReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isAwaitingPayment => status == 'awaiting_payment';

  bool get isPendingReview => status == 'pending_review';

  bool get isConfirmed => status == 'confirmed';

  /// Active holds still block the slot and can be rejected by the owner.
  bool get isActive => isAwaitingPayment || isPendingReview;

  bool get canApprove => isPendingReview;

  bool get canReject => isActive;

  bool get isTerminal =>
      status == 'confirmed' ||
      status == 'rejected' ||
      status == 'cancelled' ||
      status == 'expired';

  bool get isDeleted => deletedAt != null;

  /// Delete button is shown only for finished requests; active holds
  /// (`awaiting_payment`, `pending_review`) can never be manually deleted.
  bool get canDelete => isTerminal && !isDeleted;
}
