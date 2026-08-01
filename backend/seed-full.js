/**
 * seed-full.js — Curriculum Tunisien (Privé)
 * ─────────────────────────────────────────────────────────────────────────────
 *  Cycle 1  (1AP, 2AP) — Alphabétisation & Éveil
 *  Cycle 2  (3AP, 4AP) — Structuration des savoirs
 *  Cycle 3  (5AP, 6AP) — Approfondissement & Préparation au Concours
 *
 *  Crée :
 *    ✦ 6 classes (1AP → 6AP) avec matières et emplois du temps complets
 *    ✦ 2 élèves liés au compte parent (Lucas → 5AP, Emma → 3AP)
 *    ✦ Notes par trimestre couvrant toutes les matières
 *    ✦ Absences mixtes (justifiées / non-justifiées / retards)
 *    ✦ Notifications pour le parent
 * ─────────────────────────────────────────────────────────────────────────────
 *  Usage: node seed-full.js
 */

require('dotenv').config();
const mongoose = require('mongoose');

const MONGO_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/mon_école';

const User         = require('./models/User');
const Classe       = require('./models/Classe');
const Eleve        = require('./models/Eleve');
const Note         = require('./models/Note');
const Absence      = require('./models/Absence');
const Notification = require('./models/Notification');

// ── Helpers ───────────────────────────────────────────────────────────────────
const daysAgo = (n) => { const d = new Date(); d.setDate(d.getDate() - n); return d; };

// ── CURRICULUM TUNISIEN (Privé) ───────────────────────────────────────────────
/**
 * Chaque matière a : nom, coefficient, type (pour les notes)
 * Le coefficient varie selon le niveau.
 */
