import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/core/security/biometric_service.dart';
import 'package:soccer/core/security/credential_store.dart';
import 'package:soccer/core/security/pin.dart';
import 'package:soccer/core/security/recovery_code.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/repositories/auth_repository.dart';
import 'package:soccer/data/repositories/booking_repository.dart';
import 'package:soccer/domain/models/booking_input.dart';
import 'package:soccer/domain/models/owner_profile.dart';
import '../helpers/fake_sync_api.dart';

class _FlakyCredentialStore implements CredentialStore {
  PinCredentials? _stored;
  bool failWrites = false;

  @override
  Future<PinCredentials?> read() async => _stored;

  @override
  Future<void> write(PinCredentials credentials) async {
    if (failWrites) throw StateError('secure store unavailable');
    _stored = credentials;
  }

  @override
  Future<void> clear() async => _stored = null;
}

void main() {
  late AppDatabase database;
  late InMemoryCredentialStore credentials;
  late FakeBiometricService biometrics;
  late AuthRepository repository;
  late DateTime now;

  setUp(() {
    now = DateTime.utc(2026, 12, 13, 10, 0);
    database = AppDatabase(NativeDatabase.memory());
    credentials = InMemoryCredentialStore();
    biometrics = FakeBiometricService();
    repository = AuthRepository(
      database,
      credentials: credentials,
      biometrics: biometrics,
      hasher: const PinHasher(logRounds: 4),
      clock: () => now,
    );
  });

  tearDown(() => database.close());

  test('setup stores hashes and returns a formatted recovery code', () async {
    final recoveryCode = await repository.setupPin('123456');

    expect(RecoveryCode.isWellFormed(recoveryCode), isTrue);
    expect(
      recoveryCode,
      matches(RegExp(r'^[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$')),
    );

    final settings = await repository.getSettings();
    expect(settings.pinConfigured, isTrue);
    expect(settings.recoveryConfigured, isTrue);
    expect(settings.language, 'my');

    final stored = await credentials.read();
    expect(stored, isNotNull);
    expect(stored!.pinHash, startsWith(r'$2'));
    expect(stored.pinHash.contains('123456'), isFalse);
    expect(
      stored.recoveryHash,
      isNot(contains(RecoveryCode.normalize(recoveryCode))),
    );
  });

  test('rejects setup when a PIN already exists', () async {
    await repository.setupPin('123456');

    expect(
      () => repository.setupPin('654321'),
      throwsA(isA<PinAlreadyConfiguredException>()),
    );
  });

  test('rejects a PIN that is not six digits', () async {
    expect(
      () => repository.setupPin('12ab'),
      throwsA(isA<PinValidationException>()),
    );
  });

  test('unlock succeeds with the correct PIN and resets attempts', () async {
    await repository.setupPin('123456');

    final result = await repository.unlock('123456');

    expect(result, isA<UnlockSuccess>());
    expect((await repository.getSettings()).failedAttempts, 0);
  });

  test('wrong PIN counts down remaining attempts', () async {
    await repository.setupPin('123456');

    final first = await repository.unlock('000000');
    final second = await repository.unlock('000000');

    expect(first, isA<UnlockWrongPin>());
    expect((first as UnlockWrongPin).remainingAttempts, 4);
    expect((second as UnlockWrongPin).remainingAttempts, 3);
  });

  test('five wrong attempts lock for 30 seconds, escalating later', () async {
    await repository.setupPin('123456');

    for (var attempt = 0; attempt < 4; attempt++) {
      expect(await repository.unlock('000000'), isA<UnlockWrongPin>());
    }
    final locked = await repository.unlock('000000');

    expect(locked, isA<UnlockLocked>());
    final until = (locked as UnlockLocked).until;
    expect(until.difference(now), const Duration(seconds: 30));

    // Correct PIN is refused while locked.
    expect(await repository.unlock('123456'), isA<UnlockLocked>());

    // After the cooldown the correct PIN works again.
    now = until.add(const Duration(seconds: 1));
    expect(await repository.unlock('123456'), isA<UnlockSuccess>());
  });

  test('recovery code resets the PIN and rotates the code', () async {
    final oldCode = await repository.setupPin('123456');

    expect(await repository.verifyRecoveryCode(oldCode), isTrue);

    final newCode = await repository.resetPinWithRecovery(
      recoveryCode: oldCode,
      newPin: '654321',
    );

    expect(newCode, isNot(oldCode));
    expect(await repository.verifyRecoveryCode(oldCode), isFalse);
    expect(await repository.verifyRecoveryCode(newCode), isTrue);
    expect(await repository.unlock('123456'), isA<UnlockWrongPin>());
    expect(await repository.unlock('654321'), isA<UnlockSuccess>());
  });

  test('recovery code is accepted regardless of dashes/case', () async {
    final code = await repository.setupPin('123456');
    final messy = ' ${code.toLowerCase().replaceAll('-', ' ')} ';

    expect(await repository.verifyRecoveryCode(messy), isTrue);
  });

  test('reset with a wrong recovery code is refused', () async {
    await repository.setupPin('123456');

    expect(
      () => repository.resetPinWithRecovery(
        recoveryCode: 'AAAA-BBBB-CCCC',
        newPin: '654321',
      ),
      throwsA(isA<InvalidRecoveryCodeException>()),
    );
  });

  test('change PIN rotates the recovery code', () async {
    final oldCode = await repository.setupPin('123456');

    final newCode = await repository.changePin(
      currentPin: '123456',
      newPin: '654321',
    );

    expect(newCode, isNot(oldCode));
    expect(
      () => repository.changePin(currentPin: '000000', newPin: '111111'),
      throwsA(isA<InvalidCurrentPinException>()),
    );
    expect(await repository.verifyRecoveryCode(oldCode), isFalse);
    expect(await repository.unlock('654321'), isA<UnlockSuccess>());
  });

  test('biometric toggle requires device support', () async {
    await repository.setupPin('123456');
    biometrics.available = false;

    expect(
      () => repository.setBiometricEnabled(true),
      throwsA(isA<BiometricUnavailableException>()),
    );

    biometrics.available = true;
    await repository.setBiometricEnabled(true);
    expect((await repository.getSettings()).biometricEnabled, isTrue);

    await repository.setBiometricEnabled(false);
    expect((await repository.getSettings()).biometricEnabled, isFalse);
  });

  test('language setting rejects unsupported values', () async {
    await repository.setupPin('123456');

    await repository.setLanguage('en');
    expect((await repository.getSettings()).language, 'en');
    expect((await repository.watchSettings().first).language, 'en');

    expect(() => repository.setLanguage('fr'), throwsArgumentError);
  });

  test('falls back to the newer SQLite mirror when secure writes fail', () async {
    final flaky = _FlakyCredentialStore();
    final flakyRepository = AuthRepository(
      database,
      credentials: flaky,
      biometrics: biometrics,
      hasher: const PinHasher(logRounds: 4),
      clock: () => now,
    );

    final oldCode = await flakyRepository.setupPin('123456');
    flaky.failWrites = true;
    now = now.add(const Duration(seconds: 1));

    final newCode = await flakyRepository.changePin(
      currentPin: '123456',
      newPin: '654321',
    );
    expect(newCode, isNot(oldCode));

    // The secure store still holds the old hashes, but the SQLite mirror wins.
    expect(await flakyRepository.verifyRecoveryCode(oldCode), isFalse);
    expect(await flakyRepository.verifyRecoveryCode(newCode), isTrue);
    expect(await flakyRepository.unlock('123456'), isA<UnlockWrongPin>());
    expect(await flakyRepository.unlock('654321'), isA<UnlockSuccess>());
  });

  test('owner phone is stored and queued for the public page', () async {
    await repository.setupPin('123456');
    await repository.setOwnerPhone(' 09 123 456 789 ');

    expect((await repository.getSettings()).ownerPhone, '09 123 456 789');
    final outbox = await database.select(database.syncOutbox).get();
    final entry = outbox.lastWhere((row) => row.entity == 'settings');
    expect(entry.op, 'update');
    expect(entry.entityId, 'app-settings');
    expect(jsonDecode(entry.payload), {'ownerPhone': '09 123 456 789'});

    await repository.setOwnerPhone('   ');
    expect((await repository.getSettings()).ownerPhone, isNull);
    final latest = (await database.select(database.syncOutbox).get())
        .lastWhere((row) => row.entity == 'settings');
    expect(jsonDecode(latest.payload), {'ownerPhone': null});
  });

  test('account profile is stored locally and clears on sign out', () async {
    await repository.setupPin('123456');
    await repository.setLanguage('en');
    await repository.saveAccountProfile(
      testProfile(
        ownerName: 'Ko Aung',
        fieldName: 'Aung Field',
        publicId: 'abcd123456',
        phone: '09222222222',
        plan: 'monthly',
        access: OwnerAccess.expired,
        planExpiresAt: DateTime.utc(2030, 1, 1),
      ),
    );

    var settings = await repository.getSettings();
    expect(settings.hasAccount, isTrue);
    expect(settings.ownerName, 'Ko Aung');
    expect(settings.fieldName, 'Aung Field');
    expect(settings.publicId, 'abcd123456');
    expect(settings.subscriptionPlan, 'monthly');
    expect(settings.accessMode, 'expired');
    expect(settings.isReadOnly, isTrue);

    final booking = await BookingRepository(
      database,
      clock: () => now,
    ).createBooking(
      const BookingInput(
        teamName: 'Team FC',
        date: '2026-12-20',
        startTime: '19:00',
        endTime: '20:00',
        price: 30000,
      ),
    );
    expect(booking.id, isNotEmpty);

    await repository.signOut();

    settings = await repository.getSettings();
    expect(settings.hasAccount, isFalse);
    expect(settings.pinConfigured, isFalse);
    expect(settings.ownerName, isNull);
    expect(settings.accessMode, isNull);
    expect(settings.language, 'en');
    expect(await database.select(database.bookings).get(), isEmpty);
    expect(await database.select(database.syncOutbox).get(), isEmpty);
  });

  test('theme mode is stored locally and kept on sign out', () async {
    await repository.setupPin('123456');
    await repository.setThemeMode('dark');
    expect((await repository.getSettings()).themeMode, 'dark');

    expect(
      () => repository.setThemeMode('purple'),
      throwsA(isA<ArgumentError>()),
    );

    await repository.setThemeMode('light');
    expect((await repository.getSettings()).themeMode, 'light');

    await repository.setLanguage('en');
    await repository.signOut();
    final settings = await repository.getSettings();
    expect(settings.themeMode, 'light');
    expect(settings.language, 'en');
  });
}
