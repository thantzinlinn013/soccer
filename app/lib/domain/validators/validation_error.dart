/// Stable validation/error codes shared by domain validators and the UI.
abstract final class ValidationError {
  static const String required = 'required';
  static const String invalidNumber = 'invalidNumber';
  static const String invalidPhone = 'invalidPhone';
  static const String teamTooLong = 'teamTooLong';
  static const String depositTooLarge = 'depositTooLarge';
  static const String nonNegative = 'nonNegative';
  static const String endAfterStart = 'endAfterStart';
  static const String invalidDate = 'invalidDate';
  static const String invalidTime = 'invalidTime';
  static const String amountPositive = 'amountPositive';
  static const String noteTooLong = 'noteTooLong';
  static const String categoryNameRequired = 'categoryNameRequired';
  static const String categoryNameTooLong = 'categoryNameTooLong';
  static const String categoryDuplicate = 'categoryDuplicate';
  static const String pinFormat = 'pinFormat';
  static const String cancelledCannotComplete = 'cancelledCannotComplete';
  static const String deletedCannotEdit = 'deletedCannotEdit';
  static const String invalidRecoveryCode = 'invalidRecoveryCode';
  static const String currentPinWrong = 'currentPinWrong';
}
