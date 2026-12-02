@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"

set "PHP_BIN=D:\Laragon\bin\php\php-8.3.30-Win32-vs16-x64\php.exe"
if not exist "%PHP_BIN%" set "PHP_BIN=php"

set "MYSQLD_BIN=D:\Laragon\bin\mysql\mysql-8.4.3-winx64\bin\mysqld.exe"
set "MYSQL_INI=D:\Laragon\bin\mysql\mysql-8.4.3-winx64\my.ini"

echo ============================================================
echo   Menjalankan Server E-DISPEN (Laravel + MySQL)
echo ============================================================
echo.

netstat -ano | findstr ":3306" >nul
if errorlevel 1 (
    if exist "%MYSQLD_BIN%" (
        echo [1/4] Menyalakan MySQL Laragon di port 3306...
        start "" /B "%MYSQLD_BIN%" --defaults-file="%MYSQL_INI%"
        timeout /t 4 /nobreak >nul
    ) else (
        echo [1/4] Pastikan service MySQL ^(port 3306^) di Laragon/XAMPP sudah berjalan.
    )
) else (
    echo [1/4] MySQL sudah aktif di port 3306.
)

echo [2/4] Memastikan database MySQL 'edispen', migrasi, dan seeder Admin siap...
"%PHP_BIN%" -r "$h=getenv('DB_HOST')?:'127.0.0.1'; $p=getenv('DB_PORT')?:'3306'; $d=getenv('DB_DATABASE')?:'edispen'; $u=getenv('DB_USERNAME')?:'root'; $pw=getenv('DB_PASSWORD')?:''; $env=@file('.env', FILE_IGNORE_NEW_LINES|FILE_SKIP_EMPTY_LINES); if($env){foreach($env as $l){if(strpos($l,'=')!==false && $l[0]!=='#'){[$k,$v]=explode('=',$l,2); if($k==='DB_HOST')$h=$v; if($k==='DB_PORT')$p=$v; if($k==='DB_DATABASE')$d=$v; if($k==='DB_USERNAME')$u=$v; if($k==='DB_PASSWORD')$pw=$v;}}} try { $pdo=new PDO(\"mysql:host=$h;port=$p\", $u, $pw); $pdo->exec(\"CREATE DATABASE IF NOT EXISTS `$d` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci\"); echo \"Database MySQL '$d' siap.\" . PHP_EOL; } catch (Throwable $e) { fwrite(STDERR, 'Gagal konek ke MySQL: ' . $e->getMessage() . PHP_EOL); exit(1); }"
if errorlevel 1 (
    echo.
    echo [ERROR] Tidak dapat terhubung ke MySQL di 127.0.0.1:3306.
    echo         Nyalakan MySQL melalui Laragon lalu jalankan ulang script ini.
    pause
    exit /b 1
)

"%PHP_BIN%" artisan migrate --force
if errorlevel 1 (
    echo [ERROR] Migrasi database MySQL gagal.
    pause
    exit /b 1
)

"%PHP_BIN%" artisan tinker --execute="if (\App\Models\User::count() === 0) { \Illuminate\Support\Facades\Artisan::call('db:seed', ['--force' => true]); echo 'Seeder awal selesai.'; } elseif (\App\Models\User::where('role', 'admin')->doesntExist()) { \App\Models\User::ensureDefaultAdmin(); echo 'Akun Admin ditambahkan.'; } else { echo 'Data MySQL siap (' . \App\Models\User::count() . ' akun).'; }"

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
