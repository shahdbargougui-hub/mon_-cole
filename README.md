# Mon École — Guide de Lancement

## 🏗️ Architecture

```
mon_ecole/
├── backend/     → API Node.js + Express + MongoDB  (Port 5002)
├── frontend/    → Application Flutter Mobile
└── admin/       → Dashboard Admin Web              (Port 3000)
```

## ⚡ Lancement Rapide

### Option A — Tout lancer d'un coup
```bat
run-all.bat
```
Lance le backend, l'admin, et l'appli Flutter dans des fenêtres séparées.

### Option B — Lancer séparément (recommandé pour le développement)

**Terminal 1 — Backend :**
```bat
run-backend.bat
```
Ou manuellement :
```bash
cd backend
npm run dev
```

**Terminal 2 — Flutter Mobile :**
```bat
run-flutter.bat
```
Ou manuellement :
```bash
cd frontend
flutter run
```

---

## 📱 Connexion Téléphone → Backend

### Mode 1 — Câble USB (recommandé)
1. Branchez votre téléphone Android en USB
2. Activez le **débogage USB** (Paramètres → Options développeur)
3. Exécutez dans un terminal :
   ```
   adb reverse tcp:5002 tcp:5002
   ```
4. Dans `frontend/lib/core/services/api_service.dart`, utilisez :
   ```dart
   static const String baseUrl = 'http://localhost:5002/api';
   ```


---

## 🔧 Prérequis

| Outil | Version | Vérification |
|-------|---------|--------------|
| Node.js | >= 18 | `node -v` |
| npm | >= 9 | `npm -v` |
| Flutter | >= 3.5 | `flutter --version` |
| MongoDB | >= 6 | Service `MongoDB` actif |
| ADB (optionnel) | — | `adb version` |

---

## 🌐 URLs de l'API

| Service | URL |
|---------|-----|
| Backend API (local) | http://localhost:5002 |
| Health check | http://localhost:5002/ |
| Admin Dashboard | http://localhost:3000 |

---

## 📋 Routes API disponibles

```
POST  /api/auth/inscription
POST  /api/auth/connexion
POST  /api/auth/verifier-otp
POST  /api/auth/mot-de-passe-oublie
POST  /api/auth/reinitialiser-mot-de-passe

GET   /api/professeur/emploi-du-temps
GET   /api/professeur/cours
GET   /api/professeur/eleves
GET   /api/professeur/notes
POST  /api/professeur/notes
GET   /api/professeur/absences
POST  /api/professeur/absences

GET   /api/parent/enfants
GET   /api/parent/enfants/:id/emploi-du-temps
GET   /api/parent/enfants/:id/notes
GET   /api/parent/enfants/:id/absences
GET   /api/parent/enfants/:id/bulletins
GET   /api/parent/enfants/:id/localisation

GET   /api/notifications
PUT   /api/notifications/tout-lire
```

---

## Dépannage

**Le téléphone ne peut pas joindre le backend :**
- Vérifiez que le téléphone et le PC sont sur le même réseau Wi-Fi
- Vérifiez le firewall Windows : autorisez le port 5002
- En mode USB, relancez `adb reverse tcp:5002 tcp:5002`

**Erreur MongoDB :**
- Vérifiez que MongoDB est lancé : `net start MongoDB`
- Vérifiez l'URI dans `backend/.env` : `MONGO_URI=mongodb://localhost:27017/mon_ecole`

**Flutter ne trouve pas de device :**
- Lancez un émulateur Android : `flutter emulators --launch <id>`
- Ou connectez un téléphone en USB avec le débogage activé
- Listez les appareils disponibles : `flutter devices`

---

## 📖 Documentation Détaillée

Pour comprendre le fonctionnement de l'application, les rôles des utilisateurs, les API et le modérateur anti-fraude, consultez le fichier de documentation détaillé :
👉 **[README_DETAILED.md](file:///d:/downolad/mon_ecole/README_DETAILED.md)**

