import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/design_system.dart';
import '../../data/remote/api_client.dart';
import '../../domain/models/online_booking.dart';
import '../../domain/models/online_booking_notice.dart';
import '../../providers.dart';
import '../sync/widgets/read_only_banner.dart';

String onlineBookingErrorText(AppLocalizations l10n, ApiException error) {
  return switch (error.code) {
    'NETWORK_ERROR' => l10n.networkError,
    'ONLINE_BOOKING_NOT_PENDING' => l10n.onlineBookingNotPending,
    'PAYMENT_NOT_SUBMITTED' => l10n.paymentNotSubmitted,
    'SLOT_TAKEN' => l10n.slotAlreadyTaken,
    'SLOT_PAST' => l10n.slotPast,
    'ONLINE_BOOKING_NOT_FOUND' => l10n.onlineBookingNotFound,
    'ONLINE_BOOKING_DISABLED' => l10n.onlineBookingDisabled,
    'ONLINE_BOOKING_NOT_DELETABLE' => l10n.onlineBookingNotDeletable,
    _ => error.message.isNotEmpty ? error.message : l10n.genericError,
  };
}

String onlineBookingStatusLabel(AppLocalizations l10n, String status) {
  return switch (status) {
    'awaiting_payment' => l10n.onlineStatusAwaitingPayment,
    'pending_review' => l10n.onlineStatusPendingReview,
    'confirmed' => l10n.onlineStatusConfirmed,
    'rejected' => l10n.onlineStatusRejected,
    'cancelled' => l10n.onlineStatusCancelled,
    'expired' => l10n.onlineStatusExpired,
    _ => status,
  };
}

Future<bool> _confirmDeleteOnlineBooking(
  BuildContext context,
  WidgetRef ref,
  OnlineBooking booking,
) async {
  if (booking.isDeleted || !booking.canDelete) return false;
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('deleteOnlineBookingDialog'),
      title: Text(l10n.deleteOnlineBookingQuestion),
      content: Text(l10n.deleteOnlineBookingHint),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.close),
        ),
        FilledButton(
          key: const Key('confirmDeleteOnlineBooking'),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
            foregroundColor: Theme.of(dialogContext).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.deleteOnlineBooking),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(onlineBookingRepositoryProvider).delete(booking.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.onlineBookingDeleted)));
    unawaited(ref.read(syncControllerProvider.notifier).syncNow());
    return true;
  } on ApiException catch (error) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(onlineBookingErrorText(l10n, error))),
      );
    return false;
  } catch (_) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.genericError)));
    return false;
  }
}

String onlineBookingAutoDeletedMessage(
  AppLocalizations l10n,
  OnlineBookingNotice notice,
) {
  return switch (notice.deleteReason) {
    'confirmed_ended' => l10n.onlineBookingAutoDeletedConfirmed,
    'pending_timeout' => l10n.onlineBookingAutoDeletedPendingTimeout,
    _ => l10n.onlineBookingAutoDeletedStale,
  };
}

class OnlineBookingsScreen extends ConsumerStatefulWidget {
  const OnlineBookingsScreen({super.key, this.initialStatus});

  final String? initialStatus;

  @override
  ConsumerState<OnlineBookingsScreen> createState() =>
      _OnlineBookingsScreenState();
}

class _OnlineBookingsScreenState extends ConsumerState<OnlineBookingsScreen> {
  static const _filters = <String?>[
    null,
    'pending_review',
    'awaiting_payment',
    'confirmed',
    'rejected',
    'cancelled',
    'expired',
  ];

