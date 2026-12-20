import '../../core/utils/mm_time.dart';
import '../models/expense_input.dart';
import 'validation_error.dart';

class ExpenseValidator {
  const ExpenseValidator._();

  /// Returns `field -> error code`; empty means valid.
  static Map<String, String> validate(ExpenseInput input) {
    final errors = <String, String>{};

    if (!MmtTime.isValidDate(input.date)) {
      errors['date'] = ValidationError.invalidDate;
    }

    if (input.amount <= 0) {
      errors['amount'] = ValidationError.amountPositive;
    }

    final note = input.note?.trim();
    if (note != null && note.length > 200) {
      errors['note'] = ValidationError.noteTooLong;
    }

    return errors;
  }
}
