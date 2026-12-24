import '../../core/utils/mm_time.dart';
import '../models/booking_input.dart';
import 'myanmar_phone.dart';
import 'validation_error.dart';

/// Pure form validation shared by the UI and the repository.
///
/// Returns a map of `fieldName -> error code` (see [ValidationError]);
/// an empty map means the input is valid.
class BookingValidator {
  const BookingValidator._();

  static Map<String, String> validate(BookingInput input) {
    final errors = <String, String>{};

    final teamName = input.teamName.trim();
    if (teamName.isEmpty) {
      errors['teamName'] = ValidationError.required;
    } else if (teamName.length > 100) {
      errors['teamName'] = ValidationError.teamTooLong;
    }

    final phone = input.phone?.trim();
    if (phone != null && phone.isNotEmpty && !isValidMyanmarPhone(phone)) {
      errors['phone'] = ValidationError.invalidPhone;
    }

    if (!MmtTime.isValidDate(input.date)) {
      errors['date'] = ValidationError.invalidDate;
    }

    if (!MmtTime.isValidTime(input.startTime)) {
      errors['startTime'] = ValidationError.invalidTime;
    }

    if (!MmtTime.isValidTime(input.endTime)) {
      errors['endTime'] = ValidationError.invalidTime;
    } else {
      final duration = MmtTime.minutesBetween(input.startTime, input.endTime);
      if (duration == null || duration <= 0) {
        errors['endTime'] = ValidationError.endAfterStart;
      }
    }

    if (input.price < 0) {
      errors['price'] = ValidationError.nonNegative;
    }

    final deposit = input.deposit;
    if (deposit != null) {
      if (deposit < 0) {
        errors['deposit'] = ValidationError.nonNegative;
      } else if (deposit > input.price) {
        errors['deposit'] = ValidationError.depositTooLarge;
      }
    }

    return errors;
  }
}
