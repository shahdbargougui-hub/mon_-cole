@echo off
title Mon École - Web Panel Launcher
echo ===================================================
echo   Lancement de la partie Web (Backend + Admin)
echo ===================================================
echo.

echo [1/2] Lancement du SERVEUR BACKEND (Port 5002)...
start "Mon École - Backend API" cmd /k "cd backend && npm install && npm run dev"

echo [2/2] Lancement de l'ADMIN DASHBOARD WEB (Port 3000)...
start "Mon École - Admin Frontend" cmd /k "cd admin && npm install && npm start"

echo.
echo ===================================================
echo   Les deux serveurs sont en cours de démarrage
echo   dans des fenêtres séparées.
echo.
echo   - Backend : http://localhost:5002
echo   - Admin Web : http://localhost:3000
echo ===================================================
pause
