import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers.dart';
import 'forgot_pin_screen.dart';
import 'widgets/pin_field.dart';

class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();

  Timer? _ticker;
  bool _busy = false;
  bool _forgotPin = false;
  bool _autoBiometricTried = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncTicker();
      _autoBiometric();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pinController.dispose();
    super.dispose();
  }

  void _syncTicker() {
    if (!mounted) return;
    final until = ref.read(authControllerProvider).lockUntil;
    final locked = until != null && until.isAfter(DateTime.now().toUtc());

    if (!locked) {
      _ticker?.cancel();
      _ticker = null;
      return;
    }

    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final current = ref.read(authControllerProvider).lockUntil;
      if (current == null || !current.isAfter(DateTime.now().toUtc())) {
        _ticker?.cancel();
        _ticker = null;
      }
      setState(() {});
    });
  }

  int _secondsUntil(DateTime? until) {
    if (until == null) return 0;
    final remaining = until.difference(DateTime.now().toUtc()).inMilliseconds;
    return remaining <= 0 ? 0 : (remaining / 1000).ceil();
  }

  Future<void> _autoBiometric() async {
    if (_autoBiometricTried || !mounted) return;
    _autoBiometricTried = true;

    final auth = ref.read(authControllerProvider);
    if (!auth.biometricAvailable || !auth.biometricEnabled) return;
    await _unlockWithBiometric();
  }

  Future<void> _unlockWithBiometric() async {
    if (_busy) return;
    final l10n = context.l10n;
    final auth = ref.read(authControllerProvider);
    if (!auth.biometricAvailable || !auth.biometricEnabled) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    final authenticated = await ref
        .read(authControllerProvider.notifier)
        .unlockWithBiometric(l10n.biometricReason);

    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!authenticated) _error = l10n.biometricFailed;
    });
  }

  Future<void> _unlock() async {
    if (_busy ||
        _secondsUntil(ref.read(authControllerProvider).lockUntil) > 0 ||
        !_formKey.currentState!.validate()) {
      return;
    }

    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });

    final result = await ref
        .read(authControllerProvider.notifier)
        .unlock(_pinController.text);

    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (result) {
        case UnlockSuccess():
          _pinController.clear();
        case UnlockWrongPin(:final remainingAttempts):
          _error = l10n.wrongPinRemaining(remainingAttempts);
          _pinController.clear();
        case UnlockLocked():
          _error = null;
          _pinController.clear();
      }
    });
    _syncTicker();
  }

  @override
  Widget build(BuildContext context) {
    if (_forgotPin) {
      return ForgotPinScreen(onBack: () => setState(() => _forgotPin = false));
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final lockSeconds = _secondsUntil(auth.lockUntil);
    final message = lockSeconds > 0 ? l10n.lockedOut(lockSeconds) : _error;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 38,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(
                    Icons.lock_outline,
                    size: 34,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.appTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.unlockTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                child: PinField(
                  controller: _pinController,
                  label: l10n.enterPin,
                  textInputAction: TextInputAction.done,
                  enabled: !_busy && lockSeconds == 0,
                  autofocus: true,
                  onSubmitted: (_) => _unlock(),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  validator: (value) {
                    if (!RegExp(r'^\d{6}$').hasMatch(value ?? '')) {
                      return l10n.pinFormat;
                    }
                    return null;
                  },
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.error),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy || lockSeconds > 0 ? null : _unlock,
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.unlock),
              ),
              if (auth.biometricAvailable && auth.biometricEnabled) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _unlockWithBiometric,
                  icon: const Icon(Icons.fingerprint),
                  label: Text(l10n.unlockWithBiometric),
                ),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() => _forgotPin = true),
                child: Text(l10n.forgotPin),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
