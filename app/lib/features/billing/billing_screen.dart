import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/design_system.dart';
import '../../data/remote/api_client.dart';
import '../../domain/models/billing.dart';
import '../../domain/models/owner_profile.dart';
import '../../domain/validators/myanmar_phone.dart';
import '../../providers.dart';
import '../support/contact_admin_actions.dart';

/// Subscription status, platform transfer details, payment notice submission
/// and the owner's payment history.
class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({super.key});

  @override
  ConsumerState<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends ConsumerState<BillingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _senderNameController = TextEditingController();
  final _senderPhoneController = TextEditingController();
  final _referenceController = TextEditingController();
  final _noteController = TextEditingController();
  final _customMonthsController = TextEditingController(text: '1');

  PlatformInfo? _platform;
  OwnerProfile? _profile;
  List<PaymentRecord> _payments = const [];
  String _plan = 'monthly';
  String _method = 'kbzpay';
  bool _loading = true;
  bool _submitting = false;
  String? _deletingId;
  String? _error;
  String? _success;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _senderNameController.dispose();
    _senderPhoneController.dispose();
    _referenceController.dispose();
    _noteController.dispose();
    _customMonthsController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final api = ref.read(syncApiProvider);
    try {
      final platform = await api.fetchPlatformInfo();
      final profile = await api.fetchProfile();
      await ref.read(authRepositoryProvider).saveAccountProfile(profile);
      List<PaymentRecord> payments = const [];
      try {
        payments = await api.fetchPayments();
      } on ApiException catch (error) {
        if (error.isAuthError) rethrow;
        // History is secondary; still show pricing/transfer details.
      }
      if (!mounted) return;
      setState(() {
        _platform = platform;
        _profile = profile;
        _payments = payments;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.isNetworkError
            ? context.l10n.networkError
            : error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = context.l10n.genericError;
      });
    }
  }

  int? _parseCustomMonths() {
    final value = int.tryParse(_customMonthsController.text.trim());
    if (value == null || value < 1 || value > 120) return null;
    return value;
  }

  Future<void> _submit() async {
    final platform = _platform;
    if (platform == null || _submitting) return;
    final profile = _profile;
    if (profile == null || !profile.pricingConfigured) {
      setState(() => _error = context.l10n.pricingNotConfiguredError);
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final customMonths = _plan == 'custom' ? _parseCustomMonths() : null;
    if (_plan == 'custom' && customMonths == null) return;

    setState(() {
      _submitting = true;
      _error = null;
      _success = null;
    });

    try {
      final payment = await ref
          .read(syncApiProvider)
          .submitPayment(
            plan: _plan,
            durationMonths: customMonths,
            method: _method,
            senderPhone: _senderPhoneController.text.trim(),
            senderName: _senderNameController.text.trim(),
            reference: _referenceController.text.trim().isEmpty
                ? null
                : _referenceController.text.trim(),
            note: _noteController.text.trim().isEmpty
                ? null
                : _noteController.text.trim(),
          );
      if (!mounted) return;
      setState(() {
        _payments = [payment, ..._payments];
        _success = context.l10n.paymentSubmitted;
        _referenceController.clear();
        _noteController.clear();
        _submitting = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = switch (error.code) {
          'PRICING_NOT_SET' => context.l10n.pricingNotConfiguredError,
          'PAYMENT_PENDING_EXISTS' => context.l10n.pendingPaymentExists,
          'NETWORK_ERROR' => context.l10n.networkError,
          _ =>
            error.message.isNotEmpty
                ? error.message
                : context.l10n.genericError,
        };
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = context.l10n.genericError;
      });
    }
  }

  Future<void> _deletePayment(PaymentRecord payment) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(l10n.paymentDeleteQuestion),
          content: Text(l10n.paymentDeleteHint),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.discard),
            ),
            FilledButton(
              key: const Key('confirmDeletePayment'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              child: Text(l10n.paymentDelete),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _deletingId = payment.id;
      _error = null;
      _success = null;
    });
    try {
      await ref.read(syncApiProvider).deletePayment(payment.id);
      if (!mounted) return;
      setState(() {
        _payments = _payments
            .where((item) => item.id != payment.id)
            .toList(growable: false);
        _deletingId = null;
        _success = l10n.paymentDeleted;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _deletingId = null;
        _error = switch (error.code) {
          'PAYMENT_REVIEW_PENDING' => l10n.paymentDeletePending,
          'NETWORK_ERROR' => l10n.networkError,
          _ => error.message.isNotEmpty ? error.message : l10n.genericError,
        };
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _deletingId = null;
        _error = l10n.genericError;
      });
    }
  }

  int? _monthsFromPlanId(String plan) {
    final match = RegExp(r'(\d+)m$').firstMatch(plan);
    return match == null ? null : int.tryParse(match.group(1)!);
  }

  String _planLabel(
    AppLocalizations l10n,
    String? plan, {
    int? durationMonths,
  }) {
    if (plan == null) return '—';
    if (plan == 'monthly') return l10n.planMonthly;
    if (plan == 'yearly') return l10n.planYearly;
    if (plan == 'trial') return l10n.planTrial;
    final months = durationMonths ?? _monthsFromPlanId(plan);
    if (plan == 'custom' || plan.startsWith('custom-')) {
      if (months != null && months > 0) {
        return '${l10n.customMonthsOption} · ${l10n.planDuration(months)}';
      }
      return l10n.customMonthsOption;
    }
    if (months != null && months > 0) return l10n.planDuration(months);
    return plan;
  }

  String _paymentStatusLabel(AppLocalizations l10n, String status) {
    return switch (status) {
      'approved' => l10n.paymentApproved,
      'rejected' => l10n.paymentRejected,
      _ => l10n.paymentPending,
    };
  }

  String _methodLabel(AppLocalizations l10n, String method) {
    return switch (method) {
      'wavepay' => l10n.wavepay,
      'bank' => l10n.bankTransfer,
      _ => l10n.kbzpay,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider).value;
    final platform = _platform;
    final profile = _profile;
    final customRate = profile?.location?.monthlyPrice ?? 0;
    final pricingConfigured = profile?.pricingConfigured ?? false;
    final customMonths = _plan == 'custom' ? _parseCustomMonths() : null;
    final selectedPrice = _plan == 'custom'
        ? (customMonths == null ? 0 : customRate * customMonths)
        : customRate;
    final selectedMonths = _plan == 'custom' ? customMonths : 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.billing),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                AppGradientCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.subscriptionStatus,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: Colors.white.withValues(alpha: 0.84),
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.workspace_premium_outlined,
                              color: Colors.white,
                              size: 21,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(
                        label: l10n.currentPlan,
                        value: _planLabel(l10n, settings?.subscriptionPlan),
                        onDark: true,
                      ),
                      _InfoRow(
                        label: l10n.subscriptionStatus,
                        value: switch (settings?.accessMode) {
                          'suspended' => l10n.accessSuspended,
                          'expired' => l10n.accessExpired,
                          _ =>
                            (settings?.isExpired ?? false)
                                ? l10n.accessExpired
                                : l10n.accessActive,
                        },
                        onDark: true,
                      ),
                      if (settings?.subscriptionExpiresAt != null)
                        _InfoRow(
                          label: l10n.subscriptionExpires,
                          value: formatSyncTimestamp(
                            settings!.subscriptionExpiresAt!,
                            locale: Localizations.localeOf(context)
                                .languageCode,
                          ),
                          onDark: true,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_error != null) ...[
                  Text(_error!, style: TextStyle(color: scheme.error)),
                  const SizedBox(height: 12),
                ],
                if (_success != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _success!,
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (platform != null && profile != null)
                  ..._buildPlatformSection(
                    context,
                    platform,
                    profile,
                    pricingConfigured,
                    selectedPrice,
                    selectedMonths,
                  ),
                const SizedBox(height: 24),
                Text(l10n.paymentHistory, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                if (_payments.isEmpty)
                  Text(
                    l10n.noPayments,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                else
                  ..._payments.map(
                    (payment) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppIconBadge(
                              icon: Icons.receipt_long_rounded,
                              size: 40,
                              backgroundColor: scheme.primaryContainer,
                              foregroundColor: scheme.primary,
                              borderRadius: 12,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${_planLabel(l10n, payment.plan, durationMonths: payment.durationMonths > 0 ? payment.durationMonths : null)} · ${formatMmk(payment.amount)}',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_methodLabel(l10n, payment.method)} · '
                                    '${formatSyncTimestamp(payment.createdAt, locale: Localizations.localeOf(context).languageCode)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  if (payment.senderName.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      '${l10n.senderName}: ${payment.senderName} · ${payment.senderPhone}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                  if (payment.reference != null &&
                                      payment.reference!.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      '${l10n.reference}: ${payment.reference}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                  if (payment.reviewNote != null &&
                                      payment.reviewNote!.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.paymentReviewNote(
                                        payment.reviewNote!,
                                      ),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: switch (payment.status) {
                                      'approved' => scheme.primaryContainer,
                                      'rejected' => scheme.errorContainer,
                                      _ => scheme.tertiaryContainer,
                                    },
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    _paymentStatusLabel(l10n, payment.status),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: switch (payment.status) {
                                        'approved' => scheme.primary,
                                        'rejected' => scheme.error,
                                        _ => scheme.onTertiaryContainer,
                                      },
                                    ),
                                  ),
                                ),
                                if (payment.status != 'pending')
                                  IconButton(
                                    key: Key('deletePayment_${payment.id}'),
                                    tooltip: l10n.paymentDelete,
                                    visualDensity: VisualDensity.compact,
                                    onPressed: _deletingId == payment.id
                                        ? null
                                        : () => _deletePayment(payment),
                                    icon: _deletingId == payment.id
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Icon(
                                            Icons.delete_outline_rounded,
                                            color: scheme.error,
                                          ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  List<Widget> _buildPlatformSection(
    BuildContext context,
    PlatformInfo platform,
    OwnerProfile profile,
    bool pricingConfigured,
    int selectedPrice,
    int? selectedMonths,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final location = profile.location;
    final monthlyRate = location?.monthlyPrice ?? 0;

    final locationCard = Card(
      key: const Key('billingLocationCard'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            AppIconBadge(
              icon: Icons.location_on_outlined,
              size: 40,
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.primary,
              borderRadius: 12,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.billingLocation,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    location?.displayName ?? l10n.billingLocationUnassigned,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    location == null
                        ? l10n.locationNotAssigned
                        : location.hasConfiguredPrice
                        ? '${l10n.billingMonthlyFee}: ${formatMmk(monthlyRate)}/${l10n.perMonth}'
                        : l10n.billingFeeNotSet,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: location != null && location.hasConfiguredPrice
                          ? scheme.primary
                          : scheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (!pricingConfigured) {
      return [
        locationCard,
        Card(
          key: const Key('pricingNotConfiguredCard'),
          elevation: 0,
          color: scheme.tertiaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              location == null
                  ? l10n.locationNotAssigned
                  : l10n.pricingNotSetForLocation,
              style: TextStyle(color: scheme.onTertiaryContainer),
            ),
          ),
        ),
        Card(
          key: const Key('contactAdminCard'),
          margin: const EdgeInsets.only(top: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.contactAdminTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ContactAdminActions(platform: platform),
              ],
            ),
          ),
        ),
      ];
    }

    final transferLines = <Widget>[];
    if (platform.kbzpayName.isNotEmpty || platform.kbzpayPhone.isNotEmpty) {
      transferLines.add(
        _MethodBlock(
          title: l10n.kbzpay,
          lines: [
            if (platform.kbzpayName.isNotEmpty)
              '${l10n.accountName}: ${platform.kbzpayName}',
            if (platform.kbzpayPhone.isNotEmpty)
              '${l10n.phoneNumber}: ${platform.kbzpayPhone}',
          ],
        ),
      );
    }
    if (platform.wavepayName.isNotEmpty || platform.wavepayPhone.isNotEmpty) {
      transferLines.add(
        _MethodBlock(
          title: l10n.wavepay,
          lines: [
            if (platform.wavepayName.isNotEmpty)
              '${l10n.accountName}: ${platform.wavepayName}',
            if (platform.wavepayPhone.isNotEmpty)
              '${l10n.phoneNumber}: ${platform.wavepayPhone}',
          ],
        ),
      );
    }
    if (platform.bankName.isNotEmpty ||
        platform.bankAccountName.isNotEmpty ||
        platform.bankAccountNumber.isNotEmpty) {
      transferLines.add(
        _MethodBlock(
          title: l10n.bankTransfer,
          lines: [
            if (platform.bankName.isNotEmpty)
              '${l10n.bankName}: ${platform.bankName}',
            if (platform.bankAccountName.isNotEmpty)
              '${l10n.accountName}: ${platform.bankAccountName}',
            if (platform.bankAccountNumber.isNotEmpty)
              '${l10n.accountNumber}: ${platform.bankAccountNumber}',
          ],
        ),
      );
    }

    final customRate = monthlyRate;
    final customMonths = _parseCustomMonths();
    final hasPendingNotice = _payments.any(
      (payment) => payment.status == 'pending',
    );

    return [
      locationCard,
      Text(l10n.platformPlans, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ChoiceChip(
            key: const Key('monthlyPlanChip'),
            label: Text('${l10n.planDuration(1)} · ${formatMmk(monthlyRate)}'),
            selected: _plan == 'monthly',
            onSelected: _submitting
                ? null
                : (_) => setState(() => _plan = 'monthly'),
          ),
          ChoiceChip(
            key: const Key('customPlanChip'),
            label: Text(
              '${l10n.customMonthsOption} · ${formatMmk(customRate)}/${l10n.perMonth}',
            ),
            selected: _plan == 'custom',
            onSelected: _submitting
                ? null
                : (_) => setState(() => _plan = 'custom'),
          ),
        ],
      ),
      if (platform.instructions.isNotEmpty) ...[
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.paymentInstructions,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  platform.instructions,
                  style: TextStyle(color: scheme.onPrimaryContainer),
                ),
              ],
            ),
          ),
        ),
      ],
      if (transferLines.isNotEmpty) ...[
        const SizedBox(height: 12),
        ...transferLines,
      ],
      const SizedBox(height: 16),
      if (hasPendingNotice)
        Card(
          key: const Key('pendingPaymentNotice'),
          elevation: 0,
          color: scheme.tertiaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.pendingPaymentExists,
              style: TextStyle(color: scheme.onTertiaryContainer),
            ),
          ),
        )
      else
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.submitPaymentHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              if (_plan == 'custom' && customRate > 0) ...[
                TextFormField(
                  key: const Key('customMonthsField'),
                  controller: _customMonthsController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.customMonthsLabel,
                    prefixIcon: const Icon(Icons.calendar_month_outlined),
                  ),
                  validator: (value) {
                    final months = int.tryParse((value ?? '').trim());
                    if (months == null || months < 1 || months > 120) {
                      return l10n.customMonthsInvalid;
                    }
                    return null;
                  },
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                Container(
                  key: const Key('customMonthsBreakdown'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    customMonths == null
                        ? l10n.customMonthsInvalid
                        : l10n.customPaymentBreakdown(
                            l10n.planDuration(customMonths),
                            formatMmk(customRate),
                            formatMmk(customRate * customMonths),
                          ),
                    style: TextStyle(color: scheme.onSecondaryContainer),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                '${l10n.paymentPlan}: ${_planLabel(l10n, _plan, durationMonths: selectedMonths)} · ${formatMmk(selectedPrice)}',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _method,
                decoration: InputDecoration(labelText: l10n.paymentMethod),
                items: [
                  DropdownMenuItem(value: 'kbzpay', child: Text(l10n.kbzpay)),
                  DropdownMenuItem(value: 'wavepay', child: Text(l10n.wavepay)),
                  DropdownMenuItem(
                    value: 'bank',
                    child: Text(l10n.bankTransfer),
                  ),
                ],
                onChanged: _submitting
                    ? null
                    : (value) {
                        if (value != null) setState(() => _method = value);
                      },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('paymentSenderNameField'),
                controller: _senderNameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.senderName,
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
                validator: (value) {
                  final name = (value ?? '').trim();
                  if (name.isEmpty) return l10n.required;
                  if (name.length > 100) return l10n.teamTooLong;
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('paymentSenderPhoneField'),
                controller: _senderPhoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l10n.senderPhone,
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
              const SizedBox(height: 12),
              TextFormField(
                controller: _referenceController,
                decoration: InputDecoration(labelText: l10n.reference),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: InputDecoration(labelText: l10n.paymentNote),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('submitPaymentButton'),
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined),
                label: Text(l10n.submitPayment),
              ),
            ],
          ),
        ),
    ];
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.onDark = false,
  });

  final String label;
  final String value;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: onDark
                    ? Colors.white.withValues(alpha: 0.78)
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: onDark ? Colors.white : scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MethodBlock extends StatelessWidget {
  const _MethodBlock({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            for (final line in lines)
              SelectableText(
                line,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
