/// Subscription pricing and manual transfer details shown to owners.
class PlatformInfo {
  const PlatformInfo({
    required this.monthlyPrice,
    required this.yearlyPrice,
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
    return PlatformInfo(
      monthlyPrice: (json['monthlyPrice'] as num?)?.toInt() ?? 0,
      yearlyPrice: (json['yearlyPrice'] as num?)?.toInt() ?? 0,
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

  final int monthlyPrice;
  final int yearlyPrice;
  final String kbzpayName;
  final String kbzpayPhone;
  final String wavepayName;
  final String wavepayPhone;
  final String bankName;
  final String bankAccountName;
  final String bankAccountNumber;
  final String instructions;

  bool get pricingConfigured => monthlyPrice > 0 || yearlyPrice > 0;

  int priceFor(String plan) => plan == 'yearly' ? yearlyPrice : monthlyPrice;
}

class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.ownerId,
    required this.plan,
    required this.amount,
    required this.method,
    required this.senderPhone,
    this.reference,
    this.note,
    required this.status,
    this.reviewNote,
    this.reviewedAt,
    required this.createdAt,
  });

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      id: json['id'] as String? ?? '',
      ownerId: json['ownerId'] as String? ?? '',
      plan: json['plan'] as String? ?? 'monthly',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      method: json['method'] as String? ?? 'kbzpay',
      senderPhone: json['senderPhone'] as String? ?? '',
      reference: json['reference'] as String?,
      note: json['note'] as String?,
      status: json['status'] as String? ?? 'pending',
      reviewNote: json['reviewNote'] as String?,
      reviewedAt: DateTime.tryParse(json['reviewedAt'] as String? ?? '')
          ?.toUtc(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
    );
  }

  final String id;
  final String ownerId;

  /// `monthly` | `yearly`.
  final String plan;
  final int amount;

  /// `kbzpay` | `wavepay` | `bank`.
  final String method;
  final String senderPhone;
  final String? reference;
  final String? note;

  /// `pending` | `approved` | `rejected`.
  final String status;
  final String? reviewNote;
  final DateTime? reviewedAt;
  final DateTime createdAt;
}
