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
      monthlyPrice: 30000,
      yearlyPrice: 300000,
      plans: [
        PlatformPlan(id: 'p1', durationMonths: 1, price: 30000),
        PlatformPlan(id: 'p3', durationMonths: 3, price: 80000),
        PlatformPlan(id: 'p6', durationMonths: 6, price: 150000),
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

  testWidgets('billing shows configured plans and requires senderName', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const BillingScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining(_my.planDuration(1)), findsWidgets);
    expect(find.textContaining(_my.planDuration(3)), findsWidgets);
    expect(find.textContaining(_my.planDuration(6)), findsWidgets);
    expect(find.byKey(const Key('paymentSenderNameField')), findsOneWidget);

    await tester.tap(find.textContaining('${_my.planDuration(3)} ·'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('paymentSenderNameField')),
      'Daw Hla',
    );
    await tester.enterText(
      find.byKey(const Key('paymentSenderPhoneField')),
      '09111111111',
    );
    await tester.tap(find.byKey(const Key('submitPaymentButton')));
    await tester.pumpAndSettle();

    expect(api.submitPaymentCalls, 1);
    expect(api.submittedPayments.single['plan'], 'p3');
    expect(api.submittedPayments.single['senderName'], 'Daw Hla');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('billing blocks submit when senderName is empty', (
    tester,
  ) async {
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
}
