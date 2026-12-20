import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/core/network/connectivity_service.dart';
import 'package:soccer/core/security/biometric_service.dart';
import 'package:soccer/core/security/credential_store.dart';
import 'package:soccer/core/security/pin.dart';
import 'package:soccer/core/security/token_store.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/repositories/auth_repository.dart';
import 'package:soccer/features/auth/auth_controller.dart';
import 'package:soccer/providers.dart';

void main() {
  late AppDatabase database;
  late FakeBiometricService biometrics;
  late ProviderContainer container;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    biometrics = FakeBiometricService();
    final repository = AuthRepository(
      database,
      credentials: InMemoryCredentialStore(),
      biometrics: biometrics,
      hasher: const PinHasher(logRounds: 4),
    );

    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        authRepositoryProvider.overrideWithValue(repository),
        biometricServiceProvider.overrideWithValue(biometrics),
        connectivityServiceProvider.overrideWithValue(
          FixedConnectivityService(false),
        ),
        tokenStoreProvider.overrideWithValue(InMemoryTokenStore()),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(database.close);
  });

  Future<AuthController> controller() async {
    final notifier = container.read(authControllerProvider.notifier);
    await pumpEventQueue(times: 10);
    return notifier;
  }

  test('starts at setup, then unlocks after acknowledging recovery', () async {
    final auth = await controller();
    expect(
      container.read(authControllerProvider).status,
      AuthStatus.needsSetup,
    );

    await auth.setupPin('123456');
    var state = container.read(authControllerProvider);
    expect(state.status, AuthStatus.awaitingRecoveryAck);
    expect(state.recoveryCode, isNotNull);

    auth.acknowledgeRecoveryCode();
    state = container.read(authControllerProvider);
    expect(state.status, AuthStatus.unlocked);
    expect(state.recoveryCode, isNull);
  });

  test('wrong PIN and lockout update controller state', () async {
    final auth = await controller();
    await auth.setupPin('123456');
    auth.acknowledgeRecoveryCode();
    auth.lock();
    expect(container.read(authControllerProvider).status, AuthStatus.locked);

    final wrong = await auth.unlock('000000');
    expect(wrong, isA<UnlockWrongPin>());
    expect(
      container.read(authControllerProvider).remainingAttempts,
      AuthRepository.maxAttempts - 1,
    );

    final success = await auth.unlock('123456');
    expect(success, isA<UnlockSuccess>());
    expect(container.read(authControllerProvider).status, AuthStatus.unlocked);
  });

  test(
    'recovery reset rotates code and unlocks after acknowledgement',
    () async {
      final auth = await controller();
      await auth.setupPin('123456');
      final oldCode = container.read(authControllerProvider).recoveryCode!;
      auth.acknowledgeRecoveryCode();
      auth.lock();

      final newCode = await auth.resetPinWithRecovery(
        recoveryCode: oldCode,
        newPin: '654321',
      );
      var state = container.read(authControllerProvider);
      expect(state.status, AuthStatus.awaitingRecoveryAck);
      expect(state.recoveryCode, newCode);
      expect(newCode, isNot(oldCode));

      auth.acknowledgeRecoveryCode();
      auth.lock();
      expect(await auth.unlock('123456'), isA<UnlockWrongPin>());
      expect(await auth.unlock('654321'), isA<UnlockSuccess>());
    },
  );

  test('biometric unlock and language update', () async {
    final auth = await controller();
    await auth.setupPin('123456');
    auth.acknowledgeRecoveryCode();
    await auth.setLanguage('en');

    final settings = await container.read(authRepositoryProvider).getSettings();
    expect(settings.language, 'en');

    await auth.setBiometricEnabled(enabled: true, reason: 'test');
    expect(container.read(authControllerProvider).biometricEnabled, isTrue);

    auth.lock();
    expect(await auth.unlockWithBiometric('test'), isTrue);
    expect(container.read(authControllerProvider).status, AuthStatus.unlocked);

    auth.lock();
    biometrics.result = false;
    expect(await auth.unlockWithBiometric('test'), isFalse);
    expect(container.read(authControllerProvider).status, AuthStatus.locked);
  });

  test('changing PIN shows a new recovery code', () async {
    final auth = await controller();
    await auth.setupPin('123456');
    final oldCode = container.read(authControllerProvider).recoveryCode!;
    auth.acknowledgeRecoveryCode();

    final newCode = await auth.changePin(
      currentPin: '123456',
      newPin: '654321',
    );
    final state = container.read(authControllerProvider);
    expect(state.status, AuthStatus.awaitingRecoveryAck);
    expect(state.recoveryCode, newCode);
    expect(newCode, isNot(oldCode));

    auth.acknowledgeRecoveryCode();
    auth.lock();
    expect(await auth.unlock('654321'), isA<UnlockSuccess>());
  });
}
