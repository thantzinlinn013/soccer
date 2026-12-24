// Named constructor parameters cannot start with an underscore, so the
// credential/biometric fields cannot use `this._field` initializing formals.
// ignore_for_file: prefer_initializing_formals

import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../core/security/biometric_service.dart';
import '../../core/security/credential_store.dart';
import '../../core/security/pin.dart';
import '../../core/security/recovery_code.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/owner_profile.dart';
import '../local/app_database.dart';

class PinValidationException implements Exception {
  PinValidationException(this.code);

  final String code;
}

class PinAlreadyConfiguredException implements Exception {}

class PinNotConfiguredException implements Exception {}

class InvalidRecoveryCodeException implements Exception {}

class InvalidCurrentPinException implements Exception {}

class BiometricUnavailableException implements Exception {}

sealed class UnlockResult {
  const UnlockResult();
}

class UnlockSuccess extends UnlockResult {
  const UnlockSuccess();
}

class UnlockWrongPin extends UnlockResult {
  const UnlockWrongPin(this.remainingAttempts);

  final int remainingAttempts;
}

class UnlockLocked extends UnlockResult {
  const UnlockLocked(this.until);

  final DateTime until;
}

/// PIN/recovery credential store.
///
/// Hashes live in the platform secure store (source of truth) and are
/// mirrored in the `settings` row for server provisioning in Phase 5.
/// Failed attempts + lockout are persisted in the same row.
class AuthRepository {
  AuthRepository(
    this._db, {
    required CredentialStore credentials,
    required BiometricService biometrics,
    PinHasher? hasher,
    DateTime Function()? clock,
    Random? random,
  }) : _credentials = credentials,
       _biometrics = biometrics,
       _hasher = hasher ?? const PinHasher(),
       _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure();

  static const String _settingsId = 'app-settings';
  static const int maxAttempts = 5;
  static const int lockSeconds = 30;

  final AppDatabase _db;
  final CredentialStore _credentials;
  final BiometricService _biometrics;
  final PinHasher _hasher;
  final DateTime Function() _clock;
  final Random _random;

  Stream<AppSettings> watchSettings() {
    final query = _db.select(_db.settings)
      ..where((table) => table.id.equals(_settingsId));

    return query.watchSingleOrNull().map(_toDomain);
  }

  Future<AppSettings> getSettings() async {
    return _toDomain(await _row());
  }

  Future<bool> isBiometricAvailable() => _biometrics.isAvailable();

  /// Creates the PIN and returns the formatted recovery code exactly once.
  Future<String> setupPin(String pin) async {
    final validation = PinValidator.validate(pin);
    if (validation != null) throw PinValidationException(validation);

    final existing = await _ensureRow();
    if (existing.pinHash != null) throw PinAlreadyConfiguredException();

    final now = _clock().toUtc();
    final recoveryCode = RecoveryCode.generate(random: _random);
    final credentials = _newCredentials(pin, recoveryCode, now);

    await _saveRow(
      existing.copyWith(
        pinHash: Value(credentials.pinHash),
        pinSalt: Value(credentials.pinSalt),
        pinUpdatedAt: Value(now),
        recoveryCodeHash: Value(credentials.recoveryHash),
        recoveryCodeSalt: Value(credentials.recoverySalt),
        recoveryCodeCreatedAt: Value(now),
        failedAttempts: 0,
        lockUntil: const Value(null),
        updatedAt: now,
      ),
    );
    await _mirrorToSecureStorage(credentials);

    return RecoveryCode.format(recoveryCode);
  }

