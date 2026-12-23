import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/core/security/biometric_service.dart';
import 'package:soccer/core/security/credential_store.dart';
import 'package:soccer/core/security/pin.dart';
import 'package:soccer/core/security/token_store.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/remote/api_client.dart';
import 'package:soccer/data/repositories/auth_repository.dart';
import 'package:soccer/data/repositories/booking_repository.dart';
import 'package:soccer/data/repositories/expense_repository.dart';
import 'package:soccer/data/sync/sync_engine.dart';
import 'package:soccer/domain/models/booking_input.dart';
import 'package:soccer/domain/models/expense_input.dart';
import 'package:soccer/domain/models/expense_category.dart';
import 'package:soccer/domain/models/owner_profile.dart';
import '../helpers/fake_sync_api.dart';

final DateTime _t1 = DateTime.utc(2026, 12, 14, 1);
final DateTime _t2 = DateTime.utc(2026, 12, 14, 2);

BookingInput _booking({String startTime = '19:00', String endTime = '20:00'}) {
  return BookingInput(
    teamName: 'Yangon United',
    date: '2026-12-20',
    startTime: startTime,
    endTime: endTime,
    price: 30000,
  );
}

void main() {
  late AppDatabase database;
  late BookingRepository bookings;
  late ExpenseRepository expenses;
  late AuthRepository auth;
  late InMemoryTokenStore tokens;
  late FakeSyncApi api;
  late SyncEngine engine;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    bookings = BookingRepository(database, clock: () => _t1);
    expenses = ExpenseRepository(database, clock: () => _t1);
    auth = AuthRepository(
      database,
      credentials: InMemoryCredentialStore(),
      biometrics: FakeBiometricService(available: false),
      hasher: const PinHasher(logRounds: 4),
      clock: () => _t1,
    );
    tokens = InMemoryTokenStore(
      AuthToken(
        token: 'token',
        expiresAt: DateTime.now().toUtc().add(const Duration(days: 30)),
      ),
    );
    api = FakeSyncApi();
    engine = SyncEngine(database, api, auth, tokens, clock: () => _t2);
  });

  tearDown(() => database.close());

  test('pushes create rows once, then marks them synced', () async {
    final booking = await bookings.createBooking(_booking());
    final expense = await expenses.createExpense(
      ExpenseInput(
        date: '2026-12-20',
        category: ExpenseCategory.electricity,
        amount: 50000,
      ),
    );

    final outcome = await engine.syncNow();

    expect(outcome.phase, SyncOutcomePhase.synced);
    expect(outcome.pendingCount, 0);
    expect(api.pushes, hasLength(1));
    expect(api.pushes.single, hasLength(2));

    final bookingChange = api.pushes.single.firstWhere(
      (change) => change['collection'] == 'bookings',
    );
    expect(bookingChange['op'], 'create');
    expect(bookingChange['id'], booking.id);
    expect(bookingChange['updatedAt'], _t1.toIso8601String());
    expect((bookingChange['data'] as Map).containsKey('_id'), isFalse);
    expect((bookingChange['data'] as Map).containsKey('endTime'), isFalse);

    final storedBooking = await bookings.getById(booking.id);
    final storedExpense = await expenses.getById(expense.id);
    expect(storedBooking!.syncStatus, 'synced');
    expect(storedExpense!.syncStatus, 'synced');
    expect(await engine.pendingCount(), 0);
  });

  test('pushes the owner phone setting once', () async {
    await auth.setupPin('123456');
    await auth.setOwnerPhone('09 123 456 789');

    final outcome = await engine.syncNow();

    expect(outcome.phase, SyncOutcomePhase.synced);
    expect(outcome.pendingCount, 0);
    expect(api.settings, [
      {'ownerPhone': '09 123 456 789'},
    ]);
    expect(await engine.pendingCount(), 0);
  });

  test('collapses multiple offline edits into the newest change', () async {
    final booking = await bookings.createBooking(_booking());
    await bookings.updateBooking(
      current: booking,
      input: _booking(startTime: '20:00', endTime: '21:00'),
    );

    await engine.syncNow();

    expect(api.pushes.single, hasLength(1));
    expect(api.pushes.single.single['op'], 'update');
    expect(await engine.pendingCount(), 0);
  });

  test('offline failure keeps the outbox and retries cleanly', () async {
    final booking = await bookings.createBooking(_booking());
    api.onPush = (_) => throw ApiException(0, 'NETWORK_ERROR', 'offline');

    final offline = await engine.syncNow();
    expect(offline.phase, SyncOutcomePhase.offline);
    expect(offline.pendingCount, 1);
    expect((await bookings.getById(booking.id))!.syncStatus, 'pending');

    api.onPush = null;
    final retry = await engine.syncNow();
    expect(retry.phase, SyncOutcomePhase.synced);
    expect(retry.pendingCount, 0);
    expect((await bookings.getById(booking.id))!.syncStatus, 'synced');
  });

  test('a conflict overwrites the local row with the server copy', () async {
    final booking = await bookings.createBooking(_booking());
    api.onPush = (changes) => PushResult(
      results: [
        PushItemResult(
          collection: 'bookings',
          id: changes.single['id'] as String,
          ok: false,
          code: 'CONFLICT',
          serverUpdatedAt: _t2.toIso8601String(),
          data: {
            '_id': booking.id,
            'teamName': 'Server FC',
            'phone': null,
            'date': '2026-12-20',
            'startTime': '19:00',
            'durationMinutes': 60,
            'endTime': '20:00',
            'price': 30000,
            'deposit': null,
            'depositRefunded': null,
            'status': 'completed',
            'completedAt': _t2.toIso8601String(),
            'cancelledAt': null,
            'note': null,
            'createdAt': _t1.toIso8601String(),
            'updatedAt': _t2.toIso8601String(),
          },
        ),
      ],
    );

    final outcome = await engine.syncNow();

    expect(outcome.phase, SyncOutcomePhase.synced);
    final stored = await bookings.getById(booking.id);
    expect(stored!.teamName, 'Server FC');
    expect(stored.status.value, 'completed');
    expect(stored.updatedAt.toUtc(), _t2);
    expect(stored.syncStatus, 'synced');
    expect(await engine.pendingCount(), 0);
  });

  test('pulls remote creates and expense tombstones', () async {
    api.pullResult = PullResult(
      changes: [
        RemoteChange(
          collection: 'bookings',
          op: 'create',
          id: '11111111-1111-4111-8111-111111111111',
          data: {
            'teamName': 'Remote FC',
            'date': '2026-12-21',
            'startTime': '18:00',
            'durationMinutes': 60,
            'endTime': '19:00',
            'price': 25000,
            'status': 'booked',
            'createdAt': _t1.toIso8601String(),
          },
          updatedAt: _t1,
        ),
        RemoteChange(
          collection: 'expenses',
          op: 'delete',
          id: '22222222-2222-4222-8222-222222222222',
          data: {
            'date': '2026-12-21',
            'category': 'water',
            'amount': 5000,
            'deletedAt': _t2.toIso8601String(),
            'createdAt': _t1.toIso8601String(),
          },
          updatedAt: _t2,
        ),
      ],
      hasMore: false,
      nextSince: _t2.toIso8601String(),
    );

    final outcome = await engine.syncNow();

    expect(outcome.phase, SyncOutcomePhase.synced);
    expect(outcome.lastSyncedAt, _t2);

    final remoteBooking = await bookings.getById(
      '11111111-1111-4111-8111-111111111111',
    );
    expect(remoteBooking!.teamName, 'Remote FC');
    expect(remoteBooking.syncStatus, 'synced');

    final tombstone = await expenses.getById(
      '22222222-2222-4222-8222-222222222222',
    );
    expect(tombstone!.deletedAt!.toUtc(), _t2);
    expect(await expenses.getByMonth('2026-12'), isEmpty);
  });

  test('expired account is read-only and does not push pending rows', () async {
    await bookings.createBooking(_booking());
    api.profile = testProfile(
      access: OwnerAccess.expired,
      plan: 'monthly',
      planExpiresAt: _t1.subtract(const Duration(days: 1)),
    );

    final outcome = await engine.syncNow();

    expect(outcome.phase, SyncOutcomePhase.restricted);
    expect(outcome.pendingCount, 1);
    expect(api.pushes, isEmpty);
    final settings = await auth.getSettings();
    expect(settings.accessMode, 'expired');
    expect(settings.isReadOnly, isTrue);
  });

  test('suspended account is read-only and saves the profile state', () async {
    await bookings.createBooking(_booking());
    api.profile = testProfile(
      status: 'suspended',
      access: OwnerAccess.suspended,
    );

    final outcome = await engine.syncNow();

    expect(outcome.phase, SyncOutcomePhase.restricted);
    expect(api.pushes, isEmpty);
    final settings = await auth.getSettings();
    expect(settings.accessMode, 'suspended');
    expect(settings.isSuspended, isTrue);
  });

  test('active profile refreshes local account info before syncing', () async {
    await auth.setupPin('123456');
    api.profile = testProfile(
      ownerName: 'Ko Aung',
      fieldName: 'Aung Field',
      publicId: 'abcd123456',
      phone: '09222222222',
    );

    final outcome = await engine.syncNow();

    expect(outcome.phase, SyncOutcomePhase.synced);
    expect(api.fetchProfileCalls, 1);
    final settings = await auth.getSettings();
    expect(settings.ownerName, 'Ko Aung');
    expect(settings.fieldName, 'Aung Field');
    expect(settings.publicId, 'abcd123456');
    expect(settings.accountPhone, '09222222222');
  });

  test('pushes custom expense categories and marks them synced', () async {
    final category = await expenses.createCustomCategory('ဂိုးဘောလုံး');

    final outcome = await engine.syncNow();

    expect(outcome.phase, SyncOutcomePhase.synced);
    expect(outcome.pendingCount, 0);
    final change = api.pushes.single.single;
    expect(change['collection'], 'expenseCategories');
    expect(change['op'], 'create');
    expect(change['id'], category.value);
    expect((change['data'] as Map)['name'], 'ဂိုးဘောလုံး');

    final rows = await database.select(database.expenseCategories).get();
    expect(rows.single.syncStatus, 'synced');
  });

  test('pulls remote custom expense categories', () async {
    api.pullResult = PullResult(
      changes: [
        RemoteChange(
          collection: 'expenseCategories',
          op: 'create',
          id: 'c1000000-0000-4000-8000-000000000001',
          data: {
            'name': 'Remote Category',
            'deletedAt': null,
            'createdAt': _t1.toIso8601String(),
          },
          updatedAt: _t1,
        ),
      ],
      hasMore: false,
    );

    final outcome = await engine.syncNow();

    expect(outcome.phase, SyncOutcomePhase.synced);
    final categories = await expenses.getCategories();
    expect(
      categories.any(
        (category) =>
            category.value == 'c1000000-0000-4000-8000-000000000001' &&
            category.customName == 'Remote Category',
      ),
      isTrue,
    );
  });
}
