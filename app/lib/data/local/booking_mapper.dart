import 'package:drift/drift.dart';

import '../../domain/models/booking.dart';
import '../../domain/models/booking_status.dart';
import 'app_database.dart';

extension BookingRowMapper on BookingRow {
  Booking toDomain() {
    return Booking(
      id: id,
      teamName: teamName,
      phone: phone,
      date: date,
      startTime: startTime,
      durationMinutes: durationMinutes,
      endTime: endTime,
      price: price,
      deposit: deposit,
      depositRefunded: depositRefunded,
      status: BookingStatus.fromValue(status),
      completedAt: completedAt,
      cancelledAt: cancelledAt,
      note: note,
      source: source,
      paymentStatus: paymentStatus,
      paidAmount: paidAmount,
      cancelledBy: cancelledBy,
      onlineBookingId: onlineBookingId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      syncStatus: syncStatus,
      lastError: lastError,
    );
  }
}

extension BookingDomainMapper on Booking {
  BookingsCompanion toCompanion() {
    return BookingsCompanion(
      id: Value(id),
      teamName: Value(teamName),
      phone: Value(phone),
      date: Value(date),
      startTime: Value(startTime),
      durationMinutes: Value(durationMinutes),
      endTime: Value(endTime),
      price: Value(price),
      deposit: Value(deposit),
      depositRefunded: Value(depositRefunded),
      status: Value(status.value),
      completedAt: Value(completedAt),
      cancelledAt: Value(cancelledAt),
      note: Value(note),
      source: Value(source),
      paymentStatus: Value(paymentStatus),
      paidAmount: Value(paidAmount),
      cancelledBy: Value(cancelledBy),
      onlineBookingId: Value(onlineBookingId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
      lastError: Value(lastError),
    );
  }

  /// Payload stored in the sync outbox. Mirrors the API shape (`_id`).
  Map<String, dynamic> toSyncJson() {
    return {
      '_id': id,
      'teamName': teamName,
      'phone': phone,
      'date': date,
      'startTime': startTime,
      'durationMinutes': durationMinutes,
      'endTime': endTime,
      'price': price,
      'deposit': deposit,
      'depositRefunded': depositRefunded,
      'status': status.value,
      'completedAt': completedAt?.toUtc().toIso8601String(),
      'cancelledAt': cancelledAt?.toUtc().toIso8601String(),
      'note': note,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }
}
