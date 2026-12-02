<!-- OVERLAY MENU CEPAT (HAMBURGER DRAWER) -->
<section id="quickMenuOverlay" class="quick-menu-overlay" aria-label="Menu aplikasi" hidden>
  <div class="quick-menu-topbar">
    <button type="button" id="quickMenuClose" class="quick-menu-close" aria-label="Tutup menu">
      <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 6 12 12M18 6 6 18"></path></svg>
    </button>
    <button type="button" id="quickMenuApps" class="quick-menu-apps" aria-label="Dashboard">
      <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="4" y="4" width="6" height="6" rx="1"></rect><rect x="14" y="4" width="6" height="6" rx="1"></rect><rect x="4" y="14" width="6" height="6" rx="1"></rect><rect x="14" y="14" width="6" height="6" rx="1"></rect></svg>
    </button>
  </div>

  <div class="quick-menu-content">
    <div class="quick-menu-brand" aria-label="E-Dispen">
      <span class="quick-menu-svg" aria-hidden="true">
        <svg width="56" height="32" viewBox="0 0 185 100" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path d="M52 10H116L106 28H69L61 42H98L88 60H51L42 76H80L70 94H6L46 21C49 14 54 10 62 10Z" fill="#E12525" />
          <path fill-rule="evenodd" clip-rule="evenodd" d="M124 10H150C173 10 183 25 177 52C171 79 152 94 123 94H78L124 10ZM138 29L113 75H127C142 75 152 67 156 52C159 37 153 29 138 29Z" fill="#9CA3AF" />
        </svg>
      </span>
      <span class="quick-menu-brand-copy">
        <strong><em>E-</em>DISPEN</strong>
        <small id="quickMenuPortal">SISWA PORTAL</small>
      </span>
    </div>

    <nav id="quickMenuLinks" class="quick-menu-links" aria-label="Menu cepat">
      <button type="button" class="quick-menu-item" id="quickMenuDashboard">
        <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="4" y="4" width="6" height="6" rx="1"></rect><rect x="14" y="4" width="6" height="6" rx="1"></rect><rect x="4" y="14" width="6" height="6" rx="1"></rect><rect x="14" y="14" width="6" height="6" rx="1"></rect></svg>
        <span>Dashboard</span>
      </button>
      <button type="button" class="quick-menu-item quick-menu-wali-item" id="quickMenuStudents" hidden>
        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="9" cy="8" r="3"></circle><path d="M3.5 20v-1a5.5 5.5 0 0 1 11 0v1M16 5.5a3 3 0 0 1 0 5.8M17 14a4.5 4.5 0 0 1 3.5 4.4V20"></path></svg>
        <span>Daftar Siswa</span>
      </button>
      <button type="button" class="quick-menu-item quick-menu-wali-item" id="quickMenuReport" hidden>
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19h16M6 16V9h3v7M11 16V5h3v11M16 16v-5h3v5"></path></svg>
        <span>Laporan Kelas</span>
      </button>
      <button type="button" class="quick-menu-item" id="quickMenuGuide">
        <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="5" y="3" width="14" height="18" rx="2"></rect><path d="M9 8h6M9 12h6M9 16h4"></path></svg>
        <span>Panduan Penggunaan</span>
      </button>
      <a href="/admin" class="quick-menu-item" style="text-decoration:none;">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3l7 4v5c0 4.5-3 8.3-7 9-4-.7-7-4.5-7-9V7l7-4z"></path><path d="M9.5 12.5l1.8 1.8 3.5-3.8"></path></svg>
        <span>Dashboard Admin Web</span>
      </a>
    </nav>

    <section id="quickMenuGuidePage" class="quick-menu-guide" aria-labelledby="quickMenuGuideTitle" hidden>
      <button type="button" id="quickMenuGuideBack" class="quick-menu-guide-back">‹ <span>Kembali ke menu</span></button>
      <h1 id="quickMenuGuideTitle">Panduan Penggunaan</h1>
      <p>Seluruh peran tersambung ke database PostgreSQL yang sama:</p>
      <ol>
        <li><strong>Siswa</strong> mengajukan dispensasi dan melampirkan surat pendukung.</li>
        <li><strong>Guru Piket</strong> memutuskan (Setujui / Tolak) dan menerbitkan QR Code resmi.</li>
        <li><strong>Guru Mapel</strong> memindai QR Code siswa saat jam pelajaran berlangsung.</li>
        <li><strong>Wali Kelas</strong> memantau status siswa binaan dan mengunduh rekap laporan.</li>
      </ol>
    </section>
  </div>
