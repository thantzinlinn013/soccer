import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/model_labels.dart';
import '../../../domain/models/booking_status.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (status) {
      BookingStatus.booked => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      BookingStatus.completed => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      BookingStatus.cancelled => (
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label(context),
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
