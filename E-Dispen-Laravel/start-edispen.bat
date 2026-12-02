@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"

set "PHP_BIN=D:\Laragon\bin\php\php-8.3.30-Win32-vs16-x64\php.exe"
if not exist "%PHP_BIN%" set "PHP_BIN=php"

echo ============================================================
echo   Menjalankan Server E-DISPEN (Laravel + SQLite Lokal)
echo ============================================================
echo.

if not exist "database\database.sqlite" (
    echo [1/4] Membuat file database\database.sqlite...
    type nul > "database\database.sqlite"
) else (
    echo [1/4] Database SQLite siap digunakan.
)

echo [2/4] Memastikan migrasi, data awal, dan akun Admin siap...
"%PHP_BIN%" artisan migrate --force
if errorlevel 1 (
    echo [ERROR] Migrasi gagal. Periksa ekstensi SQLite di PHP Anda.
    pause
    exit /b 1
)

"%PHP_BIN%" artisan tinker --execute="if (\App\Models\User::count() === 0) { \Illuminate\Support\Facades\Artisan::call('db:seed', ['--force' => true]); echo 'Seeder awal selesai.'; } elseif (\App\Models\User::where('role', 'admin')->doesntExist()) { \App\Models\User::ensureDefaultAdmin(); echo 'Akun Admin ditambahkan.'; } else { echo 'Data pengguna siap (' . \App\Models\User::count() . ' akun).'; }"

echo.
echo [3/4] Mendeteksi alamat IP Wi-Fi laptop untuk koneksi HP tanpa kabel...
set "LAN_IP="
for /f "tokens=2 delims=:" %%A in ('ipconfig ^| findstr /C:"IPv4 Address"') do (
    for /f "tokens=* delims= " %%B in ("%%A") do (
        echo %%B | findstr /B "192.168." >nul && if not defined LAN_IP set "LAN_IP=%%B"
    )
)

echo [4/4] Menyalakan server di port 8001...
echo   - Portal Web (Laptop)     : http://127.0.0.1:8001
echo   - Dashboard Admin (Web)   : http://127.0.0.1:8001/admin
if defined LAN_IP (
    echo   - URL HP via Wi-Fi (Tanpa Kabel): http://!LAN_IP!:8001
) else (
    echo   - URL HP via Wi-Fi        : cek ipconfig IPv4 Address, tambahkan :8001
)
echo.
echo   BIARKAN JENDELA INI TETAP TERBUKA selama server digunakan.
echo   Tekan Ctrl+C untuk mematikan server.
echo ============================================================
echo.

start "" "http://127.0.0.1:8001/admin"
"%PHP_BIN%" artisan serve --no-reload --host=0.0.0.0 --port=8001

if errorlevel 1 (
    echo.
    echo [ERROR] Server gagal menyala di port 8001. Mungkin port sedang terpakai.
    pause
)
endlocal
