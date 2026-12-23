import 'package:material_ui/material_ui.dart';

import '../../../domain/models/expense_category.dart';

extension ExpenseCategoryIcon on ExpenseCategory {
  IconData get icon => switch (value) {
    'electricity' => Icons.bolt,
    'water' => Icons.water_drop,
    'maintenance' => Icons.build,
    'staff' => Icons.groups,
    'football' => Icons.sports_soccer,
    _ => Icons.receipt_long,
  };
}
