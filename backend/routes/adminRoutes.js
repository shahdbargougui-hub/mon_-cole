const express = require('express');
const router  = express.Router();
const { protect, autoriser } = require('../middleware/authMiddleware');
const {
  getStats,
  getEleves, getEleve, creerEleve, modifierEleve, supprimerEleve, getDossierEleve, importMassifEleves,
  getClasses, getClasse, creerClasse, modifierClasse, supprimerClasse,
  setEmploiDuTemps, getEmploiDuTemps,
  getProfesseurs, getProfesseur, modifierProfesseur, supprimerProfesseur,
  getParents, getInscriptions, validerInscription, rejeterInscription, envoyerEmailParent,
  getAbsencesProfesseurs, validerAbsenceProfesseur,
  getAlertes, traiterAlerte, avertirAlerteFraude,
  getAnnonces, creerAnnonce, supprimerAnnonce,
  getMessages, banirUtilisateur,
  getUtilisateurs, creerProfesseur, supprimerUtilisateur,
  getReunions, creerReunion, modifierReunion, supprimerReunion,
} = require('../controllers/adminController');

// All admin routes require valid JWT + admin role
router.use(protect, autoriser('admin'));

// ── Dashboard ──────────────────────────────────────────────────────────────
router.get('/stats', getStats);

// ── Élèves ─────────────────────────────────────────────────────────────────
router.get('/eleves',              getEleves);
router.post('/eleves',             creerEleve);
router.post('/eleves/import',      importMassifEleves);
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
router.delete('/professeurs/:id',  supprimerProfesseur);

// ── Parents ────────────────────────────────────────────────────────────────
router.get('/parents',             getParents);
router.post('/parents/:id/email',  envoyerEmailParent);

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
router.put('/alertes/:id/avertir', avertirAlerteFraude);

// ── Annonces ───────────────────────────────────────────────────────────────
router.get('/annonces',            getAnnonces);
router.post('/annonces',           creerAnnonce);
router.delete('/annonces/:id',     supprimerAnnonce);

// ── Réunions ───────────────────────────────────────────────────────────────
router.get('/reunions',            getReunions);
router.post('/reunions',           creerReunion);
router.put('/reunions/:id',        modifierReunion);
router.delete('/reunions/:id',     supprimerReunion);

// ── Messagerie / Modération ────────────────────────────────────────────────
router.get('/messages',            getMessages);
router.put('/utilisateurs/:id/bannir', banirUtilisateur);

// ── Utilisateurs ───────────────────────────────────────────────────────────
router.get('/utilisateurs',        getUtilisateurs);
router.delete('/utilisateurs/:id', supprimerUtilisateur);

module.exports = router;