  String? _filter;
  bool _refreshing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialStatus;
    _filter = _filters.contains(initial) ? initial : null;
    Future.microtask(_refresh);
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    final l10n = context.l10n;
    setState(() {
      _refreshing = true;
      _error = null;
    });
    try {
      await ref.read(onlineBookingRepositoryProvider).refresh();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = onlineBookingErrorText(l10n, error));
    } catch (_) {
      if (mounted) setState(() => _error = l10n.genericError);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _openDetail(OnlineBooking booking, bool readOnly) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _OnlineBookingDetailSheet(
        bookingId: booking.id,
        readOnly: readOnly,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final async = ref.watch(onlineBookingsProvider);
    final notices =
        ref.watch(onlineBookingNoticesProvider).value ??
        const <OnlineBookingNotice>[];
    final readOnly = ref.watch(readOnlyProvider);
    final all = async.value ?? const <OnlineBooking>[];
    final filtered = _filter == null
        ? all
        : all.where((booking) => booking.status == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.onlineBookingRequests),
        actions: [
          IconButton(
            key: const Key('refreshOnlineBookings'),
            tooltip: l10n.refresh,
            onPressed: _refreshing ? null : _refresh,
            icon: _refreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            const ReadOnlyBanner(),
            const SizedBox(height: 8),
            if (notices.isNotEmpty) ...[
              for (final notice in notices)
                _AutoDeletedNoticeBanner(
                  key: Key('onlineBookingNotice-${notice.id}'),
                  notice: notice,
                  onDismiss: () => ref
                      .read(onlineBookingRepositoryProvider)
                      .dismissNotice(notice.id),
                ),
              const SizedBox(height: 4),
            ],
            if (_error != null)
              Container(
                key: const Key('onlineBookingsError'),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.wifi_off_rounded, color: scheme.onErrorContainer),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _refreshing ? null : _refresh,
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final filter in _filters)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        key: Key('onlineFilter-${filter ?? 'all'}'),
                        label: Text(
                          filter == null
                              ? l10n.filterAll
                              : onlineBookingStatusLabel(l10n, filter),
                        ),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (async.isLoading && !async.hasValue)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filtered.isEmpty)
              AppEmptyState(
                icon: Icons.mark_email_read_outlined,
                message: l10n.onlineBookingsEmpty,
              )
            else
              ...filtered.map(
                (booking) => _OnlineBookingCard(
                  booking: booking,
                  readOnly: readOnly,
                  onTap: () => _openDetail(booking, readOnly),
                  onDelete: () async {
                    await _confirmDeleteOnlineBooking(context, ref, booking);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OnlineBookingCard extends StatelessWidget {
  const _OnlineBookingCard({
    required this.booking,
    required this.readOnly,
    required this.onTap,
    required this.onDelete,
  });

  final OnlineBooking booking;
  final bool readOnly;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final pending = booking.isPendingReview;
    final noRefund = booking.noRefund || booking.status == 'cancelled';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: pending ? scheme.primaryContainer.withValues(alpha: 0.45) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: pending ? scheme.primary : scheme.outlineVariant,
          width: pending ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        key: Key('onlineBookingCard-${booking.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      booking.teamName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(status: booking.status),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                '${formatDayLabel(booking.date, locale: locale)} · '
                '${formatTimeRange(booking.startTime, booking.endTime)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${formatMmk(booking.price)} · ${booking.phone}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (booking.payment != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${booking.payment!.senderName} · ${booking.payment!.transactionRef}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (noRefund && booking.status == 'cancelled') ...[
                const SizedBox(height: 6),
                Text(
                  l10n.onlineBookingPaidCancelled,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if (booking.canDelete) ...[
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    key: Key('deleteOnlineBooking-${booking.id}'),
                    onPressed: readOnly ? null : onDelete,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: Text(l10n.deleteOnlineBooking),
                    style: TextButton.styleFrom(
                      foregroundColor: scheme.error,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AutoDeletedNoticeBanner extends StatelessWidget {
  const _AutoDeletedNoticeBanner({
    super.key,
    required this.notice,
    required this.onDismiss,
  });

  final OnlineBookingNotice notice;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_delete_outlined,
            color: scheme.onSecondaryContainer,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.onlineBookingAutoDeletedTitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${notice.teamName} · '
                  '${formatDayLabel(notice.date, locale: locale)} '
                  '${formatTimeRange(notice.startTime, notice.endTime)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  onlineBookingAutoDeletedMessage(l10n, notice),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: Key('dismissOnlineBookingNotice-${notice.id}'),
            tooltip: l10n.dismiss,
            onPressed: onDismiss,
            icon: Icon(Icons.close, size: 18, color: scheme.onSecondaryContainer),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (status) {
      'confirmed' => (const Color(0xFFDCFCE7), const Color(0xFF166534)),
      'pending_review' => (const Color(0xFFFEF3C7), const Color(0xFF92400E)),
      'awaiting_payment' => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      'rejected' || 'cancelled' || 'expired' => (
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      _ => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        onlineBookingStatusLabel(context.l10n, status),
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _OnlineBookingDetailSheet extends ConsumerStatefulWidget {
  const _OnlineBookingDetailSheet({
    required this.bookingId,
    required this.readOnly,
  });

  final String bookingId;
  final bool readOnly;

  @override
  ConsumerState<_OnlineBookingDetailSheet> createState() =>
      _OnlineBookingDetailSheetState();
}

class _OnlineBookingDetailSheetState
    extends ConsumerState<_OnlineBookingDetailSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _review(OnlineBooking booking, {required bool approve}) async {
    if (_busy || widget.readOnly) return;
    final l10n = context.l10n;
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _ReviewDialog(booking: booking, approve: approve),
    );
    if (note == null || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repository = ref.read(onlineBookingRepositoryProvider);
      if (approve) {
        await repository.approve(booking.id, reviewNote: note);
      } else {
        await repository.reject(booking.id, reviewNote: note);
      }
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              approve ? l10n.onlineBookingApproved : l10n.onlineBookingRejected,
            ),
          ),
        );
      unawaited(ref.read(syncControllerProvider.notifier).syncNow());
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = onlineBookingErrorText(l10n, error));
    } catch (_) {
      if (mounted) setState(() => _error = l10n.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final all = ref.watch(onlineBookingsProvider).value ?? const <OnlineBooking>[];
    OnlineBooking? booking;
    for (final item in all) {
      if (item.id == widget.bookingId) {
        booking = item;
        break;
      }
    }

    if (booking == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.onlineBookingNotFound),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        ),
      );
    }

    final item = booking;
    final payment = item.payment;
    final noRefund = item.noRefund || (item.status == 'cancelled' && payment != null);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.teamName,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _StatusBadge(status: item.status),
              ],
            ),
            const SizedBox(height: 10),
            _DetailRow(
              icon: Icons.event_outlined,
              text:
                  '${formatDayLabel(item.date, locale: locale)} · '
                  '${formatTimeRange(item.startTime, item.endTime)}',
            ),
            _DetailRow(
              icon: Icons.payments_outlined,
              text: formatMmk(item.price),
            ),
            _DetailRow(
              icon: Icons.phone_outlined,
              label: l10n.customerPhone,
              text: item.phone,
            ),
            if (item.reviewNote != null && item.reviewNote!.isNotEmpty)
              _DetailRow(
                icon: Icons.sticky_note_2_outlined,
                label: l10n.reviewNoteLabel,
                text: item.reviewNote!,
              ),
            const SizedBox(height: 12),
            Divider(color: scheme.outlineVariant),
            const SizedBox(height: 8),
            Text(
              l10n.paymentSlip,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            if (payment == null)
              Text(
                l10n.paymentNotSubmitted,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else ...[
              _DetailRow(
                icon: Icons.person_outline,
                label: l10n.paymentSenderName,
                text: payment.senderName,
              ),
              _DetailRow(
                icon: Icons.phone_iphone_outlined,
                label: l10n.paymentSenderPhone,
                text: payment.senderPhone,
              ),
              _DetailRow(
                icon: Icons.tag,
                label: l10n.paymentReference,
                text: payment.transactionRef,
              ),
              _DetailRow(
                icon: Icons.schedule_outlined,
                label: l10n.paymentSubmittedAt,
                text: formatSyncTimestamp(payment.submittedAt, locale: locale),
              ),
              const SizedBox(height: 8),
              if (payment.slipImage != null &&
                  payment.slipImage!.trim().isNotEmpty)
                _SlipImage(value: payment.slipImage!)
              else
                Text(
                  l10n.noPaymentSlip,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
            if (noRefund) ...[
              const SizedBox(height: 12),
              Container(
                key: const Key('noRefundNoticeBox'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: scheme.onErrorContainer,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.noRefundNotice ?? l10n.noRefundNotice,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                key: const Key('onlineBookingActionError'),
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
              ),
            ],
            const SizedBox(height: 16),
            if (widget.readOnly && item.isActive)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: ReadOnlyBanner(),
              ),
            if (item.canApprove)
              FilledButton.icon(
                key: const Key('approveOnlineBooking'),
                onPressed: widget.readOnly || _busy
                    ? null
                    : () => _review(item, approve: true),
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(l10n.approvePayment),
              ),
            if (item.canApprove && item.canReject) const SizedBox(height: 8),
            if (item.canReject)
              OutlinedButton.icon(
                key: const Key('rejectOnlineBooking'),
                onPressed: widget.readOnly || _busy
                    ? null
                    : () => _review(item, approve: false),
                icon: const Icon(Icons.block_outlined),
                label: Text(l10n.rejectRequest),
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                ),
              ),
            if (item.canDelete) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('deleteOnlineBookingDetail'),
                onPressed: widget.readOnly || _busy
                    ? null
                    : () async {
                        final navigator = Navigator.of(context);
                        final deleted = await _confirmDeleteOnlineBooking(
                          context,
                          ref,
                          item,
                        );
                        if (deleted && navigator.mounted) navigator.pop();
                      },
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.deleteOnlineBooking),
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                ),
              ),
            ],
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text, this.label});

  final IconData icon;
  final String text;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null)
                  Text(
                    label!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlipImage extends StatelessWidget {
  const _SlipImage({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget fallback() => Container(
      height: 160,
      alignment: Alignment.center,
      color: scheme.surfaceContainerHighest,
      child: Icon(Icons.receipt_long_outlined, color: scheme.onSurfaceVariant),
    );

    Widget child;
    if (value.startsWith('data:image/')) {
      final comma = value.indexOf(',');
      try {
        final bytes = base64Decode(value.substring(comma + 1));
        child = Image.memory(
          bytes,
          height: 240,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => fallback(),
        );
      } catch (_) {
        child = fallback();
      }
    } else if (value.startsWith('http://') || value.startsWith('https://')) {
      child = Image.network(
        value,
        height: 240,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback(),
      );
    } else {
      child = fallback();
    }

    return Container(
      key: const Key('paymentSlipPreview'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog({required this.booking, required this.approve});

  final OnlineBooking booking;
  final bool approve;

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        widget.approve
            ? l10n.approveRequestQuestion
            : l10n.rejectRequestQuestion,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.approve
                  ? l10n.approveRequestHint(
                      widget.booking.teamName,
                      formatMmk(widget.booking.price),
                    )
                  : l10n.rejectRequestHint,
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('reviewNoteField'),
              controller: _noteController,
              maxLength: 500,
              maxLines: 2,
              decoration: InputDecoration(labelText: l10n.reviewNoteLabel),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
        FilledButton(
          key: Key(
            widget.approve
                ? 'confirmApproveOnlineBooking'
                : 'confirmRejectOnlineBooking',
          ),
          onPressed: () => Navigator.of(context).pop(_noteController.text),
          child: Text(
            widget.approve ? l10n.approvePayment : l10n.rejectRequest,
          ),
        ),
      ],
    );
  }
}
