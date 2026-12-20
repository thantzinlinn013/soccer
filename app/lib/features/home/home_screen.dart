import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/mm_time.dart';
import '../../core/widgets/error_state.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/booking_status.dart';
import '../../domain/models/day_stats.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(_refresh);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final today = MmtTime.today();
    if (today != _today) {
      setState(() => _today = today);
    }
    _refresh();
  }

  Future<void> _refresh() async {
    await ref.read(bookingRepositoryProvider).autoCompletePast();
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(dayBookingsProvider(_today));
    final bookings = bookingsAsync.value ?? const <Booking>[];
    final stats = DayStats.fromBookings(bookings);
    final upcoming = bookings
        .where((booking) => booking.status == BookingStatus.booked)
        .toList();
    final theme = Theme.of(context);
    final readOnly = ref.watch(readOnlyProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.appTitle),
            Text(
              formatDayLabel(
                _today,
                locale: Localizations.localeOf(context).languageCode,
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: context.l10n.settings,
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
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
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            _IncomeCard(stats: stats),
            const SizedBox(height: 12),
            const ReadOnlyBanner(),
            const SyncStatusBanner(),
            OutlinedButton.icon(
              onPressed: () => context.push('/day/$_today'),
              icon: const Icon(Icons.calendar_view_day),
              label: Text(context.l10n.daySchedule),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => context.push('/expenses'),
              icon: const Icon(Icons.receipt_long),
              label: Text(context.l10n.expenseList),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => context.push('/reports'),
              icon: const Icon(Icons.bar_chart),
              label: Text(context.l10n.reports),
            ),
            const SizedBox(height: 24),
            Text(context.l10n.upcoming, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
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
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.event_available,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 12),
                    Text(context.l10n.noMatches),
                  ],
                ),
              )
            else
              ...upcoming.map(
                (booking) => BookingTile(
                  booking: booking,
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
    final scheme = theme.colorScheme;
    final l10n = context.l10n;

    return Card(
      elevation: 0,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.income,
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatMmk(stats.income),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _Stat(
                  label: l10n.completed,
                  value: stats.completedCount.toString(),
                  color: scheme.onPrimaryContainer,
                ),
                _Stat(
                  label: l10n.booked,
                  value: stats.bookedCount.toString(),
                  color: scheme.onPrimaryContainer,
                ),
                _Stat(
                  label: l10n.cancelled,
                  value: stats.cancelledCount.toString(),
                  color: scheme.onPrimaryContainer,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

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
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}