</section>

<!-- BOTTOM SHEET DETAIL PEMANTAUAN (WALI KELAS - READ ONLY) -->
<div id="waliRequestDetail" class="sheet-overlay" hidden>
  <div class="sheet-panel" role="dialog" aria-modal="true" aria-labelledby="waliDetailTitle">
    <div class="sheet-drag-handle" aria-hidden="true"></div>
    <div class="sheet-header">
      <h3 id="waliDetailTitle">Detail Dispensasi</h3>
      <button type="button" id="waliDetailClose" class="btn-sheet-close" aria-label="Tutup detail">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
      </button>
    </div>
    <div id="waliDetailBody" class="qr-result-card"></div>
    <div class="wali-detail-actions" id="waliDismissWrap">
      <button type="button" class="btn-submit-dispen" id="waliDismissButton">Tutup</button>
    </div>
  </div>
</div>

<!-- BOTTOM SHEET NOTIFIKASI BERSAMA -->
<div id="notifSheetOverlay" class="sheet-overlay" hidden>
  <div class="sheet-panel" role="dialog" aria-modal="true" aria-labelledby="notifSheetTitle">
    <div class="sheet-drag-handle" aria-hidden="true"></div>
    <div class="sheet-header">
      <h3 id="notifSheetTitle">Notifikasi</h3>
      <button type="button" id="btnCloseNotifSheet" class="btn-sheet-close" aria-label="Tutup notifikasi">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
      </button>
    </div>
    <div id="notifListContainer" class="notif-list"></div>
    <button type="button" id="btnMarkNotifRead" class="btn-submit-dispen">
      <span>Tandai Semua Dibaca</span>
    </button>
  </div>
</div>

<!-- BOTTOM SHEET DETAIL RIWAYAT (GURU PIKET) -->
<div id="piketRiwayatDetailOverlay" class="sheet-overlay" hidden>
  <div class="sheet-panel" role="dialog" aria-modal="true" aria-labelledby="prwDetailTitle">
    <div class="sheet-drag-handle" aria-hidden="true"></div>
    <div class="sheet-header">
      <h3 id="prwDetailTitle">Detail Riwayat Dispensasi</h3>
      <button type="button" id="btnClosePrwDetail" class="btn-sheet-close" aria-label="Tutup">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
      </button>
    </div>
    <div class="qr-result-card">
      <div class="qr-res-row"><span class="qr-res-label">Nama Siswa</span><strong id="prwDetStudentName">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Kelas & Keperluan</span><strong id="prwDetClassReason">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Tanggal & Waktu</span><strong id="prwDetDateTime">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Keputusan Guru Piket</span><strong id="prwDetDecision">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Keterangan / Alasan</span><strong id="prwDetNote">-</strong></div>
    </div>
    <button type="button" id="btnClosePrwDetailBottom" class="btn-submit-dispen"><span>Tutup Detail</span></button>
  </div>
</div>

