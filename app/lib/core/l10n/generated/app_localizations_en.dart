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
  String get now => 'Now';

  @override
  String currentTime(String time) {
    return 'Now $time';
  }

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
  String get cancelHint =>
      'If the deposit is not refunded, it is counted as income.';

  @override
  String get confirm => 'Confirm';

  @override
  String get timePassedTitle => 'Time has passed';

  @override
  String get timePassedConfirm =>
      'Are you sure you want to record this match as completed?';

  @override
  String get pastBookingNotice =>
      'Time has passed — you can only record this as completed or cancelled.';

  @override
  String get recordCompleted => 'Record as completed';

  @override
  String get recordCancelled => 'Record as cancelled';

  @override
  String get required => 'This field is required';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String get invalidPhone =>
      'Enter a valid Myanmar phone number (e.g. 09xxxxxxxxx)';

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
  String get ownerPhoneInvalid =>
      'Enter a valid Myanmar phone number (e.g. 09xxxxxxxxx)';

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

  @override
  String get accountTitle => 'Welcome';

  @override
  String get accountSubtitle =>
      'Manage your field bookings, income and expenses from one app.';

  @override
  String get loginTab => 'Sign in';

  @override
  String get registerTab => 'Create account';

  @override
  String get registerTitle => 'Create an owner account';

  @override
  String get registerSubtitle => 'Start with a 7-day free trial.';

  @override
  String get loginTitle => 'Sign in to your account';

  @override
  String get loginSubtitle =>
      'Use the phone number and password you registered with.';

  @override
  String get ownerName => 'Your name';

  @override
  String get fieldName => 'Field name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'At least 6 characters';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get phoneFormat =>
      'Enter a valid Myanmar phone number (e.g. 09xxxxxxxxx)';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get accountPhoneTaken => 'This phone number is already registered.';

  @override
  String get invalidCredentials => 'Phone number or password is incorrect.';

  @override
  String get networkError =>
      'Cannot reach the server. Check your internet connection.';

  @override
  String get account => 'Account';

  @override
  String get accountNote =>
      'Your data is private to your account and syncs across your devices.';

  @override
  String get subscription => 'Subscription';

  @override
  String get planTrial => 'Free trial';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planYearly => 'Yearly';

  @override
  String get accessActive => 'Active';

  @override
  String get accessExpired => 'Expired';

  @override
  String get accessSuspended => 'Suspended';

  @override
  String expiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String get manageSubscription => 'Subscription & billing';

  @override
  String get billingHint => 'View prices, transfer details and payment history';

  @override
  String get billing => 'Subscription & billing';

  @override
  String get subscriptionStatus => 'Subscription status';

  @override
  String get currentPlan => 'Current plan';

  @override
  String get subscriptionExpires => 'Subscription expires';

  @override
  String get pricingNotSet =>
      'Pricing is not set yet. Please contact the platform admin.';

  @override
  String get billingLocation => 'Your location';

  @override
  String get billingMonthlyFee => 'Monthly fee';

  @override
  String get billingLocationUnassigned => 'Unassigned';

  @override
  String get billingFeeNotSet => 'Monthly fee not set yet';

  @override
  String get locationNotAssigned =>
      'No location is assigned to your account yet. Please contact the platform admin to set your location and monthly fee.';

  @override
  String get pricingNotSetForLocation =>
      'Pricing is not configured for your location yet. Please contact the platform admin.';

  @override
  String get platformPlans => 'Choose duration';

  @override
  String get perMonth => 'per month';

  @override
  String get perYear => 'per year';

  @override
  String get paymentInstructions => 'Payment instructions';

  @override
  String get kbzpay => 'KBZPay';

  @override
  String get wavepay => 'WavePay';

  @override
  String get bankTransfer => 'Bank transfer';

  @override
  String get accountName => 'Account name';

  @override
  String get accountNumber => 'Account number';

  @override
  String get bankName => 'Bank';

  @override
  String get submitPaymentHint =>
      'Transfer the exact amount, then submit this notice. An admin will confirm and activate your plan.';

  @override
  String get paymentPlan => 'Plan';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get senderPhone => 'Phone used to transfer';

  @override
  String get reference => 'Transaction / reference no. (optional)';

  @override
  String get paymentNote => 'Note (optional)';

  @override
  String get submitPayment => 'Submit payment notice';

  @override
  String get paymentSubmitted =>
      'Payment submitted. Waiting for admin approval.';

  @override
  String get pricingNotConfiguredError =>
      'Pricing is not configured for your location. Please contact the platform admin.';

  @override
  String get paymentHistory => 'My payment notices';

  @override
  String get noPayments => 'No payment notices yet';

  @override
  String get paymentPending => 'Pending review';

  @override
  String get paymentApproved => 'Approved';

  @override
  String get paymentRejected => 'Rejected';

  @override
  String paymentReviewNote(String note) {
    return 'Admin note: $note';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutQuestion => 'Sign out of this account?';

  @override
  String get signOutHint =>
      'Bookings, expenses and PIN saved on this device will be removed. Make sure your changes are synced first.';

  @override
  String get readOnlyTitle => 'Read-only mode';

  @override
  String get readOnlyMessage =>
      'You can view existing data, but adding, editing and syncing are disabled until your subscription is active again.';

  @override
  String get subscriptionExpiredBanner =>
      'Your subscription has expired. Renew to add or edit data.';

  @override
  String get accountSuspendedBanner =>
      'Your account is suspended. Please contact support.';

  @override
  String get syncRestricted => 'Subscription inactive — read-only mode';

  @override
  String get publicLinkUnavailable =>
      'Sign in to get your public schedule link.';

  @override
  String get categoryNameRequired => 'Category name is required';

  @override
  String get categoryNameTooLong =>
      'Category name must be 60 characters or fewer';

  @override
  String get categoryDuplicate => 'This category already exists';

  @override
  String get newCategory => 'Add category';

  @override
  String get categoryName => 'Category name';

  @override
  String get categoryAdded => 'Category added';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String get deleteCategoryQuestion => 'Delete this category?';

  @override
  String get deleteCategoryHint =>
      'Existing expenses and reports keep their category name.';

  @override
  String get categoryDeleted => 'Category deleted';

  @override
  String get expenseCategories => 'Expense categories';

  @override
  String get customCategoryHint => 'Add your own categories for expenses';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String planDuration(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get transferAccountName => 'Transfer account name';

  @override
  String get senderName => 'Transfer account name';

  @override
  String get paymentAccountName => 'Transfer account name';

  @override
  String planCustom(int count) {
    return '$count months';
  }

  @override
  String get defaultFee => 'Default fee';

  @override
  String get add => 'Add';

  @override
  String get customMonthsOption => 'Custom months';

  @override
  String get customMonthsLabel => 'Number of months (1–120)';

  @override
  String get customMonthsInvalid =>
      'Enter a number of months between 1 and 120';

  @override
  String customPaymentBreakdown(
    String months,
    String monthlyPrice,
    String total,
  ) {
    return 'Amount due: $months × $monthlyPrice = $total';
  }

  @override
  String get pendingPaymentExists =>
      'You already have a payment notice waiting for review. You can submit another one after the admin approves or rejects it.';

  @override
  String get paymentDelete => 'Delete record';

  @override
  String get paymentDeleteQuestion => 'Delete this payment record?';

  @override
  String get paymentDeleteHint =>
      'It will be removed from your list. The admin keeps it for audit.';

  @override
  String get paymentDeleted => 'Payment record deleted';

  @override
  String get paymentDeletePending =>
      'A pending notice can be deleted only after the admin reviews it.';

  @override
  String get editAccount => 'Edit account';

  @override
  String get editAccountTitle => 'Edit account name & phone';

  @override
  String get accountSaved => 'Account updated';

  @override
  String get accountNameInvalid => 'Enter a name (1–100 characters)';

  @override
  String get onlineBookingSettings => 'Online booking settings';

  @override
  String get onlineBookingSettingsHint =>
      'Let customers book and prepay from your public schedule link.';

  @override
  String get acceptOnlineBookings => 'Accept online bookings';

  @override
  String get acceptOnlineBookingsHint =>
      'Customers see bookable slots, pay with your MMQR, then you approve or reject.';

  @override
  String get onlineBookingPrice => 'Online booking price (MMK)';

  @override
  String get onlineBookingPriceHint => 'Leave empty for the default 15,000 MMK';

  @override
  String get onlineBookingDefaultOption => 'Default (15,000 MMK)';

  @override
  String get onlineBookingPriceInvalid =>
      'Enter a whole number between 1 and 100,000,000 MMK';

  @override
  String effectiveOnlineBookingPrice(String price) {
    return 'Customers will pay $price';
  }

  @override
  String get mmqrImage => 'MMQR / payment QR image';

  @override
  String get mmqrImageHint =>
      'PNG, JPEG or WebP up to 450 KB. Only shown to the customer holding a slot.';

  @override
  String get pickQrImage => 'Choose QR image';

  @override
  String get changeQrImage => 'Change QR image';

  @override
  String get removeQrImage => 'Remove image';

  @override
  String get qrImageUnsupported => 'Choose a PNG, JPEG or WebP image.';

  @override
  String get qrImageTooLarge =>
      'The image is too large after compression. Choose a smaller QR screenshot.';

  @override
  String get paymentInstructionsHint =>
      'Short notes shown under the QR, e.g. transfer the exact amount.';

  @override
  String get paymentDetailsRequired =>
      'Add an MMQR image or a payment phone number/account name before turning on online booking.';

  @override
  String get onlineBookingSaved => 'Online booking settings saved';

  @override
  String get onlineBookingOn => 'On';

  @override
  String get onlineBookingOff => 'Off';

  @override
  String onlineBookingSummary(String status, String price) {
    return '$status · $price';
  }

  @override
  String get onlineBookingRequests => 'Online booking requests';

  @override
  String get onlineBookingReview => 'Review payment';

  @override
  String get filterAll => 'All';

  @override
  String get onlineStatusAwaitingPayment => 'Awaiting payment';

  @override
  String get onlineStatusPendingReview => 'Pending review';

  @override
  String get onlineStatusConfirmed => 'Confirmed';

  @override
  String get onlineStatusRejected => 'Rejected';

  @override
  String get onlineStatusCancelled => 'Cancelled';

  @override
  String get onlineStatusExpired => 'Expired';

  @override
  String get onlineBookingsEmpty => 'No online booking requests';

  @override
  String onlineBookingNewPayment(String team) {
    return '$team submitted an online payment';
  }

  @override
  String get onlineBookingNewPaymentBody =>
      'Open the request to approve or reject it.';

  @override
  String get view => 'View';

  @override
  String get paymentSlip => 'Payment slip';

  @override
  String get noPaymentSlip => 'No slip attached';

  @override
  String get paymentReference => 'Transaction reference';

  @override
  String get paymentSenderName => 'Sender name';

  @override
  String get paymentSenderPhone => 'Sender phone';

  @override
  String get paymentSubmittedAt => 'Submitted at';

  @override
  String get customerPhone => 'Customer phone';

  @override
  String get reviewNoteLabel => 'Review note (optional)';

  @override
  String get approvePayment => 'Approve payment';

  @override
  String get rejectRequest => 'Reject request';

  @override
  String get approveRequestQuestion => 'Approve this online booking?';

  @override
  String approveRequestHint(String team, String price) {
    return '$team · $price\nThe booking will be confirmed and the slot stays blocked.';
  }

  @override
  String get rejectRequestQuestion => 'Reject this request?';

  @override
  String get rejectRequestHint =>
      'The slot will be released so the customer can book and pay again.';

  @override
  String get onlineBookingApproved => 'Booking confirmed';

  @override
  String get onlineBookingRejected => 'Request rejected';

  @override
  String get onlineBookingNotFound => 'This request was not found.';

  @override
  String get paymentNotSubmitted =>
      'The customer has not submitted payment details yet.';

  @override
  String get onlineBookingNotPending =>
      'This request is no longer waiting for review.';

  @override
  String get slotPast => 'This match time has already passed.';

  @override
  String get slotAlreadyTaken => 'This slot is already booked or held.';

  @override
  String get onlineBookingDisabled => 'Online booking is currently disabled.';

  @override
  String get noRefundNotice =>
      'ငွေလွှဲပြီးနောက် cancel လုပ်ပါက ငွေပြန်အမ်းမည်မဟုတ်ပါ။ / No refund after payment once cancelled.';

  @override
  String get cancelPaidBookingHint =>
      'This online booking was prepaid. Cancelling it will not refund the prepayment.';

  @override
  String onlineBookingSource(String amount) {
    return 'Online booking · Paid $amount';
  }

  @override
  String get onlineBookingPaidCancelled =>
      'Cancelled · prepayment retained (no refund)';

  @override
  String get onlinePaidBadge => 'Online · Paid';

  @override
  String get onlineBookingCancelledNoRefundTitle =>
      'Booking cancelled — no refund';

  @override
  String get qrAccountName => 'Payment account name';

  @override
  String get qrAccountNameHint => 'Name shown on the receiving account';

  @override
  String get qrAccountPhone => 'Payment phone number';

  @override
  String get qrAccountPhoneHint => 'Phone number linked to the payment account';

  @override
  String get qrInstructions => 'Payment instructions';

  @override
  String get qrInstructionsHint =>
      'Short notes shown under the QR, e.g. transfer the exact amount.';

  @override
  String get onlineBookingPendingAlertTitle =>
      'Online booking စောင့်ဆိုင်းနေပါသည်';

  @override
  String onlineBookingPendingAlertBody(String team, String date, String time) {
    return '$team · $date $time — Payment submitted and waiting for your review.';
  }

  @override
  String get deleteOnlineBooking => 'Delete';

  @override
  String get deleteOnlineBookingQuestion => 'Delete from online booking list?';

  @override
  String get deleteOnlineBookingHint =>
      'Only removed from the online booking requests list. Booking history and reports are not changed.';

  @override
  String get onlineBookingDeleted => 'Removed from online booking list';

  @override
  String get onlineBookingNotDeletable =>
      'Only confirmed, rejected, cancelled or expired requests can be deleted.';

  @override
  String get onlineBookingAutoDeletedTitle =>
      'Auto-deleted from online booking list';

  @override
  String get onlineBookingAutoDeletedConfirmed =>
      'Match time ended — removed from the online booking list. Booking history and reports are unchanged.';

  @override
  String get onlineBookingAutoDeletedStale =>
      'Removed automatically after 24 hours. Booking history and reports are unchanged.';

  @override
  String get onlineBookingAutoDeletedPendingTimeout =>
      'Payment review timed out after 24 hours — request removed and slot released.';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get onlineBookingHoldWindow =>
      'The customer has 10 minutes to submit payment.';

  @override
  String get contactAdminTitle => 'Contact admin';

  @override
  String get contactAdminHint =>
      'Reach the platform admin by Telegram, phone call, or chat.';

  @override
  String get contactAdminTelegram => 'Telegram';

  @override
  String get contactAdminCall => 'Call';

  @override
  String get contactAdminChat => 'Chat';

  @override
  String get supportChatTitle => 'Admin chat';

  @override
  String get supportChatEmpty =>
      'No messages yet. Send a message to the platform admin.';

  @override
  String get supportMessageHint => 'Write a message…';

  @override
  String get supportSend => 'Send';

  @override
  String get supportSendFailed =>
      'Could not send the message. Check your connection and try again.';

  @override
  String get supportMessageTooLong =>
      'Message must be 1000 characters or fewer.';

  @override
  String get supportYou => 'You';

  @override
  String get supportAdmin => 'Admin';

  @override
  String get supportLoadFailed => 'Could not load messages.';

  @override
  String get supportRetry => 'Retry';

  @override
  String get supportRefresh => 'Refresh';

  @override
  String get supportLinkFailed => 'Could not open the link.';
}
