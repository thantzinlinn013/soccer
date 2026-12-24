(function () {
  'use strict';

  var API = '/api/v1/admin';
  var TOKEN_KEY = 'sfl.admin.token';

  var THEME_KEY = 'sfl.admin.theme';

  var state = {
    token: null,
    tab: 'owners',
    locations: [],
    locationsLoaded: false,
    owners: { page: 1, limit: 20, total: 0, items: [] },
    payments: { page: 1, limit: 20, total: 0, items: [] },
    editingOwnerId: null,
    editingLocationIndex: null,
    editingLocationIsNew: false,
    editingOwnerLocationOwnerId: null,
    support: {
      items: [],
      activeOwnerId: null,
      activeOwner: null,
      messages: [],
      loading: false,
      replying: false,
    },
  };

  var supportPollTimer = null;

  var nodes = {
    loginView: document.getElementById('login-view'),
    appView: document.getElementById('app-view'),
    loginForm: document.getElementById('login-form'),
    loginUsername: document.getElementById('login-username'),
    loginPassword: document.getElementById('login-password'),
    loginError: document.getElementById('login-error'),
    logout: document.getElementById('logout'),
    tabs: document.querySelectorAll('.tab'),
    panels: document.querySelectorAll('.tab-panel'),
    ownerSearch: document.getElementById('owner-search'),
    ownerStatus: document.getElementById('owner-status'),
    ownerAccess: document.getElementById('owner-access'),
    ownerPlan: document.getElementById('owner-plan'),
    ownerLocation: document.getElementById('owner-location'),
    ownerRefresh: document.getElementById('owner-refresh'),
    ownerError: document.getElementById('owner-error'),
    statsGrid: document.getElementById('stats-grid'),
    ownersList: document.getElementById('owners-list'),
    ownerPrev: document.getElementById('owner-prev'),
    ownerNext: document.getElementById('owner-next'),
    ownerPage: document.getElementById('owner-page'),
    paymentStatus: document.getElementById('payment-status'),
    paymentRefresh: document.getElementById('payment-refresh'),
    paymentError: document.getElementById('payment-error'),
    paymentsList: document.getElementById('payments-list'),
    paymentPrev: document.getElementById('payment-prev'),
    paymentNext: document.getElementById('payment-next'),
    paymentPage: document.getElementById('payment-page'),
    settingsForm: document.getElementById('settings-form'),
    settingsError: document.getElementById('settings-error'),
    settingsSaved: document.getElementById('settings-saved'),
    toast: document.getElementById('toast'),
    loginThemeToggle: document.getElementById('login-theme-toggle'),
    appThemeToggle: document.getElementById('app-theme-toggle'),
    locationsList: document.getElementById('locations-list'),
    addLocation: document.getElementById('add-location'),
    editOwnerLocationModal: document.getElementById('edit-owner-location-modal'),
    editOwnerLocationOwner: document.getElementById('edit-owner-location-owner'),
    editOwnerLocationForm: document.getElementById('edit-owner-location-form'),
    editOwnerLocationSelect: document.getElementById('edit-owner-location-select'),
    editOwnerLocationPreview: document.getElementById('edit-owner-location-preview'),
    editOwnerLocationError: document.getElementById('edit-owner-location-error'),
    editOwnerLocationCancel: document.getElementById('edit-owner-location-cancel'),
    editOwnerLocationSave: document.getElementById('edit-owner-location-save'),
    editMonthsModal: document.getElementById('edit-months-modal'),
    editMonthsOwner: document.getElementById('edit-months-owner'),
    editMonthsForm: document.getElementById('edit-months-form'),
    editMonthsInput: document.getElementById('edit-months-input'),
    editExpiryInput: document.getElementById('edit-expiry-input'),
    editMonthsPreview: document.getElementById('edit-months-preview'),
    editMonthsFromToday: document.getElementById('edit-months-from-today'),
    editMonthsError: document.getElementById('edit-months-error'),
    editMonthsCancel: document.getElementById('edit-months-cancel'),
    editMonthsSave: document.getElementById('edit-months-save'),
    deleteOwnerStart: document.getElementById('delete-owner-start'),
    deleteOwnerConfirmBox: document.getElementById('delete-owner-confirm-box'),
    deleteOwnerConfirmText: document.getElementById('delete-owner-confirm-text'),
    deleteOwnerError: document.getElementById('delete-owner-error'),
    deleteOwnerCancel: document.getElementById('delete-owner-cancel'),
    deleteOwnerConfirm: document.getElementById('delete-owner-confirm'),
    editLocationModal: document.getElementById('edit-location-modal'),
    editLocationTitle: document.getElementById('edit-location-title'),
    editLocationSubtitle: document.getElementById('edit-location-subtitle'),
    editLocationForm: document.getElementById('edit-location-form'),
    editLocationRegion: document.getElementById('edit-location-region'),
    editLocationTownship: document.getElementById('edit-location-township'),
    editLocationPrice: document.getElementById('edit-location-price'),
    editLocationError: document.getElementById('edit-location-error'),
    editLocationCancel: document.getElementById('edit-location-cancel'),
    editLocationSave: document.getElementById('edit-location-save'),
    supportTabBadge: document.getElementById('support-tab-badge'),
    supportRefresh: document.getElementById('support-refresh'),
    supportError: document.getElementById('support-error'),
    supportThreads: document.getElementById('support-threads'),
    supportThread: document.getElementById('support-thread'),
    supportThreadTitle: document.getElementById('support-thread-title'),
    supportThreadSubtitle: document.getElementById('support-thread-subtitle'),
    supportThreadClose: document.getElementById('support-thread-close'),
    supportMessages: document.getElementById('support-messages'),
    supportReplyForm: document.getElementById('support-reply-form'),
    supportReplyInput: document.getElementById('support-reply-input'),
    supportReplySend: document.getElementById('support-reply-send'),
    supportReplyError: document.getElementById('support-reply-error'),
    supportEmpty: document.getElementById('support-empty'),
  };

  function loadToken() {
    try {
      return window.sessionStorage.getItem(TOKEN_KEY);
    } catch (_) {
      return null;
    }
  }

  function saveToken(token) {
    try {
      if (token) window.sessionStorage.setItem(TOKEN_KEY, token);
      else window.sessionStorage.removeItem(TOKEN_KEY);
    } catch (_) {
      // Storage may be disabled; the in-memory token still works.
    }
  }

  function currentTheme() {
    return document.documentElement.getAttribute('data-theme') === 'dark'
      ? 'dark'
      : 'light';
  }

  function updateThemeButtons() {
    var label = currentTheme() === 'dark' ? 'Light mode' : 'Dark mode';
    if (nodes.loginThemeToggle) nodes.loginThemeToggle.textContent = label;
    if (nodes.appThemeToggle) nodes.appThemeToggle.textContent = label;
  }

  function applyTheme(theme) {
    document.documentElement.setAttribute('data-theme', theme);
    try {
      window.localStorage.setItem(THEME_KEY, theme);
    } catch (_) {
      // Storage may be disabled; the toggle still applies for this page.
    }
    updateThemeButtons();
  }

  function toggleTheme() {
    applyTheme(currentTheme() === 'dark' ? 'light' : 'dark');
  }

  function planDurationText(months) {
    var value = Number(months || 0);
    if (!value) return '—';
    return value === 1 ? '1 month' : value + ' months';
  }

  function planText(plan, durationMonths) {
    if (durationMonths && durationMonths > 0) {
      return planDurationText(durationMonths);
    }
    if (plan === 'monthly') return '1 month';
    if (plan === 'yearly') return '12 months';
    return plan || '—';
  }

  function escapeHtml(value) {
    return String(value == null ? '' : value)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function money(value) {
    var number = Number(value || 0);
    return number.toLocaleString('en-US') + ' MMK';
  }

  function locationPlace(location) {
    if (!location) return 'Unassigned';
    return (location.region || '') + ' · ' + (location.township || '');
  }

  function locationFee(location) {
    if (!location) return 'Unassigned';
    return Number(location.monthlyPrice) > 0
      ? money(location.monthlyPrice) + '/month'
      : 'Fee not set';
  }

  function ownerLocationText(owner) {
    if (!owner || !owner.location) return 'Unassigned';
    return locationPlace(owner.location) + ' · ' + locationFee(owner.location);
  }

  function toDateTimeLocal(value) {
    var date = value instanceof Date ? value : new Date(value);
    if (Number.isNaN(date.getTime())) return '';
    function pad(number) {
      return String(number).padStart(2, '0');
    }
    return (
      date.getFullYear() +
      '-' +
      pad(date.getMonth() + 1) +
      '-' +
      pad(date.getDate()) +
      'T' +
      pad(date.getHours()) +
      ':' +
      pad(date.getMinutes())
    );
  }

  function monthsToDays(months) {
    return months === 12 ? 365 : months * 30;
  }

  function formatDate(value) {
    if (!value) return '—';
    var date = new Date(value);
    if (Number.isNaN(date.getTime())) return '—';
    return date.toLocaleString('en-US', {
      timeZone: 'Asia/Yangon',
      month: 'short',
      day: 'numeric',
      year: 'numeric',
      hour: 'numeric',
      minute: '2-digit',
      hour12: true,
    });
  }

  var MYANMAR_OFFSET_MS = (6 * 60 + 30) * 60 * 1000;
  var DAY_MS = 24 * 60 * 60 * 1000;

  function pluralCount(count, unit) {
    return count === 1 ? unit : unit + 's';
  }

  function remainingFromExpiry(value, now) {
    var date = value instanceof Date ? value : new Date(value);
    var current = now instanceof Date ? now : new Date();
    if (Number.isNaN(date.getTime())) return null;
    if (date.getTime() <= current.getTime()) {
      return { totalDays: 0, months: 0, days: 0, expired: true };
    }
    var expiryDay = Math.floor((date.getTime() + MYANMAR_OFFSET_MS) / DAY_MS);
    var today = Math.floor((current.getTime() + MYANMAR_OFFSET_MS) / DAY_MS);
    var totalDays = Math.max(0, expiryDay - today);
    return {
      totalDays: totalDays,
      months: Math.floor(totalDays / 30),
      days: totalDays % 30,
      expired: false,
    };
  }

  function formatRemaining(months, days, expired) {
    if (expired) return 'expired';
    var monthCount = Math.max(0, Number(months) || 0);
    var dayCount = Math.max(0, Number(days) || 0);
    if (monthCount === 0) {
      return dayCount + ' ' + pluralCount(dayCount, 'day');
    }
    if (dayCount === 0) {
      return monthCount + ' ' + pluralCount(monthCount, 'month');
    }
    return (
      monthCount +
      ' ' +
      pluralCount(monthCount, 'month') +
      ' ' +
      dayCount +
      ' ' +
      pluralCount(dayCount, 'day')
    );
  }

  function ownerRemaining(owner) {
    var fallback = remainingFromExpiry(owner.planExpiresAt);
    var expired =
      owner.access === 'expired' ||
      (fallback ? fallback.expired : false) ||
      new Date(owner.planExpiresAt).getTime() <= Date.now();
    if (
      typeof owner.remainingMonths === 'number' &&
      typeof owner.remainingDays === 'number'
    ) {
      return {
        months: owner.remainingMonths,
        days: owner.remainingDays,
        totalDays:
          typeof owner.remainingDaysTotal === 'number'
            ? owner.remainingDaysTotal
            : owner.remainingMonths * 30 + owner.remainingDays,
        expired: expired,
      };
    }
    return fallback || { months: 0, days: 0, totalDays: 0, expired: true };
  }

  function ownerRemainingLabel(owner) {
    if (owner.plan === 'trial') return 'trial';
    var remaining = ownerRemaining(owner);
    return formatRemaining(remaining.months, remaining.days, remaining.expired);
  }

  function showError(node, message) {
    if (!message) {
      node.hidden = true;
      node.textContent = '';
      return;
    }
    node.hidden = false;
    node.textContent = message;
  }

  var toastTimer = null;
  function toast(message) {
    nodes.toast.hidden = false;
    nodes.toast.textContent = message;
    if (toastTimer) window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(function () {
      nodes.toast.hidden = true;
    }, 2600);
  }

  async function api(method, path, body) {
    var headers = { Accept: 'application/json' };
    if (state.token) headers.Authorization = 'Bearer ' + state.token;
    var init = { method: method, headers: headers };
    if (body !== undefined) {
      headers['Content-Type'] = 'application/json';
      init.body = JSON.stringify(body);
    }

    var response;
    try {
      response = await fetch(API + path, init);
    } catch (_) {
      throw new Error('Cannot reach the server. Check your connection.');
    }

    var data = {};
    try {
      var text = await response.text();
      if (text) {
        var parsed = JSON.parse(text);
        if (parsed && typeof parsed === 'object') data = parsed;
      }
    } catch (_) {
      data = {};
    }

    if (response.status === 401 && path !== '/login') {
      signOut('Your session expired. Please sign in again.');
      throw new Error('Unauthorized');
    }

    if (!response.ok) {
      var message =
        (data.error && data.error.message) ||
        'Request failed (' + response.status + ')';
      throw new Error(message);
    }
    return data;
  }

  function showLogin() {
    nodes.appView.hidden = true;
    nodes.loginView.hidden = false;
  }

  function showApp() {
    nodes.loginView.hidden = true;
    nodes.appView.hidden = false;
  }

  function signOut(message) {
    state.token = null;
    saveToken(null);
    stopSupportPolling();
    showLogin();
    showError(nodes.loginError, message || '');
    nodes.loginPassword.value = '';
  }

  function switchTab(tab) {
    state.tab = tab;
    for (var i = 0; i < nodes.tabs.length; i += 1) {
      var isActive = nodes.tabs[i].getAttribute('data-tab') === tab;
      nodes.tabs[i].classList.toggle('active', isActive);
    }
    for (var j = 0; j < nodes.panels.length; j += 1) {
      nodes.panels[j].hidden = nodes.panels[j].id !== 'tab-' + tab;
    }
    if (tab === 'owners') loadOwners();
    if (tab === 'payments') loadPayments();
    if (tab === 'support') {
      loadSupportThreads();
      refreshSupportUnread();
      if (state.support.activeOwnerId) {
        loadSupportMessages(state.support.activeOwnerId, false);
      }
    }
    if (tab === 'settings') loadPlatformSettings();
  }

  function accessBadge(access) {
    return (
      '<span class="badge ' +
      escapeHtml(access) +
      '">' +
      escapeHtml(access) +
      '</span>'
    );
  }

  function statCard(label, value, sub, className) {
    return (
      '<div class="stat-card' +
      (className ? ' ' + className : '') +
      '">' +
      '<span class="stat-label">' +
      escapeHtml(label) +
      '</span>' +
      '<strong>' +
      escapeHtml(value) +
      '</strong>' +
      (sub ? '<span class="stat-sub">' + escapeHtml(sub) + '</span>' : '') +
      '</div>'
    );
  }

  function renderStats(stats) {
    var owners = (stats && stats.owners) || {};
    if (!nodes.statsGrid) return;
    nodes.statsGrid.innerHTML =
      statCard(
        'Total users',
        String(owners.total || 0),
        (owners.newLast7Days || 0) + ' new in 7 days',
        ''
      ) +
      statCard(
        'Active users',
        String(owners.active || 0),
        'Active access / subscription',
        'stat-active'
      ) +
      statCard(
        'Paid owners',
        String(owners.paid || 0),
        'Subscription paid',
        ''
      ) +
      statCard(
        'Trial owners',
        String(owners.trial || 0),
        '7-day free trial',
        ''
      ) +
      statCard(
        'Expired',
        String(owners.expired || 0),
        'Subscription ended',
        'stat-warn'
      ) +
      statCard(
        'Suspended',
        String(owners.suspended || 0),
        'Blocked by admin',
        'stat-danger'
      );
  }

  async function loadStats() {
    try {
      var stats = await api('GET', '/stats');
      renderStats(stats);
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        renderStats(null);
      }
    }
  }

  function ownerCard(owner) {
    var suspended = owner.status === 'suspended';
    var publicPath = '/schedule/' + encodeURIComponent(owner.publicId);
    var remaining = ownerRemaining(owner);
    var remainingLabel =
      owner.plan === 'trial'
        ? 'trial'
        : formatRemaining(remaining.months, remaining.days, remaining.expired);
    return (
      '<article class="card" data-owner-id="' +
      escapeHtml(owner.id) +
      '">' +
      '<div class="card-head">' +
      '<div>' +
      '<p class="card-title">' +
      escapeHtml(owner.ownerName) +
      ' · ' +
      escapeHtml(owner.fieldName) +
      '</p>' +
      '<p class="card-sub">' +
      escapeHtml(owner.phone) +
      ' · public link ' +
      escapeHtml(publicPath) +
      '</p>' +
      '</div>' +
      '<div class="owner-badges">' +
      accessBadge(owner.access) +
      '<span class="badge ' +
      (owner.plan === 'trial' ? 'trial' : 'neutral') +
      '" data-role="plan-months" data-plan-months="' +
      escapeHtml(remaining.months) +
      '" data-plan-days="' +
      escapeHtml(remaining.days) +
      '" title="Remaining until expiry · ' +
      escapeHtml(owner.planMonths || 0) +
      ' months granted">' +
      escapeHtml(remainingLabel) +
      '</span>' +
      '<button class="btn small" data-action="edit-months" type="button">Edit</button>' +
      '</div>' +
      '</div>' +
      '<div class="meta-grid">' +
      '<div><span>Expires</span>' +
      escapeHtml(formatDate(owner.planExpiresAt)) +
      '</div>' +
      '<div><span>Owner ID</span>' +
      escapeHtml(owner.id) +
      '</div>' +
      '<div><span>Public ID</span>' +
      escapeHtml(owner.publicId) +
      '</div>' +
      '<div><span>Location</span>' +
      escapeHtml(ownerLocationText(owner)) +
      '</div>' +
      '</div>' +
      '<div class="actions">' +
      '<button class="btn" data-action="edit-location-owner" type="button">Location…</button>' +
      (suspended
        ? '<button class="btn" data-action="activate" type="button">Activate</button>'
        : '<button class="btn danger" data-action="suspend" type="button">Suspend</button>') +
      '<button class="btn" data-action="extend-monthly" type="button">+1 month</button>' +
      '<button class="btn" data-action="extend-yearly" type="button">+12 months</button>' +
      '<button class="btn" data-action="extend-custom" type="button">Custom months…</button>' +
      '</div>' +
      '</article>'
    );
  }

  function renderOwners() {
    var data = state.owners;
    if (!data.items.length) {
      nodes.ownersList.innerHTML = '<p class="empty">No owner accounts found.</p>';
    } else {
      nodes.ownersList.innerHTML = data.items.map(ownerCard).join('');
    }
    var pages = Math.max(1, Math.ceil(data.total / data.limit));
    nodes.ownerPage.textContent =
      'Page ' + data.page + ' of ' + pages + ' · ' + data.total + ' owners';
    nodes.ownerPrev.disabled = data.page <= 1;
    nodes.ownerNext.disabled = data.page >= pages;
  }

  async function loadOwners() {
    showError(nodes.ownerError, '');
    try {
      var params = new URLSearchParams();
      params.set('page', String(state.owners.page));
      params.set('limit', String(state.owners.limit));
      var query = nodes.ownerSearch.value.trim();
      if (query) params.set('query', query);
      if (nodes.ownerStatus.value) params.set('status', nodes.ownerStatus.value);
      if (nodes.ownerAccess.value) params.set('access', nodes.ownerAccess.value);
      if (nodes.ownerPlan && nodes.ownerPlan.value) {
        params.set('planType', nodes.ownerPlan.value);
      }
      if (nodes.ownerLocation && nodes.ownerLocation.value) {
        params.set('locationId', nodes.ownerLocation.value);
      }
      var data = await api('GET', '/owners?' + params.toString());
      state.owners.items = data.items || [];
      state.owners.total = data.total || 0;
      renderOwners();
      await loadStats();
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showError(nodes.ownerError, error.message);
      }
    }
  }

  function updateOwnerCard(owner) {
    if (!owner || !owner.id) return;
    for (var i = 0; i < state.owners.items.length; i += 1) {
      if (state.owners.items[i].id === owner.id) {
        state.owners.items[i] = owner;
        break;
      }
    }
    if (!nodes.ownersList) return;
    var current = nodes.ownersList.querySelector(
      '[data-owner-id="' + owner.id + '"]'
    );
    if (current) {
      current.outerHTML = ownerCard(owner);
    }
  }

  function openEditMonths(ownerId) {
    var owner = null;
    for (var i = 0; i < state.owners.items.length; i += 1) {
      if (state.owners.items[i].id === ownerId) {
        owner = state.owners.items[i];
        break;
      }
    }
    if (!owner || !nodes.editMonthsModal) return;
    state.editingOwnerId = ownerId;
    var remaining = ownerRemaining(owner);
    var months = Math.max(1, Number(remaining.months || 0));
    nodes.editMonthsOwner.textContent =
      (owner.ownerName || '') + ' · ' + (owner.phone || '');
    nodes.editMonthsInput.value = String(months);
    nodes.editExpiryInput.value = toDateTimeLocal(owner.planExpiresAt);
    nodes.editMonthsError.hidden = true;
    nodes.editMonthsError.textContent = '';
    if (nodes.deleteOwnerConfirmBox) nodes.deleteOwnerConfirmBox.hidden = true;
    if (nodes.deleteOwnerError) {
      nodes.deleteOwnerError.hidden = true;
      nodes.deleteOwnerError.textContent = '';
    }
    if (nodes.deleteOwnerStart) nodes.deleteOwnerStart.disabled = false;
    if (nodes.deleteOwnerConfirm) nodes.deleteOwnerConfirm.disabled = false;
    updateEditMonthsPreview();
    nodes.editMonthsModal.hidden = false;
    nodes.editMonthsInput.focus();
  }

  function closeEditMonths() {
    if (!nodes.editMonthsModal) return;
    nodes.editMonthsModal.hidden = true;
    state.editingOwnerId = null;
  }

  function armDeleteOwner() {
    if (!state.editingOwnerId || !nodes.deleteOwnerConfirmBox) return;
    var owner = null;
    for (var i = 0; i < state.owners.items.length; i += 1) {
      if (state.owners.items[i].id === state.editingOwnerId) {
        owner = state.owners.items[i];
        break;
      }
    }
    if (nodes.deleteOwnerError) {
      nodes.deleteOwnerError.hidden = true;
      nodes.deleteOwnerError.textContent = '';
    }
    nodes.deleteOwnerConfirmText.textContent =
      'Permanently delete ' +
      (owner ? (owner.ownerName || '') + ' (' + (owner.phone || '') + ')' : 'this account') +
      '? This cannot be undone.';
    nodes.deleteOwnerConfirmBox.hidden = false;
    if (nodes.deleteOwnerConfirm) {
      nodes.deleteOwnerConfirm.disabled = false;
      nodes.deleteOwnerConfirm.focus();
    }
  }

  function showDeleteOwnerError(message) {
    if (!nodes.deleteOwnerError) return;
    nodes.deleteOwnerError.textContent = message;
    nodes.deleteOwnerError.hidden = false;
  }

  async function deleteOwner() {
    if (!state.editingOwnerId) return;
    var ownerId = state.editingOwnerId;
    if (nodes.deleteOwnerError) nodes.deleteOwnerError.hidden = true;
    if (nodes.deleteOwnerConfirm) nodes.deleteOwnerConfirm.disabled = true;
    try {
      await api('DELETE', '/owners/' + encodeURIComponent(ownerId));
      closeEditMonths();
      toast('Owner account deleted');
      await loadOwners();
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showDeleteOwnerError(error.message);
        if (nodes.deleteOwnerConfirm) nodes.deleteOwnerConfirm.disabled = false;
      }
    }
  }

  function showEditMonthsError(message) {
    nodes.editMonthsError.textContent = message;
    nodes.editMonthsError.hidden = false;
  }

  function updateEditMonthsPreview() {
    if (!nodes.editMonthsPreview) return;
    var expiry = new Date(nodes.editExpiryInput.value);
    var remaining = remainingFromExpiry(expiry);
    if (!remaining) {
      nodes.editMonthsPreview.textContent =
        'Enter a valid expiry date and time to preview the badge.';
      return;
    }
    if (remaining.expired) {
      nodes.editMonthsPreview.textContent =
        'Expiry is in the past — owner will show as expired.';
      return;
    }
    nodes.editMonthsPreview.textContent =
      'Badge preview: ' +
      formatRemaining(remaining.months, remaining.days, false) +
      ' remaining · expires ' +
      formatDate(expiry);
  }

  function setExpiryFromMonths() {
    var months = parseInt(nodes.editMonthsInput.value, 10);
    if (!months || months < 1 || months > 120) {
      showEditMonthsError('Enter a number of months between 1 and 120.');
      return false;
    }
    nodes.editMonthsError.hidden = true;
    var expiry = new Date(Date.now() + monthsToDays(months) * DAY_MS);
    nodes.editExpiryInput.value = toDateTimeLocal(expiry);
    updateEditMonthsPreview();
    return true;
  }

  function syncMonthsFromExpiry() {
    var expiry = new Date(nodes.editExpiryInput.value);
    var remaining = remainingFromExpiry(expiry);
    if (remaining && !remaining.expired && remaining.totalDays > 0) {
      var months = Math.max(1, remaining.months);
      nodes.editMonthsInput.value = String(months);
    }
    nodes.editMonthsError.hidden = true;
    updateEditMonthsPreview();
  }

  async function saveEditMonths(event) {
    event.preventDefault();
    if (!state.editingOwnerId) return;
    nodes.editMonthsError.hidden = true;
    var months = parseInt(nodes.editMonthsInput.value, 10);
    if (!months || months < 1 || months > 120) {
      showEditMonthsError('Enter a number of months between 1 and 120.');
      return;
    }
    var expiryDate = new Date(nodes.editExpiryInput.value);
    if (Number.isNaN(expiryDate.getTime())) {
      showEditMonthsError('Enter a valid expiry date and time.');
      return;
    }
    nodes.editMonthsSave.disabled = true;
    try {
      var result = await api(
        'POST',
        '/owners/' + encodeURIComponent(state.editingOwnerId) + '/plan-months',
        { months: months, planExpiresAt: expiryDate.toISOString() }
      );
      var updatedOwner = result && result.owner ? result.owner : null;
      closeEditMonths();
      toast(
        'Plan updated (' +
          (updatedOwner ? ownerRemainingLabel(updatedOwner) : planDurationText(months)) +
          ')'
      );
      if (updatedOwner) updateOwnerCard(updatedOwner);
      await loadOwners();
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showEditMonthsError(error.message);
      }
    } finally {
      nodes.editMonthsSave.disabled = false;
    }
  }

  function findOwnerById(id) {
    for (var i = 0; i < state.owners.items.length; i += 1) {
      if (state.owners.items[i].id === id) return state.owners.items[i];
    }
    return null;
  }

  function groupLocations() {
    var groups = {};
    state.locations.forEach(function (location) {
      var region = location.region || 'Other';
      if (!groups[region]) groups[region] = [];
      groups[region].push(location);
    });
    return groups;
  }

  function locationOptionLabel(location) {
    return (
      location.township +
      ' — ' +
      (Number(location.monthlyPrice) > 0
        ? money(location.monthlyPrice) + '/month'
        : 'fee not set')
    );
  }

  function populateOwnerLocationFilter() {
    if (!nodes.ownerLocation) return;
    var current = nodes.ownerLocation.value;
    var groups = groupLocations();
    var html = '<option value="">All locations</option>';
    Object.keys(groups)
      .sort()
      .forEach(function (region) {
        html += '<optgroup label="' + escapeHtml(region) + '">';
        groups[region].forEach(function (location) {
          html +=
            '<option value="' +
            escapeHtml(location.id) +
            '">' +
            escapeHtml(locationOptionLabel(location)) +
            '</option>';
        });
        html += '</optgroup>';
      });
    nodes.ownerLocation.innerHTML = html;
    if (
      current &&
      state.locations.some(function (location) {
        return location.id === current;
      })
    ) {
      nodes.ownerLocation.value = current;
    }
  }

  function populateOwnerLocationSelect(selectedId) {
    if (!nodes.editOwnerLocationSelect) return;
    var groups = groupLocations();
    var html = '<option value="">Unassigned (payment blocked)</option>';
    Object.keys(groups)
      .sort()
      .forEach(function (region) {
        html += '<optgroup label="' + escapeHtml(region) + '">';
        groups[region].forEach(function (location) {
          html +=
            '<option value="' +
            escapeHtml(location.id) +
            '"' +
            (location.id === selectedId ? ' selected' : '') +
            '>' +
            escapeHtml(locationOptionLabel(location)) +
            '</option>';
        });
        html += '</optgroup>';
      });
    nodes.editOwnerLocationSelect.innerHTML = html;
    nodes.editOwnerLocationSelect.value = selectedId || '';
  }

  function updateOwnerLocationPreview() {
    if (!nodes.editOwnerLocationPreview || !nodes.editOwnerLocationSelect) return;
    var selectedId = nodes.editOwnerLocationSelect.value;
    var location = null;
    for (var i = 0; i < state.locations.length; i += 1) {
      if (state.locations[i].id === selectedId) {
        location = state.locations[i];
        break;
      }
    }
    if (!location) {
      nodes.editOwnerLocationPreview.textContent =
        'Unassigned — the owner cannot submit payments until a location with a monthly fee is assigned.';
      return;
    }
    var fee = Number(location.monthlyPrice) || 0;
    if (fee <= 0) {
      nodes.editOwnerLocationPreview.textContent =
        location.region +
        ' · ' +
        location.township +
        ' — monthly fee is not set (0 MMK). Payments are blocked until the admin sets a fee on the Pricing & payment info tab.';
      return;
    }
    nodes.editOwnerLocationPreview.textContent =
      location.region +
      ' · ' +
      location.township +
      ' — monthly fee ' +
      money(fee) +
      '. 1 month = ' +
      money(fee) +
      '; custom months = months × ' +
      money(fee) +
      '. Fee changes apply live.';
  }

  function showOwnerLocationError(message) {
    if (!nodes.editOwnerLocationError) return;
    nodes.editOwnerLocationError.textContent = message;
    nodes.editOwnerLocationError.hidden = false;
  }

  function openOwnerLocation(ownerId) {
    var owner = findOwnerById(ownerId);
    if (!owner || !nodes.editOwnerLocationModal) return;
    state.editingOwnerLocationOwnerId = ownerId;
    nodes.editOwnerLocationOwner.textContent =
      (owner.ownerName || '') +
      ' · ' +
      (owner.phone || '') +
      ' · ' +
      ownerLocationText(owner);
    populateOwnerLocationSelect(owner.location ? owner.location.id : '');
    nodes.editOwnerLocationError.hidden = true;
    nodes.editOwnerLocationError.textContent = '';
    updateOwnerLocationPreview();
    nodes.editOwnerLocationModal.hidden = false;
    nodes.editOwnerLocationSelect.focus();
  }

  function closeOwnerLocation() {
    if (!nodes.editOwnerLocationModal) return;
    nodes.editOwnerLocationModal.hidden = true;
    state.editingOwnerLocationOwnerId = null;
  }

  async function saveOwnerLocation(event) {
    event.preventDefault();
    if (!state.editingOwnerLocationOwnerId) return;
    nodes.editOwnerLocationError.hidden = true;
    var selected = nodes.editOwnerLocationSelect.value || null;
    nodes.editOwnerLocationSave.disabled = true;
    try {
      var result = await api(
        'PATCH',
        '/owners/' + encodeURIComponent(state.editingOwnerLocationOwnerId),
        { locationId: selected }
      );
      var updatedOwner = result && result.owner ? result.owner : null;
      closeOwnerLocation();
      toast('Owner location updated');
      if (updatedOwner) updateOwnerCard(updatedOwner);
      await loadOwners();
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showOwnerLocationError(error.message);
      }
    } finally {
      nodes.editOwnerLocationSave.disabled = false;
    }
  }

  async function ownerAction(id, action, card) {
    if (action === 'edit-months') {
      openEditMonths(id);
      return;
    }
    if (action === 'edit-location-owner') {
      openOwnerLocation(id);
      return;
    }
    var buttons = card.querySelectorAll('button');
    for (var i = 0; i < buttons.length; i += 1) buttons[i].disabled = true;
    try {
      var result = null;
      if (action === 'suspend') {
        await api('PATCH', '/owners/' + encodeURIComponent(id), {
          status: 'suspended',
        });
        toast('Account suspended');
      } else if (action === 'activate') {
        await api('PATCH', '/owners/' + encodeURIComponent(id), {
          status: 'active',
        });
        toast('Account activated');
      } else if (action === 'extend-monthly' || action === 'extend-yearly') {
        var plan = action === 'extend-monthly' ? 'monthly' : 'yearly';
        result = await api('POST', '/owners/' + encodeURIComponent(id) + '/extend', {
          plan: plan,
        });
        toast('Subscription extended (' + planText(plan, plan === 'yearly' ? 12 : 1) + ')');
      } else if (action === 'extend-custom') {
        var answer = window.prompt('Extend by how many months? (1-120)', '2');
        if (answer === null) {
          for (var k = 0; k < buttons.length; k += 1) buttons[k].disabled = false;
          return;
        }
        var months = parseInt(answer, 10);
        if (!months || months < 1 || months > 120) {
          window.alert('Enter a number of months between 1 and 120.');
          for (var m = 0; m < buttons.length; m += 1) buttons[m].disabled = false;
          return;
        }
        result = await api('POST', '/owners/' + encodeURIComponent(id) + '/extend', {
          durationMonths: months,
          plan: 'custom-' + months + 'm',
        });
        toast('Subscription extended (' + planDurationText(months) + ')');
      }
      if (result && result.owner) updateOwnerCard(result.owner);
      await loadOwners();
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        toast(error.message);
        for (var j = 0; j < buttons.length; j += 1) buttons[j].disabled = false;
      }
    }
  }

  function paymentCard(payment) {
    var owner = payment.owner || {};
    var pending = payment.status === 'pending' && !!payment.owner;
    return (
      '<article class="card" data-payment-id="' +
      escapeHtml(payment.id) +
      '">' +
      '<div class="card-head">' +
      '<div>' +
      '<p class="card-title">' +
      escapeHtml(owner.ownerName || 'Deleted owner') +
      ' · ' +
      escapeHtml(money(payment.amount)) +
      ' · ' +
      escapeHtml(planText(payment.plan, payment.durationMonths)) +
      '</p>' +
      '<p class="card-sub">' +
      escapeHtml(owner.phone || '') +
      (owner.fieldName ? ' · ' + escapeHtml(owner.fieldName) : '') +
      ' · submitted ' +
      escapeHtml(formatDate(payment.createdAt)) +
      '</p>' +
      '</div>' +
      '<span class="badge ' +
      escapeHtml(payment.status) +
      '">' +
      escapeHtml(payment.status) +
      '</span>' +
      '</div>' +
      '<div class="meta-grid">' +
      '<div><span>Location</span>' +
      escapeHtml(ownerLocationText(owner)) +
      '</div>' +
      '<div><span>Method</span>' +
      escapeHtml(payment.method) +
      '</div>' +
      '<div><span>Transfer account name</span>' +
      escapeHtml(payment.senderName || '—') +
      '</div>' +
      '<div><span>Sender phone</span>' +
      escapeHtml(payment.senderPhone) +
      '</div>' +
      '<div><span>Reference</span>' +
      escapeHtml(payment.reference || '—') +
      '</div>' +
      '<div><span>Note</span>' +
      escapeHtml(payment.note || '—') +
      '</div>' +
      (payment.reviewNote
        ? '<div><span>Review note</span>' +
          escapeHtml(payment.reviewNote) +
          '</div>'
        : '') +
      (payment.reviewedAt
        ? '<div><span>Reviewed</span>' +
          escapeHtml(formatDate(payment.reviewedAt)) +
          '</div>'
        : '') +
      (payment.deletedByOwnerAt
        ? '<div><span>Deleted by owner</span>' +
          escapeHtml(formatDate(payment.deletedByOwnerAt)) +
          '</div>'
        : '') +
      '</div>' +
      (pending
        ? '<div class="actions">' +
          '<input type="text" data-role="review-note" maxlength="500" placeholder="Review note (optional)" />' +
          '<button class="btn primary" data-action="approve" type="button">Approve &amp; extend</button>' +
          '<button class="btn danger" data-action="reject" type="button">Reject</button>' +
          '</div>'
        : !payment.owner
          ? '<p class="muted small-text">Owner account was deleted; this payment record is kept for audit.</p>'
          : '') +
      '</article>'
    );
  }

  function renderPayments() {
    var data = state.payments;
    if (!data.items.length) {
      nodes.paymentsList.innerHTML = '<p class="empty">No payments found.</p>';
    } else {
      nodes.paymentsList.innerHTML = data.items.map(paymentCard).join('');
    }
    var pages = Math.max(1, Math.ceil(data.total / data.limit));
    nodes.paymentPage.textContent =
      'Page ' + data.page + ' of ' + pages + ' · ' + data.total + ' payments';
    nodes.paymentPrev.disabled = data.page <= 1;
    nodes.paymentNext.disabled = data.page >= pages;
  }

  async function loadPayments() {
    showError(nodes.paymentError, '');
    try {
      var params = new URLSearchParams();
      params.set('page', String(state.payments.page));
      params.set('limit', String(state.payments.limit));
      if (nodes.paymentStatus.value) {
        params.set('status', nodes.paymentStatus.value);
      }
      var data = await api('GET', '/payments?' + params.toString());
      state.payments.items = data.items || [];
      state.payments.total = data.total || 0;
      renderPayments();
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showError(nodes.paymentError, error.message);
      }
    }
  }

  async function reviewPayment(id, approve, card) {
    var noteInput = card.querySelector('[data-role="review-note"]');
    var note = noteInput ? noteInput.value.trim() : '';
    if (!approve && !note) {
      var ok = window.confirm('Reject this payment without a note?');
      if (!ok) return;
    }
    var buttons = card.querySelectorAll('button');
    for (var i = 0; i < buttons.length; i += 1) buttons[i].disabled = true;
    try {
      await api(
        'POST',
        '/payments/' + encodeURIComponent(id) + (approve ? '/approve' : '/reject'),
        { reviewNote: note || null }
      );
      toast(approve ? 'Payment approved' : 'Payment rejected');
      await loadPayments();
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        toast(error.message);
        for (var j = 0; j < buttons.length; j += 1) buttons[j].disabled = false;
      }
    }
  }

  function updateSupportBadge(count) {
    if (!nodes.supportTabBadge) return;
    var value = Number(count) || 0;
    nodes.supportTabBadge.textContent = value > 99 ? '99+' : String(value);
    nodes.supportTabBadge.hidden = value <= 0;
  }

  async function refreshSupportUnread() {
    if (!state.token) return;
    try {
      var data = await api('GET', '/support/unread');
      updateSupportBadge(data && data.unread);
    } catch (_) {
      // Unread polling is best-effort.
    }
  }

  function renderSupportThreads() {
    if (!nodes.supportThreads) return;
    var items = state.support.items || [];
    if (nodes.supportEmpty) {
      nodes.supportEmpty.hidden = items.length > 0 || !!state.support.activeOwnerId;
    }
    nodes.supportThreads.innerHTML = items
      .map(function (item) {
        var owner = item.owner || {};
        var title =
          (owner.ownerName || 'Owner') +
          (owner.fieldName ? ' · ' + owner.fieldName : '');
        var unread =
          item.unread > 0
            ? '<span class="badge rejected">' + item.unread + '</span>'
            : '';
        var active = state.support.activeOwnerId === item.ownerId;
        return (
          '<button class="thread-card' +
          (active ? ' active' : '') +
          '" type="button" data-thread-owner="' +
          escapeHtml(item.ownerId) +
          '">' +
          '<div class="thread-card-top"><strong>' +
          escapeHtml(title) +
          '</strong>' +
          unread +
          '</div>' +
          '<p class="muted small-text">' +
          escapeHtml(owner.phone || '') +
          ' · ' +
          escapeHtml(formatDate(item.lastAt)) +
          '</p>' +
          '<p class="thread-preview">' +
          (item.lastSender === 'admin' ? 'You: ' : '') +
          escapeHtml(item.lastMessage || '') +
          '</p>' +
          '</button>'
        );
      })
      .join('');
  }

  async function loadSupportThreads(quiet) {
    if (!nodes.supportThreads) return;
    if (!quiet) showError(nodes.supportError, '');
    try {
      var data = await api('GET', '/support/threads?page=1&limit=50');
      state.support.items = (data && data.items) || [];
      updateSupportBadge(data && data.unreadTotal);
      renderSupportThreads();
    } catch (error) {
      if (!quiet && error.message !== 'Unauthorized') {
        showError(nodes.supportError, error.message);
      }
    }
  }

  function renderSupportMessages(forceScroll) {
    var messages = state.support.messages || [];
    var container = nodes.supportMessages;
    if (!container) return;
    var nearBottom =
      container.scrollHeight - container.scrollTop - container.clientHeight < 80;
    container.innerHTML = messages
      .map(function (message) {
        var isAdmin = message.sender === 'admin';
        return (
          '<div class="support-bubble' +
          (isAdmin ? ' admin' : '') +
          '">' +
          '<p>' +
          escapeHtml(message.body) +
          '</p>' +
          '<time>' +
          escapeHtml(
            (isAdmin ? 'Admin · ' : 'Owner · ') + formatDate(message.createdAt)
          ) +
          '</time>' +
          '</div>'
        );
      })
      .join('');
    if (forceScroll || nearBottom) {
      container.scrollTop = container.scrollHeight;
    }
  }

  async function loadSupportMessages(ownerId, forceScroll) {
    if (!ownerId) return;
    try {
      var data = await api(
        'GET',
        '/support/threads/' + encodeURIComponent(ownerId) + '/messages'
      );
      if (state.support.activeOwnerId !== ownerId) return;
      state.support.activeOwner = data.owner || null;
      var nextMessages = (data && data.items) || [];
      var previousCount = (state.support.messages || []).length;
      state.support.messages = nextMessages;
      if (nodes.supportThread) nodes.supportThread.hidden = false;
      if (nodes.supportEmpty) nodes.supportEmpty.hidden = true;
      if (nodes.supportThreadTitle) {
        var owner = state.support.activeOwner || {};
        nodes.supportThreadTitle.textContent =
          (owner.ownerName || 'Owner') +
          (owner.fieldName ? ' · ' + owner.fieldName : '');
      }
      if (nodes.supportThreadSubtitle) {
        var ownerInfo = state.support.activeOwner || {};
        nodes.supportThreadSubtitle.textContent =
          (ownerInfo.phone || '') +
          (ownerInfo.location && ownerInfo.location.region
            ? ' · ' +
              ownerInfo.location.region +
              ' · ' +
              ownerInfo.location.township
            : ownerInfo.location === null
              ? ' · Location not set'
              : '');
      }
      renderSupportMessages(forceScroll || nextMessages.length > previousCount);
      showError(nodes.supportReplyError, '');
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showError(nodes.supportError, error.message);
      }
    }
  }

  async function openSupportThread(ownerId) {
    if (!ownerId) return;
    state.support.activeOwnerId = ownerId;
    state.support.activeOwner = null;
    state.support.messages = [];
    if (nodes.supportThread) nodes.supportThread.hidden = false;
    if (nodes.supportEmpty) nodes.supportEmpty.hidden = true;
    if (nodes.supportThreadTitle) nodes.supportThreadTitle.textContent = 'Loading…';
    if (nodes.supportThreadSubtitle) nodes.supportThreadSubtitle.textContent = '';
    if (nodes.supportMessages) nodes.supportMessages.innerHTML = '';
    renderSupportThreads();
    await loadSupportMessages(ownerId, true);
    await refreshSupportUnread();
    await loadSupportThreads(true);
  }

  function closeSupportThread() {
    state.support.activeOwnerId = null;
    state.support.activeOwner = null;
    state.support.messages = [];
    if (nodes.supportThread) nodes.supportThread.hidden = true;
    renderSupportThreads();
    if (nodes.supportEmpty) {
      nodes.supportEmpty.hidden = (state.support.items || []).length > 0;
    }
  }

  async function sendSupportReply(event) {
    event.preventDefault();
    var ownerId = state.support.activeOwnerId;
    if (!ownerId || state.support.replying) return;
    var body = nodes.supportReplyInput.value.trim();
    if (!body) return;
    showError(nodes.supportReplyError, '');
    state.support.replying = true;
    nodes.supportReplySend.disabled = true;
    try {
      await api(
        'POST',
        '/support/threads/' + encodeURIComponent(ownerId) + '/messages',
        { body: body }
      );
      nodes.supportReplyInput.value = '';
      await loadSupportMessages(ownerId, true);
      await loadSupportThreads(true);
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showError(nodes.supportReplyError, error.message);
      }
    } finally {
      state.support.replying = false;
      nodes.supportReplySend.disabled = false;
    }
  }

  function startSupportPolling() {
    stopSupportPolling();
    refreshSupportUnread();
    supportPollTimer = window.setInterval(function () {
      if (!state.token) return;
      refreshSupportUnread();
      if (state.tab === 'support') {
        loadSupportThreads(true);
        if (state.support.activeOwnerId) {
          loadSupportMessages(state.support.activeOwnerId, false);
        }
      }
    }, 30000);
  }

  function stopSupportPolling() {
    if (supportPollTimer) {
      window.clearInterval(supportPollTimer);
      supportPollTimer = null;
    }
  }

  var SETTINGS_FIELDS = [
    'adminContactPhone',
    'adminTelegramUrl',
    'adminContactNote',
    'kbzpayName',
    'kbzpayPhone',
    'wavepayName',
    'wavepayPhone',
    'bankName',
    'bankAccountName',
    'bankAccountNumber',
    'instructions',
  ];

  function normalizeLocations(data) {
    var locations = Array.isArray(data && data.locations) ? data.locations : [];
    return locations
      .map(function (location) {
        return {
          id: location.id || '',
          region: location.region || '',
          township: location.township || '',
          monthlyPrice: Number(location.monthlyPrice || 0),
        };
      })
      .filter(function (location) {
        return location.id && location.region && location.township;
      })
      .sort(function (left, right) {
        return (
          left.region.localeCompare(right.region) ||
          left.township.localeCompare(right.township)
        );
      });
  }

  function renderLocations() {
    if (!nodes.locationsList) return;
    if (!state.locations.length) {
      nodes.locationsList.innerHTML =
        '<p class="muted small-text">No locations yet. Add a region/state and township.</p>';
      return;
    }
    var groups = {};
    state.locations.forEach(function (location, index) {
      if (!groups[location.region]) groups[location.region] = [];
      groups[location.region].push({ location: location, index: index });
    });
    nodes.locationsList.innerHTML = Object.keys(groups)
      .sort()
      .map(function (region) {
        return (
          '<div class="location-group">' +
          '<h4 class="location-region">' +
          escapeHtml(region) +
          '</h4>' +
          groups[region]
            .map(function (item) {
              var location = item.location;
              var index = item.index;
              var fee = Number(location.monthlyPrice) || 0;
              return (
                '<div class="plan-row" data-location-index="' +
                index +
                '">' +
                '<div class="plan-summary">' +
                '<strong>' +
                escapeHtml(location.township) +
                '</strong>' +
                (fee > 0
                  ? '<span class="badge neutral">' +
                    escapeHtml(money(fee)) +
                    '/month</span>'
                  : '<span class="badge trial">Fee not set — payments blocked</span>') +
                '</div>' +
                '<div class="plan-actions">' +
                '<button class="btn small" type="button" data-edit-location="' +
                index +
                '">Edit</button>' +
                '<button class="btn danger small" type="button" data-remove-location="' +
                index +
                '">Delete</button>' +
                '</div>' +
                '</div>'
              );
            })
            .join('') +
          '</div>'
        );
      })
      .join('');
  }

  function validateLocations(locations) {
    var seenPlaces = {};
    var payload = [];
    for (var i = 0; i < locations.length; i += 1) {
      var region = String(locations[i].region || '').trim();
      var township = String(locations[i].township || '').trim();
      var price = parseInt(locations[i].monthlyPrice, 10);
      if (Number.isNaN(price)) price = 0;
      if (!region) {
        throw new Error('Region / State is required.');
      }
      if (!township) {
        throw new Error('Township is required.');
      }
      if (price < 0 || price > 100000000) {
        throw new Error('Monthly fee must be between 0 and 100,000,000 MMK.');
      }
      var key = (region + '::' + township).toLowerCase();
      if (seenPlaces[key]) {
        throw new Error('Location already exists: ' + region + ' · ' + township);
      }
      seenPlaces[key] = true;
      var entry = { region: region, township: township, monthlyPrice: price };
      if (locations[i].id) entry.id = locations[i].id;
      payload.push(entry);
    }
    return payload;
  }

  async function persistLocations(locations, successMessage) {
    var saved = await api('PUT', '/platform-settings', {
      locations: validateLocations(locations),
    });
    state.locations = normalizeLocations(saved);
    state.locationsLoaded = true;
    renderLocations();
    populateOwnerLocationFilter();
    nodes.settingsSaved.hidden = false;
    if (successMessage) toast(successMessage);
  }

  function openEditLocation(index) {
    if (!nodes.editLocationModal) return;
    var location = null;
    if (index !== null && index !== undefined) {
      location = state.locations[index];
      if (!location) return;
    }
    state.editingLocationIndex = location ? index : null;
    state.editingLocationIsNew = !location;
    if (nodes.editLocationTitle) {
      nodes.editLocationTitle.textContent = location
        ? 'Edit location'
        : 'Add location';
    }
    nodes.editLocationSubtitle.textContent = location
      ? (location.region || '') +
        ' · ' +
        (location.township || '') +
        ' · ' +
        locationFee(location)
      : 'New region/state + township pricing location';
    nodes.editLocationRegion.value = location ? location.region : '';
    nodes.editLocationTownship.value = location ? location.township : '';
    nodes.editLocationPrice.value = location
      ? String(Number(location.monthlyPrice) || 0)
      : '0';
    nodes.editLocationError.hidden = true;
    nodes.editLocationError.textContent = '';
    nodes.editLocationModal.hidden = false;
    nodes.editLocationRegion.focus();
  }

  function closeEditLocation() {
    if (!nodes.editLocationModal) return;
    nodes.editLocationModal.hidden = true;
    state.editingLocationIndex = null;
    state.editingLocationIsNew = false;
  }

  function showEditLocationError(message) {
    nodes.editLocationError.textContent = message;
    nodes.editLocationError.hidden = false;
  }

  async function saveEditLocation(event) {
    event.preventDefault();
    nodes.editLocationError.hidden = true;
    var region = nodes.editLocationRegion.value.trim();
    var township = nodes.editLocationTownship.value.trim();
    var rawPrice = nodes.editLocationPrice.value.trim();
    var price = rawPrice === '' ? 0 : parseInt(rawPrice, 10);
    if (!region) {
      showEditLocationError('Region / State is required.');
      return;
    }
    if (!township) {
      showEditLocationError('Township is required.');
      return;
    }
    if (Number.isNaN(price) || price < 0 || price > 100000000) {
      showEditLocationError('Enter a monthly fee between 0 and 100,000,000 MMK.');
      return;
    }
    var index = state.editingLocationIndex;
    var isNew = state.editingLocationIsNew || index === null;
    var candidate = state.locations.slice();
    var existingId = !isNew && state.locations[index] ? state.locations[index].id : '';
    var updated = {
      id: existingId,
      region: region,
      township: township,
      monthlyPrice: price,
    };
    if (isNew) candidate.push(updated);
    else candidate[index] = updated;
    nodes.editLocationSave.disabled = true;
    try {
      await persistLocations(candidate, isNew ? 'Location added' : 'Location updated');
      closeEditLocation();
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showEditLocationError(error.message);
      }
    } finally {
      nodes.editLocationSave.disabled = false;
    }
  }

  async function removeLocation(index) {
    var location = state.locations[index];
    if (!location) return;
    if (
      !window.confirm(
        'Delete ' +
          location.region +
          ' · ' +
          location.township +
          '? Owners assigned to this location will become unassigned and cannot submit payments until reassigned.'
      )
    ) {
      return;
    }
    var remaining = state.locations.filter(function (_location, locationIndex) {
      return locationIndex !== index;
    });
    try {
      await persistLocations(remaining, 'Location deleted');
    } catch (error) {
      if (error.message !== 'Unauthorized') toast(error.message);
    }
  }

  function addLocation() {
    openEditLocation(null);
  }

  async function loadLocations() {
    try {
      var data = await api('GET', '/platform-settings');
      state.locations = normalizeLocations(data);
      state.locationsLoaded = true;
      populateOwnerLocationFilter();
    } catch (_) {
      state.locationsLoaded = true;
    }
  }

  async function loadPlatformSettings() {
    showError(nodes.settingsError, '');
    nodes.settingsSaved.hidden = true;
    try {
      var data = await api('GET', '/platform-settings');
      SETTINGS_FIELDS.forEach(function (field) {
        var input = document.getElementById(field);
        if (input) input.value = data[field] == null ? '' : data[field];
      });
      state.locations = normalizeLocations(data);
      state.locationsLoaded = true;
      renderLocations();
      populateOwnerLocationFilter();
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showError(nodes.settingsError, error.message);
      }
    }
  }

  async function savePlatformSettings(event) {
    event.preventDefault();
    showError(nodes.settingsError, '');
    nodes.settingsSaved.hidden = true;

    var payload = {
      adminContactPhone: document.getElementById('adminContactPhone').value.trim(),
      adminTelegramUrl: document.getElementById('adminTelegramUrl').value.trim(),
      adminContactNote: document.getElementById('adminContactNote').value.trim(),
      kbzpayName: document.getElementById('kbzpayName').value.trim(),
      kbzpayPhone: document.getElementById('kbzpayPhone').value.trim(),
      wavepayName: document.getElementById('wavepayName').value.trim(),
      wavepayPhone: document.getElementById('wavepayPhone').value.trim(),
      bankName: document.getElementById('bankName').value.trim(),
      bankAccountName: document.getElementById('bankAccountName').value.trim(),
      bankAccountNumber: document.getElementById('bankAccountNumber').value.trim(),
      instructions: document.getElementById('instructions').value.trim(),
    };
    var button = nodes.settingsForm.querySelector('button[type="submit"]');
    button.disabled = true;
    try {
      var saved = await api('PUT', '/platform-settings', payload);
      state.locations = normalizeLocations(saved);
      renderLocations();
      populateOwnerLocationFilter();
      nodes.settingsSaved.hidden = false;
      toast('Platform settings saved');
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showError(nodes.settingsError, error.message);
      }
    } finally {
      button.disabled = false;
    }
  }

  nodes.loginForm.addEventListener('submit', async function (event) {
    event.preventDefault();
    showError(nodes.loginError, '');
    var button = nodes.loginForm.querySelector('button[type="submit"]');
    button.disabled = true;
    try {
      var data = await api('POST', '/login', {
        username: nodes.loginUsername.value.trim(),
        password: nodes.loginPassword.value,
      });
      state.token = data.token;
      saveToken(data.token);
      nodes.loginPassword.value = '';
      showApp();
      loadLocations().then(function () {
        if (state.tab === 'owners') renderOwners();
      });
      startSupportPolling();
      switchTab('owners');
    } catch (error) {
      showError(nodes.loginError, error.message);
    } finally {
      button.disabled = false;
    }
  });

  nodes.logout.addEventListener('click', async function () {
    try {
      await api('POST', '/logout');
    } catch (_) {
      // The local session is cleared either way.
    }
    signOut('');
  });

  for (var i = 0; i < nodes.tabs.length; i += 1) {
    nodes.tabs[i].addEventListener('click', function (event) {
      switchTab(event.currentTarget.getAttribute('data-tab'));
    });
  }

  nodes.ownerRefresh.addEventListener('click', function () {
    state.owners.page = 1;
    loadOwners();
  });
  nodes.ownerSearch.addEventListener('keydown', function (event) {
    if (event.key === 'Enter') {
      event.preventDefault();
      state.owners.page = 1;
      loadOwners();
    }
  });
  nodes.ownerStatus.addEventListener('change', function () {
    state.owners.page = 1;
    loadOwners();
  });
  nodes.ownerAccess.addEventListener('change', function () {
    state.owners.page = 1;
    loadOwners();
  });
  if (nodes.ownerPlan) {
    nodes.ownerPlan.addEventListener('change', function () {
      state.owners.page = 1;
      loadOwners();
    });
  }
  if (nodes.ownerLocation) {
    nodes.ownerLocation.addEventListener('change', function () {
      state.owners.page = 1;
      loadOwners();
    });
  }
  nodes.ownerPrev.addEventListener('click', function () {
    if (state.owners.page > 1) {
      state.owners.page -= 1;
      loadOwners();
    }
  });
  nodes.ownerNext.addEventListener('click', function () {
    state.owners.page += 1;
    loadOwners();
  });

  nodes.ownersList.addEventListener('click', function (event) {
    var button = event.target.closest('button[data-action]');
    if (!button) return;
    var card = button.closest('[data-owner-id]');
    if (!card) return;
    ownerAction(
      card.getAttribute('data-owner-id'),
      button.getAttribute('data-action'),
      card
    );
  });

  nodes.paymentStatus.addEventListener('change', function () {
    state.payments.page = 1;
    loadPayments();
  });
  nodes.paymentRefresh.addEventListener('click', function () {
    loadPayments();
  });
  nodes.paymentPrev.addEventListener('click', function () {
    if (state.payments.page > 1) {
      state.payments.page -= 1;
      loadPayments();
    }
  });
  nodes.paymentNext.addEventListener('click', function () {
    state.payments.page += 1;
    loadPayments();
  });
  nodes.paymentsList.addEventListener('click', function (event) {
    var button = event.target.closest('button[data-action]');
    if (!button) return;
    var card = button.closest('[data-payment-id]');
    if (!card) return;
    reviewPayment(
      card.getAttribute('data-payment-id'),
      button.getAttribute('data-action') === 'approve',
      card
    );
  });

  nodes.settingsForm.addEventListener('submit', savePlatformSettings);

  if (nodes.supportRefresh) {
    nodes.supportRefresh.addEventListener('click', function () {
      loadSupportThreads();
      refreshSupportUnread();
      if (state.support.activeOwnerId) {
        loadSupportMessages(state.support.activeOwnerId, false);
      }
    });
  }
  if (nodes.supportThreads) {
    nodes.supportThreads.addEventListener('click', function (event) {
      var card = event.target.closest('[data-thread-owner]');
      if (!card) return;
      openSupportThread(card.getAttribute('data-thread-owner'));
    });
  }
  if (nodes.supportThreadClose) {
    nodes.supportThreadClose.addEventListener('click', closeSupportThread);
  }
  if (nodes.supportReplyForm) {
    nodes.supportReplyForm.addEventListener('submit', sendSupportReply);
  }

  if (nodes.editMonthsForm) {
    nodes.editMonthsForm.addEventListener('submit', saveEditMonths);
  }
  if (nodes.editMonthsCancel) {
    nodes.editMonthsCancel.addEventListener('click', closeEditMonths);
  }
  if (nodes.editMonthsInput) {
    nodes.editMonthsInput.addEventListener('input', function () {
      setExpiryFromMonths();
    });
  }
  if (nodes.editExpiryInput) {
    nodes.editExpiryInput.addEventListener('input', function () {
      syncMonthsFromExpiry();
    });
  }
  if (nodes.editMonthsFromToday) {
    nodes.editMonthsFromToday.addEventListener('click', function () {
      setExpiryFromMonths();
    });
  }
  if (nodes.deleteOwnerStart) {
    nodes.deleteOwnerStart.addEventListener('click', armDeleteOwner);
  }
  if (nodes.deleteOwnerCancel) {
    nodes.deleteOwnerCancel.addEventListener('click', function () {
      if (nodes.deleteOwnerConfirmBox) nodes.deleteOwnerConfirmBox.hidden = true;
    });
  }
  if (nodes.deleteOwnerConfirm) {
    nodes.deleteOwnerConfirm.addEventListener('click', deleteOwner);
  }
  if (nodes.editMonthsModal) {
    nodes.editMonthsModal.addEventListener('click', function (event) {
      if (event.target === nodes.editMonthsModal) closeEditMonths();
    });
  }
  if (nodes.editLocationForm) {
    nodes.editLocationForm.addEventListener('submit', saveEditLocation);
  }
  if (nodes.editLocationCancel) {
    nodes.editLocationCancel.addEventListener('click', closeEditLocation);
  }
  if (nodes.editLocationModal) {
    nodes.editLocationModal.addEventListener('click', function (event) {
      if (event.target === nodes.editLocationModal) closeEditLocation();
    });
  }
  if (nodes.editOwnerLocationForm) {
    nodes.editOwnerLocationForm.addEventListener('submit', saveOwnerLocation);
  }
  if (nodes.editOwnerLocationCancel) {
    nodes.editOwnerLocationCancel.addEventListener('click', closeOwnerLocation);
  }
  if (nodes.editOwnerLocationSelect) {
    nodes.editOwnerLocationSelect.addEventListener('change', updateOwnerLocationPreview);
  }
  if (nodes.editOwnerLocationModal) {
    nodes.editOwnerLocationModal.addEventListener('click', function (event) {
      if (event.target === nodes.editOwnerLocationModal) closeOwnerLocation();
    });
  }
  document.addEventListener('keydown', function (event) {
    if (event.key !== 'Escape') return;
    if (nodes.editLocationModal && !nodes.editLocationModal.hidden) {
      closeEditLocation();
      return;
    }
    if (nodes.editOwnerLocationModal && !nodes.editOwnerLocationModal.hidden) {
      closeOwnerLocation();
      return;
    }
    if (nodes.editMonthsModal && !nodes.editMonthsModal.hidden) {
      closeEditMonths();
    }
  });

  if (nodes.loginThemeToggle) {
    nodes.loginThemeToggle.addEventListener('click', toggleTheme);
  }
  if (nodes.appThemeToggle) {
    nodes.appThemeToggle.addEventListener('click', toggleTheme);
  }
  updateThemeButtons();

  if (nodes.addLocation) {
    nodes.addLocation.addEventListener('click', addLocation);
  }
  if (nodes.locationsList) {
    nodes.locationsList.addEventListener('click', function (event) {
      var editButton = event.target.closest('[data-edit-location]');
      if (editButton) {
        var editIndex = parseInt(editButton.getAttribute('data-edit-location'), 10);
        if (!Number.isNaN(editIndex)) openEditLocation(editIndex);
        return;
      }
      var removeButton = event.target.closest('[data-remove-location]');
      if (!removeButton) return;
      var removeIndex = parseInt(
        removeButton.getAttribute('data-remove-location'),
        10
      );
      if (Number.isNaN(removeIndex)) return;
      removeLocation(removeIndex);
    });
  }

  state.token = loadToken();
  if (state.token) {
    showApp();
    loadLocations().then(function () {
      if (state.tab === 'owners') renderOwners();
    });
    startSupportPolling();
    switchTab('owners');
  } else {
    showLogin();
  }
})();
