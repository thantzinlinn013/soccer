import 'billing.dart';

enum OwnerAccess {
  active('active'),
  expired('expired'),
  suspended('suspended');

  const OwnerAccess(this.value);

  final String value;

  static OwnerAccess fromValue(String? value) {
    return OwnerAccess.values.firstWhere(
      (access) => access.value == value,
      orElse: () => OwnerAccess.active,
    );
  }
}

/// Owner account profile returned by the platform API.
class OwnerProfile {
  const OwnerProfile({
    required this.id,
    required this.phone,
    required this.ownerName,
    required this.fieldName,
    required this.publicId,
    required this.status,
    required this.plan,
    this.planMonths = 0,
    required this.planExpiresAt,
    this.location,
    required this.access,
    required this.trial,
  });

  factory OwnerProfile.fromJson(Map<String, dynamic> json) {
    return OwnerProfile(
      id: json['id'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      ownerName: json['ownerName'] as String? ?? '',
      fieldName: json['fieldName'] as String? ?? '',
      publicId: json['publicId'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
      plan: json['plan'] as String? ?? 'trial',
      planMonths: (json['planMonths'] as num?)?.toInt() ?? 0,
      planExpiresAt:
          DateTime.tryParse(json['planExpiresAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
      location: json['location'] is Map<String, dynamic>
          ? PricingLocation.fromJson(json['location'] as Map<String, dynamic>)
          : null,
      access: OwnerAccess.fromValue(json['access'] as String?),
      trial: json['trial'] as bool? ?? (json['plan'] == 'trial'),
    );
  }

  final String id;
  final String phone;
  final String ownerName;
  final String fieldName;
  final String publicId;
  final String status;

  /// `trial` | legacy `monthly` / `yearly` | configured plan id.
  final String plan;

  /// Paid plan duration in months (0 for trial).
  final int planMonths;
  final DateTime planExpiresAt;

  /// Admin-assigned pricing location resolved live from platform settings.
  final PricingLocation? location;
  final OwnerAccess access;
  final bool trial;

  bool get isActive => access == OwnerAccess.active;

  /// Owners can submit payments only when assigned to a location whose
  /// monthly fee has been configured (> 0).
  bool get pricingConfigured =>
      location != null && location!.hasConfiguredPrice;
}
