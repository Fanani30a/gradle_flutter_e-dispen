@echo off
setlocal
cd /d "%~dp0"

set "PHP_BIN=D:\Laragon\bin\php\php-8.3.30-Win32-vs16-x64\php.exe"
if not exist "%PHP_BIN%" set "PHP_BIN=php"

echo ====================================================
echo   Menjalankan E-DISPEN Mobile (Laravel + SQLite)
echo ====================================================
echo.

if not exist "database\database.sqlite" (
    echo [1/3] Membuat file database\database.sqlite...
    type nul > "database\database.sqlite"
) else (
    echo [1/3] Database SQLite siap digunakan.
)

echo [2/3] Memastikan migrasi dan seeder akun demo...
"%PHP_BIN%" artisan migrate --force
"%PHP_BIN%" -r "require 'vendor/autoload.php'; $app = require 'bootstrap/app.php'; $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap(); if (\App\Models\User::count() === 0) { \Illuminate\Support\Facades\Artisan::call('db:seed', ['--force' => true]); echo 'Seeder demo selesai.' . PHP_EOL; }"

echo [3/3] Menjalankan server Laravel di http://127.0.0.1:8001 ...
echo       Tekan Ctrl+C di jendela ini untuk menghentikan server.
echo.
start "" "http://127.0.0.1:8001"
"%PHP_BIN%" artisan serve --no-reload --host=0.0.0.0 --port=8001

endlocal
