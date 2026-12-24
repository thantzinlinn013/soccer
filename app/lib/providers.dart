import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'core/network/connectivity_service.dart';
import 'core/notifications/local_notification_service.dart';
import 'core/notifications/push_notification_service.dart';
import 'core/security/biometric_service.dart';
import 'core/security/credential_store.dart';
import 'core/security/token_store.dart';
import 'core/utils/mm_time.dart';
import 'core/utils/qr_image_picker.dart';
import 'data/local/app_database.dart';
import 'data/remote/api_client.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/booking_repository.dart';
import 'data/repositories/expense_repository.dart';
import 'data/repositories/online_booking_repository.dart';
import 'data/repositories/report_repository.dart';
import 'data/services/online_booking_alert_service.dart';
import 'data/sync/sync_engine.dart';
import 'domain/models/app_settings.dart';
import 'domain/models/booking.dart';
import 'domain/models/expense.dart';
import 'domain/models/expense_category.dart';
import 'domain/models/online_booking.dart';
import 'domain/models/online_booking_notice.dart';
import 'domain/models/report.dart';
import 'features/auth/auth_controller.dart';
import 'features/sync/sync_controller.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(ref.watch(databaseProvider));
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository(ref.watch(databaseProvider));
});

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepository(ref.watch(databaseProvider));
});

/// System notification service for pending online booking payments.
final localNotificationServiceProvider = Provider<LocalNotificationService>((
  ref,
) {
  return FlutterLocalNotificationService();
});

/// FCM push registration for owner device notifications.
final pushNotificationServiceProvider = Provider<PushNotificationService>((
  ref,
) {
  return FirebasePushNotificationService(
    api: ref.watch(syncApiProvider),
    localNotifications: ref.watch(localNotificationServiceProvider),
  );
});

final onlineBookingAlertServiceProvider = Provider<OnlineBookingAlertService>((
  ref,
) {
  return OnlineBookingAlertService(
    ref.watch(databaseProvider),
    ref.watch(localNotificationServiceProvider),
  );
});

final onlineBookingRepositoryProvider = Provider<OnlineBookingRepository>((
  ref,
) {
  return OnlineBookingRepository(
    ref.watch(databaseProvider),
    ref.watch(syncApiProvider),
    alerts: ref.watch(onlineBookingAlertServiceProvider),
  );
});

/// Local cache of online booking requests, kept fresh by sync pull/refresh.
final onlineBookingsProvider = StreamProvider<List<OnlineBooking>>((ref) {
  return ref.watch(onlineBookingRepositoryProvider).watchAll();
});

/// Auto-delete in-app notices shown inside the Online booking screen only.
final onlineBookingNoticesProvider = StreamProvider<List<OnlineBookingNotice>>((
  ref,
) {
  return ref.watch(onlineBookingRepositoryProvider).watchNotices();
});

/// Requests waiting for the owner's payment review (notification source).
final pendingOnlineBookingsProvider = Provider<List<OnlineBooking>>((ref) {
  final all =
      ref.watch(onlineBookingsProvider).value ?? const <OnlineBooking>[];
  return all
      .where((booking) => booking.isPendingReview)
      .toList(growable: false);
});

/// Image picker used by the MMQR settings; overridable in tests.
final qrImagePickerProvider = Provider<QrImagePicker>((ref) {
  return GalleryQrImagePicker();
});

final credentialStoreProvider = Provider<CredentialStore>((ref) {
  return FlutterCredentialStore();
});

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return LocalAuthBiometricService();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(databaseProvider),
    credentials: ref.watch(credentialStoreProvider),
    biometrics: ref.watch(biometricServiceProvider),
  );
});

final tokenStoreProvider = Provider<TokenStore>((ref) {
  return SecureTokenStore();
});

final syncHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final syncApiProvider = Provider<SyncApi>((ref) {
  return ApiClient(
    ref.watch(tokenStoreProvider),
    client: ref.watch(syncHttpClientProvider),
  );
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return PlatformConnectivityService();
});

final syncEngineProvider = Provider<SyncEngine>((ref) {
  return SyncEngine(
    ref.watch(databaseProvider),
    ref.watch(syncApiProvider),
    ref.watch(authRepositoryProvider),
    ref.watch(tokenStoreProvider),
    alerts: ref.watch(onlineBookingAlertServiceProvider),
  );
});

final syncControllerProvider = NotifierProvider<SyncController, SyncUiState>(
  SyncController.new,
);

/// Settings row; defaults are used until the first setup writes it.
final settingsProvider = StreamProvider<AppSettings>((ref) {
  return ref.watch(authRepositoryProvider).watchSettings();
});

/// True when the account is expired or suspended (view-only mode).
final readOnlyProvider = Provider<bool>((ref) {
  final settings = ref.watch(settingsProvider).value;
  return settings?.isReadOnly ?? false;
});

/// Active UI language (`my` | `en`). Defaults to Myanmar on first launch.
final languageProvider = Provider<String>((ref) {
  final language = ref.watch(settingsProvider).value?.language;
  return language == 'en' ? 'en' : 'my';
});

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

final todayDateProvider = Provider<String>((ref) => MmtTime.today());

final dayBookingsProvider = StreamProvider.family<List<Booking>, String>((
  ref,
  date,
) {
  return ref.watch(bookingRepositoryProvider).watchByDate(date);
});

final monthExpensesProvider = StreamProvider.family<List<Expense>, String>((
  ref,
  month,
) {
  return ref.watch(expenseRepositoryProvider).watchByMonth(month);
});

/// Active expense categories: the five defaults followed by custom ones.
final expenseCategoriesProvider = StreamProvider<List<ExpenseCategory>>((ref) {
  return ref.watch(expenseRepositoryProvider).watchCategories();
});

/// All custom categories, including soft-deleted ones (for report names).
final allExpenseCategoriesProvider = StreamProvider<List<ExpenseCategory>>((
  ref,
) {
  return ref
      .watch(expenseRepositoryProvider)
      .watchCategories(includeDeleted: true);
});

/// App theme choice (`system` | `light` | `dark`).
final themeModeProvider = Provider<ThemeMode>((ref) {
  final mode = ref.watch(settingsProvider).value?.themeMode;
  return switch (mode) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});

final monthlyReportProvider = StreamProvider.family<MonthlyReport, String>((
  ref,
  month,
) {
  return ref.watch(reportRepositoryProvider).watchMonthlyReport(month);
});

final yearlyReportProvider = StreamProvider.family<YearlyReport, int>((
  ref,
  year,
) {
  return ref.watch(reportRepositoryProvider).watchYearlyReport(year);
});