  Future<UnlockResult> unlock(String pin) async {
    final row = await _ensureRow();
    if (row.pinHash == null) throw PinNotConfiguredException();

    final now = _clock().toUtc();
    final lockUntil = row.lockUntil;
    if (lockUntil != null && lockUntil.isAfter(now)) {
      return UnlockLocked(lockUntil);
    }

    final credentials = await _readCredentials(row);
    if (credentials == null) throw PinNotConfiguredException();

    final valid =
        PinValidator.validate(pin) == null &&
        _hasher.verify(pin, credentials.pinHash);

    if (valid) {
      await _saveRow(
        row.copyWith(
          failedAttempts: 0,
          lockUntil: const Value(null),
          updatedAt: now,
        ),
      );
      return const UnlockSuccess();
    }

    final attempts = row.failedAttempts + 1;
    DateTime? nextLock;
    if (attempts % maxAttempts == 0) {
      nextLock = now.add(
        Duration(seconds: lockSeconds * (attempts ~/ maxAttempts)),
      );
    }

    await _saveRow(
      row.copyWith(
        failedAttempts: attempts,
        lockUntil: Value(nextLock),
        updatedAt: now,
      ),
    );

    if (nextLock != null) return UnlockLocked(nextLock);
    return UnlockWrongPin(maxAttempts - (attempts % maxAttempts));
  }

  Future<bool> verifyRecoveryCode(String code) async {
    final row = await _row();
    if (row == null || row.recoveryCodeHash == null) return false;
    if (!RecoveryCode.isWellFormed(code)) return false;

    final credentials = await _readCredentials(row);
    if (credentials == null) return false;

    return _hasher.verify(
      RecoveryCode.normalize(code),
      credentials.recoveryHash,
    );
  }

  /// Verifies the recovery code, sets a new PIN and rotates the code.
  Future<String> resetPinWithRecovery({
    required String recoveryCode,
    required String newPin,
  }) async {
    if (!await verifyRecoveryCode(recoveryCode)) {
      throw InvalidRecoveryCodeException();
    }
    return _replaceCredentials(newPin);
  }

  /// Verifies the current PIN, sets a new one and rotates the recovery code.
  Future<String> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    final row = await _ensureRow();
    if (row.pinHash == null) throw PinNotConfiguredException();

    final credentials = await _readCredentials(row);
    if (credentials == null) throw PinNotConfiguredException();

    final valid =
        PinValidator.validate(currentPin) == null &&
        _hasher.verify(currentPin, credentials.pinHash);
    if (!valid) throw InvalidCurrentPinException();

    return _replaceCredentials(newPin);
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    if (enabled && !await _biometrics.isAvailable()) {
      throw BiometricUnavailableException();
    }

