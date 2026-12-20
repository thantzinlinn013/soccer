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

final DateTime _t1 = DateTime.utc(2026, 12, 14, 1);
final DateTime _t2 = DateTime.utc(2026, 12, 14, 2);

class FakeSyncApi implements SyncApi {
  AuthToken session = AuthToken(
    token: 'token',
    expiresAt: DateTime.now().toUtc().add(const Duration(days: 30)),
  );

  final List<List<Map<String, dynamic>>> pushes = [];
  final List<Map<String, dynamic>> credentials = [];
  PullResult pullResult = const PullResult(changes: [], hasMore: false);
  PushResult Function(List<Map<String, dynamic>> changes)? onPush;
  ApiException? setupError;
  int loginCalls = 0;
  int setupCalls = 0;
  String? lastPinUpdatedAt;
  String? lastRecoveryCodeCreatedAt;

  @override
  Future<AuthToken> setup({
    required String pinHash,
    required String pinSalt,
    required String recoveryCodeHash,
    required String recoveryCodeSalt,
    required String pinUpdatedAt,
    required String recoveryCodeCreatedAt,
    required String deviceId,
  }) async {
    setupCalls += 1;
    lastPinUpdatedAt = pinUpdatedAt;
    lastRecoveryCodeCreatedAt = recoveryCodeCreatedAt;
    if (setupError != null) throw setupError!;
    return session;
  }

  @override
  Future<AuthToken> login({
    required String pin,
    required String deviceId,
  }) async {
    loginCalls += 1;
    return session;
  }

  @override
  Future<AuthToken> refresh() async => session;

  @override
  Future<void> applyCredentials(Map<String, dynamic> payload) async {
    credentials.add(payload);
  }

  final List<Map<String, dynamic>> settings = [];

  @override
  Future<void> applySettings(Map<String, dynamic> payload) async {
    settings.add(payload);
  }

  @override
  Future<PushResult> push({
    required String deviceId,
    required List<Map<String, dynamic>> changes,
  }) async {
    pushes.add(changes);
    if (onPush != null) return onPush!(changes);
    return PushResult(
      results: [
        for (final change in changes)
          PushItemResult(
            collection: change['collection'] as String,
            id: change['id'] as String,
            ok: true,
            status: 'applied',
          ),
      ],
    );
  }

  @override
  Future<PullResult> pull({required String deviceId, String? since}) async {
    return pullResult;
  }
}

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

  test('sends client-side credential hashes after a PIN change', () async {
    await auth.setupPin('123456');
    await auth.changePin(currentPin: '123456', newPin: '654321');

    final outcome = await engine.syncNow();

    expect(outcome.phase, SyncOutcomePhase.synced);
    expect(api.credentials, hasLength(1));
    final payload = api.credentials.single;
    expect(payload['pinHash'], startsWith(r'$2a$'));
    expect(payload['recoveryCodeHash'], startsWith(r'$2a$'));
    expect(payload.containsKey('pin'), isFalse);
    expect(payload.containsKey('recoveryCode'), isFalse);
  });

  test('ensureSession provisions once, then logs in after a restart', () async {
    await auth.setupPin('123456');
    await tokens.clear();

    await engine.ensureSession(pin: '123456');
    expect(api.setupCalls, 1);
    expect(await tokens.read(), isNotNull);
    // Server Zod schema requires a UTC "Z" suffix. Drift returns local
    // DateTimes, so the engine must convert before serializing.
    expect(api.lastPinUpdatedAt, endsWith('Z'));
    expect(api.lastRecoveryCodeCreatedAt, endsWith('Z'));

    api.setupError = ApiException(
      409,
      'ALREADY_INITIALIZED',
      'Already initialized',
    );
    await tokens.clear();
    await engine.ensureSession(pin: '123456');
    expect(api.setupCalls, 2);
    expect(api.loginCalls, 1);
  });
}
