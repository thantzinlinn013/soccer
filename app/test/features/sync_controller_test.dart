import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/core/network/connectivity_service.dart';
import 'package:soccer/core/security/biometric_service.dart';
import 'package:soccer/core/security/credential_store.dart';
import 'package:soccer/core/security/pin.dart';
import 'package:soccer/core/security/token_store.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/remote/api_client.dart';
import 'package:soccer/data/repositories/auth_repository.dart';
import 'package:soccer/data/repositories/booking_repository.dart';
import 'package:soccer/data/sync/sync_engine.dart';
import 'package:soccer/domain/models/booking_input.dart';
import 'package:soccer/features/sync/sync_controller.dart';
import 'package:soccer/providers.dart';

void main() {
  late AppDatabase database;
  late BookingRepository bookings;
  late FakeSyncApi api;
  late InMemoryTokenStore tokens;
  late SyncEngine engine;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    bookings = BookingRepository(database);
    api = FakeSyncApi();
    tokens = InMemoryTokenStore(
      AuthToken(
        token: 'token',
        expiresAt: DateTime.now().toUtc().add(const Duration(days: 30)),
      ),
    );
    engine = SyncEngine(
      database,
      api,
      AuthRepository(
        database,
        credentials: InMemoryCredentialStore(),
        biometrics: FakeBiometricService(available: false),
        hasher: const PinHasher(logRounds: 4),
      ),
      tokens,
    );
  });

  tearDown(() => database.close());

  ProviderContainer container({bool online = true}) {
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        syncEngineProvider.overrideWithValue(engine),
        connectivityServiceProvider.overrideWithValue(
          FixedConnectivityService(online),
        ),
        tokenStoreProvider.overrideWithValue(tokens),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> seedBooking() {
    return bookings.createBooking(
      const BookingInput(
        teamName: 'Yangon United',
        date: '2026-12-20',
        startTime: '19:00',
        endTime: '20:00',
        price: 30000,
      ),
    );
  }

  test('a successful sync clears the pending count', () async {
    await seedBooking();
    final c = container();
    final sync = c.read(syncControllerProvider.notifier);

    await sync.syncNow();

    final state = c.read(syncControllerProvider);
    expect(state.status, anyOf(SyncStatus.synced, SyncStatus.idle));
    expect(state.pendingCount, 0);
    expect(api.pushes, hasLength(1));
  });

  test('offline sync keeps changes queued', () async {
    await seedBooking();
    api.onPush = (_) => throw ApiException(0, 'NETWORK_ERROR', 'offline');
    final c = container();
    final sync = c.read(syncControllerProvider.notifier);

    await sync.syncNow();

    final state = c.read(syncControllerProvider);
    expect(state.status, SyncStatus.offline);
    expect(state.pendingCount, 1);
    expect(state.message, 'offline');
  });

  test('missing token asks the user to unlock first', () async {
    await seedBooking();
    await tokens.clear();
    final c = container();
    final sync = c.read(syncControllerProvider.notifier);

    await sync.syncNow();

    final state = c.read(syncControllerProvider);
    expect(state.status, SyncStatus.authRequired);
    expect(state.pendingCount, 1);
  });

  test('offline connectivity stops connect before any network call', () async {
    await seedBooking();
    final c = container(online: false);
    final sync = c.read(syncControllerProvider.notifier);

    await sync.connect('123456');

    final state = c.read(syncControllerProvider);
    expect(state.status, SyncStatus.offline);
    expect(api.setupCalls, 0);
    expect(api.loginCalls, 0);
  });
}

class FakeSyncApi implements SyncApi {
  final List<List<Map<String, dynamic>>> pushes = [];
  PushResult Function(List<Map<String, dynamic>> changes)? onPush;
  int setupCalls = 0;
  int loginCalls = 0;

  AuthToken get _session => AuthToken(
    token: 'token',
    expiresAt: DateTime.now().toUtc().add(const Duration(days: 30)),
  );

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
    return _session;
  }

  @override
  Future<AuthToken> login({
    required String pin,
    required String deviceId,
  }) async {
    loginCalls += 1;
    return _session;
  }

  @override
  Future<AuthToken> refresh() async => _session;

  @override
  Future<void> applyCredentials(Map<String, dynamic> credentials) async {}

  @override
  Future<void> applySettings(Map<String, dynamic> settings) async {}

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
    return const PullResult(changes: [], hasMore: false);
  }
}