<!-- BOTTOM SHEET TAMPILAN QR CODE DISPENSASI -->
<div id="sharedQrModalOverlay" class="sheet-overlay" hidden>
  <div class="sheet-panel" role="dialog" aria-modal="true" aria-labelledby="sharedQrTitle">
    <div class="sheet-drag-handle" aria-hidden="true"></div>
    <div class="sheet-header">
      <div class="qr-valid-badge">
        <span class="pill-green-dot"></span>
        <span id="sharedQrTitle">QR Code Dispensasi Aktif</span>
      </div>
      <button type="button" id="btnCloseSharedQr" class="btn-sheet-close" aria-label="Tutup">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
      </button>
    </div>
    <div class="shared-qr-display-box">
      <div class="shared-qr-frame" aria-label="Kode QR Dispensasi">
        <svg width="168" height="168" viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg">
          <rect width="120" height="120" rx="8" fill="#FFFFFF" />
          <rect x="10" y="10" width="30" height="30" rx="3" stroke="#18181B" stroke-width="6" /><rect x="19" y="19" width="12" height="12" rx="1.5" fill="#18181B" />
          <rect x="80" y="10" width="30" height="30" rx="3" stroke="#18181B" stroke-width="6" /><rect x="89" y="19" width="12" height="12" rx="1.5" fill="#18181B" />
          <rect x="10" y="80" width="30" height="30" rx="3" stroke="#18181B" stroke-width="6" /><rect x="19" y="89" width="12" height="12" rx="1.5" fill="#18181B" />
          <rect x="48" y="10" width="8" height="8" fill="#18181B" /><rect x="64" y="10" width="8" height="16" fill="#18181B" /><rect x="48" y="26" width="8" height="14" fill="#18181B" />
          <rect x="10" y="48" width="14" height="8" fill="#18181B" /><rect x="32" y="48" width="8" height="16" fill="#18181B" />
          <rect x="48" y="48" width="24" height="24" rx="4" fill="#E12525" />
          <text x="60" y="64" text-anchor="middle" fill="#FFFFFF" font-size="11" font-weight="800">ED</text>
          <rect x="80" y="48" width="14" height="8" fill="#18181B" /><rect x="102" y="48" width="8" height="16" fill="#18181B" />
          <rect x="10" y="64" width="14" height="8" fill="#18181B" /><rect x="80" y="64" width="14" height="8" fill="#18181B" />
          <rect x="48" y="80" width="8" height="14" fill="#18181B" /><rect x="64" y="80" width="16" height="8" fill="#18181B" />
          <rect x="88" y="80" width="8" height="14" fill="#18181B" /><rect x="102" y="80" width="8" height="30" fill="#18181B" />
          <rect x="48" y="102" width="16" height="8" fill="#18181B" /><rect x="72" y="96" width="8" height="14" fill="#18181B" /><rect x="88" y="102" width="8" height="8" fill="#18181B" />
        </svg>
      </div>
      <span class="shared-qr-code-tag" id="sharedQrTokenCode">-</span>
      <p class="shared-qr-caption">Tunjukkan kode QR ini kepada Guru Mapel di kelas untuk verifikasi dispensasi.</p>
    </div>
    <div class="qr-result-card">
      <div class="qr-res-row"><span class="qr-res-label">Nama Siswa</span><strong id="sharedQrStudentName">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Kelas & Keperluan</span><strong id="sharedQrClassReason">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Tanggal & Masa Berlaku</span><strong id="sharedQrValidity">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Diterbitkan Oleh</span><strong id="sharedQrIssuer">-</strong></div>
    </div>
    <button type="button" id="btnCloseSharedQrBottom" class="btn-submit-dispen"><span>Tutup QR Code</span></button>
  </div>
</div>

<!-- BOTTOM SHEET DETAIL RIWAYAT PENGAJUAN (GURU MAPEL) -->
<div id="guruRiwayatDetailOverlay" class="sheet-overlay" hidden>
  <div class="sheet-panel" role="dialog" aria-modal="true" aria-labelledby="grDetailTitle">
    <div class="sheet-drag-handle" aria-hidden="true"></div>
    <div class="sheet-header">
      <h3 id="grDetailTitle">Detail Riwayat</h3>
      <button type="button" id="btnCloseGrDetail" class="btn-sheet-close" aria-label="Tutup">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
      </button>
    </div>
    <div class="qr-result-card">
      <div class="qr-res-row"><span class="qr-res-label">Nama Siswa</span><strong id="grDetStudentName">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Kelas & Keperluan</span><strong id="grDetClassReason">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Tanggal Pengajuan</span><strong id="grDetDate">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Keputusan & Waktu</span><strong id="grDetDecisionTime">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Catatan Dispensasi</span><strong id="grDetNote">-</strong></div>
    </div>
    <button type="button" id="btnCloseGrDetailBottom" class="btn-submit-dispen"><span>Tutup Detail</span></button>
  </div>
</div>

