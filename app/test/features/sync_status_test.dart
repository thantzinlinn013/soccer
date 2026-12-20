import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soccer/core/l10n/l10n.dart';
import 'package:soccer/features/sync/sync_controller.dart';
import 'package:soccer/features/sync/widgets/sync_status.dart';
import 'package:soccer/providers.dart';

final _my = lookupAppLocalizations(const Locale('my'));

class StubSyncController extends SyncController {
  StubSyncController(this.initial);

  final SyncUiState initial;
  int retries = 0;

  @override
  SyncUiState build() => initial;

  @override
  Future<void> syncNow() async {
    retries += 1;
  }
}

void main() {
  Widget wrap(SyncUiState state, Widget child, {void Function()? onInit}) {
    return ProviderScope(
      overrides: [
        syncControllerProvider.overrideWith(() {
          final controller = StubSyncController(state);
          onInit?.call();
          return controller;
        }),
      ],
      child: MaterialApp(
        locale: const Locale('my'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('banner hides when everything is already synced', (tester) async {
    await tester.pumpWidget(
      wrap(const SyncUiState(status: SyncStatus.synced), const SyncStatusBanner()),
    );

    expect(find.text(_my.syncSynced), findsNothing);
  });

  testWidgets('banner shows waiting changes', (tester) async {
    await tester.pumpWidget(
      wrap(
        const SyncUiState(status: SyncStatus.pending, pendingCount: 2),
        const SyncStatusBanner(),
      ),
    );

    expect(find.text(_my.syncPending(2)), findsOneWidget);
  });

  testWidgets('banner offers a retry after a failure', (tester) async {
    late StubSyncController controller;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          syncControllerProvider.overrideWith(() {
            controller = StubSyncController(
              const SyncUiState(status: SyncStatus.error),
            );
            return controller;
          }),
        ],
        child: MaterialApp(
          locale: const Locale('my'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(body: SyncStatusBanner()),
        ),
      ),
    );

    expect(find.text(_my.syncError), findsOneWidget);
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pump();

    expect(controller.retries, 1);
  });

  testWidgets('settings tile shows the last sync and a manual button', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const SyncUiState(status: SyncStatus.synced),
        const SyncSettingsTile(),
      ),
    );

    expect(find.text(_my.syncNow), findsOneWidget);
    expect(find.text(_my.syncNever), findsOneWidget);
  });

  testWidgets('banner explains read-only restricted state', (tester) async {
    await tester.pumpWidget(
      wrap(
        const SyncUiState(status: SyncStatus.restricted),
        const SyncStatusBanner(),
      ),
    );

    expect(find.text(_my.syncRestricted), findsOneWidget);
  });
}
