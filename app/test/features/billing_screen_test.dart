import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soccer/core/l10n/l10n.dart';
import 'package:soccer/core/network/connectivity_service.dart';
import 'package:soccer/core/security/biometric_service.dart';
import 'package:soccer/core/security/credential_store.dart';
import 'package:soccer/core/security/pin.dart';
import 'package:soccer/core/security/token_store.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/repositories/auth_repository.dart';
import 'package:soccer/domain/models/app_settings.dart';
import 'package:soccer/domain/models/billing.dart';
import 'package:soccer/features/billing/billing_screen.dart';
import 'package:soccer/providers.dart';

import '../helpers/fake_sync_api.dart';

final _my = lookupAppLocalizations(const Locale('my'));

void main() {
  late AppDatabase database;
  late AuthRepository repository;
  late FakeSyncApi api;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = AuthRepository(
      database,
      credentials: InMemoryCredentialStore(),
      biometrics: FakeBiometricService(available: false),
      hasher: const PinHasher(logRounds: 4),
    );
    api = FakeSyncApi();
    api.platform = const PlatformInfo(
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
  });

  tearDown(() => database.close());

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        authRepositoryProvider.overrideWithValue(repository),
        connectivityServiceProvider.overrideWithValue(
          FixedConnectivityService(false),
        ),
        tokenStoreProvider.overrideWithValue(InMemoryTokenStore()),
        syncApiProvider.overrideWithValue(api),
        settingsProvider.overrideWith(
          (ref) => Stream.value(AppSettings.defaults()),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('my'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    );
  }

  testWidgets('billing shows owner location and submits a monthly payment', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const BillingScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('billingLocationCard')), findsOneWidget);
    expect(find.text('Yangon Region · Hlaing'), findsOneWidget);
    expect(find.textContaining(_my.billingMonthlyFee), findsOneWidget);
    expect(find.byKey(const Key('monthlyPlanChip')), findsOneWidget);
    expect(find.byKey(const Key('customPlanChip')), findsOneWidget);
    expect(find.byKey(const Key('paymentSenderNameField')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('paymentSenderNameField')),
      'Daw Hla',
    );
    await tester.enterText(
      find.byKey(const Key('paymentSenderPhoneField')),
      '09111111111',
    );
    await tester.ensureVisible(find.byKey(const Key('submitPaymentButton')));
    await tester.tap(find.byKey(const Key('submitPaymentButton')));
    await tester.pumpAndSettle();

    expect(api.submitPaymentCalls, 1);
    expect(api.submittedPayments.single['plan'], 'monthly');
    expect(api.submittedPayments.single['senderName'], 'Daw Hla');
    expect(api.payments.single.amount, 30000);
    expect(api.payments.single.durationMonths, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('billing supports custom months priced from the location fee', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 4400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const BillingScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('customPlanChip')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('customPlanChip')));
    await tester.tap(find.byKey(const Key('customPlanChip')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('customMonthsField')), '5');
    await tester.pump();
    expect(
      find.text(
        _my.customPaymentBreakdown('5 လ', '30,000 ကျပ်', '150,000 ကျပ်'),
      ),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('paymentSenderNameField')),
      'Daw Hla',
    );
    await tester.enterText(
      find.byKey(const Key('paymentSenderPhoneField')),
      '09111111111',
    );
    await tester.ensureVisible(find.byKey(const Key('submitPaymentButton')));
    await tester.tap(find.byKey(const Key('submitPaymentButton')));
    await tester.pumpAndSettle();

    expect(api.submitPaymentCalls, 1);
    expect(api.submittedPayments.single['plan'], 'custom');
    expect(api.submittedPayments.single['durationMonths'], 5);
    expect(api.payments.single.amount, 150000);
    expect(api.payments.single.durationMonths, 5);
    expect(api.payments.single.plan, 'custom-5m');
    expect(find.byKey(const Key('pendingPaymentNotice')), findsOneWidget);
    expect(find.byKey(const Key('submitPaymentButton')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('billing rejects invalid custom months', (tester) async {
    tester.view.physicalSize = const Size(1200, 4400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const BillingScreen()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('customPlanChip')));
    await tester.tap(find.byKey(const Key('customPlanChip')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('customMonthsField')), '0');
    await tester.enterText(
      find.byKey(const Key('paymentSenderNameField')),
      'Daw Hla',
    );
    await tester.enterText(
      find.byKey(const Key('paymentSenderPhoneField')),
      '09111111111',
    );
    await tester.ensureVisible(find.byKey(const Key('submitPaymentButton')));
    await tester.tap(find.byKey(const Key('submitPaymentButton')));
    await tester.pumpAndSettle();

    expect(api.submitPaymentCalls, 0);
    expect(find.text(_my.customMonthsInvalid), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('billing hides the form while a payment notice is pending', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 4400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    api.payments.add(
      PaymentRecord(
        id: 'pending-1',
        ownerId: 'owner-1',
        plan: 'p1',
        durationMonths: 1,
        amount: 30000,
        method: 'kbzpay',
        senderPhone: '09111111111',
        senderName: 'Daw Hla',
        status: 'pending',
        createdAt: DateTime.utc(2026, 12, 1),
      ),
    );

    await tester.pumpWidget(wrap(const BillingScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pendingPaymentNotice')), findsOneWidget);
    expect(find.byKey(const Key('submitPaymentButton')), findsNothing);
    expect(find.byKey(const Key('deletePayment_pending-1')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('billing lets the owner delete a reviewed payment record', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 4400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    api.payments.add(
      PaymentRecord(
        id: 'approved-1',
        ownerId: 'owner-1',
        plan: 'p3',
        durationMonths: 3,
        amount: 80000,
        method: 'kbzpay',
        senderPhone: '09111111111',
        senderName: 'Daw Hla',
        status: 'approved',
        reviewedAt: DateTime.utc(2026, 12, 2),
        createdAt: DateTime.utc(2026, 12, 1),
      ),
    );

    await tester.pumpWidget(wrap(const BillingScreen()));
    await tester.pumpAndSettle();

    final deleteButton = find.byKey(const Key('deletePayment_approved-1'));
    expect(deleteButton, findsOneWidget);
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(find.text(_my.paymentDeleteQuestion), findsOneWidget);

    await tester.tap(find.byKey(const Key('confirmDeletePayment')));
    await tester.pumpAndSettle();

    expect(api.deletePaymentCalls, 1);
    expect(api.deletedPayments, ['approved-1']);
    expect(find.text(_my.paymentDeleted), findsOneWidget);
    expect(find.byKey(const Key('deletePayment_approved-1')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('billing blocks submit when senderPhone is malformed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const BillingScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('paymentSenderNameField')),
      'Daw Hla',
    );
    await tester.enterText(
      find.byKey(const Key('paymentSenderPhoneField')),
      '123456',
    );
    await tester.ensureVisible(find.byKey(const Key('submitPaymentButton')));
    await tester.tap(find.byKey(const Key('submitPaymentButton')));
    await tester.pumpAndSettle();

    expect(api.submitPaymentCalls, 0);
    expect(find.text(_my.phoneFormat), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('billing blocks submit when senderName is empty', (tester) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const BillingScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('paymentSenderPhoneField')),
      '09111111111',
    );
    await tester.tap(find.byKey(const Key('submitPaymentButton')));
    await tester.pumpAndSettle();

    expect(api.submitPaymentCalls, 0);
    expect(find.text(_my.required), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('billing blocks payment when no location is assigned', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    api.profile = testProfile(location: null);
    await tester.pumpWidget(wrap(const BillingScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pricingNotConfiguredCard')), findsOneWidget);
    expect(find.text(_my.locationNotAssigned), findsWidgets);
    expect(find.byKey(const Key('monthlyPlanChip')), findsNothing);
    expect(find.byKey(const Key('submitPaymentButton')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('billing blocks payment when location fee is not set', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    api.profile = testProfile(
      location: const PricingLocation(
        id: 'shan-taunggyi',
        region: 'Shan State',
        township: 'Taunggyi',
        monthlyPrice: 0,
      ),
    );
    await tester.pumpWidget(wrap(const BillingScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Shan State · Taunggyi'), findsOneWidget);
    expect(find.text(_my.billingFeeNotSet), findsOneWidget);
    expect(find.byKey(const Key('pricingNotConfiguredCard')), findsOneWidget);
    expect(find.text(_my.pricingNotSetForLocation), findsOneWidget);
    expect(find.byKey(const Key('monthlyPlanChip')), findsNothing);
    expect(find.byKey(const Key('submitPaymentButton')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('blocked billing shows admin contact actions', (tester) async {
    tester.view.physicalSize = const Size(1200, 3600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    api.profile = testProfile(location: null);
    api.platform = const PlatformInfo(
      locations: [],
      adminContactPhone: '09-450516036',
      adminTelegramUrl: 'https://t.me/thant013',
      adminContactNote: 'Reply within 24 hours',
      kbzpayName: '',
      kbzpayPhone: '',
      wavepayName: '',
      wavepayPhone: '',
      bankName: '',
      bankAccountName: '',
      bankAccountNumber: '',
      instructions: '',
    );
    await tester.pumpWidget(wrap(const BillingScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('contactAdminCard')), findsOneWidget);
    expect(find.text(_my.contactAdminTitle), findsOneWidget);
    expect(find.text('Reply within 24 hours'), findsOneWidget);
    expect(find.byKey(const Key('contactAdminTelegram')), findsOneWidget);
    expect(find.byKey(const Key('contactAdminCall')), findsOneWidget);
    expect(find.byKey(const Key('contactAdminChat')), findsOneWidget);
    expect(find.byKey(const Key('submitPaymentButton')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
