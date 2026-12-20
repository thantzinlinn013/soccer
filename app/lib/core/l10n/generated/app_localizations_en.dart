// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Soccer Field Ledger';

  @override
  String get today => 'Today';

  @override
  String get daySchedule => 'Schedule';

  @override
  String get newBooking => 'New match';

  @override
  String get newBookingTitle => 'Add match';

  @override
  String get editBookingTitle => 'Edit match';

  @override
  String get bookingDetails => 'Match details';

  @override
  String get completed => 'Completed';

  @override
  String get booked => 'Booked';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get income => 'Income';

  @override
  String get totalMatches => 'matches';

  @override
  String get remaining => 'Remaining';

  @override
  String get upcoming => 'Upcoming matches';

  @override
  String get noMatches => 'No matches yet';

  @override
  String get free => 'Free';

  @override
  String get teamName => 'Team name';

  @override
  String get phone => 'Phone';

  @override
  String get date => 'Date';

  @override
  String get startTime => 'Start time';

  @override
  String get endTime => 'End time';

  @override
  String get price => 'Field fee (MMK)';

  @override
  String get deposit => 'Deposit (MMK)';

  @override
  String get note => 'Note';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get discard => 'Discard';

  @override
  String get deleteMatch => 'Cancel match';

  @override
  String get markCompleted => 'Mark completed';

  @override
  String get depositRefund => 'Refund deposit';

  @override
  String get depositShort => 'Deposit';

  @override
  String get depositRefunded => 'Deposit refunded';

  @override
  String get depositNotRefunded => 'Deposit not refunded';

  @override
  String get cancelQuestion => 'Cancel this match?';

  @override
  String get cancelHint => 'A cancelled match no longer counts as income.';

  @override
  String get required => 'This field is required';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String get invalidPhone => 'Invalid phone number format';

  @override
  String get teamTooLong => 'Team name must be 100 characters or fewer';

  @override
  String get depositTooLarge => 'Deposit cannot be larger than the field fee';

  @override
  String get nonNegative => 'Must be zero or more';

  @override
  String get endAfterStart => 'End time must be after the start time';

  @override
  String get invalidDate => 'Invalid date';

  @override
  String get invalidTime => 'Invalid time';

  @override
  String get bookingSaved => 'Match saved';

  @override
  String get bookingUpdated => 'Match updated';

  @override
  String get bookingCompleted => 'Match marked completed';

  @override
  String get bookingCancelled => 'Match cancelled';

  @override
  String get bookingNotFound => 'Match not found';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get loadFailed => 'Couldn\'t load your data';

  @override
  String get retry => 'Try again';

  @override
  String get oneHour => '1 hour';

  @override
  String slotTaken(String team) {
    return 'That slot is already taken by $team';
  }

  @override
  String get cancelledCannotComplete =>
      'A cancelled match cannot be marked completed';

  @override
  String get slotTakenShort => 'Taken';

  @override
  String get expenses => 'Expenses';

  @override
  String get expenseList => 'Expense list';

  @override
  String get newExpense => 'Add expense';

  @override
  String get editExpense => 'Edit expense';

  @override
  String get category => 'Category';

  @override
  String get amount => 'Amount (MMK)';

  @override
  String get totalExpense => 'Total expenses';

  @override
  String get noExpenses => 'No expenses yet';

  @override
  String get deleteExpense => 'Delete';

  @override
  String get deleteExpenseQuestion => 'Delete this expense?';

  @override
  String get deleteExpenseHint =>
      'The record is kept (soft delete) but hidden from lists and reports.';

  @override
  String get amountPositive => 'Amount must be greater than zero';

  @override
  String get noteTooLong => 'Note must be 200 characters or fewer';

  @override
  String get expenseSaved => 'Expense saved';

  @override
  String get expenseUpdated => 'Expense updated';

  @override
  String get expenseDeleted => 'Expense deleted';

  @override
  String get expenseNotFound => 'Expense not found';

  @override
  String get deletedCannotEdit => 'A deleted expense cannot be edited';

  @override
  String get selectMonth => 'Select month';

  @override
  String recordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String get reports => 'Reports';

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get matchCount => 'Matches';

  @override
  String get totalIncome => 'Total income';

  @override
  String get net => 'Net';

  @override
  String get expenseByCategory => 'Expenses by category';

  @override
  String get monthlyBreakdown => 'Monthly breakdown';

  @override
  String get selectYear => 'Select year';

  @override
  String yearLabel(int year) {
    return '$year';
  }

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get previousYear => 'Previous year';

  @override
  String get nextYear => 'Next year';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String matchCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String get categoryElectricity => 'Electricity';

  @override
  String get categoryWater => 'Water';

  @override
  String get categoryMaintenance => 'Maintenance';

  @override
  String get categoryStaff => 'Staff';

  @override
  String get categoryFootball => 'Football';

  @override
  String get settings => 'Settings';

  @override
  String get security => 'Security';

  @override
  String get language => 'Language';

  @override
  String get publicPage => 'Public page';

  @override
  String get publicPageHint =>
      'Share this link with customers. They can check free/busy times and call you — no app or login needed.';

  @override
  String get ownerPhone => 'Owner phone';

  @override
  String get ownerPhoneHint =>
      'Shown on the public page so customers can call to book';

  @override
  String get ownerPhoneSaved => 'Owner phone saved';

  @override
  String get ownerPhoneInvalid => 'Enter a valid phone number';

  @override
  String get publicLink => 'Public schedule link';

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get myanmar => 'မြန်မာ';

  @override
  String get english => 'English';

  @override
  String get selectLanguage => 'Choose your language';

  @override
  String get continueLabel => 'Continue';

  @override
  String get setupPinTitle => 'Set a PIN';

  @override
  String get setupPinIntro =>
      'You will enter this 6-digit PIN each time you open the app.';

  @override
  String get enterPin => 'Enter a 6-digit PIN';

  @override
  String get confirmPin => 'Confirm PIN';

  @override
  String get createPin => 'Create PIN';

  @override
  String get pinFormat => 'PIN must be exactly 6 digits';

  @override
  String get pinMismatch => 'The two PINs do not match';

  @override
  String get recoveryTitle => 'Recovery code';

  @override
  String get recoveryShownOnce =>
      'This code is shown only once. Write it on paper or save it in a password manager.';

  @override
  String get recoveryLostWarning =>
      'If you lose this code, you cannot reset your PIN. Your data will not be deleted.';

  @override
  String get iSavedIt => 'I have saved it';

  @override
  String get copyCode => 'Copy code';

  @override
  String get codeCopied => 'Recovery code copied';

  @override
  String get unlockTitle => 'Enter PIN';

  @override
  String get unlock => 'Unlock';

  @override
  String wrongPinRemaining(int count) {
    return 'Wrong PIN. $count attempts left.';
  }

  @override
  String lockedOut(int seconds) {
    return 'Too many attempts. Try again in ${seconds}s.';
  }

  @override
  String get forgotPin => 'Forgot PIN?';

  @override
  String get unlockWithBiometric => 'Unlock with biometrics';

  @override
  String get biometricReason => 'Authenticate to open Soccer Field Ledger';

  @override
  String get biometricFailed => 'Biometric failed. Please use your PIN.';

  @override
  String get recoveryEntryTitle => 'Recovery code';

  @override
  String get recoveryEntryHint => 'Enter the 12-character code you saved';

  @override
  String get verify => 'Verify';

  @override
  String get invalidRecoveryCode => 'Invalid recovery code';

  @override
  String get resetPinTitle => 'Set a new PIN';

  @override
  String get saveNewPin => 'Save new PIN';

  @override
  String get currentPin => 'Current PIN';

  @override
  String get newPin => 'New PIN';

  @override
  String get confirmNewPin => 'Confirm new PIN';

  @override
  String get changePin => 'Change PIN';

  @override
  String get changePinHint =>
      'Changing your PIN generates a new recovery code.';

  @override
  String get pinChanged => 'PIN changed';

  @override
  String get currentPinWrong => 'Current PIN is incorrect';

  @override
  String get biometric => 'Biometric unlock';

  @override
  String get biometricHint => 'Unlock with fingerprint or face';

  @override
  String get biometricUnavailable =>
      'Biometrics are not available on this device';

  @override
  String get newRecoveryTitle => 'New recovery code';

  @override
  String get newRecoveryReady =>
      'Your PIN was updated. Save this new recovery code — it replaces the old one.';

  @override
  String get sync => 'Sync';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncSyncing => 'Synchronizing…';

  @override
  String get syncSynced => 'All changes are synced';

  @override
  String syncPending(int count) {
    return '$count changes waiting';
  }

  @override
  String get syncOffline => 'Offline — will sync when online';

  @override
  String get syncError => 'Sync failed';

  @override
  String get syncAuthRequired => 'Unlock while online to connect';

  @override
  String syncLastAt(String time) {
    return 'Last synced $time';
  }

  @override
  String get syncNever => 'Not synced yet';
}
