import 'expense_category.dart';

/// Editable values submitted from the expense form.
class ExpenseInput {
  const ExpenseInput({
    required this.date,
    required this.category,
    required this.amount,
    this.note,
  });

  final String date;
  final ExpenseCategory category;
  final int amount;
  final String? note;
}
