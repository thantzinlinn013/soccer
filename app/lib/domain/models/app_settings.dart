/// Locally stored app settings (singleton row).
class AppSettings {
  const AppSettings({
    required this.pinConfigured,
    required this.recoveryConfigured,
    required this.biometricEnabled,
    required this.language,
    required this.failedAttempts,
    this.ownerPhone,
    this.lockUntil,
  });

  factory AppSettings.defaults() {
    return const AppSettings(
      pinConfigured: false,
      recoveryConfigured: false,
      biometricEnabled: false,
      language: 'my',
      failedAttempts: 0,
    );
  }

  final bool pinConfigured;
  final bool recoveryConfigured;
  final bool biometricEnabled;

  /// `my` | `en`.
  final String language;

  /// Owner contact number shown on the public schedule page.
  final String? ownerPhone;
  final int failedAttempts;
  final DateTime? lockUntil;

  bool get isLocked =>
      lockUntil != null && lockUntil!.isAfter(DateTime.now().toUtc());

  AppSettings copyWith({
    bool? pinConfigured,
    bool? recoveryConfigured,
    bool? biometricEnabled,
    String? language,
    Object? ownerPhone = _unset,
    int? failedAttempts,
    Object? lockUntil = _unset,
  }) {
    return AppSettings(
      pinConfigured: pinConfigured ?? this.pinConfigured,
      recoveryConfigured: recoveryConfigured ?? this.recoveryConfigured,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      language: language ?? this.language,
      ownerPhone: identical(ownerPhone, _unset)
          ? this.ownerPhone
          : ownerPhone as String?,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockUntil: identical(lockUntil, _unset)
          ? this.lockUntil
          : lockUntil as DateTime?,
    );
  }
}

const Object _unset = Object();
