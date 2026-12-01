<!-- VIEW 2: AREA DASHBOARD SISWA -->
<div id="dashboardSiswaView" class="view-container dash-bg" @if(($bootstrap['user']['role'] ?? null) !== 'siswa') hidden @endif>
  <nav class="dash-navbar" aria-label="Header Dashboard Siswa">
    <div class="dash-nav-left">
      <button type="button" class="btn-hamburger" id="btnSidebarToggle" aria-label="Menu">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round">
          <line x1="4" y1="7" x2="20" y2="7"></line>
          <line x1="4" y1="12" x2="20" y2="12"></line>
          <line x1="4" y1="17" x2="20" y2="17"></line>
        </svg>
      </button>

      <div class="dash-brand">
        <span class="dash-brand-icon" aria-hidden="true">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <rect x="5" y="4" width="14" height="17" rx="2"></rect>
            <path d="M9 4V2h6v2"></path>
            <polyline points="9 12 11 14 15 10"></polyline>
          </svg>
        </span>
        <span class="dash-brand-text"><span class="text-dark">E-</span><span class="text-red">DISPEN</span></span>
      </div>
    </div>

    <div class="dash-nav-right">
      <button type="button" class="btn-notif" id="btnSiswaNotif" aria-label="Notifikasi">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"></path>
          <path d="M13.73 21a2 2 0 0 1-3.46 0"></path>
        </svg>
        <span class="notif-badge" id="siswaNotifBadge">0</span>
      </button>

      <button type="button" class="btn-lang" id="btnSiswaLang">
        <span>ID</span>
        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
          <polyline points="6 9 12 15 18 9"></polyline>
        </svg>
      </button>

      <button type="button" class="btn-avatar" id="navAvatarBtn" data-go-page="profil" title="Profil Siswa" aria-label="Profil Siswa">
        <svg id="navAvatarDefaultIcon" width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
          <path d="M12 12c2.7 0 4.8-2.1 4.8-4.8S14.7 2.4 12 2.4 7.2 4.5 7.2 7.2 9.3 12 12 12zm0 2.4c-3.2 0-9.6 1.6-9.6 4.8v2.4h19.2v-2.4c0-3.2-6.4-4.8-9.6-4.8z" />
        </svg>
        <img id="navAvatarImg" src="" alt="Foto Profil" class="avatar-img-fit" hidden />
      </button>
    </div>
  </nav>

  <div class="dash-scroll-viewport">
    <!-- SUB-HALAMAN 2A: BERANDA SISWA -->
    <main id="pageBeranda" class="dash-content">
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <span class="crumb-muted">Dashboard</span>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Beranda</span>
        </div>
        <span class="role-pill-badge">Siswa Telkom</span>
      </div>

      <section class="wali-welcome-card">
        <p>Selamat Datang,</p>
        <h1 id="siswaHeroName">-</h1>
        <span class="wali-welcome-role">Siswa • Pemohon Dispensasi</span>
        <div class="wali-class-row">
          <div>
            <span>Kelas: <span id="siswaHomeClassLabel">-</span></span>
            <small>SMK Telkom Purwokerto</small>
          </div>
          <button type="button" data-go-page="pengajuan">Ajukan Dispensasi <b aria-hidden="true">›</b></button>
        </div>
      </section>

      <button type="button" class="action-card" data-go-page="pengajuan">
        <div class="action-card-left">
          <div class="action-icon-box">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="currentColor">
              <path d="M14 2H6c-1.1 0-2 .9-2 2v16c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V8l-6-6zm2 14H8v-2h8v2zm0-4H8v-2h8v2zm-3-5V3.5L18.5 9H13z" />
            </svg>
          </div>
          <div class="action-card-text">
            <h3>Pengajuan Baru</h3>
            <p>Buat pengajuan dispensasi</p>
          </div>
        </div>
        <span class="action-chevron" aria-hidden="true">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
            <polyline points="9 18 15 12 9 6"></polyline>
          </svg>
        </span>
      </button>

      <button type="button" class="action-card" data-go-page="riwayat">
        <div class="action-card-left">
          <div class="action-icon-box">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
              <path d="M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"></path>
              <path d="M3 3v5h5"></path>
              <path d="M12 7v5l3 2"></path>
            </svg>
          </div>
          <div class="action-card-text">
            <h3>Riwayat Pengajuan</h3>
            <p>Lihat riwayat & QR aktif Anda</p>
          </div>
        </div>
        <span class="action-chevron" aria-hidden="true">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
            <polyline points="9 18 15 12 9 6"></polyline>
          </svg>
        </span>
      </button>

      <section class="summary-card">
        <div class="summary-header">
          <div class="summary-title">
            <span class="summary-dot"></span>
            <h3>Ringkasan Dispensasi</h3>
          </div>
          <button type="button" class="summary-link-btn" data-go-page="riwayat">Lihat Semua</button>
        </div>

        <div class="summary-grid">
          <div class="stat-box stat-waiting">
            <span class="stat-number" id="countMenunggu">0</span>
            <span class="stat-label">Menunggu</span>
          </div>
          <div class="stat-box stat-approved">
            <span class="stat-number" id="countDisetujui">0</span>
            <span class="stat-label">Disetujui</span>
          </div>
          <div class="stat-box stat-rejected">
            <span class="stat-number" id="countDitolak">0</span>
            <span class="stat-label">Ditolak</span>
          </div>
        </div>
      </section>
    </main>

    <!-- SUB-HALAMAN 2B: PENGAJUAN DISPENSASI (SISWA) -->
    <main id="pagePengajuan" class="dash-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-go-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Pengajuan</span>
        </div>
        <span class="role-pill-badge">Siswa Telkom</span>
      </div>

      <section class="page-header-card">
        <div class="page-header-icon" aria-hidden="true">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor">
            <path d="M14 2H6c-1.1 0-2 .9-2 2v16c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V8l-6-6zm2 14H8v-2h8v2zm0-4H8v-2h8v2zm-3-5V3.5L18.5 9H13z" />
          </svg>
        </div>
        <div class="page-header-info">
          <h2>Pengajuan Dispensasi</h2>
          <p>Isi form berikut. Pengajuan akan diperiksa dan diputuskan oleh Guru Piket.</p>
        </div>
      </section>

      <section class="info-banner-pink">
        <div class="info-banner-icon" aria-hidden="true">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor">
            <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z" />
          </svg>
        </div>
        <div class="info-banner-text">
          <h4>Informasi Penting</h4>
          <p>QR Code dispensasi diterbitkan otomatis setelah pengajuan disetujui Guru Piket.</p>
        </div>
      </section>

      <section class="form-card-box">
        <form id="dispenForm" novalidate>
          <div class="dispen-field">
            <label for="jenisDispen">Jenis Dispensasi <span class="req-star">*</span></label>
            <div class="select-wrapper">
              <div class="select-display is-placeholder" id="jenisDispenBox" aria-hidden="true">
                <span class="select-display-text" id="jenisDispenDisplay">Pilih jenis dispensasi</span>
                <span class="select-chevron">
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                    <polyline points="6 9 12 15 18 9"></polyline>
                  </svg>
                </span>
              </div>
              <select id="jenisDispen" name="category" required>
                <option value="" disabled selected>Pilih jenis dispensasi</option>
                <option value="lomba">Lomba / Delegasi Sekolah</option>
                <option value="organisasi">Kegiatan OSIS / Ekstrakurikuler</option>
                <option value="sakit">Izin Sakit / Kontrol Medis</option>
                <option value="keluarga">Keperluan Keluarga Mendesak</option>
                <option value="lainnya">Keperluan Lainnya</option>
              </select>
            </div>
          </div>

          <div class="dispen-field">
            <label for="tanggalDispen">Tanggal <span class="req-star">*</span></label>
            <input type="date" id="tanggalDispen" name="dispensation_date" class="dispen-input" required />
          </div>

          <div class="dispen-field">
            <label for="waktuDispen">Jam / Rentang Waktu <span class="label-optional">(Opsional)</span></label>
            <input type="text" id="waktuDispen" name="time_range" class="dispen-input" placeholder="Contoh: 09.00 – 11.30 WIB" maxlength="80" />
          </div>

          <div class="dispen-field">
            <label for="alasanDispen">Alasan <span class="req-star">*</span></label>
            <textarea
              id="alasanDispen"
              name="reason"
              class="dispen-textarea"
              maxlength="500"
              placeholder="Tuliskan alasan pengajuan dispensasi..."
              required
            ></textarea>
            <div class="char-counter"><span id="charCount">0</span>/500</div>
          </div>

          <div class="dispen-field">
            <label for="lampiranInput">Lampiran <span class="label-optional">(Opsional)</span></label>
            <div id="dropZone" class="upload-dropzone" tabindex="0" role="button" aria-label="Unggah lampiran file">
              <input type="file" id="lampiranInput" name="lampiran" accept=".pdf,.jpg,.jpeg,.png" hidden />

              <div id="uploadPlaceholder" class="upload-placeholder">
                <div class="upload-icon-circle">
                  <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
                    <polyline points="17 8 12 3 7 8"></polyline>
                    <line x1="12" y1="3" x2="12" y2="15"></line>
                  </svg>
                </div>
                <p class="upload-main-text">Ketuk untuk mengunggah file</p>
                <p class="upload-sub-text">atau seret file ke area ini</p>
                <p class="upload-format-text">Format: PDF, JPG, PNG (Maks 5MB)</p>
              </div>

              <div id="uploadPreview" class="upload-preview" hidden>
                <div class="file-info-badge">
                  <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#E12525" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path>
                    <polyline points="14 2 14 8 20 8"></polyline>
                  </svg>
                  <div class="file-meta">
                    <span id="fileNameText" class="file-name">-</span>
                    <span id="fileSizeText" class="file-size">-</span>
                  </div>
                </div>
                <button type="button" id="btnRemoveFile" class="btn-remove-file" aria-label="Hapus file">Hapus</button>
              </div>
            </div>
          </div>

          <div id="dispenAlert" class="alert-box" role="status" aria-live="polite" hidden></div>

          <button type="submit" id="btnSubmitDispen" class="btn-submit-dispen">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
              <line x1="22" y1="2" x2="11" y2="13"></line>
              <polygon points="22 2 15 22 11 13 2 9 22 2"></polygon>
            </svg>
            <span>Kirim Pengajuan</span>
          </button>
        </form>
      </section>
    </main>

    <!-- SUB-HALAMAN 2C: STATUS PENGAJUAN (SISWA) -->
    <main id="pageStatus" class="dash-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-go-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Status</span>
        </div>
        <span class="role-pill-badge">Siswa Telkom</span>
      </div>

      <section class="status-header-card">
        <div class="status-header-circle" aria-hidden="true">
          <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="9"></circle>
            <polyline points="12 7 12 12 15.5 14"></polyline>
          </svg>
        </div>
        <div class="status-header-text">
          <h2>STATUS PENGAJUAN</h2>
          <p><span id="activeProcessCount">0</span> pengajuan berjalan</p>
        </div>
      </section>

      <div id="statusListContainer" class="status-list"></div>
    </main>

    <!-- SUB-HALAMAN 2D: RIWAYAT PENGAJUAN (SISWA) -->
    <main id="pageRiwayat" class="dash-content" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-go-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Riwayat</span>
        </div>
        <span class="role-pill-badge">Siswa Telkom</span>
      </div>

      <section class="status-header-card">
        <div class="status-header-circle" aria-hidden="true">
          <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round">
            <path d="M3 12a9 9 0 1 0 3-6.7L3 8"></path>
            <path d="M3 3v5h5"></path>
            <path d="M12 7v5l3 2"></path>
          </svg>
        </div>
        <div class="status-header-text">
          <h2>RIWAYAT PENGAJUAN</h2>
          <p>Pengajuan yang sudah diputuskan Guru Piket (reset otomatis setiap 1 minggu)</p>
        </div>
      </section>

      <section class="riwayat-stat-grid">
        <div class="riwayat-stat-box approved">
          <span class="r-stat-num" id="riwayatApprovedCount">0</span>
          <span class="r-stat-label">Disetujui</span>
        </div>
        <div class="riwayat-stat-box rejected">
          <span class="r-stat-num" id="riwayatRejectedCount">0</span>
          <span class="r-stat-label">Ditolak</span>
        </div>
      </section>

      <div class="filter-pills-row" id="riwayatFilterBar" role="tablist" aria-label="Filter riwayat pengajuan">
        <button type="button" class="filter-pill active" data-filter="all" role="tab" aria-selected="true">Semua</button>
        <button type="button" class="filter-pill" data-filter="approved" role="tab" aria-selected="false">Disetujui</button>
        <button type="button" class="filter-pill" data-filter="rejected" role="tab" aria-selected="false">Ditolak</button>
      </div>

      <div id="riwayatListContainer" class="riwayat-list"></div>
    </main>

    <!-- SUB-HALAMAN 2E: PROFIL SISWA -->
    <main id="pageProfil" class="dash-content profile-page" hidden>
      <div class="breadcrumb-row">
        <div class="breadcrumb">
          <button type="button" class="crumb-btn" data-go-page="beranda">Dashboard</button>
          <span class="crumb-sep">›</span>
          <span class="crumb-active">Profil</span>
        </div>
        <span class="role-pill-badge">Siswa Telkom</span>
      </div>

      <section class="profile-header-card">
        <div class="profile-avatar-wrap">
          <div class="profile-avatar-circle" id="profileAvatarCircle">
            <svg id="profileAvatarDefaultIcon" width="32" height="32" viewBox="0 0 24 24" fill="currentColor">
              <path d="M12 12c2.7 0 4.8-2.1 4.8-4.8S14.7 2.4 12 2.4 7.2 4.5 7.2 7.2 9.3 12 12 12zm0 2.4c-3.2 0-9.6 1.6-9.6 4.8v2.4h19.2v-2.4c0-3.2-6.4-4.8-9.6-4.8z" />
            </svg>
            <img id="profileAvatarImg" src="" alt="Foto Profil Siswa" class="avatar-img-fit" hidden />
          </div>
          <span class="avatar-online-dot" title="Online"></span>
        </div>

        <div class="profile-identity">
          <h2 id="profileFullName" class="profile-name">-</h2>
          <span class="profile-active-pill">
            <span class="pill-green-dot"></span>
            <span>Akun Aktif</span>
          </span>
        </div>

        <button type="button" id="btnProfileSettings" class="btn-guru-gear" aria-label="Pengaturan Akun" title="Pengaturan Akun">
          <svg width="19" height="19" viewBox="0 0 24 24" fill="currentColor">
            <path d="M19.14 12.94c.04-.3.06-.61.06-.94 0-.32-.02-.64-.07-.94l2.03-1.58a.49.49 0 0 0 .12-.61l-1.92-3.32a.488.488 0 0 0-.59-.22l-2.39.96c-.5-.38-1.03-.7-1.62-.94l-.36-2.54a.484.484 0 0 0-.48-.41h-3.84c-.24 0-.43.17-.47.41l-.36 2.54c-.59.24-1.13.57-1.62.94l-2.39-.96c-.22-.08-.47 0-.59.22L2.74 8.87c-.12.21-.08.47.12.61l2.03 1.58c-.05.3-.09.63-.09.94s.02.64.07.94l-2.03 1.58a.49.49 0 0 0-.12.61l1.92 3.32c.12.22.37.29.59.22l2.39-.96c.5.38 1.03.7 1.62.94l.36 2.54c.05.24.24.41.48.41h3.84c.24 0 .44-.17.47-.41l.36-2.54c.59-.24 1.13-.56 1.62-.94l2.39.96c.22.08.47 0 .59-.22l1.92-3.32c.12-.22.07-.47-.12-.61l-2.01-1.58zM12 15.6c-1.98 0-3.6-1.62-3.6-3.6s1.62-3.6 3.6-3.6 3.6 1.62 3.6 3.6-1.62 3.6-3.6 3.6z" />
          </svg>
        </button>
      </section>

      <input type="file" id="profilePhotoInput" accept="image/png, image/jpeg, image/webp" hidden />

      <section class="profile-pink-card">
        <div class="profile-section-header pink-border">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
            <circle cx="12" cy="7" r="4"></circle>
          </svg>
          <h3>Detail Pengguna</h3>
        </div>

        <div class="gp-detail-list">
          <div class="gp-split-row"><span class="gp-label">NIS</span><span class="gp-value" id="profileNisValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Kelas</span><span class="gp-value" id="profileClassValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Jurusan</span><span class="gp-value" id="profileMajorValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Email</span><span class="gp-value" id="profileEmailValue">-</span></div>
        </div>
      </section>

      <section class="profile-white-card">
        <div class="profile-section-header">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <rect x="3" y="4" width="18" height="16" rx="2"></rect><circle cx="9" cy="10" r="2"></circle><path d="M15 8h2M15 12h2M7 16h10"></path>
          </svg>
          <h3>Akun</h3>
        </div>
        <div class="gp-detail-list">
          <div class="gp-split-row"><span class="gp-label">Username</span><span class="gp-value mono" id="profileUsernameValue">-</span></div>
          <div class="gp-split-row"><span class="gp-label">Role</span><span class="profile-role-pill">Siswa</span></div>
        </div>
      </section>

      <section class="profile-white-card">
        <div class="profile-section-header">
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="9"></circle><polyline points="12 7 12 12 15.5 14"></polyline>
          </svg>
          <h3>Aktivitas Login</h3>
        </div>
        <div class="gp-login-list">
          <div class="gp-login-item">
            <span class="gp-label">Akses Pertama</span>
            <div class="gp-date-with-icon"><span class="gp-value" id="profileFirstLoginValue">-</span></div>
          </div>
          <div class="gp-login-item">
            <span class="gp-label">Akses Terakhir</span>
            <div class="gp-last-access-row">
              <div class="gp-date-with-icon"><span class="gp-value" id="profileLastLoginValue">-</span></div>
              <span class="gp-active-badge">Aktif</span>
            </div>
          </div>
        </div>
      </section>

      <button type="button" id="btnLogoutProfile" class="btn-logout-account">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"></path>
          <polyline points="16 17 21 12 16 7"></polyline>
          <line x1="21" y1="12" x2="9" y2="12"></line>
        </svg>
        <span>Keluar dari Akun</span>
      </button>
    </main>
  </div>

  <div class="bottom-nav-dock">
    <nav class="bottom-nav guru-bottom-nav" aria-label="Navigasi Utama Siswa">
      <button type="button" class="bottom-nav-item guru-nav-item active" data-tab="beranda">
        <span class="nav-icon-wrap">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <rect x="3" y="3" width="7" height="7" rx="1.5"></rect><rect x="14" y="3" width="7" height="7" rx="1.5"></rect>
            <rect x="14" y="14" width="7" height="7" rx="1.5"></rect><rect x="3" y="14" width="7" height="7" rx="1.5"></rect>
          </svg>
        </span>
        <span class="nav-label">Beranda</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item" data-tab="pengajuan">
        <span class="nav-icon-wrap">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path>
            <polyline points="14 2 14 8 20 8"></polyline><line x1="12" y1="18" x2="12" y2="12"></line><line x1="9" y1="15" x2="15" y2="15"></line>
          </svg>
        </span>
        <span class="nav-label">Pengajuan</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item" data-tab="status">
        <span class="nav-icon-wrap">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="9"></circle><polyline points="12 7 12 12 15.5 14"></polyline>
          </svg>
        </span>
        <span class="nav-label">Status</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item" data-tab="riwayat">
        <span class="nav-icon-wrap">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M3 12a9 9 0 1 0 3-6.7L3 8"></path><path d="M3 3v5h5"></path><path d="M12 7v5l3 2"></path>
          </svg>
        </span>
        <span class="nav-label">Riwayat</span>
      </button>
      <button type="button" class="bottom-nav-item guru-nav-item" data-tab="profil">
        <span class="nav-icon-wrap">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle>
          </svg>
        </span>
        <span class="nav-label">Profil</span>
      </button>
    </nav>
  </div>
</div>
