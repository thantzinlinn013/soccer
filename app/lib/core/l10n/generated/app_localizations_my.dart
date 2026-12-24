// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Burmese (`my`).
class AppLocalizationsMy extends AppLocalizations {
  AppLocalizationsMy([String locale = 'my']) : super(locale);

  @override
  String get appTitle => 'ဘောလုံးကွင်း စာရင်း';

  @override
  String get today => 'ဒီနေ့';

  @override
  String get daySchedule => 'ပွဲစာရင်း';

  @override
  String get newBooking => 'ပွဲအသစ်';

  @override
  String get newBookingTitle => 'ပွဲအသစ် ထည့်';

  @override
  String get editBookingTitle => 'ပွဲ ပြင်ဆင်';

  @override
  String get bookingDetails => 'ပွဲ အသေးစိတ်';

  @override
  String get completed => 'ကန်ပြီး';

  @override
  String get booked => 'ဘွတ်ကင်';

  @override
  String get cancelled => 'ဖျက်သိမ်း';

  @override
  String get income => 'ဝင်ငွေ';

  @override
  String get totalMatches => 'ပွဲ';

  @override
  String get remaining => 'ကျန်';

  @override
  String get upcoming => 'ကျန်ရှိ ပွဲများ';

  @override
  String get noMatches => 'ပွဲ မရှိသေးပါ';

  @override
  String get free => 'လွတ်နေသည်';

  @override
  String get now => 'ယခု';

  @override
  String currentTime(String time) {
    return 'ယခု $time';
  }

  @override
  String get teamName => 'အသင်းနာမည်';

  @override
  String get phone => 'ဖုန်းနံပါတ်';

  @override
  String get date => 'ရက်စွဲ';

  @override
  String get startTime => 'စတင်ချိန်';

  @override
  String get endTime => 'ပြီးဆုံးချိန်';

  @override
  String get price => 'ကွင်းခ (ကျပ်)';

  @override
  String get deposit => 'ကြိုတင်ငွေ (ကျပ်)';

  @override
  String get note => 'မှတ်ချက်';

  @override
  String get save => 'သိမ်းမည်';

  @override
  String get close => 'ပိတ်';

  @override
  String get discard => 'မလုပ်တော့';

  @override
  String get deleteMatch => 'ဖျက်သိမ်း';

  @override
  String get markCompleted => 'ကန်ပြီးသား သတ်မှတ်';

  @override
  String get depositRefund => 'ကြိုတင်ငွေ ပြန်အမ်းမည်';

  @override
  String get depositShort => 'ကြိုတင်ငွေ';

  @override
  String get depositRefunded => 'ကြိုတင်ငွေ ပြန်အမ်းပြီး';

  @override
  String get depositNotRefunded => 'ကြိုတင်ငွေ မအမ်း';

  @override
  String get cancelQuestion => 'ပွဲကို ဖျက်သိမ်းမလား?';

  @override
  String get cancelHint =>
      'ကြိုတင်ငွေကို ပြန်မအမ်းပါက ဝင်ငွေစာရင်းထဲ ထည့်တွက်ပါမည်။';

  @override
  String get confirm => 'သေချာသည်';

  @override
  String get timePassedTitle => 'အချိန်ကျော်သွားပါပြီ';

  @override
  String get timePassedConfirm => 'ကန်ပြီးအဖြစ် မှတ်တမ်းတင်ရန် သေချာပြီလား?';

  @override
  String get pastBookingNotice =>
      'အချိန်ကျော်သွားပါပြီ — ကန်ပြီး သို့မဟုတ် ဖျက်သိမ်းအဖြစ်သာ မှတ်တမ်းတင်နိုင်ပါသည်။';

  @override
  String get recordCompleted => 'ကန်ပြီး မှတ်တမ်းတင်မည်';

  @override
  String get recordCancelled => 'ဖျက်သိမ်း မှတ်တမ်းတင်မည်';

  @override
  String get required => 'ဖြည့်ရန် လိုအပ်ပါသည်';

  @override
  String get invalidNumber => 'ဂဏန်း မှန်ကန်စွာ ထည့်ပါ';

  @override
  String get invalidPhone =>
      'မြန်မာဖုန်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ (ဥပမာ 09xxxxxxxxx)';

  @override
  String get teamTooLong => 'အသင်းနာမည် ၁၀၀ လုံးထက် မကျော်ရ';

  @override
  String get depositTooLarge => 'ကြိုတင်ငွေသည် ကွင်းခထက် မများရ';

  @override
  String get nonNegative => '၀ နှင့် အထက် ဖြစ်ရမည်';

  @override
  String get endAfterStart => 'ပြီးဆုံးချိန်က စတင်ချိန်ထက် နောက်ကျရမည်';

  @override
  String get invalidDate => 'ရက်စွဲ မမှန်ပါ';

  @override
  String get invalidTime => 'အချိန် မမှန်ပါ';

  @override
  String get bookingSaved => 'ပွဲ သိမ်းပြီးပါပြီ';

  @override
  String get bookingUpdated => 'ပွဲ ပြင်ပြီးပါပြီ';

  @override
  String get bookingCompleted => 'ကန်ပြီးသား သတ်မှတ်ပြီးပါပြီ';

  @override
  String get bookingCancelled => 'ပွဲ ဖျက်သိမ်းပြီးပါပြီ';

  @override
  String get bookingNotFound => 'ပွဲ မတွေ့ပါ';

  @override
  String get genericError => 'အမှား ဖြစ်သွားပါသည်။ ထပ်စမ်းပါ။';

  @override
  String get loadFailed => 'ဒေတာ မရယူနိုင်ပါ';

