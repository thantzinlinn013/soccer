/// Locally stored app settings (singleton row).
class AppSettings {
  const AppSettings({
    required this.pinConfigured,
    required this.recoveryConfigured,
    required this.biometricEnabled,
    required this.language,
    required this.failedAttempts,
    this.themeMode = 'system',
    this.ownerPhone,
    this.lockUntil,
    this.accountPhone,
    this.ownerName,
    this.fieldName,
    this.publicId,
    this.subscriptionPlan,
    this.subscriptionMonths,
    this.subscriptionExpiresAt,
    this.accessMode,
  });

  factory AppSettings.defaults() {
    return const AppSettings(
      pinConfigured: false,
      recoveryConfigured: false,
      biometricEnabled: false,
      language: 'my',
      failedAttempts: 0,
      themeMode: 'system',
    );
  }

  final bool pinConfigured;
  final bool recoveryConfigured;
  final bool biometricEnabled;

  /// `my` | `en`.
  final String language;

  /// `system` | `light` | `dark`.
  final String themeMode;

  /// Owner contact number shown on the public schedule page.
  final String? ownerPhone;
  final int failedAttempts;
  final DateTime? lockUntil;

  /// Linked owner account; `null` until registration/login.
  final String? accountPhone;
  final String? ownerName;
  final String? fieldName;

  /// Per-owner slug used by the public schedule URL.
  final String? publicId;

  /// `trial` | legacy `monthly` / `yearly` | configured plan id.
  final String? subscriptionPlan;

  /// Duration of the current paid plan in months (0/null for trial).
  final int? subscriptionMonths;
  final DateTime? subscriptionExpiresAt;

  /// `active` | `expired` | `suspended`.
  final String? accessMode;

  bool get hasAccount => accountPhone != null && accountPhone!.isNotEmpty;

  bool get isSuspended => accessMode == 'suspended';

  bool get isExpired =>
      accessMode == 'expired' ||
      (accessMode == 'active' &&
          subscriptionExpiresAt != null &&
          !subscriptionExpiresAt!.isAfter(DateTime.now().toUtc()));

  /// Expired or suspended accounts are view-only until renewed.
  bool get isReadOnly => isSuspended || isExpired;

  bool get isLocked =>
      lockUntil != null && lockUntil!.isAfter(DateTime.now().toUtc());

  AppSettings copyWith({
    bool? pinConfigured,
    bool? recoveryConfigured,
    bool? biometricEnabled,
    String? language,
    String? themeMode,
    Object? ownerPhone = _unset,
    int? failedAttempts,
    Object? lockUntil = _unset,
    Object? accountPhone = _unset,
    Object? ownerName = _unset,
    Object? fieldName = _unset,
    Object? publicId = _unset,
    Object? subscriptionPlan = _unset,
    Object? subscriptionMonths = _unset,
    Object? subscriptionExpiresAt = _unset,
    Object? accessMode = _unset,
  }) {
    return AppSettings(
      pinConfigured: pinConfigured ?? this.pinConfigured,
      recoveryConfigured: recoveryConfigured ?? this.recoveryConfigured,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      ownerPhone: identical(ownerPhone, _unset)
          ? this.ownerPhone
          : ownerPhone as String?,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockUntil: identical(lockUntil, _unset)
          ? this.lockUntil
          : lockUntil as DateTime?,
      accountPhone: identical(accountPhone, _unset)
          ? this.accountPhone
          : accountPhone as String?,
      ownerName: identical(ownerName, _unset)
          ? this.ownerName
          : ownerName as String?,
      fieldName: identical(fieldName, _unset)
          ? this.fieldName
          : fieldName as String?,
      publicId: identical(publicId, _unset)
          ? this.publicId
          : publicId as String?,
      subscriptionPlan: identical(subscriptionPlan, _unset)
          ? this.subscriptionPlan
          : subscriptionPlan as String?,
      subscriptionMonths: identical(subscriptionMonths, _unset)
          ? this.subscriptionMonths
          : subscriptionMonths as int?,
      subscriptionExpiresAt: identical(subscriptionExpiresAt, _unset)
          ? this.subscriptionExpiresAt
          : subscriptionExpiresAt as DateTime?,
      accessMode: identical(accessMode, _unset)
          ? this.accessMode
          : accessMode as String?,
    );
  }
}

const Object _unset = Object();
