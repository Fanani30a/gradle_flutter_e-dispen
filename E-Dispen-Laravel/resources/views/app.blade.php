<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover" />
  <meta name="csrf-token" content="{{ csrf_token() }}" />
  <title>E-DISPEN | Aplikasi Dispensasi Sekolah</title>
  <meta name="description" content="Aplikasi dispensasi sekolah terhubung untuk siswa, wali kelas, guru mapel, guru piket, dan admin berbasis Laravel dan MySQL." />
  <meta name="theme-color" content="#e12525" />
  <meta name="mobile-web-app-capable" content="yes" />
  <meta name="apple-mobile-web-app-capable" content="yes" />
  <meta name="apple-mobile-web-app-title" content="E-DISPEN" />
  <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent" />
  <link rel="manifest" href="/manifest.webmanifest" />
  <link rel="icon" type="image/png" sizes="192x192" href="/icons/e-dispen-192.png" />
  <link rel="apple-touch-icon" href="/icons/e-dispen-192.png" />
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet" />
  <link rel="stylesheet" href="/css/dispen.css?v=11" />
  <style>
    /* Penyeragaman tata letak, perataan, jarak, dan tipografi halaman profil semua role */
    .profile-page {
      padding: 16px 16px 28px;
      gap: 14px;
    }

    .profile-page .breadcrumb-row {
      margin-bottom: 2px;
    }

    .profile-page .profile-header-card {
      padding: 16px;
      gap: 14px;
    }

    .profile-page .profile-avatar-circle {
      width: 58px;
      height: 58px;
    }

    .profile-page .profile-name {
      font-size: 15.5px;
      font-weight: 700;
      line-height: 1.3;
      letter-spacing: -0.01em;
      margin: 0 0 6px;
      overflow-wrap: anywhere;
    }

    .profile-page .profile-active-pill {
      font-size: 11.5px;
      line-height: 1.2;
      padding: 4px 11px;
    }

    .profile-page .profile-pink-card,
    .profile-page .profile-white-card {
      padding: 16px 18px;
    }

    .profile-page .profile-section-header {
      gap: 8px;
      padding-bottom: 11px;
      margin-bottom: 13px;
    }

    .profile-page .profile-section-header svg {
      flex-shrink: 0;
    }

    .profile-page .profile-section-header h3 {
      margin: 0;
      font-size: 13.5px;
      font-weight: 700;
      line-height: 1.35;
    }

    .profile-page .gp-detail-list,
    .profile-page .gp-login-list {
      gap: 12px;
    }

    .profile-page .gp-split-row {
      display: flex;
      align-items: flex-start;
      justify-content: space-between;
      gap: 16px;
      min-width: 0;
    }

    .profile-page .gp-login-item {
      gap: 4px;
      min-width: 0;
    }

    .profile-page .gp-label {
      flex-shrink: 0;
      font-size: 12.5px;
      font-weight: 500;
      line-height: 1.45;
    }

    .profile-page .gp-value {
      flex: 1 1 auto;
      min-width: 0;
      font-size: 13px;
      font-weight: 700;
      line-height: 1.45;
      text-align: right;
      overflow-wrap: anywhere;
      word-break: normal;
    }

    .profile-page .gp-value.mono {
      font-size: 12.5px;
    }

    .profile-page .gp-date-with-icon {
      min-width: 0;
      flex: 1 1 auto;
    }

    .profile-page .gp-date-with-icon .gp-value,
    .profile-page .gp-login-item > .gp-value {
      text-align: left;
    }

    .profile-page .gp-last-access-row {
      display: flex;
      align-items: center;
      justify-content: space-between;
      flex-wrap: wrap;
      gap: 8px 12px;
    }

    .profile-page .profile-role-pill,
    .profile-page .gp-active-badge {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      flex-shrink: 0;
      line-height: 1.2;
    }

    .profile-page .btn-logout-account {
      margin-top: 2px;
      font-size: 13.5px;
      line-height: 1.3;
    }

    @media (max-width: 375px) {
      .profile-page {
        padding: 14px 14px 24px;
        gap: 12px;
      }

      .profile-page .profile-header-card {
        padding: 14px;
        gap: 12px;
      }

      .profile-page .profile-avatar-circle {
        width: 52px;
        height: 52px;
      }

      .profile-page .profile-name {
        font-size: 14.5px;
      }

      .profile-page .profile-pink-card,
      .profile-page .profile-white-card {
        padding: 14px 15px;
      }

      .profile-page .profile-section-header h3 {
        font-size: 13px;
      }

      .profile-page .gp-split-row {
        gap: 12px;
      }

      .profile-page .gp-label {
        font-size: 12px;
      }

      .profile-page .gp-value {
        font-size: 12.5px;
      }

      .profile-page .gp-value.mono {
        font-size: 12px;
      }
    }
  </style>
</head>
<body>
  <div class="mobile-frame">
    <div id="appSplashOverlay" class="app-splash-overlay" role="status" aria-label="Memuat aplikasi E-DISPEN">
      <div class="app-splash-center">
        <div class="app-splash-icon" aria-hidden="true">
          <svg width="64" height="36" viewBox="0 0 185 100" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M52 10H116L106 28H69L61 42H98L88 60H51L42 76H80L70 94H6L46 21C49 14 54 10 62 10Z" fill="#FFFFFF" />
            <path fill-rule="evenodd" clip-rule="evenodd" d="M124 10H150C173 10 183 25 177 52C171 79 152 94 123 94H78L124 10ZM138 29L113 75H127C142 75 152 67 156 52C159 37 153 29 138 29Z" fill="#E5E7EB" />
          </svg>
        </div>
        <h1 class="app-splash-title">E-DISPEN</h1>
        <p class="app-splash-subtitle">Sistem Dispensasi Siswa Digital</p>
      </div>

      <div class="app-splash-footer">
        <div class="app-splash-dots" aria-hidden="true">
          <span></span><span></span><span></span>
        </div>
        <span class="app-splash-label">MOBILE APP</span>
        <span class="app-splash-version">v 3.0</span>
      </div>
    </div>

    <header class="top-bar">
      <div class="top-bar-left">
        <span class="status-dot" aria-hidden="true"></span>
        <span class="app-name">Telkom Schools E-Dispen Mobile</span>
      </div>
      <span class="app-version">v3.0</span>
    </header>

    @include('partials.auth')
    @include('partials.dashboards.siswa')
    @include('partials.dashboards.guru_mapel')
    @include('partials.dashboards.guru_piket')
    @include('partials.dashboards.wali_kelas')
    @include('partials.overlays')
  </div>

  <script>
    window.__EDISPEN_BOOTSTRAP__ = @json($bootstrap);
  </script>
  <script src="/js/dispen.js?v=11"></script>
</body>
</html>
