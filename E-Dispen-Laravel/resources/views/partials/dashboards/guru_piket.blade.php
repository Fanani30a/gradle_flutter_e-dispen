<!-- VIEW 4: AREA DASHBOARD GURU PIKET (PEMUTUS UTAMA & PENERBIT QR) -->
<div id="dashboardGuruPiketView" class="view-container dash-bg" @if(($bootstrap['user']['role'] ?? null) !== 'guru_piket') hidden @endif>
  <nav class="dash-navbar" aria-label="Header Dashboard Guru Piket">
    <div class="dash-nav-left">
      <button type="button" class="btn-hamburger" id="btnPiketSidebarToggle" aria-label="Menu">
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
      <button type="button" class="btn-notif" id="btnPiketNotif" aria-label="Notifikasi">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"></path><path d="M13.73 21a2 2 0 0 1-3.46 0"></path>
        </svg>
        <span class="notif-badge" id="piketNotifBadge">0</span>
      </button>
      <button type="button" class="btn-lang" id="btnPiketLang">
        <span>ID</span>
        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
          <polyline points="6 9 12 15 18 9"></polyline>
        </svg>
      </button>
      <button type="button" class="btn-avatar" id="navPiketAvatarBtn" data-piket-page="profil" title="Profil Guru Piket" aria-label="Profil Guru Piket">
        <svg id="navPiketAvatarDefaultIcon" width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
          <path d="M12 12c2.7 0 4.8-2.1 4.8-4.8S14.7 2.4 12 2.4 7.2 4.5 7.2 7.2 9.3 12 12 12zm0 2.4c-3.2 0-9.6 1.6-9.6 4.8v2.4h19.2v-2.4c0-3.2-6.4-4.8-9.6-4.8z" />
        </svg>
        <img id="navPiketAvatarImg" src="" alt="Foto Profil Guru Piket" class="avatar-img-fit" hidden />
      </button>
    </div>
  </nav>

  <div class="dash-scroll-viewport">
    <!-- SUB-HALAMAN 4A: BERANDA GURU PIKET -->
    <main id="pagePiketBeranda" class="dash-content">
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <span class="crumb-muted">Dashboard</span>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Beranda</span>
        </div>
        <span class="role-pill-badge">Guru Piket</span>
      </div>

      <section class="wali-welcome-card">
        <p>Selamat Datang,</p>
        <h1 id="piketHeroName">-</h1>
        <span class="wali-welcome-role">Guru Piket • Pemutus & Penerbit QR</span>
        <div class="wali-class-row">
          <div>
            <span>Jadwal Piket: <span id="piketHomeScheduleLabel">-</span></span>
            <small>SMK Telkom Purwokerto</small>
          </div>
          <button type="button" data-piket-page="pengajuan">Lihat Pengajuan <b aria-hidden="true">›</b></button>
        </div>
      </section>

      <section class="piket-stats-grid" aria-label="Statistik Pengajuan">
        <article class="piket-stat-card pink">
          <span class="piket-stat-num red" id="piketCountTotal">0</span>
          <span class="piket-stat-label">Total Pengajuan</span>
        </article>
        <article class="piket-stat-card amber">
          <span class="piket-stat-num amber" id="piketCountMenunggu">0</span>
          <span class="piket-stat-label">Menunggu<br />Pemeriksaan</span>
        </article>
        <article class="piket-stat-card green">
          <span class="piket-stat-num green" id="piketCountDisetujui">0</span>
          <span class="piket-stat-label">Disetujui</span>
        </article>
        <article class="piket-stat-card pink">
          <span class="piket-stat-num red" id="piketCountDitolak">0</span>
          <span class="piket-stat-label">Ditolak</span>
        </article>
      </section>

      <section class="piket-recent-section">
        <div class="piket-section-header">
          <h3>Pengajuan Terbaru</h3>
          <button type="button" class="summary-link-btn" data-piket-page="pengajuan">Lihat Semua</button>
        </div>
        <div class="piket-recent-card" id="piketRecentList"></div>
      </section>
    </main>

    <!-- SUB-HALAMAN 4B: PENGAJUAN DISPENSASI (GURU PIKET) -->
    <main id="pagePiketPengajuan" class="dash-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-piket-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Pengajuan</span>
        </div>
        <span class="role-pill-badge">Guru Piket</span>
      </div>

      <section class="page-header-card">
        <div class="qr-header-icon-box" aria-hidden="true">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline>
            <line x1="16" y1="13" x2="8" y2="13"></line><line x1="16" y1="17" x2="8" y2="17"></line>
          </svg>
        </div>
        <div class="page-header-info">
          <h2>PENGAJUAN DISPENSASI</h2>
          <p>Putuskan pengajuan siswa langsung ke database PostgreSQL & terbitkan QR otomatis.</p>
        </div>
      </section>

      <section class="pp-stats-grid" aria-label="Ringkasan Pengajuan Dispensasi">
        <article class="pp-stat-card amber"><span class="pp-stat-num amber" id="ppCountMenunggu">0</span><span class="pp-stat-label amber">Menunggu</span></article>
        <article class="pp-stat-card green"><span class="pp-stat-num green" id="ppCountDisetujui">0</span><span class="pp-stat-label green">Disetujui</span></article>
        <article class="pp-stat-card pink"><span class="pp-stat-num red" id="ppCountDitolak">0</span><span class="pp-stat-label red">Ditolak</span></article>
      </section>

      <div class="pp-search-box">
        <span class="pp-search-icon" aria-hidden="true">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line>
          </svg>
        </span>
        <input type="search" id="piketSearchInput" class="pp-search-input" placeholder="Cari nama siswa atau kelas..." autocomplete="off" />
      </div>

      <div class="pp-filter-scroll" id="piketFilterBar" role="tablist" aria-label="Filter pengajuan dispensasi">
        <button type="button" class="pp-filter-pill" data-pp-filter="all" role="tab" aria-selected="false">Semua</button>
        <button type="button" class="pp-filter-pill active" data-pp-filter="waiting" role="tab" aria-selected="true">Menunggu (<span id="ppTabWaitCount">0</span>)</button>
        <button type="button" class="pp-filter-pill" data-pp-filter="approved" role="tab" aria-selected="false">Disetujui (<span id="ppTabApprovedCount">0</span>)</button>
        <button type="button" class="pp-filter-pill" data-pp-filter="rejected" role="tab" aria-selected="false">Ditolak (<span id="ppTabRejectedCount">0</span>)</button>
      </div>

      <div id="piketPengajuanListContainer" class="pp-cards-list"></div>
    </main>

    <!-- SUB-HALAMAN 4C: DETAIL PENGAJUAN (GURU PIKET) -->
    <main id="pagePiketDetail" class="dash-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-piket-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Detail Pengajuan</span>
        </div>
        <span class="role-pill-badge">Guru Piket</span>
      </div>

      <section class="pd-header-card">
        <button type="button" id="btnBackFromPiketDetail" class="btn-pd-back" aria-label="Kembali ke Daftar Pengajuan">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
        </button>
        <h2 class="pd-header-title">Detail Pengajuan</h2>
      </section>

      <section class="pd-student-card">
        <div class="pd-student-left">
          <div class="pd-initial-circle" id="pdStudentInitials">SW</div>
          <div class="pd-student-meta">
            <h3 id="pdStudentName">-</h3>
            <p id="pdStudentClassNis">-</p>
          </div>
        </div>
        <span class="piket-status-pill waiting" id="pdStatusBadge">Menunggu</span>
      </section>

      <section class="pd-info-card">
        <div class="pd-info-group"><span class="pd-info-label">Kategori & Keperluan</span><p class="pd-info-value" id="pdReasonText">-</p></div>
        <div class="pd-info-group"><span class="pd-info-label">Tanggal Dispensasi</span><p class="pd-info-value" id="pdDateText">-</p></div>
        <div class="pd-info-group"><span class="pd-info-label">Waktu</span><p class="pd-info-value" id="pdTimeText">-</p></div>
      </section>

      <section class="pd-attachment-card" id="pdAttachmentCard">
        <span class="pd-info-label">Bukti Lampiran</span>
        <div class="pd-attachment-box">
          <div class="pd-attachment-left">
            <span class="pd-clip-icon" aria-hidden="true">
              <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M21.44 11.05l-9.19 9.19a6 6 0 0 1-8.49-8.49l9.19-9.19a4 4 0 0 1 5.66 5.66l-9.2 9.19a2 2 0 0 1-2.83-2.83l8.49-8.48"></path></svg>
            </span>
            <div class="pd-file-meta">
              <strong id="pdFileName">-</strong>
              <span id="pdFileSize">-</span>
            </div>
          </div>
          <button type="button" id="btnViewPiketAttachment" class="btn-pd-view-file">Lihat</button>
        </div>
      </section>

      <section class="pd-info-banner" id="pdQrInfoBanner" role="note">
        <span class="pd-info-icon" aria-hidden="true">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"></circle><line x1="12" y1="16" x2="12" y2="12"></line><line x1="12" y1="8" x2="12.01" y2="8"></line></svg>
        </span>
        <p id="pdBannerMessage">Jika disetujui, QR Code dibuat otomatis oleh sistem.</p>
      </section>

      <div class="pd-action-stack" id="pdActionButtonsGroup">
        <button type="button" id="btnPdApprove" class="btn-pd-approve">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"></polyline></svg>
          <span>SETUJUI PENGAJUAN & TERBITKAN QR</span>
        </button>
        <button type="button" id="btnPdReject" class="btn-pd-reject">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.8" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
          <span>TOLAK PENGAJUAN</span>
        </button>
      </div>
    </main>

    <!-- SUB-HALAMAN 4D: TOLAK PENGAJUAN (GURU PIKET) -->
    <main id="pagePiketTolak" class="dash-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-piket-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Tolak Pengajuan</span>
        </div>
        <span class="role-pill-badge">Guru Piket</span>
      </div>

      <section class="pd-header-card">
        <button type="button" id="btnBackFromPiketReject" class="btn-pd-back" aria-label="Kembali ke Detail Pengajuan">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
        </button>
        <h2 class="pd-header-title">Tolak Pengajuan</h2>
      </section>

      <section class="pd-student-card">
        <div class="pd-student-left">
          <div class="pd-initial-circle" id="prStudentInitials">SW</div>
          <div class="pd-student-meta"><h3 id="prStudentName">-</h3><p id="prStudentClassNis">-</p></div>
        </div>
        <span class="piket-status-pill waiting" id="prStatusBadge">Menunggu</span>
      </section>

      <section class="pr-form-card">
        <form id="piketRejectForm" novalidate>
          <div class="pr-field-header">
            <label for="prRejectReasonInput" class="pr-label">Alasan Penolakan <span class="req-star">*</span></label>
            <p class="pr-helper-text">Alasan akan tersimpan di database & dikirim ke siswa.</p>
          </div>
          <textarea id="prRejectReasonInput" class="pr-textarea" maxlength="200" placeholder="Tuliskan alasan penolakan pengajuan dispensasi..." required></textarea>
          <div class="pr-char-counter"><span id="prCharCount">0</span> / 200</div>
          <div class="pr-quick-chips" role="group" aria-label="Template alasan penolakan">
            <button type="button" class="pr-chip-btn" data-reject-template="Bukti kurang jelas">Bukti kurang jelas</button>
            <button type="button" class="pr-chip-btn" data-reject-template="Jadwal bentrok">Jadwal bentrok</button>
            <button type="button" class="pr-chip-btn" data-reject-template="Data tidak sesuai">Data tidak sesuai</button>
          </div>
          <div id="prRejectAlert" class="alert-box" role="status" aria-live="polite" hidden></div>
        </form>
      </section>

      <div class="pd-action-stack">
        <button type="submit" form="piketRejectForm" id="btnPrSubmitReject" class="btn-pd-approve"><span>KIRIM PENOLAKAN</span></button>
        <button type="button" id="btnPrCancelReject" class="btn-pd-reject"><span>BATAL</span></button>
      </div>
    </main>

    <!-- SUB-HALAMAN 4E: QR DISPEN (GURU PIKET) -->
    <main id="pagePiketQrDispen" class="dash-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-piket-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">QR Dispen</span>
        </div>
        <span class="role-pill-badge">Guru Piket</span>
      </div>

      <section class="pq-header-card">
        <h2 class="pq-header-title">QR Dispen</h2>
        <button type="button" id="btnPqHeaderNotif" class="btn-pq-bell" aria-label="Notifikasi QR Dispen" title="Notifikasi QR">
          <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"></path><path d="M13.73 21a2 2 0 0 1-3.46 0"></path></svg>
        </button>
      </section>

      <section class="pq-stats-grid" aria-label="Statistik QR Dispensasi">
        <article class="pq-stat-card green"><span class="pq-stat-num green" id="pqCountAktif">0</span><span class="pq-stat-label green">QR Aktif</span></article>
        <article class="pq-stat-card neutral"><span class="pq-stat-num dark" id="pqCountTerpakai">0</span><span class="pq-stat-label muted">Sudah Dipindai</span></article>
        <article class="pq-stat-card pink"><span class="pq-stat-num red" id="pqCountKedaluwarsa">0</span><span class="pq-stat-label red">Total Terbit</span></article>
      </section>

      <section class="pq-info-banner" role="note">
        <span class="pq-info-icon" aria-hidden="true"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"></circle><line x1="12" y1="16" x2="12" y2="12"></line><line x1="12" y1="8" x2="12.01" y2="8"></line></svg></span>
        <p>QR Code diterbitkan otomatis oleh Guru Piket dan dapat langsung dipindai Guru Mapel.</p>
      </section>

      <div id="piketQrListContainer" class="pq-cards-list"></div>
    </main>

    <!-- SUB-HALAMAN 4F: RIWAYAT DISPENSASI (GURU PIKET) -->
    <main id="pagePiketRiwayat" class="dash-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-piket-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Riwayat</span>
        </div>
        <span class="role-pill-badge">Guru Piket</span>
      </div>

      <section class="status-header-card">
        <div class="status-header-circle" aria-hidden="true"><svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 12a9 9 0 1 0 3-6.7L3 8"></path><path d="M3 3v5h5"></path><path d="M12 7v5l3 2"></path></svg></div>
        <div class="status-header-text"><h2>RIWAYAT DISPENSASI</h2><p>Seluruh keputusan pengajuan dispensasi dari Guru Piket (reset otomatis setiap 1 minggu).</p></div>
      </section>

      <section class="gr-stat-grid" aria-label="Ringkasan Riwayat Dispensasi">
        <article class="gr-stat-card approved"><div class="gr-stat-left"><span class="gr-stat-num" id="prwApprovedCount">0</span><span class="gr-stat-label">Disetujui</span></div><span class="gr-stat-badge-icon approved" aria-hidden="true"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><polyline points="20 6 9 17 4 12"></polyline></svg></span></article>
        <article class="gr-stat-card rejected"><div class="gr-stat-left"><span class="gr-stat-num" id="prwRejectedCount">0</span><span class="gr-stat-label">Ditolak</span></div><span class="gr-stat-badge-icon rejected" aria-hidden="true"><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg></span></article>
      </section>

      <div class="filter-pills-row" id="piketRiwayatFilterBar" role="tablist" aria-label="Filter riwayat dispensasi guru piket">
        <button type="button" class="prw-filter-pill active" data-prw-filter="all" role="tab" aria-selected="true">Semua</button>
        <button type="button" class="prw-filter-pill" data-prw-filter="approved" role="tab" aria-selected="false">Disetujui</button>
        <button type="button" class="prw-filter-pill" data-prw-filter="rejected" role="tab" aria-selected="false">Ditolak</button>
      </div>

      <div id="piketRiwayatListContainer" class="gr-riwayat-list"></div>
    </main>

    <!-- SUB-HALAMAN 4G: PROFIL GURU PIKET -->
    <main id="pagePiketProfil" class="dash-content profile-page" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-piket-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Profil</span>
        </div>
        <span class="role-pill-badge">Guru Piket</span>
      </div>

      <section class="profile-header-card">
        <div class="profile-avatar-wrap">
          <div class="profile-avatar-circle" id="piketProfileAvatarCircle">
            <svg id="piketProfileAvatarDefaultIcon" width="32" height="32" viewBox="0 0 24 24" fill="currentColor"><path d="M12 12c2.7 0 4.8-2.1 4.8-4.8S14.7 2.4 12 2.4 7.2 4.5 7.2 7.2 9.3 12 12 12zm0 2.4c-3.2 0-9.6 1.6-9.6 4.8v2.4h19.2v-2.4c0-3.2-6.4-4.8-9.6-4.8z" /></svg>
            <img id="piketProfileAvatarImg" src="" alt="Foto Profil Guru Piket" class="avatar-img-fit" hidden />
          </div>
          <span class="avatar-online-dot" title="Online"></span>
        </div>

        <div class="profile-identity">
          <h2 id="piketProfileFullName" class="profile-name">-</h2>
          <span class="profile-active-pill"><span class="pill-green-dot"></span><span>Akun Aktif</span></span>
        </div>

        <button type="button" id="btnPiketProfileSettings" class="btn-guru-gear" aria-label="Pengaturan Akun Guru Piket" title="Pengaturan Akun">
          <svg width="19" height="19" viewBox="0 0 24 24" fill="currentColor"><path d="M19.14 12.94c.04-.3.06-.61.06-.94 0-.32-.02-.64-.07-.94l2.03-1.58a.49.49 0 0 0 .12-.61l-1.92-3.32a.488.488 0 0 0-.59-.22l-2.39.96c-.5-.38-1.03-.7-1.62-.94l-.36-2.54a.484.484 0 0 0-.48-.41h-3.84c-.24 0-.43.17-.47.41l-.36 2.54c-.59.24-1.13.57-1.62.94l-2.39-.96c-.22-.08-.47 0-.59.22L2.74 8.87c-.12.21-.08.47.12.61l2.03 1.58c-.05.3-.09.63-.09.94s.02.64.07.94l-2.03 1.58a.49.49 0 0 0-.12.61l1.92 3.32c.12.22.37.29.59.22l2.39-.96c.5.38 1.03.7 1.62.94l.36 2.54c.05.24.24.41.48.41h3.84c.24 0 .44-.17.47-.41l.36-2.54c.59-.24 1.13-.56 1.62-.94l2.39.96c.22.08.47 0 .59-.22l1.92-3.32c.12-.22.07-.47-.12-.61l-2.01-1.58zM12 15.6c-1.98 0-3.6-1.62-3.6-3.6s1.62-3.6 3.6-3.6 3.6 1.62 3.6 3.6-1.62 3.6-3.6 3.6z" /></svg>
        </button>
      </section>

      <input type="file" id="piketProfilePhotoInput" accept="image/png, image/jpeg, image/webp" hidden />

      <section class="profile-pink-card">
        <div class="profile-section-header pink-border">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
            <circle cx="12" cy="7" r="4"></circle>
          </svg>
          <h3>Detail Pengguna</h3>
        </div>
        <div class="gp-detail-list">
          <div class="gp-split-row"><span class="gp-label">NIP</span><span class="gp-value" id="piketProfileNipValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Tugas / Jabatan</span><span class="gp-value">Guru Piket Harian</span></div>
          <div class="gp-split-row"><span class="gp-label">Jadwal Piket</span><span class="gp-value" id="piketProfileScheduleValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Email</span><span class="gp-value" id="piketProfileEmailValue">-</span></div>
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
          <div class="gp-split-row"><span class="gp-label">Username</span><span class="gp-value mono" id="piketProfileUsernameValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Role</span><span class="profile-role-pill">Guru Piket</span></div>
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
            <div class="gp-date-with-icon"><span class="gp-value" id="piketProfileFirstLoginValue">-</span></div>
          </div>
          <div class="gp-login-item">
            <span class="gp-label">Akses Terakhir</span>
            <div class="gp-last-access-row">
              <div class="gp-date-with-icon"><span class="gp-value" id="piketProfileLastLoginValue">-</span></div>
              <span class="gp-active-badge">Aktif</span>
            </div>
          </div>
        </div>
      </section>

      <button type="button" id="btnPiketLogoutProfile" class="btn-logout-account">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"></path><polyline points="16 17 21 12 16 7"></polyline><line x1="21" y1="12" x2="9" y2="12"></line></svg>
        <span>Keluar dari Akun</span>
      </button>
    </main>
  </div>

  <div class="bottom-nav-dock">
    <nav class="bottom-nav guru-bottom-nav" aria-label="Navigasi Utama Guru Piket">
      <button type="button" class="bottom-nav-item guru-nav-item piket-nav-item active" data-piket-tab="beranda">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path><polyline points="9 22 9 12 15 12 15 22"></polyline></svg></span>
        <span class="nav-label">Beranda</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item piket-nav-item" data-piket-tab="pengajuan">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline><line x1="16" y1="13" x2="8" y2="13"></line><line x1="16" y1="17" x2="8" y2="17"></line></svg></span>
        <span class="nav-label">Pengajuan</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item piket-nav-item" data-piket-tab="qr_dispen">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="6" height="6" rx="1"></rect><rect x="15" y="3" width="6" height="6" rx="1"></rect><rect x="3" y="15" width="6" height="6" rx="1"></rect><path d="M15 15h2v2h-2z"></path><path d="M19 15h2v4h-4v-2"></path><path d="M15 19h2"></path></svg></span>
        <span class="nav-label">QR Dispen</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item piket-nav-item" data-piket-tab="riwayat">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 12a9 9 0 1 0 3-6.7L3 8"></path><path d="M3 3v5h5"></path><path d="M12 7v5l3 2"></path></svg></span>
        <span class="nav-label">Riwayat</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item piket-nav-item" data-piket-tab="profil">
        <span class="nav-icon-wrap"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle></svg></span>
        <span class="nav-label">Profil</span>
      </button>
    </nav>
  </div>
</div>