  @override
  String get retry => 'ထပ်စမ်းပါ';

  @override
  String get oneHour => '၁ နာရီ';

  @override
  String slotTaken(String team) {
    return 'ဒီအချိန်မှာ \"$team\" ပွဲ ရှိပြီးသားပါ';
  }

  @override
  String get cancelledCannotComplete =>
      'ဖျက်သိမ်းထားတဲ့ ပွဲကို ကန်ပြီးသား မသတ်မှတ်နိုင်ပါ';

  @override
  String get slotTakenShort => 'မအားပါ';

  @override
  String get expenses => 'ထွက်ငွေ';

  @override
  String get expenseList => 'ထွက်ငွေ စာရင်း';

  @override
  String get newExpense => 'ထွက်ငွေ ထည့်';

  @override
  String get editExpense => 'ထွက်ငွေ ပြင်ဆင်';

  @override
  String get category => 'အမျိုးအစား';

  @override
  String get amount => 'ပမာဏ (ကျပ်)';

  @override
  String get totalExpense => 'စုစုပေါင်း ထွက်ငွေ';

  @override
  String get noExpenses => 'ထွက်ငွေ မရှိသေးပါ';

  @override
  String get deleteExpense => 'ဖျက်မည်';

  @override
  String get deleteExpenseQuestion => 'ထွက်ငွေ ဖျက်မလား?';

  @override
  String get deleteExpenseHint =>
      'မှတ်တမ်း ကျန်ပါမည် (soft delete)။ စာရင်း/report ထဲ မပါပါ။';

  @override
  String get amountPositive => 'ပမာဏသည် ၀ ထက် ကြီးရမည်';

  @override
  String get noteTooLong => 'မှတ်ချက် ၂၀၀ လုံးထက် မကျော်ရ';

  @override
  String get expenseSaved => 'ထွက်ငွေ သိမ်းပြီးပါပြီ';

  @override
  String get expenseUpdated => 'ထွက်ငွေ ပြင်ပြီးပါပြီ';

  @override
  String get expenseDeleted => 'ထွက်ငွေ ဖျက်ပြီးပါပြီ';

  @override
  String get expenseNotFound => 'ထွက်ငွေ မတွေ့ပါ';

  @override
  String get deletedCannotEdit => 'ဖျက်ထားတဲ့ ထွက်ငွေကို မပြင်နိုင်ပါ';

  @override
  String get selectMonth => 'လ ရွေးပါ';

  @override
  String recordCount(int count) {
    return '$count မှတ်တမ်း';
  }

  @override
  String get reports => 'Report';

  @override
  String get monthly => 'လစဉ်';

  @override
  String get yearly => 'နှစ်စဉ်';

  @override
  String get matchCount => 'ပွဲအရေအတွက်';

  @override
  String get totalIncome => 'စုစုပေါင်း ဝင်ငွေ';

  @override
  String get net => 'အသားတင်';

  @override
  String get expenseByCategory => 'ထွက်ငွေ အမျိုးအစားအလိုက်';

  @override
  String get monthlyBreakdown => 'လအလိုက် အကျဉ်း';

  @override
  String get selectYear => 'နှစ် ရွေးပါ';

  @override
  String yearLabel(int year) {
    return '$year ခုနှစ်';
  }

  @override
  String get previousMonth => 'ယခင် လ';

  @override
  String get nextMonth => 'နောက် လ';

  @override
  String get previousYear => 'ယခင် နှစ်';

  @override
  String get nextYear => 'နောက် နှစ်';

  @override
  String get previousDay => 'ယခင် နေ့';

  @override
  String get nextDay => 'နောက် နေ့';

  @override
  String matchCountValue(int count) {
    return '$count ပွဲ';
  }

  @override
  String get categoryElectricity => 'မီးဖိုး';

  @override
  String get categoryWater => 'ရေဖိုး';

  @override
  String get categoryMaintenance => 'ပြုပြင်ထိန်းသိမ်း';

  @override
  String get categoryStaff => 'ဝန်ထမ်း';

  @override
  String get categoryFootball => 'ဘောလုံးဖိုး';

  @override
  String get settings => 'ဆက်တင်';

  @override
  String get security => 'လုံခြုံရေး';

  @override
  String get language => 'ဘာသာစကား';

  @override
  String get publicPage => 'Public စာမျက်နှာ';

  @override
  String get publicPageHint =>
      'ဒီလင့်ကို customer တွေကို မျှဝေပါ။ App သွင်းစရာ၊ login လုပ်စရာမလိုဘဲ အား/မအား အချိန်တွေကို ကြည့်ပြီး ဖုန်းဆက်နိုင်ပါမည်။';

  @override
  String get ownerPhone => 'ကွင်းပိုင်ရှင် ဖုန်းနံပါတ်';

  @override
  String get ownerPhoneHint =>
      'Customer တွေ ဖုန်းဆက်ပြီး ပွဲအချိန်ယူနိုင်ရန် public စာမျက်နှာမှာ ပြပါမည်';

  @override
  String get ownerPhoneSaved => 'ဖုန်းနံပါတ် သိမ်းပြီးပါပြီ';

  @override
  String get ownerPhoneInvalid =>
      'မြန်မာဖုန်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ (ဥပမာ 09xxxxxxxxx)';

  @override
  String get publicLink => 'Public အချိန်ဇယား လင့်';

  @override
  String get copyLink => 'လင့် ကူးယူ';

  @override
  String get linkCopied => 'လင့် ကူးယူပြီးပါပြီ';

  @override
  String get myanmar => 'မြန်မာ';

