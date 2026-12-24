import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/error_messages.dart';
import '../../core/l10n/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../core/l10n/model_labels.dart';
import '../../data/remote/api_client.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/expense_repository.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/expense_category.dart';
import '../../domain/validators/myanmar_phone.dart';
import '../../providers.dart';
import '../auth/auth_controller.dart';
import '../auth/widgets/language_selector.dart';
import '../expenses/widgets/category_icon.dart';
import '../expenses/widgets/category_name_dialog.dart';
import '../auth/widgets/pin_field.dart';
import 'widgets/online_booking_settings_card.dart';
import '../sync/widgets/read_only_banner.dart';
import '../sync/widgets/sync_status.dart';

/// Language, biometric unlock and PIN change.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _changePinKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _changingPin = false;
  bool _updatingBiometric = false;
  bool _savingPhone = false;
  bool _savingAccount = false;
  bool _phoneInitialized = false;
  String? _pinError;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleBiometric(bool enabled) async {
    if (_updatingBiometric) return;
    final l10n = context.l10n;
    setState(() => _updatingBiometric = true);

    try {
      await ref
          .read(authControllerProvider.notifier)
          .setBiometricEnabled(enabled: enabled, reason: l10n.biometricReason);
    } on BiometricAuthFailedException {
      _showMessage(l10n.biometricFailed);
    } on BiometricUnavailableException {
      _showMessage(l10n.biometricUnavailable);
    } catch (_) {
      _showMessage(l10n.genericError);
    } finally {
      if (mounted) setState(() => _updatingBiometric = false);
    }
  }

  String? _validatePin(String? value) {
    if (!RegExp(r'^\d{6}$').hasMatch(value ?? '')) {
      return context.l10n.pinFormat;
    }
    return null;
  }

  Future<void> _saveOwnerPhone() async {
    if (_savingPhone) return;
    final l10n = context.l10n;
    final value = _phoneController.text.trim();

    if (value.isNotEmpty && !isValidMyanmarPhone(value)) {
      _showMessage(l10n.ownerPhoneInvalid);
      return;
    }

    setState(() => _savingPhone = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .setOwnerPhone(value.isEmpty ? null : value);
      _showMessage(l10n.ownerPhoneSaved);
      unawaited(ref.read(syncControllerProvider.notifier).syncNow());
    } catch (_) {
      _showMessage(l10n.genericError);
    } finally {
      if (mounted) setState(() => _savingPhone = false);
    }
  }

  Future<void> _editAccount(AppSettings settings) async {
    if (_savingAccount) return;
    final result = await showDialog<({String ownerName, String phone})>(
      context: context,
      builder: (_) => _EditAccountDialog(
        initialName: settings.ownerName ?? '',
        initialPhone: settings.accountPhone ?? '',
      ),
    );
    if (result == null || !mounted) return;

    final l10n = context.l10n;
    setState(() => _savingAccount = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateAccount(ownerName: result.ownerName, phone: result.phone);
      _showMessage(l10n.accountSaved);
    } on ApiException catch (error) {
      _showMessage(switch (error.code) {
        'PHONE_TAKEN' => l10n.accountPhoneTaken,
        'NETWORK_ERROR' => l10n.networkError,
        _ => error.message.isNotEmpty ? error.message : l10n.genericError,
      });
    } catch (_) {
      _showMessage(l10n.genericError);
    } finally {
      if (mounted) setState(() => _savingAccount = false);
    }
  }

  Future<void> _copyPublicLink() async {
    final message = context.l10n.linkCopied;
    final publicId = ref.read(settingsProvider).value?.publicId;
    await Clipboard.setData(
      ClipboardData(text: AppConfig.publicScheduleUrlFor(publicId)),
    );
    _showMessage(message);
  }

  Future<void> _changePin() async {
    if (_changingPin || !_changePinKey.currentState!.validate()) return;

    final l10n = context.l10n;
    setState(() {
      _changingPin = true;
      _pinError = null;
    });

    try {
      await ref
          .read(authControllerProvider.notifier)
          .changePin(
            currentPin: _currentController.text,
            newPin: _newController.text,
          );
    } on InvalidCurrentPinException {
      if (mounted) setState(() => _pinError = l10n.currentPinWrong);
    } on PinValidationException catch (error) {
      if (mounted) {
        setState(() => _pinError = localizedError(context, error.code));
      }
    } catch (_) {
      if (mounted) setState(() => _pinError = l10n.genericError);
    } finally {
      if (mounted) setState(() => _changingPin = false);
    }
  }

  Future<void> _addCategory() async {
    final l10n = context.l10n;
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const CategoryNameDialog(
        fieldKey: Key('settingsCategoryNameField'),
        confirmKey: Key('settingsConfirmAddCategory'),
      ),
    );
    if (name == null || !mounted) return;

    try {
      await ref.read(expenseRepositoryProvider).createCustomCategory(name);
      _showMessage(l10n.categoryAdded);
    } on ExpenseValidationException catch (error) {
      _showMessage(localizedErrorOf(l10n, error.errors.values.first));
    } catch (_) {
      _showMessage(l10n.genericError);
    }
  }

  Future<void> _deleteCategory(ExpenseCategory category) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteCategoryQuestion),
        content: Text(l10n.deleteCategoryHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.close),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.deleteCategory),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref
          .read(expenseRepositoryProvider)
          .softDeleteCustomCategory(category.value);
      _showMessage(l10n.categoryDeleted);
    } catch (_) {
      _showMessage(l10n.genericError);
    }
  }

  Future<void> _signOut() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.signOutQuestion),
        content: Text(l10n.signOutHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.close),
          ),
          FilledButton(
            key: const Key('confirmSignOut'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(authControllerProvider.notifier).signOut();
  }

  String _planLabel(AppLocalizations l10n, String? plan, {int? months}) {
    if (plan == null) return '—';
    if (plan == 'monthly') {
      if (months != null && months > 1) return l10n.planDuration(months);
      return l10n.planMonthly;
    }
    if (plan == 'yearly') {
      if (months != null && months > 12) return l10n.planDuration(months);
      return l10n.planYearly;
    }
    if (plan == 'trial') return l10n.planTrial;
    final match = RegExp(r'(\d+)m$').firstMatch(plan);
    final resolved =
        months ?? (match == null ? null : int.tryParse(match.group(1)!));
    if (resolved != null && resolved > 0) return l10n.planDuration(resolved);
    return plan;
  }

  String _accessLabel(AppLocalizations l10n, AppSettings? settings) {
    if (settings == null) return '—';
    if (settings.isSuspended) return l10n.accessSuspended;
    if (settings.isExpired) return l10n.accessExpired;
    return l10n.accessActive;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final settings = ref.watch(settingsProvider).value;
    final themeMode = settings?.themeMode ?? 'system';
    final customCategories =
        (ref.watch(expenseCategoriesProvider).value ?? const [])
            .where((category) => !category.isDefault)
            .toList();

    if (!_phoneInitialized && settings != null) {
      if (_phoneController.text.isEmpty) {
        _phoneController.text = settings.ownerPhone ?? '';
      }
      _phoneInitialized = true;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _SectionHeader(title: l10n.language),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: const LanguageSelector(),
            ),
          ),
          Divider(color: scheme.outlineVariant),
          _SectionHeader(title: l10n.appearance),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SegmentedButton<String>(
                key: const Key('themeSelector'),
                segments: [
                  ButtonSegment(
                    value: 'system',
                    label: Text(l10n.themeSystem),
                    icon: const Icon(Icons.brightness_auto),
                  ),
                  ButtonSegment(
                    value: 'light',
                    label: Text(l10n.themeLight),
                    icon: const Icon(Icons.light_mode),
                  ),
                  ButtonSegment(
                    value: 'dark',
                    label: Text(l10n.themeDark),
                    icon: const Icon(Icons.dark_mode),
                  ),
                ],
                selected: {themeMode},
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  final next = selection.first;
                  if (next == themeMode) return;
                  ref.read(authControllerProvider.notifier).setThemeMode(next);
                },
              ),
            ),
          ),
          Divider(color: scheme.outlineVariant),
          _SectionHeader(title: l10n.expenseCategories),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              l10n.customCategoryHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final category in customCategories)
            ListTile(
              leading: Icon(category.icon),
              title: Text(category.label(context)),
              trailing: IconButton(
                tooltip: l10n.deleteCategory,
                onPressed: (settings?.isReadOnly ?? false)
                    ? null
                    : () => _deleteCategory(category),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          ListTile(
            key: const Key('addCategoryTile'),
            leading: const Icon(Icons.add_circle_outline),
            title: Text(l10n.newCategory),
            onTap: (settings?.isReadOnly ?? false) ? null : _addCategory,
          ),
          Divider(color: scheme.outlineVariant),
          _SectionHeader(title: l10n.account),
          if (settings != null) ...[
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(settings.ownerName ?? '—'),
              subtitle: Text(settings.accountPhone ?? '—'),
              trailing: IconButton(
                key: const Key('editAccountButton'),
                tooltip: l10n.editAccount,
                onPressed: _savingAccount ? null : () => _editAccount(settings),
                icon: _savingAccount
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.edit_outlined),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.stadium_outlined),
              title: Text(settings.fieldName ?? '—'),
              subtitle: Text(l10n.accountNote),
            ),
          ],
          _SectionHeader(title: l10n.subscription),
          if (settings != null) ...[
            ListTile(
              leading: const Icon(Icons.workspace_premium_outlined),
              title: Text(
                '${_planLabel(l10n, settings.subscriptionPlan, months: settings.subscriptionMonths)} · ${_accessLabel(l10n, settings)}',
              ),
              subtitle: settings.subscriptionExpiresAt == null
                  ? null
                  : Text(
                      l10n.expiresOn(
                        formatSyncTimestamp(
                          settings.subscriptionExpiresAt!,
                          locale: Localizations.localeOf(context).languageCode,
                        ),
                      ),
                    ),
            ),
          ],
          ListTile(
            key: const Key('billingTile'),
            leading: const Icon(Icons.payments_outlined),
            title: Text(l10n.manageSubscription),
            subtitle: Text(l10n.billingHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/billing'),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ReadOnlyBanner(),
          ),
          Divider(color: scheme.outlineVariant),
          _SectionHeader(title: l10n.publicPage),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              l10n.publicPageHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              key: const Key('ownerPhoneField'),
              controller: _phoneController,
              enabled: !(settings?.isReadOnly ?? false),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.ownerPhone,
                helperText: l10n.ownerPhoneHint,
                helperMaxLines: 3,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                key: const Key('saveOwnerPhone'),
                onPressed: _savingPhone || (settings?.isReadOnly ?? false)
                    ? null
                    : _saveOwnerPhone,
                icon: _savingPhone
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(l10n.save),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.link),
            title: Text(l10n.publicLink),
            subtitle: SelectableText(
              AppConfig.publicScheduleUrlFor(settings?.publicId),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.copy),
              tooltip: l10n.copyLink,
              onPressed: _copyPublicLink,
            ),
          ),
          Divider(color: scheme.outlineVariant),
          _SectionHeader(title: l10n.onlineBookingSettings),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              l10n.onlineBookingSettingsHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          if (settings != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: OnlineBookingSettingsCard(
                settings: settings,
                readOnly: settings.isReadOnly,
              ),
            ),
          ListTile(
            key: const Key('onlineBookingsTile'),
            leading: const Icon(Icons.fact_check_outlined),
            title: Text(l10n.onlineBookingRequests),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/online-bookings'),
          ),
          Divider(color: scheme.outlineVariant),
          _SectionHeader(title: l10n.contactAdminTitle),
          const _ContactAdminTile(),
          Divider(color: scheme.outlineVariant),
          _SectionHeader(title: l10n.sync),
          const SyncSettingsTile(),
          Divider(color: scheme.outlineVariant),
          _SectionHeader(title: l10n.security),
          SwitchListTile.adaptive(
            value: auth.biometricEnabled,
            onChanged: auth.biometricAvailable && !_updatingBiometric
                ? _toggleBiometric
                : null,
            title: Text(l10n.biometric),
            subtitle: Text(
              auth.biometricAvailable
                  ? l10n.biometricHint
                  : l10n.biometricUnavailable,
            ),
          ),
          ExpansionTile(
            leading: const Icon(Icons.password),
            title: Text(l10n.changePin),
            subtitle: Text(l10n.changePinHint),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Form(
                key: _changePinKey,
                child: Column(
                  children: [
                    PinField(
                      controller: _currentController,
                      label: l10n.currentPin,
                      textInputAction: TextInputAction.next,
                      validator: _validatePin,
                    ),
                    const SizedBox(height: 12),
                    PinField(
                      controller: _newController,
                      label: l10n.newPin,
                      textInputAction: TextInputAction.next,
                      validator: _validatePin,
                    ),
                    const SizedBox(height: 12),
                    PinField(
                      controller: _confirmController,
                      label: l10n.confirmNewPin,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _changePin(),
                      validator: (value) {
                        final formatError = _validatePin(value);
                        if (formatError != null) return formatError;
                        if (value != _newController.text) {
                          return l10n.pinMismatch;
                        }
                        return null;
                      },
                    ),
                    if (_pinError != null) ...[
                      const SizedBox(height: 8),
                      Text(_pinError!, style: TextStyle(color: scheme.error)),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _changingPin ? null : _changePin,
                      child: _changingPin
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.changePin),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(color: scheme.outlineVariant),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: OutlinedButton.icon(
              key: const Key('signOutButton'),
              onPressed: _signOut,
              icon: const Icon(Icons.logout),
              label: Text(l10n.signOut),
              style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 6),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditAccountDialog extends StatefulWidget {
  const _EditAccountDialog({
    required this.initialName,
    required this.initialPhone,
  });

  final String initialName;
  final String initialPhone;

  @override
  State<_EditAccountDialog> createState() => _EditAccountDialogState();
}

class _EditAccountDialogState extends State<_EditAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _phoneController = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop((
      ownerName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.editAccountTitle),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('editAccountNameField'),
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.ownerName,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (value) {
                  final text = (value ?? '').trim();
                  if (text.isEmpty) return l10n.required;
                  if (text.length > 100) return l10n.accountNameInvalid;
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('editAccountPhoneField'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.phoneNumber,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  final phone = (value ?? '').trim();
                  if (!isValidMyanmarPhone(phone)) {
                    return l10n.phoneFormat;
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
        FilledButton(
          key: const Key('saveAccountButton'),
          onPressed: _submit,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// Support chat entry with a server-side unread badge for admin replies.
class _ContactAdminTile extends ConsumerStatefulWidget {
  const _ContactAdminTile();

  @override
  ConsumerState<_ContactAdminTile> createState() => _ContactAdminTileState();
}

class _ContactAdminTileState extends ConsumerState<_ContactAdminTile> {
  int _unread = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(_refreshUnread);
  }

  Future<void> _refreshUnread() async {
    try {
      final unread = await ref.read(syncApiProvider).fetchSupportUnread();
      if (!mounted) return;
      setState(() => _unread = unread);
    } catch (_) {
      // The badge is best-effort; the chat screen still works.
    }
  }

  Future<void> _openChat() async {
    if (mounted) {
      await context.push('/support');
    }
    if (mounted) await _refreshUnread();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      key: const Key('contactAdminTile'),
      leading: const Icon(Icons.support_agent_rounded),
      title: Text(l10n.contactAdminTitle),
      subtitle: Text(l10n.contactAdminHint),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_unread > 0)
            Container(
              key: const Key('contactAdminUnreadBadge'),
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: scheme.error,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                _unread > 99 ? '99+' : '$_unread',
                style: TextStyle(
                  color: scheme.onError,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: _openChat,
    );
  }
}
