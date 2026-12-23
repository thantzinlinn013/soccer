import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/error_messages.dart';
import '../../core/l10n/l10n.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers.dart';
import 'widgets/language_selector.dart';
import 'widgets/pin_field.dart';

/// First launch: language, PIN, confirmation. The recovery code follows.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref
          .read(authControllerProvider.notifier)
          .setupPin(_pinController.text);
    } on PinValidationException catch (error) {
      if (mounted) {
        setState(() => _error = localizedError(context, error.code));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = context.l10n.genericError);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _validatePin(String? value) {
    final pin = value ?? '';
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) return context.l10n.pinFormat;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            children: [
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.22,
                          ),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.appTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(l10n.selectLanguage, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: LanguageSelector(),
              ),
              const SizedBox(height: 28),
              Text(
                l10n.setupPinTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.setupPinIntro,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              PinField(
                controller: _pinController,
                label: l10n.enterPin,
                validator: _validatePin,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              PinField(
                controller: _confirmController,
                label: l10n.confirmPin,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                validator: (value) {
                  final formatError = _validatePin(value);
                  if (formatError != null) return formatError;
                  if (value != _pinController.text) {
                    return l10n.pinMismatch;
                  }
                  return null;
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.createPin),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
