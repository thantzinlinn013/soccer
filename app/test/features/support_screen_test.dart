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
import 'package:soccer/data/remote/api_client.dart';
import 'package:soccer/data/repositories/auth_repository.dart';
import 'package:soccer/domain/models/app_settings.dart';
import 'package:soccer/domain/models/billing.dart';
import 'package:soccer/domain/models/support_message.dart';
import 'package:soccer/features/support/support_screen.dart';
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

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('shows admin reply and sends a new support message', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    api.supportMessages.add(
      SupportMessage(
        id: 'admin-1',
        ownerId: 'owner-1',
        sender: 'admin',
        body: 'Your location is now set.',
        createdAt: DateTime.utc(2026, 12, 24, 8),
      ),
    );

    await tester.pumpWidget(wrap(const SupportChatScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('supportContactCard')), findsOneWidget);
    expect(find.text('Reply within 24 hours'), findsOneWidget);
    expect(find.byKey(const Key('contactAdminTelegram')), findsOneWidget);
    expect(find.byKey(const Key('contactAdminCall')), findsOneWidget);
    expect(find.byKey(const Key('contactAdminChat')), findsNothing);
    expect(find.text('Your location is now set.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('supportMessageField')),
      'Thank you admin',
    );
    await tester.tap(find.byKey(const Key('supportSendButton')));
    await tester.pumpAndSettle();

    expect(api.sendSupportMessageCalls, 1);
    expect(api.supportMessages, hasLength(2));
    expect(api.supportMessages.last.body, 'Thank you admin');
    expect(find.text('Thank you admin'), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const Key('supportMessageField')),
    );
    expect(field.controller!.text, isEmpty);

    await disposeTree(tester);
  });

  testWidgets('shows empty state and retries after a load error', (
    tester,
  ) async {
    api.supportError = ApiException(0, 'NETWORK_ERROR', 'offline');
    await tester.pumpWidget(wrap(const SupportChatScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('supportRetryButton')), findsOneWidget);
    expect(find.text(_my.networkError), findsWidgets);

    api.supportError = null;
    await tester.tap(find.byKey(const Key('supportRetryButton')));
    await tester.pumpAndSettle();
    expect(find.text(_my.supportChatEmpty), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('keeps the message and shows an error when sending fails', (
    tester,
  ) async {
    api.supportSendError = ApiException(0, 'NETWORK_ERROR', 'offline');
    await tester.pumpWidget(wrap(const SupportChatScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('supportMessageField')),
      'Please reply',
    );
    await tester.tap(find.byKey(const Key('supportSendButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('supportSendError')), findsOneWidget);
    expect(find.text(_my.supportSendFailed), findsOneWidget);
    expect(api.supportMessages, isEmpty);
    final field = tester.widget<TextField>(
      find.byKey(const Key('supportMessageField')),
    );
    expect(field.controller!.text, 'Please reply');

    await disposeTree(tester);
  });
}