<!-- BOTTOM SHEET LIHAT DETAIL ACC GURU PIKET (GURU MAPEL) -->
<div id="guruDetailSheetOverlay" class="sheet-overlay" hidden>
  <div class="sheet-panel" role="dialog" aria-modal="true" aria-labelledby="gvDetailTitle">
    <div class="sheet-drag-handle" aria-hidden="true"></div>
    <div class="sheet-header">
      <div class="qr-valid-badge">
        <span class="pill-green-dot"></span>
        <span id="gvDetailTitle">Disetujui Guru Piket</span>
      </div>
      <button type="button" id="btnCloseGvDetail" class="btn-sheet-close" aria-label="Tutup">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
      </button>
    </div>
    <div class="qr-result-card">
      <div class="qr-res-row"><span class="qr-res-label">Nama Siswa</span><strong id="gvDetStudentName">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Kelas & Tanggal</span><strong id="gvDetClassDate">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Keperluan Dispensasi</span><strong id="gvDetReason">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Kode QR</span><strong id="gvDetQrToken">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Jam Berlaku</span><strong id="gvDetTimeSlot">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Disetujui Oleh</span><strong id="gvDetApprovedBy">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Keterangan</span><strong id="gvDetNote">-</strong></div>
    </div>
    <button type="button" id="btnCloseGvDetailBottom" class="btn-submit-dispen"><span>Tutup Detail</span></button>
  </div>
</div>

<!-- BOTTOM SHEET HASIL VALIDASI QR DISPENSASI (GURU MAPEL) -->
<div id="qrResultOverlay" class="sheet-overlay" hidden>
  <div class="sheet-panel" role="dialog" aria-modal="true" aria-labelledby="qrResultTitle">
    <div class="sheet-drag-handle" aria-hidden="true"></div>
    <div class="sheet-header">
      <div class="qr-valid-badge">
        <span class="pill-green-dot"></span>
        <span id="qrResultTitle">QR Code Valid • Terverifikasi Piket</span>
      </div>
      <button type="button" id="btnCloseQrResult" class="btn-sheet-close" aria-label="Tutup">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
      </button>
    </div>
    <div class="qr-result-card">
      <div class="qr-res-row"><span class="qr-res-label">Kode QR</span><strong id="qrResToken">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Nama Siswa</span><strong id="qrResStudentName">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Kelas / NIS</span><strong id="qrResClassNis">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Jam Berlaku</span><strong id="qrResTimeSlot">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Alasan Dispensasi</span><strong id="qrResReason">-</strong></div>
      <div class="qr-res-row"><span class="qr-res-label">Disetujui Piket</span><strong id="qrResPiket">-</strong></div>
    </div>
    <button type="button" id="btnConfirmStudentQr" class="btn-submit-dispen">
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"></polyline></svg>
      <span>Konfirmasi Siswa</span>
    </button>
  </div>
</div>