  @override
  String get english => 'English';

  @override
  String get selectLanguage => 'ဘာသာစကား ရွေးပါ';

  @override
  String get continueLabel => 'ဆက်လုပ်';

  @override
  String get setupPinTitle => 'PIN သတ်မှတ်';

  @override
  String get setupPinIntro => 'အက်ပ် ဖွင့်တိုင်း ဒီ PIN ၆ လုံးကို ထည့်ရပါမည်။';

  @override
  String get enterPin => 'PIN ၆ လုံး ထည့်ပါ';

  @override
  String get confirmPin => 'PIN ကို ထပ်ထည့်ပါ';

  @override
  String get createPin => 'PIN သတ်မှတ်မည်';

  @override
  String get pinFormat => 'PIN သည် ဂဏန်း ၆ လုံး အတိအကျ ဖြစ်ရမည်';

  @override
  String get pinMismatch => 'PIN နှစ်ခု မတူပါ';

  @override
  String get recoveryTitle => 'Recovery code';

  @override
  String get recoveryShownOnce =>
      'ဒီကုဒ်ကို တစ်ခါပဲ ပြပါမည်။ စာရွက်ပေါ် ရေးထားပါ သို့မဟုတ် password manager မှာ သိမ်းပါ။';

  @override
  String get recoveryLostWarning =>
      'ဒီကုဒ် ပျောက်ရင် PIN ပြန်မသတ်မှတ်နိုင်ပါ။ ဒေတာ မပျက်ပါ။';

  @override
  String get iSavedIt => 'သိမ်းထားပြီးပါပြီ';

  @override
  String get copyCode => 'ကုဒ် ကူးယူ';

  @override
  String get codeCopied => 'Recovery code ကူးယူပြီးပါပြီ';

  @override
  String get unlockTitle => 'PIN ထည့်ပါ';

  @override
  String get unlock => 'ဖွင့်မည်';

  @override
  String wrongPinRemaining(int count) {
    return 'PIN မှားပါ။ ကျန် $count ကြိမ်';
  }

  @override
  String lockedOut(int seconds) {
    return 'အကြိမ်ရေ ကျော်သွားပါပြီ။ $seconds စက္ကန့် စောင့်ပါ။';
  }

  @override
  String get forgotPin => 'PIN မေ့ပါသလား?';

  @override
  String get unlockWithBiometric => 'Biometric နဲ့ ဖွင့်';

  @override
  String get biometricReason => 'အက်ပ် ဖွင့်ရန် အတည်ပြုပါ';

  @override
  String get biometricFailed => 'Biometric မအောင်မြင်ပါ။ PIN ထည့်ပါ။';

  @override
  String get recoveryEntryTitle => 'Recovery code';

  @override
  String get recoveryEntryHint => 'သိမ်းထားတဲ့ စာလုံး ၁၂ လုံး ကုဒ် ထည့်ပါ';

  @override
  String get verify => 'စစ်ဆေး';

  @override
  String get invalidRecoveryCode => 'Recovery code မမှန်ပါ';

  @override
  String get resetPinTitle => 'PIN အသစ် သတ်မှတ်';

  @override
  String get saveNewPin => 'PIN အသစ် သိမ်း';

  @override
  String get currentPin => 'လက်ရှိ PIN';

  @override
  String get newPin => 'PIN အသစ်';

  @override
  String get confirmNewPin => 'PIN အသစ် ထပ်ထည့်';

  @override
  String get changePin => 'PIN ပြောင်း';

  @override
  String get changePinHint => 'PIN ပြောင်းရင် recovery code အသစ် ထုတ်ပါမည်။';

  @override
  String get pinChanged => 'PIN ပြောင်းပြီးပါပြီ';

  @override
  String get currentPinWrong => 'လက်ရှိ PIN မမှန်ပါ';

  @override
  String get biometric => 'Biometric ဖွင့်ခြင်း';

  @override
  String get biometricHint => 'လက်ဗွေ/မျက်နှာ နဲ့ ဖွင့်နိုင်';

  @override
  String get biometricUnavailable => 'ဒီ device မှာ biometric မရပါ';

  @override
  String get newRecoveryTitle => 'Recovery code အသစ်';

  @override
  String get newRecoveryReady =>
      'PIN ပြောင်းပြီးပါပြီ။ ဒီကုဒ်အသစ်ကို သိမ်းထားပါ — ကုဒ်အဟောင်း မသုံးနိုင်တော့ပါ။';

  @override
  String get sync => 'ချိတ်ဆက်မှု';

  @override
  String get syncNow => 'ယခု ချိတ်ဆက်';

  @override
  String get syncSyncing => 'ချိတ်ဆက်နေသည်…';

  @override
  String get syncSynced => 'အားလုံး ချိတ်ဆက်ပြီးပါပြီ';

  @override
  String syncPending(int count) {
    return 'ပြောင်းလဲမှု $count ခု စောင့်နေသည်';
  }

  @override
  String get syncOffline => 'အော့ဖ်လိုင်း — အွန်လိုင်းရရင် ချိတ်ဆက်မည်';

  @override
  String get syncError => 'ချိတ်ဆက်မှု မအောင်မြင်';

  @override
  String get syncAuthRequired => 'အွန်လိုင်းရှိစဉ် PIN ဖွင့်ပြီး ချိတ်ဆက်ပါ';

  @override
  String syncLastAt(String time) {
    return 'နောက်ဆုံး ချိတ်ဆက်ချိန် $time';
  }

  @override
  String get syncNever => 'ချိတ်ဆက်ထားခြင်း မရှိသေး';

  @override
  String get accountTitle => 'ကြိုဆိုပါတယ်';

