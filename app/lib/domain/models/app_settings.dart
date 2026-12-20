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
    this.accountPhone,
    this.ownerName,
    this.fieldName,
    this.publicId,
    this.subscriptionPlan,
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

  /// Linked owner account; `null` until registration/login.
  final String? accountPhone;
  final String? ownerName;
  final String? fieldName;

  /// Per-owner slug used by the public schedule URL.
  final String? publicId;

  /// `trial` | `monthly` | `yearly`.
  final String? subscriptionPlan;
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
    Object? ownerPhone = _unset,
    int? failedAttempts,
    Object? lockUntil = _unset,
    Object? accountPhone = _unset,
    Object? ownerName = _unset,
    Object? fieldName = _unset,
    Object? publicId = _unset,
    Object? subscriptionPlan = _unset,
    Object? subscriptionExpiresAt = _unset,
    Object? accessMode = _unset,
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