<!-- BOTTOM SHEET PENGATURAN AKUN -->
<div id="settingsSheetOverlay" class="sheet-overlay" hidden>
  <div class="sheet-panel" role="dialog" aria-modal="true" aria-labelledby="sheetTitle">
    <div class="sheet-drag-handle" aria-hidden="true"></div>
    <div id="settingsMenuPanel">
      <div class="sheet-header">
        <h3 id="sheetTitle">Pengaturan Akun</h3>
        <button type="button" id="btnCloseSheet" class="btn-sheet-close" aria-label="Tutup">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
        </button>
      </div>
      <div class="sheet-options-list">
        <button type="button" id="optChangePhoto" class="sheet-option-btn">
          <div class="sheet-opt-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"></path><circle cx="12" cy="13" r="4"></circle></svg></div>
          <div class="sheet-opt-text"><strong>Ubah Foto Profil</strong><span>Unggah foto profil baru (JPG, PNG, WEBP)</span></div>
          <span class="sheet-opt-arrow">›</span>
        </button>
        <button type="button" id="optChangePassword" class="sheet-option-btn">
          <div class="sheet-opt-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect><path d="M7 11V7a5 5 0 0 1 10 0v4"></path></svg></div>
          <div class="sheet-opt-text"><strong>Ubah Password</strong><span>Perbarui kata sandi akun sekolah Anda</span></div>
          <span class="sheet-opt-arrow">›</span>
        </button>
        <button type="button" id="optResetPhoto" class="sheet-option-btn danger-opt" hidden>
          <div class="sheet-opt-icon"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="3 6 5 6 21 6"></polyline><path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"></path><path d="M10 11v6"></path><path d="M14 11v6"></path></svg></div>
          <div class="sheet-opt-text"><strong>Hapus Foto Profil</strong><span>Kembalikan ke avatar bawaan</span></div>
        </button>
      </div>
    </div>

    <div id="passwordModalPanel" hidden>
      <div class="sheet-header">
        <div class="sheet-header-left">
          <button type="button" id="btnBackToSettingsMenu" class="btn-sheet-back" aria-label="Kembali">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
          </button>
          <h3>Ubah Password</h3>
        </div>
        <button type="button" id="btnCloseSheet2" class="btn-sheet-close" aria-label="Tutup">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
        </button>
      </div>
      <form id="changePasswordForm" novalidate>
        <div class="form-group">
          <label for="oldPasswordInput">Password Saat Ini</label>
          <div class="input-wrapper">
            <input type="password" id="oldPasswordInput" placeholder="Masukkan password saat ini" required />
            <button type="button" class="btn-eye toggle-sheet-eye" data-target="oldPasswordInput" aria-label="Lihat sandi">
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
            </button>
          </div>
        </div>
        <div class="form-group">
          <label for="newPasswordInput">Password Baru</label>
          <div class="input-wrapper">
            <input type="password" id="newPasswordInput" placeholder="Minimal 6 karakter" required />
            <button type="button" class="btn-eye toggle-sheet-eye" data-target="newPasswordInput" aria-label="Lihat sandi">
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
            </button>
          </div>
        </div>
        <div class="form-group">
          <label for="confirmPasswordInput">Konfirmasi Password Baru</label>
          <div class="input-wrapper">
            <input type="password" id="confirmPasswordInput" placeholder="Ulangi password baru" required />
            <button type="button" class="btn-eye toggle-sheet-eye" data-target="confirmPasswordInput" aria-label="Lihat sandi">
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
            </button>
          </div>
        </div>
        <div id="passwordFormAlert" class="alert-box" role="status" aria-live="polite" hidden></div>
        <button type="submit" id="btnSubmitPasswordChange" class="btn-submit-dispen"><span>Simpan Password Baru</span></button>
      </form>
    </div>
  </div>
</div>

<!-- BOTTOM SHEET PENYESUAIAN UKURAN & POSISI FOTO PROFIL -->
<div id="avatarCropOverlay" class="sheet-overlay" hidden>
  <div class="sheet-panel avatar-crop-panel" role="dialog" aria-modal="true" aria-labelledby="avatarCropTitle">
    <div class="sheet-drag-handle" aria-hidden="true"></div>
    <div class="sheet-header">
      <h3 id="avatarCropTitle">Sesuaikan Foto Profil</h3>
      <button type="button" id="btnCloseAvatarCrop" class="btn-sheet-close" aria-label="Tutup penyesuaian foto">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
      </button>
    </div>

    <p class="avatar-crop-hint">Geser foto dan atur pembesaran agar pas di dalam lingkaran profil.</p>

    <div class="avatar-crop-stage-wrap">
      <div id="avatarCropStage" class="avatar-crop-stage" aria-label="Area pratinjau pemotongan foto">
        <canvas id="avatarCropCanvas" class="avatar-crop-canvas"></canvas>
        <div class="avatar-crop-mask" aria-hidden="true"></div>
      </div>
    </div>

    <div class="avatar-crop-controls">
      <button type="button" id="btnAvatarZoomOut" class="avatar-zoom-btn" aria-label="Perkecil foto">−</button>
      <input
        type="range"
        id="avatarZoomRange"
        class="avatar-zoom-slider"
        min="1"
        max="3"
        step="0.02"
        value="1"
        aria-label="Atur pembesaran foto"
      />
      <button type="button" id="btnAvatarZoomIn" class="avatar-zoom-btn" aria-label="Perbesar foto">+</button>
      <button type="button" id="btnAvatarZoomReset" class="avatar-zoom-reset">Reset</button>
    </div>

    <div class="avatar-crop-actions">
      <button type="button" id="btnAvatarRepick" class="btn-secondary">Pilih Ulang</button>
      <button type="button" id="btnAvatarCropCancel" class="btn-secondary">Batal</button>
      <button type="button" id="btnAvatarCropSave" class="btn-submit-dispen"><span>Simpan Foto</span></button>
    </div>
  </div>