const CURRICULUM = {

  // ═══════════════════════════════════════════════════
  //  CYCLE 1 — 1ère & 2ème Année (Cycle Précoce)
  // ═══════════════════════════════════════════════════
  '1AP': {
    niveauLibelle: '1ère Année Primaire',
    matieres: [
      { nom: 'Langue Arabe',              coefficient: 4 },
      { nom: 'Langue Française',          coefficient: 3 },
      { nom: 'Langue Anglaise',           coefficient: 2 },
      { nom: 'Mathématiques',             coefficient: 4 },
      { nom: 'Éducation Islamique',       coefficient: 2 },
      { nom: 'Éducation Musicale',        coefficient: 1 },
      { nom: 'Éducation Artistique',      coefficient: 1 },
      { nom: 'Éducation Physique (EPS)',  coefficient: 1 },
    ],
    emploiDuTemps: [
      { jour: 'Lundi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Arabe',        salle: 'A1' },
      { jour: 'Lundi',    heureDebut: '09:30', heureFin: '11:00', matiere: 'Mathématiques',        salle: 'A1' },
      { jour: 'Lundi',    heureDebut: '13:00', heureFin: '14:00', matiere: 'Langue Française',     salle: 'A1' },
      { jour: 'Mardi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Française',     salle: 'A1' },
      { jour: 'Mardi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Langue Anglaise',      salle: 'A1' },
      { jour: 'Mardi',    heureDebut: '10:30', heureFin: '11:30', matiere: 'Éducation Islamique',  salle: 'A1' },
      { jour: 'Mercredi', heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Arabe',         salle: 'A1' },
      { jour: 'Mercredi', heureDebut: '09:30', heureFin: '11:00', matiere: 'Mathématiques',        salle: 'A1' },
      { jour: 'Jeudi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Française',     salle: 'A1' },
      { jour: 'Jeudi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Éducation Artistique', salle: 'Arts' },
      { jour: 'Vendredi', heureDebut: '08:00', heureFin: '09:00', matiere: 'Langue Anglaise',      salle: 'A1' },
      { jour: 'Vendredi', heureDebut: '09:00', heureFin: '10:00', matiere: 'Éducation Musicale',   salle: 'Music' },
      { jour: 'Samedi',   heureDebut: '08:00', heureFin: '09:30', matiere: 'Éducation Physique (EPS)', salle: 'Gym' },
      { jour: 'Samedi',   heureDebut: '09:30', heureFin: '11:00', matiere: 'Langue Arabe',         salle: 'A1' },
    ],
  },

  '2AP': {
    niveauLibelle: '2ème Année Primaire',
    matieres: [
      { nom: 'Langue Arabe',              coefficient: 4 },
      { nom: 'Langue Française',          coefficient: 3 },
      { nom: 'Langue Anglaise',           coefficient: 2 },
      { nom: 'Mathématiques',             coefficient: 4 },
      { nom: 'Éducation Islamique',       coefficient: 2 },
      { nom: 'Éducation Musicale',        coefficient: 1 },
      { nom: 'Éducation Artistique',      coefficient: 1 },
      { nom: 'Éducation Physique (EPS)',  coefficient: 1 },
    ],
    emploiDuTemps: [
      { jour: 'Lundi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Arabe',         salle: 'B1' },
      { jour: 'Lundi',    heureDebut: '09:30', heureFin: '11:00', matiere: 'Mathématiques',         salle: 'B1' },
      { jour: 'Lundi',    heureDebut: '13:00', heureFin: '14:00', matiere: 'Langue Française',      salle: 'B1' },
      { jour: 'Mardi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Française',      salle: 'B1' },
      { jour: 'Mardi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Langue Anglaise',       salle: 'B1' },
      { jour: 'Mardi',    heureDebut: '10:30', heureFin: '11:30', matiere: 'Éducation Islamique',   salle: 'B1' },
      { jour: 'Mercredi', heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Arabe',          salle: 'B1' },
      { jour: 'Mercredi', heureDebut: '09:30', heureFin: '11:00', matiere: 'Mathématiques',         salle: 'B1' },
      { jour: 'Jeudi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Française',      salle: 'B1' },
      { jour: 'Jeudi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Éducation Artistique',  salle: 'Arts' },
      { jour: 'Vendredi', heureDebut: '08:00', heureFin: '09:00', matiere: 'Langue Anglaise',       salle: 'B1' },
      { jour: 'Vendredi', heureDebut: '09:00', heureFin: '10:00', matiere: 'Éducation Musicale',    salle: 'Music' },
      { jour: 'Samedi',   heureDebut: '08:00', heureFin: '09:30', matiere: 'Éducation Physique (EPS)', salle: 'Gym' },
      { jour: 'Samedi',   heureDebut: '09:30', heureFin: '11:00', matiere: 'Langue Arabe',          salle: 'B1' },
    ],
  },

  // ═══════════════════════════════════════════════════
  //  CYCLE 2 — 3ème & 4ème Année (Deuxième Degré)
  // ═══════════════════════════════════════════════════
  '3AP': {
    niveauLibelle: '3ème Année Primaire',
    matieres: [
      { nom: 'Langue Arabe',              coefficient: 4 },
      { nom: 'Langue Française',          coefficient: 3 },
      { nom: 'Langue Anglaise',           coefficient: 2 },
      { nom: 'Mathématiques',             coefficient: 4 },
      { nom: 'Éveil Scientifique',        coefficient: 2 },
      { nom: 'Informatique',              coefficient: 1 },
      { nom: 'Éducation Islamique',       coefficient: 2 },
      { nom: 'Éducation Civique',         coefficient: 1 },
      { nom: 'Éducation Plastique',       coefficient: 1 },
      { nom: 'Éducation Musicale',        coefficient: 1 },
      { nom: 'Éducation Physique (EPS)',  coefficient: 1 },
    ],
    emploiDuTemps: [
      { jour: 'Lundi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Arabe',         salle: 'C1' },
      { jour: 'Lundi',    heureDebut: '09:30', heureFin: '11:00', matiere: 'Mathématiques',         salle: 'C1' },
      { jour: 'Lundi',    heureDebut: '13:00', heureFin: '14:30', matiere: 'Langue Française',      salle: 'C1' },
      { jour: 'Mardi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Française',      salle: 'C1' },
      { jour: 'Mardi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Langue Anglaise',       salle: 'C1' },
      { jour: 'Mardi',    heureDebut: '10:30', heureFin: '11:30', matiere: 'Éveil Scientifique',    salle: 'Lab' },
      { jour: 'Mercredi', heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Arabe',          salle: 'C1' },
      { jour: 'Mercredi', heureDebut: '09:30', heureFin: '10:30', matiere: 'Éducation Islamique',   salle: 'C1' },
      { jour: 'Mercredi', heureDebut: '10:30', heureFin: '11:30', matiere: 'Éducation Civique',     salle: 'C1' },
      { jour: 'Jeudi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Mathématiques',         salle: 'C1' },
      { jour: 'Jeudi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Informatique',          salle: 'Info' },
      { jour: 'Jeudi',    heureDebut: '10:30', heureFin: '11:30', matiere: 'Éducation Plastique',   salle: 'Arts' },
      { jour: 'Vendredi', heureDebut: '08:00', heureFin: '09:00', matiere: 'Langue Anglaise',       salle: 'C1' },
      { jour: 'Vendredi', heureDebut: '09:00', heureFin: '10:00', matiere: 'Éducation Musicale',    salle: 'Music' },
      { jour: 'Samedi',   heureDebut: '08:00', heureFin: '09:30', matiere: 'Éducation Physique (EPS)', salle: 'Gym' },
      { jour: 'Samedi',   heureDebut: '09:30', heureFin: '11:00', matiere: 'Langue Française',      salle: 'C1' },
    ],
  },

  '4AP': {
    niveauLibelle: '4ème Année Primaire',
    matieres: [
      { nom: 'Langue Arabe',              coefficient: 4 },
      { nom: 'Langue Française',          coefficient: 3 },
      { nom: 'Langue Anglaise',           coefficient: 2 },
      { nom: 'Mathématiques',             coefficient: 4 },
      { nom: 'Éveil Scientifique',        coefficient: 2 },
      { nom: 'Informatique / Robotique',  coefficient: 1 },
      { nom: 'Éducation Islamique',       coefficient: 2 },
      { nom: 'Éducation Civique',         coefficient: 1 },
      { nom: 'Éducation Plastique',       coefficient: 1 },
      { nom: 'Éducation Musicale',        coefficient: 1 },
      { nom: 'Éducation Physique (EPS)',  coefficient: 1 },
    ],
    emploiDuTemps: [
      { jour: 'Lundi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Arabe',              salle: 'D1' },
      { jour: 'Lundi',    heureDebut: '09:30', heureFin: '11:00', matiere: 'Mathématiques',              salle: 'D1' },
      { jour: 'Lundi',    heureDebut: '13:00', heureFin: '14:30', matiere: 'Langue Française',           salle: 'D1' },
      { jour: 'Mardi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Française',           salle: 'D1' },
      { jour: 'Mardi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Langue Anglaise',            salle: 'D1' },
      { jour: 'Mardi',    heureDebut: '10:30', heureFin: '11:30', matiere: 'Éveil Scientifique',         salle: 'Lab' },
      { jour: 'Mercredi', heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Arabe',               salle: 'D1' },
      { jour: 'Mercredi', heureDebut: '09:30', heureFin: '10:30', matiere: 'Éducation Islamique',        salle: 'D1' },
      { jour: 'Mercredi', heureDebut: '10:30', heureFin: '11:30', matiere: 'Éducation Civique',          salle: 'D1' },
      { jour: 'Jeudi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Mathématiques',              salle: 'D1' },
      { jour: 'Jeudi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Informatique / Robotique',   salle: 'Info' },
      { jour: 'Jeudi',    heureDebut: '10:30', heureFin: '11:30', matiere: 'Éducation Plastique',        salle: 'Arts' },
      { jour: 'Vendredi', heureDebut: '08:00', heureFin: '09:00', matiere: 'Langue Anglaise',            salle: 'D1' },
      { jour: 'Vendredi', heureDebut: '09:00', heureFin: '10:00', matiere: 'Éducation Musicale',         salle: 'Music' },
      { jour: 'Samedi',   heureDebut: '08:00', heureFin: '09:30', matiere: 'Éducation Physique (EPS)',   salle: 'Gym' },
      { jour: 'Samedi',   heureDebut: '09:30', heureFin: '11:00', matiere: 'Langue Française',           salle: 'D1' },
    ],
  },

  // ═══════════════════════════════════════════════════
  //  CYCLE 3 — 5ème & 6ème Année (Troisième Degré)
  //  Préparation au Concours de fin d'études (Le Sixième)
  // ═══════════════════════════════════════════════════
  '5AP': {
    niveauLibelle: '5ème Année Primaire',
    matieres: [
      { nom: 'Langue Arabe',              coefficient: 5 },
      { nom: 'Langue Française',          coefficient: 4 },
      { nom: 'Langue Anglaise',           coefficient: 3 },
      { nom: 'Mathématiques',             coefficient: 5 },
      { nom: 'Sciences Naturelles',       coefficient: 3 },
      { nom: 'Histoire',                  coefficient: 2 },
      { nom: 'Géographie',                coefficient: 2 },
      { nom: 'Éducation Islamique',       coefficient: 2 },
      { nom: 'Éducation Civique',         coefficient: 1 },
      { nom: 'Informatique / TIC',        coefficient: 1 },
      { nom: 'Éducation Artistique & Musicale', coefficient: 1 },
      { nom: 'Éducation Physique (EPS)',  coefficient: 1 },
    ],
    emploiDuTemps: [
      { jour: 'Lundi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Mathématiques',              salle: 'E1' },
      { jour: 'Lundi',    heureDebut: '09:30', heureFin: '11:00', matiere: 'Langue Arabe',               salle: 'E1' },
      { jour: 'Lundi',    heureDebut: '13:00', heureFin: '14:30', matiere: 'Langue Française',            salle: 'E1' },
      { jour: 'Mardi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Sciences Naturelles',         salle: 'Lab' },
      { jour: 'Mardi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Langue Anglaise',             salle: 'E1' },
      { jour: 'Mardi',    heureDebut: '10:30', heureFin: '11:30', matiere: 'Histoire',                    salle: 'E1' },
      { jour: 'Mardi',    heureDebut: '13:00', heureFin: '14:30', matiere: 'Mathématiques',               salle: 'E1' },
      { jour: 'Mercredi', heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Arabe',                salle: 'E1' },
      { jour: 'Mercredi', heureDebut: '09:30', heureFin: '10:30', matiere: 'Géographie',                  salle: 'E1' },
      { jour: 'Mercredi', heureDebut: '10:30', heureFin: '11:30', matiere: 'Éducation Islamique',         salle: 'E1' },
      { jour: 'Jeudi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Française',             salle: 'E1' },
      { jour: 'Jeudi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Informatique / TIC',           salle: 'Info' },
      { jour: 'Jeudi',    heureDebut: '10:30', heureFin: '11:30', matiere: 'Éducation Civique',            salle: 'E1' },
      { jour: 'Vendredi', heureDebut: '08:00', heureFin: '09:00', matiere: 'Langue Anglaise',              salle: 'E1' },
      { jour: 'Vendredi', heureDebut: '09:00', heureFin: '10:00', matiere: 'Éducation Artistique & Musicale', salle: 'Arts' },
      { jour: 'Samedi',   heureDebut: '08:00', heureFin: '09:30', matiere: 'Éducation Physique (EPS)',    salle: 'Gym' },
      { jour: 'Samedi',   heureDebut: '09:30', heureFin: '11:00', matiere: 'Sciences Naturelles',          salle: 'Lab' },
    ],
  },

  '6AP': {
    niveauLibelle: '6ème Année Primaire',
    matieres: [
      { nom: 'Langue Arabe',              coefficient: 5 },
      { nom: 'Langue Française',          coefficient: 4 },
      { nom: 'Langue Anglaise',           coefficient: 3 },
      { nom: 'Mathématiques',             coefficient: 5 },
      { nom: 'Sciences Naturelles',       coefficient: 3 },
      { nom: 'Histoire',                  coefficient: 2 },
      { nom: 'Géographie',                coefficient: 2 },
      { nom: 'Éducation Islamique',       coefficient: 2 },
      { nom: 'Éducation Civique',         coefficient: 1 },
      { nom: 'Informatique / TIC',        coefficient: 1 },
      { nom: 'Éducation Artistique & Musicale', coefficient: 1 },
      { nom: 'Éducation Physique (EPS)',  coefficient: 1 },
    ],
    emploiDuTemps: [
      { jour: 'Lundi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Mathématiques',              salle: 'F1' },
      { jour: 'Lundi',    heureDebut: '09:30', heureFin: '11:00', matiere: 'Langue Arabe',               salle: 'F1' },
      { jour: 'Lundi',    heureDebut: '13:00', heureFin: '14:30', matiere: 'Langue Française',            salle: 'F1' },
      { jour: 'Mardi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Sciences Naturelles',         salle: 'Lab' },
      { jour: 'Mardi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Langue Anglaise',             salle: 'F1' },
      { jour: 'Mardi',    heureDebut: '10:30', heureFin: '11:30', matiere: 'Histoire',                    salle: 'F1' },
      { jour: 'Mardi',    heureDebut: '13:00', heureFin: '14:30', matiere: 'Mathématiques',               salle: 'F1' },
      { jour: 'Mercredi', heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Arabe',                salle: 'F1' },
      { jour: 'Mercredi', heureDebut: '09:30', heureFin: '10:30', matiere: 'Géographie',                  salle: 'F1' },
      { jour: 'Mercredi', heureDebut: '10:30', heureFin: '11:30', matiere: 'Éducation Islamique',         salle: 'F1' },
      { jour: 'Jeudi',    heureDebut: '08:00', heureFin: '09:30', matiere: 'Langue Française',             salle: 'F1' },
      { jour: 'Jeudi',    heureDebut: '09:30', heureFin: '10:30', matiere: 'Informatique / TIC',           salle: 'Info' },
      { jour: 'Jeudi',    heureDebut: '10:30', heureFin: '11:30', matiere: 'Éducation Civique',            salle: 'F1' },
      { jour: 'Vendredi', heureDebut: '08:00', heureFin: '09:00', matiere: 'Langue Anglaise',              salle: 'F1' },
      { jour: 'Vendredi', heureDebut: '09:00', heureFin: '10:00', matiere: 'Éducation Artistique & Musicale', salle: 'Arts' },
      { jour: 'Samedi',   heureDebut: '08:00', heureFin: '09:30', matiere: 'Éducation Physique (EPS)',    salle: 'Gym' },
      { jour: 'Samedi',   heureDebut: '09:30', heureFin: '11:00', matiere: 'Sciences Naturelles',          salle: 'Lab' },
    ],
  },
};

// ── Notes templates per cycle ──────────────────────────────────────────────────
// Trimestres 1 & 2 (Trimestre 3 pas encore passé)
const NOTES_CYCLE1 = [
  { trimestre: 1, matiere: 'Langue Arabe',       type: 'examen',      valeur: 15.5, coefficient: 4, remarque: 'Lecture bien maîtrisée.' },
  { trimestre: 1, matiere: 'Langue Française',   type: 'ecrite',      valeur: 14.0, coefficient: 3, remarque: 'Bonne initiation à l\'écrit.' },
  { trimestre: 1, matiere: 'Mathématiques',      type: 'examen',      valeur: 18.0, coefficient: 4, remarque: 'Calcul rapide et précis !' },
  { trimestre: 1, matiere: 'Langue Anglaise',    type: 'orale',       valeur: 16.0, coefficient: 2, remarque: 'Prononciation en progrès.' },
  { trimestre: 1, matiere: 'Éducation Islamique',type: 'devoir',      valeur: 17.0, coefficient: 2, remarque: 'Sourates bien mémorisées.' },
  { trimestre: 2, matiere: 'Langue Arabe',       type: 'examen',      valeur: 16.0, coefficient: 4, remarque: 'Expression orale fluide.' },
  { trimestre: 2, matiere: 'Langue Française',   type: 'ecrite',      valeur: 15.0, coefficient: 3, remarque: 'Orthographe en amélioration.' },
  { trimestre: 2, matiere: 'Mathématiques',      type: 'devoir',      valeur: 19.0, coefficient: 4, remarque: 'Excellent — zéro faute !' },
  { trimestre: 2, matiere: 'Langue Anglaise',    type: 'participation',valeur: 17.0, coefficient: 2, remarque: 'Très actif en classe.' },
  { trimestre: 2, matiere: 'Éducation Islamique',type: 'ecrite',      valeur: 18.0, coefficient: 2, remarque: 'Très bien maîtrisé.' },
];

const NOTES_CYCLE2 = [
  { trimestre: 1, matiere: 'Langue Arabe',        type: 'examen',      valeur: 14.5, coefficient: 4, remarque: 'Grammaire à renforcer.' },
  { trimestre: 1, matiere: 'Langue Française',    type: 'ecrite',      valeur: 15.0, coefficient: 3, remarque: 'Bonne lecture de textes.' },
  { trimestre: 1, matiere: 'Mathématiques',       type: 'examen',      valeur: 16.5, coefficient: 4, remarque: 'Tables de multiplication OK.' },
  { trimestre: 1, matiere: 'Langue Anglaise',     type: 'orale',       valeur: 15.0, coefficient: 2, remarque: 'Vocabulaire en progrès.' },
  { trimestre: 1, matiere: 'Éveil Scientifique',  type: 'devoir',      valeur: 17.0, coefficient: 2, remarque: 'Curiosité scientifique excellente !' },
  { trimestre: 1, matiere: 'Éducation Islamique', type: 'ecrite',      valeur: 16.0, coefficient: 2, remarque: 'Bonne connaissance des piliers.' },
  { trimestre: 1, matiere: 'Informatique',        type: 'participation',valeur: 18.0, coefficient: 1, remarque: 'À l\'aise avec la souris et le clavier.' },
  { trimestre: 2, matiere: 'Langue Arabe',        type: 'examen',      valeur: 15.0, coefficient: 4, remarque: 'Conjugaison bien maîtrisée.' },
  { trimestre: 2, matiere: 'Langue Française',    type: 'ecrite',      valeur: 14.5, coefficient: 3, remarque: 'Bonne orthographe.' },
  { trimestre: 2, matiere: 'Mathématiques',       type: 'devoir',      valeur: 17.5, coefficient: 4, remarque: 'Division maîtrisée. Bravo !' },
  { trimestre: 2, matiere: 'Sciences Naturelles', type: 'ecrite',      valeur: 16.0, coefficient: 2, remarque: 'Corps humain bien appris.' },
  { trimestre: 2, matiere: 'Éducation Civique',   type: 'participation',valeur: 15.5, coefficient: 1, remarque: 'Bonne citoyenneté en classe.' },
];

const NOTES_CYCLE3 = [
  { trimestre: 1, matiere: 'Langue Arabe',        type: 'examen',      valeur: 14.0, coefficient: 5, remarque: 'Analyse grammaticale à améliorer.' },
  { trimestre: 1, matiere: 'Langue Française',    type: 'ecrite',      valeur: 15.5, coefficient: 4, remarque: 'Production écrite de qualité.' },
  { trimestre: 1, matiere: 'Mathématiques',       type: 'examen',      valeur: 17.0, coefficient: 5, remarque: 'Fractions et décimaux maîtrisés.' },
  { trimestre: 1, matiere: 'Langue Anglaise',     type: 'orale',       valeur: 16.0, coefficient: 3, remarque: 'Expression orale fluide.' },
  { trimestre: 1, matiere: 'Sciences Naturelles', type: 'devoir',      valeur: 15.0, coefficient: 3, remarque: 'Système nerveux bien compris.' },
  { trimestre: 1, matiere: 'Histoire',            type: 'ecrite',      valeur: 14.5, coefficient: 2, remarque: 'Bonnes connaissances historiques.' },
  { trimestre: 1, matiere: 'Géographie',          type: 'ecrite',      valeur: 13.0, coefficient: 2, remarque: 'Les cartes restent à travailler.' },
  { trimestre: 1, matiere: 'Éducation Islamique', type: 'devoir',      valeur: 18.0, coefficient: 2, remarque: 'Mémorisation coranique excellente.' },
  { trimestre: 2, matiere: 'Langue Arabe',        type: 'examen',      valeur: 15.0, coefficient: 5, remarque: 'Production écrite avancée.' },
  { trimestre: 2, matiere: 'Langue Française',    type: 'ecrite',      valeur: 16.5, coefficient: 4, remarque: 'Texte narratif très bien construit.' },
  { trimestre: 2, matiere: 'Mathématiques',       type: 'examen',      valeur: 18.0, coefficient: 5, remarque: 'Résolution de problèmes complexes — parfait !' },
  { trimestre: 2, matiere: 'Sciences Naturelles', type: 'devoir',      valeur: 15.5, coefficient: 3, remarque: 'L\'énergie et l\'environnement bien assimilés.' },
  { trimestre: 2, matiere: 'Informatique / TIC',  type: 'participation',valeur: 17.0, coefficient: 1, remarque: 'Bonne maîtrise de la recherche Internet.' },
];

// ── Seed function ──────────────────────────────────────────────────────────────
const seed = async () => {
  await mongoose.connect(MONGO_URI);
  console.log('\n✅ Connecté à MongoDB :', MONGO_URI, '\n');

  // 1. Fetch users
  const prof   = await User.findOne({ email: 'prof.test@monecole.tn' });
  const parent = await User.findOne({ email: 'parent.test@monecole.tn' });
  if (!prof || !parent) {
    console.error('❌ Comptes introuvables — lancez d\'abord: node seed-comptes.js');
    process.exit(1);
  }
  console.log(`✅ Professeur : ${prof.prenom} ${prof.nom}`);
  console.log(`✅ Parent     : ${parent.prenomPere} ${parent.nomPere}\n`);

  // 2. Create all 6 classes with correct Tunisian curriculum
  console.log('📚 Création des 6 niveaux scolaires...');
  const classesMap = {};
  for (const [niveau, data] of Object.entries(CURRICULUM)) {
    const nomClasse = niveau === '1AP' ? '1ère A'
                    : niveau === '2AP' ? '2ème A'
                    : niveau === '3AP' ? '3ème A'
                    : niveau === '4AP' ? '4ème A'
                    : niveau === '5AP' ? '5ème A'
                    : '6ème A';

    // Delete and recreate for clean slate
    await Classe.deleteMany({ niveau, anneeScol: '2024-2025' });

    const classe = await Classe.create({
      nom:      nomClasse,
      niveau,
      anneeScol: '2024-2025',
      effectif:  niveau === '5AP' || niveau === '3AP' ? 2 : 25,
      matieres:  data.matieres.map(m => ({ ...m, professeur: prof._id })),
      emploiDuTemps: data.emploiDuTemps.map(e => ({ ...e, professeur: prof._id })),
    });
    classesMap[niveau] = classe;
    const emoji = { '1AP':'🟡','2AP':'🟠','3AP':'🟢','4AP':'🔵','5AP':'🟣','6AP':'🔴' }[niveau];
    console.log(`  ${emoji} ${nomClasse} (${niveau}) — ${data.matieres.length} matières, ${data.emploiDuTemps.length} créneaux`);
  }

  // 3. Update professor
  await User.findByIdAndUpdate(prof._id, {
    matiere: 'Mathématiques',
    classes: '5ème A, 6ème A',
  });
  console.log('\n✅ Professeur mis à jour (enseigne Mathématiques en 5ème A & 6ème A)\n');

  // 4. Create 2 students: Lucas → 5AP, Emma → 3AP
  await Eleve.deleteMany({ parents: parent._id });

  const elevesData = [
    {
      nom: 'Dupont', prenom: 'Lucas',
      dateNaissance: new Date('2013-04-15'),
      sexe: 'M',
      classe: classesMap['5AP']._id,
      niveauLibelle: CURRICULUM['5AP'].niveauLibelle,
      anneeScol: '2024-2025',
      numeroInscription: 'INS-2024-001',
      parents: [parent._id],
      actif: true,
    },
    {
      nom: 'Dupont', prenom: 'Emma',
      dateNaissance: new Date('2015-09-22'),
      sexe: 'F',
      classe: classesMap['3AP']._id,
      niveauLibelle: CURRICULUM['3AP'].niveauLibelle,
      anneeScol: '2024-2025',
      numeroInscription: 'INS-2024-002',
      parents: [parent._id],
      actif: true,
    },
  ];

  const eleves = [];
  for (const data of elevesData) {
    const eleve = await Eleve.create(data);
    console.log(`✅ Élève créé : ${eleve.prenom} ${eleve.nom} — ${data.niveauLibelle}`);
    eleves.push(eleve);
  }
  console.log();

  // 5. Create notes per student
  const [lucas, emma] = eleves;

  await Note.deleteMany({ eleve: { $in: [lucas._id, emma._id] } });

  for (const note of NOTES_CYCLE3) {
    await Note.create({
      eleve: lucas._id, professeur: prof._id, classe: classesMap['5AP']._id,
      ...note, anneeScol: '2024-2025',
      dateEvaluation: daysAgo(Math.floor(Math.random() * 45) + 3),
    });
  }
  console.log(`✅ ${NOTES_CYCLE3.length} notes créées pour Lucas (5ème A — Cycle 3)`);

  for (const note of NOTES_CYCLE2) {
    await Note.create({
      eleve: emma._id, professeur: prof._id, classe: classesMap['3AP']._id,
      ...note, anneeScol: '2024-2025',
      dateEvaluation: daysAgo(Math.floor(Math.random() * 45) + 3),
    });
  }
  console.log(`✅ ${NOTES_CYCLE2.length} notes créées pour Emma (3ème A — Cycle 2)\n`);

  // 6. Create absences
  await Absence.deleteMany({ eleve: { $in: [lucas._id, emma._id] } });

  const absencesLucas = [
    { matiere: 'Mathématiques',    type: 'absence',  statut: 'justifiee',     motifJustification: 'Rendez-vous médical', heureDebut: '08:00', heureFin: '09:30', daysAgoN: 4 },
    { matiere: 'Langue Française', type: 'retard',   statut: 'non_justifiee', heureDebut: '09:30', heureFin: '10:00', daysAgoN: 9 },
    { matiere: 'Langue Anglaise',  type: 'absence',  statut: 'en_attente',    heureDebut: '09:30', heureFin: '10:30', daysAgoN: 15 },
    { matiere: 'Sciences Naturelles', type: 'absence', statut: 'justifiee',   motifJustification: 'Maladie (certificat fourni)', heureDebut: '08:00', heureFin: '09:30', daysAgoN: 21 },
  ];
  const absencesEmma = [
    { matiere: 'Langue Arabe',     type: 'retard',   statut: 'non_justifiee', heureDebut: '08:00', heureFin: '08:30', daysAgoN: 5 },
    { matiere: 'Mathématiques',    type: 'absence',  statut: 'justifiee',     motifJustification: 'Voyage familial', heureDebut: '09:30', heureFin: '11:00', daysAgoN: 11 },
    { matiere: 'Éveil Scientifique', type: 'absence', statut: 'non_justifiee', heureDebut: '10:30', heureFin: '11:30', daysAgoN: 18 },
  ];

  for (const { daysAgoN, ...a } of absencesLucas) {
    await Absence.create({ eleve: lucas._id, professeur: prof._id, classe: classesMap['5AP']._id, date: daysAgo(daysAgoN), notifParentEnvoyee: true, ...a });
  }
  console.log(`✅ ${absencesLucas.length} absences créées pour Lucas`);

  for (const { daysAgoN, ...a } of absencesEmma) {
    await Absence.create({ eleve: emma._id, professeur: prof._id, classe: classesMap['3AP']._id, date: daysAgo(daysAgoN), notifParentEnvoyee: true, ...a });
  }
  console.log(`✅ ${absencesEmma.length} absences créées pour Emma\n`);

  // 7. Notifications for parent
  await Notification.deleteMany({ destinataire: parent._id });
  const notifs = [
    {
      destinataire: parent._id, type: 'absence', lue: false,
      titre: '🔔 Absence signalée — Lucas',
      message: 'Lucas (5ème A) a été absent en Mathématiques le ' + daysAgo(4).toLocaleDateString('fr-FR') + '. Motif : Rendez-vous médical.',
    },
    {
      destinataire: parent._id, type: 'nouvelle_note', lue: false,
      titre: '📝 Nouvelle note — Lucas',
      message: 'Lucas a obtenu 18/20 en Mathématiques — Trimestre 2 (Examen). Excellent résultat !',
    },
    {
      destinataire: parent._id, type: 'absence', lue: false,
      titre: '⚠️ Retard non justifié — Emma',
      message: 'Emma (3ème A) est arrivée en retard en Langue Arabe le ' + daysAgo(5).toLocaleDateString('fr-FR') + '.',
    },
    {
      destinataire: parent._id, type: 'nouvelle_note', lue: true,
      titre: '📝 Résultats Trimestre 1 disponibles',
      message: 'Les notes du Trimestre 1 pour Lucas et Emma sont maintenant disponibles. Consultez le bulletin.',
    },
    {
      destinataire: parent._id, type: 'systeme', lue: true,
      titre: '📢 Réunion parents-professeurs',
      message: 'La réunion parents-professeurs aura lieu le 15 Février 2025 à 18h00. Votre présence est souhaitée.',
    },
  ];
  for (const n of notifs) await Notification.create(n);
  console.log(`✅ ${notifs.length} notifications créées pour le parent\n`);

  // Summary
  const totalClasses  = Object.keys(classesMap).length;
  const totalEleves   = await Eleve.countDocuments({ parents: parent._id });
  const totalNotes    = await Note.countDocuments({ eleve: { $in: [lucas._id, emma._id] } });
  const totalAbsences = await Absence.countDocuments({ eleve: { $in: [lucas._id, emma._id] } });
  const totalNotifs   = await Notification.countDocuments({ destinataire: parent._id });

  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('🎉  Données de test créées avec succès !\n');
  console.log(`   📚 Classes     : ${totalClasses} (1AP → 6AP, curriculum tunisien privé complet)`);
  console.log(`   👶 Élèves      : ${totalEleves} liés au compte parent`);
  console.log(`      ↳ Lucas Dupont  → 5ème Année Primaire (Cycle 3)`);
  console.log(`      ↳ Emma Dupont   → 3ème Année Primaire (Cycle 2)`);
  console.log(`   📊 Notes       : ${totalNotes} (Trimestres 1 & 2)`);
  console.log(`   ❌ Absences    : ${totalAbsences} (justifiées / non-justifiées / retards)`);
  console.log(`   🔔 Notifs      : ${totalNotifs} pour le parent`);
  console.log('\n   ─── Comptes de connexion ──────────────────────────────────');
  console.log('   👨‍🏫 PROFESSEUR  : prof.test@monecole.tn   / prof123!');
  console.log('   👨‍👩‍👧 PARENT      : parent.test@monecole.tn / parent123!');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');

  await mongoose.connection.close();
};

seed().catch(e => { console.error('❌ Erreur :', e.message); process.exit(1); });