    final row = await _ensureRow();
    await _saveRow(
      row.copyWith(biometricEnabled: enabled, updatedAt: _clock().toUtc()),
    );
  }

  Future<void> setLanguage(String language) async {
    if (language != 'my' && language != 'en') {
      throw ArgumentError.value(language, 'language');
    }

    final row = await _ensureRow();
    await _saveRow(
      row.copyWith(language: language, updatedAt: _clock().toUtc()),
    );
  }

  /// Stores the local app theme (`system` | `light` | `dark`).
  Future<void> setThemeMode(String themeMode) async {
    if (themeMode != 'system' && themeMode != 'light' && themeMode != 'dark') {
      throw ArgumentError.value(themeMode, 'themeMode');
    }

    final row = await _ensureRow();
    await _saveRow(
      row.copyWith(themeMode: themeMode, updatedAt: _clock().toUtc()),
    );
  }

  /// Stores the signed-in owner profile + subscription state locally.
  Future<void> saveAccountProfile(OwnerProfile profile) async {
    final now = _clock().toUtc();
    await _ensureRow();
    await (_db.update(_db.settings)
          ..where((table) => table.id.equals(_settingsId)))
        .write(
          SettingsCompanion(
            accountPhone: Value(profile.phone),
            ownerName: Value(profile.ownerName),
            fieldName: Value(profile.fieldName),
            publicId: Value(profile.publicId),
            subscriptionPlan: Value(profile.plan),
            subscriptionMonths: Value(profile.planMonths),
            subscriptionExpiresAt: Value(profile.planExpiresAt.toUtc()),
            accessMode: Value(profile.access.value),
            updatedAt: Value(now),
          ),
        );
  }

  /// Signs out and wipes account-bound local data on this device.
  ///
  /// Pending changes that were never synced cannot be recovered, so the UI
  /// asks the owner to sync first. The UI language is kept.
  Future<void> signOut() async {
    final now = _clock().toUtc();
    await _ensureRow();
    await _db.transaction(() async {
      await _db.delete(_db.bookings).go();
      await _db.delete(_db.onlineBookings).go();
      await _db.delete(_db.onlineBookingNotices).go();
      await _db.delete(_db.onlineBookingAlerts).go();
      await _db.delete(_db.expenses).go();
      await _db.delete(_db.expenseCategories).go();
      await _db.delete(_db.syncOutbox).go();
      await _db.delete(_db.syncStates).go();
      await (_db.update(_db.settings)
            ..where((table) => table.id.equals(_settingsId)))
          .write(
            SettingsCompanion(
              pinHash: const Value(null),
              pinSalt: const Value(null),
              pinUpdatedAt: const Value(null),
              recoveryCodeHash: const Value(null),
              recoveryCodeSalt: const Value(null),
              recoveryCodeCreatedAt: const Value(null),
              biometricEnabled: const Value(false),
              failedAttempts: const Value(0),
              lockUntil: const Value(null),
              ownerPhone: const Value(null),
              accountPhone: const Value(null),
              ownerName: const Value(null),
              fieldName: const Value(null),
              publicId: const Value(null),
              onlineBookingEnabled: const Value(false),
              onlineBookingPrice: const Value(null),
              paymentAccountName: const Value(null),
              paymentAccountPhone: const Value(null),
              paymentQrImage: const Value(null),
              paymentInstructions: const Value(null),
              subscriptionPlan: const Value(null),
              subscriptionMonths: const Value(null),
              subscriptionExpiresAt: const Value(null),
              accessMode: const Value(null),
              updatedAt: Value(now),
            ),
          );
    });
    await _credentials.clear();
  }

  String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  /// Saves online booking + MMQR settings locally and queues them for sync.
  Future<void> saveOnlineBookingSettings({
    required bool enabled,
    required int? price,
    required String? accountName,
    required String? accountPhone,
    required String? qrImage,
    required String? instructions,
  }) async {
    final cleanQr = _nullIfBlank(qrImage);
    final cleanName = _nullIfBlank(accountName);
    final cleanPhone = _nullIfBlank(accountPhone);
    final cleanInstructions = _nullIfBlank(instructions);

    await _ensureRow();
    final now = _clock().toUtc();
    final payload = <String, dynamic>{
      'onlineBookingEnabled': enabled,
      'onlineBookingPrice': price,
      'paymentAccountName': cleanName,
      'paymentAccountPhone': cleanPhone,
      'paymentQrImage': cleanQr,
      'paymentInstructions': cleanInstructions,
    };

    await _db.transaction(() async {
      await (_db.update(_db.settings)
            ..where((table) => table.id.equals(_settingsId)))
          .write(
            SettingsCompanion(
              onlineBookingEnabled: Value(enabled),
              onlineBookingPrice: Value(price),
              paymentAccountName: Value(cleanName),
              paymentAccountPhone: Value(cleanPhone),
              paymentQrImage: Value(cleanQr),
              paymentInstructions: Value(cleanInstructions),
              updatedAt: Value(now),
            ),
          );
      await _enqueueSettings(payload);
    });
  }

  /// Merges settings returned by `GET /settings` into the local row.
  ///
  /// If nothing changed, no write happens. Missing keys are left untouched.
  Future<void> applyServerSettings(Map<String, dynamic> json) async {
    if (json.isEmpty) return;
    final knownKeys = [
      'ownerPhone',
      'onlineBookingEnabled',
      'onlineBookingPrice',
      'paymentAccountName',
      'paymentAccountPhone',
      'paymentQrImage',
      'paymentInstructions',
    ];
    if (!knownKeys.any(json.containsKey)) return;

    await _ensureRow();
    final now = _clock().toUtc();
    // SettingsCompanion fields are per-column; build conditionally to keep
    // untouched columns as-is.
    await (_db.update(_db.settings)
          ..where((table) => table.id.equals(_settingsId)))
        .write(
          SettingsCompanion(
            ownerPhone: json.containsKey('ownerPhone')
                ? Value(_nullIfBlank(json['ownerPhone'] as String?))
                : const Value.absent(),
            onlineBookingEnabled: json.containsKey('onlineBookingEnabled')
                ? Value(json['onlineBookingEnabled'] == true)
                : const Value.absent(),
            onlineBookingPrice: json.containsKey('onlineBookingPrice')
                ? Value((json['onlineBookingPrice'] as num?)?.toInt())
                : const Value.absent(),
            paymentAccountName: json.containsKey('paymentAccountName')
                ? Value(_nullIfBlank(json['paymentAccountName'] as String?))
                : const Value.absent(),
            paymentAccountPhone: json.containsKey('paymentAccountPhone')
                ? Value(_nullIfBlank(json['paymentAccountPhone'] as String?))
                : const Value.absent(),
            paymentQrImage: json.containsKey('paymentQrImage')
                ? Value(_nullIfBlank(json['paymentQrImage'] as String?))
                : const Value.absent(),
            paymentInstructions: json.containsKey('paymentInstructions')
                ? Value(_nullIfBlank(json['paymentInstructions'] as String?))
                : const Value.absent(),
            updatedAt: Value(now),
          ),
        );
  }

  /// Saves the owner contact number and queues it for the public schedule.
  Future<void> setOwnerPhone(String? phone) async {
    final trimmed = phone?.trim();
    final value = trimmed == null || trimmed.isEmpty ? null : trimmed;

    await _ensureRow();
    final now = _clock().toUtc();
    await _db.transaction(() async {
      // A companion is used so clearing the phone writes an explicit NULL
      // (`insertOnConflictUpdate` skips null columns).
      await (_db.update(_db.settings)
            ..where((table) => table.id.equals(_settingsId)))
          .write(
            SettingsCompanion(
              ownerPhone: Value(value),
              updatedAt: Value(now),
            ),
          );
      await _enqueueSettings({'ownerPhone': value});
    });
  }

  /// Re-hashes a new PIN + brand-new recovery code.
  Future<String> _replaceCredentials(String newPin) async {
    final validation = PinValidator.validate(newPin);
    if (validation != null) throw PinValidationException(validation);

    final row = await _ensureRow();
    final now = _clock().toUtc();
    final recoveryCode = RecoveryCode.generate(random: _random);
    final credentials = _newCredentials(newPin, recoveryCode, now);

    await _saveRow(
      row.copyWith(
        pinHash: Value(credentials.pinHash),
        pinSalt: Value(credentials.pinSalt),
        pinUpdatedAt: Value(now),
        recoveryCodeHash: Value(credentials.recoveryHash),
        recoveryCodeSalt: Value(credentials.recoverySalt),
        recoveryCodeCreatedAt: Value(now),
        failedAttempts: 0,
        lockUntil: const Value(null),
        updatedAt: now,
      ),
    );
    await _mirrorToSecureStorage(credentials);

    return RecoveryCode.format(recoveryCode);
  }

  PinCredentials _newCredentials(
    String pin,
    String recoveryCode,
    DateTime now,
  ) {
    final pinSalt = _hasher.newSalt();
    final recoverySalt = _hasher.newSalt();

    return PinCredentials(
      pinHash: _hasher.hash(pin, pinSalt),
      pinSalt: pinSalt,
      recoveryHash: _hasher.hash(
        RecoveryCode.normalize(recoveryCode),
        recoverySalt,
      ),
      recoverySalt: recoverySalt,
      recoveryCreatedAt: now,
    );
  }

  Future<PinCredentials?> _readCredentials(AppSetting row) async {
    try {
      final stored = await _credentials.read();
      if (stored != null) {
        final mirrorCreatedAt = row.recoveryCodeCreatedAt;
        // A failed secure-store write can leave an older copy behind. The
        // SQLite mirror is written first, so prefer whichever is newer.
        if (mirrorCreatedAt == null ||
            !mirrorCreatedAt.isAfter(stored.recoveryCreatedAt)) {
          return stored;
        }
      }
    } catch (_) {
      // Fall back to the SQLite mirror when the platform store is missing.
    }

    if (row.pinHash == null) return null;

    return PinCredentials(
      pinHash: row.pinHash!,
      pinSalt: row.pinSalt ?? '',
      recoveryHash: row.recoveryCodeHash ?? '',
      recoverySalt: row.recoveryCodeSalt ?? '',
      recoveryCreatedAt: row.recoveryCodeCreatedAt ?? _clock().toUtc(),
    );
  }

  Future<void> _mirrorToSecureStorage(PinCredentials credentials) async {
    try {
      await _credentials.write(credentials);
    } catch (_) {
      // The SQLite mirror still allows unlock; sync/setup can retry later.
    }
  }

  AppSettings _toDomain(AppSetting? row) {
    if (row == null) return AppSettings.defaults();

    return AppSettings(
      pinConfigured: row.pinHash != null,
      recoveryConfigured: row.recoveryCodeHash != null,
      biometricEnabled: row.biometricEnabled,
      language: row.language,
      themeMode: row.themeMode,
      ownerPhone: row.ownerPhone,
      failedAttempts: row.failedAttempts,
      lockUntil: row.lockUntil,
      accountPhone: row.accountPhone,
      ownerName: row.ownerName,
      fieldName: row.fieldName,
      publicId: row.publicId,
      onlineBookingEnabled: row.onlineBookingEnabled,
      onlineBookingPrice: row.onlineBookingPrice,
      paymentAccountName: row.paymentAccountName,
      paymentAccountPhone: row.paymentAccountPhone,
      paymentQrImage: row.paymentQrImage,
      paymentInstructions: row.paymentInstructions,
      subscriptionPlan: row.subscriptionPlan,
      subscriptionMonths: row.subscriptionMonths,
      subscriptionExpiresAt: row.subscriptionExpiresAt,
      accessMode: row.accessMode,
    );
  }

  Future<AppSetting?> _row() {
    final query = _db.select(_db.settings)
      ..where((table) => table.id.equals(_settingsId));
    return query.getSingleOrNull();
  }

  Future<AppSetting> _ensureRow() async {
    final existing = await _row();
    if (existing != null) return existing;

    final now = _clock().toUtc();
    final row = AppSetting(
      id: _settingsId,
      biometricEnabled: false,
      failedAttempts: 0,
      currency: 'MMK',
      slotMinutes: 60,
      language: 'my',
      themeMode: 'system',
      onlineBookingEnabled: false,
      schemaVersion: 1,
      updatedAt: now,
    );
    await _db.into(_db.settings).insert(row);
    return row;
  }

  Future<void> _saveRow(AppSetting row) {
    return _db.into(_db.settings).insertOnConflictUpdate(row);
  }

  /// Queues non-credential settings changes (e.g. owner phone) for the server.
  Future<void> _enqueueSettings(Map<String, dynamic> changes) {
    final now = _clock().toUtc();
    return _db
        .into(_db.syncOutbox)
        .insert(
          SyncOutboxCompanion.insert(
            entity: 'settings',
            entityId: _settingsId,
            op: 'update',
            payload: jsonEncode(changes),
            createdAt: now,
          ),
        );
  }
}
