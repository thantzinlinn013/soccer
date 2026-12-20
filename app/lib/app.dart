import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/l10n.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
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
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) =>
          AuthGate(child: child ?? const SizedBox.shrink()),
    );
  }
}
