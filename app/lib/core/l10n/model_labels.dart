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
  String label(BuildContext context) => switch (this) {
    ExpenseCategory.electricity => context.l10n.categoryElectricity,
    ExpenseCategory.water => context.l10n.categoryWater,
    ExpenseCategory.maintenance => context.l10n.categoryMaintenance,
    ExpenseCategory.staff => context.l10n.categoryStaff,
    ExpenseCategory.football => context.l10n.categoryFootball,
  };
}
