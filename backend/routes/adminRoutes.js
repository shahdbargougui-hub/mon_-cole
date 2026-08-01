const express = require('express');
const router  = express.Router();
const { protect, autoriser } = require('../middleware/authMiddleware');
const {
  getStats,
  getEleves, getEleve, creerEleve, modifierEleve, supprimerEleve, getDossierEleve,
  getClasses, getClasse, creerClasse, modifierClasse, supprimerClasse,
  setEmploiDuTemps, getEmploiDuTemps,
  getProfesseurs, getProfesseur, modifierProfesseur,
  getParents, getInscriptions, validerInscription, rejeterInscription,
  getAbsencesProfesseurs, validerAbsenceProfesseur,
  getAlertes, traiterAlerte,
  getAnnonces, creerAnnonce, supprimerAnnonce,
  getMessages, banirUtilisateur,
  getUtilisateurs, creerProfesseur, supprimerUtilisateur,
} = require('../controllers/adminController');

// All admin routes require valid JWT + admin role
router.use(protect, autoriser('admin'));

// ── Dashboard ──────────────────────────────────────────────────────────────
router.get('/stats', getStats);

// ── Élèves ─────────────────────────────────────────────────────────────────
router.get('/eleves',              getEleves);
router.post('/eleves',             creerEleve);
router.get('/eleves/:id',          getEleve);
router.put('/eleves/:id',          modifierEleve);
router.delete('/eleves/:id',       supprimerEleve);
router.get('/eleves/:id/dossier',  getDossierEleve);

// ── Classes ────────────────────────────────────────────────────────────────
router.get('/classes',             getClasses);
router.post('/classes',            creerClasse);
router.get('/classes/:id',         getClasse);
router.put('/classes/:id',         modifierClasse);
router.delete('/classes/:id',      supprimerClasse);
router.get('/classes/:id/emploi-du-temps', getEmploiDuTemps);
router.put('/classes/:id/emploi-du-temps', setEmploiDuTemps);

// ── Professeurs ────────────────────────────────────────────────────────────
router.get('/professeurs',         getProfesseurs);
router.post('/professeurs',        creerProfesseur);
router.get('/professeurs/:id',     getProfesseur);
router.put('/professeurs/:id',     modifierProfesseur);

// ── Parents ────────────────────────────────────────────────────────────────
router.get('/parents',             getParents);

// ── Inscriptions ───────────────────────────────────────────────────────────
router.get('/inscriptions',                       getInscriptions);
router.put('/inscriptions/:id/valider',           validerInscription);
router.put('/inscriptions/:id/rejeter',           rejeterInscription);

// ── Absences professeurs ───────────────────────────────────────────────────
router.get('/absences-professeurs',               getAbsencesProfesseurs);
router.put('/absences-professeurs/:id/valider',   validerAbsenceProfesseur);

// ── Alertes ────────────────────────────────────────────────────────────────
router.get('/alertes',             getAlertes);
router.put('/alertes/:id/traiter', traiterAlerte);

// ── Annonces ───────────────────────────────────────────────────────────────
router.get('/annonces',            getAnnonces);
router.post('/annonces',           creerAnnonce);
router.delete('/annonces/:id',     supprimerAnnonce);

// ── Messagerie / Modération ────────────────────────────────────────────────
router.get('/messages',            getMessages);
router.put('/utilisateurs/:id/bannir', banirUtilisateur);

// ── Utilisateurs ───────────────────────────────────────────────────────────
router.get('/utilisateurs',        getUtilisateurs);
router.delete('/utilisateurs/:id', supprimerUtilisateur);

module.exports = router;
