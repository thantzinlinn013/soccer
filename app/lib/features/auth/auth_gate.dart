import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../providers.dart';
import 'account_screen.dart';
import 'auth_controller.dart';
import 'recovery_code_screen.dart';
import 'setup_screen.dart';
import 'unlock_screen.dart';

/// Routes the app to account / setup / unlock / recovery before showing
/// [child].
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    // Auth screens live in their own ScaffoldMessenger + Navigator. The
    // MaterialApp.builder runs above the router's Navigator, so auth screens
    // need a local Navigator to provide an Overlay for Tooltips/dialogs.
    // Swapping both together also avoids leaving a deactivated Scaffold in
    // the root messenger that would make later SnackBars throw.
    Widget scoped(Widget widget) => ScaffoldMessenger(
      key: ValueKey(auth.status),
      child: Navigator(
        onGenerateRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => widget),
      ),
    );

    return switch (auth.status) {
      AuthStatus.loading => scoped(const _SplashScreen()),
      AuthStatus.needsAccount => scoped(const AccountScreen()),
      AuthStatus.needsSetup => scoped(const SetupScreen()),
      AuthStatus.awaitingRecoveryAck => scoped(
        RecoveryCodeScreen(code: auth.recoveryCode ?? ''),
      ),
      AuthStatus.locked => scoped(const UnlockScreen()),
      AuthStatus.unlocked => child,
    };
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: scheme.primaryContainer,
              child: Icon(
                Icons.sports_soccer,
                size: 36,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.appTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      ),
    );
  }
}
