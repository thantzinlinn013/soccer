import 'package:material_ui/material_ui.dart';

import '../../../domain/models/expense_category.dart';

extension ExpenseCategoryIcon on ExpenseCategory {
  IconData get icon => switch (this) {
    ExpenseCategory.electricity => Icons.bolt,
    ExpenseCategory.water => Icons.water_drop,
    ExpenseCategory.maintenance => Icons.build,
    ExpenseCategory.staff => Icons.groups,
    ExpenseCategory.football => Icons.sports_soccer,
  };
}
