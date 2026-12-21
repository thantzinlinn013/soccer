import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/booking.dart';
import '../../../domain/models/booking_status.dart';
import 'status_chip.dart';

class BookingTile extends StatelessWidget {
  const BookingTile({super.key, required this.booking, required this.onTap});

  final Booking booking;
  final VoidCallback onTap;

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
        trailing: StatusChip(status: booking.status),
      ),
    );
  }
}
