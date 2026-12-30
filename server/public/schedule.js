(function () {
  'use strict';

  var pathParts = window.location.pathname.split('/').filter(Boolean);
  var publicId =
    pathParts[0] === 'schedule' && pathParts[1]
      ? decodeURIComponent(pathParts[1])
      : null;
  var API = publicId
    ? '/api/v1/public/schedule/' + encodeURIComponent(publicId)
    : null;
  var BOOKING_API = '/api/v1/public/online-bookings';
  var REFRESH_MS = 60000;
  var POLL_MS = 8000;
  var STORAGE_KEY = 'sfl.public.lang';
  var BOOKING_STORAGE_KEY = publicId
    ? 'sfl.public.booking.' + publicId
    : null;
  var ACTIVE_STATUSES = ['awaiting_payment', 'pending_review', 'confirmed'];

  function isValidMyanmarPhone(value) {
    return /^(?:\+?959|09)\d{9}$/.test(
      (value || '').trim().replace(/[\s\-()]/g, ''),
    );
  }

  function isValidTransactionRef(value) {
    return /^\d{15,25}$/.test((value || '').trim());
  }

  var COPY = {
    my: {
      title: 'ဘောလုံးကွင်း အချိန်ဇယား',
      subtitle: 'အားနေတဲ့ အချိန်ကို ကြည့်ပြီး ဖုန်းဆက်ယူပါ',
      subtitleOnline: 'အားနေတဲ့ အချိန်ကို ရွေးပြီး MMQR နဲ့ ကြိုဘွတ်ကင်လုပ်ပါ',
      chooseDate: 'ရက်ရွေးပါ',
      schedule: 'အချိန်ဇယား',
      available: 'အား',
      busy: 'မအား',
      pendingSlot: 'ဘွတ်ကင်မရသေးပါ',
      now: 'ယခု',
      nowFree: 'ယခု · အား',
      nowBusy: 'ယခု · မအား',
      clockLabel: 'လက်ရှိအချိန်',
      past: 'ကုန်ဆုံး',
      callLabel: 'ဖုန်းဆက်ပြီး အချိန်ယူရန်',
      callNow: 'ဖုန်းဆက်မည်',
      today: 'ဒီနေ့',
      tomorrow: 'မနက်ဖြန်',
      loading: 'ခဏစောင့်ပါ…',
      error: 'အချိန်ဇယား မရယူနိုင်ပါ။',
      retry: 'ထပ်စမ်းမည်',
      noPhone: 'ဖုန်းနံပါတ် မထည့်ရသေးပါ',
      noSlots: 'ဒီရက်အတွက် အချိန် မရှိပါ',
      weekdays: [
        'တနင်္ဂနွေ',
        'တနင်္လာ',
        'အင်္ဂါ',
        'ဗုဒ္ဓဟူး',
        'ကြာသပတေး',
        'သောကြာ',
        'စနေ',
      ],
      bookSlot: 'ဘွတ်ကင်',
      onlineBooking: 'အွန်လိုင်း ကြိုဘွတ်ကင်',
      bookingTitle: 'အချိန်ရွေးပြီး ဘွတ်ကင်လုပ်ပါ',
      selectedSlot: 'ရွေးထားသော အချိန်',
      price: 'ကျသင့်ငွေ',
      teamName: 'အသင်းအမည် / သင့်အမည်',
      teamPlaceholder: 'ဥပမာ — Yangon FC',
      phone: 'ဖုန်းနံပါတ်',
      phonePlaceholder: '09xxxxxxxxx',
      continuePayment: 'MMQR ဖြင့် ဆက်လုပ်မည်',
      close: 'ပိတ်',
      required: 'ဖြည့်ရန် လိုအပ်ပါသည်',
      invalidPhone: 'မြန်မာဖုန်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ (ဥပမာ 09xxxxxxxxx)',
      invalidTransactionRef: 'ငွေလွှဲ ref ကို ဂဏန်း ၁၅–၂၅ လုံးသာ ထည့်ပါ',
      holdLabel: 'ငွေလွှဲရန် ကျန်ချိန်',
      holdExpired: 'Hold သက်တမ်း ကုန်သွားပါပြီ',
      payTitle: 'MMQR ဖြင့် ငွေလွှဲပါ',
      payScan: 'အောက်က MMQR ကို scan ပြီး ကျသင့်ငွေ အတိအကျ လွှဲပါ။',
      accountName: 'အကောင့်အမည်',
      accountPhone: 'အကောင့်ဖုန်း',
      instructions: 'ညွှန်ကြားချက်',
      ownerNote: 'Owner မှတ်ချက်',
      noQr: 'MMQR ပုံ မထည့်ရသေးပါ — အောက်က အကောင့်အချက်အလက်ဖြင့် လွှဲပါ။',
      senderName: 'ငွေလွှဲသူ အမည်',
      senderPhone: 'ငွေလွှဲသူ ဖုန်း',
      txnRef: 'Transaction ID / Reference',
      txnRefPlaceholder: 'ငွေလွှဲ slip ပေါ်က ဂဏန်း ၁၅–၂၅ လုံး',
      slipLabel: 'ငွေလွှဲ slip ပုံ (မထည့်လည်းရ)',
      slipAttached: 'Slip ပုံ တင်ထားပြီး',
      slipProcessing: 'ပုံ ပြင်ဆင်နေသည်…',
      slipTooBig: 'ပုံ ကြီးလွန်းပါသည် (4MB အောက်)',
      submitPayment: 'ငွေလွှဲပြီးကြောင်း တင်မည်',
      submitting: 'ပို့နေသည်…',
      noRefundTitle: 'အရေးကြီး',
      noRefundPolicy:
        'ငွေလွှဲပြီးနောက် booking ကို cancel လုပ်ပါက ငွေပြန်အမ်းမည်မဟုတ်ပါ။',
      myBooking: 'ကျွန်ုပ်၏ ဘွတ်ကင်',
      statusAwaiting: 'ငွေလွှဲရန် စောင့်နေသည်',
      statusPending: 'Owner စစ်ဆေးနေသည်',
      statusConfirmed: 'အတည်ပြုပြီး',
      statusRejected: 'ပယ်ချထားသည်',
      statusCancelled: 'Cancel လုပ်ပြီး',
      statusExpired: 'သက်တမ်းကုန်',
      pendingTitle: 'Owner အတည်ပြုရန် စောင့်ပါ',
      pendingDesc:
        'Owner က ငွေလွှဲမှန်/မမှန် စစ်ဆေးပြီး အတည်ပြုပေးပါမည်။ အတည်ပြုပြီးရင် booking ticket ဒီနေရာမှာ ပေါ်လာမည်။',
      refreshStatus: 'အခြေအနေ ပြန်စစ်မည်',
      ticketTitle: 'ဘွတ်ကင် အတည်ပြုပြီး',
      bookingRef: 'Booking ID',
      paymentRef: 'ငွေလွှဲ Reference',
      ticketHint: 'ကွင်းသို့ ရောက်ရှိချိန် ဤ ticket ကို ပြပါ။',
      cancelBooking: 'ဘွတ်ကင် Cancel လုပ်မည်',
      cancelRequest: 'တောင်းဆိုမှု Cancel လုပ်မည်',
      cancelConfirm: 'ဒီ booking ကို Cancel လုပ်မှာ သေချာပါသလား?',
      cancelConfirmNoRefund:
        'ငွေလွှဲပြီးသားဖြစ်လို့ Cancel လုပ်ရင် ငွေပြန်အမ်းမည်မဟုတ်ပါ။ ဆက်လုပ်မလား?',
      cancelHoldConfirm: 'ဒီ booking တောင်းဆိုမှုကို ပယ်ဖျက်မလား?',
      rejectedTitle: 'ငွေလွှဲကို အတည်မပြုနိုင်ပါ',
      rejectedDesc: 'Owner ထံ ဆက်သွယ်ပြီး ငွေလွှဲမှုကို စစ်ဆေးပါ။',
      expiredTitle: 'Hold သက်တမ်း ကုန်သွားပါပြီ',
      expiredDesc: 'အချိန်ပြန်ရွေးပြီး ထပ်ဘွတ်ကင်လုပ်ပါ။',
      cancelledTitle: 'Cancel လုပ်ပြီးပါပြီ',
      cancelledPaidDesc:
        'Cancel လုပ်ထားသောကြောင့် ငွေလွှဲထားသည့် ပမာဏကို ပြန်အမ်းမည်မဟုတ်ပါ။',
      cancelledOwnerDesc:
        'Owner က ဘွတ်ကင်ကို Cancel လုပ်ထားပြီး ငွေလွှဲထားသည့် ပမာဏကို ပြန်အမ်းမည်မဟုတ်ပါ။',
      cancelledUnpaidDesc: 'ငွေမလွှဲရသေးသော hold ကို ပယ်ဖျက်ပြီးပါပြီ။',
      bookAnother: 'အချိန်အသစ် ရွေးမည်',
      networkError: 'ချိတ်ဆက်မှု မအောင်မြင်ပါ။ ထပ်စမ်းပါ။',
      slotTakenError: 'ဒီအချိန်ကို ယူသွားပါပြီ။ အခြားအချိန် ရွေးပါ။',
      holdExpiredError: 'Hold သက်တမ်း ကုန်သွားပါပြီ။ အချိန်ပြန်ရွေးပါ။',
      dateNotBookable: 'ဒီရက်ကို အွန်လိုင်းဘွတ်ကင် မလုပ်နိုင်ပါ။',
      slotPast: 'ဒီအချိန် ကျော်သွားပါပြီ။',
      disabledError: 'ဒီကွင်းမှာ အွန်လိုင်းဘွတ်ကင် ပိတ်ထားပါသည်။',
      alreadySubmitted: 'ငွေလွှဲအချက်အလက် တင်ပြီးသား ဖြစ်ပါသည်။',
      imageUploadFailed: 'ပုံ တင်မရပါ။ ခဏစောင့်ပြီး ထပ်စမ်းပါ။',
      genericError: 'မအောင်မြင်ပါ။ ထပ်စမ်းပါ။',
      statusLabel: 'အခြေအနေ',
    },
    en: {
      title: 'Field schedule',
      subtitle: 'Check a free time, then call to book',
      subtitleOnline: 'Pick a free slot and prepay with MMQR',
      chooseDate: 'Choose a date',
      schedule: 'Schedule',
      available: 'Free',
      busy: 'Booked',
      pendingSlot: 'Booking pending',
      now: 'Now',
      nowFree: 'Now · Free',
      nowBusy: 'Now · Booked',
      clockLabel: 'Current time',
      past: 'Past',
      callLabel: 'Call the owner to book',
      callNow: 'Call now',
      today: 'Today',
      tomorrow: 'Tomorrow',
      loading: 'Loading…',
      error: 'Could not load the schedule.',
      retry: 'Try again',
      noPhone: 'Phone number not set yet',
      noSlots: 'No slots for this date',
      weekdays: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
      bookSlot: 'Book',
      onlineBooking: 'Online booking',
      bookingTitle: 'Book this slot',
      selectedSlot: 'Selected slot',
      price: 'Price',
      teamName: 'Team or your name',
      teamPlaceholder: 'e.g. Yangon FC',
      phone: 'Phone number',
      phonePlaceholder: '09xxxxxxxxx',
      continuePayment: 'Continue to MMQR payment',
      close: 'Close',
      required: 'Required',
      invalidPhone: 'Enter a valid Myanmar phone number (e.g. 09xxxxxxxxx)',
      invalidTransactionRef: 'Enter a 15-25 digit transaction reference (numbers only)',
      holdLabel: 'Time left to pay',
      holdExpired: 'Hold expired',
      payTitle: 'Pay with MMQR',
      payScan: 'Scan the MMQR below and transfer the exact amount.',
      accountName: 'Account name',
      accountPhone: 'Account phone',
      instructions: 'Instructions',
      ownerNote: "Owner's note",
      noQr: 'The owner has not added a QR image yet — use the account details below.',
      senderName: 'Sender name',
      senderPhone: 'Sender phone',
      txnRef: 'Transaction ID / Reference',
      txnRefPlaceholder: '15-25 digit transaction reference',
      slipLabel: 'Payment slip image (optional)',
      slipAttached: 'Slip attached',
      slipProcessing: 'Processing image…',
      slipTooBig: 'Image is too large (max 4 MB)',
      submitPayment: 'Submit payment details',
      submitting: 'Submitting…',
      noRefundTitle: 'Important',
      noRefundPolicy:
        'Once you have paid, cancelling the booking will not refund your payment.',
      myBooking: 'My booking',
      statusAwaiting: 'Awaiting payment',
      statusPending: 'Waiting for owner approval',
      statusConfirmed: 'Confirmed',
      statusRejected: 'Rejected',
      statusCancelled: 'Cancelled',
      statusExpired: 'Expired',
      pendingTitle: 'Waiting for owner approval',
      pendingDesc:
        'The owner will verify your transfer and confirm. Your booking ticket will appear here once approved.',
      refreshStatus: 'Refresh status',
      ticketTitle: 'Booking confirmed',
      bookingRef: 'Booking ID',
      paymentRef: 'Payment reference',
      ticketHint: 'Show this ticket when you arrive at the field.',
      cancelBooking: 'Cancel booking',
      cancelRequest: 'Cancel request',
      cancelConfirm: 'Cancel this booking?',
      cancelConfirmNoRefund:
        'You have already paid. Cancelling will not refund your payment. Continue?',
      cancelHoldConfirm: 'Cancel this booking request?',
      rejectedTitle: 'Payment could not be confirmed',
      rejectedDesc: 'Contact the owner to check your transfer.',
      expiredTitle: 'This hold has expired',
      expiredDesc: 'Pick a slot again to rebook.',
      cancelledTitle: 'Booking cancelled',
      cancelledPaidDesc:
        'Because the booking was cancelled, the paid amount is non-refundable.',
      cancelledOwnerDesc:
        'The owner cancelled this booking; the paid amount is non-refundable.',
      cancelledUnpaidDesc: 'The unpaid hold was released.',
      bookAnother: 'Book another slot',
      networkError: 'Network error. Please try again.',
      slotTakenError: 'This slot was just taken. Please choose another time.',
      holdExpiredError: 'The hold expired. Please choose a slot again.',
      dateNotBookable: 'This date cannot be booked online.',
      slotPast: 'This time slot has already passed.',
      disabledError: 'Online booking is disabled for this field.',
      alreadySubmitted: 'Payment details were already submitted.',
      imageUploadFailed: 'Could not upload the image. Please try again.',
      genericError: 'Something went wrong. Please try again.',
      statusLabel: 'Status',
    },
  };

  var lang = 'my';
  try {
    if (window.localStorage.getItem(STORAGE_KEY) === 'en') lang = 'en';
  } catch (_) {
    // Storage can be unavailable in private mode; keep the default language.
  }

  var lastData = null;
  var selectedDate = null;
  var timer = null;
  var currentClock = null;

  var nodes = {
    lang: document.getElementById('lang'),
    dates: document.getElementById('dates'),
    slots: document.getElementById('slots'),
    nowTime: document.getElementById('now-time'),
    phone: document.getElementById('phone'),
    call: document.getElementById('call'),
    onlineNote: document.getElementById('online-note'),
    myBooking: document.getElementById('my-booking'),
    backdrop: document.getElementById('booking-backdrop'),
    modalTitle: document.getElementById('booking-title'),
    modalBody: document.getElementById('booking-body'),
    modalClose: document.getElementById('booking-close'),
  };

  var booking = {
    open: false,
    loading: false,
    error: '',
    slot: null,
    payment: null,
    request: null,
    slipDataUrl: null,
    slipError: '',
    slipBusy: false,
    cancelBusy: false,
    pollBusy: false,
    renderedKey: '',
    draft: {
      teamName: '',
      phone: '',
      senderName: '',
      senderPhone: '',
      transactionRef: '',
    },
  };

  function t(key) {
    return COPY[lang][key];
  }

  function el(tag, className, text) {
    var element = document.createElement(tag);
    if (className) element.className = className;
    if (text !== undefined && text !== null) element.textContent = text;
    return element;
  }

  // Myanmar wall clock (UTC+6:30), independent of the visitor's timezone.
  function myanmarWallClock() {
    var shifted = new Date(Date.now() + (6 * 60 + 30) * 60000);
    var date = shifted.toISOString().slice(0, 10);
    var time =
      String(shifted.getUTCHours()).padStart(2, '0') +
      ':' +
      String(shifted.getUTCMinutes()).padStart(2, '0');
    return { date: date, time: time };
  }

  // API times stay on the 24-hour clock; the page shows 12-hour AM/PM.
  function formatTime(value) {
    var match = /^(\d{1,2}):(\d{2})$/.exec(String(value || ''));
    if (!match) return String(value || '');
    var hour = Number(match[1]);
    if (hour > 23) return String(value);
    var suffix = hour < 12 ? 'AM' : 'PM';
    var hour12 = hour % 12 === 0 ? 12 : hour % 12;
    return hour12 + ':' + match[2] + ' ' + suffix;
  }

  function formatMmk(value) {
    var amount = Number(value || 0);
    var text = amount.toLocaleString('en-US');
    return lang === 'my' ? text + ' ကျပ်' : text + ' MMK';
  }

  function onlineEnabled() {
    return Boolean(
      lastData &&
        lastData.onlineBooking &&
        lastData.onlineBooking.enabled
    );
  }

  function updateSubtitle() {
    var subtitle = document.querySelector('[data-i18n="subtitle"]');
    if (!subtitle) return;
    var key = onlineEnabled() ? 'subtitleOnline' : 'subtitle';
    subtitle.setAttribute('data-i18n', key);
    subtitle.textContent = t(key);
  }

  function applyStaticText() {
    document.documentElement.lang = lang;
    updateSubtitle();
    var elements = document.querySelectorAll('[data-i18n]');
    for (var i = 0; i < elements.length; i += 1) {
      var key = elements[i].getAttribute('data-i18n');
      if (COPY[lang][key]) elements[i].textContent = COPY[lang][key];
    }
    document.title =
      (lastData && lastData.fieldName ? lastData.fieldName + ' — ' : '') +
      t('title');
    nodes.lang.textContent = lang === 'my' ? 'EN' : 'မြန်မာ';
    if (nodes.modalClose) nodes.modalClose.setAttribute('aria-label', t('close'));
    if (booking.open) renderBookingModal();
    renderBookingBanner();
    renderOnlineNote();
  }

  function weekdayName(date) {
    var parts = date.split('-').map(Number);
    var index = new Date(Date.UTC(parts[0], parts[1] - 1, parts[2])).getUTCDay();
    return t('weekdays')[index];
  }

  function dayLabel(date, index) {
    if (index === 0) return t('today');
    if (index === 1) return t('tomorrow');
    var parts = date.split('-');
    return parts[2] + '/' + parts[1] + ' · ' + weekdayName(date);
  }

  function clear(node) {
    while (node.firstChild) node.removeChild(node.firstChild);
  }

  function renderDates() {
    clear(nodes.dates);
    var days = lastData && lastData.days ? lastData.days : [];
    days.forEach(function (date, index) {
      var button = document.createElement('button');
      button.type = 'button';
      button.className = 'date-chip' + (date === selectedDate ? ' active' : '');
      button.setAttribute('role', 'tab');
      button.setAttribute(
        'aria-selected',
        date === selectedDate ? 'true' : 'false'
      );

      var main = document.createElement('span');
      main.className = 'date-main';
      main.textContent = dayLabel(date, index);

      var sub = document.createElement('span');
      sub.className = 'date-sub';
      sub.textContent = date;

      button.appendChild(main);
      button.appendChild(sub);
      button.addEventListener('click', function () {
        if (selectedDate === date) return;
        load(date);
      });
      nodes.dates.appendChild(button);
    });
  }

  function stateMessage(text, showRetry) {
    clear(nodes.slots);
    var wrapper = document.createElement('div');
    wrapper.className = 'state';

    var message = document.createElement('p');
    message.textContent = text;
    wrapper.appendChild(message);

    if (showRetry) {
      var button = document.createElement('button');
      button.type = 'button';
      button.className = 'retry';
      button.textContent = t('retry');
      button.addEventListener('click', function () {
        load(selectedDate);
      });
      wrapper.appendChild(button);
    }
    nodes.slots.appendChild(wrapper);
  }

  function renderOnlineNote() {
    if (!nodes.onlineNote) return;
    if (!onlineEnabled()) {
      nodes.onlineNote.hidden = true;
      nodes.onlineNote.textContent = '';
      return;
    }
    nodes.onlineNote.hidden = false;
    nodes.onlineNote.textContent =
      t('onlineBooking') + ' · ' + formatMmk(lastData.onlineBooking.price);
  }

  function renderSlots(data) {
    clear(nodes.slots);
    if (!data.slots || data.slots.length === 0) {
      stateMessage(t('noSlots'), false);
      return;
    }

    var canBookOnline = onlineEnabled();
    data.slots.forEach(function (slot) {
      var clock = currentClock || myanmarWallClock();
      var isCurrent =
        data.date === clock.date &&
        clock.time >= slot.startTime &&
        clock.time < slot.endTime;
      var bookable = canBookOnline && slot.available && !isCurrent;

      var row;
      if (bookable) {
        row = document.createElement('button');
        row.type = 'button';
      } else {
        row = document.createElement('div');
      }
      row.className =
        'slot ' +
        (slot.past
          ? 'is-past'
          : slot.available
            ? 'is-free'
            : slot.pending
              ? 'is-pending'
              : 'is-busy') +
        (isCurrent ? ' is-now' : '') +
        (bookable ? ' is-bookable' : '');

      var time = document.createElement('span');
      time.className = 'slot-time';
      time.textContent =
        formatTime(slot.startTime) + ' – ' + formatTime(slot.endTime);

      var badge = document.createElement('span');
      badge.className = 'badge';
      badge.textContent = isCurrent
        ? slot.available
          ? t('nowFree')
          : t('nowBusy')
        : slot.past
          ? t('past')
          : slot.available
            ? canBookOnline
              ? t('bookSlot')
              : t('available')
            : slot.pending
              ? t('pendingSlot')
              : t('busy');

      row.appendChild(time);
      row.appendChild(badge);

      if (bookable) {
        row.addEventListener('click', function () {
          startBookingForSlot(data, slot);
        });
      }
      nodes.slots.appendChild(row);
    });
  }

  function renderPhone() {
    var phone =
      lastData && lastData.ownerPhone ? String(lastData.ownerPhone) : '';
    if (!phone) {
      nodes.phone.textContent = t('noPhone');
      nodes.phone.removeAttribute('href');
      nodes.call.classList.add('is-disabled');
      nodes.call.setAttribute('aria-disabled', 'true');
      nodes.call.removeAttribute('href');
      return;
    }

    nodes.phone.textContent = phone;
    var dial = 'tel:' + phone.replace(/[^\d+]/g, '');
    nodes.phone.href = dial;
    nodes.call.href = dial;
    nodes.call.classList.remove('is-disabled');
    nodes.call.removeAttribute('aria-disabled');
  }

  function scheduleRefresh() {
    if (timer) window.clearTimeout(timer);
    timer = window.setTimeout(function () {
      load(selectedDate, true);
    }, REFRESH_MS);
  }

  function refreshClock() {
    currentClock = myanmarWallClock();
    if (nodes.nowTime) {
      nodes.nowTime.textContent = formatTime(currentClock.time);
    }
    if (lastData) renderSlots(lastData);
    updateCountdown();
  }

  async function load(date, silent) {
    if (!API) {
      stateMessage(t('error'), false);
      return;
    }
    if (!silent) stateMessage(t('loading'), false);
    try {
      var url = API + (date ? '?date=' + encodeURIComponent(date) : '');
      var response = await fetch(url, {
        headers: { Accept: 'application/json' },
      });
      if (!response.ok) throw new Error('HTTP ' + response.status);
      var data = await response.json();
      lastData = data;
      selectedDate = data.date;
      currentClock = myanmarWallClock();
      if (nodes.nowTime) {
        nodes.nowTime.textContent = formatTime(currentClock.time);
      }
      applyStaticText();
      renderDates();
      renderSlots(data);
      renderPhone();
      renderOnlineNote();
      document.title =
        (data.fieldName ? data.fieldName + ' — ' : '') + t('title');
    } catch (_) {
      stateMessage(t('error'), true);
    }
    scheduleRefresh();
  }

  // ---------- Online booking ----------

  function statusLabel(status) {
    return (
      {
        awaiting_payment: t('statusAwaiting'),
        pending_review: t('statusPending'),
        confirmed: t('statusConfirmed'),
        rejected: t('statusRejected'),
        cancelled: t('statusCancelled'),
        expired: t('statusExpired'),
      }[status] || status
    );
  }

  function errorMessage(code) {
    return (
      {
        SLOT_TAKEN: t('slotTakenError'),
        HOLD_EXPIRED: t('holdExpiredError'),
        DATE_NOT_BOOKABLE: t('dateNotBookable'),
        SLOT_PAST: t('slotPast'),
        ONLINE_BOOKING_DISABLED: t('disabledError'),
        PAYMENT_ALREADY_SUBMITTED: t('alreadySubmitted'),
        IMAGE_UPLOAD_FAILED: t('imageUploadFailed'),
        RATE_LIMITED: t('networkError'),
      }[code] || t('genericError')
    );
  }

  async function apiRequest(url, options) {
    try {
      var response = await fetch(url, options);
      var data = null;
      try {
        data = await response.json();
      } catch (_) {
        data = null;
      }
      return { ok: response.ok, status: response.status, data: data };
    } catch (_) {
      return { ok: false, status: 0, data: null, network: true };
    }
  }

  function readStoredBookingId() {
    if (!BOOKING_STORAGE_KEY) return null;
    try {
      return window.localStorage.getItem(BOOKING_STORAGE_KEY);
    } catch (_) {
      return null;
    }
  }

  function storeBookingId(id) {
    if (!BOOKING_STORAGE_KEY) return;
    try {
      if (id) window.localStorage.setItem(BOOKING_STORAGE_KEY, id);
      else window.localStorage.removeItem(BOOKING_STORAGE_KEY);
    } catch (_) {
      // Ignore storage failures.
    }
  }

  function isActiveRequest(request) {
    return Boolean(request && ACTIVE_STATUSES.indexOf(request.status) !== -1);
  }

  function startBookingForSlot(data, slot) {
    booking.slot = {
      date: data.date,
      startTime: slot.startTime,
      endTime: slot.endTime,
    };
    booking.payment = null;
    booking.request = null;
    booking.error = '';
    booking.slipDataUrl = null;
    booking.slipError = '';
    booking.renderedKey = '';
    booking.draft = {
      teamName: '',
      phone: '',
      senderName: '',
      senderPhone: '',
      transactionRef: '',
    };
    openBookingModal();
  }

  function openBookingModal() {
    booking.open = true;
    nodes.backdrop.hidden = false;
    document.body.classList.add('booking-open');
    if (nodes.myBooking) nodes.myBooking.hidden = true;
    renderBookingModal();
  }

  function closeBookingModal() {
    booking.open = false;
    nodes.backdrop.hidden = true;
    document.body.classList.remove('booking-open');
    if (!isActiveRequest(booking.request)) {
      booking.request = null;
      booking.slot = null;
    }
    booking.error = '';
    booking.slipError = '';
    booking.renderedKey = '';
    renderBookingBanner();
  }

  function resetBookingForNewSlot() {
    booking.request = null;
    booking.slot = null;
    booking.error = '';
    booking.slipDataUrl = null;
    booking.slipError = '';
    booking.draft = {
      teamName: '',
      phone: '',
      senderName: '',
      senderPhone: '',
      transactionRef: '',
    };
    closeBookingModal();
    load(selectedDate, true);
  }

  function renderBookingBanner() {
    if (!nodes.myBooking) return;
    if (booking.open || !isActiveRequest(booking.request)) {
      nodes.myBooking.hidden = true;
      return;
    }
    nodes.myBooking.hidden = false;
    nodes.myBooking.textContent =
      t('myBooking') + ' · ' + statusLabel(booking.request.status);
  }

  function summaryRows(items) {
    var box = el('div', 'summary-box');
    items.forEach(function (item) {
      if (item.value === undefined || item.value === null || item.value === '') {
        return;
      }
      var row = el('div', 'summary-row');
      row.appendChild(el('span', 'summary-label', item.label));
      row.appendChild(el('span', 'summary-value', item.value));
      box.appendChild(row);
    });
    return box;
  }

  function slotSummary(request, slot) {
    var source = request || slot;
    var price =
      request && request.price !== undefined
        ? request.price
        : lastData && lastData.onlineBooking
          ? lastData.onlineBooking.price
          : 0;
    var date = source.date;
    return summaryRows([
      {
        label: t('selectedSlot'),
        value:
          dayLabel(date, date === myanmarWallClock().date ? 0 : -1) +
          ' · ' +
          formatTime(source.startTime) +
          ' – ' +
          formatTime(source.endTime),
      },
      { label: t('price'), value: formatMmk(price) },
    ]);
  }

  function warningBox(text) {
    var box = el('div', 'warning-box');
    box.appendChild(el('strong', '', t('noRefundTitle')));
    box.appendChild(el('p', '', text || t('noRefundPolicy')));
    return box;
  }

  function errorBox(text) {
    if (!text) return null;
    return el('div', 'booking-error', text);
  }

  function formField(labelText, input, hint) {
    var label = el('label', 'field');
    label.appendChild(el('span', 'field-label', labelText));
    label.appendChild(input);
    if (hint) label.appendChild(el('span', 'field-hint', hint));
    return label;
  }

  function textInput(type, placeholder, maxLength, value) {
    var input = document.createElement('input');
    input.type = type;
    input.placeholder = placeholder || '';
    input.maxLength = maxLength || 100;
    input.autocomplete = type === 'tel' ? 'tel' : 'off';
    if (type === 'tel') input.inputMode = 'tel';
    if (value) input.value = value;
    return input;
  }

  function bookingPrimaryButton(text, onClick) {
    var button = el('button', 'booking-btn primary', text);
    button.type = 'button';
    button.disabled = booking.loading;
    button.addEventListener('click', onClick);
    return button;
  }

  function bookingSecondaryButton(text, onClick) {
    var button = el('button', 'booking-btn', text);
    button.type = 'button';
    button.addEventListener('click', onClick);
    return button;
  }

  function bookingDangerButton(text, onClick) {
    var button = el('button', 'booking-btn danger', text);
    button.type = 'button';
    button.disabled = booking.cancelBusy;
    button.addEventListener('click', onClick);
    return button;
  }

  function renderFormStep() {
    var slot = booking.slot;
    if (!slot) return [];
    var parts = [];
    parts.push(slotSummary(null, slot));
    parts.push(warningBox(t('noRefundPolicy')));

    var nameInput = textInput(
      'text',
      t('teamPlaceholder'),
      100,
      booking.draft.teamName
    );
    var phoneInput = textInput(
      'tel',
      t('phonePlaceholder'),
      30,
      booking.draft.phone
    );
    nameInput.addEventListener('input', function () {
      booking.draft.teamName = nameInput.value;
    });
    phoneInput.addEventListener('input', function () {
      booking.draft.phone = phoneInput.value;
    });
    parts.push(formField(t('teamName'), nameInput));
    parts.push(formField(t('phone'), phoneInput));
    var error = errorBox(booking.error);
    if (error) parts.push(error);

    var submit = bookingPrimaryButton(
      booking.loading ? t('submitting') : t('continuePayment'),
      function () {
        var teamName = booking.draft.teamName.trim();
        var phone = booking.draft.phone.trim();
        if (!teamName) {
          booking.error = t('required');
          renderBookingModal();
          return;
        }
        if (!isValidMyanmarPhone(phone)) {
          booking.error = t('invalidPhone');
          renderBookingModal();
          return;
        }
        createHold(teamName, phone);
      }
    );
    submit.disabled = booking.loading;
    parts.push(submit);
    parts.push(
      bookingSecondaryButton(t('close'), function () {
        closeBookingModal();
      })
    );
    return parts;
  }

  async function createHold(teamName, phone) {
    if (!API || !booking.slot) return;
    booking.loading = true;
    booking.error = '';
    renderBookingModal();
    var result = await apiRequest(
      API + '/online-bookings',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
        body: JSON.stringify({
          teamName: teamName,
          phone: phone,
          date: booking.slot.date,
          startTime: booking.slot.startTime,
        }),
      }
    );
    booking.loading = false;
    if (!result.ok || !result.data || !result.data.onlineBooking) {
      var code = result.data && result.data.error ? result.data.error.code : '';
      booking.error = result.network ? t('networkError') : errorMessage(code);
      renderBookingModal();
      if (code === 'SLOT_TAKEN' || code === 'SLOT_PAST' || code === 'DATE_NOT_BOOKABLE') {
        load(selectedDate, true);
      }
      return;
    }
    booking.request = result.data.onlineBooking;
    booking.payment = result.data.payment || null;
    booking.slipDataUrl = null;
    booking.slipError = '';
    booking.renderedKey = '';
    storeBookingId(booking.request.id);
    renderBookingModal();
    updateCountdown();
    load(selectedDate, true);
  }

  function renderPaymentStep() {
    var request = booking.request;
    var payment = booking.payment || {};
    var parts = [];
    parts.push(
      summaryRows([
        {
          label: t('selectedSlot'),
          value:
            dayLabel(
              request.date,
              request.date === myanmarWallClock().date ? 0 : -1
            ) +
            ' · ' +
            formatTime(request.startTime) +
            ' – ' +
            formatTime(request.endTime),
        },
        { label: t('price'), value: formatMmk(request.price) },
        { label: t('statusLabel'), value: statusLabel(request.status) },
      ])
    );

    var holdBox = el('div', 'hold-box');
    holdBox.appendChild(el('span', '', t('holdLabel')));
    var countdown = el('strong', 'hold-countdown', '--:--');
    countdown.id = 'hold-countdown';
    holdBox.appendChild(countdown);
    parts.push(holdBox);

    var payBox = el('div', 'pay-box');
    payBox.appendChild(el('h3', '', t('payTitle')));
    payBox.appendChild(el('p', 'pay-scan', t('payScan')));
    if (payment.qrImage) {
      var img = document.createElement('img');
      img.className = 'qr-image';
      img.src = payment.qrImage;
      img.alt = 'MMQR';
      payBox.appendChild(img);
    } else {
      payBox.appendChild(el('p', 'qr-missing', t('noQr')));
    }
    var rows = [];
    if (payment.accountName) {
      rows.push({ label: t('accountName'), value: payment.accountName });
    }
    if (payment.accountPhone) {
      rows.push({ label: t('accountPhone'), value: payment.accountPhone });
    }
    if (payment.instructions) {
      rows.push({ label: t('instructions'), value: payment.instructions });
    }
    if (rows.length) payBox.appendChild(summaryRows(rows));
    parts.push(payBox);

    parts.push(warningBox(t('noRefundPolicy')));

    var senderNameInput = textInput(
      'text',
      '',
      100,
      booking.draft.senderName
    );
    var senderPhoneInput = textInput(
      'tel',
      t('phonePlaceholder'),
      30,
      booking.draft.senderPhone
    );
    var txnRefInput = textInput(
      'text',
      t('txnRefPlaceholder'),
      120,
      booking.draft.transactionRef
    );
    senderNameInput.addEventListener('input', function () {
      booking.draft.senderName = senderNameInput.value;
    });
    senderPhoneInput.addEventListener('input', function () {
      booking.draft.senderPhone = senderPhoneInput.value;
    });
    txnRefInput.addEventListener('input', function () {
      booking.draft.transactionRef = txnRefInput.value;
    });
    parts.push(formField(t('senderName'), senderNameInput));
    parts.push(formField(t('senderPhone'), senderPhoneInput));
    parts.push(formField(t('txnRef'), txnRefInput));

    var slipField = el('label', 'field');
    slipField.appendChild(el('span', 'field-label', t('slipLabel')));
    var fileInput = document.createElement('input');
    fileInput.type = 'file';
    fileInput.accept = 'image/*';
    fileInput.className = 'slip-input';
    fileInput.addEventListener('change', function () {
      var file = fileInput.files && fileInput.files[0];
      if (!file) return;
      booking.slipError = '';
      booking.slipBusy = true;
      booking.renderedKey = '';
      renderBookingModal();
      compressImageFile(file)
        .then(function (dataUrl) {
          booking.slipDataUrl = dataUrl;
          booking.slipBusy = false;
          booking.renderedKey = '';
          renderBookingModal();
        })
        .catch(function () {
          booking.slipBusy = false;
          booking.slipError = t('slipTooBig');
          booking.renderedKey = '';
          renderBookingModal();
        });
    });
    slipField.appendChild(fileInput);
    if (booking.slipBusy) {
      slipField.appendChild(el('span', 'field-hint', t('slipProcessing')));
    } else if (booking.slipDataUrl) {
      slipField.appendChild(el('span', 'field-hint ok', t('slipAttached')));
    } else if (booking.slipError) {
      slipField.appendChild(el('span', 'field-hint error', booking.slipError));
    }
    parts.push(slipField);

    var error = errorBox(booking.error);
    if (error) parts.push(error);

    var expired = isHoldExpired(request);
    var submit = bookingPrimaryButton(
      expired
        ? t('holdExpired')
        : booking.loading
          ? t('submitting')
          : t('submitPayment'),
      function () {
        var senderName = booking.draft.senderName.trim();
        var senderPhone = booking.draft.senderPhone.trim();
        var transactionRef = booking.draft.transactionRef.trim();
        if (!senderName || !transactionRef) {
          booking.error = t('required');
          renderBookingModal();
          return;
        }
        if (!isValidMyanmarPhone(senderPhone)) {
          booking.error = t('invalidPhone');
          renderBookingModal();
          return;
        }
        if (!isValidTransactionRef(transactionRef)) {
          booking.error = t('invalidTransactionRef');
          renderBookingModal();
          return;
        }
        submitPayment(senderName, senderPhone, transactionRef);
      }
    );
    submit.disabled = booking.loading || expired || booking.slipBusy;
    parts.push(submit);
    parts.push(
      bookingDangerButton(t('cancelRequest'), function () {
        cancelCurrentBooking(false);
      })
    );
    return parts;
  }

  async function submitPayment(senderName, senderPhone, transactionRef) {
    var request = booking.request;
    if (!request) return;
    booking.loading = true;
    booking.error = '';
    renderBookingModal();
    var payload = {
      senderName: senderName,
      senderPhone: senderPhone,
      transactionRef: transactionRef,
    };
    if (booking.slipDataUrl) payload.slipImage = booking.slipDataUrl;
    var result = await apiRequest(
      BOOKING_API + '/' + encodeURIComponent(request.id) + '/payment',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
        body: JSON.stringify(payload),
      }
    );
    booking.loading = false;
    if (!result.ok || !result.data || !result.data.onlineBooking) {
      var code = result.data && result.data.error ? result.data.error.code : '';
      booking.error = result.network ? t('networkError') : errorMessage(code);
      renderBookingModal();
      if (code === 'HOLD_EXPIRED') await refreshActiveRequest(false);
      return;
    }
    booking.request = result.data.onlineBooking;
    booking.draft.senderName = '';
    booking.draft.senderPhone = '';
    booking.draft.transactionRef = '';
    booking.slipDataUrl = null;
    booking.renderedKey = '';
    renderBookingModal();
    load(selectedDate, true);
  }

  function renderPendingStep() {
    var request = booking.request;
    var parts = [];
    parts.push(
      summaryRows([
        {
          label: t('selectedSlot'),
          value:
            dayLabel(
              request.date,
              request.date === myanmarWallClock().date ? 0 : -1
            ) +
            ' · ' +
            formatTime(request.startTime) +
            ' – ' +
            formatTime(request.endTime),
        },
        { label: t('price'), value: formatMmk(request.price) },
        {
          label: t('paymentRef'),
          value: request.transactionRef || '',
        },
      ])
    );
    parts.push(el('div', 'status-banner pending', statusLabel(request.status)));
    parts.push(el('h3', 'step-title', t('pendingTitle')));
    parts.push(el('p', 'step-desc', t('pendingDesc')));
    parts.push(warningBox(t('noRefundPolicy')));
    var error = errorBox(booking.error);
    if (error) parts.push(error);
    parts.push(
      bookingSecondaryButton(t('refreshStatus'), function () {
        refreshActiveRequest(false);
      })
    );
    parts.push(
      bookingDangerButton(t('cancelRequest'), function () {
        cancelCurrentBooking(true);
      })
    );
    parts.push(
      bookingSecondaryButton(t('close'), function () {
        closeBookingModal();
      })
    );
    return parts;
  }

  function renderConfirmedStep() {
    var request = booking.request;
    var parts = [];
    var success = el('div', 'success-banner');
    success.appendChild(el('span', 'success-icon', '✓'));
    success.appendChild(el('strong', '', t('ticketTitle')));
    parts.push(success);
    parts.push(el('p', 'step-desc', t('ticketHint')));
    parts.push(
      summaryRows([
        { label: t('teamName'), value: request.teamName },
        {
          label: t('selectedSlot'),
          value:
            dayLabel(
              request.date,
              request.date === myanmarWallClock().date ? 0 : -1
            ) +
            ' · ' +
            formatTime(request.startTime) +
            ' – ' +
            formatTime(request.endTime),
        },
        { label: t('price'), value: formatMmk(request.price) },
        { label: t('paymentRef'), value: request.transactionRef || '' },
        { label: t('bookingRef'), value: request.bookingId || '' },
      ])
    );
    parts.push(warningBox(t('noRefundPolicy')));
    var error = errorBox(booking.error);
    if (error) parts.push(error);
    parts.push(
      bookingDangerButton(t('cancelBooking'), function () {
        cancelCurrentBooking(true);
      })
    );
    parts.push(
      bookingSecondaryButton(t('close'), function () {
        closeBookingModal();
      })
    );
    return parts;
  }

  function renderTerminalStep() {
    var request = booking.request;
    var parts = [];
    var titleKey =
      request.status === 'rejected'
        ? 'rejectedTitle'
        : request.status === 'expired'
          ? 'expiredTitle'
          : 'cancelledTitle';
    var descKey =
      request.status === 'rejected'
        ? 'rejectedDesc'
        : request.status === 'expired'
          ? 'expiredDesc'
          : request.noRefund
            ? request.cancelledBy === 'owner'
              ? 'cancelledOwnerDesc'
              : 'cancelledPaidDesc'
            : 'cancelledUnpaidDesc';
    parts.push(el('div', 'status-banner ' + request.status, statusLabel(request.status)));
    parts.push(el('h3', 'step-title', t(titleKey)));
    if (request.noRefund) {
      parts.push(warningBox(t(descKey)));
    } else {
      parts.push(el('p', 'step-desc', t(descKey)));
    }
    if (request.reviewNote) {
      var note = el('div', 'note-box');
      note.appendChild(el('strong', '', t('ownerNote')));
      note.appendChild(el('p', '', request.reviewNote));
      parts.push(note);
    }
    parts.push(
      summaryRows([
        {
          label: t('selectedSlot'),
          value:
            dayLabel(
              request.date,
              request.date === myanmarWallClock().date ? 0 : -1
            ) +
            ' · ' +
            formatTime(request.startTime) +
            ' – ' +
            formatTime(request.endTime),
        },
        { label: t('price'), value: formatMmk(request.price) },
        { label: t('paymentRef'), value: request.transactionRef || '' },
      ])
    );
    parts.push(
      bookingPrimaryButton(t('bookAnother'), function () {
        resetBookingForNewSlot();
      })
    );
    parts.push(
      bookingSecondaryButton(t('close'), function () {
        closeBookingModal();
      })
    );
    return parts;
  }

  function renderBookingModal() {
    if (!booking.open) return;
    var request = booking.request;
    var step = !request
      ? 'form'
      : request.status === 'awaiting_payment'
        ? 'payment'
        : request.status === 'pending_review'
          ? 'pending'
          : request.status === 'confirmed'
            ? 'confirmed'
            : 'terminal';
    var key =
      step +
      '|' +
      (request ? request.id + '|' + request.status + '|' + request.updatedAt : '') +
      '|' +
      booking.loading +
      '|' +
      booking.error +
      '|' +
      booking.slipDataUrl +
      '|' +
      booking.slipBusy +
      '|' +
      booking.slipError +
      '|' +
      lang;
    if (key === booking.renderedKey) return;
    booking.renderedKey = key;

    var titleKey =
      step === 'form'
        ? 'bookingTitle'
        : step === 'payment'
          ? 'payTitle'
          : step === 'pending'
            ? 'pendingTitle'
            : step === 'confirmed'
              ? 'ticketTitle'
              : 'statusLabel';
    nodes.modalTitle.textContent =
      step === 'terminal' && request ? statusLabel(request.status) : t(titleKey);
    clear(nodes.modalBody);
    var parts =
      step === 'form'
        ? renderFormStep()
        : step === 'payment'
          ? renderPaymentStep()
          : step === 'pending'
            ? renderPendingStep()
            : step === 'confirmed'
              ? renderConfirmedStep()
              : renderTerminalStep();
    parts.forEach(function (part) {
      if (part) nodes.modalBody.appendChild(part);
    });
    updateCountdown();
    var scrollBody = nodes.modalBody;
    if (scrollBody && nodes.backdrop) nodes.backdrop.scrollTop = 0;
  }

  function isHoldExpired(request) {
    if (!request || request.status !== 'awaiting_payment') return false;
    var expires = Date.parse(request.holdExpiresAt || '');
    return !Number.isNaN(expires) && expires <= Date.now();
  }

  function updateCountdown() {
    if (!booking.open) return;
    var node = document.getElementById('hold-countdown');
    if (!node || !booking.request) return;
    var request = booking.request;
    if (request.status !== 'awaiting_payment') return;
    var expires = Date.parse(request.holdExpiresAt || '');
    if (Number.isNaN(expires)) return;
    var remaining = Math.max(0, Math.floor((expires - Date.now()) / 1000));
    if (remaining <= 0) {
      node.textContent = t('holdExpired');
      if (!booking.pollBusy && request.status === 'awaiting_payment') {
        refreshActiveRequest(false);
      }
      return;
    }
    var minutes = Math.floor(remaining / 60);
    var seconds = remaining % 60;
    node.textContent =
      String(minutes).padStart(2, '0') + ':' + String(seconds).padStart(2, '0');
  }

  async function refreshActiveRequest(showError) {
    var request = booking.request;
    if (!request || !isActiveRequest(request) || booking.pollBusy) return;
    booking.pollBusy = true;
    var result = await apiRequest(
      BOOKING_API + '/' + encodeURIComponent(request.id),
      { headers: { Accept: 'application/json' } }
    );
    booking.pollBusy = false;
    if (!result.ok || !result.data || !result.data.onlineBooking) {
      if (result.status === 404) {
        storeBookingId(null);
        booking.request = null;
        if (booking.open) {
          booking.error = t('networkError');
          booking.renderedKey = '';
          renderBookingModal();
        }
        renderBookingBanner();
      } else if (showError) {
        booking.error = result.network ? t('networkError') : t('genericError');
        booking.renderedKey = '';
        renderBookingModal();
      }
      return;
    }
    var updated = result.data.onlineBooking;
    var previousStatus = request.status;
    booking.request = updated;
    if (!isActiveRequest(updated)) {
      storeBookingId(null);
    }
    if (updated.status !== previousStatus) {
      booking.error = '';
      booking.renderedKey = '';
      renderBookingModal();
      if (updated.status === 'confirmed' || !isActiveRequest(updated)) {
        load(selectedDate, true);
      }
      renderBookingBanner();
    } else if (booking.open) {
      // Refresh the banner text without disturbing form inputs.
      renderBookingBanner();
    }
  }

  async function cancelCurrentBooking(fromPendingOrConfirmed) {
    var request = booking.request;
    if (!request || booking.cancelBusy) return;
    var paid =
      request.paymentSubmitted || request.status === 'confirmed' || Boolean(request.noRefund);
    var message = fromPendingOrConfirmed
      ? paid
        ? t('cancelConfirmNoRefund')
        : t('cancelHoldConfirm')
      : t('cancelHoldConfirm');
    if (!window.confirm(message)) return;
    booking.cancelBusy = true;
    booking.error = '';
    booking.renderedKey = '';
    renderBookingModal();
    var result = await apiRequest(
      BOOKING_API + '/' + encodeURIComponent(request.id) + '/cancel',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
        body: '{}',
      }
    );
    booking.cancelBusy = false;
    if (!result.ok || !result.data || !result.data.onlineBooking) {
      var code = result.data && result.data.error ? result.data.error.code : '';
      booking.error = result.network ? t('networkError') : errorMessage(code);
      booking.renderedKey = '';
      renderBookingModal();
      return;
    }
    booking.request = result.data.onlineBooking;
    booking.renderedKey = '';
    storeBookingId(null);
    renderBookingModal();
    renderBookingBanner();
    load(selectedDate, true);
  }

  function compressImageFile(file) {
    return new Promise(function (resolve, reject) {
      if (!/^image\//.test(file.type) || file.size > 4 * 1024 * 1024) {
        reject(new Error('invalid'));
        return;
      }
      var reader = new FileReader();
      reader.onload = function () {
        var img = new Image();
        img.onload = function () {
          var maxDim = 1200;
          var scale = Math.min(1, maxDim / Math.max(img.width, img.height));
          var canvas = document.createElement('canvas');
          canvas.width = Math.max(1, Math.round(img.width * scale));
          canvas.height = Math.max(1, Math.round(img.height * scale));
          var ctx = canvas.getContext('2d');
          ctx.fillStyle = '#ffffff';
          ctx.fillRect(0, 0, canvas.width, canvas.height);
          ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
          var quality = 0.78;
          var dataUrl = canvas.toDataURL('image/jpeg', quality);
          while (dataUrl.length > 590000 && quality > 0.3) {
            quality -= 0.12;
            dataUrl = canvas.toDataURL('image/jpeg', quality);
          }
          if (dataUrl.length > 600000) reject(new Error('tooBig'));
          else resolve(dataUrl);
        };
        img.onerror = function () {
          reject(new Error('invalid'));
        };
        img.src = reader.result;
      };
      reader.onerror = function () {
        reject(new Error('invalid'));
      };
      reader.readAsDataURL(file);
    });
  }

  async function restoreStoredBooking() {
    var storedId = readStoredBookingId();
    if (!storedId) return;
    var result = await apiRequest(
      BOOKING_API + '/' + encodeURIComponent(storedId),
      { headers: { Accept: 'application/json' } }
    );
    if (!result.ok || !result.data || !result.data.onlineBooking) {
      storeBookingId(null);
      return;
    }
    var request = result.data.onlineBooking;
    if (!isActiveRequest(request)) {
      storeBookingId(null);
      return;
    }
    booking.request = request;
    booking.payment =
      request.status === 'awaiting_payment' ? result.data.payment || null : null;
    booking.renderedKey = '';
    openBookingModal();
  }

  async function pollActiveBooking() {
    if (!isActiveRequest(booking.request)) return;
    await refreshActiveRequest(false);
    if (!booking.open) renderBookingBanner();
  }

  nodes.lang.addEventListener('click', function () {
    lang = lang === 'my' ? 'en' : 'my';
    try {
      window.localStorage.setItem(STORAGE_KEY, lang);
    } catch (_) {
      // Ignore storage failures; the toggle still works for this visit.
    }
    booking.renderedKey = '';
    applyStaticText();
    renderDates();
    if (lastData) {
      renderSlots(lastData);
      renderPhone();
      renderOnlineNote();
    }
    if (booking.open) renderBookingModal();
  });

  if (nodes.modalClose) {
    nodes.modalClose.addEventListener('click', closeBookingModal);
  }
  if (nodes.backdrop) {
    nodes.backdrop.addEventListener('click', function (event) {
      if (event.target === nodes.backdrop) closeBookingModal();
    });
  }
  document.addEventListener('keydown', function (event) {
    if (event.key === 'Escape' && booking.open) closeBookingModal();
  });
  if (nodes.myBooking) {
    nodes.myBooking.addEventListener('click', function () {
      if (booking.request) openBookingModal();
    });
  }

  applyStaticText();
  refreshClock();
  window.setInterval(refreshClock, 15000);
  window.setInterval(updateCountdown, 1000);
  window.setInterval(pollActiveBooking, POLL_MS);
  load(null).then(restoreStoredBooking);
})();