  @override
  String get accountSubtitle =>
      'ကွင်းဘွတ်ကင်၊ ဝင်ငွေ နဲ့ ထွက်ငွေကို အက်ပ်တစ်ခုတည်းကနေ စီမံပါ။';

  @override
  String get loginTab => 'အကောင့်ဝင်ရန်';

  @override
  String get registerTab => 'အကောင့်ဖွင့်ရန်';

  @override
  String get registerTitle => 'ကွင်းပိုင်ရှင် အကောင့် ဖွင့်ရန်';

  @override
  String get registerSubtitle => '၇ ရက် အခမဲ့ စမ်းသုံးနိုင်ပါသည်။';

  @override
  String get loginTitle => 'သင့်အကောင့်သို့ ဝင်ရန်';

  @override
  String get loginSubtitle =>
      'မှတ်ပုံတင်ထားသော ဖုန်းနံပါတ်နှင့် စကားဝှက်ကို ထည့်ပါ။';

  @override
  String get ownerName => 'သင့်နာမည်';

  @override
  String get fieldName => 'ကွင်းအမည်';

  @override
  String get phoneNumber => 'ဖုန်းနံပါတ်';

  @override
  String get password => 'စကားဝှက်';

  @override
  String get passwordHint => 'အနည်းဆုံး စာလုံး ၆ လုံး';

  @override
  String get signIn => 'ဝင်မည်';

  @override
  String get createAccount => 'အကောင့်ဖွင့်မည်';

  @override
  String get phoneFormat =>
      'မြန်မာဖုန်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ (ဥပမာ 09xxxxxxxxx)';

  @override
  String get passwordTooShort => 'စကားဝှက်သည် စာလုံး ၆ လုံးအထက် ရှိရမည်';

  @override
  String get accountPhoneTaken =>
      'ဒီဖုန်းနံပါတ်ဖြင့် အကောင့်ဖွင့်ထားပြီးသား ဖြစ်သည်။';

  @override
  String get invalidCredentials => 'ဖုန်းနံပါတ် သို့မဟုတ် စကားဝှက် မမှန်ပါ။';

  @override
  String get networkError =>
      'ဆာဗာနှင့် မချိတ်ဆက်နိုင်ပါ။ အင်တာနက်ချိတ်ဆက်မှုကို စစ်ပါ။';

  @override
  String get account => 'အကောင့်';

  @override
  String get accountNote =>
      'သင့်ဒေတာကို အကောင့်တစ်ခုချင်းစီ သီးသန့်ထားပြီး device တွေအကြား sync လုပ်ပါသည်။';

  @override
  String get subscription => 'သက်တမ်း';

  @override
  String get planTrial => 'အခမဲ့ စမ်းသုံး';

  @override
  String get planMonthly => 'လစဉ်';

  @override
  String get planYearly => 'နှစ်စဉ်';

  @override
  String get accessActive => 'အသုံးပြုနိုင်သည်';

  @override
  String get accessExpired => 'သက်တမ်းကုန်';

  @override
  String get accessSuspended => 'ပိတ်ထားသည်';

  @override
  String expiresOn(String date) {
    return 'သက်တမ်းကုန်မည့်ရက် $date';
  }

  @override
  String get manageSubscription => 'သက်တမ်းနှင့် ငွေပေးချေမှု';

  @override
  String get billingHint =>
      'ဈေးနှုန်း၊ လွှဲငွေအချက်အလက်နှင့် ငွေပေးချေမှု မှတ်တမ်းများ ကြည့်ပါ';

  @override
  String get billing => 'သက်တမ်းနှင့် ငွေပေးချေမှု';

  @override
  String get subscriptionStatus => 'သက်တမ်း အခြေအနေ';

  @override
  String get currentPlan => 'လက်ရှိ အစီအစဉ်';

  @override
  String get subscriptionExpires => 'သက်တမ်းကုန်ဆုံးချိန်';

  @override
  String get pricingNotSet =>
      'ဈေးနှုန်း မသတ်မှတ်ရသေးပါ။ Platform admin ကို ဆက်သွယ်ပါ။';

  @override
  String get billingLocation => 'သင့်တည်နေရာ';

  @override
  String get billingMonthlyFee => 'လစဉ်ကြေး';

  @override
  String get billingLocationUnassigned => 'မသတ်မှတ်ရသေးပါ';

  @override
  String get billingFeeNotSet => 'လစဉ်ကြေး မသတ်မှတ်ရသေးပါ';

  @override
  String get locationNotAssigned =>
      'သင့်အကောင့်အတွက် တည်နေရာ မသတ်မှတ်ရသေးပါ။ တည်နေရာနှင့် လစဉ်ကြေး သတ်မှတ်ရန် platform admin ကို ဆက်သွယ်ပါ။';

  @override
  String get pricingNotSetForLocation =>
      'သင့်တည်နေရာအတွက် ဈေးနှုန်း မသတ်မှတ်ရသေးပါ။ Platform admin ကို ဆက်သွယ်ပါ။';

  @override
  String get platformPlans => 'ကာလ ရွေးပါ';

  @override
  String get perMonth => 'တစ်လ';

  @override
  String get perYear => 'တစ်နှစ်';

  @override
  String get paymentInstructions => 'ငွေပေးချေရန် လမ်းညွှန်';

  @override
  String get kbzpay => 'KBZPay';

  @override
  String get wavepay => 'WavePay';

  @override
  String get bankTransfer => 'ဘဏ်လွှဲ';

  @override
  String get accountName => 'အကောင့်အမည်';

