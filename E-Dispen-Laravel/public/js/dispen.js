document.addEventListener('DOMContentLoaded', () => {
  // ==========================================
  // 0. UTILITAS INTI, API LARAVEL & SCROLL MOBILE
  // ==========================================
  let csrfToken = document.querySelector('meta[name="csrf-token"]')?.content || '';

  function syncCsrfToken(token) {
    if (!token) return;
    csrfToken = token;
    const meta = document.querySelector('meta[name="csrf-token"]');
    if (meta) meta.content = token;
  }

  let state = {
    bootstrap: window.__EDISPEN_BOOTSTRAP__ || { authenticated: false, user: null, classes: [], notifications: [], unreadCount: 0, dashboard: null },
    siswaFilter: 'all',
    guruRiwayatFilter: 'all',
    piketFilter: 'waiting',
    piketSearch: '',
    piketRiwayatFilter: 'all',
    activePiketDetailId: null,
    pendingQrScanItem: null,
    waliFilter: 'all',
    waliSearch: '',
    waliStatusFilter: 'all',
    waliStatusSearch: '',
    waliHistoryFilter: 'all',
    waliHistoryMonth: 'all',
    waliHistorySearch: '',
    collapsedCards: new Set()
  };

  function getCategorySvg(category) {
    if (category === 'lomba') {
      return '<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M6 9H4.5a2.5 2.5 0 0 1 0-5H6"></path><path d="M18 9h1.5a2.5 2.5 0 0 0 0-5H18"></path><path d="M4 22h16"></path><path d="M10 14.66V17c0 .55-.47.98-.97 1.21C7.85 18.75 7 20.24 7 22"></path><path d="M14 14.66V17c0 .55.47.98.97 1.21C16.15 18.75 17 20.24 17 22"></path><path d="M18 2H6v7a6 6 0 0 0 12 0V2Z"></path></svg>';
    }
    if (category === 'sakit') {
      return '<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path></svg>';
    }
    if (category === 'organisasi') {
      return '<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path><polyline points="9 22 9 12 15 12 15 22"></polyline></svg>';
    }
    if (category === 'keluarga') {
      return '<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>';
    }
    return '<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline><line x1="16" y1="13" x2="8" y2="13"></line><line x1="16" y1="17" x2="8" y2="17"></line></svg>';
  }

  function getStudentAvatarSvg() {
    return '<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><circle cx="12" cy="8" r="4"></circle><path d="M4 21v-1.5A6.5 6.5 0 0 1 10.5 13h3A6.5 6.5 0 0 1 20 19.5V21z"></path></svg>';
  }

  function escapeHtml(value) {
    return String(value ?? '').replace(/[&<>"']/g, (char) => ({
      '&': '&amp;',
      '<': '&lt;',
      '>': '&gt;',
      '"': '&quot;',
      "'": '&#39;'
    }[char]));
  }

  function scrollViewToTop(containerEl, smooth = false) {
    if (!containerEl) return;
    const scroller = containerEl.classList.contains('dash-scroll-viewport') || containerEl.classList.contains('auth-scroll')
      ? containerEl
      : containerEl.querySelector('.dash-scroll-viewport, .auth-scroll');
    if (!scroller) return;
    scroller.scrollTo({ top: 0, behavior: smooth ? 'smooth' : 'auto' });
  }

  function centerFilterPill(pill) {
    if (!pill || typeof pill.scrollIntoView !== 'function') return;
    pill.scrollIntoView({ behavior: 'smooth', inline: 'center', block: 'nearest' });
  }

  function syncSelectDisplay(selectEl, displayEl, containerEl) {
    if (!selectEl || !displayEl) return;
    const selectedOption = selectEl.options[selectEl.selectedIndex];
    displayEl.textContent = selectedOption ? selectedOption.textContent.trim() : '';
    if (containerEl) {
      containerEl.classList.toggle('is-placeholder', !selectEl.value);
    }
  }

  // Listener pasif untuk elevasi navbar & proteksi keyboard focus mobile
  document.querySelectorAll('.dash-scroll-viewport').forEach((viewport) => {
    const view = viewport.closest('.view-container');
    const navbar = view?.querySelector('.dash-navbar');
    if (!navbar) return;
    viewport.addEventListener(
      'scroll',
      () => {
        navbar.classList.toggle('is-scrolled', viewport.scrollTop > 6);
      },
      { passive: true }
    );
  });

  document.addEventListener('focusin', (event) => {
    const target = event.target;
    if (!(target instanceof HTMLElement)) return;
    if (!target.matches('input, textarea, select')) return;
    const scroller = target.closest('.dash-scroll-viewport, .auth-scroll, .sheet-panel');
    if (!scroller) return;
    setTimeout(() => {
      target.scrollIntoView({ behavior: 'smooth', block: 'center', inline: 'nearest' });
    }, 240);
  });

  const appToast = document.getElementById('appToast');
  let toastTimer = null;
  function hideToast() {
    clearTimeout(toastTimer);
    if (appToast) appToast.hidden = true;
  }

  function showToast(message) {
    appToast.textContent = message;
    appToast.hidden = false;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => {
      appToast.hidden = true;
    }, 3000);
  }

  async function apiRequest(url, options = {}) {
    const { method = 'GET', body = null, isFormData = false, _retriedCsrf = false } = options;
    const headers = {
      Accept: 'application/json',
      'X-Requested-With': 'XMLHttpRequest',
      'X-CSRF-TOKEN': csrfToken
    };
    if (!isFormData && body !== null) {
      headers['Content-Type'] = 'application/json';
    }

    let response;
    try {
      response = await fetch(url, {
        method,
        headers,
        credentials: 'same-origin',
        body: isFormData ? body : (body !== null ? JSON.stringify(body) : null)
      });
    } catch (networkErr) {
      throw new Error('Tidak dapat terhubung ke server E-Dispen. Pastikan server Laravel & PostgreSQL sedang aktif, lalu muat ulang halaman.');
    }

    if (response.status === 419 && !_retriedCsrf && url !== '/api/bootstrap') {
      try {
        const freshRes = await fetch('/api/bootstrap', {
          headers: { Accept: 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
          credentials: 'same-origin'
        });
        const freshData = await freshRes.json().catch(() => null);
        if (freshData?.csrfToken) {
          syncCsrfToken(freshData.csrfToken);
          return apiRequest(url, { ...options, _retriedCsrf: true });
        }
      } catch (_) {
        // Lanjutkan penanganan error 419 di bawah
      }
      throw new Error('Sesi keamanan halaman kedaluwarsa. Muat ulang halaman lalu coba lagi.');
    }

    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      const firstError = data?.errors ? Object.values(data.errors).flat()[0] : null;
      throw new Error(firstError || data?.message || 'Terjadi kesalahan pada server.');
    }

    return data;
  }

  async function refreshBootstrap() {
    try {
      const fresh = await apiRequest('/api/bootstrap');
      applyBootstrap(fresh, false);
    } catch (err) {
      // Abaikan gangguan sementara saat sinkronisasi latar belakang
    }
  }

  // ==========================================
  // 1. DIALOG KONFIRMASI & BOTTOM SHEET BERSAMA
  // ==========================================
  const logoutConfirmOverlay = document.getElementById('logoutConfirmOverlay');
  const logoutConfirmTitle = document.getElementById('logoutConfirmTitle');
  const logoutConfirmMessage = document.getElementById('logoutConfirmMessage');
  const logoutConfirmCancel = document.getElementById('logoutConfirmCancel');
  const logoutConfirmAccept = document.getElementById('logoutConfirmAccept');
  let confirmedDialogAction = null;

  function openConfirmDialog({ title, message, confirmLabel = 'Ya', cancelLabel = 'Batal', onConfirm }) {
    logoutConfirmTitle.textContent = title;
    logoutConfirmMessage.textContent = message;
    logoutConfirmAccept.textContent = confirmLabel;
    logoutConfirmCancel.textContent = cancelLabel;
    confirmedDialogAction = onConfirm;
    logoutConfirmOverlay.hidden = false;
    logoutConfirmCancel.focus();
  }

  function closeLogoutConfirm() {
    logoutConfirmOverlay.hidden = true;
    confirmedDialogAction = null;
  }

  logoutConfirmCancel.addEventListener('click', closeLogoutConfirm);
  logoutConfirmAccept.addEventListener('click', () => {
    const action = confirmedDialogAction;
    closeLogoutConfirm();
    action?.();
  });
  logoutConfirmOverlay.addEventListener('click', (event) => {
    if (event.target === logoutConfirmOverlay) closeLogoutConfirm();
  });

  // Notifikasi
  const notifSheetOverlay = document.getElementById('notifSheetOverlay');
  const btnCloseNotifSheet = document.getElementById('btnCloseNotifSheet');
  const notifListContainer = document.getElementById('notifListContainer');
  const btnMarkNotifRead = document.getElementById('btnMarkNotifRead');

  function syncNotifBadges() {
    const count = state.bootstrap?.unreadCount || 0;
    ['siswaNotifBadge', 'guruNotifBadge', 'piketNotifBadge', 'waliNotifBadge'].forEach((id) => {
      const badge = document.getElementById(id);
      if (!badge) return;
      badge.textContent = String(count);
      badge.hidden = count === 0;
    });
  }

  function renderNotificationsList() {
    const items = state.bootstrap?.notifications || [];
    if (!items.length) {
      notifListContainer.innerHTML = '<div class="empty-status-box"><p>Belum ada notifikasi saat ini.</p></div>';
      return;
    }

    notifListContainer.innerHTML = items
      .map(
        (n) => `
          <div class="notif-item ${n.unread ? 'unread' : ''}">
            <div class="notif-item-head">
              <strong>${escapeHtml(n.title)}</strong>
              <span class="notif-time">${escapeHtml(n.time)}</span>
            </div>
            <p>${escapeHtml(n.body)}</p>
          </div>`
      )
      .join('');
  }

  async function openNotifSheet() {
    hideToast();
    await refreshBootstrap();
    renderNotificationsList();
    notifSheetOverlay.hidden = false;
  }

  function closeNotifSheet() {
    notifSheetOverlay.hidden = true;
  }

  btnCloseNotifSheet?.addEventListener('click', closeNotifSheet);
  notifSheetOverlay?.addEventListener('click', (event) => {
    if (event.target === notifSheetOverlay) closeNotifSheet();
  });

  btnMarkNotifRead?.addEventListener('click', async () => {
    try {
      const res = await apiRequest('/api/notifications/read-all', { method: 'POST' });
      applyBootstrap(res.bootstrap, false);
      renderNotificationsList();
      showToast(res.message || 'Semua notifikasi ditandai terbaca.');
    } catch (err) {
      showToast(err.message);
    }
  });

  // Quick Menu (Hamburger)
  const quickMenuOverlay = document.getElementById('quickMenuOverlay');
  const quickMenuClose = document.getElementById('quickMenuClose');
  const quickMenuApps = document.getElementById('quickMenuApps');
  const quickMenuPortal = document.getElementById('quickMenuPortal');
  const quickMenuLinks = document.getElementById('quickMenuLinks');
  const quickMenuGuidePage = document.getElementById('quickMenuGuidePage');
  const quickMenuDashboard = document.getElementById('quickMenuDashboard');
  const quickMenuStudents = document.getElementById('quickMenuStudents');
  const quickMenuReport = document.getElementById('quickMenuReport');
  const quickMenuGuide = document.getElementById('quickMenuGuide');
  const quickMenuGuideBack = document.getElementById('quickMenuGuideBack');
  let activeQuickMenuRole = 'siswa';

  function openQuickMenu(roleKey) {
    activeQuickMenuRole = roleKey;
    const labels = {
      siswa: 'SISWA PORTAL',
      guru_mapel: 'GURU MAPEL PORTAL',
      guru_piket: 'GURU PIKET PORTAL',
      wali_kelas: 'WALI KELAS PORTAL'
    };
    quickMenuPortal.textContent = labels[roleKey] || 'E-DISPEN PORTAL';
    const isWali = roleKey === 'wali_kelas';
    quickMenuStudents.hidden = !isWali;
    quickMenuReport.hidden = !isWali;
    quickMenuLinks.hidden = false;
    quickMenuGuidePage.hidden = true;
    quickMenuOverlay.hidden = false;
    requestAnimationFrame(() => quickMenuOverlay.classList.add('is-visible'));
  }

  function closeQuickMenu() {
    quickMenuOverlay.classList.remove('is-visible');
    setTimeout(() => {
      if (!quickMenuOverlay.classList.contains('is-visible')) quickMenuOverlay.hidden = true;
    }, 200);
  }

  function goToQuickMenuDashboard() {
    closeQuickMenu();
    if (activeQuickMenuRole === 'siswa') switchSiswaPage('beranda');
    else if (activeQuickMenuRole === 'guru_mapel') switchGuruPage('beranda');
    else if (activeQuickMenuRole === 'guru_piket') switchPiketPage('beranda');
    else if (activeQuickMenuRole === 'wali_kelas') showWaliPage('beranda');
  }

  quickMenuClose?.addEventListener('click', closeQuickMenu);
  quickMenuApps?.addEventListener('click', goToQuickMenuDashboard);
  quickMenuDashboard?.addEventListener('click', goToQuickMenuDashboard);
  quickMenuStudents?.addEventListener('click', () => {
    closeQuickMenu();
    showWaliPage('siswa');
  });
  quickMenuReport?.addEventListener('click', () => {
    closeQuickMenu();
    showWaliPage('laporan');
  });
  quickMenuGuide?.addEventListener('click', () => {
    quickMenuLinks.hidden = true;
    quickMenuGuidePage.hidden = false;
  });
  quickMenuGuideBack?.addEventListener('click', () => {
    quickMenuGuidePage.hidden = true;
    quickMenuLinks.hidden = false;
  });
  quickMenuOverlay?.addEventListener('click', (event) => {
    if (event.target === quickMenuOverlay) closeQuickMenu();
  });

  // ==========================================
  // 2. AUTENTIKASI & ROLE SWITCHING (LARAVEL SESSION)
  // ==========================================
  const authView = document.getElementById('authView');
  const authMain = authView.querySelector('.main-container');
  const dashboardSiswaView = document.getElementById('dashboardSiswaView');
  const dashboardGuruMapelView = document.getElementById('dashboardGuruMapelView');
  const dashboardGuruPiketView = document.getElementById('dashboardGuruPiketView');
  const dashboardWaliView = document.getElementById('dashboardWaliView');

  const roleCards = document.querySelectorAll('.role-card');
  const stepRole = document.getElementById('stepRole');
  const stepLogin = document.getElementById('stepLogin');
  const stepSignup = document.getElementById('stepSignup');
  const stepSignupSuccess = document.getElementById('stepSignupSuccess');
  const stepTitle = document.getElementById('stepTitle');
  const stepSubtitle = document.getElementById('stepSubtitle');

  const btnNextStep = document.getElementById('btnNextStep');
  const btnChangeRole = document.getElementById('btnChangeRole');
  const btnBackStep = document.getElementById('btnBackStep');
  const selectedRoleLabel = document.getElementById('selectedRoleLabel');

  const loginForm = document.getElementById('loginForm');
  const loginIdentityLabel = document.getElementById('loginIdentityLabel');
  const emailInput = document.getElementById('emailInput');
  const passwordInput = document.getElementById('passwordInput');
  const rememberMe = document.getElementById('rememberMe');
  const togglePassword = document.getElementById('togglePassword');
  const eyeIcon = document.getElementById('eyeIcon');
  const alertBox = document.getElementById('alertBox');
  const forgotLink = document.getElementById('forgotLink');
  const btnSubmitLogin = document.getElementById('btnSubmitLogin');
  const demoCredentialHint = document.getElementById('demoCredentialHint');
  const btnFillDemo = document.getElementById('btnFillDemo');

  const signupForm = document.getElementById('signupForm');
  const signupEmail = document.getElementById('signupEmail');
  const signupIdentity = document.getElementById('signupIdentity');
  const signupName = document.getElementById('signupName');
  const signupClassGroup = document.getElementById('signupClassGroup');
  const signupClassSelect = document.getElementById('signupClassSelect');
  const signupClassBox = document.getElementById('signupClassBox');
  const signupClassDisplay = document.getElementById('signupClassDisplay');
  const signupSubjectGroup = document.getElementById('signupSubjectGroup');
  const signupSubject = document.getElementById('signupSubject');
  const signupPassword = document.getElementById('signupPassword');
  const toggleSignupPassword = document.getElementById('toggleSignupPassword');
  const signupEyeIcon = document.getElementById('signupEyeIcon');
  const signupAlert = document.getElementById('signupAlert');
  const btnSubmitSignup = document.getElementById('btnSubmitSignup');
  const btnOpenSignup = document.getElementById('btnOpenSignup');
  const btnBackToLogin = document.getElementById('btnBackToLogin');
  const btnSignupSuccessLogin = document.getElementById('btnSignupSuccessLogin');

  const DEMO_ACCOUNTS = {
    siswa: { identifier: '541251004', password: 'password123', hint: 'NIS: 541251004 (atau NIS Anda) / password123' },
    guru_mapel: { identifier: 'guru@sekolah.sch.id', password: 'password123' },
    guru_piket: { identifier: 'piket@sekolah.sch.id', password: 'password123' },
    wali_kelas: { identifier: 'walikelas@sekolah.sch.id', password: 'password123' }
  };

  let selectedRole = { key: 'siswa', label: 'Siswa' };
  let activeLoginEmailRole = selectedRole.key;
  let shouldResetLoginInputs = false;

  function populateSignupClasses() {
    const classes = state.bootstrap?.classes || [];
    if (!signupClassSelect) return;
    signupClassSelect.innerHTML = classes
      .map((c) => `<option value="${c.id}">${escapeHtml(c.name)}</option>`)
      .join('');
    const targetClass = classes.find((c) => c.name === 'XI PPLG 4');
    if (targetClass) signupClassSelect.value = String(targetClass.id);
    syncSelectDisplay(signupClassSelect, signupClassDisplay, signupClassBox);
  }

  signupClassSelect?.addEventListener('change', () => {
    syncSelectDisplay(signupClassSelect, signupClassDisplay, signupClassBox);
  });

  function updateDemoHintForRole(roleKey) {
    const demo = DEMO_ACCOUNTS[roleKey] || DEMO_ACCOUNTS.siswa;
    const isSiswa = roleKey === 'siswa';
    if (loginIdentityLabel) {
      loginIdentityLabel.textContent = isSiswa ? 'NIS / Email Sekolah' : 'Email Sekolah / NIP';
    }
    emailInput.placeholder = isSiswa
      ? 'Masukkan NIS (cth: 541251004) atau Email'
      : demo.identifier;
    emailInput.inputMode = isSiswa ? 'text' : 'email';
    if (demoCredentialHint) {
      demoCredentialHint.textContent = demo.hint || `${demo.identifier} / ${demo.password}`;
    }
  }

  function selectRoleCard(card) {
    const prevKey = selectedRole.key;
    roleCards.forEach((item) => {
      item.classList.remove('active');
      item.setAttribute('aria-checked', 'false');
    });
    card.classList.add('active');
    card.setAttribute('aria-checked', 'true');
    selectedRole = {
      key: card.dataset.role,
      label: card.dataset.label
    };
    if (prevKey !== selectedRole.key) shouldResetLoginInputs = true;
    updateDemoHintForRole(selectedRole.key);
  }

  roleCards.forEach((card) => {
    card.addEventListener('click', () => selectRoleCard(card));
    card.addEventListener('dblclick', () => {
      selectRoleCard(card);
      goToLoginStep();
    });
  });

  function showAlert(message, type) {
    alertBox.textContent = message;
    alertBox.className = `alert-box ${type}`;
    alertBox.hidden = false;
  }

  function hideAlert() {
    alertBox.hidden = true;
    alertBox.textContent = '';
  }

  function getLoginSubtitle(roleKey) {
    return roleKey === 'siswa'
      ? 'Masuk memakai NIS kelas XI PPLG 4 (atau email) & kata sandi'
      : 'Gunakan email sekolah atau NIP beserta kata sandi akun Anda';
  }

  function goToLoginStep() {
    selectedRoleLabel.textContent = selectedRole.label;
    stepTitle.textContent = `Login ${selectedRole.label}`;
    stepSubtitle.textContent = getLoginSubtitle(selectedRole.key);
    updateDemoHintForRole(selectedRole.key);

    if (shouldResetLoginInputs || activeLoginEmailRole !== selectedRole.key) {
      emailInput.value = '';
      passwordInput.value = '';
      if (rememberMe) rememberMe.checked = false;
      activeLoginEmailRole = selectedRole.key;
      shouldResetLoginInputs = false;
    }

    hideAlert();
    stepRole.hidden = true;
    stepSignup.hidden = true;
    stepSignupSuccess.hidden = true;
    authMain.classList.remove('signup-complete');
    stepLogin.hidden = false;
    scrollViewToTop(authView);
    emailInput.focus();
  }

  function goToRoleStep() {
    stepTitle.textContent = 'Selamat Datang!';
    stepSubtitle.textContent = 'Silakan pilih jenis akun untuk melanjutkan';
    hideAlert();
    passwordInput.value = '';
    stepLogin.hidden = true;
    stepSignup.hidden = true;
    stepSignupSuccess.hidden = true;
    authMain.classList.remove('signup-complete');
    stepRole.hidden = false;
    scrollViewToTop(authView);
  }

  btnNextStep.addEventListener('click', goToLoginStep);
  btnChangeRole.addEventListener('click', goToRoleStep);
  btnBackStep.addEventListener('click', goToRoleStep);

  btnFillDemo?.addEventListener('click', () => {
    const demo = DEMO_ACCOUNTS[selectedRole.key] || DEMO_ACCOUNTS.siswa;
    emailInput.value = demo.identifier;
    passwordInput.value = demo.password;
    hideAlert();
    hideToast();
  });

  function togglePasswordVisibility(inputEl, iconEl, triggerEl) {
    const reveal = inputEl.type === 'password';
    inputEl.type = reveal ? 'text' : 'password';
    triggerEl?.setAttribute('aria-label', reveal ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi');
    iconEl.innerHTML = reveal
      ? '<path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"></path><line x1="1" y1="1" x2="23" y2="23"></line>'
      : '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle>';
  }

  togglePassword.addEventListener('click', () => togglePasswordVisibility(passwordInput, eyeIcon, togglePassword));
  toggleSignupPassword.addEventListener('click', () => togglePasswordVisibility(signupPassword, signupEyeIcon, toggleSignupPassword));

  forgotLink.addEventListener('click', (e) => {
    e.preventDefault();
    showAlert('Hubungi Admin IT / Operator Sekolah untuk reset kata sandi akun Anda.', 'info');
  });

  btnOpenSignup.addEventListener('click', () => {
    hideAlert();
    signupAlert.hidden = true;
    stepLogin.hidden = true;
    stepSignup.hidden = false;
    stepTitle.textContent = 'Buat Akun';
    stepSubtitle.textContent = `Lengkapi data untuk akun ${selectedRole.label}`;
    const typedLogin = emailInput.value.trim();
    if (typedLogin.includes('@')) {
      signupEmail.value = typedLogin;
      signupIdentity.value = '';
    } else {
      signupEmail.value = '';
      signupIdentity.value = typedLogin;
    }

    const needsClass = selectedRole.key === 'siswa' || selectedRole.key === 'wali_kelas';
    signupClassGroup.hidden = !needsClass;
    signupSubjectGroup.hidden = selectedRole.key !== 'guru_mapel';
    populateSignupClasses();
    scrollViewToTop(authView);
    signupEmail.focus();
  });

  function returnToLoginStep() {
    signupAlert.hidden = true;
    stepSignup.hidden = true;
    stepSignupSuccess.hidden = true;
    authMain.classList.remove('signup-complete');
    stepLogin.hidden = false;
    stepTitle.textContent = `Login ${selectedRole.label}`;
    stepSubtitle.textContent = getLoginSubtitle(selectedRole.key);
    scrollViewToTop(authView);
    emailInput.focus();
  }

  btnBackToLogin.addEventListener('click', returnToLoginStep);
  btnSignupSuccessLogin.addEventListener('click', returnToLoginStep);

  loginForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    const identifier = emailInput.value.trim();
    const password = passwordInput.value;

    if (!identifier || !password) {
      const emptyMsg = selectedRole.key === 'siswa'
        ? 'Harap isi NIS (atau Email) dan Kata Sandi terlebih dahulu.'
        : 'Harap isi Email Sekolah (atau NIP) dan Kata Sandi terlebih dahulu.';
      showAlert(emptyMsg, 'error');
      return;
    }

    hideAlert();
    btnSubmitLogin.disabled = true;
    try {
      const res = await apiRequest('/login', {
        method: 'POST',
        body: {
          role: selectedRole.key,
          identifier,
          password,
          remember: Boolean(rememberMe?.checked)
        }
      });
      applyBootstrap(res.bootstrap, true);
      showToast(res.message || 'Login berhasil!');
    } catch (err) {
      showAlert(err.message, 'error');
    } finally {
      btnSubmitLogin.disabled = false;
    }
  });

  signupForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    signupAlert.hidden = true;
    btnSubmitSignup.disabled = true;

    try {
      const payload = {
        role: selectedRole.key,
        email: signupEmail.value.trim(),
        identity_number: signupIdentity.value.trim(),
        name: signupName.value.trim(),
        password: signupPassword.value,
        school_class_id: signupClassGroup.hidden ? null : (signupClassSelect.value || null),
        subject_name: signupSubjectGroup.hidden ? null : signupSubject.value.trim()
      };

      const res = await apiRequest('/register', { method: 'POST', body: payload });
      emailInput.value = res.email || payload.email;
      passwordInput.value = '';
      activeLoginEmailRole = selectedRole.key;
      shouldResetLoginInputs = false;
      signupForm.reset();
      stepSignup.hidden = true;
      stepSignupSuccess.hidden = false;
      authMain.classList.add('signup-complete');
      scrollViewToTop(authView);
    } catch (err) {
      signupAlert.textContent = err.message;
      signupAlert.className = 'alert-box error';
      signupAlert.hidden = false;
    } finally {
      btnSubmitSignup.disabled = false;
    }
  });

  async function performLogout() {
    stopQrCamera();
    try {
      const res = await apiRequest('/logout', { method: 'POST' });
      state.siswaFilter = 'all';
      state.guruRiwayatFilter = 'all';
      state.piketFilter = 'waiting';
      state.piketSearch = '';
      state.piketRiwayatFilter = 'all';
      state.activePiketDetailId = null;
      state.pendingQrScanItem = null;
      state.waliFilter = 'all';
      state.waliStatusFilter = 'all';
      state.waliHistoryFilter = 'all';
      state.waliHistoryMonth = 'all';
      state.collapsedCards.clear();
      if (dispenAlert) dispenAlert.hidden = true;
      if (prRejectAlert) prRejectAlert.hidden = true;
      applyBootstrap(res.bootstrap, true);
      shouldResetLoginInputs = true;
      goToRoleStep();
      showToast(res.message || 'Berhasil keluar dari akun.');
    } catch (err) {
      showToast(err.message);
    }
  }

  // ==========================================
  // 3. HELPER AVATAR, PROFIL & PENGATURAN AKUN
  // ==========================================
  const settingsSheetOverlay = document.getElementById('settingsSheetOverlay');
  const settingsMenuPanel = document.getElementById('settingsMenuPanel');
  const passwordModalPanel = document.getElementById('passwordModalPanel');
  const btnCloseSheet = document.getElementById('btnCloseSheet');
  const btnCloseSheet2 = document.getElementById('btnCloseSheet2');
  const optChangePhoto = document.getElementById('optChangePhoto');
  const optChangePassword = document.getElementById('optChangePassword');
  const optResetPhoto = document.getElementById('optResetPhoto');
  const btnBackToSettingsMenu = document.getElementById('btnBackToSettingsMenu');
  const changePasswordForm = document.getElementById('changePasswordForm');
  const oldPasswordInput = document.getElementById('oldPasswordInput');
  const newPasswordInput = document.getElementById('newPasswordInput');
  const confirmPasswordInput = document.getElementById('confirmPasswordInput');
  const passwordFormAlert = document.getElementById('passwordFormAlert');
  const btnSubmitPasswordChange = document.getElementById('btnSubmitPasswordChange');
  let activeProfilePhotoInput = document.getElementById('profilePhotoInput');

  function syncAvatarElements() {
    const url = state.bootstrap?.user?.avatarUrl || '';
    const hasPhoto = Boolean(url);
    const pairs = [
      ['navAvatarImg', 'navAvatarDefaultIcon'],
      ['profileAvatarImg', 'profileAvatarDefaultIcon'],
      ['navGuruAvatarImg', 'navGuruAvatarDefaultIcon'],
      ['guruProfileAvatarImg', 'guruProfileAvatarDefaultSvg'],
      ['navPiketAvatarImg', 'navPiketAvatarDefaultIcon'],
      ['piketProfileAvatarImg', 'piketProfileAvatarDefaultIcon'],
      ['waliNavAvatarImg', 'waliNavAvatarDefaultIcon'],
      ['waliProfileAvatarImg', 'waliProfileAvatarDefaultIcon']
    ];
    pairs.forEach(([imgId, iconId]) => {
      const img = document.getElementById(imgId);
      const icon = document.getElementById(iconId);
      if (img) {
        img.onerror = () => {
          img.hidden = true;
          if (icon) icon.hidden = false;
        };
        if (hasPhoto) {
          img.src = url;
          img.hidden = false;
        } else {
          img.removeAttribute('src');
          img.hidden = true;
        }
      }
      if (icon) icon.hidden = hasPhoto;
    });
    if (optResetPhoto) optResetPhoto.hidden = !hasPhoto;
  }

  function syncAllUserProfiles() {
    const u = state.bootstrap?.user;
    if (!u) return;

    // Siswa
    setText('siswaHeroName', u.name.toUpperCase());
    setText('siswaHomeClassLabel', u.className);
    setText('profileFullName', u.name.toUpperCase());
    setText('profileNisValue', u.identityNumber);
    setText('profileClassValue', u.className);
    setText('profileMajorValue', u.major);
    setText('profileEmailValue', u.email);
    setText('profileUsernameValue', u.username);
    setText('profileFirstLoginValue', u.firstLoginAt);
    setText('profileLastLoginValue', u.lastLoginAt);

    // Guru Mapel
    setText('guruHeroName', u.name);
    setText('guruHomeSubjectLabel', u.subjectName);
    setText('guruProfileFullName', u.name);
    setText('guruProfileNipValue', u.identityNumber);
    setText('guruProfileSubjectValue', u.subjectName);
    setText('guruProfileEmailValue', u.email);
    setText('guruProfileUsernameValue', u.username);
    setText('guruProfileFirstLoginValue', u.firstLoginAt);
    setText('guruProfileLastLoginValue', u.lastLoginAt);

    // Guru Piket
    setText('piketHeroName', u.name);
    setText('piketHomeScheduleLabel', u.dutySchedule);
    setText('piketProfileFullName', u.name);
    setText('piketProfileNipValue', u.identityNumber);
    setText('piketProfileScheduleValue', u.dutySchedule);
    setText('piketProfileEmailValue', u.email);
    setText('piketProfileUsernameValue', u.username);
    setText('piketProfileFirstLoginValue', u.firstLoginAt);
    setText('piketProfileLastLoginValue', u.lastLoginAt);

    // Wali Kelas
    setText('waliHeroName', u.name);
    setText('waliProfileFullName', u.name);
    setText('waliProfileNipValue', u.identityNumber);
    setText('waliProfileClassValue', u.className);
    setText('waliProfileMajorValue', u.major);
    setText('waliProfileEmailValue', u.email);
    setText('waliProfileUsernameValue', u.username);
    setText('waliProfileFirstLoginValue', u.firstLoginAt);
    setText('waliProfileLastLoginValue', u.lastLoginAt);

    syncAvatarElements();
  }

  function setText(id, val) {
    const el = document.getElementById(id);
    if (el) el.textContent = val ?? '-';
  }

  function openSettingsSheet(photoInputEl) {
    hideToast();
    activeProfilePhotoInput = photoInputEl;
    settingsMenuPanel.hidden = false;
    passwordModalPanel.hidden = true;
    passwordFormAlert.hidden = true;
    if (optResetPhoto) optResetPhoto.hidden = !state.bootstrap?.user?.avatarUrl;
    settingsSheetOverlay.hidden = false;
  }

  function closeSettingsSheet() {
    settingsSheetOverlay.hidden = true;
    changePasswordForm.reset();
    passwordFormAlert.hidden = true;
  }

  btnCloseSheet?.addEventListener('click', closeSettingsSheet);
  btnCloseSheet2?.addEventListener('click', closeSettingsSheet);
  settingsSheetOverlay?.addEventListener('click', (event) => {
    if (event.target === settingsSheetOverlay) closeSettingsSheet();
  });

  optChangePhoto?.addEventListener('click', () => {
    closeSettingsSheet();
    activeProfilePhotoInput?.click();
  });

  optChangePassword?.addEventListener('click', () => {
    settingsMenuPanel.hidden = true;
    passwordModalPanel.hidden = false;
    passwordFormAlert.hidden = true;
    oldPasswordInput.focus();
  });

  btnBackToSettingsMenu?.addEventListener('click', () => {
    passwordModalPanel.hidden = true;
    settingsMenuPanel.hidden = false;
    passwordFormAlert.hidden = true;
  });

  optResetPhoto?.addEventListener('click', async () => {
    try {
      const res = await apiRequest('/api/profile/avatar', { method: 'DELETE' });
      applyBootstrap(res.bootstrap, false);
      closeSettingsSheet();
      showToast(res.message);
    } catch (err) {
      showToast(err.message);
    }
  });

  document.querySelectorAll('.toggle-sheet-eye').forEach((btn) => {
    btn.addEventListener('click', () => {
      const target = document.getElementById(btn.dataset.target);
      if (target) target.type = target.type === 'password' ? 'text' : 'password';
    });
  });

  changePasswordForm?.addEventListener('submit', async (e) => {
    e.preventDefault();
    const current_password = oldPasswordInput.value;
    const password = newPasswordInput.value;
    const password_confirmation = confirmPasswordInput.value;

    if (!current_password || !password || !password_confirmation) {
      passwordFormAlert.textContent = 'Lengkapi seluruh kolom password terlebih dahulu.';
      passwordFormAlert.className = 'alert-box error';
      passwordFormAlert.hidden = false;
      return;
    }

    btnSubmitPasswordChange.disabled = true;
    try {
      const res = await apiRequest('/api/profile/password', {
        method: 'POST',
        body: { current_password, password, password_confirmation }
      });
      closeSettingsSheet();
      showToast(res.message);
    } catch (err) {
      passwordFormAlert.textContent = err.message;
      passwordFormAlert.className = 'alert-box error';
      passwordFormAlert.hidden = false;
    } finally {
      btnSubmitPasswordChange.disabled = false;
    }
  });

  const avatarCropOverlay = document.getElementById('avatarCropOverlay');
  const avatarCropStage = document.getElementById('avatarCropStage');
  const avatarCropCanvas = document.getElementById('avatarCropCanvas');
  const avatarZoomRange = document.getElementById('avatarZoomRange');
  const btnCloseAvatarCrop = document.getElementById('btnCloseAvatarCrop');
  const btnAvatarCropCancel = document.getElementById('btnAvatarCropCancel');
  const btnAvatarRepick = document.getElementById('btnAvatarRepick');
  const btnAvatarCropSave = document.getElementById('btnAvatarCropSave');
  const btnAvatarZoomOut = document.getElementById('btnAvatarZoomOut');
  const btnAvatarZoomIn = document.getElementById('btnAvatarZoomIn');
  const btnAvatarZoomReset = document.getElementById('btnAvatarZoomReset');

  const AVATAR_STAGE_SIZE = 240;
  const AVATAR_EXPORT_SIZE = 512;
  const avatarCropState = {
    img: null,
    objectUrl: null,
    zoom: 1,
    offsetX: 0,
    offsetY: 0,
    dragging: false,
    pointerId: null,
    lastX: 0,
    lastY: 0,
  };

  function getAvatarMetrics() {
    const img = avatarCropState.img;
    if (!img) return null;
    const baseScale = Math.max(AVATAR_STAGE_SIZE / img.naturalWidth, AVATAR_STAGE_SIZE / img.naturalHeight);
    const scale = baseScale * avatarCropState.zoom;
    const drawW = img.naturalWidth * scale;
    const drawH = img.naturalHeight * scale;
    const maxOffsetX = Math.max(0, (drawW - AVATAR_STAGE_SIZE) / 2);
    const maxOffsetY = Math.max(0, (drawH - AVATAR_STAGE_SIZE) / 2);
    avatarCropState.offsetX = Math.max(-maxOffsetX, Math.min(maxOffsetX, avatarCropState.offsetX));
    avatarCropState.offsetY = Math.max(-maxOffsetY, Math.min(maxOffsetY, avatarCropState.offsetY));
    const dx = (AVATAR_STAGE_SIZE - drawW) / 2 + avatarCropState.offsetX;
    const dy = (AVATAR_STAGE_SIZE - drawH) / 2 + avatarCropState.offsetY;
    return { img, drawW, drawH, dx, dy };
  }

  function renderAvatarCropCanvas() {
    if (!avatarCropCanvas) return;
    const metrics = getAvatarMetrics();
    if (!metrics) return;
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    const targetPx = AVATAR_STAGE_SIZE * dpr;
    if (avatarCropCanvas.width !== targetPx || avatarCropCanvas.height !== targetPx) {
      avatarCropCanvas.width = targetPx;
      avatarCropCanvas.height = targetPx;
    }
    const ctx = avatarCropCanvas.getContext('2d');
    if (!ctx) return;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, AVATAR_STAGE_SIZE, AVATAR_STAGE_SIZE);
    ctx.drawImage(metrics.img, metrics.dx, metrics.dy, metrics.drawW, metrics.drawH);
  }

  function setAvatarZoom(nextZoom) {
    const clamped = Math.max(1, Math.min(3, Number(nextZoom) || 1));
    avatarCropState.zoom = clamped;
    if (avatarZoomRange) avatarZoomRange.value = clamped.toFixed(2);
    renderAvatarCropCanvas();
  }

  function closeAvatarCropModal() {
    if (avatarCropOverlay) avatarCropOverlay.hidden = true;
    avatarCropState.dragging = false;
    avatarCropState.pointerId = null;
    avatarCropStage?.classList.remove('is-dragging');
    if (avatarCropState.objectUrl) {
      URL.revokeObjectURL(avatarCropState.objectUrl);
      avatarCropState.objectUrl = null;
    }
    avatarCropState.img = null;
  }

  function openAvatarCropModal(file) {
    if (!file) return;
    const allowedTypes = ['image/jpeg', 'image/png', 'image/webp'];
    const isAllowedExt = /\.(jpe?g|png|webp)$/i.test(file.name || '');
    if (file.type && !allowedTypes.includes(file.type) && !isAllowedExt) {
      showToast('Format foto harus JPG, PNG, atau WEBP.');
      return;
    }

    if (avatarCropState.objectUrl) {
      URL.revokeObjectURL(avatarCropState.objectUrl);
    }

    const objectUrl = URL.createObjectURL(file);
    const img = new Image();
    img.onload = () => {
      if (!img.naturalWidth || !img.naturalHeight) {
        URL.revokeObjectURL(objectUrl);
        showToast('Gambar tidak dapat dibaca.');
        return;
      }
      avatarCropState.img = img;
      avatarCropState.objectUrl = objectUrl;
      avatarCropState.zoom = 1;
      avatarCropState.offsetX = 0;
      avatarCropState.offsetY = 0;
      if (avatarZoomRange) avatarZoomRange.value = '1';
      if (btnAvatarCropSave) {
        btnAvatarCropSave.disabled = false;
        const label = btnAvatarCropSave.querySelector('span');
        if (label) label.textContent = 'Simpan Foto';
      }
      if (avatarCropOverlay) avatarCropOverlay.hidden = false;
      renderAvatarCropCanvas();
    };
    img.onerror = () => {
      URL.revokeObjectURL(objectUrl);
      showToast('Gagal memuat gambar yang dipilih.');
    };
    img.src = objectUrl;
  }

  avatarCropStage?.addEventListener('pointerdown', (e) => {
    if (!avatarCropState.img) return;
    avatarCropState.dragging = true;
    avatarCropState.pointerId = e.pointerId;
    avatarCropState.lastX = e.clientX;
    avatarCropState.lastY = e.clientY;
    avatarCropStage.classList.add('is-dragging');
    avatarCropStage.setPointerCapture?.(e.pointerId);
  });

  avatarCropStage?.addEventListener('pointermove', (e) => {
    if (!avatarCropState.dragging || e.pointerId !== avatarCropState.pointerId) return;
    const deltaX = e.clientX - avatarCropState.lastX;
    const deltaY = e.clientY - avatarCropState.lastY;
    avatarCropState.lastX = e.clientX;
    avatarCropState.lastY = e.clientY;
    avatarCropState.offsetX += deltaX;
    avatarCropState.offsetY += deltaY;
    renderAvatarCropCanvas();
  });

  function stopAvatarDrag(e) {
    if (!avatarCropState.dragging) return;
    if (e && avatarCropState.pointerId !== null && e.pointerId !== avatarCropState.pointerId) return;
    avatarCropState.dragging = false;
    avatarCropState.pointerId = null;
    avatarCropStage?.classList.remove('is-dragging');
  }

  avatarCropStage?.addEventListener('pointerup', stopAvatarDrag);
  avatarCropStage?.addEventListener('pointercancel', stopAvatarDrag);

  avatarZoomRange?.addEventListener('input', (e) => setAvatarZoom(e.target.value));
  btnAvatarZoomOut?.addEventListener('click', () => setAvatarZoom(avatarCropState.zoom - 0.15));
  btnAvatarZoomIn?.addEventListener('click', () => setAvatarZoom(avatarCropState.zoom + 0.15));
  btnAvatarZoomReset?.addEventListener('click', () => {
    avatarCropState.offsetX = 0;
    avatarCropState.offsetY = 0;
    setAvatarZoom(1);
  });

  btnCloseAvatarCrop?.addEventListener('click', closeAvatarCropModal);
  btnAvatarCropCancel?.addEventListener('click', closeAvatarCropModal);
  avatarCropOverlay?.addEventListener('click', (event) => {
    if (event.target === avatarCropOverlay) closeAvatarCropModal();
  });
  btnAvatarRepick?.addEventListener('click', () => {
    activeProfilePhotoInput?.click();
  });

  btnAvatarCropSave?.addEventListener('click', async () => {
    const metrics = getAvatarMetrics();
    if (!metrics) return;

    const outCanvas = document.createElement('canvas');
    outCanvas.width = AVATAR_EXPORT_SIZE;
    outCanvas.height = AVATAR_EXPORT_SIZE;
    const outCtx = outCanvas.getContext('2d');
    if (!outCtx) return;

    const ratio = AVATAR_EXPORT_SIZE / AVATAR_STAGE_SIZE;
    outCtx.fillStyle = '#ffffff';
    outCtx.fillRect(0, 0, AVATAR_EXPORT_SIZE, AVATAR_EXPORT_SIZE);
    outCtx.drawImage(
      metrics.img,
      metrics.dx * ratio,
      metrics.dy * ratio,
      metrics.drawW * ratio,
      metrics.drawH * ratio
    );

    const saveLabel = btnAvatarCropSave.querySelector('span');
    btnAvatarCropSave.disabled = true;
    if (saveLabel) saveLabel.textContent = 'Menyimpan...';

    try {
      const blob = await new Promise((resolve) => outCanvas.toBlob(resolve, 'image/jpeg', 0.92));
      if (!blob) throw new Error('Gagal memproses ukuran foto profil.');
      const croppedFile = new File([blob], 'avatar-profil.jpg', { type: 'image/jpeg' });
      const uploaded = await handleAvatarUpload(croppedFile);
      if (uploaded) closeAvatarCropModal();
    } catch (err) {
      showToast(err.message || 'Gagal memproses foto profil.');
    } finally {
      btnAvatarCropSave.disabled = false;
      if (saveLabel) saveLabel.textContent = 'Simpan Foto';
    }
  });

  async function handleAvatarUpload(file) {
    if (!file) return false;
    const formData = new FormData();
    formData.append('avatar', file);
    try {
      const res = await apiRequest('/api/profile/avatar', {
        method: 'POST',
        body: formData,
        isFormData: true
      });
      applyBootstrap(res.bootstrap, false);
      showToast(res.message);
      return true;
    } catch (err) {
      showToast(err.message);
      return false;
    }
  }

  ['profilePhotoInput', 'guruProfilePhotoInput', 'piketProfilePhotoInput', 'waliProfilePhotoInput'].forEach((id) => {
    const input = document.getElementById(id);
    input?.addEventListener('change', (e) => {
      const file = e.target.files?.[0];
      openAvatarCropModal(file);
      input.value = '';
    });
  });

  // ==========================================
  // 4. MODAL QR CODE BERSAMA
  // ==========================================
  const sharedQrModalOverlay = document.getElementById('sharedQrModalOverlay');
  const btnCloseSharedQr = document.getElementById('btnCloseSharedQr');
  const btnCloseSharedQrBottom = document.getElementById('btnCloseSharedQrBottom');

  function openSharedQrModal(item, keepToast = false) {
    if (!item) return;
    if (!keepToast) hideToast();
    setText('sharedQrTitle', item.isScanned ? 'QR Code Sudah Terpakai' : 'QR Code Dispensasi Aktif');
    setText('sharedQrTokenCode', item.qrToken || '-');
    setText('sharedQrStudentName', item.studentName || '-');
    setText('sharedQrClassReason', `${item.className || '-'} • ${item.title || '-'}`);
    setText('sharedQrValidity', `${item.date || '-'} • ${item.timeRange || '-'}`);
    setText('sharedQrIssuer', item.deciderLabel || 'Guru Piket');
    sharedQrModalOverlay.hidden = false;
  }

  function closeSharedQrModal() {
    sharedQrModalOverlay.hidden = true;
  }

  btnCloseSharedQr?.addEventListener('click', closeSharedQrModal);
  btnCloseSharedQrBottom?.addEventListener('click', closeSharedQrModal);
  sharedQrModalOverlay?.addEventListener('click', (event) => {
    if (event.target === sharedQrModalOverlay) closeSharedQrModal();
  });

  // ==========================================
  // 5. DASHBOARD SISWA
  // ==========================================
  const pageBeranda = document.getElementById('pageBeranda');
  const pagePengajuan = document.getElementById('pagePengajuan');
  const pageStatus = document.getElementById('pageStatus');
  const pageRiwayat = document.getElementById('pageRiwayat');
  const pageProfil = document.getElementById('pageProfil');
  const siswaNavItems = document.querySelectorAll('#dashboardSiswaView .bottom-nav-item');
  const siswaGoPageButtons = document.querySelectorAll('#dashboardSiswaView [data-go-page]');
  const statusListContainer = document.getElementById('statusListContainer');
  const riwayatListContainer = document.getElementById('riwayatListContainer');
  const riwayatFilterBar = document.getElementById('riwayatFilterBar');

  const dispenForm = document.getElementById('dispenForm');
  const jenisDispen = document.getElementById('jenisDispen');
  const jenisDispenBox = document.getElementById('jenisDispenBox');
  const jenisDispenDisplay = document.getElementById('jenisDispenDisplay');
  const tanggalDispen = document.getElementById('tanggalDispen');
  const waktuDispen = document.getElementById('waktuDispen');
  const alasanDispen = document.getElementById('alasanDispen');
  const charCount = document.getElementById('charCount');
  const dropZone = document.getElementById('dropZone');
  const lampiranInput = document.getElementById('lampiranInput');
  const uploadPlaceholder = document.getElementById('uploadPlaceholder');
  const uploadPreview = document.getElementById('uploadPreview');
  const fileNameText = document.getElementById('fileNameText');
  const fileSizeText = document.getElementById('fileSizeText');
  const btnRemoveFile = document.getElementById('btnRemoveFile');
  const dispenAlert = document.getElementById('dispenAlert');
  const btnSubmitDispen = document.getElementById('btnSubmitDispen');
  let selectedFile = null;

  jenisDispen?.addEventListener('change', () => syncSelectDisplay(jenisDispen, jenisDispenDisplay, jenisDispenBox));
  dispenForm?.addEventListener('reset', () => setTimeout(() => syncSelectDisplay(jenisDispen, jenisDispenDisplay, jenisDispenBox), 0));
  syncSelectDisplay(jenisDispen, jenisDispenDisplay, jenisDispenBox);

  if (tanggalDispen && !tanggalDispen.value) {
    tanggalDispen.value = new Date().toISOString().slice(0, 10);
  }

  alasanDispen?.addEventListener('input', () => {
    charCount.textContent = String(alasanDispen.value.length);
  });

  function formatBytes(bytes) {
    if (!bytes) return '0 B';
    if (bytes < 1024) return `${bytes} B`;
    if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
    return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
  }

  function setUploadFile(file) {
    if (!file) return;
    if (!['application/pdf', 'image/jpeg', 'image/png'].includes(file.type)) {
      dispenAlert.textContent = 'Format file tidak didukung. Gunakan PDF, JPG, atau PNG.';
      dispenAlert.className = 'alert-box error';
      dispenAlert.hidden = false;
      return;
    }
    if (file.size > 5 * 1024 * 1024) {
      dispenAlert.textContent = 'Ukuran file melebihi batas maksimal 5MB.';
      dispenAlert.className = 'alert-box error';
      dispenAlert.hidden = false;
      return;
    }
    dispenAlert.hidden = true;
    selectedFile = file;
    fileNameText.textContent = file.name;
    fileSizeText.textContent = formatBytes(file.size);
    uploadPlaceholder.hidden = true;
    uploadPreview.hidden = false;
  }

  function resetUploadZone() {
    selectedFile = null;
    if (lampiranInput) lampiranInput.value = '';
    uploadPlaceholder.hidden = false;
    uploadPreview.hidden = true;
  }

  dropZone?.addEventListener('click', (e) => {
    if (e.target.closest('#btnRemoveFile')) return;
    lampiranInput.click();
  });
  dropZone?.addEventListener('keydown', (e) => {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault();
      lampiranInput.click();
    }
  });
  lampiranInput?.addEventListener('change', (e) => setUploadFile(e.target.files?.[0]));
  btnRemoveFile?.addEventListener('click', (e) => {
    e.stopPropagation();
    resetUploadZone();
  });
  dropZone?.addEventListener('dragover', (e) => {
    e.preventDefault();
    dropZone.classList.add('dragover');
  });
  dropZone?.addEventListener('dragleave', () => dropZone.classList.remove('dragover'));
  dropZone?.addEventListener('drop', (e) => {
    e.preventDefault();
    dropZone.classList.remove('dragover');
    setUploadFile(e.dataTransfer?.files?.[0]);
  });

  dispenForm?.addEventListener('submit', async (e) => {
    e.preventDefault();
    dispenAlert.hidden = true;
    btnSubmitDispen.disabled = true;

    try {
      const formData = new FormData();
      formData.append('category', jenisDispen.value);
      formData.append('dispensation_date', tanggalDispen.value);
      formData.append('time_range', waktuDispen.value.trim());
      formData.append('reason', alasanDispen.value.trim());
      if (selectedFile) formData.append('lampiran', selectedFile);

      const res = await apiRequest('/api/siswa/dispensations', {
        method: 'POST',
        body: formData,
        isFormData: true
      });

      dispenForm.reset();
      tanggalDispen.value = new Date().toISOString().slice(0, 10);
      charCount.textContent = '0';
      resetUploadZone();
      syncSelectDisplay(jenisDispen, jenisDispenDisplay, jenisDispenBox);

      applyBootstrap(res.bootstrap, false);
      switchSiswaPage('status');
      showToast(res.message);
    } catch (err) {
      dispenAlert.textContent = err.message;
      dispenAlert.className = 'alert-box error';
      dispenAlert.hidden = false;
    } finally {
      btnSubmitDispen.disabled = false;
    }
  });

  function renderSiswaDashboard() {
    const dash = state.bootstrap?.dashboard;
    if (!dash || state.bootstrap?.user?.role !== 'siswa') return;

    setText('countMenunggu', dash.stats?.pending ?? 0);
    setText('countDisetujui', dash.stats?.approved ?? 0);
    setText('countDitolak', dash.stats?.rejected ?? 0);

    const items = dash.items || [];
    const activeItems = items.filter((i) => i.status === 'pending' || (i.status === 'approved' && !i.isScanned));
    setText('activeProcessCount', activeItems.length);

    const checkMiniSvg = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"></polyline></svg>';

    if (!activeItems.length) {
      statusListContainer.innerHTML = `
        <div class="empty-status-box">
          <p>Tidak ada pengajuan dispensasi yang sedang aktif diproses.</p>
          <button type="button" class="btn-empty-cta" data-go-page-inline="pengajuan">Buat Pengajuan Baru</button>
        </div>`;
    } else {
      statusListContainer.innerHTML = activeItems
        .map((item) => {
          const isPending = item.status === 'pending';
          const badgeCls = isPending ? '' : 'approved';
          const badgeLabel = isPending ? 'Diproses Piket' : 'QR Aktif';
          const actionBtn = isPending
            ? `<button type="button" class="btn-cancel-dispen" data-siswa-cancel="${item.id}">Batalkan</button>`
            : `<button type="button" class="btn-prw-qr" data-siswa-qr="${item.id}">Lihat QR (${escapeHtml(item.qrToken)})</button>`;

          return `
            <article class="status-item-card" data-id="${item.id}">
              <div class="status-card-top">
                <div class="status-card-info">
                  <div class="status-cat-icon" aria-hidden="true">${getCategorySvg(item.category)}</div>
                  <div class="status-title-group">
                    <h3>${escapeHtml(item.title)}</h3>
                    <time>${escapeHtml(item.date)} • ${escapeHtml(item.timeRange)}</time>
                  </div>
                </div>
                <span class="status-badge-process ${badgeCls}">${escapeHtml(badgeLabel)}</span>
              </div>

              <div class="status-stepper" aria-label="Progres pengajuan">
                <div class="step-node done">
                  <span class="step-circle" aria-hidden="true">${checkMiniSvg}</span>
                  <span class="step-label">Diajukan</span>
                </div>
                <div class="step-connector active"></div>
                <div class="step-node ${isPending ? 'current' : 'done'}">
                  <span class="step-circle" aria-hidden="true">${isPending ? '' : checkMiniSvg}</span>
                  <span class="step-label">Guru Piket</span>
                </div>
                <div class="step-connector ${isPending ? '' : 'active'}"></div>
                <div class="step-node ${isPending ? 'pending' : 'current'}">
                  <span class="step-circle" aria-hidden="true"></span>
                  <span class="step-label">${isPending ? 'QR Terbit' : 'Scan Mapel'}</span>
                </div>
              </div>

              <div class="status-card-footer">
                <div class="status-wait-info">
                  <span>${escapeHtml(isPending ? 'Menunggu keputusan Guru Piket' : (item.decisionNote || 'Tunjukkan QR ke Guru Mapel'))}</span>
                </div>
                ${actionBtn}
              </div>
            </article>`;
        })
        .join('');
    }

    const finished = items.filter((i) => i.status === 'approved' || i.status === 'rejected');
    setText('riwayatApprovedCount', finished.filter((i) => i.status === 'approved').length);
    setText('riwayatRejectedCount', finished.filter((i) => i.status === 'rejected').length);

    const filtered = state.siswaFilter === 'all' ? finished : finished.filter((i) => i.status === state.siswaFilter);
    if (!filtered.length) {
      riwayatListContainer.innerHTML = '<div class="empty-status-box"><p>Belum ada riwayat pengajuan pada kategori ini.</p></div>';
      return;
    }

    const grouped = {};
    filtered.forEach((item) => {
      const heading = (item.monthLabel || 'PERIODE').toUpperCase();
      if (!grouped[heading]) grouped[heading] = [];
      grouped[heading].push(item);
    });

    const chevronSvg = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><polyline points="6 9 12 15 18 9"></polyline></svg>';
    let htmlOut = '';
    Object.entries(grouped).forEach(([monthHeading, list]) => {
      htmlOut += `<div class="month-group-label">${escapeHtml(monthHeading)}</div>`;
      list.forEach((item) => {
        const isApproved = item.status === 'approved';
        const cardKey = `siswa-${item.id}`;
        const isCollapsed = state.collapsedCards.has(cardKey);
        const scanNote = item.isScanned ? ` • Sudah discan oleh ${item.latestScanTeacher || 'Guru Mapel'}` : '';
        const noteText = isApproved
          ? `${item.decisionNote || 'Dispensasi disetujui Guru Piket.'}${scanNote}`
          : (item.rejectReason || 'Pengajuan ditolak Guru Piket.');
        const primaryBtn = isApproved
          ? `<button type="button" class="btn-prw-qr" data-siswa-qr="${item.id}">Lihat QR Dispen</button>`
          : `<button type="button" class="btn-history-outline" data-siswa-resubmit="${item.id}">Ajukan Ulang</button>`;

        htmlOut += `
          <article class="history-card ${isCollapsed ? 'collapsed' : ''}" data-history-id="${item.id}">
            <div class="history-card-top" data-toggle-card="${cardKey}">
              <div class="history-card-left">
                <div class="history-cat-icon" aria-hidden="true">${getCategorySvg(item.category)}</div>
                <div class="history-title-wrap">
                  <h3>${escapeHtml(item.title)}</h3>
                  <time>${escapeHtml(item.date)} • ${escapeHtml(item.timeRange)}</time>
                </div>
              </div>
              <div class="history-card-right">
                <span class="history-badge ${item.status}">${escapeHtml(item.statusLabel)}</span>
                <span class="history-chevron" aria-hidden="true">${chevronSvg}</span>
              </div>
            </div>
            <div class="history-card-details">
              <div class="detail-block">
                <span class="detail-label">DIPUTUSKAN</span>
                <span class="detail-value-bold">${escapeHtml(item.decidedAt || '-')} • ${escapeHtml(item.deciderName || 'Guru Piket')}</span>
              </div>
              <div class="detail-block">
                <span class="detail-label">CATATAN</span>
                <span class="detail-value-text">${escapeHtml(noteText)}</span>
              </div>
              <div class="prw-actions-row">
                ${primaryBtn}
                <a class="btn-history-outline pd-attachment-download" href="${escapeHtml(item.receiptUrl)}">Unduh Bukti</a>
              </div>
            </div>
          </article>`;
      });
    });
    riwayatListContainer.innerHTML = htmlOut;
  }

  statusListContainer?.addEventListener('click', (event) => {
    const emptyBtn = event.target.closest('[data-go-page-inline]');
    if (emptyBtn) {
      switchSiswaPage(emptyBtn.dataset.goPageInline);
      return;
    }

    const cancelBtn = event.target.closest('[data-siswa-cancel]');
    if (cancelBtn) {
      const id = Number(cancelBtn.dataset.siswaCancel);
      openConfirmDialog({
        title: 'Batalkan pengajuan?',
        message: 'Pengajuan ini akan dibatalkan dan dihapus dari antrean Guru Piket.',
        confirmLabel: 'Batalkan',
        cancelLabel: 'Tutup',
        onConfirm: async () => {
          try {
            const res = await apiRequest(`/api/siswa/dispensations/${id}/cancel`, { method: 'POST' });
            applyBootstrap(res.bootstrap, false);
            showToast(res.message);
          } catch (err) {
            showToast(err.message);
          }
        }
      });
      return;
    }

    const qrBtn = event.target.closest('[data-siswa-qr]');
    if (qrBtn) {
      const id = Number(qrBtn.dataset.siswaQr);
      const item = (state.bootstrap?.dashboard?.items || []).find((i) => i.id === id);
      openSharedQrModal(item);
    }
  });

  riwayatListContainer?.addEventListener('click', (event) => {
    const toggleTop = event.target.closest('[data-toggle-card]');
    if (toggleTop) {
      const key = toggleTop.dataset.toggleCard;
      if (state.collapsedCards.has(key)) state.collapsedCards.delete(key);
      else state.collapsedCards.add(key);
      renderSiswaDashboard();
      return;
    }

    const qrBtn = event.target.closest('[data-siswa-qr]');
    if (qrBtn) {
      const id = Number(qrBtn.dataset.siswaQr);
      const item = (state.bootstrap?.dashboard?.items || []).find((i) => i.id === id);
      openSharedQrModal(item);
      return;
    }

    const resubmitBtn = event.target.closest('[data-siswa-resubmit]');
    if (resubmitBtn) {
      const id = Number(resubmitBtn.dataset.siswaResubmit);
      const item = (state.bootstrap?.dashboard?.items || []).find((i) => i.id === id);
      if (!item) return;
      jenisDispen.value = item.category || 'lainnya';
      syncSelectDisplay(jenisDispen, jenisDispenDisplay, jenisDispenBox);
      alasanDispen.value = item.reason || item.title;
      charCount.textContent = String(alasanDispen.value.length);
      switchSiswaPage('pengajuan');
      showToast('Silakan lengkapi lampiran lalu kirim ulang.');
    }
  });

  riwayatFilterBar?.addEventListener('click', (event) => {
    const btn = event.target.closest('[data-filter]');
    if (!btn) return;
    state.siswaFilter = btn.dataset.filter;
    riwayatFilterBar.querySelectorAll('.filter-pill').forEach((p) => {
      const active = p === btn;
      p.classList.toggle('active', active);
      p.setAttribute('aria-selected', String(active));
    });
    centerFilterPill(btn);
    renderSiswaDashboard();
  });

  function switchSiswaPage(pageKey, isRetap = false) {
    siswaNavItems.forEach((nav) => nav.classList.toggle('active', nav.dataset.tab === pageKey));
    pageBeranda.hidden = pageKey !== 'beranda';
    pagePengajuan.hidden = pageKey !== 'pengajuan';
    pageStatus.hidden = pageKey !== 'status';
    pageRiwayat.hidden = pageKey !== 'riwayat';
    pageProfil.hidden = pageKey !== 'profil';
    if (pageKey === 'status' || pageKey === 'riwayat') refreshBootstrap();
    scrollViewToTop(dashboardSiswaView, isRetap);
  }

  siswaGoPageButtons.forEach((btn) => btn.addEventListener('click', () => switchSiswaPage(btn.dataset.goPage)));
  siswaNavItems.forEach((item) => item.addEventListener('click', () => switchSiswaPage(item.dataset.tab, item.classList.contains('active'))));
  document.getElementById('btnSidebarToggle')?.addEventListener('click', () => openQuickMenu('siswa'));
  document.getElementById('btnSiswaNotif')?.addEventListener('click', openNotifSheet);
  document.getElementById('btnSiswaLang')?.addEventListener('click', () => showToast('Bahasa aktif: Indonesia (ID)'));
  document.getElementById('btnProfileSettings')?.addEventListener('click', () => openSettingsSheet(document.getElementById('profilePhotoInput')));
  document.getElementById('btnLogoutProfile')?.addEventListener('click', () => openConfirmDialog({ title: 'Keluar dari akun?', message: 'Kamu tetap bisa masuk kembali kapan saja.', confirmLabel: 'Keluar', onConfirm: performLogout }));

  // ==========================================
  // 6. DASHBOARD GURU MAPEL (SCAN & VALIDASI QR)
  // ==========================================
  const pageGuruBeranda = document.getElementById('pageGuruBeranda');
  const pageGuruScanQr = document.getElementById('pageGuruScanQr');
  const pageGuruStatus = document.getElementById('pageGuruStatus');
  const pageGuruRiwayat = document.getElementById('pageGuruRiwayat');
  const pageGuruProfil = document.getElementById('pageGuruProfil');
  const guruNavItems = document.querySelectorAll('#dashboardGuruMapelView .guru-nav-item');
  const guruGoPageButtons = document.querySelectorAll('#dashboardGuruMapelView [data-guru-page]');
  const guruRecentList = document.getElementById('guruRecentList');
  const guruStatusListContainer = document.getElementById('guruStatusListContainer');
  const guruRiwayatListContainer = document.getElementById('guruRiwayatListContainer');
  const guruRiwayatFilterBar = document.getElementById('guruRiwayatFilterBar');

  const qrManualForm = document.getElementById('qrManualForm');
  const qrManualCodeInput = document.getElementById('qrManualCodeInput');
  const btnValidateQrToken = document.getElementById('btnValidateQrToken');
  const qrQuickApprovedChips = document.getElementById('qrQuickApprovedChips');

  const qrVideoFeed = document.getElementById('qrVideoFeed');
  const qrCamDot = document.getElementById('qrCamDot');
  const qrCamStatusText = document.getElementById('qrCamStatusText');
  const qrTargetBox = document.getElementById('qrTargetBox');
  const btnSwitchCamera = document.getElementById('btnSwitchCamera');
  const btnToggleFlash = document.getElementById('btnToggleFlash');
  const btnReloadCamera = document.getElementById('btnReloadCamera');
  const btnUploadQrGallery = document.getElementById('btnUploadQrGallery');
  const qrGalleryInput = document.getElementById('qrGalleryInput');
  const btnToggleAutoScan = document.getElementById('btnToggleAutoScan');
  const autoScanLabel = document.getElementById('autoScanLabel');

  const guruDetailSheetOverlay = document.getElementById('guruDetailSheetOverlay');
  const guruRiwayatDetailOverlay = document.getElementById('guruRiwayatDetailOverlay');
  const qrResultOverlay = document.getElementById('qrResultOverlay');
  const btnConfirmStudentQr = document.getElementById('btnConfirmStudentQr');

  let activeQrStream = null;
  let cameraFacingMode = 'environment';
  let autoScanEnabled = true;

  function stopQrCamera() {
    if (activeQrStream) {
      activeQrStream.getTracks().forEach((t) => t.stop());
      activeQrStream = null;
    }
    if (qrVideoFeed) {
      qrVideoFeed.srcObject = null;
      qrVideoFeed.hidden = true;
    }
    if (qrCamStatusText) qrCamStatusText.textContent = 'Kamera Siap';
    qrCamDot?.classList.remove('live');
  }

  async function startQrCamera() {
    if (!navigator.mediaDevices?.getUserMedia) {
      qrCamStatusText.textContent = 'Mode Simulasi QR';
      return;
    }
    stopQrCamera();
    qrCamStatusText.textContent = 'Memuat Kamera...';
    try {
      activeQrStream = await navigator.mediaDevices.getUserMedia({ video: { facingMode: cameraFacingMode }, audio: false });
      qrVideoFeed.srcObject = activeQrStream;
      qrVideoFeed.hidden = false;
      await qrVideoFeed.play().catch(() => {});
      qrCamStatusText.textContent = 'Kamera Aktif';
      qrCamDot?.classList.add('live');
    } catch (err) {
      qrCamStatusText.textContent = 'Mode Input / Cepat QR';
    }
  }

  async function lookupAndShowQrModal(rawToken) {
    const token = String(rawToken || '').trim().toUpperCase();
    if (!token) {
      showToast('Masukkan kode QR terlebih dahulu (contoh: DSP-2026-8790).');
      return;
    }

    btnValidateQrToken.disabled = true;
    try {
      const res = await apiRequest('/api/guru-mapel/scans/lookup', {
        method: 'POST',
        body: { qr_token: token }
      });
      const item = res.dispensation;
      state.pendingQrScanItem = item;
      setText('qrResToken', item.qrToken || token);
      setText('qrResStudentName', item.studentName);
      setText('qrResClassNis', `${item.className} • NIS ${item.studentIdentity}`);
      setText('qrResTimeSlot', `${item.date} • ${item.timeRange}`);
      setText('qrResReason', item.title);
      setText('qrResPiket', item.deciderLabel || 'Guru Piket');
      btnConfirmStudentQr.disabled = item.scannedByViewer;
      btnConfirmStudentQr.querySelector('span').textContent = item.scannedByViewer
        ? 'Sudah Anda Konfirmasi'
        : 'Konfirmasi Siswa';
      qrResultOverlay.hidden = false;
    } catch (err) {
      showToast(err.message);
    } finally {
      btnValidateQrToken.disabled = false;
    }
  }

  qrManualForm?.addEventListener('submit', (e) => {
    e.preventDefault();
    lookupAndShowQrModal(qrManualCodeInput.value);
  });

  qrQuickApprovedChips?.addEventListener('click', (event) => {
    const chip = event.target.closest('[data-quick-qr]');
    if (!chip) return;
    qrManualCodeInput.value = chip.dataset.quickQr;
    lookupAndShowQrModal(chip.dataset.quickQr);
  });

  qrTargetBox?.addEventListener('click', () => {
    const approved = state.bootstrap?.dashboard?.approvedItems || [];
    const candidate = approved.find((i) => !i.scannedByViewer) || approved[0];
    if (!candidate?.qrToken) {
      showToast('Belum ada QR Code aktif dari Guru Piket.');
      return;
    }
    qrManualCodeInput.value = candidate.qrToken;
    lookupAndShowQrModal(candidate.qrToken);
  });

  btnConfirmStudentQr?.addEventListener('click', async () => {
    const item = state.pendingQrScanItem;
    if (!item?.qrToken) return;
    btnConfirmStudentQr.disabled = true;
    try {
      const res = await apiRequest('/api/guru-mapel/scans', {
        method: 'POST',
        body: { qr_token: item.qrToken }
      });
      qrResultOverlay.hidden = true;
      state.pendingQrScanItem = null;
      applyBootstrap(res.bootstrap, false);
      showToast(res.message);
    } catch (err) {
      showToast(err.message);
    } finally {
      btnConfirmStudentQr.disabled = false;
    }
  });

  btnSwitchCamera?.addEventListener('click', () => {
    cameraFacingMode = cameraFacingMode === 'environment' ? 'user' : 'environment';
    startQrCamera();
  });
  btnReloadCamera?.addEventListener('click', startQrCamera);
  btnToggleFlash?.addEventListener('click', () => showToast('Lampu kilat hanya tersedia pada kamera perangkat mobile yang mendukung.'));
  btnUploadQrGallery?.addEventListener('click', () => qrGalleryInput.click());
  qrGalleryInput?.addEventListener('change', () => {
    const approved = state.bootstrap?.dashboard?.approvedItems || [];
    const candidate = approved.find((i) => !i.scannedByViewer) || approved[0];
    if (candidate?.qrToken) lookupAndShowQrModal(candidate.qrToken);
    else showToast('Belum ada QR aktif untuk dipindai.');
    qrGalleryInput.value = '';
  });
  btnToggleAutoScan?.addEventListener('click', () => {
    autoScanEnabled = !autoScanEnabled;
    btnToggleAutoScan.classList.toggle('active', autoScanEnabled);
    autoScanLabel.textContent = autoScanEnabled ? 'Auto Scan Aktif' : 'Auto Scan Mati';
  });

  function closeGuruDetailSheet() { guruDetailSheetOverlay.hidden = true; }
  function closeGuruRiwayatDetail() { guruRiwayatDetailOverlay.hidden = true; }
  function closeQrValidationModal() { qrResultOverlay.hidden = true; }

  document.getElementById('btnCloseGvDetail')?.addEventListener('click', closeGuruDetailSheet);
  document.getElementById('btnCloseGvDetailBottom')?.addEventListener('click', closeGuruDetailSheet);
  guruDetailSheetOverlay?.addEventListener('click', (e) => { if (e.target === guruDetailSheetOverlay) closeGuruDetailSheet(); });
  document.getElementById('btnCloseGrDetail')?.addEventListener('click', closeGuruRiwayatDetail);
  document.getElementById('btnCloseGrDetailBottom')?.addEventListener('click', closeGuruRiwayatDetail);
  guruRiwayatDetailOverlay?.addEventListener('click', (e) => { if (e.target === guruRiwayatDetailOverlay) closeGuruRiwayatDetail(); });
  document.getElementById('btnCloseQrResult')?.addEventListener('click', closeQrValidationModal);
  qrResultOverlay?.addEventListener('click', (e) => { if (e.target === qrResultOverlay) closeQrValidationModal(); });

  function renderGuruMapelDashboard() {
    const dash = state.bootstrap?.dashboard;
    if (!dash || state.bootstrap?.user?.role !== 'guru_mapel') return;

    const approvedItems = dash.approvedItems || [];
    const historyItems = dash.historyItems || [];
    const myScans = dash.myScans || [];

    // Quick chips di Scan QR
    if (qrQuickApprovedChips) {
      qrQuickApprovedChips.innerHTML = approvedItems.slice(0, 4).map((item) => `
        <button type="button" class="qr-quick-chip" data-quick-qr="${escapeHtml(item.qrToken)}">
          ${escapeHtml(item.qrToken)} · ${escapeHtml(item.studentName)}
        </button>`).join('') || '<span class="qr-time-subtext">Belum ada QR aktif saat ini.</span>';
    }

    // Recent di Beranda
    if (!approvedItems.length) {
      guruRecentList.innerHTML = '<div class="empty-status-box"><p>Belum ada izin dispensasi yang di-ACC Guru Piket.</p></div>';
    } else {
      guruRecentList.innerHTML = approvedItems.slice(0, 4).map((item) => `
        <article class="guru-submission-item" data-submission-id="${item.id}">
          <div class="g-student-avatar" aria-hidden="true">${getStudentAvatarSvg()}</div>
          <div class="g-submission-info">
            <h4>${escapeHtml(item.studentName)}</h4>
            <p class="g-sub-meta">${escapeHtml(item.className)} <span>•</span> ${escapeHtml(item.title)}</p>
            <time class="g-sub-time">${escapeHtml(item.qrToken)} • ${item.scannedByViewer ? 'Sudah Anda pindai' : 'Siap scan'}</time>
          </div>
          <div class="g-submission-actions">
            <span class="g-status-pill ${item.scannedByViewer ? 'scanned' : 'approved'}">${item.scannedByViewer ? 'Sudah Scan' : 'ACC Piket'}</span>
            <button type="button" class="btn-eye-circle" data-gv-detail="${item.id}" aria-label="Lihat detail ${escapeHtml(item.studentName)}">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
            </button>
          </div>
        </article>`).join('');
    }

    // Status tab
    const checkSvg = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"></polyline></svg>';
    const docSvg = '<svg width="21" height="21" viewBox="0 0 24 24" fill="currentColor"><path d="M14 2H6c-1.1 0-2 .9-2 2v16c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V8l-6-6zm-1 7V3.5L18.5 9H13z" /></svg>';

    if (!approvedItems.length) {
      guruStatusListContainer.innerHTML = '<div class="empty-status-box"><p>Belum ada dispensasi aktif ACC Guru Piket.</p></div>';
    } else {
      guruStatusListContainer.innerHTML = approvedItems.map((item) => `
        <article class="gv-item-card" data-gv-id="${item.id}">
          <div class="gv-card-top">
            <div class="gv-card-left">
              <div class="gv-doc-icon" aria-hidden="true">${docSvg}</div>
              <div class="gv-student-info">
                <h3>${escapeHtml(item.studentName)}</h3>
                <p class="gv-sub-meta">${escapeHtml(item.className)} <span>•</span> ${escapeHtml(item.title)}</p>
                <time>${escapeHtml(item.date)} • ${escapeHtml(item.timeRange)}</time>
              </div>
            </div>
            <span class="gv-status-pill ${item.scannedByViewer ? 'scanned' : 'approved'}">${item.scannedByViewer ? 'Sudah Scan' : 'Siap Scan'}</span>
          </div>

          <div class="gv-stepper" aria-label="Progres persetujuan">
            <div class="gv-step-node">
              <span class="gv-step-circle" aria-hidden="true">${checkSvg}</span>
              <span class="gv-step-label active">Diajukan</span>
            </div>
            <div class="gv-step-line active"></div>
            <div class="gv-step-node">
              <span class="gv-step-circle" aria-hidden="true">${checkSvg}</span>
              <span class="gv-step-label active">ACC Piket</span>
            </div>
            <div class="gv-step-line ${item.scannedByViewer ? 'active' : ''}"></div>
            <div class="gv-step-node">
              <span class="gv-step-circle" aria-hidden="true">${item.scannedByViewer ? checkSvg : ''}</span>
              <span class="gv-step-label ${item.scannedByViewer ? 'active' : ''}">Scan Mapel</span>
            </div>
          </div>

          <div class="gv-card-footer">
            <div class="gv-note-pill">Kode QR: ${escapeHtml(item.qrToken)} • ${escapeHtml(item.deciderLabel || 'Guru Piket')}</div>
            <div class="prw-actions-row">
              <button type="button" class="btn-gv-detail" data-gv-detail="${item.id}">Lihat Detail →</button>
              <button type="button" class="btn-prw-qr" data-gv-scan="${escapeHtml(item.qrToken)}">${item.scannedByViewer ? 'Sudah Dipindai' : 'Validasi QR'}</button>
            </div>
          </div>
        </article>`).join('');
    }

    // Riwayat tab
    setText('grApprovedCount', dash.stats?.approved ?? 0);
    setText('grRejectedCount', dash.stats?.rejected ?? 0);

    let listToShow = [];
    if (state.guruRiwayatFilter === 'scanned') {
      listToShow = myScans.map((s) => ({
        id: s.dispensationId,
        monthLabel: (s.date || '').replace(/^\d+\s+/, '') || 'SCAN SAYA',
        studentName: s.studentName,
        className: s.className,
        title: s.reason,
        date: s.date,
        status: 'approved',
        statusLabel: 'Sudah Scan Saya',
        decidedAt: s.scannedAt,
        deciderLabel: `${s.subjectName} (${s.qrToken})`,
        note: s.notes
      }));
    } else {
      listToShow = state.guruRiwayatFilter === 'all'
        ? historyItems
        : historyItems.filter((i) => i.status === state.guruRiwayatFilter);
    }

    if (!listToShow.length) {
      guruRiwayatListContainer.innerHTML = '<div class="empty-status-box"><p>Belum ada riwayat pada filter ini.</p></div>';
      return;
    }

    const calendarSvg = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>';
    const chevronSvg = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="6 9 12 15 18 9"></polyline></svg>';
    const crossSvg = '<svg width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>';

    const grouped = {};
    listToShow.forEach((item) => {
      const heading = (item.monthLabel || 'PERIODE').toUpperCase();
      if (!grouped[heading]) grouped[heading] = [];
      grouped[heading].push(item);
    });

    let htmlOut = '';
    Object.entries(grouped).forEach(([monthHeading, list]) => {
      htmlOut += `<div class="month-group-label">${escapeHtml(monthHeading)}</div>`;
      list.forEach((item) => {
        const isApproved = item.status === 'approved';
        const cardKey = `mapel-${state.guruRiwayatFilter}-${item.id}`;
        const isCollapsed = state.collapsedCards.has(cardKey);
        htmlOut += `
          <article class="gr-history-card ${isCollapsed ? 'collapsed' : ''}" data-gr-card-id="${item.id}">
            <div class="gr-card-top" data-toggle-gr="${cardKey}">
              <div class="gr-card-left">
                <div class="gr-student-avatar" aria-hidden="true">${getStudentAvatarSvg()}</div>
                <div class="gr-student-info">
                  <h4>${escapeHtml(item.studentName)}</h4>
                  <p class="gr-sub-meta">${escapeHtml(item.className)} <span>•</span> ${escapeHtml(item.title)}</p>
                  <div class="gr-date-row">${calendarSvg}<time>${escapeHtml(item.date)}</time></div>
                </div>
              </div>
              <span class="gr-status-pill ${item.status}"><span>${escapeHtml(item.statusLabel)}</span>${chevronSvg}</span>
            </div>
            <div class="gr-card-body">
              <div class="gr-decision-row">
                <span class="gr-decision-icon ${item.status}" aria-hidden="true">${isApproved ? checkSvg : crossSvg}</span>
                <div class="gr-decision-text">
                  <strong>${escapeHtml(item.deciderLabel || 'Guru Piket')}</strong>
                  <time>${escapeHtml(item.decidedAt || '-')}</time>
                </div>
              </div>
              <div class="gr-card-footer">
                <button type="button" class="btn-gr-detail" data-gr-detail="${item.id}"><span>Lihat Detail</span><span aria-hidden="true">→</span></button>
              </div>
            </div>
          </article>`;
      });
    });

    guruRiwayatListContainer.innerHTML = htmlOut;
  }

  document.getElementById('dashboardGuruMapelView')?.addEventListener('click', (event) => {
    const toggleGr = event.target.closest('[data-toggle-gr]');
    if (toggleGr) {
      const key = toggleGr.dataset.toggleGr;
      if (state.collapsedCards.has(key)) state.collapsedCards.delete(key);
      else state.collapsedCards.add(key);
      renderGuruMapelDashboard();
      return;
    }

    const gvBtn = event.target.closest('[data-gv-detail]');
    if (gvBtn) {
      hideToast();
      const id = Number(gvBtn.dataset.gvDetail);
      const item = (state.bootstrap?.dashboard?.approvedItems || []).find((i) => i.id === id);
      if (!item) return;
      setText('gvDetStudentName', item.studentName);
      setText('gvDetClassDate', `${item.className} • ${item.date}`);
      setText('gvDetReason', item.title);
      setText('gvDetQrToken', item.qrToken || '-');
      setText('gvDetTimeSlot', item.timeRange);
      setText('gvDetApprovedBy', item.deciderLabel || 'Guru Piket');
      setText('gvDetNote', item.decisionNote || 'Telah disetujui Guru Piket.');
      guruDetailSheetOverlay.hidden = false;
      return;
    }

    const scanShortcut = event.target.closest('[data-gv-scan]');
    if (scanShortcut) {
      lookupAndShowQrModal(scanShortcut.dataset.gvScan);
      return;
    }

    const grBtn = event.target.closest('[data-gr-detail]');
    if (grBtn) {
      hideToast();
      const id = Number(grBtn.dataset.grDetail);
      const item = (state.bootstrap?.dashboard?.historyItems || []).find((i) => i.id === id)
        || (state.bootstrap?.dashboard?.approvedItems || []).find((i) => i.id === id);
      if (!item) return;
      setText('grDetStudentName', item.studentName);
      setText('grDetClassReason', `${item.className} • ${item.title}`);
      setText('grDetDate', `${item.date} (${item.timeRange})`);
      setText('grDetDecisionTime', `${item.deciderLabel || 'Guru Piket'} • ${item.decidedAt || '-'}`);
      setText('grDetNote', item.rejectReason || item.decisionNote || '-');
      guruRiwayatDetailOverlay.hidden = false;
    }
  });

  guruRiwayatFilterBar?.addEventListener('click', (event) => {
    const btn = event.target.closest('[data-gr-filter]');
    if (!btn) return;
    state.guruRiwayatFilter = btn.dataset.grFilter;
    guruRiwayatFilterBar.querySelectorAll('.gr-filter-pill').forEach((p) => {
      const active = p === btn;
      p.classList.toggle('active', active);
      p.setAttribute('aria-selected', String(active));
    });
    centerFilterPill(btn);
    renderGuruMapelDashboard();
  });

  function switchGuruPage(pageKey, isRetap = false) {
    guruNavItems.forEach((nav) => nav.classList.toggle('active', nav.dataset.guruTab === pageKey));
    pageGuruBeranda.hidden = pageKey !== 'beranda';
    pageGuruScanQr.hidden = pageKey !== 'scan_qr';
    pageGuruStatus.hidden = pageKey !== 'status';
    pageGuruRiwayat.hidden = pageKey !== 'riwayat';
    pageGuruProfil.hidden = pageKey !== 'profil';
    if (pageKey === 'scan_qr') startQrCamera();
    else stopQrCamera();
    refreshBootstrap();
    scrollViewToTop(dashboardGuruMapelView, isRetap);
  }

  guruGoPageButtons.forEach((btn) => btn.addEventListener('click', () => switchGuruPage(btn.dataset.guruPage)));
  guruNavItems.forEach((item) => item.addEventListener('click', () => switchGuruPage(item.dataset.guruTab, item.classList.contains('active'))));
  document.getElementById('btnGuruSidebarToggle')?.addEventListener('click', () => openQuickMenu('guru_mapel'));
  document.getElementById('btnGuruNotif')?.addEventListener('click', openNotifSheet);
  document.getElementById('btnGuruLang')?.addEventListener('click', () => showToast('Bahasa aktif: Indonesia (ID)'));
  document.getElementById('btnGuruProfileSettings')?.addEventListener('click', () => openSettingsSheet(document.getElementById('guruProfilePhotoInput')));
  document.getElementById('btnGuruLogoutProfile')?.addEventListener('click', () => openConfirmDialog({ title: 'Keluar dari akun?', message: 'Kamu tetap bisa masuk kembali kapan saja.', confirmLabel: 'Keluar', onConfirm: performLogout }));

  // ==========================================
  // 7. DASHBOARD GURU PIKET (PEMUTUS UTAMA & QR)
  // ==========================================
  const pagePiketBeranda = document.getElementById('pagePiketBeranda');
  const pagePiketPengajuan = document.getElementById('pagePiketPengajuan');
  const pagePiketDetail = document.getElementById('pagePiketDetail');
  const pagePiketTolak = document.getElementById('pagePiketTolak');
  const pagePiketQrDispen = document.getElementById('pagePiketQrDispen');
  const pagePiketRiwayat = document.getElementById('pagePiketRiwayat');
  const pagePiketProfil = document.getElementById('pagePiketProfil');

  const piketNavItems = document.querySelectorAll('#dashboardGuruPiketView .piket-nav-item');
  const piketGoPageButtons = document.querySelectorAll('#dashboardGuruPiketView [data-piket-page]');
  const piketRecentList = document.getElementById('piketRecentList');
  const piketPengajuanListContainer = document.getElementById('piketPengajuanListContainer');
  const piketSearchInput = document.getElementById('piketSearchInput');
  const piketFilterBar = document.getElementById('piketFilterBar');
  const piketQrListContainer = document.getElementById('piketQrListContainer');
  const piketRiwayatListContainer = document.getElementById('piketRiwayatListContainer');
  const piketRiwayatFilterBar = document.getElementById('piketRiwayatFilterBar');

  const btnPdApprove = document.getElementById('btnPdApprove');
  const btnPdReject = document.getElementById('btnPdReject');
  const btnViewPiketAttachment = document.getElementById('btnViewPiketAttachment');
  const pdAttachmentCard = document.getElementById('pdAttachmentCard');
  const piketRejectForm = document.getElementById('piketRejectForm');
  const prRejectReasonInput = document.getElementById('prRejectReasonInput');
  const prCharCount = document.getElementById('prCharCount');
  const prRejectAlert = document.getElementById('prRejectAlert');
  const btnPrSubmitReject = document.getElementById('btnPrSubmitReject');
  const piketRiwayatDetailOverlay = document.getElementById('piketRiwayatDetailOverlay');

  function openPiketDetailPage(id) {
    const item = (state.bootstrap?.dashboard?.items || []).find((i) => i.id === id);
    if (!item) return;
    state.activePiketDetailId = id;

    setText('pdStudentInitials', item.studentInitials);
    setText('pdStudentName', item.studentName);
    setText('pdStudentClassNis', `${item.className} • NIS ${item.studentIdentity}`);
    const badge = document.getElementById('pdStatusBadge');
    badge.className = `piket-status-pill ${item.status === 'pending' ? 'waiting' : item.status}`;
    badge.textContent = item.statusLabel;

    setText('pdReasonText', `${item.categoryLabel} — ${item.reason}`);
    setText('pdDateText', item.date);
    setText('pdTimeText', item.timeRange);

    if (item.hasAttachment) {
      pdAttachmentCard.hidden = false;
      setText('pdFileName', item.attachmentName || 'Lampiran_Dispensasi');
      setText('pdFileSize', item.attachmentSizeText);
      btnViewPiketAttachment.disabled = !item.attachmentUrl;
      btnViewPiketAttachment.textContent = item.attachmentUrl ? 'Unduh' : 'Demo';
    } else {
      pdAttachmentCard.hidden = true;
    }

    const isPending = item.status === 'pending';
    document.getElementById('pdActionButtonsGroup').hidden = !isPending;
    setText('pdBannerMessage', isPending
      ? 'Jika disetujui, QR Code otomatis dibuat dan diteruskan ke Siswa, Wali Kelas, dan Guru Mapel.'
      : (item.status === 'approved'
          ? `QR Code aktif: ${item.qrToken} (Diputuskan ${item.decidedAt})`
          : `Ditolak: ${item.rejectReason || '-'}`));

    switchPiketPage('detail');
  }

  btnViewPiketAttachment?.addEventListener('click', () => {
    const item = (state.bootstrap?.dashboard?.items || []).find((i) => i.id === state.activePiketDetailId);
    if (item?.attachmentUrl) window.open(item.attachmentUrl, '_blank', 'noopener');
    else showToast('Lampiran contoh tidak memiliki berkas fisik (data seeder).');
  });

  btnPdApprove?.addEventListener('click', async () => {
    if (!state.activePiketDetailId) return;
    btnPdApprove.disabled = true;
    try {
      const res = await apiRequest(`/api/piket/dispensations/${state.activePiketDetailId}/approve`, { method: 'POST' });
      applyBootstrap(res.bootstrap, false);
      switchPiketPage('qr_dispen');
      openSharedQrModal(res.dispensation);
    } catch (err) {
      showToast(err.message);
    } finally {
      btnPdApprove.disabled = false;
    }
  });

  btnPdReject?.addEventListener('click', () => {
    const item = (state.bootstrap?.dashboard?.items || []).find((i) => i.id === state.activePiketDetailId);
    if (!item) return;
    setText('prStudentInitials', item.studentInitials);
    setText('prStudentName', item.studentName);
    setText('prStudentClassNis', `${item.className} • NIS ${item.studentIdentity}`);
    prRejectReasonInput.value = '';
    prCharCount.textContent = '0';
    prRejectAlert.hidden = true;
    switchPiketPage('tolak');
  });

  prRejectReasonInput?.addEventListener('input', () => {
    prCharCount.textContent = String(prRejectReasonInput.value.length);
  });

  document.querySelectorAll('.pr-chip-btn').forEach((chip) => {
    chip.addEventListener('click', () => {
      prRejectReasonInput.value = chip.dataset.rejectTemplate || '';
      prCharCount.textContent = String(prRejectReasonInput.value.length);
      prRejectAlert.hidden = true;
    });
  });

  piketRejectForm?.addEventListener('submit', async (e) => {
    e.preventDefault();
    if (!state.activePiketDetailId) return;
    prRejectAlert.hidden = true;
    btnPrSubmitReject.disabled = true;
    try {
      const res = await apiRequest(`/api/piket/dispensations/${state.activePiketDetailId}/reject`, {
        method: 'POST',
        body: { reject_reason: prRejectReasonInput.value.trim() }
      });
      applyBootstrap(res.bootstrap, false);
      switchPiketPage('pengajuan');
      showToast(res.message);
    } catch (err) {
      prRejectAlert.textContent = err.message;
      prRejectAlert.className = 'alert-box error';
      prRejectAlert.hidden = false;
    } finally {
      btnPrSubmitReject.disabled = false;
    }
  });

  document.getElementById('btnBackFromPiketDetail')?.addEventListener('click', () => switchPiketPage('pengajuan'));
  document.getElementById('btnBackFromPiketReject')?.addEventListener('click', () => switchPiketPage('detail'));
  document.getElementById('btnPrCancelReject')?.addEventListener('click', () => switchPiketPage('detail'));
  document.getElementById('btnClosePrwDetail')?.addEventListener('click', () => { piketRiwayatDetailOverlay.hidden = true; });
  document.getElementById('btnClosePrwDetailBottom')?.addEventListener('click', () => { piketRiwayatDetailOverlay.hidden = true; });
  piketRiwayatDetailOverlay?.addEventListener('click', (e) => { if (e.target === piketRiwayatDetailOverlay) piketRiwayatDetailOverlay.hidden = true; });

  function renderPiketDashboard() {
    const dash = state.bootstrap?.dashboard;
    if (!dash || state.bootstrap?.user?.role !== 'guru_piket') return;

    const stats = dash.stats || {};
    const items = dash.items || [];

    setText('piketCountTotal', stats.total ?? 0);
    setText('piketCountMenunggu', stats.pending ?? 0);
    setText('piketCountDisetujui', stats.approved ?? 0);
    setText('piketCountDitolak', stats.rejected ?? 0);
    setText('ppCountMenunggu', stats.pending ?? 0);
    setText('ppCountDisetujui', stats.approved ?? 0);
    setText('ppCountDitolak', stats.rejected ?? 0);
    setText('ppTabWaitCount', stats.pending ?? 0);
    setText('ppTabApprovedCount', stats.approved ?? 0);
    setText('ppTabRejectedCount', stats.rejected ?? 0);

    // Recent di Beranda
    piketRecentList.innerHTML = items.slice(0, 4).map((item) => {
      const pillCls = item.status === 'pending' ? 'waiting' : item.status;
      return `
        <article class="piket-submission-item" data-piket-open="${item.id}" role="button" tabindex="0">
          <div class="piket-initial-avatar" aria-hidden="true">${escapeHtml(item.studentInitials)}</div>
          <div class="piket-submission-info">
            <h4>${escapeHtml(item.studentName)}</h4>
            <p>${escapeHtml(item.className)} <span>•</span> ${escapeHtml(item.title)}</p>
          </div>
          <span class="piket-status-pill ${pillCls}">${escapeHtml(item.statusLabel)}</span>
        </article>`;
    }).join('') || '<div class="empty-status-box"><p>Belum ada pengajuan dispensasi.</p></div>';

    // Pengajuan tab
    const calendarSvg = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>';
    const q = state.piketSearch.trim().toLowerCase();
    const filtered = items.filter((item) => {
      const matchFilter = state.piketFilter === 'all'
        || (state.piketFilter === 'waiting' && item.status === 'pending')
        || item.status === state.piketFilter;
      const matchSearch = !q
        || item.studentName.toLowerCase().includes(q)
        || item.className.toLowerCase().includes(q)
        || item.title.toLowerCase().includes(q);
      return matchFilter && matchSearch;
    });

    piketPengajuanListContainer.innerHTML = filtered.length
      ? filtered.map((item) => {
          const pillCls = item.status === 'pending' ? 'waiting' : item.status;
          const btnText = item.status === 'pending' ? 'Lihat Detail & Putuskan →' : 'Lihat Detail →';
          return `
            <article class="pp-card" data-pp-card-id="${item.id}">
              <div class="pp-card-top">
                <div class="pp-card-left">
                  <div class="pp-student-avatar" aria-hidden="true">${getStudentAvatarSvg()}</div>
                  <div class="pp-student-info">
                    <h4>${escapeHtml(item.studentName)}</h4>
                    <p class="pp-sub-meta">${escapeHtml(item.className)} <span>•</span> ${escapeHtml(item.title)}</p>
                    <div class="pp-date-row">${calendarSvg}<time>${escapeHtml(item.date)} • ${escapeHtml(item.timeRange)}</time></div>
                  </div>
                </div>
                <span class="pp-status-pill ${pillCls}">${escapeHtml(item.statusLabel)}</span>
              </div>
              <div class="pp-card-footer">
                <span class="pp-source-text">NIS ${escapeHtml(item.studentIdentity)}</span>
                <button type="button" class="btn-pp-detail" data-piket-open="${item.id}">${btnText}</button>
              </div>
            </article>`;
        }).join('')
      : '<div class="empty-status-box"><p>Tidak ditemukan pengajuan dispensasi yang sesuai.</p></div>';

    // QR Dispen tab
    const approved = items.filter((i) => i.status === 'approved');
    setText('pqCountAktif', stats.qrActive ?? 0);
    setText('pqCountTerpakai', stats.qrUsed ?? 0);
    setText('pqCountKedaluwarsa', approved.length);

    const qrMiniSvg = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="6" height="6" rx="1"></rect><rect x="15" y="3" width="6" height="6" rx="1"></rect><rect x="3" y="15" width="6" height="6" rx="1"></rect><path d="M15 15h2v2h-2z"></path><path d="M19 15h2v4h-4v-2"></path><path d="M15 19h2"></path></svg>';
    piketQrListContainer.innerHTML = approved.length
      ? approved.map((item) => `
          <article class="pq-card" data-pq-id="${item.id}">
            <div class="pq-card-top">
              <div class="pq-card-left">
                <div class="pq-initial-avatar" aria-hidden="true">${escapeHtml(item.studentInitials)}</div>
                <div class="pq-student-info">
                  <h4>${escapeHtml(item.studentName)}</h4>
                  <p>${escapeHtml(item.className)} <span>•</span> ${escapeHtml(item.title)}</p>
                </div>
              </div>
              <span class="pq-status-pill ${item.isScanned ? 'used' : 'active'}">${item.isScanned ? 'Terpakai' : 'QR Aktif'}</span>
            </div>
            <div class="pq-meta-grid">
              <div class="pq-meta-item">
                <span class="pq-meta-label">Kode QR</span>
                <span class="pq-meta-value">${escapeHtml(item.qrToken)}</span>
              </div>
              <div class="pq-meta-item">
                <span class="pq-meta-label">Berlaku</span>
                <span class="pq-meta-value">${escapeHtml(item.date)} • ${escapeHtml(item.timeRange)}</span>
              </div>
            </div>
            <button type="button" class="btn-pq-view-qr" data-piket-qr="${item.id}">
              ${qrMiniSvg}
              <span>LIHAT QR</span>
            </button>
          </article>`).join('')
      : '<div class="empty-status-box"><p>Belum ada QR Code dispensasi yang diterbitkan.</p></div>';

    // Riwayat tab
    const decided = items.filter((i) => i.status === 'approved' || i.status === 'rejected');
    setText('prwApprovedCount', decided.filter((i) => i.status === 'approved').length);
    setText('prwRejectedCount', decided.filter((i) => i.status === 'rejected').length);

    const decidedFiltered = state.piketRiwayatFilter === 'all'
      ? decided
      : decided.filter((i) => i.status === state.piketRiwayatFilter);

    if (!decidedFiltered.length) {
      piketRiwayatListContainer.innerHTML = '<div class="empty-status-box"><p>Belum ada riwayat keputusan pada filter ini.</p></div>';
      return;
    }

    const chevronSvg = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="6 9 12 15 18 9"></polyline></svg>';
    const checkSvg = '<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"></polyline></svg>';
    const crossSvg = '<svg width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>';

    const grouped = {};
    decidedFiltered.forEach((item) => {
      const heading = (item.monthLabel || 'PERIODE').toUpperCase();
      if (!grouped[heading]) grouped[heading] = [];
      grouped[heading].push(item);
    });

    let htmlOut = '';
    Object.entries(grouped).forEach(([monthHeading, list]) => {
      htmlOut += `<div class="month-group-label">${escapeHtml(monthHeading)}</div>`;
      list.forEach((item) => {
        const isApproved = item.status === 'approved';
        const cardKey = `piket-${item.id}`;
        const isCollapsed = state.collapsedCards.has(cardKey);
        htmlOut += `
          <article class="gr-history-card ${isCollapsed ? 'collapsed' : ''}" data-prw-card-id="${item.id}">
            <div class="gr-card-top" data-toggle-prw="${cardKey}">
              <div class="gr-card-left">
                <div class="prw-anon-avatar" aria-hidden="true">${getStudentAvatarSvg()}</div>
                <div class="gr-student-info">
                  <h4>${escapeHtml(item.studentName)}</h4>
                  <p class="gr-sub-meta">${escapeHtml(item.className)} <span>•</span> ${escapeHtml(item.title)}</p>
                  <div class="gr-date-row">${calendarSvg}<time>${escapeHtml(item.date)}</time></div>
                </div>
              </div>
              <span class="gr-status-pill ${item.status}"><span>${escapeHtml(item.statusLabel)}</span>${chevronSvg}</span>
            </div>
            <div class="gr-card-body">
              <div class="gr-decision-row">
                <span class="gr-decision-icon ${item.status}" aria-hidden="true">${isApproved ? checkSvg : crossSvg}</span>
                <div class="gr-decision-text">
                  <strong>${escapeHtml(item.deciderLabel || 'Guru Piket')}</strong>
                  <time>${escapeHtml(item.decidedAt || '-')}</time>
                </div>
              </div>
              ${!isApproved && item.rejectReason ? `<div class="prw-reject-reason-box"><strong>Alasan:</strong> ${escapeHtml(item.rejectReason)}</div>` : ''}
              <div class="prw-actions-row">
                <button type="button" class="btn-prw-detail" data-prw-detail="${item.id}"><span>Lihat Detail</span><span aria-hidden="true">→</span></button>
                ${isApproved ? `<button type="button" class="btn-prw-qr" data-piket-qr="${item.id}">${qrMiniSvg}<span>Lihat QR Code</span></button>` : ''}
              </div>
            </div>
          </article>`;
      });
    });

    piketRiwayatListContainer.innerHTML = htmlOut;
  }

  document.getElementById('dashboardGuruPiketView')?.addEventListener('click', (event) => {
    const togglePrw = event.target.closest('[data-toggle-prw]');
    if (togglePrw) {
      const key = togglePrw.dataset.togglePrw;
      if (state.collapsedCards.has(key)) state.collapsedCards.delete(key);
      else state.collapsedCards.add(key);
      renderPiketDashboard();
      return;
    }

    const openBtn = event.target.closest('[data-piket-open]');
    if (openBtn) {
      openPiketDetailPage(Number(openBtn.dataset.piketOpen));
      return;
    }

    const qrBtn = event.target.closest('[data-piket-qr]');
    if (qrBtn) {
      const item = (state.bootstrap?.dashboard?.items || []).find((i) => i.id === Number(qrBtn.dataset.piketQr));
      openSharedQrModal(item);
      return;
    }

    const prwBtn = event.target.closest('[data-prw-detail]');
    if (prwBtn) {
      hideToast();
      const item = (state.bootstrap?.dashboard?.items || []).find((i) => i.id === Number(prwBtn.dataset.prwDetail));
      if (!item) return;
      setText('prwDetStudentName', item.studentName);
      setText('prwDetClassReason', `${item.className} • ${item.title}`);
      setText('prwDetDateTime', `${item.date} • ${item.timeRange}`);
      setText('prwDetDecision', `${item.statusLabel} oleh ${item.deciderLabel || 'Guru Piket'} (${item.decidedAt || '-'})`);
      setText('prwDetNote', item.rejectReason || item.decisionNote || '-');
      piketRiwayatDetailOverlay.hidden = false;
    }
  });

  piketSearchInput?.addEventListener('input', () => {
    state.piketSearch = piketSearchInput.value;
    renderPiketDashboard();
  });

  piketFilterBar?.addEventListener('click', (event) => {
    const pill = event.target.closest('[data-pp-filter]');
    if (!pill) return;
    state.piketFilter = pill.dataset.ppFilter;
    piketFilterBar.querySelectorAll('.pp-filter-pill').forEach((p) => {
      const active = p === pill;
      p.classList.toggle('active', active);
      p.setAttribute('aria-selected', String(active));
    });
    centerFilterPill(pill);
    renderPiketDashboard();
  });

  piketRiwayatFilterBar?.addEventListener('click', (event) => {
    const pill = event.target.closest('[data-prw-filter]');
    if (!pill) return;
    state.piketRiwayatFilter = pill.dataset.prwFilter;
    piketRiwayatFilterBar.querySelectorAll('.prw-filter-pill').forEach((p) => {
      const active = p === pill;
      p.classList.toggle('active', active);
      p.setAttribute('aria-selected', String(active));
    });
    centerFilterPill(pill);
    renderPiketDashboard();
  });

  function switchPiketPage(pageKey, isRetap = false) {
    const activeTab = pageKey === 'detail' || pageKey === 'tolak' ? 'pengajuan' : pageKey;
    piketNavItems.forEach((nav) => nav.classList.toggle('active', nav.dataset.piketTab === activeTab));
    pagePiketBeranda.hidden = pageKey !== 'beranda';
    pagePiketPengajuan.hidden = pageKey !== 'pengajuan';
    pagePiketDetail.hidden = pageKey !== 'detail';
    pagePiketTolak.hidden = pageKey !== 'tolak';
    pagePiketQrDispen.hidden = pageKey !== 'qr_dispen';
    pagePiketRiwayat.hidden = pageKey !== 'riwayat';
    pagePiketProfil.hidden = pageKey !== 'profil';
    if (pageKey !== 'detail' && pageKey !== 'tolak') refreshBootstrap();
    scrollViewToTop(dashboardGuruPiketView, isRetap);
  }

  piketGoPageButtons.forEach((btn) => btn.addEventListener('click', () => switchPiketPage(btn.dataset.piketPage)));
  piketNavItems.forEach((item) => item.addEventListener('click', () => switchPiketPage(item.dataset.piketTab, item.classList.contains('active'))));
  document.getElementById('btnPiketSidebarToggle')?.addEventListener('click', () => openQuickMenu('guru_piket'));
  document.getElementById('btnPiketNotif')?.addEventListener('click', openNotifSheet);
  document.getElementById('btnPqHeaderNotif')?.addEventListener('click', openNotifSheet);
  document.getElementById('btnPiketLang')?.addEventListener('click', () => showToast('Bahasa aktif: Indonesia (ID)'));
  document.getElementById('btnPiketProfileSettings')?.addEventListener('click', () => openSettingsSheet(document.getElementById('piketProfilePhotoInput')));
  document.getElementById('btnPiketLogoutProfile')?.addEventListener('click', () => openConfirmDialog({ title: 'Keluar dari akun?', message: 'Kamu tetap bisa masuk kembali kapan saja.', confirmLabel: 'Keluar', onConfirm: performLogout }));

  // ==========================================
  // 8. DASHBOARD WALI KELAS (PEMANTAU & LAPORAN - PILIHAN A2)
  // ==========================================
  const waliHomePage = document.getElementById('waliHomePage');
  const waliStudentPage = document.getElementById('waliStudentPage');
  const waliLaporanPage = document.getElementById('waliLaporanPage');
  const waliPengajuanPage = document.getElementById('waliPengajuanPage');
  const waliStatusPage = document.getElementById('waliStatusPage');
  const waliHistoryPage = document.getElementById('waliHistoryPage');
  const waliProfilePage = document.getElementById('waliProfilePage');
  const waliNavTabs = document.querySelectorAll('#dashboardWaliView .wali-tab');

  const waliStudentSearch = document.getElementById('waliStudentSearch');
  const waliStudentList = document.getElementById('waliStudentList');
  const waliRequestSearch = document.getElementById('waliRequestSearch');
  const waliRequestFilters = document.getElementById('waliRequestFilters');
  const waliRequestList = document.getElementById('waliRequestList');
  const waliStatusSearch = document.getElementById('waliStatusSearch');
  const waliStatusFilters = document.getElementById('waliStatusFilters');
  const waliStatusList = document.getElementById('waliStatusList');
  const waliHistoryFilters = document.getElementById('waliHistoryFilters');
  const waliHistoryMonth = document.getElementById('waliHistoryMonth');
  const waliHistoryMonthDisplay = document.getElementById('waliHistoryMonthDisplay');
  const waliHistorySearch = document.getElementById('waliHistorySearch');
  const waliHistoryList = document.getElementById('waliHistoryList');
  const waliRequestDetail = document.getElementById('waliRequestDetail');
  const waliDetailBody = document.getElementById('waliDetailBody');

  function showWaliPage(pageKey, isRetap = false) {
    const pages = {
      beranda: waliHomePage,
      siswa: waliStudentPage,
      laporan: waliLaporanPage,
      pengajuan: waliPengajuanPage,
      status: waliStatusPage,
      riwayat: waliHistoryPage,
      profil: waliProfilePage
    };
    Object.entries(pages).forEach(([key, el]) => {
      if (el) el.hidden = key !== pageKey;
    });
    const navActiveKey = pageKey === 'siswa' || pageKey === 'laporan' ? 'beranda' : pageKey;
    waliNavTabs.forEach((tab) => tab.classList.toggle('active', tab.dataset.waliAction === navActiveKey));
    refreshBootstrap();
    scrollViewToTop(dashboardWaliView, isRetap);
  }

  function populateWaliMonthSelect(months) {
    if (!waliHistoryMonth) return;
    const prev = state.waliHistoryMonth || 'all';
    const options = [{ value: 'all', label: 'Semua Bulan' }, ...(months || [])];
    waliHistoryMonth.innerHTML = options
      .map((m) => `<option value="${escapeHtml(m.value)}">${escapeHtml(m.label)}</option>`)
      .join('');
    if (options.some((m) => m.value === prev)) {
      waliHistoryMonth.value = prev;
    } else {
      waliHistoryMonth.value = 'all';
      state.waliHistoryMonth = 'all';
    }
    syncSelectDisplay(waliHistoryMonth, waliHistoryMonthDisplay);
  }

  function openWaliDetailModal(item) {
    if (!item) return;
    hideToast();
    setText('waliDetailTitle', 'Detail Pemantauan Dispensasi');
    const scanText = item.scans?.length
      ? item.scans.map((s) => `${s.teacherName} (${s.subjectName}) • ${s.scannedAt}`).join('; ')
      : 'Belum dipindai Guru Mapel';
    const attachRow = item.attachmentUrl
      ? `<div class="qr-res-row"><span class="qr-res-label">Lampiran</span><a href="${escapeHtml(item.attachmentUrl)}" target="_blank" rel="noopener">${escapeHtml(item.attachmentName || 'Unduh Lampiran')}</a></div>`
      : '';

    waliDetailBody.innerHTML = `
      <div class="wali-monitor-note">Keputusan persetujuan dan QR Code dikelola oleh Guru Piket. Halaman ini menyajikan status terkini siswa kelas Anda.</div>
      <div class="qr-res-row"><span class="qr-res-label">Siswa</span><strong>${escapeHtml(item.studentName)} (${escapeHtml(item.className)})</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Keperluan</span><strong>${escapeHtml(item.categoryLabel)} — ${escapeHtml(item.reason)}</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Tanggal & Waktu</span><strong>${escapeHtml(item.date)} • ${escapeHtml(item.timeRange)}</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Status Piket</span><strong>${escapeHtml(item.statusLabel)} ${item.deciderName ? `(${escapeHtml(item.deciderName)})` : ''}</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Kode QR</span><strong>${escapeHtml(item.qrToken || '-')}</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Scan Guru Mapel</span><strong>${escapeHtml(scanText)}</strong></div>
      ${item.rejectReason ? `<div class="qr-res-row"><span class="qr-res-label">Alasan Tolak</span><strong>${escapeHtml(item.rejectReason)}</strong></div>` : ''}
      ${attachRow}`;
    waliRequestDetail.hidden = false;
  }

  function openWaliStudentModal(student) {
    if (!student) return;
    hideToast();
    setText('waliDetailTitle', 'Profil Singkat Siswa');
    waliDetailBody.innerHTML = `
      <div class="qr-res-row"><span class="qr-res-label">Nama Lengkap</span><strong>${escapeHtml(student.name)}</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">NIS & Kelas</span><strong>${escapeHtml(student.nis)} • ${escapeHtml(student.className)}</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Jenis Kelamin</span><strong>${escapeHtml(student.genderLabel || '-')}</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Email</span><strong>${escapeHtml(student.email)}</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Rekap Dispensasi</span><strong>${student.total} total (${student.approved} disetujui, ${student.pending} menunggu, ${student.rejected} ditolak)</strong></div>`;
    waliRequestDetail.hidden = false;
  }

  function renderWaliDashboard() {
    const dash = state.bootstrap?.dashboard;
    if (!dash || state.bootstrap?.user?.role !== 'wali_kelas') return;

    const stats = dash.stats || {};
    const items = dash.items || [];
    const students = dash.students || [];

    setText('waliHomeClassLabel', dash.className);
    setText('waliMenuClassInline', dash.className);
    setText('waliStudentClassHeading', dash.className);
    setText('waliStudentTotalBadge', dash.studentCount);
    setText(
      'waliStudentGenderSummary',
      (dash.maleCount || dash.femaleCount) ? ` (${dash.maleCount ?? 0} L / ${dash.femaleCount ?? 0} P)` : ''
    );
    setText('waliReportClassLabel', dash.className);
    setText('waliSummaryTeacherName', state.bootstrap.user?.name);
    setText('waliSummaryClassTag', `• ${dash.className}`);
    setText('waliSummaryStudentCount', dash.studentCount);

    populateWaliMonthSelect(dash.months || []);

    // Pengajuan & Status stats
    setText('waliTotalCount', stats.total ?? 0);
    setText('waliPendingCount', stats.pending ?? 0);
    setText('waliApprovedCount', stats.approved ?? 0);
    setText('waliStatusTotal', stats.total ?? 0);
    setText('waliStatusPending', stats.pending ?? 0);
    setText('waliStatusApproved', stats.approved ?? 0);
    setText('waliStatusRejected', stats.rejected ?? 0);
    setText('waliStatusChartTotal', `Total ${stats.total ?? 0} Dispensasi`);
    setText('waliLegendPending', stats.pending ?? 0);
    setText('waliLegendApproved', stats.approved ?? 0);
    setText('waliLegendRejected', stats.rejected ?? 0);

    const total = Math.max(1, stats.total || 0);
    const barPending = document.querySelector('#waliStatusPage .bar-pending');
    const barApproved = document.querySelector('#waliStatusPage .bar-approved');
    const barRejected = document.querySelector('#waliStatusPage .bar-rejected');
    if (barPending) barPending.style.width = `${((stats.pending || 0) / total) * 100}%`;
    if (barApproved) barApproved.style.width = `${((stats.approved || 0) / total) * 100}%`;
    if (barRejected) barRejected.style.width = `${((stats.rejected || 0) / total) * 100}%`;

    // Daftar Siswa (.wali-student-card)
    const studentQuery = (waliStudentSearch?.value || '').trim().toLowerCase();
    const filteredStudents = students.filter((s) =>
      !studentQuery || s.name.toLowerCase().includes(studentQuery) || s.nis.toLowerCase().includes(studentQuery)
    );
    const personIcon = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 12a4.1 4.1 0 1 0 0-8.2 4.1 4.1 0 0 0 0 8.2Zm0 2c-4.2 0-7.6 2.1-7.6 4.7V21h15.2v-2.3c0-2.6-3.4-4.7-7.6-4.7Z"/></svg>';
    waliStudentList.innerHTML = filteredStudents.length
      ? filteredStudents.map((s) => `
          <button type="button" class="wali-student-card" data-wali-student-id="${s.id}">
            <span class="wali-student-avatar">${personIcon}</span>
            <span class="wali-student-copy">
              <strong>${escapeHtml(s.name)}</strong>
              <small>NIS. ${escapeHtml(s.nis)}${s.gender ? ` (${escapeHtml(s.gender)})` : ''} • ${s.approved} ACC • ${s.pending} menunggu</small>
            </span>
            <svg class="wali-student-chevron" viewBox="0 0 24 24" aria-hidden="true"><path d="m9 18 6-6-6-6"/></svg>
          </button>`).join('')
      : '<p class="wali-student-empty">Siswa tidak ditemukan.</p>';

    // Laporan
    setText('waliReportTotal', stats.total ?? 0);
    setText('waliReportPending', stats.pending ?? 0);
    setText('waliReportApproved', stats.approved ?? 0);
    setText('waliReportRejected', stats.rejected ?? 0);
    const breakdownEl = document.getElementById('waliReportBreakdown');
    if (breakdownEl) {
      breakdownEl.innerHTML = (dash.categoryBreakdown || []).map((c) => `
        <div class="gp-split-row">
          <span class="gp-label">${escapeHtml(c.label)}</span>
          <span class="gp-value">${c.count} pengajuan</span>
        </div>`).join('');
    }

    // Pengajuan (Monitoring list)
    const rq = (waliRequestSearch?.value || '').trim().toLowerCase();
    const reqFiltered = items.filter((i) => {
      const mFilter = state.waliFilter === 'all' || i.status === state.waliFilter;
      const mSearch = !rq || i.studentName.toLowerCase().includes(rq) || i.title.toLowerCase().includes(rq);
      return mFilter && mSearch;
    });
    waliRequestList.innerHTML = reqFiltered.length
      ? reqFiltered.map((item) => renderWaliCard(item)).join('')
      : '<div class="wali-empty-state">Tidak ada pengajuan yang sesuai.</div>';

    // Status (Monitoring list dengan track progres Guru Piket -> QR -> Scan Mapel)
    const stq = (waliStatusSearch?.value || '').trim().toLowerCase();
    const stFiltered = items.filter((i) => {
      const mFilter = state.waliStatusFilter === 'all' || i.status === state.waliStatusFilter;
      const mSearch = !stq || i.studentName.toLowerCase().includes(stq) || i.title.toLowerCase().includes(stq);
      return mFilter && mSearch;
    });
    waliStatusList.innerHTML = stFiltered.length
      ? stFiltered.map((item) => renderWaliStatusCard(item)).join('')
      : '<div class="wali-empty-state">Tidak ada status dispensasi yang sesuai.</div>';

    // Riwayat
    const finished = items.filter((i) => i.status === 'approved' || i.status === 'rejected');
    const selectedMonthObj = (dash.months || []).find((m) => m.value === state.waliHistoryMonth);
    setText('waliHistoryMonthHeading', selectedMonthObj ? selectedMonthObj.heading : 'SEMUA PERIODE');

    const monthScoped = state.waliHistoryMonth === 'all'
      ? finished
      : finished.filter((i) => i.monthKey === state.waliHistoryMonth);

    setText('waliHistoryApprovedCount', monthScoped.filter((i) => i.status === 'approved').length);
    setText('waliHistoryRejectedCount', monthScoped.filter((i) => i.status === 'rejected').length);

    const hq = (waliHistorySearch?.value || '').trim().toLowerCase();
    const hFiltered = monthScoped.filter((i) => {
      const mFilter = state.waliHistoryFilter === 'all' || i.status === state.waliHistoryFilter;
      const mSearch = !hq || i.studentName.toLowerCase().includes(hq) || i.title.toLowerCase().includes(hq);
      return mFilter && mSearch;
    });
    waliHistoryList.innerHTML = hFiltered.length
      ? hFiltered.map((item) => renderWaliHistoryCard(item)).join('')
      : '<div class="wali-empty-state">Belum ada riwayat pada periode/filter ini.</div>';
  }

  function renderWaliCard(item) {
    const personIcon = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 12a4.1 4.1 0 1 0 0-8.2 4.1 4.1 0 0 0 0 8.2Zm0 2c-4.2 0-7.6 2.1-7.6 4.7V21h15.2v-2.3c0-2.6-3.4-4.7-7.6-4.7Z"/></svg>';
    const calendarIcon = '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M16 3v4M8 3v4M3 10h18"/></svg>';
    const clockIcon = '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>';

    return `
      <article class="wali-request-card">
        <div class="wali-request-head">
          <div class="wali-anon-avatar" aria-hidden="true">${personIcon}</div>
          <div class="wali-student-copy">
            <strong>${escapeHtml(item.studentName)}</strong>
            <span>NIS: ${escapeHtml(item.studentIdentity)} • ${escapeHtml(item.className)}</span>
          </div>
          <span class="wali-status-pill ${item.status}">${escapeHtml(item.statusLabel)}</span>
        </div>
        <div class="wali-request-reason">${calendarIcon}${escapeHtml(item.title)}</div>
        <div class="wali-request-time">${clockIcon}${escapeHtml(item.date)} • ${escapeHtml(item.timeRange)}</div>
        <div class="wali-card-footer">
          <em>${item.deciderName ? `Piket: ${escapeHtml(item.deciderName)}` : 'Menunggu Guru Piket'}</em>
          <button type="button" data-wali-detail="${item.id}">Lihat Detail →</button>
        </div>
      </article>`;
  }

  function renderWaliStatusCard(item) {
    const personIcon = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 12a4.1 4.1 0 1 0 0-8.2 4.1 4.1 0 0 0 0 8.2Zm0 2c-4.2 0-7.6 2.1-7.6 4.7V21h15.2v-2.3c0-2.6-3.4-4.7-7.6-4.7Z"/></svg>';
    const calendarIcon = '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M16 3v4M8 3v4M3 10h18"/></svg>';

    const stages = ['Diajukan', 'Guru Piket', 'QR Aktif', 'Scan Mapel'];
    let completeCount = 1;
    if (item.status === 'approved') completeCount = item.isScanned ? 4 : 3;
    else if (item.status === 'rejected') completeCount = 2;

    const stepsHtml = stages.map((stage, index) => {
      const isDone = index < completeCount;
      const isCurrent = item.status === 'pending' && index === 1;
      const isRej = item.status === 'rejected' && index === 1;
      return `<div class="wali-progress-step ${isDone ? 'complete' : ''} ${isCurrent ? 'current' : ''} ${isRej ? 'step-rejected' : ''}"><i>${isDone ? (isRej ? '×' : '✓') : ''}</i><span>${stage}</span></div>`;
    }).join('');

    const footerMsg = item.status === 'pending'
      ? 'Menunggu keputusan Guru Piket'
      : (item.status === 'approved'
          ? (item.isScanned ? 'Sudah discan Guru Mapel' : `QR aktif (${item.qrToken})`)
          : 'Pengajuan ditolak Guru Piket');

    return `
      <article class="wali-request-card wali-status-card">
        <div class="wali-request-head">
          <div class="wali-anon-avatar" aria-hidden="true">${personIcon}</div>
          <div class="wali-student-copy">
            <strong>${escapeHtml(item.studentName)}</strong>
            <span>NIS: ${escapeHtml(item.studentIdentity)} • ${escapeHtml(item.className)}</span>
          </div>
          <span class="wali-status-pill ${item.status}">${escapeHtml(item.statusLabel)}</span>
        </div>
        <div class="wali-status-reason">${calendarIcon}<span>${escapeHtml(item.title)}<small>${escapeHtml(item.date)} • ${escapeHtml(item.timeRange)}</small></span></div>
        <div class="wali-progress-track" aria-label="Tahapan pengajuan ${escapeHtml(item.statusLabel)}">${stepsHtml}</div>
        <div class="wali-status-card-footer">
          <em>${escapeHtml(footerMsg)}</em>
          <button type="button" class="wali-progress-button" data-wali-detail="${item.id}">Lihat Detail</button>
        </div>
      </article>`;
  }

  function renderWaliHistoryCard(item) {
    const calendarIcon = '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M16 3v4M8 3v4M3 10h18"/></svg>';
    return `
      <article class="wali-history-card">
        <div class="wali-history-card-main">
          <span class="wali-history-avatar" aria-hidden="true">${getStudentAvatarSvg()}</span>
          <div class="wali-history-student">
            <strong>${escapeHtml(item.studentName)}</strong>
            <span>${escapeHtml(item.className)} • ${escapeHtml(item.title)}</span>
            <small>${calendarIcon}${escapeHtml(item.date)} • ${escapeHtml(item.deciderName || 'Guru Piket')}</small>
          </div>
          <span class="wali-status-pill ${item.status}">${escapeHtml(item.statusLabel)}</span>
        </div>
        <div class="wali-history-card-footer">
          <button type="button" class="wali-history-detail" data-wali-detail="${item.id}">Lihat Detail →</button>
          <a class="wali-history-download pd-attachment-download" href="${escapeHtml(item.receiptUrl)}"><span aria-hidden="true">⇩</span> Unduh Bukti</a>
        </div>
      </article>`;
  }

  document.getElementById('dashboardWaliView')?.addEventListener('click', (event) => {
    const actionBtn = event.target.closest('[data-wali-action]');
    if (actionBtn) {
      const target = actionBtn.dataset.waliAction;
      showWaliPage(target, actionBtn.classList.contains('active'));
      return;
    }

    const studentBtn = event.target.closest('[data-wali-student-id]');
    if (studentBtn) {
      const student = (state.bootstrap?.dashboard?.students || []).find((s) => s.id === Number(studentBtn.dataset.waliStudentId));
      openWaliStudentModal(student);
      return;
    }

    const detailBtn = event.target.closest('[data-wali-detail]');
    if (detailBtn) {
      const item = (state.bootstrap?.dashboard?.items || []).find((i) => i.id === Number(detailBtn.dataset.waliDetail));
      openWaliDetailModal(item);
    }
  });

  waliStudentSearch?.addEventListener('input', renderWaliDashboard);
  waliRequestSearch?.addEventListener('input', renderWaliDashboard);
  waliStatusSearch?.addEventListener('input', renderWaliDashboard);
  waliHistorySearch?.addEventListener('input', renderWaliDashboard);

  waliRequestFilters?.addEventListener('click', (e) => {
    const btn = e.target.closest('[data-wali-filter]');
    if (!btn) return;
    state.waliFilter = btn.dataset.waliFilter;
    waliRequestFilters.querySelectorAll('button').forEach((b) => b.classList.toggle('active', b === btn));
    centerFilterPill(btn);
    renderWaliDashboard();
  });

  waliStatusFilters?.addEventListener('click', (e) => {
    const btn = e.target.closest('[data-wali-status-filter]');
    if (!btn) return;
    state.waliStatusFilter = btn.dataset.waliStatusFilter;
    waliStatusFilters.querySelectorAll('button').forEach((b) => b.classList.toggle('active', b === btn));
    centerFilterPill(btn);
    renderWaliDashboard();
  });

  waliHistoryFilters?.addEventListener('click', (e) => {
    const btn = e.target.closest('[data-wali-history-filter]');
    if (!btn) return;
    state.waliHistoryFilter = btn.dataset.waliHistoryFilter;
    waliHistoryFilters.querySelectorAll('button').forEach((b) => b.classList.toggle('active', b === btn));
    centerFilterPill(btn);
    renderWaliDashboard();
  });

  waliHistoryMonth?.addEventListener('change', () => {
    state.waliHistoryMonth = waliHistoryMonth.value;
    syncSelectDisplay(waliHistoryMonth, waliHistoryMonthDisplay);
    renderWaliDashboard();
  });

  document.getElementById('waliStudentBack')?.addEventListener('click', () => showWaliPage('beranda'));
  document.getElementById('waliLaporanBack')?.addEventListener('click', () => showWaliPage('beranda'));
  document.getElementById('waliDetailClose')?.addEventListener('click', () => { waliRequestDetail.hidden = true; });
  document.getElementById('waliDismissButton')?.addEventListener('click', () => { waliRequestDetail.hidden = true; });
  waliRequestDetail?.addEventListener('click', (e) => { if (e.target === waliRequestDetail) waliRequestDetail.hidden = true; });

  document.getElementById('btnWaliMenu')?.addEventListener('click', () => openQuickMenu('wali_kelas'));
  document.getElementById('btnWaliNotif')?.addEventListener('click', openNotifSheet);
  document.getElementById('btnWaliLang')?.addEventListener('click', () => showToast('Bahasa aktif: Indonesia (ID)'));
  document.getElementById('btnWaliProfile')?.addEventListener('click', () => showWaliPage('profil'));
  document.getElementById('btnWaliProfileSettings')?.addEventListener('click', () => openSettingsSheet(document.getElementById('waliProfilePhotoInput')));
  document.getElementById('btnWaliLogout')?.addEventListener('click', () => openConfirmDialog({ title: 'Keluar dari akun?', message: 'Kamu tetap bisa masuk kembali kapan saja.', confirmLabel: 'Keluar', onConfirm: performLogout }));

  // ==========================================
  // 9. BOOTSTRAP ROLE SWITCHER & KEYBOARD ESCAPE
  // ==========================================
  function applyBootstrap(bootstrap, switchView = true) {
    if (!bootstrap) return;
    if (bootstrap.csrfToken) syncCsrfToken(bootstrap.csrfToken);
    state.bootstrap = bootstrap;
    populateSignupClasses();
    syncNotifBadges();

    if (!bootstrap.authenticated || !bootstrap.user) {
      authView.hidden = false;
      dashboardSiswaView.hidden = true;
      dashboardGuruMapelView.hidden = true;
      dashboardGuruPiketView.hidden = true;
      dashboardWaliView.hidden = true;
      return;
    }

    syncAllUserProfiles();
    const role = bootstrap.user.role;

    if (switchView) {
      authView.hidden = true;
      dashboardSiswaView.hidden = role !== 'siswa';
      dashboardGuruMapelView.hidden = role !== 'guru_mapel';
      dashboardGuruPiketView.hidden = role !== 'guru_piket';
      dashboardWaliView.hidden = role !== 'wali_kelas';

      if (role === 'siswa') switchSiswaPage('beranda');
      else if (role === 'guru_mapel') switchGuruPage('beranda');
      else if (role === 'guru_piket') switchPiketPage('beranda');
      else if (role === 'wali_kelas') showWaliPage('beranda');
    }

    if (role === 'siswa') renderSiswaDashboard();
    else if (role === 'guru_mapel') renderGuruMapelDashboard();
    else if (role === 'guru_piket') renderPiketDashboard();
    else if (role === 'wali_kelas') renderWaliDashboard();
  }

  document.addEventListener('keydown', (event) => {
    if (event.key !== 'Escape') return;
    if (!logoutConfirmOverlay.hidden) closeLogoutConfirm();
    else if (avatarCropOverlay && !avatarCropOverlay.hidden) closeAvatarCropModal();
    else if (installGuideOverlay && !installGuideOverlay.hidden) closeInstallGuide();
    else if (!notifSheetOverlay.hidden) closeNotifSheet();
    else if (!waliRequestDetail.hidden) waliRequestDetail.hidden = true;
    else if (!piketRiwayatDetailOverlay.hidden) piketRiwayatDetailOverlay.hidden = true;
    else if (!sharedQrModalOverlay.hidden) closeSharedQrModal();
    else if (!guruRiwayatDetailOverlay.hidden) closeGuruRiwayatDetail();
    else if (!guruDetailSheetOverlay.hidden) closeGuruDetailSheet();
    else if (!qrResultOverlay.hidden) closeQrValidationModal();
    else if (!settingsSheetOverlay.hidden) closeSettingsSheet();
    else if (!quickMenuOverlay.hidden) closeQuickMenu();
  });

  // Panduan & Prompt Instalasi PWA (Android, iOS Safari, Desktop)
  const pwaInstallBox = document.getElementById('pwaInstallBox');
  const btnInstallApp = document.getElementById('btnInstallApp');
  const btnInstallAppLabel = document.getElementById('btnInstallAppLabel');
  const installGuideOverlay = document.getElementById('installGuideOverlay');
  const btnCloseInstallGuide = document.getElementById('btnCloseInstallGuide');
  const btnDismissInstallGuide = document.getElementById('btnDismissInstallGuide');
  const btnTriggerNativeInstall = document.getElementById('btnTriggerNativeInstall');
  let deferredInstallPrompt = null;

  function isStandaloneMode() {
    return window.matchMedia('(display-mode: standalone)').matches || window.navigator.standalone === true;
  }

  function highlightCurrentPlatformGuide() {
    const ua = navigator.userAgent || '';
    const isIos = /iPad|iPhone|iPod/i.test(ua) || (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
    const isAndroid = /Android/i.test(ua);
    const currentPlatform = isIos ? 'ios' : (isAndroid ? 'android' : 'desktop');
    installGuideOverlay?.querySelectorAll('.pwa-guide-card').forEach((card) => {
      card.classList.toggle('is-current-platform', card.dataset.platform === currentPlatform);
    });
  }

  function openInstallGuide() {
    if (!installGuideOverlay) return;
    highlightCurrentPlatformGuide();
    if (btnTriggerNativeInstall) {
      btnTriggerNativeInstall.hidden = !deferredInstallPrompt;
    }
    installGuideOverlay.hidden = false;
  }

  function closeInstallGuide() {
    if (installGuideOverlay) installGuideOverlay.hidden = true;
  }

  async function triggerNativePwaInstall() {
    if (!deferredInstallPrompt) return false;
    deferredInstallPrompt.prompt();
    const { outcome } = await deferredInstallPrompt.userChoice;
    deferredInstallPrompt = null;
    if (btnTriggerNativeInstall) btnTriggerNativeInstall.hidden = true;
    if (outcome === 'accepted') {
      closeInstallGuide();
      if (pwaInstallBox) pwaInstallBox.hidden = true;
      showToast('E-DISPEN sedang dipasang di layar utama HP Anda.');
    }
    return true;
  }

  if (pwaInstallBox && isStandaloneMode()) {
    pwaInstallBox.hidden = true;
  }

  window.addEventListener('beforeinstallprompt', (event) => {
    event.preventDefault();
    deferredInstallPrompt = event;
    if (pwaInstallBox && !isStandaloneMode()) {
      pwaInstallBox.hidden = false;
    }
    if (btnInstallAppLabel) {
      btnInstallAppLabel.textContent = 'Instal Aplikasi ke Layar Utama';
    }
  });

  window.addEventListener('appinstalled', () => {
    deferredInstallPrompt = null;
    if (pwaInstallBox) pwaInstallBox.hidden = true;
    closeInstallGuide();
  });

  btnInstallApp?.addEventListener('click', async () => {
    const prompted = await triggerNativePwaInstall();
    if (!prompted) openInstallGuide();
  });

  btnTriggerNativeInstall?.addEventListener('click', () => {
    triggerNativePwaInstall();
  });

  btnCloseInstallGuide?.addEventListener('click', closeInstallGuide);
  btnDismissInstallGuide?.addEventListener('click', closeInstallGuide);
  installGuideOverlay?.addEventListener('click', (event) => {
    if (event.target === installGuideOverlay) closeInstallGuide();
  });

  // Inisialisasi aplikasi dari state Laravel Blade
  applyBootstrap(state.bootstrap, Boolean(state.bootstrap?.authenticated));
  updateDemoHintForRole(selectedRole.key);

  const appSplashOverlay = document.getElementById('appSplashOverlay');
  if (appSplashOverlay) {
    const prefersReducedMotion = window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
    const displayDuration = prefersReducedMotion ? 450 : 1400;
    window.setTimeout(() => {
      appSplashOverlay.classList.add('is-leaving');
      window.setTimeout(() => {
        appSplashOverlay.hidden = true;
      }, prefersReducedMotion ? 160 : 380);
    }, displayDuration);
  }

  if ('serviceWorker' in navigator && window.isSecureContext) {
    navigator.serviceWorker.register('/service-worker.js').catch(() => {});
  }
});
