import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/model_labels.dart';
import '../../../domain/models/booking_status.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (background, foreground) = switch (status) {
      BookingStatus.booked => (
        isDark ? const Color(0xFF1E3A8A) : const Color(0xFFDBEAFE),
        isDark ? const Color(0xFFBFDBFE) : const Color(0xFF1D4ED8),
      ),
      BookingStatus.completed => (
        isDark ? const Color(0xFF14532D) : const Color(0xFFDCFCE7),
        isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D),
      ),
      BookingStatus.cancelled => (
        isDark ? const Color(0xFF450A0A) : const Color(0xFFFEE2E2),
        isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C),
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
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}
