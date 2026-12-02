@echo off
setlocal
cd /d "%~dp0"

echo ============================================================
echo   Membuka E-DISPEN Flutter App & Admin Dashboard di Laptop
echo ============================================================
echo.

netstat -ano | findstr ":8001" >nul
if errorlevel 1 (
    echo [1/2] Server Laravel belum menyala, menyalakan server MySQL + Laravel...
    start "E-DISPEN Server" cmd /c "E-Dispen-Laravel\start-edispen.bat"
    timeout /t 6 /nobreak >nul
) else (
    echo [1/2] Server Laravel sudah aktif di port 8001.
)

echo [2/2] Membuka E-DISPEN Flutter Desktop Mode di jendela aplikasi...
set "APP_URL=http://127.0.0.1:8001/mobile-app"

set "CHROME_BIN=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not exist "%CHROME_BIN%" set "CHROME_BIN=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
set "EDGE_BIN=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE_BIN%" set "EDGE_BIN=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"

if exist "%CHROME_BIN%" (
    start "" "%CHROME_BIN%" --app="%APP_URL%" --window-size=1120,800
) else if exist "%EDGE_BIN%" (
    start "" "%EDGE_BIN%" --app="%APP_URL%" --window-size=1120,800
) else (
    start "" "%APP_URL%"
)

echo.
echo   - Aplikasi Flutter Laptop : http://127.0.0.1:8001/mobile-app
echo   - Website Admin Dashboard : http://127.0.0.1:8001/admin
echo.
endlocal
