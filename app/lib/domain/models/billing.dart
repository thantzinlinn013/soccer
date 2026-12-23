/// One plan duration + price configured by the platform admin.
class PlatformPlan {
  const PlatformPlan({
    required this.id,
    required this.durationMonths,
    required this.price,
  });

  factory PlatformPlan.fromJson(Map<String, dynamic> json) {
    return PlatformPlan(
      id: json['id'] as String? ?? '',
      durationMonths: (json['durationMonths'] as num?)?.toInt() ?? 1,
      price: (json['price'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final int durationMonths;
  final int price;
}

/// Subscription pricing and manual transfer details shown to owners.
class PlatformInfo {
  const PlatformInfo({
    required this.monthlyPrice,
    required this.yearlyPrice,
    this.plans = const [],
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
    final monthlyPrice = (json['monthlyPrice'] as num?)?.toInt() ?? 0;
    final yearlyPrice = (json['yearlyPrice'] as num?)?.toInt() ?? 0;
    var plans =
        (json['plans'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(PlatformPlan.fromJson)
            .where((plan) => plan.price > 0 && plan.durationMonths > 0)
            .toList()
          ..sort(
            (left, right) =>
                left.durationMonths.compareTo(right.durationMonths),
          );
    if (plans.isEmpty) {
      // Backward compatibility with older servers exposing only two prices.
      if (monthlyPrice > 0) {
        plans = [
          PlatformPlan(id: 'monthly', durationMonths: 1, price: monthlyPrice),
        ];
      }
      if (yearlyPrice > 0) {
        plans = [
          ...plans,
          PlatformPlan(id: 'yearly', durationMonths: 12, price: yearlyPrice),
        ];
      }
    }
    return PlatformInfo(
      monthlyPrice: monthlyPrice,
      yearlyPrice: yearlyPrice,
      plans: plans,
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
  final List<PlatformPlan> plans;
  final String kbzpayName;
  final String kbzpayPhone;
  final String wavepayName;
  final String wavepayPhone;
  final String bankName;
  final String bankAccountName;
  final String bankAccountNumber;
  final String instructions;

  /// Configured plans, falling back to the two legacy prices when a caller
  /// constructed [PlatformInfo] without explicit [plans].
  List<PlatformPlan> get effectivePlans {
    if (plans.isNotEmpty) return plans;
    final fallback = <PlatformPlan>[];
    if (monthlyPrice > 0) {
      fallback.add(
        PlatformPlan(id: 'monthly', durationMonths: 1, price: monthlyPrice),
      );
    }
    if (yearlyPrice > 0) {
      fallback.add(
        PlatformPlan(id: 'yearly', durationMonths: 12, price: yearlyPrice),
      );
    }
    return fallback;
  }

  bool get pricingConfigured => effectivePlans.isNotEmpty;

  int priceFor(String plan) {
    for (final item in effectivePlans) {
      if (item.id == plan) return item.price;
    }
    return plan == 'yearly' ? yearlyPrice : monthlyPrice;
  }

  int? monthsFor(String plan) {
    for (final item in effectivePlans) {
      if (item.id == plan) return item.durationMonths;
    }
    return plan == 'yearly'
        ? 12
        : plan == 'monthly'
        ? 1
        : null;
  }

  /// Per-month price for owner-entered custom months (the 1-month plan price).
  int get customMonthlyRate {
    for (final plan in effectivePlans) {
      if (plan.durationMonths == 1 && plan.price > 0) return plan.price;
    }
    return monthlyPrice > 0 ? monthlyPrice : 0;
  }

  /// Amount due for a custom duration, calculated server-side the same way.
  int priceForCustomMonths(int months) => customMonthlyRate * months;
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

  /// `monthly` | `yearly` | configured plan id.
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
