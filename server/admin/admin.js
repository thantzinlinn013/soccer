(function () {
  'use strict';

  var API = '/api/v1/admin';
  var TOKEN_KEY = 'sfl.admin.token';

  var state = {
    token: null,
    tab: 'owners',
    owners: { page: 1, limit: 20, total: 0, items: [] },
    payments: { page: 1, limit: 20, total: 0, items: [] },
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

  function ownerCard(owner) {
    var suspended = owner.status === 'suspended';
    var publicPath = '/schedule/' + encodeURIComponent(owner.publicId);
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
      '<div>' +
      accessBadge(owner.access) +
      ' <span class="badge ' +
      (owner.plan === 'trial' ? 'trial' : 'neutral') +
      '">' +
      escapeHtml(owner.plan) +
      '</span>' +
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
      '</div>' +
      '<div class="actions">' +
      (suspended
        ? '<button class="btn" data-action="activate" type="button">Activate</button>'
        : '<button class="btn danger" data-action="suspend" type="button">Suspend</button>') +
      '<button class="btn" data-action="extend-monthly" type="button">Extend 30 days</button>' +
      '<button class="btn" data-action="extend-yearly" type="button">Extend 365 days</button>' +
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
    } catch (error) {
      if (error.message !== 'Unauthorized') {
        showError(nodes.ownerError, error.message);
      }
    }
  }

  async function ownerAction(id, action, card) {
    var buttons = card.querySelectorAll('button');
    for (var i = 0; i < buttons.length; i += 1) buttons[i].disabled = true;
    try {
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
        await api('POST', '/owners/' + encodeURIComponent(id) + '/extend', {
          plan: plan,
        });
        toast('Subscription extended (' + plan + ')');
      }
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
    var pending = payment.status === 'pending';
    return (
      '<article class="card" data-payment-id="' +
      escapeHtml(payment.id) +
      '">' +
      '<div class="card-head">' +
      '<div>' +
      '<p class="card-title">' +
      escapeHtml(owner.ownerName || 'Unknown owner') +
      ' · ' +
      escapeHtml(money(payment.amount)) +
      ' · ' +
      escapeHtml(payment.plan) +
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
      '</div>' +
      (pending
        ? '<div class="actions">' +
          '<input type="text" data-role="review-note" maxlength="500" placeholder="Review note (optional)" />' +
          '<button class="btn primary" data-action="approve" type="button">Approve &amp; extend</button>' +
          '<button class="btn danger" data-action="reject" type="button">Reject</button>' +
          '</div>'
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
    'monthlyPrice',
    'yearlyPrice',
    'kbzpayName',
    'kbzpayPhone',
    'wavepayName',
    'wavepayPhone',
    'bankName',
    'bankAccountName',
    'bankAccountNumber',
    'instructions',
  ];

  async function loadPlatformSettings() {
    showError(nodes.settingsError, '');
    nodes.settingsSaved.hidden = true;
    try {
      var data = await api('GET', '/platform-settings');
      SETTINGS_FIELDS.forEach(function (field) {
        var input = document.getElementById(field);
        if (input) input.value = data[field] == null ? '' : data[field];
      });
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
      monthlyPrice: Math.max(0, parseInt(document.getElementById('monthlyPrice').value || '0', 10) || 0),
      yearlyPrice: Math.max(0, parseInt(document.getElementById('yearlyPrice').value || '0', 10) || 0),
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
      await api('PUT', '/platform-settings', payload);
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
    ownerAction(card.getAttribute('data-owner-id'), button.getAttribute('data-action'), card);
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

  state.token = loadToken();
  if (state.token) {
    showApp();
    switchTab('owners');
  } else {
    showLogin();
  }
})();
