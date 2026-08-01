@echo off
title Mon École - Mobile Application Launcher
echo ===================================================
echo   Lancement de la partie Mobile (Expo / React Native)
echo ===================================================
echo.
echo [1/1] Démarrage du serveur Expo Metro bundler...
start "Mon École - Expo Metro" cmd /k "cd frontend && npm install && npm start"
echo.
echo ===================================================
echo   Le serveur Expo démarre dans une fenêtre séparée.
echo   Une fois démarré, vous pouvez scanner le code QR :
echo   - Android : avec l'application Expo Go
echo   - iPhone : avec l'appareil photo d'origine
echo.
echo   Assurez-vous que votre téléphone est connecté au
echo   même réseau Wi-Fi que cet ordinateur.
echo ===================================================
pause
