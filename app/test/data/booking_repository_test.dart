import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/repositories/booking_repository.dart';
import 'package:soccer/domain/models/booking_input.dart';
import 'package:soccer/domain/models/booking_status.dart';

final DateTime _fixedNow = DateTime.utc(2026, 12, 13, 10, 0);

BookingInput _input({
  String teamName = 'Yangon United',
  String date = '2026-12-13',
  String startTime = '19:00',
  String endTime = '20:00',
  int price = 30000,
  int? deposit,
  String? phone,
  String? note,
}) {
  return BookingInput(
    teamName: teamName,
    phone: phone,
    date: date,
    startTime: startTime,
    endTime: endTime,
    price: price,
    deposit: deposit,
    note: note,
  );
}

void main() {
  late AppDatabase database;
  late BookingRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = BookingRepository(database, clock: () => _fixedNow);
  });

  tearDown(() => database.close());

  test('creates a booking and queues a sync outbox row', () async {
    final booking = await repository.createBooking(_input());

    expect(booking.status, BookingStatus.booked);
    expect(booking.syncStatus, 'pending');

    final stored = await repository.getByDate('2026-12-13');
    expect(stored, hasLength(1));
    expect(stored.single.teamName, 'Yangon United');

    final outbox = await database.select(database.syncOutbox).get();
    expect(outbox, hasLength(1));
    expect(outbox.single.entity, 'booking');
    expect(outbox.single.op, 'create');
    expect(outbox.single.entityId, booking.id);
  });

  test('lists bookings sorted by start time', () async {
    await repository.createBooking(
      _input(startTime: '19:00', endTime: '20:00'),
    );
    await repository.createBooking(
      _input(startTime: '08:00', endTime: '09:00'),
    );

    final stored = await repository.getByDate('2026-12-13');
    expect(stored.map((booking) => booking.startTime), ['08:00', '19:00']);
  });

  test('rejects an overlapping booking', () async {
    await repository.createBooking(_input());

    expect(
      () => repository.createBooking(
        _input(startTime: '19:30', endTime: '20:30'),
      ),
      throwsA(isA<SlotOverlapException>()),
    );
  });

  test('a cancelled booking does not block its slot', () async {
    final booking = await repository.createBooking(_input());
    await repository.cancelBooking(booking.id);

    final replacement = await repository.createBooking(_input());
    expect(replacement.status, BookingStatus.booked);
  });

  test('updating a booking ignores itself during the overlap check', () async {
    final booking = await repository.createBooking(_input());

    final updated = await repository.updateBooking(
      current: booking,
      input: _input(teamName: 'Edited FC'),
    );

    expect(updated.teamName, 'Edited FC');
    expect(updated.syncStatus, 'pending');

    final outbox = await database.select(database.syncOutbox).get();
    expect(outbox.map((entry) => entry.op), ['create', 'update']);
  });

  test('rejects invalid input before writing', () async {
    expect(
      () => repository.createBooking(_input(teamName: '')),
      throwsA(isA<BookingValidationException>()),
    );

    final stored = await repository.getByDate('2026-12-13');
    expect(stored, isEmpty);
  });

  test('auto-completes a booked match after its end time', () async {
    final booking = await repository.createBooking(
      _input(startTime: '09:00', endTime: '10:00'),
    );

    final changed = await repository.autoCompletePast(
      nowMmt: DateTime.utc(2026, 12, 13, 10, 0),
    );

    expect(changed, 1);

    final updated = await repository.getById(booking.id);
    expect(updated!.status, BookingStatus.completed);
    expect(updated.completedAt, isNotNull);
    expect(updated.syncStatus, 'pending');
  });

  test('does not auto-complete a future match', () async {
    await repository.createBooking(
      _input(startTime: '19:00', endTime: '20:00'),
    );

    final changed = await repository.autoCompletePast(
      nowMmt: DateTime.utc(2026, 12, 13, 10, 0),
    );

    expect(changed, 0);
  });

  test('marks a booking completed manually', () async {
    final booking = await repository.createBooking(_input());

    final completed = await repository.markCompleted(booking.id);

    expect(completed.status, BookingStatus.completed);
    expect(completed.completedAt, isNotNull);
  });

  test('cancel stores the deposit refund decision', () async {
    final booking = await repository.createBooking(_input(deposit: 10000));

    final cancelled = await repository.cancelBooking(
      booking.id,
      refundDeposit: true,
    );

    expect(cancelled.status, BookingStatus.cancelled);
    // Repository clock is Myanmar wall-clock; cancelledAt is stored as true UTC.
    expect(
      cancelled.cancelledAt,
      _fixedNow.subtract(const Duration(hours: 6, minutes: 30)),
    );
    expect(cancelled.depositRefunded, isTrue);
    expect(cancelled.completedAt, isNull);
  });

  test('cancel without a deposit leaves depositRefunded empty', () async {
    final booking = await repository.createBooking(_input());

    final cancelled = await repository.cancelBooking(booking.id);

    expect(cancelled.depositRefunded, isNull);
  });

  test('cannot complete a cancelled booking', () async {
    final booking = await repository.createBooking(_input());
    await repository.cancelBooking(booking.id);

    expect(
      () => repository.markCompleted(booking.id),
      throwsA(isA<BookingStateException>()),
    );
  });

  test('records a past match as completed or cancelled', () async {
    final completed = await repository.createPastBooking(
      _input(
        date: '2026-12-12',
        startTime: '18:00',
        endTime: '19:00',
        price: 40000,
        deposit: 10000,
      ),
      status: BookingStatus.completed,
    );
    expect(completed.status, BookingStatus.completed);
    expect(completed.completedAt, isNotNull);
    expect(completed.depositRefunded, isNull);

    final cancelled = await repository.createPastBooking(
      _input(
        date: '2026-12-12',
        startTime: '19:00',
        endTime: '20:00',
        price: 40000,
        deposit: 10000,
      ),
      status: BookingStatus.cancelled,
      refundDeposit: false,
    );
    expect(cancelled.status, BookingStatus.cancelled);
    expect(cancelled.cancelledAt, isNotNull);
    expect(cancelled.depositRefunded, isFalse);

    final outbox = await database.select(database.syncOutbox).get();
    expect(outbox, hasLength(2));
    expect(outbox.first.payload, contains('"status":"completed"'));
    expect(outbox.last.payload, contains('"status":"cancelled"'));
    expect(outbox.last.payload, contains('"depositRefunded":false'));
  });

  test('rejects a past booking recorded as booked', () async {
    expect(
      () => repository.createPastBooking(
        _input(date: '2026-12-12'),
        status: BookingStatus.booked,
      ),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('outbox rows are written in the same order as the changes', () async {
    final booking = await repository.createBooking(_input());
    await repository.cancelBooking(booking.id);

    final outbox = await database.select(database.syncOutbox).get();
    expect(outbox.map((entry) => entry.op), ['create', 'update']);
    expect(outbox.last.payload, contains('"status":"cancelled"'));
  });
}