  @override
  String get accountNumber => 'အကောင့်နံပါတ်';

  @override
  String get bankName => 'ဘဏ်';

  @override
  String get submitPaymentHint =>
      'ငွေပမာဏ အတိအကျ လွှဲပြီးနောက် ဒီအကြောင်းကြားချက်ကို ပို့ပါ။ Admin က အတည်ပြုပြီး သက်တမ်း တိုးပေးပါမည်။';

  @override
  String get paymentPlan => 'အစီအစဉ်';

  @override
  String get paymentMethod => 'ငွေပေးချေနည်း';

  @override
  String get senderPhone => 'လွှဲငွေသုံးသည့် ဖုန်းနံပါတ်';

  @override
  String get reference => 'ငွေလွှဲ အမှတ်စဉ် / ရည်ညွှန်းနံပါတ် (မဖြစ်မနေ မဟုတ်)';

  @override
  String get paymentNote => 'မှတ်ချက် (မဖြစ်မနေ မဟုတ်)';

  @override
  String get submitPayment => 'ငွေပေးချေမှု အကြောင်းကြားမည်';

  @override
  String get paymentSubmitted =>
      'ငွေပေးချေမှု ပို့ပြီးပါပြီ။ Admin အတည်ပြုချက်ကို စောင့်ပါ။';

  @override
  String get pricingNotConfiguredError =>
      'သင့်တည်နေရာအတွက် ဈေးနှုန်း မသတ်မှတ်ရသေးပါ။ Platform admin ကို ဆက်သွယ်ပါ။';

  @override
  String get paymentHistory => 'ကျွန်ုပ်၏ ငွေပေးချေမှု အကြောင်းကြားချက်များ';

  @override
  String get noPayments => 'ငွေပေးချေမှု အကြောင်းကြားချက် မရှိသေးပါ';

  @override
  String get paymentPending => 'စစ်ဆေးရန် စောင့်နေသည်';

  @override
  String get paymentApproved => 'အတည်ပြုပြီး';

  @override
  String get paymentRejected => 'ပယ်ချပြီး';

  @override
  String paymentReviewNote(String note) {
    return 'Admin မှတ်ချက်: $note';
  }

  @override
  String get refresh => 'ပြန်လည်ရယူ';

  @override
  String get signOut => 'အကောင့်ထွက်ရန်';

  @override
  String get signOutQuestion => 'ဒီအကောင့်ကနေ ထွက်မလား?';

  @override
  String get signOutHint =>
      'ဒီ device ထဲက ပွဲများ၊ ထွက်ငွေများနှင့် PIN ကို ဖျက်ပါမည်။ မသိမ်းရသေးသော ပြောင်းလဲမှုများ မရှိအောင် အရင် sync လုပ်ထားပါ။';

  @override
  String get readOnlyTitle => 'ဖတ်ရုံသာ အခြေအနေ';

  @override
  String get readOnlyMessage =>
      'လက်ရှိဒေတာကို ကြည့်နိုင်သော်လည်း သက်တမ်း ပြန်မသက်သွားမချင်း အသစ်ထည့်ခြင်း၊ ပြင်ခြင်းနှင့် sync လုပ်ခြင်း ပိတ်ထားပါသည်။';

  @override
  String get subscriptionExpiredBanner =>
      'သက်တမ်း ကုန်သွားပါပြီ။ ဒေတာ အသစ်ထည့်/ပြင်ရန် သက်တမ်းတိုးပါ။';

  @override
  String get accountSuspendedBanner =>
      'အကောင့်ကို ပိတ်ထားပါသည်။ Support ကို ဆက်သွယ်ပါ။';

  @override
  String get syncRestricted => 'သက်တမ်း မသက်ဝင်ပါ — ဖတ်ရုံသာ';

  @override
  String get publicLinkUnavailable =>
      'Public အချိန်ဇယား လင့်ရရန် အကောင့်ဝင်ပါ။';

  @override
  String get categoryNameRequired => 'အမျိုးအစား နာမည် ထည့်ပါ';

  @override
  String get categoryNameTooLong => 'အမျိုးအစား နာမည် ၆၀ လုံးထက် မကျော်ရ';

  @override
  String get categoryDuplicate => 'ဒီအမျိုးအစား ရှိပြီးသားပါ';

  @override
  String get newCategory => 'အမျိုးအစား ထည့်';

  @override
  String get categoryName => 'အမျိုးအစား နာမည်';

  @override
  String get categoryAdded => 'အမျိုးအစား ထည့်ပြီးပါပြီ';

  @override
  String get deleteCategory => 'အမျိုးအစား ဖျက်မည်';

  @override
  String get deleteCategoryQuestion => 'ဒီအမျိုးအစားကို ဖျက်မလား?';

  @override
  String get deleteCategoryHint =>
      'ရှိပြီးသား ထွက်ငွေနဲ့ report တွေမှာ အမျိုးအစားနာမည် ဆက်ပြပါမည်။';

  @override
  String get categoryDeleted => 'အမျိုးအစား ဖျက်ပြီးပါပြီ';

  @override
  String get expenseCategories => 'ထွက်ငွေ အမျိုးအစားများ';

  @override
  String get customCategoryHint =>
      'ထွက်ငွေအတွက် ကိုယ်ပိုင် အမျိုးအစား ထည့်နိုင်ပါသည်';

  @override
  String get appearance => 'အသွင်အပြင်';

  @override
  String get themeSystem => 'စနစ်အတိုင်း';

  @override
  String get themeLight => 'အလင်း';

  @override
  String get themeDark => 'အမှောင်';

  @override
  String planDuration(int count) {
    return '$count လ';
  }

