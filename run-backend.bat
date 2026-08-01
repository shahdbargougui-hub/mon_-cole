@echo off
title Mon École — Backend API (Port 5002)
echo ==============================================================
echo   Mon École — Lancement du Backend Node.js (Port 5002)
echo ==============================================================
echo.

echo [1/3] Liberation du port 5002 si occupé...
for /f "tokens=5" %%a in ('netstat -aon ^| findstr :5002 ^| findstr LISTENING') do (
    taskkill /PID %%a /F >nul 2>&1
)
echo   Fait.
echo.

echo [2/3] Vérification de MongoDB...
sc query MongoDB >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    sc start MongoDB >nul 2>&1
    echo   MongoDB démarré.
) else (
    echo   [INFO] Service MongoDB non trouvé — assurez-vous qu'il tourne déjà.
)
echo.

echo [3/3] Démarrage du serveur backend...
echo   URL : http://localhost:5002
echo.
cd /d "%~dp0backend"
npm run dev
