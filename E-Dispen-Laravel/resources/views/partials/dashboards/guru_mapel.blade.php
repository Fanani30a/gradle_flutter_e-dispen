<!-- VIEW 3: AREA DASHBOARD GURU MAPEL -->
<div id="dashboardGuruMapelView" class="view-container dash-bg" @if(($bootstrap['user']['role'] ?? null) !== 'guru_mapel') hidden @endif>
  <nav class="dash-navbar" aria-label="Header Dashboard Guru Mapel">
    <div class="dash-nav-left">
      <button type="button" class="btn-hamburger" id="btnGuruSidebarToggle" aria-label="Menu">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round">
          <line x1="4" y1="7" x2="20" y2="7"></line><line x1="4" y1="12" x2="20" y2="12"></line><line x1="4" y1="17" x2="20" y2="17"></line>
        </svg>
      </button>
      <div class="dash-brand">
        <span class="dash-brand-icon" aria-hidden="true">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <rect x="5" y="4" width="14" height="17" rx="2"></rect><path d="M9 4V2h6v2"></path><polyline points="9 12 11 14 15 10"></polyline>
          </svg>
        </span>
        <span class="dash-brand-text"><span class="text-dark">E-</span><span class="text-red">DISPEN</span></span>
      </div>
    </div>

    <div class="dash-nav-right">
      <button type="button" class="btn-notif" id="btnGuruNotif" aria-label="Notifikasi">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"></path><path d="M13.73 21a2 2 0 0 1-3.46 0"></path>
        </svg>
        <span class="notif-badge" id="guruNotifBadge">0</span>
      </button>
      <button type="button" class="btn-lang" id="btnGuruLang">
        <span>ID</span>
        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
          <polyline points="6 9 12 15 18 9"></polyline>
        </svg>
      </button>
      <button type="button" class="btn-avatar" id="navGuruAvatarBtn" data-guru-page="profil" title="Profil Guru Mapel" aria-label="Profil Guru Mapel">
        <svg id="navGuruAvatarDefaultIcon" width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
          <path d="M12 12c2.7 0 4.8-2.1 4.8-4.8S14.7 2.4 12 2.4 7.2 4.5 7.2 7.2 9.3 12 12 12zm0 2.4c-3.2 0-9.6 1.6-9.6 4.8v2.4h19.2v-2.4c0-3.2-6.4-4.8-9.6-4.8z" />
        </svg>
        <img id="navGuruAvatarImg" src="" alt="Foto Profil Guru Mapel" class="avatar-img-fit" hidden />
      </button>
    </div>
  </nav>

  <div class="dash-scroll-viewport">
    <!-- SUB-HALAMAN 3A: BERANDA GURU MAPEL -->
    <main id="pageGuruBeranda" class="dash-content">
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <span class="crumb-muted">Dashboard</span>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Beranda</span>
        </div>
        <span class="role-pill-badge">Guru Mapel</span>
      </div>

      <section class="wali-welcome-card">
        <p>Selamat Datang,</p>
        <h1 id="guruHeroName">-</h1>
        <span class="wali-welcome-role">Guru Mapel • Verifikator QR</span>
        <div class="wali-class-row">
          <div>
            <span>Mapel: <span id="guruHomeSubjectLabel">-</span></span>
            <small>SMK Telkom Purwokerto</small>
          </div>
          <button type="button" data-guru-page="scan_qr">Scan QR <b aria-hidden="true">›</b></button>
        </div>
      </section>

      <button type="button" class="action-card guru-action-card" data-guru-page="scan_qr">
        <div class="action-card-left">
          <div class="action-icon-circle-soft">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <rect x="3" y="3" width="6" height="6" rx="1"></rect><rect x="15" y="3" width="6" height="6" rx="1"></rect>
              <rect x="3" y="15" width="6" height="6" rx="1"></rect><path d="M15 15h2v2h-2z"></path>
              <path d="M19 15h2v4h-4v-2"></path><path d="M15 19h2"></path>
            </svg>
          </div>
          <div class="action-card-text">
            <h3>Scan QR Dispensasi</h3>
            <p>Validasi QR Code izin resmi dari Guru Piket</p>
          </div>
        </div>
        <span class="action-chevron" aria-hidden="true">
          <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
            <line x1="5" y1="12" x2="19" y2="12"></line><polyline points="12 5 19 12 12 19"></polyline>
          </svg>
        </span>
      </button>

      <section class="guru-recent-section">
        <div class="guru-section-header">
          <div class="guru-section-title">
            <span class="g-section-icon" aria-hidden="true">
              <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline>
                <line x1="16" y1="13" x2="8" y2="13"></line><line x1="16" y1="17" x2="8" y2="17"></line>
              </svg>
            </span>
            <h3>Dispensasi ACC Terbaru</h3>
          </div>
          <button type="button" class="btn-see-all-pill" data-guru-page="status">
            <span>Lihat Semua</span>
            <span aria-hidden="true">→</span>
          </button>
        </div>

        <div class="guru-recent-card" id="guruRecentList"></div>
      </section>
    </main>

    <!-- SUB-HALAMAN 3B: SCAN QR DISPENSASI (GURU MAPEL) -->
    <main id="pageGuruScanQr" class="dash-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-guru-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Scan QR</span>
        </div>
        <span class="role-pill-badge">Guru Mapel</span>
      </div>

      <section class="page-header-card">
        <div class="qr-header-icon-box" aria-hidden="true">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <rect x="3" y="3" width="6" height="6" rx="1"></rect><rect x="15" y="3" width="6" height="6" rx="1"></rect>
            <rect x="3" y="15" width="6" height="6" rx="1"></rect><path d="M15 15h2v2h-2z"></path>
            <path d="M19 15h2v4h-4v-2"></path><path d="M15 19h2"></path>
          </svg>
        </div>
        <div class="page-header-info">
          <h2>SCAN QR DISPENSASI</h2>
          <p>Validasi QR Code resmi Guru Piket melalui kamera atau input kode token QR.</p>
        </div>
      </section>

      <section class="qr-manual-card" aria-label="Validasi Kode QR Langsung">
        <label for="qrManualCodeInput" class="qr-manual-title">Masukkan / Pilih Kode QR Aktif (Database Live)</label>
        <form id="qrManualForm" class="qr-manual-row" novalidate>
          <input type="text" id="qrManualCodeInput" class="qr-manual-input" placeholder="DSP-2026-8790" autocomplete="off" />
          <button type="submit" id="btnValidateQrToken" class="btn-qr-validate">Cek QR</button>
        </form>
        <div id="qrQuickApprovedChips" class="qr-quick-chips"></div>
      </section>

      <section class="qr-scanner-card">
        <div class="qr-viewport" id="qrViewport">
          <video id="qrVideoFeed" class="qr-video-feed" playsinline muted hidden></video>

          <div class="qr-viewport-top">
            <button type="button" id="btnSwitchCamera" class="qr-ctrl-circle" aria-label="Ganti Kamera" title="Ganti Kamera">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round">
                <polyline points="23 4 23 10 17 10"></polyline><polyline points="1 20 1 14 7 14"></polyline>
                <path d="M3.51 9a9 9 0 0 1 14.85-3.36L23 10M1 14l4.64 4.36A9 9 0 0 0 20.49 15"></path>
              </svg>
            </button>
            <div class="qr-camera-pill">
              <span class="qr-cam-dot" id="qrCamDot"></span>
              <span id="qrCamStatusText">Kamera Siap</span>
            </div>
            <button type="button" id="btnToggleFlash" class="qr-ctrl-circle" aria-label="Lampu Kilat" title="Lampu Kilat">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round">
                <polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"></polygon>
              </svg>
            </button>
          </div>

          <div class="qr-target-box" id="qrTargetBox" role="button" tabindex="0" aria-label="Simulasikan pemindaian QR Code" title="Ketuk untuk pindai QR ACC aktif">
            <span class="qr-corner tl"></span><span class="qr-corner tr"></span><span class="qr-corner bl"></span><span class="qr-corner br"></span>
            <svg class="qr-sample-graphic" width="126" height="126" viewBox="0 0 120 120" fill="none" aria-hidden="true">
              <rect x="14" y="14" width="34" height="34" rx="4" stroke="rgba(255,255,255,0.28)" stroke-width="6" />
              <rect x="25" y="25" width="12" height="12" rx="1.5" fill="rgba(255,255,255,0.28)" />
              <rect x="72" y="14" width="34" height="34" rx="4" stroke="rgba(255,255,255,0.28)" stroke-width="6" />
              <rect x="83" y="25" width="12" height="12" rx="1.5" fill="rgba(255,255,255,0.28)" />
              <rect x="14" y="72" width="34" height="34" rx="4" stroke="rgba(255,255,255,0.28)" stroke-width="6" />
              <rect x="25" y="83" width="12" height="12" rx="1.5" fill="rgba(255,255,255,0.28)" />
              <rect x="56" y="56" width="10" height="10" rx="1.5" fill="rgba(255,255,255,0.28)" />
            </svg>
            <div class="qr-laser-line" aria-hidden="true"></div>
          </div>

          <div class="qr-viewport-hint">Ketuk kotak QR atau gunakan kamera / input kode QR</div>
        </div>

        <button type="button" id="btnReloadCamera" class="btn-qr-primary">
          <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round">
            <path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"></path>
            <circle cx="12" cy="13" r="4"></circle>
          </svg>
          <span>Scan Ulang / Muat Kamera</span>
        </button>

        <div class="qr-footer-controls">
          <button type="button" id="btnUploadQrGallery" class="btn-qr-gallery">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <rect x="3" y="3" width="18" height="18" rx="2" ry="2"></rect><circle cx="8.5" cy="8.5" r="1.5"></circle><polyline points="21 15 16 10 5 21"></polyline>
            </svg>
            <span>Unggah dari Galeri</span>
          </button>
          <input type="file" id="qrGalleryInput" accept="image/*" hidden />
          <button type="button" id="btnToggleAutoScan" class="qr-autoscan-pill active" aria-pressed="true">
            <span class="autoscan-dot"></span>
            <span id="autoScanLabel">Auto Scan Aktif</span>
          </button>
        </div>
      </section>
    </main>

    <!-- SUB-HALAMAN 3C: STATUS DISPENSASI (GURU MAPEL) -->
    <main id="pageGuruStatus" class="dash-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-guru-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Status</span>
        </div>
        <span class="role-pill-badge">Guru Mapel</span>
      </div>

      <section class="status-header-card">
        <div class="status-header-circle" aria-hidden="true">
          <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="9"></circle><polyline points="12 7 12 12 15.5 14"></polyline>
          </svg>
        </div>
        <div class="status-header-text">
          <h2>STATUS DISPENSASI</h2>
          <p>Daftar izin dispensasi siswa yang telah di-ACC Guru Piket</p>
        </div>
      </section>

      <div id="guruStatusListContainer" class="status-list"></div>
    </main>

    <!-- SUB-HALAMAN 3D: RIWAYAT PENGAJUAN (GURU MAPEL) -->
    <main id="pageGuruRiwayat" class="dash-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-guru-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Riwayat</span>
        </div>
        <span class="role-pill-badge">Guru Mapel</span>
      </div>

      <section class="status-header-card">
        <div class="status-header-circle" aria-hidden="true">
          <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M3 12a9 9 0 1 0 3-6.7L3 8"></path><path d="M3 3v5h5"></path><path d="M12 7v5l3 2"></path>
          </svg>
        </div>
        <div class="status-header-text">
          <h2>RIWAYAT PEMINDAIAN</h2>
          <p>Riwayat hasil verifikasi QR & keputusan dispensasi siswa (reset otomatis setiap 1 minggu).</p>
        </div>
      </section>

      <section class="gr-stat-grid" aria-label="Ringkasan Riwayat">
        <article class="gr-stat-card approved">
          <div class="gr-stat-left">
            <span class="gr-stat-num" id="grApprovedCount">0</span>
            <span class="gr-stat-label">Disetujui</span>
          </div>
          <span class="gr-stat-badge-icon approved" aria-hidden="true">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"></polyline></svg>
          </span>
        </article>
        <article class="gr-stat-card rejected">
          <div class="gr-stat-left">
            <span class="gr-stat-num" id="grRejectedCount">0</span>
            <span class="gr-stat-label">Ditolak</span>
          </div>
          <span class="gr-stat-badge-icon rejected" aria-hidden="true">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
          </span>
        </article>
      </section>

      <div class="filter-pills-row" id="guruRiwayatFilterBar" role="tablist" aria-label="Filter riwayat guru mapel">
        <button type="button" class="gr-filter-pill active" data-gr-filter="all" role="tab" aria-selected="true">Semua</button>
        <button type="button" class="gr-filter-pill" data-gr-filter="scanned" role="tab" aria-selected="false">Sudah Scan Saya</button>
        <button type="button" class="gr-filter-pill" data-gr-filter="approved" role="tab" aria-selected="false">Disetujui</button>
        <button type="button" class="gr-filter-pill" data-gr-filter="rejected" role="tab" aria-selected="false">Ditolak</button>
      </div>

      <div id="guruRiwayatListContainer" class="gr-riwayat-list"></div>
    </main>

    <!-- SUB-HALAMAN 3E: PROFIL GURU MAPEL -->
    <main id="pageGuruProfil" class="dash-content profile-page" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-guru-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Profil</span>
        </div>
        <span class="role-pill-badge">Guru Mapel</span>
      </div>

      <section class="profile-header-card">
        <div class="profile-avatar-wrap">
          <div class="profile-avatar-circle guru-avatar-peach" id="guruProfileAvatarCircle">
            <svg id="guruProfileAvatarDefaultSvg" width="32" height="32" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
              <circle cx="12" cy="8" r="4"></circle><path d="M4 21v-1.5A6.5 6.5 0 0 1 10.5 13h3A6.5 6.5 0 0 1 20 19.5V21z"></path>
            </svg>
            <img id="guruProfileAvatarImg" src="" alt="Foto Profil Guru Mapel" class="avatar-img-fit" hidden />
          </div>
          <span class="avatar-online-dot" title="Online"></span>
        </div>

        <div class="profile-identity">
          <h2 id="guruProfileFullName" class="profile-name">-</h2>
          <span class="profile-active-pill"><span class="pill-green-dot"></span><span>Akun Aktif</span></span>
        </div>

        <button type="button" id="btnGuruProfileSettings" class="btn-guru-gear" aria-label="Pengaturan Akun Guru Mapel" title="Pengaturan Akun">
          <svg width="19" height="19" viewBox="0 0 24 24" fill="currentColor">
            <path d="M19.14 12.94c.04-.3.06-.61.06-.94 0-.32-.02-.64-.07-.94l2.03-1.58a.49.49 0 0 0 .12-.61l-1.92-3.32a.488.488 0 0 0-.59-.22l-2.39.96c-.5-.38-1.03-.7-1.62-.94l-.36-2.54a.484.484 0 0 0-.48-.41h-3.84c-.24 0-.43.17-.47.41l-.36 2.54c-.59.24-1.13.57-1.62.94l-2.39-.96c-.22-.08-.47 0-.59.22L2.74 8.87c-.12.21-.08.47.12.61l2.03 1.58c-.05.3-.09.63-.09.94s.02.64.07.94l-2.03 1.58a.49.49 0 0 0-.12.61l1.92 3.32c.12.22.37.29.59.22l2.39-.96c.5.38 1.03.7 1.62.94l.36 2.54c.05.24.24.41.48.41h3.84c.24 0 .44-.17.47-.41l.36-2.54c.59-.24 1.13-.56 1.62-.94l2.39.96c.22.08.47 0 .59-.22l1.92-3.32c.12-.22.07-.47-.12-.61l-2.01-1.58zM12 15.6c-1.98 0-3.6-1.62-3.6-3.6s1.62-3.6 3.6-3.6 3.6 1.62 3.6 3.6-1.62 3.6-3.6 3.6z" />
          </svg>
        </button>
      </section>

      <input type="file" id="guruProfilePhotoInput" accept="image/png, image/jpeg, image/webp" hidden />

      <section class="profile-pink-card">
        <div class="profile-section-header pink-border">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
            <circle cx="12" cy="7" r="4"></circle>
          </svg>
          <h3>Detail Pengguna</h3>
        </div>
        <div class="gp-detail-list">
          <div class="gp-split-row"><span class="gp-label">NIP</span><span class="gp-value" id="guruProfileNipValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Mata Pelajaran</span><span class="gp-value" id="guruProfileSubjectValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Email</span><span class="gp-value" id="guruProfileEmailValue">-</span></div>
        </div>
      </section>

      <section class="profile-white-card">
        <div class="profile-section-header">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <rect x="3" y="4" width="18" height="16" rx="2"></rect><circle cx="9" cy="10" r="2"></circle><path d="M15 8h2M15 12h2M7 16h10"></path>
          </svg>
          <h3>Akun</h3>
        </div>
        <div class="gp-detail-list">
          <div class="gp-split-row"><span class="gp-label">Username</span><span class="gp-value mono" id="guruProfileUsernameValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Role</span><span class="profile-role-pill">Guru Mapel</span></div>
        </div>
      </section>

      <section class="profile-white-card">
        <div class="profile-section-header">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <circle cx="12" cy="12" r="9"></circle><polyline points="12 7 12 12 15.5 14"></polyline>
          </svg>
          <h3>Aktivitas Login</h3>
        </div>
        <div class="gp-login-list">
          <div class="gp-login-item">
            <span class="gp-label">Akses Pertama</span>
            <div class="gp-date-with-icon"><span class="gp-value" id="guruProfileFirstLoginValue">-</span></div>
          </div>
          <div class="gp-login-item">
            <span class="gp-label">Akses Terakhir</span>
            <div class="gp-last-access-row">
              <div class="gp-date-with-icon"><span class="gp-value" id="guruProfileLastLoginValue">-</span></div>
              <span class="gp-active-badge">Aktif</span>
            </div>
          </div>
        </div>
      </section>

      <button type="button" id="btnGuruLogoutProfile" class="btn-logout-account">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"></path><polyline points="16 17 21 12 16 7"></polyline><line x1="21" y1="12" x2="9" y2="12"></line>
        </svg>
        <span>Keluar dari Akun</span>
      </button>
    </main>
  </div>

  <div class="bottom-nav-dock">
    <nav class="bottom-nav guru-bottom-nav" aria-label="Navigasi Utama Guru Mapel">
      <button type="button" class="bottom-nav-item guru-nav-item active" data-guru-tab="beranda">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path><polyline points="9 22 9 12 15 12 15 22"></polyline></svg></span>
        <span class="nav-label">Beranda</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item" data-guru-tab="scan_qr">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="6" height="6" rx="1"></rect><rect x="15" y="3" width="6" height="6" rx="1"></rect><rect x="3" y="15" width="6" height="6" rx="1"></rect><path d="M15 15h2v2h-2z"></path><path d="M19 15h2v4h-4v-2"></path><path d="M15 19h2"></path></svg></span>
        <span class="nav-label">Scan QR</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item" data-guru-tab="status">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"></circle><polyline points="12 7 12 12 15.5 14"></polyline></svg></span>
        <span class="nav-label">Status</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item" data-guru-tab="riwayat">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 12a9 9 0 1 0 3-6.7L3 8"></path><path d="M3 3v5h5"></path><path d="M12 7v5l3 2"></path></svg></span>
        <span class="nav-label">Riwayat</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item" data-guru-tab="profil">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle></svg></span>
        <span class="nav-label">Profil</span>
      </button>
    </nav>
  </div>
</div>