  @override
  String get transferAccountName => 'ငွေလွှဲအကောင့် အမည်';

  @override
  String get senderName => 'ငွေလွှဲအကောင့် အမည်';

  @override
  String get paymentAccountName => 'ငွေလွှဲအကောင့် အမည်';

  @override
  String planCustom(int count) {
    return '$count လ';
  }

  @override
  String get defaultFee => 'မူလ ကွင်းခ';

  @override
  String get add => 'ထည့်';

  @override
  String get customMonthsOption => 'ကိုယ်တိုင်သတ်မှတ်';

  @override
  String get customMonthsLabel => 'လ အရေအတွက် (၁–၁၂၀)';

  @override
  String get customMonthsInvalid => 'လ အရေအတွက်ကို ၁ မှ ၁၂၀ အတွင်း ထည့်ပါ';

  @override
  String customPaymentBreakdown(
    String months,
    String monthlyPrice,
    String total,
  ) {
    return 'ကျသင့်ငွေ: $months × $monthlyPrice = $total';
  }

  @override
  String get pendingPaymentExists =>
      'စောင့်ဆိုင်းနေသော ငွေပေးချေမှု အကြောင်းကြားစာ ရှိပါသည်။ Admin အတည်ပြု/ပယ်ချပြီးမှ အသစ်ထပ်ပို့နိုင်ပါမည်။';

  @override
  String get paymentDelete => 'မှတ်တမ်း ဖျက်မည်';

  @override
  String get paymentDeleteQuestion => 'ငွေပေးချေမှု မှတ်တမ်းကို ဖျက်မလား?';

  @override
  String get paymentDeleteHint =>
      'သင့်စာရင်းထဲက ဖျက်ပါမည်။ Admin မှတ်တမ်းတွင် စစ်ဆေးမှုအတွက် ကျန်ပါမည်။';

  @override
  String get paymentDeleted => 'ငွေပေးချေမှု မှတ်တမ်း ဖျက်ပြီးပါပြီ';

  @override
  String get paymentDeletePending =>
      'စောင့်ဆိုင်းနေသော အကြောင်းကြားစာကို Admin စစ်ဆေးပြီးမှ ဖျက်နိုင်ပါမည်။';

  @override
  String get editAccount => 'အကောင့် အချက်အလက် ပြင်မည်';

  @override
  String get editAccountTitle => 'အကောင့်အမည်နှင့် ဖုန်းနံပါတ် ပြင်မည်';

  @override
  String get accountSaved => 'အကောင့် အချက်အလက် ပြင်ပြီးပါပြီ';

  @override
  String get accountNameInvalid => 'အမည်ကို ၁–၁၀၀ စာလုံးအတွင်း ထည့်ပါ';

  @override
  String get onlineBookingSettings => 'အွန်လိုင်း ဘွတ်ကင် ဆက်တင်';

  @override
  String get onlineBookingSettingsHint =>
      'သင့် public schedule link ကနေ customer များ ဘွတ်ကင်တင်ပြီး ငွေကြိုလွှဲနိုင်သည်။';

  @override
  String get acceptOnlineBookings => 'အွန်လိုင်း ဘွတ်ကင် လက်ခံမည်';

  @override
  String get acceptOnlineBookingsHint =>
      'Customer များက အားနေသော slot ရွေးပြီး MMQR ဖြင့် ငွေလွှဲကာ လူကြီးမင်းက အတည်ပြု/ပယ်ချနိုင်သည်။';

  @override
  String get onlineBookingPrice => 'အွန်လိုင်း ဘွတ်ကင်ခ (ကျပ်)';

  @override
  String get onlineBookingPriceHint => 'မထည့်ပါက မူလ 15,000 ကျပ်ကို သုံးမည်';

  @override
  String get onlineBookingDefaultOption => 'မူလ (15,000 ကျပ်)';

  @override
  String get onlineBookingPriceInvalid =>
      '၁ မှ ၁၀၀,၀၀၀,၀၀၀ ကျပ်အတွင်း ကိန်းပြည့်ထည့်ပါ';

  @override
  String effectiveOnlineBookingPrice(String price) {
    return 'Customer များ ပေးရမည့်ငွေ $price';
  }

  @override
  String get mmqrImage => 'MMQR / ငွေပေးချေမှု QR ပုံ';

  @override
  String get mmqrImageHint =>
      'PNG, JPEG သို့မဟုတ် WebP (450 KB အောက်)။ Slot ကိုင်ထားသူ customer ကိုသာ ပြသည်။';

  @override
  String get pickQrImage => 'QR ပုံ ရွေးမည်';

  @override
  String get changeQrImage => 'QR ပုံ ပြောင်းမည်';

  @override
  String get removeQrImage => 'ပုံ ဖယ်ရှားမည်';

  @override
  String get qrImageUnsupported => 'PNG, JPEG သို့မဟုတ် WebP ပုံကို ရွေးပါ';

  @override
  String get qrImageTooLarge =>
      'ပုံကို ချုံ့ပြီးလည်း ကြီးနေသည်။ ပိုသေးသော QR screenshot ရွေးပါ';

  @override
  String get paymentInstructionsHint =>
      'QR အောက်တွင် ပြမည့် အတိုချုပ် ညွှန်ကြားချက်';

  @override
  String get paymentDetailsRequired =>
      'အွန်လိုင်း ဘွတ်ကင် ဖွင့်မီ MMQR ပုံ သို့မဟုတ် ငွေလွှဲဖုန်း/အကောင့်အမည် ထည့်ပါ';

