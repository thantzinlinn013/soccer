import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/mm_time.dart';
import '../../features/billing/billing_screen.dart';
import '../../features/bookings/booking_form_screen.dart';
import '../../features/bookings/day_view_screen.dart';
import '../../features/expenses/expense_form_screen.dart';
import '../../features/expenses/expense_list_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/online_bookings/online_bookings_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/support/support_screen.dart';

final routerProvider = Provider<GoRouter>((ref) => createRouter());

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/day/:date',
        name: 'day',
        builder: (context, state) => DayViewScreen(
          date: state.pathParameters['date'] ?? MmtTime.today(),
        ),
      ),
      GoRoute(
        path: '/bookings/new',
        name: 'booking-new',
        builder: (context, state) => BookingFormScreen(
          initialDate: state.uri.queryParameters['date'],
          initialStartTime: state.uri.queryParameters['start'],
          initialPastConfirmed:
              state.uri.queryParameters['pastConfirmed'] == '1',
        ),
      ),
      GoRoute(
        path: '/bookings/:id/edit',
        name: 'booking-edit',
        builder: (context, state) =>
            BookingFormScreen(bookingId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/expenses',
        name: 'expenses',
        builder: (context, state) =>
            ExpenseListScreen(initialMonth: state.uri.queryParameters['month']),
      ),
      GoRoute(
        path: '/expenses/new',
        name: 'expense-new',
        builder: (context, state) =>
            ExpenseFormScreen(initialDate: state.uri.queryParameters['date']),
      ),
      GoRoute(
        path: '/expenses/:id/edit',
        name: 'expense-edit',
        builder: (context, state) =>
            ExpenseFormScreen(expenseId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/reports',
        name: 'reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/billing',
        name: 'billing',
        builder: (context, state) => const BillingScreen(),
      ),
      GoRoute(
        path: '/online-bookings',
        name: 'online-bookings',
        builder: (context, state) => OnlineBookingsScreen(
          initialStatus: state.uri.queryParameters['status'],
        ),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/support',
        name: 'support',
        builder: (context, state) => const SupportChatScreen(),
      ),
    ],
  );
}
