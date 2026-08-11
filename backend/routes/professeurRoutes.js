const express = require('express');
const router  = express.Router();

const { protect, autoriser } = require('../middleware/authMiddleware');
const { uploadCours }        = require('../middleware/uploadMiddleware');

const {
  getEmploiDuTemps,
  getCours, ajouterCours, modifierCours, supprimerCours,
  getEleves, getMesClasses,
  getNotes, ajouterNote, modifierNote, validerNotes,
  genererBulletin,
  getAbsences, pointerAbsence, justifierAbsence,
  envoyerAlerte,
  getMessages, envoyerMessage,
  declarerAbsenceProfesseur,
  signalementDirecteur,
} = require('../controllers/professeurController');

const { analyserSuspicionCorruption } = require('../middleware/antiFraudMiddleware');

// Toutes les routes nécessitent : JWT valide + rôle professeur
router.use(protect, autoriser('professeur', 'admin'));

// ─── Emploi du temps ───────────────────────────────────────────────────────────
router.get('/emploi-du-temps', getEmploiDuTemps);

// ─── Cours / Ressources pédagogiques ──────────────────────────────────────────
router.get('/cours',             getCours);
router.post('/cours',            uploadCours.single('fichier'), ajouterCours);
router.put('/cours/:id',         uploadCours.single('fichier'), modifierCours);
router.delete('/cours/:id',      supprimerCours);

// ─── Élèves & Classes du professeur ───────────────────────────────────────────
router.get('/eleves',            getEleves);
router.get('/mes-classes',       getMesClasses);

// ─── Carnet de notes ───────────────────────────────────────────────────────────────
router.get('/notes',             getNotes);
router.post('/notes',            ajouterNote);
// IMPORTANT : /notes/valider doit être déclaré avant /notes/:id
// pour qu’Express ne traite pas le segment « valider » comme un paramètre :id
router.post('/notes/valider',    validerNotes);
router.put('/notes/:id',         modifierNote);

// ─── Bulletins ─────────────────────────────────────────────────────────────────
router.post('/bulletins/generer', genererBulletin);

// ─── Absences ──────────────────────────────────────────────────────────────────
router.get('/absences',          getAbsences);
router.post('/absences',         pointerAbsence);
router.put('/absences/:id/justifier', justifierAbsence);
router.post('/mon-absence',      uploadCours.single('justificatif'), declarerAbsenceProfesseur);

// ─── Alertes & urgences / Signalements ─────────────────────────────────────────
router.post('/alertes',          envoyerAlerte);
router.post('/signalement-directeur', signalementDirecteur);

// ─── Messagerie sécurisée ──────────────────────────────────────────────────────
router.get('/messages',          getMessages);
router.post('/messages',         analyserSuspicionCorruption, envoyerMessage);

module.exports = router;