  @override
  String get onlineBookingSaved => 'အွန်လိုင်း ဘွတ်ကင် ဆက်တင် သိမ်းပြီးပါပြီ';

  @override
  String get onlineBookingOn => 'ဖွင့်ထား';

  @override
  String get onlineBookingOff => 'ပိတ်ထား';

  @override
  String onlineBookingSummary(String status, String price) {
    return '$status · $price';
  }

  @override
  String get onlineBookingRequests => 'အွန်လိုင်း ဘွတ်ကင် တောင်းဆိုမှုများ';

  @override
  String get onlineBookingReview => 'ငွေပေးချေမှု စစ်ဆေးရန်';

  @override
  String get filterAll => 'အားလုံး';

  @override
  String get onlineStatusAwaitingPayment => 'ငွေလွှဲရန် စောင့်နေသည်';

  @override
  String get onlineStatusPendingReview => 'စစ်ဆေးရန် စောင့်နေသည်';

  @override
  String get onlineStatusConfirmed => 'အတည်ပြုပြီး';

  @override
  String get onlineStatusRejected => 'ပယ်ချပြီး';

  @override
  String get onlineStatusCancelled => 'ပယ်ဖျက်ပြီး';

  @override
  String get onlineStatusExpired => 'သက်တမ်းကုန်ပြီး';

  @override
  String get onlineBookingsEmpty => 'အွန်လိုင်း ဘွတ်ကင် တောင်းဆိုမှု မရှိသေးပါ';

  @override
  String onlineBookingNewPayment(String team) {
    return '$team က အွန်လိုင်း ငွေပေးချေမှု တင်ထားသည်';
  }

  @override
  String get onlineBookingNewPaymentBody =>
      'အတည်ပြု/ပယ်ချရန် တောင်းဆိုမှုကို ဖွင့်ပါ';

  @override
  String get view => 'ကြည့်မည်';

  @override
  String get paymentSlip => 'ငွေလွှဲ ပြေစာ';

  @override
  String get noPaymentSlip => 'ပြေစာ မပါ';

  @override
  String get paymentReference => 'ငွေလွှဲ အမှတ်အသား';

  @override
  String get paymentSenderName => 'ငွေလွှဲသူ အမည်';

  @override
  String get paymentSenderPhone => 'ငွေလွှဲသူ ဖုန်း';

  @override
  String get paymentSubmittedAt => 'တင်သည့်အချိန်';

  @override
  String get customerPhone => 'Customer ဖုန်း';

  @override
  String get reviewNoteLabel => 'စစ်ဆေးမှု မှတ်ချက် (မလိုအပ်)';

  @override
  String get approvePayment => 'ငွေပေးချေမှု အတည်ပြုမည်';

  @override
  String get rejectRequest => 'တောင်းဆိုမှု ပယ်ချမည်';

  @override
  String get approveRequestQuestion => 'ဤအွန်လိုင်း ဘွတ်ကင်ကို အတည်ပြုမလား?';

  @override
  String approveRequestHint(String team, String price) {
    return '$team · $price\nဘွတ်ကင် အတည်ပြုပြီး slot ကို ဆက်ကိုင်ထားမည်။';
  }

  @override
  String get rejectRequestQuestion => 'ဤတောင်းဆိုမှုကို ပယ်ချမလား?';

  @override
  String get rejectRequestHint =>
      'Slot ပြန်လွတ်သွားပြီး customer က ဘွတ်ကင်/ငွေလွှဲ ပြန်လုပ်နိုင်မည်။';

  @override
  String get onlineBookingApproved => 'ဘွတ်ကင် အတည်ပြုပြီးပါပြီ';

  @override
  String get onlineBookingRejected => 'တောင်းဆိုမှု ပယ်ချပြီးပါပြီ';

  @override
  String get onlineBookingNotFound => 'ဤတောင်းဆိုမှုကို မတွေ့ပါ';

  @override
  String get paymentNotSubmitted => 'Customer က ငွေလွှဲအချက်အလက် မတင်ရသေးပါ';

  @override
  String get onlineBookingNotPending =>
      'ဤတောင်းဆိုမှုသည် စစ်ဆေးရန် မစောင့်တော့ပါ';

  @override
  String get slotPast => 'ဤပွဲအချိန် ကျော်သွားပြီ';

  @override
  String get slotAlreadyTaken =>
      'ဤအချိန်ကို အခြားသူ ဘွတ်ကင်တင်ထားပြီး သို့မဟုတ် ကိုင်ထားသည်';

  @override
  String get onlineBookingDisabled => 'အွန်လိုင်း ဘွတ်ကင် ပိတ်ထားသည်';

  @override
  String get noRefundNotice =>
      'ငွေလွှဲပြီးနောက် cancel လုပ်ပါက ငွေပြန်အမ်းမည်မဟုတ်ပါ။ / No refund after payment once cancelled.';

  @override
  String get cancelPaidBookingHint =>
      'ဤအွန်လိုင်း ဘွတ်ကင်ကို ငွေကြိုလွှဲပြီးဖြစ်သည်။ Cancel လုပ်ပါက ငွေပြန်အမ်းမည်မဟုတ်ပါ။';

  @override
  String onlineBookingSource(String amount) {
    return 'အွန်လိုင်း ဘွတ်ကင် · ပေးပြီး $amount';
  }

  @override
  String get onlineBookingPaidCancelled =>
      'ပယ်ဖျက်ပြီး · ငွေကြိုလွှဲ ပြန်မအမ်း';

  @override
  String get onlinePaidBadge => 'အွန်လိုင်း · ပေးပြီး';

