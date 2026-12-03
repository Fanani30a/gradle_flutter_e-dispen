<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <meta name="csrf-token" content="{{ csrf_token() }}" />
  <title>Admin Dashboard | E-DISPEN Sekolah</title>
  <link rel="icon" type="image/png" sizes="192x192" href="/icons/e-dispen-192.png" />
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet" />
  <style>
    :root {
      --red: #e12525;
      --red-dark: #b91c1c;
      --red-soft: #fff5f5;
      --red-border: #fecaca;
      --bg: #f6f7fb;
      --surface: #ffffff;
      --text: #111827;
      --muted: #64748b;
      --border: #e5e7eb;
      --green: #16a34a;
      --green-soft: #dcfce7;
      --amber: #d97706;
      --amber-soft: #fef3c7;
      --blue: #2563eb;
      --blue-soft: #dbeafe;
      --shadow: 0 10px 28px rgba(15, 23, 42, 0.06);
    }

    * { box-sizing: border-box; }

    body {
      margin: 0;
      font-family: 'Poppins', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
      background: var(--bg);
      color: var(--text);
      -webkit-font-smoothing: antialiased;
    }

    .telkom-strip {
      background: linear-gradient(90deg, #dc2626, #b91c1c);
      color: #fff;
      font-size: 12px;
      font-weight: 600;
      padding: 8px 24px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
    }

    .telkom-strip .live-pill {
      display: inline-flex;
      align-items: center;
      gap: 7px;
    }

    .telkom-strip .dot {
      width: 8px;
      height: 8px;
      border-radius: 50%;
      background: #4ade80;
      box-shadow: 0 0 0 3px rgba(74, 222, 128, 0.25);
    }

    /* Login State */
    .admin-auth-wrap {
      min-height: calc(100vh - 34px);
      display: grid;
      place-items: center;
      padding: 28px 16px;
      background: radial-gradient(circle at top right, #fee2e2 0%, #f6f7fb 46%, #f8fafc 100%);
    }

    .admin-auth-card {
      width: 100%;
      max-width: 430px;
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 24px;
      padding: 32px 28px;
      box-shadow: 0 20px 50px rgba(15, 23, 42, 0.09);
    }

    .brand-center {
      text-align: center;
      margin-bottom: 24px;
    }

    .brand-logo-row {
      display: inline-flex;
      align-items: center;
      gap: 10px;
      margin-bottom: 10px;
    }

    .brand-badge {
      display: inline-block;
      padding: 4px 12px;
      border-radius: 999px;
      background: #fee2e2;
      color: var(--red-dark);
      font-size: 11px;
      font-weight: 700;
      letter-spacing: 0.04em;
      text-transform: uppercase;
    }

    .brand-center h1 {
      margin: 12px 0 6px;
      font-size: 22px;
      font-weight: 800;
    }

    .brand-center p {
      margin: 0;
      font-size: 13px;
      color: var(--muted);
      line-height: 1.5;
    }

    .form-group {
      margin-bottom: 16px;
    }

    .form-group label {
      display: block;
      font-size: 12.5px;
      font-weight: 600;
      margin-bottom: 6px;
      color: var(--text);
    }

    .form-input {
      width: 100%;
      height: 44px;
      padding: 0 14px;
      border-radius: 12px;
      border: 1px solid #cbd5e1;
      font-family: inherit;
      font-size: 13.5px;
      color: var(--text);
      background: #f8fafc;
      outline: none;
      transition: border-color .15s, background .15s;
    }

    .form-input:focus {
      border-color: var(--red);
      background: #fff;
    }

    .btn {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 8px;
      border: none;
      border-radius: 999px;
      padding: 10px 18px;
      font-family: inherit;
      font-size: 13px;
      font-weight: 600;
      cursor: pointer;
      transition: transform .1s, background .15s, opacity .15s;
      text-decoration: none;
    }

    .btn:active { transform: scale(0.98); }
    .btn:disabled { opacity: 0.6; cursor: not-allowed; }
    .btn-primary { background: var(--red); color: #fff; }
    .btn-primary:hover { background: var(--red-dark); }
    .btn-outline { background: #fff; color: var(--text); border: 1px solid var(--border); }
    .btn-outline:hover { background: #f8fafc; }
    .btn-outline-red { background: #fff; color: var(--red); border: 1.4px solid var(--red); }
    .btn-outline-red:hover { background: var(--red-soft); }
    .btn-green { background: var(--green); color: #fff; }
    .btn-green:hover { background: #15803d; }
    .btn-sm { padding: 7px 13px; font-size: 12px; }
    .btn-full { width: 100%; height: 46px; font-size: 14px; }

    .demo-box {
      margin-top: 18px;
      padding: 12px 14px;
      border-radius: 14px;
      border: 1px solid var(--border);
      background: #f8fafc;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      font-size: 12px;
    }

    .auth-error {
      display: none;
      margin-bottom: 14px;
      padding: 10px 13px;
      border-radius: 12px;
      background: #fef2f2;
      border: 1px solid #fecaca;
      color: #b91c1c;
      font-size: 12.5px;
      font-weight: 500;
    }

    /* Main Admin Dashboard */
    .topbar {
      position: sticky;
      top: 0;
      z-index: 40;
      background: rgba(255, 255, 255, 0.94);
      backdrop-filter: blur(8px);
      border-bottom: 1px solid var(--border);
      padding: 12px 28px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 16px;
      flex-wrap: wrap;
    }

    .topbar-left {
      display: flex;
      align-items: center;
      gap: 12px;
    }

    .topbar-logo-badge {
      width: 40px;
      height: 40px;
      border-radius: 12px;
      background: var(--red);
      color: #fff;
      display: grid;
      place-items: center;
      font-weight: 800;
      font-size: 15px;
      box-shadow: 0 6px 14px rgba(225, 37, 37, 0.25);
    }

    .topbar-title {
      font-size: 17px;
      font-weight: 800;
      letter-spacing: -0.02em;
    }

    .topbar-title span { color: var(--red); }

    .topbar-sub {
      font-size: 11.5px;
      color: var(--muted);
    }

    .topbar-actions {
      display: flex;
      align-items: center;
      gap: 10px;
      flex-wrap: wrap;
    }

    .sync-chip {
      display: inline-flex;
      align-items: center;
      gap: 7px;
      padding: 6px 12px;
      border-radius: 999px;
      background: #f0fdf4;
      border: 1px solid #bbf7d0;
      color: #15803d;
      font-size: 11.5px;
      font-weight: 600;
    }

    .sync-chip .pulse {
      width: 7px;
      height: 7px;
      border-radius: 50%;
      background: #16a34a;
    }

    .container {
      max-width: 1320px;
      margin: 0 auto;
      padding: 24px 28px 48px;
    }

    .hero-banner {
      background: linear-gradient(135deg, #e12525 0%, #b91c1c 100%);
      color: #fff;
      border-radius: 22px;
      padding: 24px 28px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 20px;
      flex-wrap: wrap;
      box-shadow: 0 14px 30px rgba(225, 37, 37, 0.18);
      margin-bottom: 22px;
    }

    .hero-banner h2 {
      margin: 4px 0 6px;
      font-size: 23px;
      font-weight: 800;
    }

    .hero-banner p {
      margin: 0;
      font-size: 13px;
      opacity: 0.92;
      max-width: 640px;
    }

    .hero-cta-group {
      display: flex;
      gap: 10px;
      flex-wrap: wrap;
    }

    .btn-hero-white {
      background: #fff;
      color: var(--red-dark);
      font-weight: 700;
    }

    .btn-hero-ghost {
      background: rgba(255, 255, 255, 0.16);
      color: #fff;
      border: 1px solid rgba(255, 255, 255, 0.35);
    }

    /* KPI Grid */
    .kpi-grid {
      display: grid;
      grid-template-columns: repeat(6, minmax(0, 1fr));
      gap: 14px;
      margin-bottom: 22px;
    }

    .kpi-card {
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 18px;
      padding: 16px 18px;
      box-shadow: var(--shadow);
    }

    .kpi-label {
      font-size: 11.5px;
      font-weight: 600;
      color: var(--muted);
      margin-bottom: 8px;
    }

    .kpi-value {
      font-size: 26px;
      font-weight: 800;
      line-height: 1.1;
      margin-bottom: 4px;
    }

    .kpi-note {
      font-size: 11px;
      color: var(--muted);
    }

    .kpi-amber { background: #fffbeb; border-color: #fde68a; }
    .kpi-amber .kpi-value { color: #b45309; }
    .kpi-green { background: #f0fdf4; border-color: #bbf7d0; }
    .kpi-green .kpi-value { color: #15803d; }
    .kpi-red { background: #fef2f2; border-color: #fecaca; }
    .kpi-red .kpi-value { color: #b91c1c; }
    .kpi-blue { background: #eff6ff; border-color: #bfdbfe; }
    .kpi-blue .kpi-value { color: #1d4ed8; }

    /* Two column insights */
    .insights-grid {
      display: grid;
      grid-template-columns: 1.05fr 1.25fr;
      gap: 18px;
      margin-bottom: 22px;
    }

    .panel {
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 20px;
      padding: 20px 22px;
      box-shadow: var(--shadow);
    }

    .panel-head {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      margin-bottom: 16px;
      flex-wrap: wrap;
    }

    .panel-title {
      margin: 0;
      font-size: 15.5px;
      font-weight: 700;
    }

    .panel-sub {
      margin: 2px 0 0;
      font-size: 12px;
      color: var(--muted);
    }

    .bar-row {
      margin-bottom: 12px;
    }

    .bar-row:last-child { margin-bottom: 0; }

    .bar-top {
      display: flex;
      justify-content: space-between;
      font-size: 12.5px;
      font-weight: 600;
      margin-bottom: 6px;
    }

    .bar-track {
      height: 8px;
      background: #f1f5f9;
      border-radius: 999px;
      overflow: hidden;
    }

    .bar-fill {
      height: 100%;
      background: linear-gradient(90deg, #ef4444, #dc2626);
      border-radius: 999px;
    }

    .class-chips {
      display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 10px;
      margin-bottom: 16px;
    }

    .class-card {
      padding: 12px 14px;
      border-radius: 14px;
      background: #f8fafc;
      border: 1px solid var(--border);
    }

    .class-card-top {
      display: flex;
      justify-content: space-between;
      align-items: center;
      font-weight: 700;
      font-size: 13px;
      margin-bottom: 4px;
    }

    .class-card-meta {
      font-size: 11.5px;
      color: var(--muted);
    }

    .scan-feed {
      display: flex;
      flex-direction: column;
      gap: 8px;
      max-height: 210px;
      overflow-y: auto;
    }

    .scan-item {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 10px;
      padding: 10px 12px;
      border-radius: 12px;
      background: #f8fafc;
      border: 1px solid #e2e8f0;
      font-size: 12px;
    }

    /* Filter Toolbar & Tables */
    .toolbar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      margin-bottom: 16px;
      flex-wrap: wrap;
    }

    .pill-group {
      display: flex;
      gap: 8px;
      flex-wrap: wrap;
    }

    .filter-pill {
      border: 1px solid var(--border);
      background: #fff;
      color: var(--text);
      padding: 7px 14px;
      border-radius: 999px;
      font-family: inherit;
      font-size: 12px;
      font-weight: 600;
      cursor: pointer;
    }

    .filter-pill.active {
      background: var(--red);
      border-color: var(--red);
      color: #fff;
    }

    .search-controls {
      display: flex;
      gap: 10px;
      flex-wrap: wrap;
    }

    .search-controls input,
    .search-controls select {
      height: 38px;
      border-radius: 12px;
      border: 1px solid #cbd5e1;
      padding: 0 12px;
      font-family: inherit;
      font-size: 12.5px;
      background: #f8fafc;
      outline: none;
    }

    .search-controls input { min-width: 240px; }

    .table-wrap {
      width: 100%;
      overflow-x: auto;
    }

    table {
      width: 100%;
      border-collapse: collapse;
      min-width: 920px;
    }

    th {
      text-align: left;
      font-size: 11.5px;
      font-weight: 700;
      color: var(--muted);
      text-transform: uppercase;
      letter-spacing: 0.03em;
      padding: 11px 12px;
      border-bottom: 1px solid var(--border);
      background: #f8fafc;
    }

    td {
      padding: 13px 12px;
      border-bottom: 1px solid #f1f5f9;
      font-size: 12.5px;
      vertical-align: top;
    }

    tr:hover td { background: #fafafa; }

    .badge {
      display: inline-flex;
      align-items: center;
      padding: 4px 10px;
      border-radius: 999px;
      font-size: 11px;
      font-weight: 700;
      white-space: nowrap;
    }

    .badge-pending { background: var(--amber-soft); color: #b45309; }
    .badge-approved { background: var(--green-soft); color: #15803d; }
    .badge-rejected { background: #fee2e2; color: #b91c1c; }
    .badge-cancelled { background: #e2e8f0; color: #475569; }
    .badge-blue { background: var(--blue-soft); color: #1d4ed8; }
    .badge-qr { background: #fef2f2; color: var(--red-dark); font-family: ui-monospace, monospace; }

    .action-row {
      display: flex;
      gap: 6px;
      flex-wrap: wrap;
    }

    .mt-panel { margin-top: 22px; }

    /* Modal */
    .modal-overlay {
      position: fixed;
      inset: 0;
      z-index: 200;
      background: rgba(15, 23, 42, 0.48);
      backdrop-filter: blur(2px);
      display: none;
      place-items: center;
      padding: 18px;
    }

    .modal-overlay.open { display: grid; }

    .modal-card {
      width: min(100%, 520px);
      max-height: 90vh;
      overflow-y: auto;
      background: #fff;
      border-radius: 24px;
      padding: 24px;
      box-shadow: 0 22px 50px rgba(15, 23, 42, 0.22);
    }

    .logout-card {
      width: min(100%, 350px);
      text-align: center;
      padding: 28px 24px;
    }

    .logout-icon {
      width: 60px;
      height: 60px;
      margin: 0 auto 18px;
      border-radius: 50%;
      background: #fde8e9;
      color: var(--red);
      display: grid;
      place-items: center;
      font-size: 28px;
      font-weight: 800;
    }

    .toast {
      position: fixed;
      right: 22px;
      bottom: 22px;
      z-index: 300;
      background: #111827;
      color: #fff;
      padding: 12px 18px;
      border-radius: 14px;
      font-size: 13px;
      font-weight: 500;
      box-shadow: 0 12px 30px rgba(15, 23, 42, 0.25);
      display: none;
      max-width: 420px;
    }

    .toast.error { background: #b91c1c; }
    .toast.show { display: block; }

    @media (max-width: 1120px) {
      .kpi-grid { grid-template-columns: repeat(3, minmax(0, 1fr)); }
      .insights-grid { grid-template-columns: 1fr; }
    }

    @media (max-width: 680px) {
      .topbar, .container { padding-left: 16px; padding-right: 16px; }
      .kpi-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
      .class-chips { grid-template-columns: 1fr; }
      .search-controls input { min-width: 100%; }
    }
  </style>
</head>
<body>
  <div class="telkom-strip">
    <div class="live-pill">
      <span class="dot"></span>
      <span>Telkom Schools E-DISPEN · Website Admin Dashboard</span>
    </div>
    <span>Terhubung Langsung ke Aplikasi Mobile & Desktop</span>
  </div>

  @if (! $isAdmin)
    <div class="admin-auth-wrap">
      <section class="admin-auth-card">
        <div class="brand-center">
          <div class="brand-logo-row">
            <svg width="46" height="28" viewBox="0 0 64 38" fill="none" aria-hidden="true">
              <path d="M12 4H34L30 13H17L15.4 17H27.5L23.5 25H11.4L9.6 29H24.5L20.5 34H1L12 4Z" fill="#E12525" />
              <path d="M37 4H49C57.5 4 62 9.4 60 19C58 28.6 51.2 34 42.6 34H30.5L37 4ZM42.8 12.2L39.6 25.8H44.1C48.3 25.8 50.9 23.1 51.8 19C52.7 14.9 51 12.2 46.8 12.2H42.8Z" fill="#94A3B8" />
            </svg>
            <span style="font-size:21px;font-weight:800;">E-<span style="color:#e12525;">DISPEN</span></span>
          </div>
          <div><span class="brand-badge">Admin Sekolah Portal</span></div>
          <h1>Masuk Dashboard Admin</h1>
          <p>Pantau seluruh pengajuan, QR validasi Guru Mapel, kelas, dan akun yang terhubung ke aplikasi mobile.</p>
        </div>

        @if ($currentUser)
          <div style="margin-bottom:14px;padding:10px 12px;border-radius:12px;background:#fffbeb;border:1px solid #fde68a;font-size:12px;color:#92400e;">
            Sesi browser ini sedang aktif sebagai <strong>{{ $currentUser['name'] }}</strong> ({{ $currentUser['roleLabel'] }}). Login di bawah akan beralih ke sesi Admin.
          </div>
        @endif

        <div id="adminLoginError" class="auth-error"></div>

        <form id="adminLoginForm">
          <div class="form-group">
            <label for="adminIdentifier">Email atau NIP Admin</label>
            <input id="adminIdentifier" class="form-input" type="text" placeholder="admin@sekolah.sch.id" required />
          </div>
          <div class="form-group">
            <label for="adminPassword">Kata Sandi</label>
            <input id="adminPassword" class="form-input" type="password" placeholder="Masukkan kata sandi admin" required />
          </div>
          <button id="adminLoginBtn" type="submit" class="btn btn-primary btn-full">Masuk ke Dashboard Admin</button>
        </form>

        <div class="demo-box">
          <div>
            <div style="font-weight:700;color:#111827;">Akun Demo Admin</div>
            <div style="color:#64748b;">admin@sekolah.sch.id / password123</div>
          </div>
          <button type="button" id="fillDemoAdminBtn" class="btn btn-outline-red btn-sm">Isi Demo</button>
        </div>

        <div style="text-align:center;margin-top:16px;">
          <a href="/" style="font-size:12.5px;color:#64748b;text-decoration:none;font-weight:600;">← Kembali ke Portal Siswa & Guru</a>
        </div>
      </section>
    </div>

    <script>
      const csrfToken = document.querySelector('meta[name="csrf-token"]').content;
      const loginForm = document.getElementById('adminLoginForm');
      const errorBox = document.getElementById('adminLoginError');
      const identifierInput = document.getElementById('adminIdentifier');
      const passwordInput = document.getElementById('adminPassword');
      const loginBtn = document.getElementById('adminLoginBtn');

      document.getElementById('fillDemoAdminBtn').addEventListener('click', () => {
        identifierInput.value = 'admin@sekolah.sch.id';
        passwordInput.value = 'password123';
      });

      loginForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        errorBox.style.display = 'none';
        loginBtn.disabled = true;
        loginBtn.textContent = 'Memproses...';

        try {
          const res = await fetch('/admin/login', {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-CSRF-TOKEN': csrfToken,
            },
            body: JSON.stringify({
              identifier: identifierInput.value,
              password: passwordInput.value,
            }),
          });
          const data = await res.json();
          if (!res.ok) {
            errorBox.textContent = data.message || 'Gagal masuk ke Admin Dashboard.';
            errorBox.style.display = 'block';
            return;
          }
          window.location.reload();
        } catch (err) {
          errorBox.textContent = 'Koneksi bermasalah. Coba lagi.';
          errorBox.style.display = 'block';
        } finally {
          loginBtn.disabled = false;
          loginBtn.textContent = 'Masuk ke Dashboard Admin';
        }
      });
    </script>
  @else
    <header class="topbar">
      <div class="topbar-left">
        <div class="topbar-logo-badge">ED</div>
        <div>
          <div class="topbar-title">E-<span>DISPEN</span> Admin Dashboard</div>
          <div class="topbar-sub">Login sebagai {{ $adminUser['name'] }} · {{ $adminUser['email'] }}</div>
        </div>
      </div>

      <div class="topbar-actions">
        <span class="sync-chip">
          <span class="pulse"></span>
          <span id="syncStamp">Sinkron: {{ $overview['generatedAt'] }}</span>
        </span>
        <button type="button" id="refreshOverviewBtn" class="btn btn-outline btn-sm">Segarkan Data</button>
        <a href="/admin/export/csv" class="btn btn-outline btn-sm">Unduh CSV</a>
        <a href="/mobile-app" class="btn btn-outline btn-sm">Buka Flutter App</a>
        <a href="/" class="btn btn-outline btn-sm">Portal Mobile Web</a>
        <button type="button" id="openLogoutBtn" class="btn btn-outline-red btn-sm">Keluar</button>
      </div>
    </header>

    <main class="container">
      <section class="hero-banner">
        <div>
          <div style="font-size:12px;font-weight:600;opacity:0.9;">Panel Kontrol Pusat Sekolah</div>
          <h2>Selamat Datang, {{ $adminUser['name'] }}</h2>
          <p>Semua pengajuan siswa dari aplikasi mobile/desktop, persetujuan QR Piket, dan hasil scan Guru Mapel tersinkron langsung di dashboard ini.</p>
        </div>
        <div class="hero-cta-group">
          <button type="button" id="jumpPendingBtn" class="btn btn-hero-white">Filter Menunggu (<span id="heroPendingCount">{{ $overview['stats']['pending'] }}</span>)</button>
        </div>
      </section>

      <section class="kpi-grid" id="kpiGrid"></section>

      <section class="insights-grid">
        <div class="panel">
          <div class="panel-head">
            <div>
              <h3 class="panel-title">Distribusi Kategori Dispensasi</h3>
              <p class="panel-sub">Proporsi pengajuan aktif seluruh kelas</p>
            </div>
          </div>
          <div id="categoryBars"></div>
        </div>

        <div class="panel">
          <div class="panel-head">
            <div>
              <h3 class="panel-title">Ringkasan Kelas & Aktivitas Scan QR</h3>
              <p class="panel-sub">Pantauan per kelas dan validasi terbaru dari Guru Mapel</p>
            </div>
          </div>
          <div class="class-chips" id="classCards"></div>
          <div style="font-size:12px;font-weight:700;color:#475569;margin-bottom:8px;">Log Scan QR Terbaru (Mobile / Desktop)</div>
          <div class="scan-feed" id="scanFeed"></div>
        </div>
      </section>

      <section class="panel">
        <div class="panel-head">
          <div>
            <h3 class="panel-title">Daftar Dispensasi Terhubung</h3>
            <p class="panel-sub">Keputusan Admin langsung memperbarui status, QR Code, dan notifikasi di aplikasi Mobile & Desktop</p>
          </div>
        </div>

        <div class="toolbar">
          <div class="pill-group" id="statusFilterPills">
            <button type="button" class="filter-pill active" data-status="all">Semua</button>
            <button type="button" class="filter-pill" data-status="pending">Pending · Menunggu</button>
            <button type="button" class="filter-pill" data-status="approved">Approved · Disetujui</button>
            <button type="button" class="filter-pill" data-status="rejected">Rejected · Ditolak</button>
            <button type="button" class="filter-pill" data-status="cancelled">Cancelled · Dibatalkan</button>
          </div>

          <div class="search-controls">
            <select id="classFilterSelect">
              <option value="all">Semua Kelas</option>
            </select>
            <input id="dispSearchInput" type="search" placeholder="Cari nama siswa, NIS, alasan, kode QR..." />
          </div>
        </div>

        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Siswa & Kelas</th>
                <th>Keperluan & Jadwal</th>
                <th>Status & QR</th>
                <th>Scan Guru Mapel</th>
                <th>Pemutus</th>
                <th>Aksi</th>
              </tr>
            </thead>
            <tbody id="dispensationTableBody"></tbody>
          </table>
        </div>
      </section>

      <section class="panel mt-panel">
        <div class="panel-head">
          <div>
            <h3 class="panel-title">Akun Terhubung (Aplikasi Mobile, Desktop & Web)</h3>
            <p class="panel-sub">Daftar akun aktif yang terhubung ke database E-DISPEN</p>
          </div>
          <div class="pill-group" id="userRolePills">
            <button type="button" class="filter-pill active" data-role="all">Semua</button>
            <button type="button" class="filter-pill" data-role="siswa">Siswa</button>
            <button type="button" class="filter-pill" data-role="guru_piket">Guru Piket</button>
            <button type="button" class="filter-pill" data-role="guru_mapel">Guru Mapel</button>
            <button type="button" class="filter-pill" data-role="wali_kelas">Wali Kelas</button>
          </div>
        </div>

        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Nama Lengkap</th>
                <th>Role</th>
                <th>NIS / NIP</th>
                <th>Kelas / Mapel</th>
                <th>Email</th>
                <th>Login Terakhir</th>
              </tr>
            </thead>
            <tbody id="usersTableBody"></tbody>
          </table>
        </div>
      </section>
    </main>

    <!-- Detail Modal -->
    <div id="detailModal" class="modal-overlay">
      <div class="modal-card">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:14px;">
          <h3 style="margin:0;font-size:17px;">Detail Dispensasi</h3>
          <button type="button" class="btn btn-outline btn-sm" onclick="closeDetailModal()">Tutup</button>
        </div>
        <div id="detailModalBody" style="font-size:13px;line-height:1.6;"></div>
      </div>
    </div>

    <!-- Reject Reason Modal -->
    <div id="rejectModal" class="modal-overlay">
      <div class="modal-card" style="max-width:420px;">
        <h3 style="margin:0 0 6px;font-size:17px;">Tolak Pengajuan</h3>
        <p id="rejectModalTarget" style="margin:0 0 14px;font-size:12.5px;color:#64748b;"></p>
        <div class="form-group">
          <label for="rejectReasonInput">Alasan Penolakan *</label>
          <textarea id="rejectReasonInput" class="form-input" style="height:96px;padding:10px 12px;resize:vertical;" placeholder="Minimal 5 karakter..."></textarea>
        </div>
        <div style="display:flex;gap:10px;justify-content:flex-end;">
          <button type="button" class="btn btn-outline" onclick="closeRejectModal()">Batal</button>
          <button type="button" id="confirmRejectBtn" class="btn btn-primary">Kirim Penolakan</button>
        </div>
      </div>
    </div>

    <!-- Delete Confirm Modal -->
    <div id="deleteModal" class="modal-overlay">
      <div class="modal-card" style="max-width:420px;">
        <h3 style="margin:0 0 6px;font-size:17px;color:var(--red-dark);">Hapus Data Dispensasi?</h3>
        <p id="deleteModalTarget" style="margin:0 0 8px;font-size:13px;font-weight:600;color:var(--text);"></p>
        <p style="margin:0 0 18px;font-size:12.5px;color:#64748b;line-height:1.55;">
          Data pengajuan, log scan QR, dan lampiran terkait akan dihapus permanen dari database (termasuk di aplikasi mobile).
        </p>
        <div style="display:flex;gap:10px;justify-content:flex-end;">
          <button type="button" class="btn btn-outline" onclick="closeDeleteModal()">Batal</button>
          <button type="button" id="confirmDeleteBtn" class="btn btn-primary">Hapus Permanen</button>
        </div>
      </div>
    </div>

    <!-- Logout Confirm Modal (seragam web & mobile) -->
    <div id="logoutModal" class="modal-overlay">
      <div class="modal-card logout-card">
        <div class="logout-icon">!</div>
        <h3 style="margin:0;font-size:19px;font-weight:700;">Keluar dari akun?</h3>
        <p style="margin:10px 0 22px;font-size:13px;color:#64748b;">Kamu tetap bisa masuk kembali kapan saja.</p>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
          <button type="button" class="btn btn-outline-red" onclick="closeLogoutModal()">Batal</button>
          <button type="button" id="confirmLogoutBtn" class="btn btn-primary">Keluar</button>
        </div>
      </div>
    </div>

    <div id="adminToast" class="toast"></div>

    <script>
      const csrfToken = document.querySelector('meta[name="csrf-token"]').content;
      let state = {
        overview: @json($overview),
        statusFilter: 'all',
        classFilter: 'all',
        search: '',
        userRoleFilter: 'all',
        rejectId: null,
        deleteId: null,
      };

      const esc = (v) => String(v ?? '').replace(/[&<>"']/g, (m) => ({
        '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
      }[m]));

      function showToast(msg, isError = false) {
        const el = document.getElementById('adminToast');
        el.textContent = msg;
        el.className = 'toast show' + (isError ? ' error' : '');
        clearTimeout(el._timer);
        el._timer = setTimeout(() => { el.className = 'toast'; }, 3500);
      }

      function statusBadge(item) {
        const map = {
          pending: ['badge-pending', 'Pending · Menunggu'],
          approved: ['badge-approved', 'Approved · Disetujui'],
          rejected: ['badge-rejected', 'Rejected · Ditolak'],
          cancelled: ['badge-cancelled', 'Cancelled · Dibatalkan'],
        };
        const [cls, lbl] = map[item.status] || ['badge-cancelled', item.statusLabel || item.status];
        return `<span class="badge ${cls}">${esc(lbl)}</span>`;
      }

      function renderAll() {
        const ov = state.overview;
        const s = ov.stats;

        document.getElementById('syncStamp').textContent = `Sinkron: ${ov.generatedAt}`;
        document.getElementById('heroPendingCount').textContent = s.pending;

        document.getElementById('kpiGrid').innerHTML = `
          <div class="kpi-card">
            <div class="kpi-label">Total Pengajuan</div>
            <div class="kpi-value">${s.total}</div>
            <div class="kpi-note">${s.cancelled} dibatalkan</div>
          </div>
          <div class="kpi-card kpi-amber">
            <div class="kpi-label">Menunggu Keputusan</div>
            <div class="kpi-value">${s.pending}</div>
            <div class="kpi-note">Butuh ACC Piket / Admin</div>
          </div>
          <div class="kpi-card kpi-green">
            <div class="kpi-label">Disetujui (QR Aktif)</div>
            <div class="kpi-value">${s.approved}</div>
            <div class="kpi-note">${s.unscannedApproved} belum discan</div>
          </div>
          <div class="kpi-card kpi-blue">
            <div class="kpi-label">Sudah Scan Mapel</div>
            <div class="kpi-value">${s.scanned}</div>
            <div class="kpi-note">Total ${s.scanTotal} log scan</div>
          </div>
          <div class="kpi-card kpi-red">
            <div class="kpi-label">Ditolak</div>
            <div class="kpi-value">${s.rejected}</div>
            <div class="kpi-note">Disertai alasan penolakan</div>
          </div>
          <div class="kpi-card">
            <div class="kpi-label">Akun Terhubung</div>
            <div class="kpi-value">${s.totalUsers}</div>
            <div class="kpi-note">${s.siswaCount} Siswa · ${s.guruMapelCount + s.guruPiketCount + s.waliKelasCount} Guru · ${s.adminCount ?? 1} Admin</div>
          </div>
        `;

        const maxCat = Math.max(1, ...ov.categoryBreakdown.map((c) => c.count));
        document.getElementById('categoryBars').innerHTML = ov.categoryBreakdown.map((c) => `
          <div class="bar-row">
            <div class="bar-top">
              <span>${esc(c.label)}</span>
              <span>${c.count} pengajuan</span>
            </div>
            <div class="bar-track">
              <div class="bar-fill" style="width:${Math.round((c.count / maxCat) * 100)}%"></div>
            </div>
          </div>
        `).join('');

        document.getElementById('classCards').innerHTML = ov.classes.map((cls) => `
          <div class="class-card">
            <div class="class-card-top">
              <span>${esc(cls.name)}</span>
              <span class="badge badge-blue">${cls.studentCount} Siswa</span>
            </div>
            <div class="class-card-meta">${cls.dispensationCount} total · ${cls.pendingCount} menunggu · ${cls.approvedCount} disetujui</div>
          </div>
        `).join('');

        const scanFeed = document.getElementById('scanFeed');
        scanFeed.innerHTML = ov.recentScans.length
          ? ov.recentScans.map((sc) => `
              <div class="scan-item">
                <div>
                  <div style="font-weight:700;">${esc(sc.studentName)} <span style="font-weight:500;color:#64748b;">(${esc(sc.className)})</span></div>
                  <div style="color:#64748b;">Discan oleh ${esc(sc.teacherName)} · ${esc(sc.subjectName)}</div>
                </div>
                <div style="text-align:right;">
                  <div class="badge badge-qr">${esc(sc.qrToken)}</div>
                  <div style="font-size:10.5px;color:#64748b;margin-top:3px;">${esc(sc.scannedAt)}</div>
                </div>
              </div>
            `).join('')
          : '<div style="font-size:12.5px;color:#64748b;padding:8px 0;">Belum ada riwayat scan QR Guru Mapel.</div>';

        const classSel = document.getElementById('classFilterSelect');
        const currentClassVal = classSel.value || state.classFilter;
        classSel.innerHTML = '<option value="all">Semua Kelas</option>' +
          ov.classes.map((c) => `<option value="${esc(c.name)}">${esc(c.name)}</option>`).join('');
        classSel.value = currentClassVal;

        renderDispensations();
        renderUsers();
      }

      function renderDispensations() {
        const q = state.search.trim().toLowerCase();
        const filtered = state.overview.dispensations.filter((item) => {
          if (state.statusFilter !== 'all' && item.status !== state.statusFilter) return false;
          if (state.classFilter !== 'all' && item.className !== state.classFilter) return false;
          if (q) {
            const hay = `${item.studentName} ${item.studentIdentity} ${item.className} ${item.reason} ${item.title} ${item.qrToken ?? ''}`.toLowerCase();
            if (!hay.includes(q)) return false;
          }
          return true;
        });

        const tbody = document.getElementById('dispensationTableBody');
        if (!filtered.length) {
          tbody.innerHTML = '<tr><td colspan="6" style="text-align:center;color:#64748b;padding:28px;">Tidak ada data pengajuan yang sesuai filter.</td></tr>';
          return;
        }

        tbody.innerHTML = filtered.map((item) => {
          const qrHtml = item.qrToken ? `<div style="margin-top:5px;"><span class="badge badge-qr">${esc(item.qrToken)}</span></div>` : '';
          const scanHtml = item.status === 'approved'
            ? (item.isScanned
                ? `<span class="badge badge-approved">Sudah Scan (${item.scanCount})</span><div style="font-size:11px;color:#64748b;margin-top:4px;">${esc(item.latestScanTeacher ?? '')}<br>${esc(item.latestScanAt ?? '')}</div>`
                : '<span class="badge badge-pending">Belum Scan</span>')
            : '<span style="color:#94a3b8;">-</span>';

          const actions = item.status === 'pending'
            ? `<button type="button" class="btn btn-green btn-sm" onclick="approveItem(${item.id})">Setujui & QR</button>
               <button type="button" class="btn btn-outline-red btn-sm" onclick="openRejectModal(${item.id}, '${esc(item.studentName)}')">Tolak</button>`
            : '';

          return `
            <tr>
              <td>
                <div style="font-weight:700;">${esc(item.studentName)}</div>
                <div style="font-size:11.5px;color:#64748b;">NIS ${esc(item.studentIdentity)} · ${esc(item.className)}</div>
              </td>
              <td>
                <div style="font-weight:600;">${esc(item.categoryLabel)}</div>
                <div style="color:#475569;max-width:260px;">${esc(item.title)}</div>
                <div style="font-size:11px;color:#64748b;margin-top:3px;">${esc(item.date)} · ${esc(item.timeRange)}</div>
              </td>
              <td>${statusBadge(item)}${qrHtml}</td>
              <td>${scanHtml}</td>
              <td>
                <div>${esc(item.deciderLabel || '-')}</div>
                <div style="font-size:11px;color:#64748b;">${esc(item.decidedAt || '')}</div>
              </td>
              <td>
                <div class="action-row">
                  ${actions}
                  <button type="button" class="btn btn-outline btn-sm" onclick="openDetailModal(${item.id})">Detail</button>
                  <button type="button" class="btn btn-outline-red btn-sm" onclick="openDeleteModal(${item.id})">Hapus</button>
                </div>
              </td>
            </tr>
          `;
        }).join('');
      }

      function renderUsers() {
        const list = state.overview.users.filter((u) => state.userRoleFilter === 'all' || u.role === state.userRoleFilter);
        const tbody = document.getElementById('usersTableBody');
        tbody.innerHTML = list.map((u) => `
          <tr>
            <td style="font-weight:700;">${esc(u.name)}</td>
            <td><span class="badge ${u.role === 'admin' ? 'badge-rejected' : 'badge-blue'}">${esc(u.roleLabel)}</span></td>
            <td style="font-family:ui-monospace,monospace;">${esc(u.identityNumber)}</td>
            <td>${esc(u.role === 'guru_mapel' ? u.subjectName : (u.role === 'guru_piket' ? u.dutySchedule : u.className))}</td>
            <td>${esc(u.email)}</td>
            <td style="color:#64748b;">${esc(u.lastLoginAt)}</td>
          </tr>
        `).join('');
      }

      async function fetchOverview(silent = false) {
        try {
          const res = await fetch('/admin/api/overview', { headers: { 'Accept': 'application/json' } });
          if (!res.ok) throw new Error('Gagal memuat data terbaru.');
          state.overview = await res.json();
          renderAll();
          if (!silent) showToast('Data berhasil disegarkan dari database.');
        } catch (err) {
          if (!silent) showToast(err.message || 'Gagal menyegarkan data.', true);
        }
      }

      async function approveItem(id) {
        try {
          const res = await fetch(`/admin/api/dispensations/${id}/approve`, {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-CSRF-TOKEN': csrfToken,
            },
            body: JSON.stringify({}),
          });
          const data = await res.json();
          if (!res.ok) throw new Error(data.message || 'Gagal menyetujui pengajuan.');
          state.overview = data.overview;
          renderAll();
          showToast(data.message);
        } catch (err) {
          showToast(err.message, true);
        }
      }

      function openRejectModal(id, studentName) {
        state.rejectId = id;
        document.getElementById('rejectModalTarget').textContent = `Pengajuan atas nama ${studentName}`;
        document.getElementById('rejectReasonInput').value = '';
        document.getElementById('rejectModal').classList.add('open');
      }

      function closeRejectModal() {
        state.rejectId = null;
        document.getElementById('rejectModal').classList.remove('open');
      }

      document.getElementById('confirmRejectBtn').addEventListener('click', async () => {
        if (!state.rejectId) return;
        const reason = document.getElementById('rejectReasonInput').value.trim();
        if (reason.length < 5) {
          showToast('Alasan penolakan minimal 5 karakter.', true);
          return;
        }
        try {
          const res = await fetch(`/admin/api/dispensations/${state.rejectId}/reject`, {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-CSRF-TOKEN': csrfToken,
            },
            body: JSON.stringify({ reject_reason: reason }),
          });
          const data = await res.json();
          if (!res.ok) throw new Error(data.message || 'Gagal menolak pengajuan.');
          closeRejectModal();
          state.overview = data.overview;
          renderAll();
          showToast(data.message);
        } catch (err) {
          showToast(err.message, true);
        }
      });

      function openDetailModal(id) {
        const item = state.overview.dispensations.find((x) => x.id === id);
        if (!item) return;
        const scans = item.scans && item.scans.length
          ? item.scans.map((s) => `<li><strong>${esc(s.teacherName)}</strong> (${esc(s.subjectName)}) — ${esc(s.scannedAt)}</li>`).join('')
          : '<li style="color:#64748b;">Belum discan Guru Mapel.</li>';

        document.getElementById('detailModalBody').innerHTML = `
          <div style="padding:12px 14px;border-radius:14px;background:#f8fafc;border:1px solid #e2e8f0;margin-bottom:14px;">
            <div style="font-weight:700;font-size:15px;">${esc(item.studentName)}</div>
            <div style="color:#64748b;font-size:12px;">NIS ${esc(item.studentIdentity)} · ${esc(item.className)}</div>
          </div>
          <p><strong>Kategori:</strong> ${esc(item.categoryLabel)}</p>
          <p><strong>Tanggal & Jam:</strong> ${esc(item.date)} · ${esc(item.timeRange)}</p>
          <p><strong>Alasan Lengkap:</strong><br>${esc(item.reason)}</p>
          <p><strong>Status:</strong> ${statusBadge(item)} ${item.qrToken ? `<span class="badge badge-qr">${esc(item.qrToken)}</span>` : ''}</p>
          <p><strong>Catatan Keputusan:</strong> ${esc(item.decisionNote || item.rejectReason || '-')}</p>
          <p><strong>Riwayat Scan Guru Mapel:</strong></p>
          <ul style="margin-top:4px;padding-left:18px;">${scans}</ul>
          <div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:16px;">
            <a class="btn btn-outline btn-sm" href="${esc(item.receiptUrl)}">Unduh Bukti (.txt)</a>
            ${item.attachmentUrl ? `<a class="btn btn-outline btn-sm" href="${esc(item.attachmentUrl)}" target="_blank">Lihat Lampiran</a>` : ''}
          </div>
        `;
        document.getElementById('detailModal').classList.add('open');
      }

      function closeDetailModal() {
        document.getElementById('detailModal').classList.remove('open');
      }

      function openDeleteModal(id) {
        const item = state.overview.dispensations.find((x) => x.id === id);
        if (!item) return;
        state.deleteId = id;
        document.getElementById('deleteModalTarget').textContent =
          `${item.studentName} (${item.className}) — ${item.title}`;
        document.getElementById('deleteModal').classList.add('open');
      }

      function closeDeleteModal() {
        state.deleteId = null;
        document.getElementById('deleteModal').classList.remove('open');
      }

      document.getElementById('confirmDeleteBtn').addEventListener('click', async () => {
        if (!state.deleteId) return;
        const btn = document.getElementById('confirmDeleteBtn');
        btn.disabled = true;
        btn.textContent = 'Menghapus...';
        try {
          const res = await fetch(`/admin/api/dispensations/${state.deleteId}`, {
            method: 'DELETE',
            headers: {
              'Accept': 'application/json',
              'X-CSRF-TOKEN': csrfToken,
            },
          });
          const data = await res.json();
          if (!res.ok) throw new Error(data.message || 'Gagal menghapus data dispensasi.');
          closeDeleteModal();
          state.overview = data.overview;
          renderAll();
          showToast(data.message);
        } catch (err) {
          showToast(err.message || 'Gagal menghapus data dispensasi.', true);
        } finally {
          btn.disabled = false;
          btn.textContent = 'Hapus Permanen';
        }
      });

      function closeLogoutModal() {
        document.getElementById('logoutModal').classList.remove('open');
      }

      document.getElementById('openLogoutBtn').addEventListener('click', () => {
        document.getElementById('logoutModal').classList.add('open');
      });

      document.getElementById('confirmLogoutBtn').addEventListener('click', async () => {
        await fetch('/admin/logout', {
          method: 'POST',
          headers: { 'Accept': 'application/json', 'X-CSRF-TOKEN': csrfToken },
        });
        window.location.reload();
      });

      document.querySelectorAll('#statusFilterPills .filter-pill').forEach((btn) => {
        btn.addEventListener('click', () => {
          document.querySelectorAll('#statusFilterPills .filter-pill').forEach((b) => b.classList.remove('active'));
          btn.classList.add('active');
          state.statusFilter = btn.dataset.status;
          renderDispensations();
        });
      });

      document.querySelectorAll('#userRolePills .filter-pill').forEach((btn) => {
        btn.addEventListener('click', () => {
          document.querySelectorAll('#userRolePills .filter-pill').forEach((b) => b.classList.remove('active'));
          btn.classList.add('active');
          state.userRoleFilter = btn.dataset.role;
          renderUsers();
        });
      });

      document.getElementById('classFilterSelect').addEventListener('change', (e) => {
        state.classFilter = e.target.value;
        renderDispensations();
      });

      document.getElementById('dispSearchInput').addEventListener('input', (e) => {
        state.search = e.target.value;
        renderDispensations();
      });

      document.getElementById('refreshOverviewBtn').addEventListener('click', () => fetchOverview(false));

      document.getElementById('jumpPendingBtn').addEventListener('click', () => {
        const pendingBtn = document.querySelector('#statusFilterPills .filter-pill[data-status="pending"]');
        if (pendingBtn) pendingBtn.click();
        document.getElementById('dispensationTableBody').scrollIntoView({ behavior: 'smooth', block: 'center' });
      });

      renderAll();
      setInterval(() => fetchOverview(true), 10000);
    </script>
  @endif
</body>
</html>
