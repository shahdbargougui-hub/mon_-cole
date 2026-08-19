@echo off
title Mon École — Build Release APK
echo ==============================================================
echo   Mon École — Génération de l'APK Release Android
echo ==============================================================
echo.

cd /d "%~dp0frontend"

echo [1/3] Nettoyage et préparation...
call flutter pub get

echo.
echo [2/3] Compilation de l'APK Release...
call flutter build apk --release

echo.
echo [3/3] Copie de l'APK vers la racine...
set APK_SRC=%~dp0frontend\android\app\build\outputs\apk\release\app-release.apk
if not exist "%APK_SRC%" set APK_SRC=%~dp0frontend\build\app\outputs\flutter-apk\app-release.apk

if exist "%APK_SRC%" (
    copy /y "%APK_SRC%" "%~dp0mon_ecole.apk" >nul
    echo.
    echo ==============================================================
    echo   SUCCÈS : L'APK a été généré avec succès !
    echo   Emplacement : %~dp0mon_ecole.apk
    echo ==============================================================
) else (
    echo.
    echo [ERREUR] Impossible de trouver le fichier APK compilé.
)

echo.
pause
