(function () {
  'use strict';

  var API = '/api/v1/admin';
  var TOKEN_KEY = 'sfl.admin.token';

  var THEME_KEY = 'sfl.admin.theme';

  var state = {
    token: null,
    tab: 'owners',
    plans: [],
    plansLoaded: false,
    owners: { page: 1, limit: 20, total: 0, items: [] },
    payments: { page: 1, limit: 20, total: 0, items: [] },
    editingOwnerId: null,
    editingPlanIndex: null,
    editingPlanIsNew: false,
    editingPlanMonths: 1,
  };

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
    ownerRefresh: document.getElementById('owner-refresh'),
    ownerError: document.getElementById('owner-error'),
    statsGrid: document.getElementById('stats-grid'),
    dataStatsGrid: document.getElementById('data-stats-grid'),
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
    plansList: document.getElementById('plans-list'),
    addCustomPlan: document.getElementById('add-custom-plan'),
    addPlanButtons: document.querySelectorAll('[data-add-plan]'),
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
    editPlanModal: document.getElementById('edit-plan-modal'),
    editPlanTitle: document.getElementById('edit-plan-title'),
    editPlanSubtitle: document.getElementById('edit-plan-subtitle'),
    editPlanForm: document.getElementById('edit-plan-form'),
    editPlanMonths: document.getElementById('edit-plan-months'),
    editPlanPrice: document.getElementById('edit-plan-price'),
    editPlanError: document.getElementById('edit-plan-error'),
    editPlanCancel: document.getElementById('edit-plan-cancel'),
    editPlanSave: document.getElementById('edit-plan-save'),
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
    var data = (stats && stats.data) || {};
    if (nodes.statsGrid) {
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
        ) +
        statCard(
          'Trial / Paid',
          String(owners.trial || 0) + ' / ' + String(owners.paid || 0),
          'Accounts by plan type',
          ''
        );
    }
    if (nodes.dataStatsGrid) {
      nodes.dataStatsGrid.innerHTML =
        statCard('Bookings', String(data.bookings || 0), '', '') +
        statCard('Expenses', String(data.expenses || 0), '', '') +
        statCard('Online requests', String(data.onlineBookings || 0), '', '') +
        statCard('Pending payments', String(data.pendingPayments || 0), '', '');
    }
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
    var counts = owner.counts || {};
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
      '<div><span>Data</span>' +
      escapeHtml(String(counts.bookings || 0)) +
      ' bookings · ' +
      escapeHtml(String(counts.expenses || 0)) +
      ' expenses · ' +
      escapeHtml(String(counts.onlineBookings || 0)) +
      ' online' +
      '</div>' +
      '</div>' +
      '<div class="actions">' +
      (suspended
        ? '<button class="btn" data-action="activate" type="button">Activate</button>'
        : '<button class="btn danger" data-action="suspend" type="button">Suspend</button>') +
      (state.plans.length
        ? state.plans
            .map(function (plan) {
              return (
                '<button class="btn" data-action="extend-plan" data-plan="' +
                escapeHtml(plan.id) +
                '" type="button">+' +
                escapeHtml(planDurationText(plan.durationMonths)) +
                '</button>'
              );
            })
            .join('') +
          '<button class="btn" data-action="extend-custom" type="button">Custom months…</button>'
        : '<button class="btn" data-action="extend-monthly" type="button">Extend 30 days</button>' +
          '<button class="btn" data-action="extend-yearly" type="button">Extend 365 days</button>') +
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

  async function ownerAction(id, action, card, button) {
    if (action === 'edit-months') {
      openEditMonths(id);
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
      } else if (action === 'extend-plan') {
        var selectedPlan = button ? button.getAttribute('data-plan') : '';
        result = await api('POST', '/owners/' + encodeURIComponent(id) + '/extend', {
          plan: selectedPlan,
        });
        toast('Subscription extended');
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

  var SETTINGS_FIELDS = [
    'kbzpayName',
    'kbzpayPhone',
    'wavepayName',
    'wavepayPhone',
    'bankName',
    'bankAccountName',
    'bankAccountNumber',
    'instructions',
  ];

  function normalizePlans(data) {
    var plans = Array.isArray(data.plans) ? data.plans : [];
    if (!plans.length) {
      plans = [];
      if (Number(data.monthlyPrice) > 0) {
        plans.push({
          id: 'monthly',
          durationMonths: 1,
          price: Number(data.monthlyPrice),
        });
      }
      if (Number(data.yearlyPrice) > 0) {
        plans.push({
          id: 'yearly',
          durationMonths: 12,
          price: Number(data.yearlyPrice),
        });
      }
    }
    return plans
      .map(function (plan) {
        return {
          id: plan.id || '',
          durationMonths: Number(plan.durationMonths || 0),
          price: Number(plan.price || 0),
        };
      })
      .sort(function (left, right) {
        return left.durationMonths - right.durationMonths;
      });
  }

  function renderPlans() {
    if (!state.plans.length) {
      nodes.plansList.innerHTML =
        '<p class="muted small-text">No plans yet. Add a preset duration or a custom one.</p>';
      return;
    }
    nodes.plansList.innerHTML = state.plans
      .map(function (plan, index) {
        return (
          '<div class="plan-row" data-index="' +
          index +
          '">' +
          '<div class="plan-summary">' +
          '<strong>' +
          escapeHtml(planDurationText(plan.durationMonths)) +
          '</strong>' +
          '<span>' +
          escapeHtml(money(plan.price)) +
          '</span>' +
          (Number(plan.durationMonths) === 1
            ? '<span class="muted small-text">1-month rate for custom months</span>'
            : '') +
          '</div>' +
          '<div class="plan-actions">' +
          '<button class="btn small" type="button" data-edit-plan="' +
          index +
          '">Edit</button>' +
          '<button class="btn danger small" type="button" data-remove-plan="' +
          index +
          '">Remove</button>' +
          '</div>' +
          '</div>'
        );
      })
      .join('');
  }

  function validatePlans(plans) {
    var seenMonths = {};
    var payload = [];
    for (var i = 0; i < plans.length; i += 1) {
      var months = parseInt(plans[i].durationMonths, 10) || 0;
      var price = parseInt(plans[i].price, 10) || 0;
      if (months < 1 || months > 120) {
        throw new Error('Plan duration must be between 1 and 120 months.');
      }
      if (price <= 0) {
        throw new Error('Each plan price must be greater than zero.');
      }
      if (seenMonths[months]) {
        throw new Error('A ' + planDurationText(months) + ' plan already exists.');
      }
      seenMonths[months] = true;
      var entry = { durationMonths: months, price: price };
      if (plans[i].id) entry.id = plans[i].id;
      payload.push(entry);
    }
    return payload;
  }

  async function persistPlans(plans, successMessage) {
    var saved = await api('PUT', '/platform-settings', {
      plans: validatePlans(plans),
    });
    state.plans = normalizePlans(saved);
    state.plansLoaded = true;
    renderPlans();
    nodes.settingsSaved.hidden = false;
    if (successMessage) toast(successMessage);
  }

  function availablePlanId(months, plans, skipIndex) {
    var preferred = months === 1 ? 'monthly' : months === 12 ? 'yearly' : '';
    if (!preferred) return '';
    for (var i = 0; i < plans.length; i += 1) {
      if (i !== skipIndex && plans[i].id === preferred) return '';
    }
    return preferred;
  }

  function openEditPlan(index, presetMonths) {
    if (!nodes.editPlanModal) return;
    var plan = null;
    if (index !== null && index !== undefined) {
      plan = state.plans[index];
      if (!plan) return;
    }
    state.editingPlanIndex = plan ? index : null;
    state.editingPlanIsNew = !plan;
    state.editingPlanMonths = plan
      ? Number(plan.durationMonths)
      : Number(presetMonths || 1);
    if (nodes.editPlanTitle) {
      nodes.editPlanTitle.textContent = plan
        ? 'Edit subscription plan'
        : 'Add subscription plan';
    }
    nodes.editPlanSubtitle.textContent = plan
      ? 'Edit ' +
        planDurationText(plan.durationMonths) +
        ' plan · ' +
        money(plan.price)
      : 'New plan · enter months and price';
    nodes.editPlanMonths.value = String(state.editingPlanMonths);
    nodes.editPlanPrice.value =
      plan && Number(plan.price) > 0 ? String(plan.price) : '';
    nodes.editPlanError.hidden = true;
    nodes.editPlanError.textContent = '';
    nodes.editPlanModal.hidden = false;
    if (plan && Number(plan.price) > 0) nodes.editPlanMonths.focus();
    else nodes.editPlanPrice.focus();
  }

  function closeEditPlan() {
    if (!nodes.editPlanModal) return;
    nodes.editPlanModal.hidden = true;
    state.editingPlanIndex = null;
    state.editingPlanIsNew = false;
  }

  function showEditPlanError(message) {
    nodes.editPlanError.textContent = message;
    nodes.editPlanError.hidden = false;
  }

  async function saveEditPlan(event) {
    event.preventDefault();
    nodes.editPlanError.hidden = true;
    var months = parseInt(nodes.editPlanMonths.value, 10);
    if (!months || months < 1 || months > 120) {
      showEditPlanError('Enter a number of months between 1 and 120.');
      return;
    }
    var price = parseInt(nodes.editPlanPrice.value, 10);
    if (!price || price < 1) {
      showEditPlanError('Enter a plan price greater than zero (MMK).');
      return;
    }
    var index = state.editingPlanIndex;
    var isNew = state.editingPlanIsNew || index === null;
    var candidate = state.plans.slice();
    for (var i = 0; i < candidate.length; i += 1) {
      if (i !== index && Number(candidate[i].durationMonths) === months) {
        showEditPlanError(
          'A ' + planDurationText(months) + ' plan already exists.'
        );
        return;
      }
    }
    var id = '';
    if (!isNew && state.plans[index]) {
      var oldPlan = state.plans[index];
      if (Number(oldPlan.durationMonths) === months) id = oldPlan.id || '';
      else id = availablePlanId(months, candidate, index);
    } else {
      id = availablePlanId(months, candidate, -1);
    }
    var updated = { id: id, durationMonths: months, price: price };
    if (isNew) candidate.push(updated);
    else candidate[index] = updated;
    candidate.sort(function (left, right) {
      return left.durationMonths - right.durationMonths;
    });
    nodes.editPlanSave.disabled = true;
    try {
      await persistPlans(candidate, isNew ? 'Plan added' : 'Plan updated');
      closeEditPlan();
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showEditPlanError(error.message);
      }
    } finally {
      nodes.editPlanSave.disabled = false;
    }
  }

  async function removePlan(index) {
    var plan = state.plans[index];
    if (!plan) return;
    if (
      !window.confirm(
        'Remove the ' +
          planDurationText(plan.durationMonths) +
          ' plan (' +
          money(plan.price) +
          ')?'
      )
    ) {
      return;
    }
    var remaining = state.plans.filter(function (_plan, planIndex) {
      return planIndex !== index;
    });
    try {
      await persistPlans(remaining, 'Plan removed');
    } catch (error) {
      if (error.message !== 'Unauthorized') toast(error.message);
    }
  }

  function addPlan(durationMonths) {
    var months = Number(durationMonths);
    if (!months || months < 1 || months > 120) {
      toast('Enter a number of months between 1 and 120');
      return;
    }
    var exists = state.plans.some(function (plan) {
      return Number(plan.durationMonths) === months;
    });
    if (exists) {
      toast('A ' + planDurationText(months) + ' plan already exists');
      return;
    }
    openEditPlan(null, months);
  }

  async function loadPlans() {
    try {
      var data = await api('GET', '/platform-settings');
      state.plans = normalizePlans(data);
      state.plansLoaded = true;
    } catch (_) {
      state.plansLoaded = true;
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
      state.plans = normalizePlans(data);
      state.plansLoaded = true;
      renderPlans();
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

    var plans = [];
    try {
      plans = validatePlans(state.plans);
    } catch (error) {
      showError(nodes.settingsError, error.message);
      return;
    }

    var payload = {
      plans: plans,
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
      state.plans = normalizePlans(saved);
      renderPlans();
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
      loadPlans().then(function () {
        if (state.tab === 'owners') renderOwners();
      });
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
      card,
      button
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
  if (nodes.editPlanForm) {
    nodes.editPlanForm.addEventListener('submit', saveEditPlan);
  }
  if (nodes.editPlanCancel) {
    nodes.editPlanCancel.addEventListener('click', closeEditPlan);
  }
  if (nodes.editPlanModal) {
    nodes.editPlanModal.addEventListener('click', function (event) {
      if (event.target === nodes.editPlanModal) closeEditPlan();
    });
  }
  document.addEventListener('keydown', function (event) {
    if (event.key !== 'Escape') return;
    if (nodes.editPlanModal && !nodes.editPlanModal.hidden) {
      closeEditPlan();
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

  for (var p = 0; p < nodes.addPlanButtons.length; p += 1) {
    nodes.addPlanButtons[p].addEventListener('click', function (event) {
      addPlan(event.currentTarget.getAttribute('data-add-plan'));
    });
  }
  if (nodes.addCustomPlan) {
    nodes.addCustomPlan.addEventListener('click', function () {
      var answer = window.prompt('How many months? (1-120)', '2');
      if (answer === null) return;
      addPlan(parseInt(answer, 10));
    });
  }
  if (nodes.plansList) {
    nodes.plansList.addEventListener('click', function (event) {
      var editButton = event.target.closest('[data-edit-plan]');
      if (editButton) {
        var editIndex = parseInt(editButton.getAttribute('data-edit-plan'), 10);
        if (!Number.isNaN(editIndex)) openEditPlan(editIndex);
        return;
      }
      var removeButton = event.target.closest('[data-remove-plan]');
      if (!removeButton) return;
      var removeIndex = parseInt(
        removeButton.getAttribute('data-remove-plan'),
        10
      );
      if (Number.isNaN(removeIndex)) return;
      removePlan(removeIndex);
    });
  }

  state.token = loadToken();
  if (state.token) {
    showApp();
    loadPlans().then(function () {
      if (state.tab === 'owners') renderOwners();
    });
    switchTab('owners');
  } else {
    showLogin();
  }
})();
