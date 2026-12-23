import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/mm_time.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/error_state.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/booking_status.dart';
import '../../domain/models/day_stats.dart';
import '../../domain/services/slot_schedule.dart';
import '../../providers.dart';
import '../bookings/widgets/booking_tile.dart';
import '../sync/widgets/read_only_banner.dart';
import '../sync/widgets/sync_status.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  String _today = MmtTime.today();
  DateTime _now = MmtTime.now();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(_refresh);
    _ticker = Timer.periodic(const Duration(seconds: 10), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final now = MmtTime.now();
    final today = MmtTime.dateString(now);
    final dayChanged = today != _today;
    setState(() {
      _now = now;
      _today = today;
    });
    if (dayChanged) _refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _tick();
    _refresh();
  }

  Future<void> _refresh() async {
    await ref.read(bookingRepositoryProvider).autoCompletePast();
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(dayBookingsProvider(_today));
    final bookings = bookingsAsync.value ?? const <Booking>[];
    final stats = DayStats.fromBookings(bookings, now: _now);
    final upcoming = bookings
        .where((booking) => booking.status == BookingStatus.booked)
        .toList();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final readOnly = ref.watch(readOnlyProvider);
    final currentTimeLabel = formatClockTime(MmtTime.timeString(_now));

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.asset(
              'assets/images/logo.png',
              width: 38,
              height: 38,
              fit: BoxFit.cover,
            ),
          ),
        ),
        titleSpacing: 10,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.appTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${formatDayLabel(_today, locale: Localizations.localeOf(context).languageCode)} · ${context.l10n.currentTime(currentTimeLabel)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton.filledTonal(
              tooltip: context.l10n.settings,
              onPressed: () => context.push('/settings'),
              icon: const Icon(Icons.settings_outlined),
            ),
          ),
        ],
      ),
      floatingActionButton: readOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push('/bookings/new?date=$_today'),
              icon: const Icon(Icons.add),
              label: Text(context.l10n.newBooking),
            ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
          children: [
            _IncomeCard(stats: stats),
            const SizedBox(height: 16),
            const ReadOnlyBanner(),
            const SyncStatusBanner(),
            _QuickActions(today: _today),
            const SizedBox(height: 24),
            AppSectionHeader(
              title: context.l10n.upcoming,
              trailing: upcoming.isEmpty
                  ? null
                  : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${upcoming.length}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            if (bookingsAsync.isLoading && !bookingsAsync.hasValue)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (bookingsAsync.hasError && !bookingsAsync.hasValue)
              ErrorState(
                onRetry: () {
                  ref.invalidate(dayBookingsProvider(_today));
                  _refresh();
                },
              )
            else if (upcoming.isEmpty)
              AppEmptyState(
                icon: Icons.event_available_outlined,
                message: context.l10n.noMatches,
              )
            else
              ...upcoming.map(
                (booking) => BookingTile(
                  booking: booking,
                  isNow: isOngoingBooking(booking, now: _now),
                  onTap: () => context.push('/bookings/${booking.id}/edit'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _IncomeCard extends StatelessWidget {
  const _IncomeCard({required this.stats});

  final DayStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return AppGradientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.income,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            formatMmk(stats.income),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _Stat(
                  label: l10n.completed,
                  value: stats.completedCount.toString(),
                ),
                _Stat(label: l10n.booked, value: stats.bookedCount.toString()),
                _Stat(
                  label: l10n.cancelled,
                  value: stats.cancelledCount.toString(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.today});

  final String today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.calendar_view_day_rounded,
            label: l10n.daySchedule,
            onTap: () => context.push('/day/$today'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickAction(
            icon: Icons.receipt_long_rounded,
            label: l10n.expenseList,
            onTap: () => context.push('/expenses'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickAction(
            icon: Icons.insights_rounded,
            label: l10n.reports,
            onTap: () => context.push('/reports'),
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              AppIconBadge(icon: icon, size: 44),
              const SizedBox(height: 9),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