  @override
  String get onlineBookingCancelledNoRefundTitle =>
      'ဘွတ်ကင် ပယ်ဖျက်ပြီး — ငွေပြန်အမ်းမည်မဟုတ်ပါ';

  @override
  String get qrAccountName => 'ငွေလွှဲ အကောင့်အမည်';

  @override
  String get qrAccountNameHint => 'ငွေလက်ခံအကောင့် အမည်';

  @override
  String get qrAccountPhone => 'ငွေလွှဲ ဖုန်းနံပါတ်';

  @override
  String get qrAccountPhoneHint =>
      'ငွေပေးချေမှု အကောင့်နှင့် ချိတ်ထားသော ဖုန်းနံပါတ်';

  @override
  String get qrInstructions => 'ငွေလွှဲ ညွှန်ကြားချက်';

  @override
  String get qrInstructionsHint =>
      'QR အောက်တွင် ပြမည့် အတိုချုပ် ညွှန်ကြားချက်';

  @override
  String get onlineBookingPendingAlertTitle =>
      'Online booking စောင့်ဆိုင်းနေပါသည်';

  @override
  String onlineBookingPendingAlertBody(String team, String date, String time) {
    return '$team · $date $time — ငွေချေထားပြီး အတည်ပြုချက် စောင့်ဆိုင်းနေပါသည်။';
  }

  @override
  String get deleteOnlineBooking => 'ဖျက်မည်';

  @override
  String get deleteOnlineBookingQuestion =>
      'အွန်လိုင်း ဘွတ်ကင်စာရင်းမှ ဖျက်မလား?';

  @override
  String get deleteOnlineBookingHint =>
      'အွန်လိုင်း ဘွတ်ကင် တောင်းဆိုမှုစာရင်းမှသာ ဖျောက်မည်။ ဘွတ်ကင် မှတ်တမ်းနှင့် report များ မပြောင်းလဲပါ။';

  @override
  String get onlineBookingDeleted => 'အွန်လိုင်း ဘွတ်ကင်စာရင်းမှ ဖျက်ပြီးပါပြီ';

  @override
  String get onlineBookingNotDeletable =>
      'အတည်ပြုပြီး၊ ပယ်ချပြီး၊ ပယ်ဖျက်ပြီး သို့မဟုတ် သက်တမ်းကုန်ပြီး တောင်းဆိုမှုများကိုသာ ဖျက်နိုင်သည်။';

  @override
  String get onlineBookingAutoDeletedTitle =>
      'အွန်လိုင်း ဘွတ်ကင်စာရင်းမှ အလိုအလျောက် ဖျက်ပြီး';

  @override
  String get onlineBookingAutoDeletedConfirmed =>
      'ပွဲအချိန် ကျော်သွားသဖြင့် အွန်လိုင်း ဘွတ်ကင်စာရင်းမှ ဖယ်လိုက်ပါပြီ။ ဘွတ်ကင်မှတ်တမ်းနှင့် report များ မပြောင်းလဲပါ။';

  @override
  String get onlineBookingAutoDeletedStale =>
      '၂၄ နာရီကြာသဖြင့် အလိုအလျောက် ဖယ်လိုက်ပါပြီ။ ဘွတ်ကင်မှတ်တမ်းနှင့် report များ မပြောင်းလဲပါ။';

  @override
  String get onlineBookingAutoDeletedPendingTimeout =>
      'ငွေပေးချေမှု စစ်ဆေးရန် ၂၄ နာရီ ကျော်သွားသဖြင့် တောင်းဆိုမှုကို ဖယ်ပြီး slot ပြန်လွှတ်လိုက်ပါပြီ။';

  @override
  String get dismiss => 'ပိတ်မည်';

  @override
  String get onlineBookingHoldWindow =>
      'Customer က ငွေလွှဲရန် ၁၀ မိနစ် ရှိသည်။';

  @override
  String get contactAdminTitle => 'Admin ကို ဆက်သွယ်ရန်';

  @override
  String get contactAdminHint =>
      'Telegram၊ ဖုန်းခေါ်ခြင်း သို့မဟုတ် chat ဖြင့် platform admin ကို ဆက်သွယ်နိုင်သည်။';

  @override
  String get contactAdminTelegram => 'Telegram';

  @override
  String get contactAdminCall => 'ဖုန်းခေါ်ရန်';

  @override
  String get contactAdminChat => 'Chat ပို့ရန်';

  @override
  String get supportChatTitle => 'Admin နှင့် စကားပြော';

  @override
  String get supportChatEmpty =>
      'မက်ဆေ့ချ် မရှိသေးပါ။ Platform admin ကို စာတစ်စောင် ပို့နိုင်ပါသည်။';

  @override
  String get supportMessageHint => 'မက်ဆေ့ချ် ရေးပါ…';

  @override
  String get supportSend => 'ပို့ရန်';

  @override
  String get supportSendFailed =>
      'မက်ဆေ့ချ် ပို့၍မရပါ။ အင်တာနက်ကို စစ်ပြီး ထပ်စမ်းပါ။';

  @override
  String get supportMessageTooLong => 'မက်ဆေ့ချ်သည် စာလုံး ၁၀၀၀ ထက် မပိုရပါ။';

  @override
  String get supportYou => 'သင်';

  @override
  String get supportAdmin => 'Admin';

  @override
  String get supportLoadFailed => 'မက်ဆေ့ချ်များ ဖတ်၍မရပါ။';

  @override
  String get supportRetry => 'ထပ်စမ်းရန်';

  @override
  String get supportRefresh => 'ပြန်လုပ်ရန်';

  @override
  String get supportLinkFailed => 'လင့်ခ်ကို ဖွင့်၍မရပါ။';
}
