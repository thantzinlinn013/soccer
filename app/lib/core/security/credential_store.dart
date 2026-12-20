import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keychain/Keystore-backed copy of the PIN + recovery hashes.
///
/// The SQLite `settings` row keeps a mirror for server provisioning (Phase 5).
class PinCredentials {
  const PinCredentials({
    required this.pinHash,
    required this.pinSalt,
    required this.recoveryHash,
    required this.recoverySalt,
    required this.recoveryCreatedAt,
  });

  final String pinHash;
  final String pinSalt;
  final String recoveryHash;
  final String recoverySalt;
  final DateTime recoveryCreatedAt;

  Map<String, dynamic> toJson() => {
    'pinHash': pinHash,
    'pinSalt': pinSalt,
    'recoveryHash': recoveryHash,
    'recoverySalt': recoverySalt,
    'recoveryCreatedAt': recoveryCreatedAt.toUtc().toIso8601String(),
  };

  factory PinCredentials.fromJson(Map<String, dynamic> json) {
    return PinCredentials(
      pinHash: json['pinHash'] as String,
      pinSalt: json['pinSalt'] as String,
      recoveryHash: json['recoveryHash'] as String,
      recoverySalt: json['recoverySalt'] as String,
      recoveryCreatedAt:
          DateTime.tryParse(json['recoveryCreatedAt'] as String? ?? '')
              ?.toUtc() ??
          DateTime.now().toUtc(),
    );
  }
}

abstract class CredentialStore {
  Future<PinCredentials?> read();
  Future<void> write(PinCredentials credentials);
  Future<void> clear();
}

class FlutterCredentialStore implements CredentialStore {
  FlutterCredentialStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'pin_credentials_v1';

  final FlutterSecureStorage _storage;

  @override
  Future<PinCredentials?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return null;

    try {
      return PinCredentials.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> write(PinCredentials credentials) {
    return _storage.write(key: _key, value: jsonEncode(credentials.toJson()));
  }

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Test/support fallback when the platform channel is unavailable.
class InMemoryCredentialStore implements CredentialStore {
  PinCredentials? _credentials;

  @override
  Future<PinCredentials?> read() async => _credentials;

  @override
  Future<void> write(PinCredentials credentials) async {
    _credentials = credentials;
  }

  @override
  Future<void> clear() async {
    _credentials = null;
  }
}
