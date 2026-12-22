import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../data/remote/api_client.dart';
import '../../providers.dart';
import 'widgets/language_selector.dart';

enum _AccountMode { login, register }

/// First launch / signed-out screen: phone + password account login/register.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ownerNameController = TextEditingController();
  final _fieldNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  _AccountMode _mode = _AccountMode.login;
  bool _saving = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _ownerNameController.dispose();
    _fieldNameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final controller = ref.read(authControllerProvider.notifier);
      if (_mode == _AccountMode.register) {
        await controller.register(
          ownerName: _ownerNameController.text.trim(),
          fieldName: _fieldNameController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await controller.login(
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
        );
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = _messageFor(error));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = context.l10n.genericError);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _messageFor(ApiException error) {
    final l10n = context.l10n;
    return switch (error.code) {
      'PHONE_TAKEN' => l10n.accountPhoneTaken,
      'INVALID_CREDENTIALS' => l10n.invalidCredentials,
      'NETWORK_ERROR' => l10n.networkError,
      _ => error.message.isNotEmpty ? error.message : l10n.genericError,
    };
  }

  String? _validatePhone(String? value) {
    final phone = (value ?? '').trim();
    if (!RegExp(r'^[0-9+\-\s()]{6,30}$').hasMatch(phone)) {
      return context.l10n.phoneFormat;
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.length < 6) return context.l10n.passwordTooShort;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final isRegister = _mode == _AccountMode.register;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.appTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                l10n.accountTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.accountSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: LanguageSelector(),
              ),
              const SizedBox(height: 24),
              SegmentedButton<_AccountMode>(
                segments: [
                  ButtonSegment(
                    value: _AccountMode.login,
                    label: Text(l10n.loginTab),
                  ),
                  ButtonSegment(
                    value: _AccountMode.register,
                    label: Text(l10n.registerTab),
                  ),
                ],
                selected: {_mode},
                showSelectedIcon: false,
                onSelectionChanged: _saving
                    ? null
                    : (selection) {
                        setState(() {
                          _mode = selection.first;
                          _error = null;
                        });
                        _formKey.currentState?.reset();
                      },
              ),
              const SizedBox(height: 20),
              Text(
                isRegister ? l10n.registerTitle : l10n.loginTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isRegister ? l10n.registerSubtitle : l10n.loginSubtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (isRegister) ...[
                TextFormField(
                  key: const Key('accountOwnerNameField'),
                  controller: _ownerNameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.ownerName,
                    prefixIcon: const Icon(Icons.person_outline),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty) return l10n.required;
                    if (text.length > 100) return l10n.genericError;
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('accountFieldNameField'),
                  controller: _fieldNameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.fieldName,
                    prefixIcon: const Icon(Icons.stadium_outlined),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty) return l10n.required;
                    if (text.length > 120) return l10n.genericError;
                    return null;
                  },
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                key: const Key('accountPhoneField'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.phoneNumber,
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: _validatePhone,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('accountPasswordField'),
                controller: _passwordController,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.password,
                  helperText: isRegister ? l10n.passwordHint : null,
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure ? Icons.visibility : Icons.visibility_off,
                    ),
                    tooltip: l10n.password,
                  ),
                ),
                validator: _validatePassword,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: scheme.error)),
              ],
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('accountSubmitButton'),
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isRegister ? l10n.createAccount : l10n.signIn),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.accountNote,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
