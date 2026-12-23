import 'package:soccer/core/security/token_store.dart';
import 'package:soccer/data/remote/api_client.dart';
import 'package:soccer/domain/models/billing.dart';
import 'package:soccer/domain/models/owner_profile.dart';

OwnerProfile testProfile({
  String id = 'owner-1',
  String phone = '09111111111',
  String ownerName = 'Owner',
  String fieldName = 'Field',
  String publicId = 'abc123def0',
  String status = 'active',
  String plan = 'trial',
  DateTime? planExpiresAt,
  OwnerAccess access = OwnerAccess.active,
}) {
  return OwnerProfile(
    id: id,
    phone: phone,
    ownerName: ownerName,
    fieldName: fieldName,
    publicId: publicId,
    status: status,
    plan: plan,
    planExpiresAt:
        planExpiresAt ?? DateTime.now().toUtc().add(const Duration(days: 30)),
    access: access,
    trial: plan == 'trial',
  );
}

/// In-memory [SyncApi] used by repository, engine, controller and auth tests.
class FakeSyncApi implements SyncApi {
  FakeSyncApi({OwnerProfile? profile}) : profile = profile ?? testProfile();

  AuthToken session = AuthToken(
    token: 'token',
    expiresAt: DateTime.now().toUtc().add(const Duration(days: 30)),
  );

  OwnerProfile profile;
  ApiException? profileError;
  ApiException? loginError;
  ApiException? registerError;
  ApiException? updateAccountError;
  PlatformInfo platform = const PlatformInfo(
    monthlyPrice: 30000,
    yearlyPrice: 300000,
    kbzpayName: 'Owner Name',
    kbzpayPhone: '09123456789',
    wavepayName: '',
    wavepayPhone: '',
    bankName: '',
    bankAccountName: '',
    bankAccountNumber: '',
    instructions: 'Transfer and submit.',
  );
  final List<PaymentRecord> payments = [];

  int registerCalls = 0;
  int loginCalls = 0;
  int logoutCalls = 0;
  int fetchProfileCalls = 0;
  int updateAccountCalls = 0;
  int fetchPlatformCalls = 0;
  int submitPaymentCalls = 0;
  int deletePaymentCalls = 0;

  final List<List<Map<String, dynamic>>> pushes = [];
  final List<Map<String, dynamic>> settings = [];
  final List<Map<String, dynamic>> submittedPayments = [];
  final List<String> deletedPayments = [];

  PullResult pullResult = const PullResult(changes: [], hasMore: false);
  PushResult Function(List<Map<String, dynamic>> changes)? onPush;
  ApiException? pushError;

  @override
  Future<OwnerProfile> register({
    required String ownerName,
    required String fieldName,
    required String phone,
    required String password,
  }) async {
    registerCalls += 1;
    if (registerError != null) throw registerError!;
    profile = testProfile(
      phone: phone,
      ownerName: ownerName,
      fieldName: fieldName,
    );
    return profile;
  }

  @override
  Future<OwnerProfile> login({
    required String phone,
    required String password,
  }) async {
    loginCalls += 1;
    if (loginError != null) throw loginError!;
    return profile;
  }

  @override
  Future<AuthToken> refresh() async => session;

  @override
  Future<void> logout() async {
    logoutCalls += 1;
  }

  @override
  Future<OwnerProfile> fetchProfile() async {
    fetchProfileCalls += 1;
    if (profileError != null) throw profileError!;
    return profile;
  }

  @override
  Future<OwnerProfile> updateAccount({
    required String ownerName,
    required String phone,
  }) async {
    updateAccountCalls += 1;
    if (updateAccountError != null) throw updateAccountError!;
    profile = OwnerProfile(
      id: profile.id,
      phone: phone,
      ownerName: ownerName,
      fieldName: profile.fieldName,
      publicId: profile.publicId,
      status: profile.status,
      plan: profile.plan,
      planMonths: profile.planMonths,
      planExpiresAt: profile.planExpiresAt,
      access: profile.access,
      trial: profile.trial,
    );
    return profile;
  }

  @override
  Future<PlatformInfo> fetchPlatformInfo() async {
    fetchPlatformCalls += 1;
    return platform;
  }

  @override
  Future<PaymentRecord> submitPayment({
    required String plan,
    int? durationMonths,
    required String method,
    required String senderPhone,
    required String senderName,
    String? reference,
    String? note,
  }) async {
    submitPaymentCalls += 1;
    if (payments.any((payment) => payment.status == 'pending')) {
      throw ApiException(
        409,
        'PAYMENT_PENDING_EXISTS',
        'A payment notice is already waiting for review',
      );
    }
    submittedPayments.add({
      'plan': plan,
      'durationMonths': durationMonths,
      'method': method,
      'senderPhone': senderPhone,
      'senderName': senderName,
      'reference': reference,
      'note': note,
    });
    final isCustom = plan == 'custom';
    final months = isCustom
        ? (durationMonths ?? 1)
        : (platform.monthsFor(plan) ?? 1);
    final amount = isCustom
        ? platform.priceForCustomMonths(months)
        : platform.priceFor(plan);
    final payment = PaymentRecord(
      id: 'payment-${payments.length + 1}',
      ownerId: profile.id,
      plan: isCustom ? 'custom-${months}m' : plan,
      amount: amount,
      method: method,
      senderPhone: senderPhone,
      senderName: senderName,
      durationMonths: months,
      reference: reference,
      note: note,
      status: 'pending',
      createdAt: DateTime.now().toUtc(),
    );
    payments.insert(0, payment);
    return payment;
  }

  @override
  Future<List<PaymentRecord>> fetchPayments() async => List.of(payments);

  @override
  Future<void> deletePayment(String id) async {
    deletePaymentCalls += 1;
    final index = payments.indexWhere((payment) => payment.id == id);
    if (index < 0) {
      throw ApiException(404, 'NOT_FOUND', 'Payment not found');
    }
    if (payments[index].status == 'pending') {
      throw ApiException(
        409,
        'PAYMENT_REVIEW_PENDING',
        'A payment notice cannot be deleted until it is reviewed',
      );
    }
    payments.removeAt(index);
    deletedPayments.add(id);
  }

  @override
  Future<void> applySettings(Map<String, dynamic> payload) async {
    settings.add(payload);
  }

  @override
  Future<PushResult> push({
    required String deviceId,
    required List<Map<String, dynamic>> changes,
  }) async {
    if (pushError != null) throw pushError!;
    pushes.add(changes);
    if (onPush != null) return onPush!(changes);
    return PushResult(
      results: [
        for (final change in changes)
          PushItemResult(
            collection: change['collection'] as String,
            id: change['id'] as String,
            ok: true,
            status: 'applied',
          ),
      ],
    );
  }

  @override
  Future<PullResult> pull({required String deviceId, String? since}) async {
    return pullResult;
  }
}
