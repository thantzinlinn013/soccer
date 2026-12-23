import 'package:flutter/widgets.dart';

import '../../domain/validators/validation_error.dart';
import 'l10n.dart';

export '../../domain/validators/validation_error.dart';

String localizedError(BuildContext context, String code) =>
    localizedErrorOf(context.l10n, code);

String localizedErrorOf(AppLocalizations l10n, String code) {
  return switch (code) {
    ValidationError.required => l10n.required,
    ValidationError.invalidNumber => l10n.invalidNumber,
    ValidationError.invalidPhone => l10n.invalidPhone,
    ValidationError.teamTooLong => l10n.teamTooLong,
    ValidationError.depositTooLarge => l10n.depositTooLarge,
    ValidationError.nonNegative => l10n.nonNegative,
    ValidationError.endAfterStart => l10n.endAfterStart,
    ValidationError.invalidDate => l10n.invalidDate,
    ValidationError.invalidTime => l10n.invalidTime,
    ValidationError.amountPositive => l10n.amountPositive,
    ValidationError.noteTooLong => l10n.noteTooLong,
    ValidationError.categoryNameRequired => l10n.categoryNameRequired,
    ValidationError.categoryNameTooLong => l10n.categoryNameTooLong,
    ValidationError.categoryDuplicate => l10n.categoryDuplicate,
    ValidationError.pinFormat => l10n.pinFormat,
    ValidationError.cancelledCannotComplete => l10n.cancelledCannotComplete,
    ValidationError.deletedCannotEdit => l10n.deletedCannotEdit,
    ValidationError.invalidRecoveryCode => l10n.invalidRecoveryCode,
    ValidationError.currentPinWrong => l10n.currentPinWrong,
    _ => l10n.genericError,
  };
}
