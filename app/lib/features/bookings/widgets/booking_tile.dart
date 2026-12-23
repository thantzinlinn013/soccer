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

    final money = [
      formatMmk(booking.price),
      if (booking.hasDeposit)
        '${context.l10n.depositShort} ${formatMmk(booking.deposit!)}',
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: isNow ? 2 : null,
      color: isNow ? scheme.tertiaryContainer : null,
      shape: isNow
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.tertiary, width: 2),
            )
          : null,
      child: ListTile(
        onTap: onTap,
        isThreeLine: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        title: Text(
          booking.teamName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: cancelled
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: scheme.outline,
                )
              : null,
        ),
        subtitle: Text(
          '${formatTimeRange(booking.startTime, booking.endTime)}\n$money',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: cancelled ? scheme.outline : null),
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StatusChip(status: booking.status),
            if (isNow) ...[const SizedBox(height: 4), const NowBadge()],
          ],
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.tertiary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        context.l10n.now,
        style: TextStyle(
          color: scheme.onTertiary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
