import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/booking.dart';
import '../../../domain/models/booking_status.dart';
import 'status_chip.dart';

class BookingTile extends StatelessWidget {
  const BookingTile({
    super.key,
    required this.booking,
    required this.onTap,
    this.isNow = false,
  });

  final Booking booking;
  final VoidCallback onTap;

  /// Highlights the card when the current time falls inside this match.
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cancelled = booking.status == BookingStatus.cancelled;
    final accent = switch (booking.status) {
      BookingStatus.booked => scheme.primary,
      BookingStatus.completed => const Color(0xFF16A34A),
      BookingStatus.cancelled => scheme.error,
    };

    final money = booking.hasNoRefund
        ? context.l10n.onlineBookingPaidCancelled
        : [
            formatMmk(booking.price),
            if (booking.hasDeposit)
              '${context.l10n.depositShort} ${formatMmk(booking.deposit!)}',
            if (booking.isPaidOnline) context.l10n.onlinePaidBadge,
          ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: isNow ? scheme.tertiaryContainer : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isNow ? scheme.tertiary : scheme.outlineVariant,
          width: isNow ? 1.6 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 4,
                height: 46,
                decoration: BoxDecoration(
                  color: isNow ? scheme.tertiary : accent,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.teamName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        decoration: cancelled
                            ? TextDecoration.lineThrough
                            : null,
                        color: cancelled ? scheme.outline : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: isNow
                              ? scheme.onTertiaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            formatTimeRange(
                              booking.startTime,
                              booking.endTime,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isNow
                                  ? scheme.onTertiaryContainer
                                  : scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      money,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cancelled
                            ? scheme.outline
                            : (isNow
                                  ? scheme.onTertiaryContainer
                                  : scheme.primary),
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusChip(status: booking.status),
                  if (isNow) ...[
                    const SizedBox(height: 5),
                    const NowBadge(),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small "Now" marker used on the card/slot containing the current time.
class NowBadge extends StatelessWidget {
  const NowBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.tertiary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        context.l10n.now,
        style: TextStyle(
          color: scheme.onTertiary,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
