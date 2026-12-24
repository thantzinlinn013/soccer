import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/l10n.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/auth_gate.dart';
import 'providers.dart';

class SoccerApp extends ConsumerStatefulWidget {
  const SoccerApp({super.key});

  @override
  ConsumerState<SoccerApp> createState() => _SoccerAppState();
}

class _SoccerAppState extends ConsumerState<SoccerApp> {
  @override
  void initState() {
    super.initState();
    // Kick off connectivity watching + automatic sync in the real app only.
    ref.read(syncControllerProvider.notifier).start();
    unawaited(
      ref
          .read(localNotificationServiceProvider)
          .initialize()
          .catchError((_) {}),
    );
    unawaited(
      ref.read(pushNotificationServiceProvider).initialize().catchError((_) {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final themeMode = ref.watch(themeModeProvider);

    // Signing out should reset the router stack so the next sign-in starts on
    // Home instead of the screen where the previous session signed out.
    ref.listen(authControllerProvider, (previous, next) {
      if (next.status == AuthStatus.needsAccount) {
        ref.read(routerProvider).go('/');
      }
      if (next.status == AuthStatus.unlocked &&
          previous?.status != AuthStatus.unlocked) {
        unawaited(
          ref
              .read(pushNotificationServiceProvider)
              .activate()
              .catchError((_) {}),
        );
      }
    });

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) =>
          AuthGate(child: child ?? const SizedBox.shrink()),
    );
  }
}
