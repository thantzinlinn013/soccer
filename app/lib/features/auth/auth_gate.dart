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
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2563EB), Color(0xFF1D4ED8), Color(0xFF0C4A6E)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 26,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 96,
                    height: 96,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                context.l10n.appTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 26),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
