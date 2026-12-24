import 'dart:convert';
import 'dart:typed_data';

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
import 'package:soccer/core/utils/qr_image_picker.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/repositories/auth_repository.dart';
import 'package:soccer/domain/models/app_settings.dart';
import 'package:soccer/features/settings/widgets/online_booking_settings_card.dart';
import 'package:soccer/providers.dart';

import '../helpers/fake_sync_api.dart';

final _my = lookupAppLocalizations(const Locale('my'));
const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

class _FakeQrImagePicker implements QrImagePicker {
  _FakeQrImagePicker(this.bytes);

  Uint8List? bytes;
  int calls = 0;

  @override
  Future<Uint8List?> pick() async {
    calls += 1;
    return bytes;
  }
}

void main() {
  late AppDatabase database;
  late AuthRepository repository;
  late InMemoryTokenStore tokens;
  late FakeSyncApi api;
  late _FakeQrImagePicker picker;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = AuthRepository(
      database,
      credentials: InMemoryCredentialStore(),
      biometrics: FakeBiometricService(available: false),
      hasher: const PinHasher(logRounds: 4),
    );
    tokens = InMemoryTokenStore();
    api = FakeSyncApi();
    picker = _FakeQrImagePicker(base64Decode(_pngBase64));
  });

  tearDown(() => database.close());

  Widget wrap(AppSettings settings, {bool readOnly = false}) {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        authRepositoryProvider.overrideWithValue(repository),
        syncApiProvider.overrideWithValue(api),
        tokenStoreProvider.overrideWithValue(tokens),
        qrImagePickerProvider.overrideWithValue(picker),
        connectivityServiceProvider.overrideWithValue(
          FixedConnectivityService(false),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('my'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: OnlineBookingSettingsCard(
              settings: settings,
              readOnly: readOnly,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('validates price and required payment details', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(AppSettings.defaults()));
    await tester.pumpAndSettle();

    Text effectiveText() => tester.widget<Text>(
      find.byKey(const Key('effectiveOnlinePrice')),
    );
    expect(effectiveText().data, contains('15,000'));

    await tester.enterText(
      find.byKey(const Key('onlineBookingPriceField')),
      '25000',
    );
    await tester.pump();
    expect(effectiveText().data, contains('25,000'));

    await tester.enterText(
      find.byKey(const Key('onlineBookingPriceField')),
      '0',
    );
    await tester.ensureVisible(
      find.byKey(const Key('saveOnlineBookingSettings')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveOnlineBookingSettings')));
    await tester.pump();
    expect(find.text(_my.onlineBookingPriceInvalid), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('onlineBookingPriceField')),
      '25000',
    );
    await tester.ensureVisible(
      find.byKey(const Key('onlineBookingEnabledSwitch')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onlineBookingEnabledSwitch')));
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const Key('saveOnlineBookingSettings')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveOnlineBookingSettings')));
    await tester.pump();
    expect(find.text(_my.paymentDetailsRequired), findsOneWidget);
    expect((await repository.getSettings()).onlineBookingEnabled, isFalse);
  });

  testWidgets('blocks saving a malformed payment account phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(AppSettings.defaults()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onlineBookingEnabledSwitch')));
    await tester.enterText(
      find.byKey(const Key('qrAccountNameField')),
      'Test Field KBZPay',
    );
    await tester.enterText(
      find.byKey(const Key('qrAccountPhoneField')),
      '123456',
    );
    await tester.ensureVisible(
      find.byKey(const Key('saveOnlineBookingSettings')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveOnlineBookingSettings')));
    await tester.pump();

    expect(find.text(_my.phoneFormat), findsOneWidget);
    expect((await repository.getSettings()).onlineBookingEnabled, isFalse);
  });

  testWidgets('picks an MMQR image and saves custom price and payment fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(AppSettings.defaults()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onlineBookingEnabledSwitch')));
    await tester.enterText(
      find.byKey(const Key('onlineBookingPriceField')),
      '25000',
    );
    await tester.enterText(
      find.byKey(const Key('qrAccountNameField')),
      'Test Field KBZPay',
    );
    await tester.enterText(
      find.byKey(const Key('qrAccountPhoneField')),
      '09555000111',
    );
    await tester.enterText(
      find.byKey(const Key('qrInstructionsField')),
      'Transfer the exact amount.',
    );
    await tester.ensureVisible(find.byKey(const Key('pickQrImageButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pickQrImageButton')));
    await tester.pumpAndSettle();

    expect(picker.calls, 1);
    expect(find.byKey(const Key('qrImagePreview')), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('saveOnlineBookingSettings')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveOnlineBookingSettings')));
    await tester.pumpAndSettle();

    final settings = await repository.getSettings();
    expect(settings.onlineBookingEnabled, isTrue);
    expect(settings.onlineBookingPrice, 25000);
    expect(settings.effectiveOnlineBookingPrice, 25000);
    expect(settings.paymentAccountName, 'Test Field KBZPay');
    expect(settings.paymentAccountPhone, '09555000111');
    expect(settings.paymentInstructions, 'Transfer the exact amount.');
    expect(settings.paymentQrImage, startsWith('data:image/png;base64,'));
    expect(settings.paymentQrImage!.length, lessThanOrEqualTo(600000));

    final outbox = await database.select(database.syncOutbox).get();
    expect(outbox, hasLength(1));
    expect(outbox.single.entity, 'settings');
    final payload = jsonDecode(outbox.single.payload) as Map<String, dynamic>;
    expect(payload, {
      'onlineBookingEnabled': true,
      'onlineBookingPrice': 25000,
      'paymentAccountName': 'Test Field KBZPay',
      'paymentAccountPhone': '09555000111',
      'paymentQrImage': settings.paymentQrImage,
      'paymentInstructions': 'Transfer the exact amount.',
    });
    expect(find.text(_my.onlineBookingSaved), findsOneWidget);
  });

  testWidgets('read-only accounts cannot edit or save online settings', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(AppSettings.defaults(), readOnly: true));
    await tester.pumpAndSettle();

    final priceField = tester.widget<TextField>(
      find.byKey(const Key('onlineBookingPriceField')),
    );
    expect(priceField.enabled, isFalse);
    final saveButton = tester.widget<ButtonStyleButton>(
      find.byKey(const Key('saveOnlineBookingSettings')),
    );
    expect(saveButton.onPressed, isNull);
    final switchTile = tester.widget<SwitchListTile>(
      find.byKey(const Key('onlineBookingEnabledSwitch')),
    );
    expect(switchTile.onChanged, isNull);
  });
}
