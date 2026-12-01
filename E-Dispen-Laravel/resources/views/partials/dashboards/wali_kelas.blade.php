<!-- VIEW 5: AREA DASHBOARD WALI KELAS (PEMANTAU KELAS & UNDUH LAPORAN) -->
<div id="dashboardWaliView" class="view-container dash-bg wali-dashboard" @if(($bootstrap['user']['role'] ?? null) !== 'wali_kelas') hidden @endif>
  <nav class="dash-navbar wali-navbar" aria-label="Navigasi Wali Kelas">
    <div class="dash-nav-left">
      <button type="button" class="btn-hamburger" id="btnWaliMenu" aria-label="Menu">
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
      <button type="button" class="btn-notif" id="btnWaliNotif" aria-label="Notifikasi">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"></path><path d="M10 21h4"></path>
        </svg>
        <span class="notif-badge" id="waliNotifBadge">0</span>
      </button>
      <button type="button" class="btn-lang" id="btnWaliLang">
        <span>ID</span>
        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
          <polyline points="6 9 12 15 18 9"></polyline>
        </svg>
      </button>
      <button type="button" class="btn-avatar" id="btnWaliProfile" aria-label="Profil Wali Kelas">
        <svg id="waliNavAvatarDefaultIcon" width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
          <path d="M12 12c2.7 0 4.8-2.1 4.8-4.8S14.7 2.4 12 2.4 7.2 4.5 7.2 7.2 9.3 12 12 12zm0 2.4c-3.2 0-9.6 1.6-9.6 4.8v2.4h19.2v-2.4c0-3.2-6.4-4.8-9.6-4.8z"></path>
        </svg>
        <img id="waliNavAvatarImg" class="avatar-img-fit" src="" alt="Foto Profil Wali Kelas" hidden />
      </button>
    </div>
  </nav>

  <div class="dash-scroll-viewport">
    <!-- SUB-HALAMAN 5A: BERANDA WALI KELAS -->
    <main id="waliHomePage" class="dash-content wali-content">
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <span class="crumb-muted">Dashboard</span>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Beranda</span>
        </div>
        <span class="role-pill-badge">Wali Kelas</span>
      </div>

      <section class="wali-welcome-card">
        <p>Selamat Datang,</p>
        <h1 id="waliHeroName">-</h1>
        <span class="wali-welcome-role">Wali Kelas • Pemantau Kelas</span>
        <div class="wali-class-row">
          <div>
            <span>Kelas: <span id="waliHomeClassLabel">-</span></span>
            <small>SMK Telkom Purwokerto</small>
          </div>
          <button type="button" data-wali-action="status">Pantau Status <b aria-hidden="true">›</b></button>
        </div>
      </section>

      <section class="wali-main-menu" aria-labelledby="waliMenuTitle">
        <h2 id="waliMenuTitle">Menu Utama</h2>
        <div class="wali-action-grid">
          <button type="button" class="wali-action-card" data-wali-action="pengajuan">
            <span class="wali-action-icon">
              <svg viewBox="0 0 24 24"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><path d="M14 2v6h6M8 13h8M8 17h5"></path><path d="m9 10 1.5 1.5L13 9"></path></svg>
            </span>
            <strong>Pantau Pengajuan</strong>
            <span>Pantau pengajuan siswa menunggu Guru Piket</span>
          </button>

          <button type="button" class="wali-action-card" data-wali-action="siswa">
            <span class="wali-action-icon">
              <svg viewBox="0 0 24 24"><path d="M16 11a4 4 0 1 0-8 0 4 4 0 0 0 8 0Z"></path><path d="M4 21v-2a6 6 0 0 1 12 0v2M17 4a4 4 0 0 1 0 7M19 15a5 5 0 0 1 3 4v2"></path></svg>
            </span>
            <strong>Daftar Siswa</strong>
            <span>Lihat daftar siswa kelas <span id="waliMenuClassInline">-</span></span>
          </button>

          <button type="button" class="wali-action-card" data-wali-action="laporan">
            <span class="wali-action-icon">
              <svg viewBox="0 0 24 24"><path d="M4 19h16M6 16V9h3v7M11 16V5h3v11M16 16v-5h3v5"></path></svg>
            </span>
            <strong>Laporan Dispensasi</strong>
            <span>Lihat ringkasan & unduh rekap CSV/TXT</span>
          </button>

          <button type="button" class="wali-action-card" data-wali-action="riwayat">
            <span class="wali-action-icon">
              <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"></circle><path d="M12 7v5l3 2M5 5l2 2"></path></svg>
            </span>
            <strong>Riwayat Kelas</strong>
            <span>Pantau keputusan Guru Piket & bukti izin</span>
          </button>
        </div>
      </section>

      <aside class="wali-info-note">
        <span class="wali-info-mark" aria-hidden="true">i</span>
        <p>Persetujuan & penerbitan QR diputuskan oleh Guru Piket; Anda dapat memantau status siswa dan mengunduh laporan kelas kapan saja.</p>
      </aside>
    </main>

    <!-- SUB-HALAMAN 5B: DAFTAR SISWA (WALI KELAS) -->
    <main id="waliStudentPage" class="dash-content wali-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-wali-action="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Daftar Siswa</span>
        </div>
        <span class="role-pill-badge">Wali Kelas</span>
      </div>

      <section class="pd-header-card">
        <button type="button" id="waliStudentBack" class="btn-pd-back" aria-label="Kembali ke Beranda">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
        </button>
        <div class="page-header-info">
          <h2>Daftar Siswa</h2>
          <p>Kelas <span id="waliStudentClassHeading">-</span> • <span id="waliStudentTotalBadge">0</span> Siswa Aktif<span id="waliStudentGenderSummary"></span></p>
        </div>
      </section>

      <label class="wali-search">
        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"></circle><path d="m16 16 4 4"></path></svg>
        <input id="waliStudentSearch" type="search" placeholder="Cari nama atau NIS siswa..." autocomplete="off" aria-label="Cari nama atau NIS siswa" />
      </label>

      <section id="waliStudentList" class="wali-student-list" aria-label="Daftar siswa"></section>
    </main>

    <!-- SUB-HALAMAN 5C: LAPORAN DISPENSASI (WALI KELAS) -->
    <main id="waliLaporanPage" class="dash-content wali-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-wali-action="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Laporan</span>
        </div>
        <span class="role-pill-badge">Wali Kelas</span>
      </div>

      <section class="pd-header-card">
        <button type="button" id="waliLaporanBack" class="btn-pd-back" aria-label="Kembali ke Beranda">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
        </button>
        <div class="page-header-info">
          <h2>Laporan Dispensasi Kelas</h2>
          <p>Rekapitulasi langsung PostgreSQL kelas <span id="waliReportClassLabel">-</span></p>
        </div>
      </section>

      <section class="wali-status-stats" aria-label="Ringkasan Laporan">
        <article class="wali-status-stat stat-total"><span>Total Pengajuan</span><strong id="waliReportTotal">0</strong></article>
        <article class="wali-status-stat stat-pending"><span>Menunggu</span><strong id="waliReportPending">0</strong></article>
        <article class="wali-status-stat stat-approved"><span>Disetujui</span><strong id="waliReportApproved">0</strong></article>
        <article class="wali-status-stat stat-rejected"><span>Ditolak</span><strong id="waliReportRejected">0</strong></article>
      </section>

      <section class="profile-white-card">
        <div class="profile-section-header">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M4 19h16M6 16V9h3v7M11 16V5h3v11M16 16v-5h3v5"></path>
          </svg>
          <h3>Ringkasan Kategori Dispensasi</h3>
        </div>
        <div id="waliReportBreakdown" class="gp-detail-list"></div>
      </section>

      <a href="/wali/reports/export?format=csv" id="btnDownloadWaliReportCsv" class="btn-submit-dispen pd-attachment-download">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path><polyline points="7 10 12 15 17 10"></polyline><line x1="12" y1="15" x2="12" y2="3"></line>
        </svg>
        <span>Unduh Rekap Laporan (CSV / Excel)</span>
      </a>

      <a href="/wali/reports/export?format=txt" id="btnDownloadWaliReportTxt" class="btn-secondary pd-attachment-download">
        <span>Unduh Ringkasan Laporan (.TXT)</span>
      </a>
    </main>

    <!-- SUB-HALAMAN 5D: PENGAJUAN WALI KELAS (MODE PEMANTAUAN) -->
    <main id="waliPengajuanPage" class="dash-content wali-content wali-application-page" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-wali-action="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Pengajuan</span>
        </div>
        <span class="role-pill-badge">Wali Kelas</span>
      </div>

      <section class="wali-page-intro">
        <span class="wali-page-intro-icon" aria-hidden="true">
          <svg viewBox="0 0 24 24"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><path d="M14 2v6h6M8 13h8M8 17h5"></path></svg>
        </span>
        <div>
          <h1>PANTAUAN PENGAJUAN</h1>
          <p>Pantau pengajuan dispensasi siswa di kelas Anda yang diproses oleh Guru Piket.</p>
        </div>
      </section>

      <section class="wali-request-stats" aria-label="Ringkasan pengajuan">
        <article class="wali-request-stat stat-total"><strong id="waliTotalCount">0</strong><span>Total Pengajuan</span></article>
        <article class="wali-request-stat stat-pending"><strong id="waliPendingCount">0</strong><span>Menunggu Piket</span></article>
        <article class="wali-request-stat stat-approved"><strong id="waliApprovedCount">0</strong><span>Disetujui</span></article>
      </section>

      <label class="wali-search">
        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"></circle><path d="m16 16 4 4"></path></svg>
        <input id="waliRequestSearch" type="search" placeholder="Cari nama siswa atau keperluan..." autocomplete="off" />
      </label>

      <div class="wali-filter-row" id="waliRequestFilters" role="tablist" aria-label="Filter pengajuan">
        <button type="button" class="active" data-wali-filter="all" role="tab" aria-selected="true">Semua</button>
        <button type="button" data-wali-filter="pending" role="tab" aria-selected="false">Menunggu</button>
        <button type="button" data-wali-filter="approved" role="tab" aria-selected="false">Disetujui</button>
        <button type="button" data-wali-filter="rejected" role="tab" aria-selected="false">Ditolak</button>
      </div>

      <section id="waliRequestList" class="wali-request-list" aria-live="polite"></section>
    </main>

    <!-- SUB-HALAMAN 5E: STATUS DISPENSASI WALI KELAS -->
    <main id="waliStatusPage" class="dash-content wali-content wali-status-page" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-wali-action="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Status</span>
        </div>
        <span class="role-pill-badge">Wali Kelas</span>
      </div>

      <section class="wali-page-intro">
        <span class="wali-page-intro-icon wali-status-intro-icon" aria-hidden="true">
          <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"></circle><path d="M12 7v5l3 2"></path></svg>
        </span>
        <div>
          <h1>STATUS DISPENSASI</h1>
          <p>Pantau perkembangan status & validasi QR siswa di kelas Anda.</p>
        </div>
      </section>

      <section class="wali-class-summary">
        <span class="wali-anon-avatar" aria-hidden="true">
          <svg viewBox="0 0 24 24"><path d="M12 12a4.1 4.1 0 1 0 0-8.2 4.1 4.1 0 0 0 0 8.2Zm0 2c-4.2 0-7.6 2.1-7.6 4.7V21h15.2v-2.3c0-2.6-3.4-4.7-7.6-4.7Z"/></svg>
        </span>
        <div>
          <strong><span id="waliSummaryTeacherName">-</span> <i id="waliSummaryClassTag">• -</i></strong>
          <small>Wali Kelas · SMK Telkom Purwokerto</small>
        </div>
        <span class="wali-class-count"><b id="waliSummaryStudentCount">0</b><small>Siswa</small></span>
      </section>

      <section class="wali-status-stats" aria-label="Ringkasan status dispensasi">
        <article class="wali-status-stat stat-total"><span>Total</span><strong id="waliStatusTotal">0</strong></article>
        <article class="wali-status-stat stat-pending"><span>Menunggu</span><strong id="waliStatusPending">0</strong></article>
        <article class="wali-status-stat stat-approved"><span>Disetujui</span><strong id="waliStatusApproved">0</strong></article>
        <article class="wali-status-stat stat-rejected"><span>Ditolak</span><strong id="waliStatusRejected">0</strong></article>
      </section>

      <section class="wali-status-chart" aria-label="Ringkasan persentase status">
        <div class="wali-status-chart-head"><strong>RINGKASAN PENGAJUAN</strong><span id="waliStatusChartTotal">Total 0 Dispensasi</span></div>
        <div class="wali-status-bar" aria-hidden="true"><span class="bar-pending"></span><span class="bar-approved"></span><span class="bar-rejected"></span></div>
        <div class="wali-status-legend">
          <span><i class="dot-pending"></i>Menunggu (<span id="waliLegendPending">0</span>)</span>
          <span><i class="dot-approved"></i>Disetujui (<span id="waliLegendApproved">0</span>)</span>
          <span><i class="dot-rejected"></i>Ditolak (<span id="waliLegendRejected">0</span>)</span>
        </div>
      </section>

      <label class="wali-search">
        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"></circle><path d="m16 16 4 4"></path></svg>
        <input id="waliStatusSearch" type="search" placeholder="Cari nama siswa..." autocomplete="off" />
      </label>

      <div class="wali-filter-row" id="waliStatusFilters" role="tablist" aria-label="Filter status dispensasi">
        <button type="button" class="active" data-wali-status-filter="all" role="tab" aria-selected="true">Semua</button>
        <button type="button" data-wali-status-filter="pending" role="tab" aria-selected="false">Menunggu</button>
        <button type="button" data-wali-status-filter="approved" role="tab" aria-selected="false">Disetujui</button>
        <button type="button" data-wali-status-filter="rejected" role="tab" aria-selected="false">Ditolak</button>
      </div>

      <section id="waliStatusList" class="wali-request-list wali-status-list" aria-live="polite"></section>
    </main>

    <!-- SUB-HALAMAN 5F: RIWAYAT DISPENSASI WALI KELAS -->
    <main id="waliHistoryPage" class="dash-content wali-content wali-history-page" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-wali-action="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Riwayat</span>
        </div>
        <span class="role-pill-badge">Wali Kelas</span>
      </div>

      <section class="wali-page-intro">
        <span class="wali-page-intro-icon wali-history-intro-icon" aria-hidden="true">
          <svg viewBox="0 0 24 24"><path d="M3 12a9 9 0 1 0 2.6-6.4L3 8"></path><path d="M3 3v5h5M12 7v5l3 2"></path></svg>
        </span>
        <div>
          <h1>RIWAYAT DISPENSASI</h1>
          <p>Pantau riwayat pengajuan siswa di kelas Anda yang sudah diputuskan Guru Piket (reset setiap 1 semester / 6 bulan).</p>
        </div>
      </section>

      <section class="wali-history-stats" aria-label="Ringkasan riwayat dispensasi">
        <article class="wali-history-stat approved-history"><strong><span id="waliHistoryApprovedCount">0</span></strong><span>Disetujui</span><i aria-hidden="true">✓</i></article>
        <article class="wali-history-stat rejected-history"><strong><span id="waliHistoryRejectedCount">0</span></strong><span>Ditolak</span><i aria-hidden="true">×</i></article>
      </section>

      <div class="wali-history-controls">
        <div class="wali-history-filters" id="waliHistoryFilters" role="tablist" aria-label="Filter riwayat">
          <button type="button" class="active" data-wali-history-filter="all" role="tab" aria-selected="true">Semua</button>
          <button type="button" data-wali-history-filter="approved" role="tab" aria-selected="false">Disetujui</button>
          <button type="button" data-wali-history-filter="rejected" role="tab" aria-selected="false">Ditolak</button>
        </div>
        <div class="wali-history-month">
          <div class="wali-history-month-display" aria-hidden="true">
            <svg class="wali-month-cal" viewBox="0 0 24 24"><rect x="3" y="5" width="18" height="16" rx="2"></rect><path d="M16 3v4M8 3v4M3 10h18"></path></svg>
            <span id="waliHistoryMonthDisplay">Semua Bulan</span>
            <span class="wali-select-chevron">
              <svg viewBox="0 0 24 24"><polyline points="6 9 12 15 18 9"></polyline></svg>
            </span>
          </div>
          <select id="waliHistoryMonth" aria-label="Pilih bulan riwayat">
            <option value="all" selected>Semua Bulan</option>
          </select>
        </div>
      </div>

      <label class="wali-search wali-history-search">
        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"></circle><path d="m16 16 4 4"></path></svg>
        <input id="waliHistorySearch" type="search" placeholder="Cari nama siswa..." autocomplete="off" />
      </label>

      <div class="wali-list-date"><strong id="waliHistoryMonthHeading">SEMUA PERIODE</strong></div>
      <section id="waliHistoryList" class="wali-request-list wali-history-list" aria-live="polite"></section>
    </main>

    <!-- SUB-HALAMAN 5G: PROFIL WALI KELAS -->
    <main id="waliProfilePage" class="dash-content profile-page" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-wali-action="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Profil</span>
        </div>
        <span class="role-pill-badge">Wali Kelas</span>
      </div>

      <section class="profile-header-card">
        <div class="profile-avatar-wrap">
          <div class="profile-avatar-circle" id="waliProfileAvatarCircle">
            <svg id="waliProfileAvatarDefaultIcon" width="32" height="32" viewBox="0 0 24 24" fill="currentColor"><path d="M12 12a4.1 4.1 0 1 0 0-8.2 4.1 4.1 0 0 0 0 8.2Zm0 2c-4.2 0-7.6 2.1-7.6 4.7V21h15.2v-2.3c0-2.6-3.4-4.7-7.6-4.7Z"/></svg>
            <img id="waliProfileAvatarImg" src="" alt="Foto Profil Wali Kelas" class="avatar-img-fit" hidden />
          </div>
          <span class="avatar-online-dot" title="Online"></span>
        </div>

        <div class="profile-identity">
          <h2 id="waliProfileFullName" class="profile-name">-</h2>
          <span class="profile-active-pill"><span class="pill-green-dot"></span><span>Akun Aktif</span></span>
        </div>

        <button type="button" class="btn-guru-gear" id="btnWaliProfileSettings" aria-label="Pengaturan profil" title="Pengaturan profil">
          <svg width="19" height="19" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M19.14 12.94c.04-.3.06-.61.06-.94 0-.32-.02-.64-.07-.94l2.03-1.58a.49.49 0 0 0 .12-.61l-1.92-3.32a.488.488 0 0 0-.59-.22l-2.39.96c-.5-.38-1.03-.7-1.62-.94l-.36-2.54a.484.484 0 0 0-.48-.41h-3.84c-.24 0-.43.17-.47.41l-.36 2.54c-.59.24-1.13.57-1.62.94l-2.39-.96c-.22-.08-.47 0-.59.22L2.74 8.87c-.12.21-.08.47.12.61l2.03 1.58c-.05.3-.09.63-.09.94s.02.64.07.94l-2.03 1.58a.49.49 0 0 0-.12.61l1.92 3.32c.12.22.37.29.59.22l2.39-.96c.5.38 1.03.7 1.62.94l.36 2.54c.05.24.24.41.48.41h3.84c.24 0 .44-.17.47-.41l.36-2.54c.59-.24 1.13-.56 1.62-.94l2.39.96c.22.08.47 0 .59-.22l1.92-3.32c.12-.22.07-.47-.12-.61l-2.01-1.58zM12 15.6c-1.98 0-3.6-1.62-3.6-3.6s1.62-3.6 3.6-3.6 3.6 1.62 3.6 3.6-1.62 3.6-3.6 3.6z"/></svg>
        </button>
      </section>

      <input type="file" id="waliProfilePhotoInput" accept="image/png, image/jpeg, image/webp" hidden />

      <section class="profile-pink-card">
        <div class="profile-section-header pink-border">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
            <circle cx="12" cy="7" r="4"></circle>
          </svg>
          <h3>Detail Pengguna</h3>
        </div>
        <div class="gp-detail-list">
          <div class="gp-split-row"><span class="gp-label">NIP</span><span class="gp-value" id="waliProfileNipValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Kelas Binaan</span><span class="gp-value" id="waliProfileClassValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Jurusan</span><span class="gp-value" id="waliProfileMajorValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Email</span><span class="gp-value" id="waliProfileEmailValue">-</span></div>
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
          <div class="gp-split-row"><span class="gp-label">Username</span><span class="gp-value mono" id="waliProfileUsernameValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Role</span><span class="profile-role-pill">Wali Kelas</span></div>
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
            <div class="gp-date-with-icon"><span class="gp-value" id="waliProfileFirstLoginValue">-</span></div>
          </div>
          <div class="gp-login-item">
            <span class="gp-label">Akses Terakhir</span>
            <div class="gp-last-access-row">
              <div class="gp-date-with-icon"><span class="gp-value" id="waliProfileLastLoginValue">-</span></div>
              <span class="gp-active-badge">Aktif</span>
            </div>
          </div>
        </div>
      </section>

      <button type="button" id="btnWaliLogout" class="btn-logout-account">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"></path><polyline points="16 17 21 12 16 7"></polyline><line x1="21" y1="12" x2="9" y2="12"></line></svg>
        <span>Keluar dari Akun</span>
      </button>
    </main>
  </div>

  <div class="bottom-nav-dock">
    <nav class="bottom-nav guru-bottom-nav wali-bottom-nav" aria-label="Menu Wali Kelas">
      <button type="button" class="bottom-nav-item guru-nav-item wali-tab active" data-wali-action="beranda">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path><polyline points="9 22 9 12 15 12 15 22"></polyline></svg></span>
        <span class="nav-label">Beranda</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item wali-tab" data-wali-action="pengajuan">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><path d="M14 2v6h6M8 13h8M8 17h5"></path></svg></span>
        <span class="nav-label">Pengajuan</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item wali-tab" data-wali-action="status">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"></circle><path d="M12 7v5l3 2"></path></svg></span>
        <span class="nav-label">Status</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item wali-tab" data-wali-action="riwayat">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 12a9 9 0 1 0 3-6.7L3 8"></path><path d="M3 3v5h5"></path><path d="M12 7v5l3 2"></path></svg></span>
        <span class="nav-label">Riwayat</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item wali-tab" data-wali-action="profil">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"></circle><path d="M4 21a8 8 0 0 1 16 0"></path></svg></span>
        <span class="nav-label">Profil</span>
      </button>
    </nav>
  </div>
</div>
