import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_my.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('my'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Soccer Field Ledger'**
  String get appTitle;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @daySchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get daySchedule;

  /// No description provided for @newBooking.
  ///
  /// In en, this message translates to:
  /// **'New match'**
  String get newBooking;

  /// No description provided for @newBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Add match'**
  String get newBookingTitle;

  /// No description provided for @editBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit match'**
  String get editBookingTitle;

  /// No description provided for @bookingDetails.
  ///
  /// In en, this message translates to:
  /// **'Match details'**
  String get bookingDetails;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @booked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get booked;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @totalMatches.
  ///
  /// In en, this message translates to:
  /// **'matches'**
  String get totalMatches;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming matches'**
  String get upcoming;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches yet'**
  String get noMatches;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @teamName.
  ///
  /// In en, this message translates to:
  /// **'Team name'**
  String get teamName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get endTime;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Field fee (MMK)'**
  String get price;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit (MMK)'**
  String get deposit;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @deleteMatch.
  ///
  /// In en, this message translates to:
  /// **'Cancel match'**
  String get deleteMatch;

  /// No description provided for @markCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get markCompleted;

  /// No description provided for @depositRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund deposit'**
  String get depositRefund;

  /// No description provided for @depositShort.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get depositShort;

  /// No description provided for @depositRefunded.
  ///
  /// In en, this message translates to:
  /// **'Deposit refunded'**
  String get depositRefunded;

  /// No description provided for @depositNotRefunded.
  ///
  /// In en, this message translates to:
  /// **'Deposit not refunded'**
  String get depositNotRefunded;

  /// No description provided for @cancelQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel this match?'**
  String get cancelQuestion;

  /// No description provided for @cancelHint.
  ///
  /// In en, this message translates to:
  /// **'A cancelled match no longer counts as income.'**
  String get cancelHint;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get required;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get invalidNumber;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number format'**
  String get invalidPhone;

  /// No description provided for @teamTooLong.
  ///
  /// In en, this message translates to:
  /// **'Team name must be 100 characters or fewer'**
  String get teamTooLong;

  /// No description provided for @depositTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Deposit cannot be larger than the field fee'**
  String get depositTooLarge;

  /// No description provided for @nonNegative.
  ///
  /// In en, this message translates to:
  /// **'Must be zero or more'**
  String get nonNegative;

  /// No description provided for @endAfterStart.
  ///
  /// In en, this message translates to:
  /// **'End time must be after the start time'**
  String get endAfterStart;

  /// No description provided for @invalidDate.
  ///
  /// In en, this message translates to:
  /// **'Invalid date'**
  String get invalidDate;

  /// No description provided for @invalidTime.
  ///
  /// In en, this message translates to:
  /// **'Invalid time'**
  String get invalidTime;

  /// No description provided for @bookingSaved.
  ///
  /// In en, this message translates to:
  /// **'Match saved'**
  String get bookingSaved;

  /// No description provided for @bookingUpdated.
  ///
  /// In en, this message translates to:
  /// **'Match updated'**
  String get bookingUpdated;

  /// No description provided for @bookingCompleted.
  ///
  /// In en, this message translates to:
  /// **'Match marked completed'**
  String get bookingCompleted;

  /// No description provided for @bookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Match cancelled'**
  String get bookingCancelled;

  /// No description provided for @bookingNotFound.
  ///
  /// In en, this message translates to:
  /// **'Match not found'**
  String get bookingNotFound;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your data'**
  String get loadFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @oneHour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get oneHour;

  /// No description provided for @slotTaken.
  ///
  /// In en, this message translates to:
  /// **'That slot is already taken by {team}'**
  String slotTaken(String team);

  /// No description provided for @cancelledCannotComplete.
  ///
  /// In en, this message translates to:
  /// **'A cancelled match cannot be marked completed'**
  String get cancelledCannotComplete;

  /// No description provided for @slotTakenShort.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get slotTakenShort;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @expenseList.
  ///
  /// In en, this message translates to:
  /// **'Expense list'**
  String get expenseList;

  /// No description provided for @newExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get newExpense;

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get editExpense;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount (MMK)'**
  String get amount;

  /// No description provided for @totalExpense.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get totalExpense;

  /// No description provided for @noExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get noExpenses;

  /// No description provided for @deleteExpense.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteExpense;

  /// No description provided for @deleteExpenseQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get deleteExpenseQuestion;

  /// No description provided for @deleteExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'The record is kept (soft delete) but hidden from lists and reports.'**
  String get deleteExpenseHint;

  /// No description provided for @amountPositive.
  ///
  /// In en, this message translates to:
  /// **'Amount must be greater than zero'**
  String get amountPositive;

  /// No description provided for @noteTooLong.
  ///
  /// In en, this message translates to:
  /// **'Note must be 200 characters or fewer'**
  String get noteTooLong;

  /// No description provided for @expenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get expenseSaved;

  /// No description provided for @expenseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Expense updated'**
  String get expenseUpdated;

  /// No description provided for @expenseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get expenseDeleted;

  /// No description provided for @expenseNotFound.
  ///
  /// In en, this message translates to:
  /// **'Expense not found'**
  String get expenseNotFound;

  /// No description provided for @deletedCannotEdit.
  ///
  /// In en, this message translates to:
  /// **'A deleted expense cannot be edited'**
  String get deletedCannotEdit;

  /// No description provided for @selectMonth.
  ///
  /// In en, this message translates to:
  /// **'Select month'**
  String get selectMonth;

  /// No description provided for @recordCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record} other{{count} records}}'**
  String recordCount(int count);

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @matchCount.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get matchCount;

  /// No description provided for @totalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total income'**
  String get totalIncome;

  /// No description provided for @net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get net;

  /// No description provided for @expenseByCategory.
  ///
  /// In en, this message translates to:
  /// **'Expenses by category'**
  String get expenseByCategory;

  /// No description provided for @monthlyBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Monthly breakdown'**
  String get monthlyBreakdown;

  /// No description provided for @selectYear.
  ///
  /// In en, this message translates to:
  /// **'Select year'**
  String get selectYear;

  /// No description provided for @yearLabel.
  ///
  /// In en, this message translates to:
  /// **'{year}'**
  String yearLabel(int year);

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @previousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get previousYear;

  /// No description provided for @nextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get nextYear;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @matchCountValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String matchCountValue(int count);

  /// No description provided for @categoryElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get categoryElectricity;

  /// No description provided for @categoryWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get categoryWater;

  /// No description provided for @categoryMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get categoryMaintenance;

  /// No description provided for @categoryStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get categoryStaff;

  /// No description provided for @categoryFootball.
  ///
  /// In en, this message translates to:
  /// **'Football'**
  String get categoryFootball;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @publicPage.
  ///
  /// In en, this message translates to:
  /// **'Public page'**
  String get publicPage;

  /// No description provided for @publicPageHint.
  ///
  /// In en, this message translates to:
  /// **'Share this link with customers. They can check free/busy times and call you — no app or login needed.'**
  String get publicPageHint;

  /// No description provided for @ownerPhone.
  ///
  /// In en, this message translates to:
  /// **'Owner phone'**
  String get ownerPhone;

  /// No description provided for @ownerPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on the public page so customers can call to book'**
  String get ownerPhoneHint;

  /// No description provided for @ownerPhoneSaved.
  ///
  /// In en, this message translates to:
  /// **'Owner phone saved'**
  String get ownerPhoneSaved;

  /// No description provided for @ownerPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get ownerPhoneInvalid;

  /// No description provided for @publicLink.
  ///
  /// In en, this message translates to:
  /// **'Public schedule link'**
  String get publicLink;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @myanmar.
  ///
  /// In en, this message translates to:
  /// **'မြန်မာ'**
  String get myanmar;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get selectLanguage;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @setupPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN'**
  String get setupPinTitle;

  /// No description provided for @setupPinIntro.
  ///
  /// In en, this message translates to:
  /// **'You will enter this 6-digit PIN each time you open the app.'**
  String get setupPinIntro;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter a 6-digit PIN'**
  String get enterPin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get confirmPin;

  /// No description provided for @createPin.
  ///
  /// In en, this message translates to:
  /// **'Create PIN'**
  String get createPin;

  /// No description provided for @pinFormat.
  ///
  /// In en, this message translates to:
  /// **'PIN must be exactly 6 digits'**
  String get pinFormat;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two PINs do not match'**
  String get pinMismatch;

  /// No description provided for @recoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get recoveryTitle;

  /// No description provided for @recoveryShownOnce.
  ///
  /// In en, this message translates to:
  /// **'This code is shown only once. Write it on paper or save it in a password manager.'**
  String get recoveryShownOnce;

  /// No description provided for @recoveryLostWarning.
  ///
  /// In en, this message translates to:
  /// **'If you lose this code, you cannot reset your PIN. Your data will not be deleted.'**
  String get recoveryLostWarning;

  /// No description provided for @iSavedIt.
  ///
  /// In en, this message translates to:
  /// **'I have saved it'**
  String get iSavedIt;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Recovery code copied'**
  String get codeCopied;

  /// No description provided for @unlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get unlockTitle;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @wrongPinRemaining.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. {count} attempts left.'**
  String wrongPinRemaining(int count);

  /// No description provided for @lockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds}s.'**
  String lockedOut(int seconds);

  /// No description provided for @forgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get forgotPin;

  /// No description provided for @unlockWithBiometric.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get unlockWithBiometric;

  /// No description provided for @biometricReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to open Soccer Field Ledger'**
  String get biometricReason;

  /// No description provided for @biometricFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric failed. Please use your PIN.'**
  String get biometricFailed;

  /// No description provided for @recoveryEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get recoveryEntryTitle;

  /// No description provided for @recoveryEntryHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the 12-character code you saved'**
  String get recoveryEntryHint;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @invalidRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid recovery code'**
  String get invalidRecoveryCode;

  /// No description provided for @resetPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new PIN'**
  String get resetPinTitle;

  /// No description provided for @saveNewPin.
  ///
  /// In en, this message translates to:
  /// **'Save new PIN'**
  String get saveNewPin;

  /// No description provided for @currentPin.
  ///
  /// In en, this message translates to:
  /// **'Current PIN'**
  String get currentPin;

  /// No description provided for @newPin.
  ///
  /// In en, this message translates to:
  /// **'New PIN'**
  String get newPin;

  /// No description provided for @confirmNewPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm new PIN'**
  String get confirmNewPin;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @changePinHint.
  ///
  /// In en, this message translates to:
  /// **'Changing your PIN generates a new recovery code.'**
  String get changePinHint;

  /// No description provided for @pinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get pinChanged;

  /// No description provided for @currentPinWrong.
  ///
  /// In en, this message translates to:
  /// **'Current PIN is incorrect'**
  String get currentPinWrong;

  /// No description provided for @biometric.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get biometric;

  /// No description provided for @biometricHint.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint or face'**
  String get biometricHint;

  /// No description provided for @biometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometrics are not available on this device'**
  String get biometricUnavailable;

  /// No description provided for @newRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'New recovery code'**
  String get newRecoveryTitle;

  /// No description provided for @newRecoveryReady.
  ///
  /// In en, this message translates to:
  /// **'Your PIN was updated. Save this new recovery code — it replaces the old one.'**
  String get newRecoveryReady;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get sync;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Synchronizing…'**
  String get syncSyncing;

  /// No description provided for @syncSynced.
  ///
  /// In en, this message translates to:
  /// **'All changes are synced'**
  String get syncSynced;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'{count} changes waiting'**
  String syncPending(int count);

  /// No description provided for @syncOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline — will sync when online'**
  String get syncOffline;

  /// No description provided for @syncError.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncError;

  /// No description provided for @syncAuthRequired.
  ///
  /// In en, this message translates to:
  /// **'Unlock while online to connect'**
  String get syncAuthRequired;

  /// No description provided for @syncLastAt.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String syncLastAt(String time);

  /// No description provided for @syncNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNever;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'my'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'my':
      return AppLocalizationsMy();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
