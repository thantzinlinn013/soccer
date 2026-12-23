import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/day_stats.dart';

class DayStatsBar extends StatelessWidget {
  const DayStatsBar({super.key, required this.stats});

  final DayStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final isDark = theme.brightness == Brightness.dark;

    final completedBg = isDark
        ? const Color(0xFF14532D)
        : const Color(0xFFDCFCE7);
    final completedFg = isDark
        ? const Color(0xFF86EFAC)
        : const Color(0xFF15803D);
    final cancelledBg = isDark
        ? const Color(0xFF450A0A)
        : const Color(0xFFFEE2E2);
    final cancelledFg = isDark
        ? const Color(0xFFFCA5A5)
        : const Color(0xFFB91C1C);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Pill(
          label: '${l10n.completed} ${stats.completedCount}',
          background: completedBg,
          foreground: completedFg,
          icon: Icons.check_circle_outline_rounded,
        ),
        _Pill(
          label: '${l10n.booked} ${stats.bookedCount}',
          background: scheme.primaryContainer,
          foreground: scheme.onPrimaryContainer,
          icon: Icons.event_available_rounded,
        ),
        _Pill(
          label: '${l10n.cancelled} ${stats.cancelledCount}',
          background: cancelledBg,
          foreground: cancelledFg,
          icon: Icons.event_busy_rounded,
        ),
        _Pill(
          label: '${l10n.income} ${formatMmk(stats.income)}',
          background: scheme.surface,
          foreground: scheme.onSurface,
          borderColor: scheme.outlineVariant,
          icon: Icons.payments_outlined,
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
    required this.icon,
    this.borderColor,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData icon;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
