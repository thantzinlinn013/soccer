import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/auth_repository.dart';
import '../../providers.dart';

enum AuthStatus { loading, needsSetup, awaitingRecoveryAck, locked, unlocked }

class BiometricAuthFailedException implements Exception {}

class AuthState {
  const AuthState({
    required this.status,
    this.recoveryCode,
    this.remainingAttempts,
    this.lockUntil,
    this.biometricAvailable = false,
    this.biometricEnabled = false,
  });

  factory AuthState.loading() => const AuthState(status: AuthStatus.loading);

  final AuthStatus status;

  /// Shown once after setup / PIN reset / PIN change.
  final String? recoveryCode;
  final int? remainingAttempts;
  final DateTime? lockUntil;
  final bool biometricAvailable;
  final bool biometricEnabled;

  AuthState copyWith({
    AuthStatus? status,
    Object? recoveryCode = _unset,
    Object? remainingAttempts = _unset,
    Object? lockUntil = _unset,
    bool? biometricAvailable,
    bool? biometricEnabled,
  }) {
    return AuthState(
      status: status ?? this.status,
      recoveryCode: identical(recoveryCode, _unset)
          ? this.recoveryCode
          : recoveryCode as String?,
      remainingAttempts: identical(remainingAttempts, _unset)
          ? this.remainingAttempts
          : remainingAttempts as int?,
      lockUntil: identical(lockUntil, _unset)
          ? this.lockUntil
          : lockUntil as DateTime?,
      biometricAvailable: biometricAvailable ?? this.biometricAvailable,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }
}

const Object _unset = Object();

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(_init);
    return AuthState.loading();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> _init() async {
    try {
      final settings = await _repository.getSettings();
      final biometricAvailable = await _repository.isBiometricAvailable();
      state = AuthState(
        status: settings.pinConfigured
            ? AuthStatus.locked
            : AuthStatus.needsSetup,
        lockUntil: settings.lockUntil,
        biometricAvailable: biometricAvailable,
        biometricEnabled: settings.biometricEnabled,
      );
    } catch (_) {
      state = const AuthState(status: AuthStatus.needsSetup);
    }
  }

  /// Creates the PIN and moves to the one-time recovery-code screen.
  Future<void> setupPin(String pin) async {
    final recoveryCode = await _repository.setupPin(pin);
    final settings = await _repository.getSettings();
    state = state.copyWith(
      status: AuthStatus.awaitingRecoveryAck,
      recoveryCode: recoveryCode,
      biometricEnabled: settings.biometricEnabled,
    );
    unawaited(_connectSync(pin));
  }

  void acknowledgeRecoveryCode() {
    state = state.copyWith(
      status: AuthStatus.unlocked,
      recoveryCode: null,
      remainingAttempts: null,
      lockUntil: null,
    );
  }

  Future<UnlockResult> unlock(String pin) async {
    final result = await _repository.unlock(pin);

    switch (result) {
      case UnlockSuccess():
        state = state.copyWith(
          status: AuthStatus.unlocked,
          remainingAttempts: null,
          lockUntil: null,
        );
        unawaited(_connectSync(pin));
      case UnlockWrongPin(:final remainingAttempts):
        state = state.copyWith(
          remainingAttempts: remainingAttempts,
          lockUntil: null,
        );
      case UnlockLocked(:final until):
        state = state.copyWith(remainingAttempts: 0, lockUntil: until);
    }

    return result;
  }

  Future<bool> unlockWithBiometric(String reason) async {
    if (!state.biometricEnabled || !state.biometricAvailable) return false;

    final authenticated = await ref
        .read(biometricServiceProvider)
        .authenticate(reason: reason);
    if (authenticated) {
      state = state.copyWith(
        status: AuthStatus.unlocked,
        remainingAttempts: null,
        lockUntil: null,
      );
      unawaited(ref.read(syncControllerProvider.notifier).syncNow());
    }
    return authenticated;
  }

  /// Returns the new recovery code.
  Future<String> resetPinWithRecovery({
    required String recoveryCode,
    required String newPin,
  }) async {
    final newCode = await _repository.resetPinWithRecovery(
      recoveryCode: recoveryCode,
      newPin: newPin,
    );
    state = state.copyWith(
      status: AuthStatus.awaitingRecoveryAck,
      recoveryCode: newCode,
      remainingAttempts: null,
      lockUntil: null,
    );
    unawaited(_connectSync(newPin));
    return newCode;
  }

  /// Returns the new recovery code and switches to the one-time code screen.
  Future<String> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    final newCode = await _repository.changePin(
      currentPin: currentPin,
      newPin: newPin,
    );
    state = state.copyWith(
      status: AuthStatus.awaitingRecoveryAck,
      recoveryCode: newCode,
      remainingAttempts: null,
      lockUntil: null,
    );
    unawaited(_connectSync(newPin));
    return newCode;
  }

  Future<void> setBiometricEnabled({
    required bool enabled,
    required String reason,
  }) async {
    if (enabled) {
      final authenticated = await ref
          .read(biometricServiceProvider)
          .authenticate(reason: reason);
      if (!authenticated) throw BiometricAuthFailedException();
    }

    await _repository.setBiometricEnabled(enabled);
    state = state.copyWith(biometricEnabled: enabled);
  }

  Future<void> setLanguage(String language) =>
      _repository.setLanguage(language);

  Future<void> setOwnerPhone(String? phone) =>
      _repository.setOwnerPhone(phone);

  void lock() {
    if (!state.biometricAvailable && state.status == AuthStatus.needsSetup) {
      return;
    }
    state = state.copyWith(status: AuthStatus.locked);
  }

  Future<void> _connectSync(String pin) async {
    try {
      await ref.read(syncControllerProvider.notifier).connect(pin);
    } catch (_) {
      // Sync is best-effort; the local app keeps working offline.
    }
  }
}
