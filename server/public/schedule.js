(function () {
  'use strict';

  var pathParts = window.location.pathname.split('/').filter(Boolean);
  var publicId = pathParts[0] === 'schedule' && pathParts[1] ? decodeURIComponent(pathParts[1]) : null;
  var API = publicId
    ? '/api/v1/public/schedule/' + encodeURIComponent(publicId)
    : null;
  var REFRESH_MS = 60000;
  var STORAGE_KEY = 'sfl.public.lang';

  var COPY = {
    my: {
      title: 'ဘောလုံးကွင်း အချိန်ဇယား',
      subtitle: 'အားနေတဲ့ အချိန်ကို ကြည့်ပြီး ဖုန်းဆက်ယူပါ',
      chooseDate: 'ရက်ရွေးပါ',
      schedule: 'အချိန်ဇယား',
      available: 'အား',
      busy: 'မအား',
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
    },
    en: {
      title: 'Field schedule',
      subtitle: 'Check a free time, then call to book',
      chooseDate: 'Choose a date',
      schedule: 'Schedule',
      available: 'Free',
      busy: 'Booked',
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
  };

  function t(key) {
    return COPY[lang][key];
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

  function applyStaticText() {
    document.documentElement.lang = lang;
    var elements = document.querySelectorAll('[data-i18n]');
    for (var i = 0; i < elements.length; i += 1) {
      var key = elements[i].getAttribute('data-i18n');
      if (COPY[lang][key]) elements[i].textContent = COPY[lang][key];
    }
    document.title = (lastData && lastData.fieldName ? lastData.fieldName + ' — ' : '') + t('title');
    nodes.lang.textContent = lang === 'my' ? 'EN' : 'မြန်မာ';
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

  function renderSlots(data) {
    clear(nodes.slots);
    if (!data.slots || data.slots.length === 0) {
      stateMessage(t('noSlots'), false);
      return;
    }

    data.slots.forEach(function (slot) {
      var row = document.createElement('div');
      var clock = currentClock || myanmarWallClock();
      var isCurrent =
        data.date === clock.date &&
        clock.time >= slot.startTime &&
        clock.time < slot.endTime;
      row.className =
        'slot ' +
        (slot.past ? 'is-past' : slot.available ? 'is-free' : 'is-busy') +
        (isCurrent ? ' is-now' : '');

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
            ? t('available')
            : t('busy');

      row.appendChild(time);
      row.appendChild(badge);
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
      load(selectedDate);
    }, REFRESH_MS);
  }

  function refreshClock() {
    currentClock = myanmarWallClock();
    if (nodes.nowTime) {
      nodes.nowTime.textContent = formatTime(currentClock.time);
    }
    if (lastData) renderSlots(lastData);
  }

  async function load(date) {
    if (!API) {
      stateMessage(t('error'), false);
      return;
    }
    stateMessage(t('loading'), false);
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
      renderDates();
      renderSlots(data);
      renderPhone();
      document.title =
        (data.fieldName ? data.fieldName + ' — ' : '') + t('title');
    } catch (_) {
      stateMessage(t('error'), true);
    }
    scheduleRefresh();
  }

  nodes.lang.addEventListener('click', function () {
    lang = lang === 'my' ? 'en' : 'my';
    try {
      window.localStorage.setItem(STORAGE_KEY, lang);
    } catch (_) {
      // Ignore storage failures; the toggle still works for this visit.
    }
    applyStaticText();
    renderDates();
    if (lastData) {
      renderSlots(lastData);
      renderPhone();
    }
  });

  applyStaticText();
  refreshClock();
  window.setInterval(refreshClock, 15000);
  load(null);
})();
