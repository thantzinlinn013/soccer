/// A pricing location configured by the platform admin:
/// Region/State + Township and its live monthly fee.
class PricingLocation {
  const PricingLocation({
    required this.id,
    required this.region,
    required this.township,
    required this.monthlyPrice,
  });

  factory PricingLocation.fromJson(Map<String, dynamic> json) {
    return PricingLocation(
      id: json['id'] as String? ?? '',
      region: json['region'] as String? ?? '',
      township: json['township'] as String? ?? '',
      monthlyPrice: (json['monthlyPrice'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String region;
  final String township;

  /// 0 means the admin has not set a fee yet (payments are blocked).
  final int monthlyPrice;

  String get displayName => '$region · $township';

  bool get hasConfiguredPrice => monthlyPrice > 0;
}

/// Platform transfer details and the public location price catalog.
class PlatformInfo {
  const PlatformInfo({
    this.locations = const [],
    this.adminContactPhone = '',
    this.adminTelegramUrl = '',
    this.adminContactNote = '',
    required this.kbzpayName,
    required this.kbzpayPhone,
    required this.wavepayName,
    required this.wavepayPhone,
    required this.bankName,
    required this.bankAccountName,
    required this.bankAccountNumber,
    required this.instructions,
  });

  factory PlatformInfo.fromJson(Map<String, dynamic> json) {
    final locations =
        (json['locations'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(PricingLocation.fromJson)
            .where((location) => location.id.isNotEmpty)
            .toList()
          ..sort((left, right) {
            final byRegion = left.region.compareTo(right.region);
            return byRegion != 0
                ? byRegion
                : left.township.compareTo(right.township);
          });
    return PlatformInfo(
      locations: locations,
      adminContactPhone: json['adminContactPhone'] as String? ?? '',
      adminTelegramUrl: json['adminTelegramUrl'] as String? ?? '',
      adminContactNote: json['adminContactNote'] as String? ?? '',
      kbzpayName: json['kbzpayName'] as String? ?? '',
      kbzpayPhone: json['kbzpayPhone'] as String? ?? '',
      wavepayName: json['wavepayName'] as String? ?? '',
      wavepayPhone: json['wavepayPhone'] as String? ?? '',
      bankName: json['bankName'] as String? ?? '',
      bankAccountName: json['bankAccountName'] as String? ?? '',
      bankAccountNumber: json['bankAccountNumber'] as String? ?? '',
      instructions: json['instructions'] as String? ?? '',
    );
  }

  final List<PricingLocation> locations;
  final String adminContactPhone;
  final String adminTelegramUrl;
  final String adminContactNote;
  final String kbzpayName;
  final String kbzpayPhone;
  final String wavepayName;
  final String wavepayPhone;
  final String bankName;
  final String bankAccountName;
  final String bankAccountNumber;
  final String instructions;

  bool get hasAdminTelegram => adminTelegramUri != null;

  bool get hasAdminPhone => adminPhoneUri != null;

  /// Accepts a full https://t.me/... link, `@username`, or a bare username.
  Uri? get adminTelegramUri {
    final raw = adminTelegramUrl.trim();
    if (raw.isEmpty) return null;
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      final uri = Uri.tryParse(raw);
      return uri != null && uri.host.isNotEmpty ? uri : null;
    }
    final handle = raw.replaceFirst(RegExp(r'^@+'), '').trim();
    if (handle.isEmpty) return null;
    return Uri.https('t.me', '/$handle');
  }

  /// `tel:` URI that keeps a leading `+` and digits only.
  Uri? get adminPhoneUri {
    final raw = adminContactPhone.trim();
    if (raw.isEmpty) return null;
    final digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.replaceAll('+', '').length < 6) return null;
    return Uri(scheme: 'tel', path: digits);
  }
}

class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.ownerId,
    required this.plan,
    this.durationMonths = 0,
    required this.amount,
    required this.method,
    required this.senderPhone,
    this.senderName = '',
    this.reference,
    this.note,
    required this.status,
    this.reviewNote,
    this.reviewedAt,
    this.deletedByOwnerAt,
    required this.createdAt,
  });

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      id: json['id'] as String? ?? '',
      ownerId: json['ownerId'] as String? ?? '',
      plan: json['plan'] as String? ?? 'monthly',
      durationMonths: (json['durationMonths'] as num?)?.toInt() ?? 0,
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      method: json['method'] as String? ?? 'kbzpay',
      senderPhone: json['senderPhone'] as String? ?? '',
      senderName: json['senderName'] as String? ?? '',
      reference: json['reference'] as String?,
      note: json['note'] as String?,
      status: json['status'] as String? ?? 'pending',
      reviewNote: json['reviewNote'] as String?,
      reviewedAt: DateTime.tryParse(json['reviewedAt'] as String? ?? '')
          ?.toUtc(),
      deletedByOwnerAt: DateTime.tryParse(
        json['deletedByOwnerAt'] as String? ?? '',
      )?.toUtc(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
    );
  }

  final String id;
  final String ownerId;

  /// `monthly` | `yearly` | `custom-<N>m`.
  final String plan;
  final int durationMonths;
  final int amount;

  /// `kbzpay` | `wavepay` | `bank`.
  final String method;
  final String senderPhone;
  final String senderName;
  final String? reference;
  final String? note;

  /// `pending` | `approved` | `rejected`.
  final String status;
  final String? reviewNote;
  final DateTime? reviewedAt;
  final DateTime? deletedByOwnerAt;
  final DateTime createdAt;
}
