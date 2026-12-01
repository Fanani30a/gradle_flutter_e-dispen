<!-- VIEW 1: HALAMAN LOGIN (PILIH ROLE, MASUK & DAFTAR) -->
<div id="authView" class="view-container auth-bg" @if($bootstrap['authenticated']) hidden @endif>
  <main class="main-container auth-scroll">
    <section class="brand-header">
      <div class="logo-emblem" aria-hidden="true">
        <svg width="88" height="48" viewBox="0 0 185 100" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path d="M52 10H116L106 28H69L61 42H98L88 60H51L42 76H80L70 94H6L46 21C49 14 54 10 62 10Z" fill="#E12525" />
          <path fill-rule="evenodd" clip-rule="evenodd" d="M124 10H150C173 10 183 25 177 52C171 79 152 94 123 94H78L124 10ZM138 29L113 75H127C142 75 152 67 156 52C159 37 153 29 138 29Z" fill="#9CA3AF" />
        </svg>
      </div>
      <h1 class="brand-title">
        <span class="text-dark">E-</span><span class="text-red">DISPEN</span>
      </h1>
      <h2 class="welcome-title" id="stepTitle">Selamat Datang!</h2>
      <p class="welcome-subtitle" id="stepSubtitle">Silakan pilih jenis akun untuk melanjutkan</p>
    </section>

    <!-- TAHAP 1: PILIH ROLE -->
    <section id="stepRole" class="step-section active">
      <div class="role-grid" role="radiogroup" aria-label="Pilih jenis akun">
        <button type="button" class="role-card active" data-role="siswa" data-label="Siswa" aria-checked="true">
          <div class="role-icon-circle">
            <svg width="26" height="26" viewBox="0 0 24 24" fill="currentColor">
              <path d="M12 3L1 9L5 11.18V17.18L12 21L19 17.18V11.18L21 10.09V17H23V9L12 3ZM18.82 9L12 12.72L5.18 9L12 5.28L18.82 9ZM17 15.99L12 18.72L7 15.99V12.27L12 15L17 12.27V15.99Z" />
            </svg>
          </div>
          <div class="role-card-footer">
            <div class="role-info">
              <span class="role-name">Siswa</span>
              <span class="role-desc">Masuk akun siswa</span>
            </div>
            <span class="role-arrow" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                <polyline points="9 18 15 12 9 6"></polyline>
              </svg>
            </span>
          </div>
        </button>

        <button type="button" class="role-card" data-role="guru_mapel" data-label="Guru Mapel" aria-checked="false">
          <div class="role-icon-circle">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor">
              <path d="M21 5C19.89 4.65 18.67 4.5 17.5 4.5C15.55 4.5 13.45 4.9 12 6C10.55 4.9 8.45 4.5 6.5 4.5C4.55 4.5 2.45 4.9 1 6V20.65C1 20.9 1.25 21.15 1.5 21.15C1.6 21.15 1.65 21.1 1.75 21.1C3.1 20.45 5.05 20 6.5 20C8.45 20 10.55 20.4 12 21.5C13.35 20.65 15.8 20 17.5 20C19.15 20 20.85 20.3 22.25 21.05C22.35 21.1 22.4 21.1 22.5 21.1C22.75 21.1 23 20.85 23 20.6V6C22.4 5.55 21.75 5.25 21 5ZM21 18.5C19.9 18.15 18.7 18 17.5 18C15.8 18 13.35 18.65 12 19.5V8C13.35 7.15 15.8 6.5 17.5 6.5C18.7 6.5 19.9 6.65 21 7V18.5Z" />
              <path d="M17.5 10.5C18.38 10.5 19.23 10.59 20 10.76V9.24C19.21 9.09 18.36 9 17.5 9C15.8 9 14.26 9.29 13 9.83V11.49C14.13 10.85 15.7 10.5 17.5 10.5Z" />
              <path d="M13 12.49V14.15C14.13 13.51 15.7 13.16 17.5 13.16C18.38 13.16 19.23 13.25 20 13.42V11.9C19.21 11.75 18.36 11.66 17.5 11.66C15.8 11.66 14.26 11.96 13 12.49Z" />
              <path d="M17.5 14.33C15.8 14.33 14.26 14.62 13 15.16V16.82C14.13 16.18 15.7 15.83 17.5 15.83C18.38 15.83 19.23 15.92 20 16.09V14.57C19.21 14.41 18.36 14.33 17.5 14.33Z" />
            </svg>
          </div>
          <div class="role-card-footer">
            <div class="role-info">
              <span class="role-name">Guru Mapel</span>
              <span class="role-desc">Masuk guru mapel</span>
            </div>
            <span class="role-arrow" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                <polyline points="9 18 15 12 9 6"></polyline>
              </svg>
            </span>
          </div>
        </button>

        <button type="button" class="role-card" data-role="guru_piket" data-label="Guru Piket" aria-checked="false">
          <div class="role-icon-circle">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor">
              <path d="M19 3H14.82C14.4 1.84 13.3 1 12 1C10.7 1 9.6 1.84 9.18 3H5C3.9 3 3 3.9 3 5V19C3 20.1 3.9 21 5 21H19C20.1 21 21 20.1 21 19V5C21 3.9 20.1 3 19 3ZM12 3C12.55 3 13 3.45 13 4C13 4.55 12.55 5 12 5C11.45 5 11 4.55 11 4C11 3.45 11.45 3 12 3ZM10 17L6 13L7.41 11.59L10 14.17L16.59 7.58L18 9L10 17Z" />
            </svg>
          </div>
          <div class="role-card-footer">
            <div class="role-info">
              <span class="role-name">Guru Piket</span>
              <span class="role-desc">Masuk guru piket</span>
            </div>
            <span class="role-arrow" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                <polyline points="9 18 15 12 9 6"></polyline>
              </svg>
            </span>
          </div>
        </button>

        <button type="button" class="role-card" data-role="wali_kelas" data-label="Wali Kelas" aria-checked="false">
          <div class="role-icon-circle">
            <svg width="26" height="26" viewBox="0 0 24 24" fill="currentColor">
              <path d="M16 11C17.66 11 18.99 9.66 18.99 8C18.99 6.34 17.66 5 16 5C14.34 5 13 6.34 13 8C13 9.66 14.34 11 16 11ZM8 11C9.66 11 10.99 9.66 10.99 8C10.99 6.34 9.66 5 8 5C6.34 5 5 6.34 5 8C5 9.66 6.34 11 8 11ZM8 13C5.67 13 1 14.17 1 16.5V19H15V16.5C15 14.17 10.33 13 8 13ZM16 13C15.71 13 15.38 13.02 15.03 13.05C16.19 13.89 17 15.02 17 16.5V19H23V16.5C23 14.17 18.33 13 16 13Z" />
            </svg>
          </div>
          <div class="role-card-footer">
            <div class="role-info">
              <span class="role-name">Wali Kelas</span>
              <span class="role-desc">Masuk wali kelas</span>
            </div>
            <span class="role-arrow" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                <polyline points="9 18 15 12 9 6"></polyline>
              </svg>
            </span>
          </div>
        </button>
      </div>

      <button type="button" id="btnNextStep" class="btn-primary">
        <span>Berikutnya</span>
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
          <polyline points="9 18 15 12 9 6"></polyline>
        </svg>
      </button>

      <div class="helper-note">
        <svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
          <path d="M12 2C6.48 2 2 6.48 2 12C2 17.52 6.48 22 12 22C17.52 22 22 17.52 22 12C22 6.48 17.52 2 12 2ZM13 17H11V11H13V17ZM13 9H11V7H13V9Z" />
        </svg>
        <span>Pilih salah satu role untuk melanjutkan proses login.</span>
      </div>

      <div id="pwaInstallBox" class="pwa-install-box">
        <a
          href="https://ybmbuaa2op3gytcq.public.blob.vercel-storage.com/E-Dispen-v1.0.0.apk"
          download="E-Dispen-v1.0.0.apk"
          id="btnDownloadApk"
          class="pwa-install-btn"
          rel="noopener"
        >
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
            <polyline points="7 10 12 15 17 10"></polyline>
            <line x1="12" y1="15" x2="12" y2="3"></line>
          </svg>
          <span>Unduh APK Android (v1.0.0)</span>
        </a>
        <button type="button" id="btnInstallApp" class="pwa-install-btn">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
            <polyline points="7 10 12 15 17 10"></polyline>
            <line x1="12" y1="15" x2="12" y2="3"></line>
          </svg>
          <span id="btnInstallAppLabel">Pasang Aplikasi di HP (Android / iOS)</span>
        </button>
      </div>
    </section>

    <!-- TAHAP 2: FORM INPUT EMAIL SEKOLAH & SANDI -->
    <section id="stepLogin" class="step-section" hidden>
      <div class="login-card">
        <div class="selected-role-bar">
          <div class="selected-role-badge">
            <span class="badge-dot"></span>
            <span>Role: <strong id="selectedRoleLabel">Siswa</strong></span>
          </div>
          <button type="button" id="btnChangeRole" class="btn-change-role">Ubah</button>
        </div>

        <form id="loginForm" novalidate>
          <div class="form-group">
            <label for="emailInput" id="loginIdentityLabel">NIS / Email Sekolah</label>
            <div class="input-wrapper">
              <input type="text" id="emailInput" name="identifier" inputmode="text" placeholder="Masukkan NIS (cth: 541251004) atau Email" autocomplete="username" required />
            </div>
          </div>

          <div class="form-group">
            <label for="passwordInput">Kata Sandi</label>
            <div class="input-wrapper">
              <input type="password" id="passwordInput" name="password" placeholder="Masukkan kata sandi" autocomplete="current-password" required />
              <button type="button" id="togglePassword" class="btn-eye" aria-label="Tampilkan kata sandi">
                <svg id="eyeIcon" width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                  <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                  <circle cx="12" cy="12" r="3"></circle>
                </svg>
              </button>
            </div>
          </div>

          <div class="form-options">
            <label class="remember-me">
              <input type="checkbox" id="rememberMe" />
              <span>Ingat sesi saya</span>
            </label>
            <a href="#" class="forgot-link" id="forgotLink">Lupa sandi?</a>
          </div>
          <p class="signup-prompt">Belum punya akun? <button type="button" class="signup-link" id="btnOpenSignup">Buat akun</button></p>

          <div id="alertBox" class="alert-box" role="status" aria-live="polite" hidden></div>

          <button type="submit" id="btnSubmitLogin" class="btn-primary">
            <span>Masuk Sekarang</span>
          </button>

          <div class="demo-login-helper">
            <div class="demo-login-copy">
              <strong>Akun Demo Seeder</strong>
              <span id="demoCredentialHint">siswa@sekolah.sch.id / password123</span>
            </div>
            <button type="button" id="btnFillDemo" class="btn-demo-fill">Isi Demo</button>
          </div>
        </form>
      </div>

      <button type="button" id="btnBackStep" class="btn-secondary">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
          <polyline points="15 18 9 12 15 6"></polyline>
        </svg>
        <span>Kembali ke Pilihan Role</span>
      </button>
    </section>

    <!-- TAHAP 3: FORM BUAT AKUN -->
    <section id="stepSignup" class="step-section signup-section" hidden>
      <form id="signupForm" class="signup-card" novalidate>
        <div class="signup-field">
          <label for="signupEmail">Email Sekolah</label>
          <div class="signup-input-wrap">
            <span class="signup-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <rect x="2" y="4" width="20" height="16" rx="2"></rect>
                <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"></path>
              </svg>
            </span>
            <input type="email" id="signupEmail" name="signupEmail" inputmode="email" placeholder="nama@sekolah.sch.id" autocomplete="email" required />
          </div>
        </div>

        <div class="signup-field">
          <label for="signupIdentity">NIS / NIP</label>
          <div class="signup-input-wrap">
            <span class="signup-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <rect x="3" y="4" width="18" height="16" rx="2"></rect>
                <circle cx="9" cy="10" r="2"></circle>
                <path d="M15 8h2"></path>
                <path d="M15 12h2"></path>
                <path d="M7 16h10"></path>
              </svg>
            </span>
            <input type="text" id="signupIdentity" name="signupIdentity" inputmode="numeric" placeholder="Masukkan NIS atau NIP" autocomplete="off" required />
          </div>
        </div>

        <div class="signup-field">
          <label for="signupName">Nama Lengkap</label>
          <div class="signup-input-wrap">
            <span class="signup-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                <circle cx="12" cy="7" r="4"></circle>
              </svg>
            </span>
            <input type="text" id="signupName" name="signupName" placeholder="Masukkan nama lengkap" autocomplete="name" required />
          </div>
        </div>

        <div class="signup-field" id="signupClassGroup">
          <label for="signupClassSelect">Kelas</label>
          <div class="select-wrapper signup-select-wrap">
            <div class="select-display" id="signupClassBox" aria-hidden="true">
              <span class="select-display-text" id="signupClassDisplay">XI PPLG 4</span>
              <span class="select-chevron">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                  <polyline points="6 9 12 15 18 9"></polyline>
                </svg>
              </span>
            </div>
            <select id="signupClassSelect" name="school_class_id"></select>
          </div>
        </div>

        <div class="signup-field" id="signupSubjectGroup" hidden>
          <label for="signupSubject">Mata Pelajaran</label>
          <div class="signup-input-wrap">
            <span class="signup-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path>
                <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>
              </svg>
            </span>
            <input type="text" id="signupSubject" name="subject_name" placeholder="Contoh: Pemrograman Web" />
          </div>
        </div>

        <div class="signup-field">
          <label for="signupPassword">Buat Kata Sandi</label>
          <div class="signup-input-wrap">
            <span class="signup-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
                <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
              </svg>
            </span>
            <input type="password" id="signupPassword" name="signupPassword" placeholder="Minimal 8 karakter" autocomplete="new-password" minlength="8" required />
            <button type="button" class="signup-eye" id="toggleSignupPassword" aria-label="Tampilkan kata sandi">
              <svg id="signupEyeIcon" width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                <circle cx="12" cy="12" r="3"></circle>
              </svg>
            </button>
          </div>
        </div>

        <div id="signupAlert" class="alert-box" role="status" aria-live="polite" hidden></div>
        <button type="submit" id="btnSubmitSignup" class="btn-primary signup-submit">Daftar Sekarang</button>
      </form>
      <button type="button" id="btnBackToLogin" class="btn-secondary signup-back">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
          <polyline points="15 18 9 12 15 6"></polyline>
        </svg>
        <span>Kembali ke Login</span>
      </button>
    </section>

    <!-- TAHAP 4: KONFIRMASI DAFTAR SELESAI -->
    <section id="stepSignupSuccess" class="step-section signup-success-section" aria-labelledby="signupSuccessTitle" hidden>
      <div class="signup-success-card">
        <div class="signup-success-icon" aria-hidden="true">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="m5 12 4 4L19 6"></path></svg>
        </div>
        <h2 id="signupSuccessTitle">Buat Akun Selesai</h2>
        <p>Akun Anda berhasil disimpan ke database. Silakan login untuk mulai menggunakan aplikasi.</p>
        <button type="button" id="btnSignupSuccessLogin" class="btn-primary signup-success-login">
          <span>Login Sekarang</span>
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m9 18 6-6-6-6"></path></svg>
        </button>
      </div>
    </section>
  </main>
</div>
