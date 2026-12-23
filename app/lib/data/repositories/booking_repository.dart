import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/mm_time.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/booking_input.dart';
import '../../domain/models/booking_status.dart';
import '../../domain/validators/booking_validator.dart';
import '../../domain/validators/validation_error.dart';
import '../local/app_database.dart';
import '../local/booking_mapper.dart';

class BookingValidationException implements Exception {
  BookingValidationException(this.errors);

  final Map<String, String> errors;

  @override
  String toString() => errors.values.join(', ');
}

class SlotOverlapException implements Exception {
  SlotOverlapException(this.existing);

  final Booking existing;

  @override
  String toString() => 'Slot taken by ${existing.teamName}';
}

class BookingNotFoundException implements Exception {
  BookingNotFoundException(this.id);

  final String id;

  @override
  String toString() => 'Booking not found: $id';
}

class BookingStateException implements Exception {
  BookingStateException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Local-first booking store.
///
/// Every write happens in one SQLite transaction together with a
/// `sync_outbox` row, so Phase 6 can replay changes without losing any.
class BookingRepository {
  BookingRepository(this._db, {Uuid? uuid, DateTime Function()? clock})
    : _uuid = uuid ?? const Uuid(),
      _clock = clock ?? MmtTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _clock;

  Stream<List<Booking>> watchByDate(String date) {
    final query = _db.select(_db.bookings)
      ..where((table) => table.date.equals(date))
      ..orderBy([(table) => OrderingTerm.asc(table.startTime)]);

    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  Future<List<Booking>> getByDate(String date) async {
    final query = _db.select(_db.bookings)
      ..where((table) => table.date.equals(date))
      ..orderBy([(table) => OrderingTerm.asc(table.startTime)]);

    final rows = await query.get();
    return rows.map((row) => row.toDomain()).toList();
  }

  Stream<Booking?> watchById(String id) {
    final query = _db.select(_db.bookings)
      ..where((table) => table.id.equals(id));

    return query.watchSingleOrNull().map((row) => row?.toDomain());
  }

  Future<Booking?> getById(String id) async {
    final query = _db.select(_db.bookings)
      ..where((table) => table.id.equals(id));

    final row = await query.getSingleOrNull();
    return row?.toDomain();
  }

  Future<Booking> createBooking(BookingInput input) async {
    _validate(input);

    final now = _clock().toUtc();
    final booking = Booking(
      id: _uuid.v4(),
      teamName: input.teamName.trim(),
      phone: _nullIfBlank(input.phone),
      date: input.date,
      startTime: input.startTime,
      durationMinutes: input.durationMinutes,
      endTime: input.endTime,
      price: input.price,
      deposit: input.deposit,
      status: BookingStatus.booked,
      note: _nullIfBlank(input.note),
      createdAt: now,
      updatedAt: now,
      syncStatus: 'pending',
    );

    await _db.transaction(() async {
      await _assertSlotFree(
        date: booking.date,
        startTime: booking.startTime,
        endTime: booking.endTime,
      );
      await _db.into(_db.bookings).insert(booking.toCompanion());
      await _enqueue('create', booking, now);
    });

    return booking;
  }

  /// Records a match for a slot whose start time has already passed.
  /// Only `completed` or `cancelled` are allowed; a retained deposit on a
  /// cancelled match is decided with [refundDeposit].
  Future<Booking> createPastBooking(
    BookingInput input, {
    required BookingStatus status,
    bool refundDeposit = false,
  }) async {
    if (status != BookingStatus.completed &&
        status != BookingStatus.cancelled) {
      throw ArgumentError.value(
        status,
        'status',
        'Past bookings can only be completed or cancelled',
      );
    }
    _validate(input);

    final now = _clock().toUtc();
    final hasDeposit = (input.deposit ?? 0) > 0;
    final booking = Booking(
      id: _uuid.v4(),
      teamName: input.teamName.trim(),
      phone: _nullIfBlank(input.phone),
      date: input.date,
      startTime: input.startTime,
      durationMinutes: input.durationMinutes,
      endTime: input.endTime,
      price: input.price,
      deposit: input.deposit,
      depositRefunded: status == BookingStatus.cancelled && hasDeposit
          ? refundDeposit
          : null,
      status: status,
      completedAt: status == BookingStatus.completed ? now : null,
      // cancelledAt is a true UTC instant on the server as well, so store it
      // in UTC (the repository clock carries Myanmar wall-clock fields).
      cancelledAt: status == BookingStatus.cancelled
          ? now.subtract(MmtTime.offset)
          : null,
      cancelledBy: status == BookingStatus.cancelled ? 'owner' : null,
      note: _nullIfBlank(input.note),
      createdAt: now,
      updatedAt: now,
      syncStatus: 'pending',
    );

    await _db.transaction(() async {
      await _assertSlotFree(
        date: booking.date,
        startTime: booking.startTime,
        endTime: booking.endTime,
      );
      await _db.into(_db.bookings).insert(booking.toCompanion());
      await _enqueue('create', booking, now);
    });

    return booking;
  }

  Future<Booking> updateBooking({
    required Booking current,
    required BookingInput input,
  }) async {
    _validate(input);

    final now = _clock().toUtc();
    final updated = current.copyWith(
      teamName: input.teamName.trim(),
      phone: _nullIfBlank(input.phone),
      date: input.date,
      startTime: input.startTime,
      durationMinutes: input.durationMinutes,
      endTime: input.endTime,
      price: input.price,
      deposit: input.deposit,
      note: _nullIfBlank(input.note),
      updatedAt: now,
      syncStatus: 'pending',
      lastError: null,
    );

    await _db.transaction(() async {
      await _assertSlotFree(
        date: updated.date,
        startTime: updated.startTime,
        endTime: updated.endTime,
        excludeId: updated.id,
      );
      await _write(updated);
      await _enqueue('update', updated, now);
    });

    return updated;
  }

  Future<Booking> markCompleted(String id) async {
    final current = await _require(id);

    if (current.status == BookingStatus.completed) return current;
    if (current.status == BookingStatus.cancelled) {
      throw BookingStateException(ValidationError.cancelledCannotComplete);
    }

    final now = _clock().toUtc();
    final updated = current.copyWith(
      status: BookingStatus.completed,
      completedAt: now,
      cancelledAt: null,
      depositRefunded: null,
      updatedAt: now,
      syncStatus: 'pending',
      lastError: null,
    );

    await _db.transaction(() async {
      await _write(updated);
      await _enqueue('update', updated, now);
    });

    return updated;
  }

  Future<Booking> cancelBooking(String id, {bool refundDeposit = false}) async {
    final current = await _require(id);
    if (current.status == BookingStatus.cancelled) return current;

    final now = _clock().toUtc();
    final updated = current.copyWith(
      status: BookingStatus.cancelled,
      completedAt: null,
      // True UTC instant (see createPastBooking) so app and server classify
      // early vs late cancellations the same way.
      cancelledAt: now.subtract(MmtTime.offset),
      cancelledBy: current.cancelledBy ?? 'owner',
      depositRefunded: current.hasDeposit ? refundDeposit : null,
      updatedAt: now,
      syncStatus: 'pending',
      lastError: null,
    );

    await _db.transaction(() async {
      await _write(updated);
      await _enqueue('update', updated, now);
    });

    return updated;
  }

  /// Marks every `booked` match whose end time has passed as `completed`.
  ///
  /// Safe to call on every screen open; it only touches due bookings.
  Future<int> autoCompletePast({DateTime? nowMmt}) async {
    final now = nowMmt ?? _clock();

    final query = _db.select(_db.bookings)
      ..where((table) => table.status.equals(BookingStatus.booked.value));

    final rows = await query.get();
    final due = <Booking>[];

    for (final row in rows) {
      final end = MmtTime.parseDateTime(row.date, row.endTime);
      if (end != null && !end.isAfter(now)) {
        due.add(row.toDomain());
      }
    }

    if (due.isEmpty) return 0;

    final completedAt = now.toUtc();
    await _db.transaction(() async {
      for (final booking in due) {
        final updated = booking.copyWith(
          status: BookingStatus.completed,
          completedAt: completedAt,
          updatedAt: completedAt,
          syncStatus: 'pending',
          lastError: null,
        );
        await _write(updated);
        await _enqueue('update', updated, completedAt);
      }
    });

    return due.length;
  }

  void _validate(BookingInput input) {
    final errors = BookingValidator.validate(input);
    if (errors.isNotEmpty) {
      throw BookingValidationException(errors);
    }
  }

  Future<Booking> _require(String id) async {
    final booking = await getById(id);
    if (booking == null) throw BookingNotFoundException(id);
    return booking;
  }

  Future<void> _write(Booking booking) {
    final query = _db.update(_db.bookings)
      ..where((table) => table.id.equals(booking.id));
    return query.write(booking.toCompanion());
  }

  Future<void> _assertSlotFree({
    required String date,
    required String startTime,
    required String endTime,
    String? excludeId,
  }) async {
    final query = _db.select(_db.bookings)
      ..where(
        (table) =>
            table.date.equals(date) &
            table.status.isIn([
              BookingStatus.booked.value,
              BookingStatus.completed.value,
            ]) &
            table.startTime.isSmallerThanValue(endTime) &
            table.endTime.isBiggerThanValue(startTime),
      )
      ..limit(1);

    if (excludeId != null) {
      query.where((table) => table.id.equals(excludeId).not());
    }

    final rows = await query.get();
    if (rows.isNotEmpty) {
      throw SlotOverlapException(rows.first.toDomain());
    }
  }

  Future<void> _enqueue(String operation, Booking booking, DateTime now) {
    return _db
        .into(_db.syncOutbox)
        .insert(
          SyncOutboxCompanion.insert(
            entity: 'booking',
            entityId: booking.id,
            op: operation,
            payload: jsonEncode(booking.toSyncJson()),
            createdAt: now,
          ),
        );
  }

  String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
