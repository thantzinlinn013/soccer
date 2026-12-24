import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/models/online_booking.dart';
import '../../domain/models/online_booking_notice.dart';
import 'app_database.dart';

extension OnlineBookingRowMapper on OnlineBookingRow {
  OnlineBooking toDomain() {
    OnlineBookingPayment? payment;
    final rawPayment = paymentJson;
    if (rawPayment != null && rawPayment.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPayment);
        if (decoded is Map<String, dynamic>) {
          payment = OnlineBookingPayment.fromJson(decoded);
        }
      } on FormatException {
        payment = null;
      }
    }
    return OnlineBooking(
      id: id,
      teamName: teamName,
      phone: phone,
      date: date,
      startTime: startTime,
      endTime: endTime,
      durationMinutes: durationMinutes,
      price: price,
      status: status,
      holdExpiresAt: holdExpiresAt,
      payment: payment,
      reviewNote: reviewNote,
      reviewedAt: reviewedAt,
      bookingId: bookingId,
      cancelledAt: cancelledAt,
      cancelledBy: cancelledBy,
      noRefund: noRefund,
      noRefundNotice: noRefundNotice,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension OnlineBookingNoticeRowMapper on OnlineBookingNoticeRow {
  OnlineBookingNotice toDomain() {
    return OnlineBookingNotice(
      id: id,
      teamName: teamName,
      date: date,
      startTime: startTime,
      endTime: endTime,
      deleteReason: deleteReason,
      deletedAt: deletedAt,
      dismissedAt: dismissedAt,
    );
  }
}

extension OnlineBookingDomainMapper on OnlineBooking {
  OnlineBookingsCompanion toCompanion() {
    return OnlineBookingsCompanion(
      id: Value(id),
      teamName: Value(teamName),
      phone: Value(phone),
      date: Value(date),
      startTime: Value(startTime),
      durationMinutes: Value(durationMinutes),
      endTime: Value(endTime),
      price: Value(price),
      status: Value(status),
      holdExpiresAt: Value(holdExpiresAt),
      paymentJson: Value(
        payment == null
            ? null
            : jsonEncode({
                'senderName': payment!.senderName,
                'senderPhone': payment!.senderPhone,
                'transactionRef': payment!.transactionRef,
                'slipImage': payment!.slipImage,
                'submittedAt': payment!.submittedAt.toUtc().toIso8601String(),
              }),
      ),
      reviewNote: Value(reviewNote),
      reviewedAt: Value(reviewedAt),
      bookingId: Value(bookingId),
      cancelledAt: Value(cancelledAt),
      cancelledBy: Value(cancelledBy),
      noRefund: Value(noRefund),
      noRefundNotice: Value(noRefundNotice),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }
}
