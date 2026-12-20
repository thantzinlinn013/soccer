import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../data/remote/api_client.dart';
import '../../domain/models/billing.dart';
import '../../providers.dart';

/// Subscription status, platform transfer details, payment notice submission
/// and the owner's payment history.
class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({super.key});

  @override
  ConsumerState<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends ConsumerState<BillingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _senderPhoneController = TextEditingController();
  final _referenceController = TextEditingController();
  final _noteController = TextEditingController();

  PlatformInfo? _platform;
  List<PaymentRecord> _payments = const [];
  String _plan = 'monthly';
  String _method = 'kbzpay';
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  String? _success;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _senderPhoneController.dispose();
    _referenceController.dispose();
    _noteController.dispose();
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
        _payments = payments;
        if (platform.monthlyPrice <= 0 && platform.yearlyPrice > 0) {
          _plan = 'yearly';
        } else if (platform.yearlyPrice <= 0 && platform.monthlyPrice > 0) {
          _plan = 'monthly';
        }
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

  Future<void> _refreshProfile() async {
    try {
      final profile = await ref.read(syncApiProvider).fetchProfile();
      await ref.read(authRepositoryProvider).saveAccountProfile(profile);
    } catch (_) {
      // Best effort; the next sync refreshes it.
    }
  }

  Future<void> _submit() async {
    final platform = _platform;
    if (platform == null || _submitting) return;
    if (!platform.pricingConfigured) {
      setState(() => _error = context.l10n.pricingNotConfiguredError);
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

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
            method: _method,
            senderPhone: _senderPhoneController.text.trim(),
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
          'NETWORK_ERROR' => context.l10n.networkError,
          _ => error.message.isNotEmpty ? error.message : context.l10n.genericError,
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

  String _planLabel(AppLocalizations l10n, String? plan) {
    return switch (plan) {
      'monthly' => l10n.planMonthly,
      'yearly' => l10n.planYearly,
      'trial' => l10n.planTrial,
      _ => plan ?? '—',
    };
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
    final pricingConfigured = platform?.pricingConfigured ?? false;
    final selectedPrice = platform?.priceFor(_plan) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.billing),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _loading
                ? null
                : () async {
                    await _refreshProfile();
                    await _load();
                  },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Card(
                  elevation: 0,
                  color: scheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.subscriptionStatus,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _InfoRow(
                          label: l10n.currentPlan,
                          value: _planLabel(l10n, settings?.subscriptionPlan),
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
                        ),
                        if (settings?.subscriptionExpiresAt != null)
                          _InfoRow(
                            label: l10n.subscriptionExpires,
                            value: formatSyncTimestamp(
                              settings!.subscriptionExpiresAt!,
                              locale: Localizations.localeOf(
                                context,
                              ).languageCode,
                            ),
                          ),
                      ],
                    ),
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
                if (platform != null)
                  ..._buildPlatformSection(
                    context,
                    platform,
                    pricingConfigured,
                    selectedPrice,
                  ),
                const SizedBox(height: 24),
                Text(
                  l10n.paymentHistory,
                  style: theme.textTheme.titleMedium,
                ),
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
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(
                          '${_planLabel(l10n, payment.plan)} · ${formatMmk(payment.amount)}',
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_methodLabel(l10n, payment.method)} · '
                              '${formatSyncTimestamp(payment.createdAt, locale: Localizations.localeOf(context).languageCode)}',
                            ),
                            if (payment.reference != null &&
                                payment.reference!.isNotEmpty)
                              Text('${l10n.reference}: ${payment.reference}'),
                            if (payment.reviewNote != null &&
                                payment.reviewNote!.isNotEmpty)
                              Text(
                                l10n.paymentReviewNote(payment.reviewNote!),
                              ),
                          ],
                        ),
                        trailing: Text(
                          _paymentStatusLabel(l10n, payment.status),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: switch (payment.status) {
                              'approved' => scheme.primary,
                              'rejected' => scheme.error,
                              _ => scheme.tertiary,
                            },
                          ),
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
    bool pricingConfigured,
    int selectedPrice,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;

    if (!pricingConfigured) {
      return [
        Card(
          elevation: 0,
          color: const Color(0xFFFFF4D6),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.pricingNotSet),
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

    final planOptions = <String, int>{
      'monthly': platform.monthlyPrice,
      'yearly': platform.yearlyPrice,
    }..removeWhere((_, price) => price <= 0);
    if (planOptions.isEmpty) {
      return [
        Card(
          elevation: 0,
          color: const Color(0xFFFFF4D6),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.pricingNotSet),
          ),
        ),
      ];
    }

    return [
      Text(l10n.platformPlans, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final entry in planOptions.entries)
            ChoiceChip(
              label: Text(
                '${_planLabel(l10n, entry.key)} · ${formatMmk(entry.value)}',
              ),
              selected: _plan == entry.key,
              onSelected: _submitting
                  ? null
                  : (_) => setState(() => _plan = entry.key),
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
            Text(
              '${l10n.paymentPlan}: ${_planLabel(l10n, _plan)} · ${formatMmk(selectedPrice)}',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _method,
              decoration: InputDecoration(
                labelText: l10n.paymentMethod,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: 'kbzpay', child: Text(l10n.kbzpay)),
                DropdownMenuItem(value: 'wavepay', child: Text(l10n.wavepay)),
                DropdownMenuItem(value: 'bank', child: Text(l10n.bankTransfer)),
              ],
              onChanged: _submitting
                  ? null
                  : (value) {
                      if (value != null) setState(() => _method = value);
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
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                final phone = (value ?? '').trim();
                if (!RegExp(r'^[0-9+\-\s()]{6,30}$').hasMatch(phone)) {
                  return l10n.phoneFormat;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _referenceController,
              decoration: InputDecoration(
                labelText: l10n.reference,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.paymentNote,
                border: const OutlineInputBorder(),
              ),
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
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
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
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            for (final line in lines)
              SelectableText(line, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
