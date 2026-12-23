import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/mm_time.dart';
import '../../core/widgets/error_state.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/day_stats.dart';
import '../../domain/services/slot_schedule.dart';
import '../../providers.dart';
import 'widgets/booking_tile.dart';
import 'widgets/day_stats_bar.dart';
import '../sync/widgets/read_only_banner.dart';

class DayViewScreen extends ConsumerStatefulWidget {
  const DayViewScreen({super.key, required this.date});

  final String date;

  @override
  ConsumerState<DayViewScreen> createState() => _DayViewScreenState();
}

class _DayViewScreenState extends ConsumerState<DayViewScreen> {
  DateTime _now = MmtTime.now();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(bookingRepositoryProvider).autoCompletePast(),
    );
    _ticker = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted) return;
      setState(() => _now = MmtTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant DayViewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) {
      _now = MmtTime.now();
      Future.microtask(
        () => ref.read(bookingRepositoryProvider).autoCompletePast(),
      );
    }
  }

  Future<void> _pickDate() async {
    final initial = MmtTime.parseDateTime(widget.date, '00:00');
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.utc(2026),
      firstDate: DateTime.utc(2020),
      lastDate: DateTime.utc(2035),
      helpText: context.l10n.date,
    );
    if (picked == null || !mounted) return;
    _openDate(MmtTime.dateString(picked));
  }

  void _openDate(String date) {
    if (date == widget.date) return;
    context.pushReplacement('/day/$date');
  }

  bool _isPastSlot(String slot) {
    final start = MmtTime.parseDateTime(widget.date, slot);
    if (start == null) return false;
    return !_now.isBefore(start);
  }

  Future<void> _openNewBooking(String slot) async {
    if (_isPastSlot(slot)) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(context.l10n.timePassedTitle),
          content: Text(context.l10n.timePassedConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.discard),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(context.l10n.confirm),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      context.push(
        '/bookings/new?date=${widget.date}&start=$slot&pastConfirmed=1',
      );
      return;
    }
    context.push('/bookings/new?date=${widget.date}&start=$slot');
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(dayBookingsProvider(widget.date));
    final bookings = bookingsAsync.value ?? const <Booking>[];
    final stats = DayStats.fromBookings(bookings, now: _now);
    final slots = MmtTime.hourlySlots();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final readOnly = ref.watch(readOnlyProvider);
    final currentTimeLabel = formatClockTime(MmtTime.timeString(_now));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.daySchedule)),
      floatingActionButton: readOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: () =>
                  context.push('/bookings/new?date=${widget.date}'),
              icon: const Icon(Icons.add),
              label: Text(l10n.newBooking),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: l10n.previousDay,
                      onPressed: () => _openDate(shiftDate(widget.date, -1)),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_month_rounded, size: 20),
                        label: Text(
                          formatDayLabel(widget.date, locale: locale),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.nextDay,
                      onPressed: () => _openDate(shiftDate(widget.date, 1)),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: scheme.tertiary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.currentTime(currentTimeLabel),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onTertiaryContainer,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: DayStatsBar(stats: stats),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: ReadOnlyBanner(),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: bookingsAsync.isLoading && !bookingsAsync.hasValue
                ? const Center(child: CircularProgressIndicator())
                : bookingsAsync.hasError && !bookingsAsync.hasValue
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: ErrorState(
                      onRetry: () =>
                          ref.invalidate(dayBookingsProvider(widget.date)),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                    itemCount: slots.length,
                    itemBuilder: (context, index) {
                      final slot = slots[index];
                      final slotEnd = MmtTime.addMinutes(slot, 60) ?? slot;
                      final isNow = isOngoingAt(
                        widget.date,
                        slot,
                        slotEnd,
                        now: _now,
                      );
                      final booking = bookingAtSlot(bookings, slot, now: _now);

                      if (booking != null) {
                        return BookingTile(
                          booking: booking,
                          isNow: isNow && !booking.isCancelled,
                          onTap: () =>
                              context.push('/bookings/${booking.id}/edit'),
                        );
                      }

                      final past = _isPastSlot(slot);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        elevation: 0,
                        color: isNow
                            ? scheme.tertiaryContainer
                            : scheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: isNow
                                ? scheme.tertiary
                                : scheme.outlineVariant,
                            width: isNow ? 1.6 : 1,
                          ),
                        ),
                        child: InkWell(
                          onTap: readOnly ? null : () => _openNewBooking(slot),
                          borderRadius: BorderRadius.circular(18),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 68,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isNow
                                        ? scheme.tertiary.withValues(
                                            alpha: 0.14,
                                          )
                                        : scheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        formatClockTime(slot),
                                        maxLines: 1,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: isNow
                                                  ? scheme.tertiary
                                                  : scheme.onSurface,
                                              fontWeight: FontWeight.w800,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        formatClockTime(slotEnd),
                                        maxLines: 1,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                              fontWeight: FontWeight.w600,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          l10n.free,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: isNow
                                                    ? scheme
                                                          .onTertiaryContainer
                                                    : past
                                                    ? scheme.onSurfaceVariant
                                                    : scheme.onSurface,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      if (isNow) ...[
                                        const SizedBox(width: 8),
                                        const NowBadge(),
                                      ],
                                    ],
                                  ),
                                ),
                                if (isNow)
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                    color: scheme.tertiary,
                                  )
                                else
                                  Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 22,
                                    color: past
                                        ? scheme.outline
                                        : scheme.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
