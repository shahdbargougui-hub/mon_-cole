@echo off
title Mon École — Full Stack Launcher (Backend + Admin + Mobile)
echo ==============================================================
echo   Mon École — Lancement Complet (Backend + Admin + Mobile)
echo ==============================================================
echo.

REM ── Port cleanup ──────────────────────────────────────────────
echo [0/4] Liberation des ports 5002 et 3000...
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":5002 " ^| findstr LISTENING') do (
    taskkill /PID %%a /F >nul 2>&1
)
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":3000 " ^| findstr LISTENING') do (
    taskkill /PID %%a /F >nul 2>&1
)
echo   Fait.
echo.

REM ── ADB port forwarding ───────────────────────────────────────
echo [1/4] Configuration ADB (port forwarding USB Android)...
set ADB_PATH=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe
if not exist "%ADB_PATH%" set ADB_PATH=adb
"%ADB_PATH%" reverse tcp:5002 tcp:5002 >nul 2>&1
echo   ADB: 5002 configuré (ignoré si téléphone non connecté).
echo.

REM ── Backend ───────────────────────────────────────────────────
echo [2/4] Lancement du BACKEND Node.js (Port 5002)...
start "Mon École - Backend API" cmd /k "cd /d %~dp0backend && npm run dev"
timeout /t 4 /nobreak >nul
echo   Backend démarré : http://localhost:5002
echo.

REM ── Admin web ─────────────────────────────────────────────────
echo [3/4] Lancement du DASHBOARD ADMIN (Port 3000)...
if exist "%~dp0admin\package.json" (
    start "Mon École - Admin Dashboard" cmd /k "cd /d %~dp0admin && npm install && npm start"
    echo   Admin démarré : http://localhost:3000
) else (
    echo   [SKIP] Dossier admin\ non trouvé, étape ignorée.
)
echo.

REM ── Flutter mobile ────────────────────────────────────────────
echo [4/4] Lancement de l'APP FLUTTER MOBILE...
start "Mon École - Flutter Mobile" cmd /k "cd /d %~dp0frontend && flutter run"
echo.

echo ==============================================================
echo   Tous les composants sont en cours de démarrage.
echo.
echo   Backend API  : http://localhost:5002
echo   Admin Web    : http://localhost:3000
echo   Mobile       : via ADB (localhost:5002)
echo ==============================================================
echo.
echo Appuyez sur une touche pour fermer ce launcher...
pause >nul
