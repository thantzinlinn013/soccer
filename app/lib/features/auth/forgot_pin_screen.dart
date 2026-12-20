import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/error_messages.dart';
import '../../core/l10n/l10n.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers.dart';
import 'widgets/pin_field.dart';

/// Recovery-code reset flow, shown above the unlock screen.
class ForgotPinScreen extends ConsumerStatefulWidget {
  const ForgotPinScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  ConsumerState<ForgotPinScreen> createState() => _ForgotPinScreenState();
}

class _ForgotPinScreenState extends ConsumerState<ForgotPinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validatePin(String? value) {
    if (!RegExp(r'^\d{6}$').hasMatch(value ?? '')) {
      return context.l10n.pinFormat;
    }
    return null;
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
          .resetPinWithRecovery(
            recoveryCode: _codeController.text,
            newPin: _pinController.text,
          );
    } on InvalidRecoveryCodeException {
      if (mounted) {
        setState(() => _error = context.l10n.invalidRecoveryCode);
      }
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _saving ? null : widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(l10n.resetPinTitle),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              Text(l10n.recoveryEntryTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                l10n.recoveryEntryHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                maxLength: 14,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: 'ABCD-EFGH-JKLM',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.required;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              PinField(
                controller: _pinController,
                label: l10n.newPin,
                textInputAction: TextInputAction.next,
                validator: _validatePin,
              ),
              const SizedBox(height: 12),
              PinField(
                controller: _confirmController,
                label: l10n.confirmNewPin,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                validator: (value) {
                  final formatError = _validatePin(value);
                  if (formatError != null) return formatError;
                  if (value != _pinController.text) return l10n.pinMismatch;
                  return null;
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: scheme.error)),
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
                    : Text(l10n.saveNewPin),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
