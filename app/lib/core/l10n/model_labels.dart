import 'package:flutter/widgets.dart';

import '../../domain/models/booking_status.dart';
import '../../domain/models/expense_category.dart';
import 'l10n.dart';

extension BookingStatusL10n on BookingStatus {
  String label(BuildContext context) => switch (this) {
    BookingStatus.booked => context.l10n.booked,
    BookingStatus.completed => context.l10n.completed,
    BookingStatus.cancelled => context.l10n.cancelled,
  };
}

extension ExpenseCategoryL10n on ExpenseCategory {
  String label(BuildContext context) {
    final custom = customName?.trim();
    if (custom != null && custom.isNotEmpty) return custom;

    return switch (value) {
      'electricity' => context.l10n.categoryElectricity,
      'water' => context.l10n.categoryWater,
      'maintenance' => context.l10n.categoryMaintenance,
      'staff' => context.l10n.categoryStaff,
      'football' => context.l10n.categoryFootball,
      _ => value,
    };
  }
}
