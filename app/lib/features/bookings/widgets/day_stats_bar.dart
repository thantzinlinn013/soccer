import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/day_stats.dart';

class DayStatsBar extends StatelessWidget {
  const DayStatsBar({super.key, required this.stats});

  final DayStats stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Pill(
          label: '${l10n.completed} ${stats.completedCount}',
          background: scheme.primaryContainer,
          foreground: scheme.onPrimaryContainer,
        ),
        _Pill(
          label: '${l10n.booked} ${stats.bookedCount}',
          background: scheme.secondaryContainer,
          foreground: scheme.onSecondaryContainer,
        ),
        _Pill(
          label: '${l10n.cancelled} ${stats.cancelledCount}',
          background: scheme.errorContainer,
          foreground: scheme.onErrorContainer,
        ),
        _Pill(
          label: '${l10n.income} ${formatMmk(stats.income)}',
          background: scheme.surfaceContainerHighest,
          foreground: scheme.onSurface,
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