</div>

<!-- TOAST & MODAL KONFIRMASI -->
<div id="appToast" class="app-toast" role="status" aria-live="polite" hidden></div>

<div id="logoutConfirmOverlay" class="logout-confirm-overlay" hidden>
  <section class="logout-confirm-card" role="alertdialog" aria-modal="true" aria-labelledby="logoutConfirmTitle" aria-describedby="logoutConfirmMessage">
    <span class="logout-confirm-icon" aria-hidden="true">!</span>
    <h2 id="logoutConfirmTitle">Keluar dari akun?</h2>
    <p id="logoutConfirmMessage">Kamu tetap bisa masuk kembali kapan saja.</p>
    <div class="logout-confirm-actions">
      <button type="button" id="logoutConfirmCancel" class="logout-confirm-cancel">Batal</button>
      <button type="button" id="logoutConfirmAccept" class="logout-confirm-accept">Keluar</button>
    </div>
  </section>
</div>

<!-- BOTTOM SHEET PANDUAN INSTAL PWA (ANDROID / IOS / DESKTOP) -->
<div id="installGuideOverlay" class="sheet-overlay" hidden>
  <div class="sheet-panel" role="dialog" aria-modal="true" aria-labelledby="installGuideTitle">
    <div class="sheet-drag-handle" aria-hidden="true"></div>
    <div class="sheet-header">
      <h3 id="installGuideTitle">Pasang E-DISPEN di HP</h3>
      <button type="button" id="btnCloseInstallGuide" class="btn-sheet-close" aria-label="Tutup panduan instal">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
      </button>
    </div>

    <div class="pwa-guide-body">
      <button type="button" id="btnTriggerNativeInstall" class="btn-submit-dispen" hidden>
        <span>Instal Sekarang (Otomatis Android)</span>
      </button>

      <div class="pwa-guide-card" data-platform="android">
        <h4>Android (Aplikasi APK Native)</h4>
        <a
          href="https://ybmbuaa2op3gytcq.public.blob.vercel-storage.com/E-Dispen-v1.0.0.apk"
          download="E-Dispen-v1.0.0.apk"
          class="pwa-install-btn pwa-apk-modal-btn"
          rel="noopener"
        >
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
            <polyline points="7 10 12 15 17 10"></polyline>
            <line x1="12" y1="15" x2="12" y2="3"></line>
          </svg>
          <span>Unduh E-Dispen-v1.0.0.apk (21,6 MB)</span>
        </a>
        <ol>
          <li>Ketuk tombol <strong>Unduh APK Android</strong> di atas lalu buka file yang selesai diunduh.</li>
          <li>Jika diminta izin keamanan, ketuk <strong>Setelan → Izinkan dari sumber ini</strong>, lalu pilih <strong>Tetap instal</strong> bila muncul Play Protect.</li>
          <li>Atau lewat Chrome Web: ketuk titik tiga (<strong>⋮</strong>) → <strong>Instal aplikasi</strong>.</li>
        </ol>
      </div>

      <div class="pwa-guide-card" data-platform="ios">
        <h4>iPhone / iPad (iOS — Wajib Browser Safari)</h4>
        <ol>
          <li>Buka <strong>https://e-dispen.vercel.app</strong> menggunakan browser <strong>Safari</strong> (bukan Chrome/WhatsApp in-app).</li>
          <li>Ketuk ikon <strong>Bagikan / Share</strong> (kotak dengan panah ke atas) di bilah bawah.</li>
          <li>Gulir ke bawah, pilih <strong>Tambah ke Layar Utama</strong> (<em>Add to Home Screen</em>), lalu ketuk <strong>Tambah</strong>.</li>
        </ol>
      </div>

      <div class="pwa-guide-card" data-platform="desktop">
        <h4>Laptop / PC (Chrome / Edge)</h4>
        <ol>
          <li>Klik ikon <strong>Instal (layar dengan panah)</strong> di sisi kanan kolom alamat URL, atau buka menu <strong>⋮ → Simpan dan bagikan → Instal halaman sebagai aplikasi</strong>.</li>
        </ol>
      </div>
    </div>

    <button type="button" id="btnDismissInstallGuide" class="btn-secondary">Tutup</button>
  </div>
</div>
