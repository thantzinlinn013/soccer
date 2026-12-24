import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soccer/core/network/connectivity_service.dart';
import 'package:soccer/core/l10n/l10n.dart';
import 'package:soccer/core/security/biometric_service.dart';
import 'package:soccer/core/security/credential_store.dart';
import 'package:soccer/core/security/pin.dart';
import 'package:soccer/core/security/token_store.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/remote/api_client.dart';
import 'package:soccer/data/repositories/auth_repository.dart';
import 'package:soccer/data/repositories/expense_repository.dart';
import 'package:soccer/domain/models/app_settings.dart';
import 'package:soccer/features/auth/account_screen.dart';
import 'package:soccer/features/auth/auth_gate.dart';
import 'package:soccer/features/auth/recovery_code_screen.dart';
import 'package:soccer/features/auth/setup_screen.dart';
import 'package:soccer/features/auth/unlock_screen.dart';
import 'package:soccer/features/settings/settings_screen.dart';

import '../helpers/fake_sync_api.dart';

import 'package:soccer/providers.dart';

final _my = lookupAppLocalizations(const Locale('my'));

void main() {
  late AppDatabase database;
  late AuthRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = AuthRepository(
      database,
      credentials: InMemoryCredentialStore(),
      biometrics: FakeBiometricService(available: false),
      hasher: const PinHasher(logRounds: 4),
    );
  });

  tearDown(() => database.close());

  Widget wrap(Widget child, {FakeSyncApi? api, AppSettings? settings}) {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        authRepositoryProvider.overrideWithValue(repository),
        connectivityServiceProvider.overrideWithValue(
          FixedConnectivityService(false),
        ),
        tokenStoreProvider.overrideWithValue(InMemoryTokenStore()),
        syncApiProvider.overrideWithValue(api ?? FakeSyncApi()),
        settingsProvider.overrideWith(
          (ref) => Stream.value(settings ?? AppSettings.defaults()),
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

  testWidgets('account screen validates login and register fields', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const AccountScreen()));
    await tester.pump();

    expect(find.text(_my.accountTitle), findsOneWidget);
    expect(find.text(_my.loginTitle), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('accountPhoneField')),
      '09111111111',
    );
    await tester.enterText(
      find.byKey(const Key('accountPasswordField')),
      '123',
    );
    await tester.tap(find.byKey(const Key('accountSubmitButton')));
    await tester.pump();

    expect(find.text(_my.passwordTooShort), findsOneWidget);

    await tester.tap(find.text(_my.registerTab));
    await tester.pump();
    expect(find.text(_my.registerTitle), findsOneWidget);
    expect(find.byKey(const Key('accountOwnerNameField')), findsOneWidget);
    expect(find.byKey(const Key('accountFieldNameField')), findsOneWidget);
  });

  testWidgets('account screen rejects a malformed phone number', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const AccountScreen()));
    await tester.pump();

    await tester.enterText(
      find.byKey(const Key('accountPhoneField')),
      '123456',
    );
    await tester.enterText(
      find.byKey(const Key('accountPasswordField')),
      'password123',
    );
    await tester.tap(find.byKey(const Key('accountSubmitButton')));
    await tester.pump();

    expect(find.text(_my.phoneFormat), findsOneWidget);
  });

  testWidgets('auth gate supplies an Overlay to auth screens', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          authRepositoryProvider.overrideWithValue(repository),
          connectivityServiceProvider.overrideWithValue(
            FixedConnectivityService(false),
          ),
          tokenStoreProvider.overrideWithValue(InMemoryTokenStore()),
          syncApiProvider.overrideWithValue(FakeSyncApi()),
          settingsProvider.overrideWith(
            (ref) => Stream.value(AppSettings.defaults()),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('my'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) =>
              AuthGate(child: child ?? const SizedBox.shrink()),
          home: const Scaffold(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AccountScreen), findsOneWidget);
    await tester.tap(find.text(_my.registerTab));
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('setup screen validates PIN confirmation', (tester) async {
    await tester.pumpWidget(wrap(const SetupScreen()));
    await tester.pump();

    expect(find.text(_my.setupPinTitle), findsOneWidget);
    expect(find.text(_my.selectLanguage), findsOneWidget);

    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), '123456');
    await tester.enterText(fields.at(1), '654321');
    await tester.tap(find.widgetWithText(FilledButton, _my.createPin));
    await tester.pump();

    expect(find.text(_my.pinMismatch), findsOneWidget);
  });

  testWidgets('recovery screen requires the save checkbox', (tester) async {
    await tester.pumpWidget(
      wrap(const RecoveryCodeScreen(code: 'ABCD-EFGH-JKLM')),
    );
    await tester.pump();

    expect(find.text('ABCD-EFGH-JKLM'), findsOneWidget);
    expect(find.text(_my.recoveryShownOnce), findsOneWidget);

    FilledButton button() => tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, _my.continueLabel),
    );
    expect(button().onPressed, isNull);

    await tester.tap(find.text(_my.iSavedIt));
    await tester.pump();
    expect(button().onPressed, isNotNull);
  });

  testWidgets('unlock screen opens the forgot-PIN flow', (tester) async {
    await tester.pumpWidget(wrap(const UnlockScreen()));
    await tester.pump();

    expect(find.text(_my.unlockTitle), findsOneWidget);
    expect(find.text(_my.forgotPin), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'assets/images/logo.png',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text(_my.forgotPin));
    await tester.pump();

    expect(find.text(_my.resetPinTitle), findsOneWidget);
    expect(find.text(_my.recoveryEntryTitle), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));
  });

  testWidgets('settings shows language, security and change-PIN', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const SettingsScreen()));
    await tester.pump();

    expect(find.text(_my.settings), findsOneWidget);
    expect(find.text(_my.language), findsOneWidget);
    expect(find.text(_my.publicPage), findsOneWidget);
    expect(find.text(_my.ownerPhone), findsOneWidget);
    expect(find.text(_my.publicLink), findsOneWidget);
    expect(find.text(_my.account), findsOneWidget);
    expect(find.text(_my.subscription), findsOneWidget);
    expect(find.text(_my.manageSubscription), findsOneWidget);
    expect(find.text(_my.security), findsOneWidget);
    expect(find.text(_my.changePin), findsOneWidget);
    expect(find.text(_my.biometricUnavailable), findsOneWidget);
    expect(find.byKey(const Key('signOutButton')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('settings shows contact admin tile with unread badge', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = FakeSyncApi()..supportUnread = 3;

    await tester.pumpWidget(wrap(const SettingsScreen(), api: api));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('contactAdminTile')), findsOneWidget);
    expect(find.text(_my.contactAdminTitle), findsWidgets);
    expect(find.byKey(const Key('contactAdminUnreadBadge')), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(api.fetchSupportUnreadCalls, greaterThanOrEqualTo(1));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('settings shows cumulative months for a monthly plan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = AppSettings.defaults().copyWith(
      ownerName: 'Ko Aung',
      accountPhone: '09111111111',
      subscriptionPlan: 'monthly',
      subscriptionMonths: 2,
      subscriptionExpiresAt: DateTime.now().toUtc().add(
        const Duration(days: 45),
      ),
      accessMode: 'active',
    );

    await tester.pumpWidget(wrap(const SettingsScreen(), settings: settings));
    await tester.pump();

    expect(find.textContaining(_my.planDuration(2)), findsOneWidget);
    expect(find.textContaining(_my.planMonthly), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('settings saves the owner phone', (tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await repository.setupPin('123456');

    await tester.pumpWidget(wrap(const SettingsScreen()));
    await tester.pump();

    await tester.enterText(
      find.byKey(const Key('ownerPhoneField')),
      '09 987 654 321',
    );
    await tester.tap(find.byKey(const Key('saveOwnerPhone')));
    await tester.pump();
    await tester.pump();

    expect((await repository.getSettings()).ownerPhone, '09 987 654 321');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('settings lets the owner edit account name and phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await repository.setupPin('123456');
    final api = FakeSyncApi();
    final settings = AppSettings.defaults().copyWith(
      ownerName: 'Ko Aung',
      accountPhone: '09111111111',
    );

    await tester.pumpWidget(
      wrap(const SettingsScreen(), api: api, settings: settings),
    );
    await tester.pump();

    expect(find.text('Ko Aung'), findsOneWidget);
    expect(find.text('09111111111'), findsOneWidget);

    await tester.tap(find.byKey(const Key('editAccountButton')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('editAccountNameField')),
      'Ko Zaw',
    );
    await tester.enterText(
      find.byKey(const Key('editAccountPhoneField')),
      '09 777 111 222',
    );
    await tester.tap(find.byKey(const Key('saveAccountButton')));
    await tester.pumpAndSettle();

    expect(api.updateAccountCalls, 1);
    expect(api.profile.ownerName, 'Ko Zaw');
    expect(api.profile.phone, '09 777 111 222');
    final saved = await repository.getSettings();
    expect(saved.ownerName, 'Ko Zaw');
    expect(saved.accountPhone, '09 777 111 222');
    expect(find.text(_my.accountSaved), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('settings shows an error when the new phone is taken', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await repository.setupPin('123456');
    final api = FakeSyncApi()
      ..updateAccountError = ApiException(
        409,
        'PHONE_TAKEN',
        'This phone number is already registered',
      );
    final settings = AppSettings.defaults().copyWith(
      ownerName: 'Ko Aung',
      accountPhone: '09111111111',
    );

    await tester.pumpWidget(
      wrap(const SettingsScreen(), api: api, settings: settings),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('editAccountButton')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('editAccountPhoneField')),
      '09999999999',
    );
    await tester.tap(find.byKey(const Key('saveAccountButton')));
    await tester.pumpAndSettle();

    expect(api.updateAccountCalls, 1);
    expect(find.text(_my.accountPhoneTaken), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('settings switches app theme and adds a custom category', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await repository.setupPin('123456');

    await tester.pumpWidget(wrap(const SettingsScreen()));
    await tester.pump();

    expect(find.text(_my.appearance), findsOneWidget);
    expect(find.text(_my.expenseCategories), findsOneWidget);
    expect(find.byKey(const Key('themeSelector')), findsOneWidget);

    await tester.tap(find.text(_my.themeDark));
    await tester.pump();
    expect((await repository.getSettings()).themeMode, 'dark');

    await tester.tap(find.byKey(const Key('addCategoryTile')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('settingsCategoryNameField')),
      'ဂိုးဘောလုံး',
    );
    await tester.tap(find.byKey(const Key('settingsConfirmAddCategory')));
    await tester.pumpAndSettle();

    final categories = await ExpenseRepository(database).getCategories();
    expect(
      categories.any((category) => category.customName == 'ဂိုးဘောလုံး'),
      isTrue,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
