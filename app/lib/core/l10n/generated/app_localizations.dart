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

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @currentTime.
  ///
  /// In en, this message translates to:
  /// **'Now {time}'**
  String currentTime(String time);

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
  /// **'If the deposit is not refunded, it is counted as income.'**
  String get cancelHint;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @timePassedTitle.
  ///
  /// In en, this message translates to:
  /// **'Time has passed'**
  String get timePassedTitle;

  /// No description provided for @timePassedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to record this match as completed?'**
  String get timePassedConfirm;

  /// No description provided for @pastBookingNotice.
  ///
  /// In en, this message translates to:
  /// **'Time has passed — you can only record this as completed or cancelled.'**
  String get pastBookingNotice;

  /// No description provided for @recordCompleted.
  ///
  /// In en, this message translates to:
  /// **'Record as completed'**
  String get recordCompleted;

  /// No description provided for @recordCancelled.
  ///
  /// In en, this message translates to:
  /// **'Record as cancelled'**
  String get recordCancelled;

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
  /// **'Enter a valid Myanmar phone number (e.g. 09xxxxxxxxx)'**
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
  /// **'Enter a valid Myanmar phone number (e.g. 09xxxxxxxxx)'**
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

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get accountTitle;

  /// No description provided for @accountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your field bookings, income and expenses from one app.'**
  String get accountSubtitle;

  /// No description provided for @loginTab.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTab;

  /// No description provided for @registerTab.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerTab;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an owner account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start with a 7-day free trial.'**
  String get registerSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the phone number and password you registered with.'**
  String get loginSubtitle;

  /// No description provided for @ownerName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get ownerName;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Field name'**
  String get fieldName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get passwordHint;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @phoneFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Myanmar phone number (e.g. 09xxxxxxxxx)'**
  String get phoneFormat;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @accountPhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already registered.'**
  String get accountPhoneTaken;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Phone number or password is incorrect.'**
  String get invalidCredentials;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your internet connection.'**
  String get networkError;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountNote.
  ///
  /// In en, this message translates to:
  /// **'Your data is private to your account and syncs across your devices.'**
  String get accountNote;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @planTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get planTrial;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @planYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// No description provided for @accessActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get accessActive;

  /// No description provided for @accessExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get accessExpired;

  /// No description provided for @accessSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get accessSuspended;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String expiresOn(String date);

  /// No description provided for @manageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription & billing'**
  String get manageSubscription;

  /// No description provided for @billingHint.
  ///
  /// In en, this message translates to:
  /// **'View prices, transfer details and payment history'**
  String get billingHint;

  /// No description provided for @billing.
  ///
  /// In en, this message translates to:
  /// **'Subscription & billing'**
  String get billing;

  /// No description provided for @subscriptionStatus.
  ///
  /// In en, this message translates to:
  /// **'Subscription status'**
  String get subscriptionStatus;

  /// No description provided for @currentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get currentPlan;

  /// No description provided for @subscriptionExpires.
  ///
  /// In en, this message translates to:
  /// **'Subscription expires'**
  String get subscriptionExpires;

  /// No description provided for @pricingNotSet.
  ///
  /// In en, this message translates to:
  /// **'Pricing is not set yet. Please contact the platform admin.'**
  String get pricingNotSet;

  /// No description provided for @billingLocation.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get billingLocation;

  /// No description provided for @billingMonthlyFee.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee'**
  String get billingMonthlyFee;

  /// No description provided for @billingLocationUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get billingLocationUnassigned;

  /// No description provided for @billingFeeNotSet.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee not set yet'**
  String get billingFeeNotSet;

  /// No description provided for @locationNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'No location is assigned to your account yet. Please contact the platform admin to set your location and monthly fee.'**
  String get locationNotAssigned;

  /// No description provided for @pricingNotSetForLocation.
  ///
  /// In en, this message translates to:
  /// **'Pricing is not configured for your location yet. Please contact the platform admin.'**
  String get pricingNotSetForLocation;

  /// No description provided for @platformPlans.
  ///
  /// In en, this message translates to:
  /// **'Choose duration'**
  String get platformPlans;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get perMonth;

  /// No description provided for @perYear.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get perYear;

  /// No description provided for @paymentInstructions.
  ///
  /// In en, this message translates to:
  /// **'Payment instructions'**
  String get paymentInstructions;

  /// No description provided for @kbzpay.
  ///
  /// In en, this message translates to:
  /// **'KBZPay'**
  String get kbzpay;

  /// No description provided for @wavepay.
  ///
  /// In en, this message translates to:
  /// **'WavePay'**
  String get wavepay;

  /// No description provided for @bankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get bankTransfer;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountName;

  /// No description provided for @accountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get accountNumber;

  /// No description provided for @bankName.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get bankName;

  /// No description provided for @submitPaymentHint.
  ///
  /// In en, this message translates to:
  /// **'Transfer the exact amount, then submit this notice. An admin will confirm and activate your plan.'**
  String get submitPaymentHint;

  /// No description provided for @paymentPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get paymentPlan;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @senderPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone used to transfer'**
  String get senderPhone;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Transaction / reference no. (optional)'**
  String get reference;

  /// No description provided for @paymentNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get paymentNote;

  /// No description provided for @submitPayment.
  ///
  /// In en, this message translates to:
  /// **'Submit payment notice'**
  String get submitPayment;

  /// No description provided for @paymentSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Payment submitted. Waiting for admin approval.'**
  String get paymentSubmitted;

  /// No description provided for @pricingNotConfiguredError.
  ///
  /// In en, this message translates to:
  /// **'Pricing is not configured for your location. Please contact the platform admin.'**
  String get pricingNotConfiguredError;

  /// No description provided for @paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'My payment notices'**
  String get paymentHistory;

  /// No description provided for @noPayments.
  ///
  /// In en, this message translates to:
  /// **'No payment notices yet'**
  String get noPayments;

  /// No description provided for @paymentPending.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get paymentPending;

  /// No description provided for @paymentApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get paymentApproved;

  /// No description provided for @paymentRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get paymentRejected;

  /// No description provided for @paymentReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Admin note: {note}'**
  String paymentReviewNote(String note);

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this account?'**
  String get signOutQuestion;

  /// No description provided for @signOutHint.
  ///
  /// In en, this message translates to:
  /// **'Bookings, expenses and PIN saved on this device will be removed. Make sure your changes are synced first.'**
  String get signOutHint;

  /// No description provided for @readOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Read-only mode'**
  String get readOnlyTitle;

  /// No description provided for @readOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'You can view existing data, but adding, editing and syncing are disabled until your subscription is active again.'**
  String get readOnlyMessage;

  /// No description provided for @subscriptionExpiredBanner.
  ///
  /// In en, this message translates to:
  /// **'Your subscription has expired. Renew to add or edit data.'**
  String get subscriptionExpiredBanner;

  /// No description provided for @accountSuspendedBanner.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended. Please contact support.'**
  String get accountSuspendedBanner;

  /// No description provided for @syncRestricted.
  ///
  /// In en, this message translates to:
  /// **'Subscription inactive — read-only mode'**
  String get syncRestricted;

  /// No description provided for @publicLinkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sign in to get your public schedule link.'**
  String get publicLinkUnavailable;

  /// No description provided for @categoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Category name is required'**
  String get categoryNameRequired;

  /// No description provided for @categoryNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Category name must be 60 characters or fewer'**
  String get categoryNameTooLong;

  /// No description provided for @categoryDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This category already exists'**
  String get categoryDuplicate;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get newCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @categoryAdded.
  ///
  /// In en, this message translates to:
  /// **'Category added'**
  String get categoryAdded;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get deleteCategory;

  /// No description provided for @deleteCategoryQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this category?'**
  String get deleteCategoryQuestion;

  /// No description provided for @deleteCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Existing expenses and reports keep their category name.'**
  String get deleteCategoryHint;

  /// No description provided for @categoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted'**
  String get categoryDeleted;

  /// No description provided for @expenseCategories.
  ///
  /// In en, this message translates to:
  /// **'Expense categories'**
  String get expenseCategories;

  /// No description provided for @customCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Add your own categories for expenses'**
  String get customCategoryHint;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @planDuration.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String planDuration(int count);

  /// No description provided for @transferAccountName.
  ///
  /// In en, this message translates to:
  /// **'Transfer account name'**
  String get transferAccountName;

  /// No description provided for @senderName.
  ///
  /// In en, this message translates to:
  /// **'Transfer account name'**
  String get senderName;

  /// No description provided for @paymentAccountName.
  ///
  /// In en, this message translates to:
  /// **'Transfer account name'**
  String get paymentAccountName;

  /// No description provided for @planCustom.
  ///
  /// In en, this message translates to:
  /// **'{count} months'**
  String planCustom(int count);

  /// No description provided for @defaultFee.
  ///
  /// In en, this message translates to:
  /// **'Default fee'**
  String get defaultFee;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @customMonthsOption.
  ///
  /// In en, this message translates to:
  /// **'Custom months'**
  String get customMonthsOption;

  /// No description provided for @customMonthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of months (1–120)'**
  String get customMonthsLabel;

  /// No description provided for @customMonthsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of months between 1 and 120'**
  String get customMonthsInvalid;

  /// No description provided for @customPaymentBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Amount due: {months} × {monthlyPrice} = {total}'**
  String customPaymentBreakdown(
    String months,
    String monthlyPrice,
    String total,
  );

  /// No description provided for @pendingPaymentExists.
  ///
  /// In en, this message translates to:
  /// **'You already have a payment notice waiting for review. You can submit another one after the admin approves or rejects it.'**
  String get pendingPaymentExists;

  /// No description provided for @paymentDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete record'**
  String get paymentDelete;

  /// No description provided for @paymentDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment record?'**
  String get paymentDeleteQuestion;

  /// No description provided for @paymentDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from your list. The admin keeps it for audit.'**
  String get paymentDeleteHint;

  /// No description provided for @paymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment record deleted'**
  String get paymentDeleted;

  /// No description provided for @paymentDeletePending.
  ///
  /// In en, this message translates to:
  /// **'A pending notice can be deleted only after the admin reviews it.'**
  String get paymentDeletePending;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get editAccount;

  /// No description provided for @editAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit account name & phone'**
  String get editAccountTitle;

  /// No description provided for @accountSaved.
  ///
  /// In en, this message translates to:
  /// **'Account updated'**
  String get accountSaved;

  /// No description provided for @accountNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a name (1–100 characters)'**
  String get accountNameInvalid;

  /// No description provided for @onlineBookingSettings.
  ///
  /// In en, this message translates to:
  /// **'Online booking settings'**
  String get onlineBookingSettings;

  /// No description provided for @onlineBookingSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Let customers book and prepay from your public schedule link.'**
  String get onlineBookingSettingsHint;

  /// No description provided for @acceptOnlineBookings.
  ///
  /// In en, this message translates to:
  /// **'Accept online bookings'**
  String get acceptOnlineBookings;

  /// No description provided for @acceptOnlineBookingsHint.
  ///
  /// In en, this message translates to:
  /// **'Customers see bookable slots, pay with your MMQR, then you approve or reject.'**
  String get acceptOnlineBookingsHint;

  /// No description provided for @onlineBookingPrice.
  ///
  /// In en, this message translates to:
  /// **'Online booking price (MMK)'**
  String get onlineBookingPrice;

  /// No description provided for @onlineBookingPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for the default 15,000 MMK'**
  String get onlineBookingPriceHint;

  /// No description provided for @onlineBookingDefaultOption.
  ///
  /// In en, this message translates to:
  /// **'Default (15,000 MMK)'**
  String get onlineBookingDefaultOption;

  /// No description provided for @onlineBookingPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number between 1 and 100,000,000 MMK'**
  String get onlineBookingPriceInvalid;

  /// No description provided for @effectiveOnlineBookingPrice.
  ///
  /// In en, this message translates to:
  /// **'Customers will pay {price}'**
  String effectiveOnlineBookingPrice(String price);

  /// No description provided for @mmqrImage.
  ///
  /// In en, this message translates to:
  /// **'MMQR / payment QR image'**
  String get mmqrImage;

  /// No description provided for @mmqrImageHint.
  ///
  /// In en, this message translates to:
  /// **'PNG, JPEG or WebP up to 450 KB. Only shown to the customer holding a slot.'**
  String get mmqrImageHint;

  /// No description provided for @pickQrImage.
  ///
  /// In en, this message translates to:
  /// **'Choose QR image'**
  String get pickQrImage;

  /// No description provided for @changeQrImage.
  ///
  /// In en, this message translates to:
  /// **'Change QR image'**
  String get changeQrImage;

  /// No description provided for @removeQrImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removeQrImage;

  /// No description provided for @qrImageUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Choose a PNG, JPEG or WebP image.'**
  String get qrImageUnsupported;

  /// No description provided for @qrImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The image is too large after compression. Choose a smaller QR screenshot.'**
  String get qrImageTooLarge;

  /// No description provided for @paymentInstructionsHint.
  ///
  /// In en, this message translates to:
  /// **'Short notes shown under the QR, e.g. transfer the exact amount.'**
  String get paymentInstructionsHint;

  /// No description provided for @paymentDetailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Add an MMQR image or a payment phone number/account name before turning on online booking.'**
  String get paymentDetailsRequired;

  /// No description provided for @onlineBookingSaved.
  ///
  /// In en, this message translates to:
  /// **'Online booking settings saved'**
  String get onlineBookingSaved;

  /// No description provided for @onlineBookingOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get onlineBookingOn;

  /// No description provided for @onlineBookingOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get onlineBookingOff;

  /// No description provided for @onlineBookingSummary.
  ///
  /// In en, this message translates to:
  /// **'{status} · {price}'**
  String onlineBookingSummary(String status, String price);

  /// No description provided for @onlineBookingRequests.
  ///
  /// In en, this message translates to:
  /// **'Online booking requests'**
  String get onlineBookingRequests;

  /// No description provided for @onlineBookingReview.
  ///
  /// In en, this message translates to:
  /// **'Review payment'**
  String get onlineBookingReview;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @onlineStatusAwaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment'**
  String get onlineStatusAwaitingPayment;

  /// No description provided for @onlineStatusPendingReview.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get onlineStatusPendingReview;

  /// No description provided for @onlineStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get onlineStatusConfirmed;

  /// No description provided for @onlineStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get onlineStatusRejected;

  /// No description provided for @onlineStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get onlineStatusCancelled;

  /// No description provided for @onlineStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get onlineStatusExpired;

  /// No description provided for @onlineBookingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No online booking requests'**
  String get onlineBookingsEmpty;

  /// No description provided for @onlineBookingNewPayment.
  ///
  /// In en, this message translates to:
  /// **'{team} submitted an online payment'**
  String onlineBookingNewPayment(String team);

  /// No description provided for @onlineBookingNewPaymentBody.
  ///
  /// In en, this message translates to:
  /// **'Open the request to approve or reject it.'**
  String get onlineBookingNewPaymentBody;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @paymentSlip.
  ///
  /// In en, this message translates to:
  /// **'Payment slip'**
  String get paymentSlip;

  /// No description provided for @noPaymentSlip.
  ///
  /// In en, this message translates to:
  /// **'No slip attached'**
  String get noPaymentSlip;

  /// No description provided for @paymentReference.
  ///
  /// In en, this message translates to:
  /// **'Transaction reference'**
  String get paymentReference;

  /// No description provided for @paymentSenderName.
  ///
  /// In en, this message translates to:
  /// **'Sender name'**
  String get paymentSenderName;

  /// No description provided for @paymentSenderPhone.
  ///
  /// In en, this message translates to:
  /// **'Sender phone'**
  String get paymentSenderPhone;

  /// No description provided for @paymentSubmittedAt.
  ///
  /// In en, this message translates to:
  /// **'Submitted at'**
  String get paymentSubmittedAt;

  /// No description provided for @customerPhone.
  ///
  /// In en, this message translates to:
  /// **'Customer phone'**
  String get customerPhone;

  /// No description provided for @reviewNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Review note (optional)'**
  String get reviewNoteLabel;

  /// No description provided for @approvePayment.
  ///
  /// In en, this message translates to:
  /// **'Approve payment'**
  String get approvePayment;

  /// No description provided for @rejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get rejectRequest;

  /// No description provided for @approveRequestQuestion.
  ///
  /// In en, this message translates to:
  /// **'Approve this online booking?'**
  String get approveRequestQuestion;

  /// No description provided for @approveRequestHint.
  ///
  /// In en, this message translates to:
  /// **'{team} · {price}\nThe booking will be confirmed and the slot stays blocked.'**
  String approveRequestHint(String team, String price);

  /// No description provided for @rejectRequestQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reject this request?'**
  String get rejectRequestQuestion;

  /// No description provided for @rejectRequestHint.
  ///
  /// In en, this message translates to:
  /// **'The slot will be released so the customer can book and pay again.'**
  String get rejectRequestHint;

  /// No description provided for @onlineBookingApproved.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed'**
  String get onlineBookingApproved;

  /// No description provided for @onlineBookingRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get onlineBookingRejected;

  /// No description provided for @onlineBookingNotFound.
  ///
  /// In en, this message translates to:
  /// **'This request was not found.'**
  String get onlineBookingNotFound;

  /// No description provided for @paymentNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'The customer has not submitted payment details yet.'**
  String get paymentNotSubmitted;

  /// No description provided for @onlineBookingNotPending.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer waiting for review.'**
  String get onlineBookingNotPending;

  /// No description provided for @slotPast.
  ///
  /// In en, this message translates to:
  /// **'This match time has already passed.'**
  String get slotPast;

  /// No description provided for @slotAlreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'This slot is already booked or held.'**
  String get slotAlreadyTaken;

  /// No description provided for @onlineBookingDisabled.
  ///
  /// In en, this message translates to:
  /// **'Online booking is currently disabled.'**
  String get onlineBookingDisabled;

  /// No description provided for @noRefundNotice.
  ///
  /// In en, this message translates to:
  /// **'ငွေလွှဲပြီးနောက် cancel လုပ်ပါက ငွေပြန်အမ်းမည်မဟုတ်ပါ။ / No refund after payment once cancelled.'**
  String get noRefundNotice;

  /// No description provided for @cancelPaidBookingHint.
  ///
  /// In en, this message translates to:
  /// **'This online booking was prepaid. Cancelling it will not refund the prepayment.'**
  String get cancelPaidBookingHint;

  /// No description provided for @onlineBookingSource.
  ///
  /// In en, this message translates to:
  /// **'Online booking · Paid {amount}'**
  String onlineBookingSource(String amount);

  /// No description provided for @onlineBookingPaidCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled · prepayment retained (no refund)'**
  String get onlineBookingPaidCancelled;

  /// No description provided for @onlinePaidBadge.
  ///
  /// In en, this message translates to:
  /// **'Online · Paid'**
  String get onlinePaidBadge;

  /// No description provided for @onlineBookingCancelledNoRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled — no refund'**
  String get onlineBookingCancelledNoRefundTitle;

  /// No description provided for @qrAccountName.
  ///
  /// In en, this message translates to:
  /// **'Payment account name'**
  String get qrAccountName;

  /// No description provided for @qrAccountNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name shown on the receiving account'**
  String get qrAccountNameHint;

  /// No description provided for @qrAccountPhone.
  ///
  /// In en, this message translates to:
  /// **'Payment phone number'**
  String get qrAccountPhone;

  /// No description provided for @qrAccountPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Phone number linked to the payment account'**
  String get qrAccountPhoneHint;

  /// No description provided for @qrInstructions.
  ///
  /// In en, this message translates to:
  /// **'Payment instructions'**
  String get qrInstructions;

  /// No description provided for @qrInstructionsHint.
  ///
  /// In en, this message translates to:
  /// **'Short notes shown under the QR, e.g. transfer the exact amount.'**
  String get qrInstructionsHint;

  /// No description provided for @onlineBookingPendingAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Online booking စောင့်ဆိုင်းနေပါသည်'**
  String get onlineBookingPendingAlertTitle;

  /// No description provided for @onlineBookingPendingAlertBody.
  ///
  /// In en, this message translates to:
  /// **'{team} · {date} {time} — Payment submitted and waiting for your review.'**
  String onlineBookingPendingAlertBody(String team, String date, String time);

  /// No description provided for @deleteOnlineBooking.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteOnlineBooking;

  /// No description provided for @deleteOnlineBookingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete from online booking list?'**
  String get deleteOnlineBookingQuestion;

  /// No description provided for @deleteOnlineBookingHint.
  ///
  /// In en, this message translates to:
  /// **'Only removed from the online booking requests list. Booking history and reports are not changed.'**
  String get deleteOnlineBookingHint;

  /// No description provided for @onlineBookingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Removed from online booking list'**
  String get onlineBookingDeleted;

  /// No description provided for @onlineBookingNotDeletable.
  ///
  /// In en, this message translates to:
  /// **'Only confirmed, rejected, cancelled or expired requests can be deleted.'**
  String get onlineBookingNotDeletable;

  /// No description provided for @onlineBookingAutoDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-deleted from online booking list'**
  String get onlineBookingAutoDeletedTitle;

  /// No description provided for @onlineBookingAutoDeletedConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Match time ended — removed from the online booking list. Booking history and reports are unchanged.'**
  String get onlineBookingAutoDeletedConfirmed;

  /// No description provided for @onlineBookingAutoDeletedStale.
  ///
  /// In en, this message translates to:
  /// **'Removed automatically after 24 hours. Booking history and reports are unchanged.'**
  String get onlineBookingAutoDeletedStale;

  /// No description provided for @onlineBookingAutoDeletedPendingTimeout.
  ///
  /// In en, this message translates to:
  /// **'Payment review timed out after 24 hours — request removed and slot released.'**
  String get onlineBookingAutoDeletedPendingTimeout;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @onlineBookingHoldWindow.
  ///
  /// In en, this message translates to:
  /// **'The customer has 10 minutes to submit payment.'**
  String get onlineBookingHoldWindow;

  /// No description provided for @contactAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact admin'**
  String get contactAdminTitle;

  /// No description provided for @contactAdminHint.
  ///
  /// In en, this message translates to:
  /// **'Reach the platform admin by Telegram, phone call, or chat.'**
  String get contactAdminHint;

  /// No description provided for @contactAdminTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get contactAdminTelegram;

  /// No description provided for @contactAdminCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get contactAdminCall;

  /// No description provided for @contactAdminChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get contactAdminChat;

  /// No description provided for @supportChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin chat'**
  String get supportChatTitle;

  /// No description provided for @supportChatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Send a message to the platform admin.'**
  String get supportChatEmpty;

  /// No description provided for @supportMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get supportMessageHint;

  /// No description provided for @supportSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get supportSend;

  /// No description provided for @supportSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the message. Check your connection and try again.'**
  String get supportSendFailed;

  /// No description provided for @supportMessageTooLong.
  ///
  /// In en, this message translates to:
  /// **'Message must be 1000 characters or fewer.'**
  String get supportMessageTooLong;

  /// No description provided for @supportYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get supportYou;

  /// No description provided for @supportAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get supportAdmin;

  /// No description provided for @supportLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load messages.'**
  String get supportLoadFailed;

  /// No description provided for @supportRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get supportRetry;

  /// No description provided for @supportRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get supportRefresh;

  /// No description provided for @supportLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get supportLinkFailed;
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
