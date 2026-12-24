import 'package:soccer/core/security/token_store.dart';
import 'package:soccer/data/remote/api_client.dart';
import 'package:soccer/domain/models/billing.dart';
import 'package:soccer/domain/models/online_booking.dart';
import 'package:soccer/domain/models/owner_profile.dart';
import 'package:soccer/domain/models/support_message.dart';

OwnerProfile testProfile({
  String id = 'owner-1',
  String phone = '09111111111',
  String ownerName = 'Owner',
  String fieldName = 'Field',
  String publicId = 'abc123def0',
  String status = 'active',
  String plan = 'trial',
  DateTime? planExpiresAt,
  PricingLocation? location = const PricingLocation(
    id: 'yangon-hlaing',
    region: 'Yangon Region',
    township: 'Hlaing',
    monthlyPrice: 30000,
  ),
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
    location: location,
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
    locations: [
      PricingLocation(
        id: 'yangon-hlaing',
        region: 'Yangon Region',
        township: 'Hlaing',
        monthlyPrice: 30000,
      ),
    ],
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
  Map<String, dynamic> remoteSettings = {};
  final List<OnlineBooking> onlineBookings = [];
  final List<OnlineBooking> onlineBookingNotices = [];
  int fetchSettingsCalls = 0;
  int fetchOnlineBookingsCalls = 0;
  int approveOnlineBookingCalls = 0;
  int rejectOnlineBookingCalls = 0;
  int deleteOnlineBookingCalls = 0;
  int fetchOnlineBookingNoticesCalls = 0;
  ApiException? fetchSettingsError;
  ApiException? onlineBookingsError;
  ApiException? reviewError;
  ApiException? deleteOnlineBookingError;

  final List<SupportMessage> supportMessages = [];
  int fetchSupportMessagesCalls = 0;
  int fetchSupportUnreadCalls = 0;
  int sendSupportMessageCalls = 0;
  int supportUnread = 0;
  ApiException? supportError;
  ApiException? supportSendError;
  final List<Map<String, String>> registeredPushTokens = [];
  final List<String> unregisteredPushTokens = [];
  int registerPushTokenCalls = 0;
  int unregisterPushTokenCalls = 0;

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
      location: profile.location,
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
    final location = profile.location;
    final rate = location?.monthlyPrice ?? 0;
    if (location == null || rate <= 0) {
      throw ApiException(
        409,
        'PRICING_NOT_SET',
        'Subscription pricing is not configured for your location. Please contact admin.',
      );
    }
    final isCustom = plan == 'custom';
    final months = isCustom
        ? (durationMonths ?? 1)
        : (plan == 'yearly' ? 12 : 1);
    final amount = rate * months;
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
  Future<List<SupportMessage>> fetchSupportMessages() async {
    fetchSupportMessagesCalls += 1;
    if (supportError != null) throw supportError!;
    supportUnread = 0;
    return List.of(supportMessages);
  }

  @override
  Future<int> fetchSupportUnread() async {
    fetchSupportUnreadCalls += 1;
    if (supportError != null) throw supportError!;
    return supportUnread;
  }

  @override
  Future<SupportMessage> sendSupportMessage(String body) async {
    sendSupportMessageCalls += 1;
    if (supportSendError != null) throw supportSendError!;
    final message = SupportMessage(
      id: 'support-${supportMessages.length + 1}',
      ownerId: profile.id,
      sender: 'owner',
      body: body,
      createdAt: DateTime.now().toUtc(),
    );
    supportMessages.add(message);
    return message;
  }

  @override
  Future<void> registerPushToken({
    required String token,
    String platform = 'android',
  }) async {
    registerPushTokenCalls += 1;
    registeredPushTokens.add({'token': token, 'platform': platform});
  }

  @override
  Future<void> unregisterPushToken(String token) async {
    unregisterPushTokenCalls += 1;
    unregisteredPushTokens.add(token);
  }

  @override
  Future<Map<String, dynamic>> fetchSettings() async {
    fetchSettingsCalls += 1;
    if (fetchSettingsError != null) throw fetchSettingsError!;
    return Map<String, dynamic>.of(remoteSettings);
  }

  @override
  Future<List<OnlineBooking>> fetchOnlineBookings({
    String? status,
    String? date,
    int page = 1,
    int limit = 100,
  }) async {
    fetchOnlineBookingsCalls += 1;
    if (onlineBookingsError != null) throw onlineBookingsError!;
    return onlineBookings
        .where(
          (booking) =>
              (status == null || booking.status == status) &&
              (date == null || booking.date == date),
        )
        .toList();
  }

  @override
  Future<OnlineBooking> approveOnlineBooking(
    String id, {
    String? reviewNote,
  }) async {
    approveOnlineBookingCalls += 1;
    if (reviewError != null) throw reviewError!;
    final index = onlineBookings.indexWhere((booking) => booking.id == id);
    if (index < 0) {
      throw ApiException(404, 'ONLINE_BOOKING_NOT_FOUND', 'Not found');
    }
    final current = onlineBookings[index];
    final updated = _copyOnline(
      current,
      status: 'confirmed',
      reviewNote: reviewNote ?? current.reviewNote,
    );
    onlineBookings[index] = updated;
    return updated;
  }

  @override
  Future<OnlineBooking> rejectOnlineBooking(
    String id, {
    String? reviewNote,
  }) async {
    rejectOnlineBookingCalls += 1;
    if (reviewError != null) throw reviewError!;
    final index = onlineBookings.indexWhere((booking) => booking.id == id);
    if (index < 0) {
      throw ApiException(404, 'ONLINE_BOOKING_NOT_FOUND', 'Not found');
    }
    final current = onlineBookings[index];
    final updated = _copyOnline(
      current,
      status: 'rejected',
      reviewNote: reviewNote ?? current.reviewNote,
    );
    onlineBookings[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteOnlineBooking(String id) async {
    deleteOnlineBookingCalls += 1;
    if (deleteOnlineBookingError != null) throw deleteOnlineBookingError!;
    final index = onlineBookings.indexWhere((booking) => booking.id == id);
    if (index < 0) {
      throw ApiException(404, 'ONLINE_BOOKING_NOT_FOUND', 'Not found');
    }
    final current = onlineBookings[index];
    if (!current.canDelete) {
      throw ApiException(
        409,
        'ONLINE_BOOKING_NOT_DELETABLE',
        'This request cannot be deleted',
      );
    }
    onlineBookings.removeAt(index);
  }

  @override
  Future<List<OnlineBooking>> fetchOnlineBookingNotices() async {
    fetchOnlineBookingNoticesCalls += 1;
    if (onlineBookingsError != null) throw onlineBookingsError!;
    return List.of(onlineBookingNotices);
  }

  OnlineBooking _copyOnline(
    OnlineBooking booking, {
    required String status,
    String? reviewNote,
  }) {
    final now = DateTime.now().toUtc();
    return OnlineBooking(
      id: booking.id,
      teamName: booking.teamName,
      phone: booking.phone,
      date: booking.date,
      startTime: booking.startTime,
      endTime: booking.endTime,
      durationMinutes: booking.durationMinutes,
      price: booking.price,
      status: status,
      holdExpiresAt: booking.holdExpiresAt,
      payment: booking.payment,
      reviewNote: reviewNote,
      reviewedAt: now,
      bookingId: status == 'confirmed'
          ? 'booking-${booking.id}'
          : booking.bookingId,
      cancelledAt: booking.cancelledAt,
      cancelledBy: booking.cancelledBy,
      noRefund: booking.noRefund,
      noRefundNotice: booking.noRefundNotice,
      createdAt: booking.createdAt,
      updatedAt: now,
    );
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
