const express = require('express');
const router  = express.Router();

const { protect, autoriser } = require('../middleware/authMiddleware');
const { uploadPhoto }        = require('../middleware/uploadMiddleware');

const {
  getEnfants,
  switchEnfant,
  getEmploiDuTemps,
  getNotes,
  getAbsences,
  getBulletins,
  telechargerBulletinPDF,
  getCours,
  telechargerCours,
  getLocalisation,
  mettreAJourLocalisation,
  getMessages,
  envoyerMessage,
  getProfil,
  mettreAJourProfil,
  getProfesseurs,
  getCalendrier,
  definirPerimetreGeofencing,
} = require('../controllers/parentController');

const { analyserSuspicionCorruption } = require('../middleware/antiFraudMiddleware');

// Toutes les routes nécessitent : JWT valide + rôle parent
router.use(protect, autoriser('parent', 'admin'));

// ─── Profil ────────────────────────────────────────────────────────────────────
router.get('/profil',              getProfil);
router.put('/profil',              uploadPhoto.single('photo'), mettreAJourProfil);

// ─── Calendrier École ─────────────────────────────────────────────────────────
router.get('/calendrier',          getCalendrier);

// ─── Enfants ───────────────────────────────────────────────────────────────────
router.get('/enfants',             getEnfants);
router.get('/enfants/:eleveId/switch', switchEnfant);

// ─── Emploi du temps (lecture seule) ──────────────────────────────────────────
router.get('/enfants/:eleveId/emploi-du-temps', getEmploiDuTemps);

// ─── Notes (lecture seule) ────────────────────────────────────────────────────
router.get('/enfants/:eleveId/notes',   getNotes);

// ─── Absences (lecture seule) ─────────────────────────────────────────────────
router.get('/enfants/:eleveId/absences', getAbsences);

// ─── Bulletins ─────────────────────────────────────────────────────────────────
router.get('/enfants/:eleveId/bulletins',                      getBulletins);
router.get('/enfants/:eleveId/bulletins/:bulletinId/pdf',      telechargerBulletinPDF);

// ─── Cours / Téléchargement ressources ────────────────────────────────────────
router.get('/enfants/:eleveId/cours',                          getCours);
router.get('/enfants/:eleveId/cours/:coursId/telecharger',     telechargerCours);

// ─── Localisation GPS & Geofencing ────────────────────────────────────────────
router.get('/enfants/:eleveId/localisation',           getLocalisation);
router.post('/enfants/:eleveId/localisation',          mettreAJourLocalisation);
router.put('/enfants/:eleveId/geofencing',             definirPerimetreGeofencing);

// ─── Professeurs de l'enfant ──────────────────────────────────────────────────
router.get('/enfants/:eleveId/professeurs', getProfesseurs);

// ─── Messagerie sécurisée ──────────────────────────────────────────────────────
router.get('/messages',    getMessages);
router.post('/messages',   analyserSuspicionCorruption, envoyerMessage);

module.exports = router;
