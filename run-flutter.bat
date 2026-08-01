@echo off
title Mon École — Flutter Mobile App
echo ==============================================================
echo   Mon École — Lancement de l'Application Flutter Mobile
echo ==============================================================
echo.

echo [1/2] Configuration ADB port forwarding (USB Android)...
set ADB_PATH=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe
if not exist "%ADB_PATH%" set ADB_PATH=adb

"%ADB_PATH%" reverse tcp:5002 tcp:5002 >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo   ADB OK — le téléphone joindra le backend via localhost:5002
) else (
    echo   [WARN] ADB non disponible ou téléphone non connecté.
    echo   Connectez votre téléphone en USB avec le débogage USB activé.
)
echo.

echo [2/2] Démarrage de Flutter...
cd /d "%~dp0frontend"
flutter run
